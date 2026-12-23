/* Pure ES5 YomiHub .backup Parser & Film/Movie Filter */
/* Supports newest YomiHub 0.6.x backup schema (version 2/3 + yomihub extras) and legacy .backup/.backup.db/.gz */
(function (root) {
  'use strict';

  function isFilmItem(item) {
    if (!item || typeof item !== 'object') return false;
    if (item.itemType === 1 || item.itemType === '1' || item.itemType === 'anime') {
      return true;
    }
    if (typeof item.itemType === 'undefined' && typeof item.isManga === 'boolean') {
      return item.isManga === false;
    }
    return false;
  }

  function isFilmCategory(cat) {
    if (!cat || typeof cat !== 'object') return false;
    if (typeof cat.forItemType !== 'undefined' && cat.forItemType !== null) {
      return cat.forItemType === 1 || cat.forItemType === '1' || cat.forItemType === 'anime';
    }
    if (typeof cat.forManga === 'boolean') {
      return cat.forManga === false;
    }
    return false;
  }

  function parseLastPageToSec(val, fromTizenTv) {
    if (val === null || typeof val === 'undefined' || val === '') return 0;
    var num = Number(val);
    if (!isFinite(num) || num <= 0) return 0;
    if (!fromTizenTv && num >= 1000) {
      return Math.floor(num / 1000);
    }
    if (num > 86400) {
      return Math.floor(num / 1000);
    }
    return Math.floor(num);
  }

  function parseDurationToSec(val) {
    if (val === null || typeof val === 'undefined' || val === '') return 0;
    if (typeof val === 'number') {
      return (isFinite(val) && val > 0) ? Math.floor(val) : 0;
    }
    var raw = String(val).trim();
    if (!raw) return 0;
    if (/^\d+$/.test(raw)) {
      var n = parseInt(raw, 10) || 0;
      return n > 86400 ? Math.floor(n / 1000) : n;
    }
    var parts = raw.split(':');
    if (parts.length === 2) {
      return (parseInt(parts[0], 10) || 0) * 60 + (parseInt(parts[1], 10) || 0);
    }
    if (parts.length === 3) {
      return (parseInt(parts[0], 10) || 0) * 3600 + (parseInt(parts[1], 10) || 0) * 60 + (parseInt(parts[2], 10) || 0);
    }
    return 0;
  }

  function parseTimestampMs(val) {
    if (val === null || typeof val === 'undefined' || val === '') return Date.now();
    var num = Number(val);
    if (isFinite(num) && num > 0) return num;
    var parsed = Date.parse(String(val));
    return isFinite(parsed) ? parsed : Date.now();
  }

  function makeFallbackPoster(name) {
    return root.YumiSampleData.makePosterSvg(
      name || 'Phim YumiHub',
      'Đã nhập từ .backup',
      '#172554',
      '#3B1D63',
      'PHIM TV'
    );
  }

  function episodeKey(movieId, chapterId, idx) {
    return 'm_' + String(movieId) + '_ep_' + String(chapterId || idx);
  }

  function collectRawItems(rawObj) {
    var list = [];
    if (Array.isArray(rawObj.manga)) list = list.concat(rawObj.manga);
    if (Array.isArray(rawObj.anime)) list = list.concat(rawObj.anime);
    if (Array.isArray(rawObj.items)) list = list.concat(rawObj.items);
    return list;
  }

  function inspectExtras(rawObj) {
    var yomiExtras = (rawObj.yomihub && typeof rawObj.yomihub === 'object') ? rawObj.yomihub : null;
    var versionStr = String(rawObj.version || '1');
    var hasExtras = Boolean(yomiExtras || Array.isArray(rawObj.yomihub_browser_history));
    var animeRepos = 0;
    var extCount = 0;

    if (yomiExtras && yomiExtras.repos && Array.isArray(yomiExtras.repos.anime)) {
      animeRepos = yomiExtras.repos.anime.length;
    }
    if (Array.isArray(rawObj.extensions)) {
      extCount = rawObj.extensions.length;
    } else if (yomiExtras && Array.isArray(yomiExtras.extensions)) {
      extCount = yomiExtras.extensions.length;
    }

    return {
      schemaVersion: versionStr,
      hasYomiExtras: hasExtras,
      animeReposCount: animeRepos,
      extensionsCount: extCount,
      formatLabel: hasExtras
        ? ('YomiHub v' + versionStr + ' + Extras')
        : ('Legacy .backup v' + versionStr)
    };
  }

  function importObject(rawObj, sourceLabel) {
    if (!rawObj || typeof rawObj !== 'object') {
      throw new Error('Dữ liệu sao lưu không đúng định dạng JSON hợp lệ.');
    }

    var rawItems = collectRawItems(rawObj);
    var rawCats = Array.isArray(rawObj.categories) ? rawObj.categories : [];
    var rawChapters = Array.isArray(rawObj.chapters) ? rawObj.chapters : [];
    var rawHistory = Array.isArray(rawObj.history) ? rawObj.history : [];
    var extrasMeta = inspectExtras(rawObj);
    var isTizenTvBackup = Boolean(rawObj.yomihub && String(rawObj.yomihub.exportedFrom || '').indexOf('YumiHub Samsung TV') === 0);

    var movies = [];
    var movieIdMap = {};
    var ignoredCount = 0;
    var i;

    for (i = 0; i < rawItems.length; i++) {
      var item = rawItems[i];
      if (!isFilmItem(item)) {
        ignoredCount++;
        continue;
      }
      var mid = item.id !== null && typeof item.id !== 'undefined' ? item.id : (i + 1);
      var rawCover = (item.imageUrl && (String(item.imageUrl).indexOf('http') === 0 || String(item.imageUrl).indexOf('data:') === 0))
        ? item.imageUrl
        : ((item.customCoverFromTracker && String(item.customCoverFromTracker).indexOf('http') === 0) ? item.customCoverFromTracker : '');
      var cleanImg = rawCover || makeFallbackPoster(item.name);
      var cleanMovie = {
        id: mid,
        name: item.name || 'Không rõ tên phim',
        author: item.author || item.artist || item.source || 'YomiHub',
        status: typeof item.status === 'number' ? item.status : 0,
        itemType: 1,
        favorite: item.favorite !== false,
        source: item.source || 'YomiHub Backup',
        lang: item.lang || 'vi',
        genre: Array.isArray(item.genre) ? item.genre : [],
        categories: Array.isArray(item.categories) ? item.categories : [],
        imageUrl: cleanImg,
        description: item.description || 'Nhập từ bản sao lưu YomiHub (chỉ giữ Phim & Điện ảnh).',
        lastUpdate: parseTimestampMs(item.lastUpdate || item.updatedAt),
        updatedAt: parseTimestampMs(item.updatedAt || item.lastUpdate)
      };
      movies.push(cleanMovie);
      movieIdMap[String(mid)] = cleanMovie;
    }

    var categories = [];
    for (i = 0; i < rawCats.length; i++) {
      if (isFilmCategory(rawCats[i])) {
        categories.push({
          id: rawCats[i].id,
          name: rawCats[i].name || 'Danh mục phim',
          pos: rawCats[i].pos || 0,
          hide: Boolean(rawCats[i].hide),
          forItemType: 1
        });
      }
    }
    categories.sort(function (a, b) {
      return (Number(a.pos) || 0) - (Number(b.pos) || 0);
    });

    var chapters = [];
    var chapterMap = {};
    var movieEpCounter = {};
    for (i = 0; i < rawChapters.length; i++) {
      var ch = rawChapters[i];
      if (!ch) continue;
      var targetMovieId = (ch.mangaId !== null && typeof ch.mangaId !== 'undefined') ? ch.mangaId : ch.animeId;
      if (!movieIdMap.hasOwnProperty(String(targetMovieId))) continue;

      var idxForMovie = movieEpCounter.hasOwnProperty(String(targetMovieId)) ? movieEpCounter[String(targetMovieId)] : 0;
      movieEpCounter[String(targetMovieId)] = idxForMovie + 1;

      var epUrl = (ch.url && (String(ch.url).indexOf('http') === 0 || String(ch.url).indexOf('assets/') === 0))
        ? ch.url
        : 'assets/sample_trailer.webm';
      var epId = ch.id !== null && typeof ch.id !== 'undefined' ? ch.id : (i + 1);
      var epDurSec = parseDurationToSec(ch.durationSec || ch.duration);
      var ep = {
        id: epId,
        mangaId: targetMovieId,
        name: ch.name || ('Tập ' + (idxForMovie + 1)),
        url: epUrl,
        dateUpload: ch.dateUpload || String(Date.now()),
        duration: ch.duration || '00:10',
        durationSec: epDurSec,
        isRead: Boolean(ch.isRead),
        lastPageRead: ch.lastPageRead || '0',
        updatedAt: ch.updatedAt || 0,
        subtitleUrl: ch.subtitleUrl || ''
      };
      chapters.push(ep);
      chapterMap[String(epId)] = { ep: ep, idx: idxForMovie };

      var epKey = episodeKey(ep.mangaId, ep.id, idxForMovie);
      var sec = parseLastPageToSec(ep.lastPageRead, isTizenTvBackup);
      if ((sec > 0 || ep.isRead) && !root.YumiStorage.getEpisodeProgress(epKey)) {
        var targetDur = ep.isRead ? Math.max(sec, epDurSec || 10) : epDurSec;
        root.YumiStorage.saveEpisodeProgress(epKey, sec, targetDur, ep.isRead);
      }
    }

    var history = [];
    var watchHistoryEntries = [];
    for (i = 0; i < rawHistory.length; i++) {
      var h = rawHistory[i];
      if (!h) continue;
      var hMovieId = (h.mangaId !== null && typeof h.mangaId !== 'undefined') ? h.mangaId : h.animeId;
      if (isFilmItem(h) || movieIdMap.hasOwnProperty(String(hMovieId))) {
        var mv = movieIdMap[String(hMovieId)];
        var chInfo = chapterMap[String(h.chapterId)];
        var hDate = parseTimestampMs(h.date || h.updatedAt);
        var hSec = Number(h.readingTimeSeconds) || (chInfo ? parseLastPageToSec(chInfo.ep.lastPageRead, isTizenTvBackup) : 0);
        history.push({
          id: h.id,
          mangaId: hMovieId,
          chapterId: h.chapterId,
          date: String(hDate),
          readingTimeSeconds: hSec,
          itemType: 1
        });
        if (mv) {
          watchHistoryEntries.push({
            epKey: episodeKey(mv.id, h.chapterId, chInfo ? chInfo.idx : 0),
            movieId: mv.id,
            movieName: mv.name,
            imageUrl: mv.imageUrl,
            epId: h.chapterId,
            epName: chInfo ? chInfo.ep.name : ('Tập ' + (h.chapterId || 1)),
            epIndex: chInfo ? chInfo.idx : 0,
            timeSec: hSec,
            durationSec: (chInfo && chInfo.ep.durationSec) ? chInfo.ep.durationSec : (chInfo && chInfo.ep.isRead ? Math.max(hSec, 10) : 0),
            completed: chInfo ? Boolean(chInfo.ep.isRead) : false,
            watchedAt: hDate
          });
        }
      }
    }

    if (watchHistoryEntries.length) {
      root.YumiStorage.importWatchHistory(watchHistoryEntries);
    }

    var restoredSettings = false;
    var restoredReposCount = 0;
    if (rawObj.yomihub && typeof rawObj.yomihub === 'object') {
      if (rawObj.yomihub.settings && typeof rawObj.yomihub.settings === 'object' && root.YumiStorage && typeof root.YumiStorage.saveSettings === 'function') {
        root.YumiStorage.saveSettings(rawObj.yomihub.settings);
        restoredSettings = true;
      }
      if (rawObj.yomihub.repos && Array.isArray(rawObj.yomihub.repos.anime) && root.YumiStorage && typeof root.YumiStorage.getExtensionRepos === 'function') {
        var curRepos = root.YumiStorage.getExtensionRepos();
        var seenUrls = {};
        var ri;
        for (ri = 0; ri < curRepos.length; ri++) {
          if (curRepos[ri] && curRepos[ri].url) seenUrls[curRepos[ri].url] = true;
        }
        var inRepos = rawObj.yomihub.repos.anime;
        for (ri = 0; ri < inRepos.length; ri++) {
          var cand = inRepos[ri];
          var candUrl = typeof cand === 'string'
            ? cand
            : ((cand && (cand.jsonUrl || cand.url)) ? String(cand.jsonUrl || cand.url) : '');
          if (!candUrl || seenUrls[candUrl]) continue;
          seenUrls[candUrl] = true;
          curRepos.push({
            id: (cand && cand.id) ? String(cand.id) : ('imported_' + Date.now() + '_' + ri),
            name: (cand && cand.name) ? String(cand.name) : candUrl,
            url: candUrl,
            enabled: (cand && typeof cand.hidden === 'boolean') ? !cand.hidden : true,
            mode: (cand && cand.mode) ? String(cand.mode) : 'imported-backup'
          });
          restoredReposCount++;
        }
        if (restoredReposCount > 0) {
          root.YumiStorage.saveExtensionRepos(curRepos);
        }
      }
    }

    var result = {
      sourceLabel: sourceLabel || 'Tệp .backup YomiHub',
      importedAt: Date.now(),
      movies: movies,
      categories: categories,
      chapters: chapters,
      history: history,
      stats: {
        totalRawMovies: rawItems.length,
        filteredMovies: movies.length,
        ignoredOtherTypes: ignoredCount,
        schemaVersion: extrasMeta.schemaVersion,
        hasYomiExtras: extrasMeta.hasYomiExtras,
        animeReposCount: extrasMeta.animeReposCount,
        extensionsCount: extrasMeta.extensionsCount,
        restoredSettings: restoredSettings,
        restoredReposCount: restoredReposCount,
        formatLabel: extrasMeta.formatLabel
      }
    };

    root.YumiStorage.saveLibrary(result);
    if (root.YumiLogger) {
      root.YumiLogger.info('Backup imported (' + extrasMeta.formatLabel + '): ' + movies.length + ' films, ' + chapters.length + ' eps, ignored ' + ignoredCount);
    }
    return result;
  }

  function importFile(file, onSuccess, onError) {
    if (!file) {
      onError('Chưa chọn tệp sao lưu.');
      return;
    }
    var reader = new FileReader();
    reader.onload = function (ev) {
      try {
        var jsonText = root.YumiArchive.extractJsonText(ev.target.result);
        var parsed = JSON.parse(jsonText);
        var res = importObject(parsed, file.name);
        onSuccess(res);
      } catch (err) {
        var msg = err && err.message ? err.message : String(err);
        if (root.YumiLogger) {
          root.YumiLogger.error('Backup import failed (' + file.name + '): ' + msg);
        }
        onError(msg);
      }
    };
    reader.onerror = function () {
      onError('Không thể đọc tệp từ bộ nhớ thiết bị.');
    };
    reader.readAsArrayBuffer(file);
  }

  function pad2(n) {
    return n < 10 ? ('0' + n) : String(n);
  }

  function exportBackupObject(lib, progressMap, historyList, settings) {
    var safeLib = lib || root.YumiStorage.getLibrary();
    var pMap = progressMap || root.YumiStorage.getProgressMap();
    var hist = Array.isArray(historyList) ? historyList : root.YumiStorage.getWatchHistory();
    var cfg = settings || root.YumiStorage.getSettings();
    var movies = Array.isArray(safeLib.movies) ? safeLib.movies : [];
    var cats = Array.isArray(safeLib.categories) ? safeLib.categories : [];
    var chapters = Array.isArray(safeLib.chapters) ? safeLib.chapters : [];

    var outChapters = [];
    var i;
    for (i = 0; i < chapters.length; i++) {
      var ch = chapters[i];
      var epKey = episodeKey(ch.mangaId, ch.id, i);
      var prog = pMap[epKey];
      outChapters.push({
        id: ch.id,
        mangaId: ch.mangaId,
        name: ch.name,
        url: ch.url,
        dateUpload: ch.dateUpload,
        duration: ch.duration || '00:10',
        isRead: prog ? Boolean(prog.completed) : Boolean(ch.isRead),
        lastPageRead: prog ? String(prog.timeSec || 0) : String(ch.lastPageRead || '0'),
        updatedAt: prog ? prog.updatedAt : (ch.updatedAt || 0),
        subtitleUrl: ch.subtitleUrl || ''
      });
    }

    var outHistory = [];
    for (i = 0; i < hist.length; i++) {
      var h = hist[i];
      if (!h) continue;
      outHistory.push({
        id: i + 1,
        itemType: 1,
        mangaId: h.movieId,
        chapterId: h.epId,
        date: String(h.watchedAt || Date.now()),
        readingTimeSeconds: Number(h.timeSec) || 0
      });
    }

    var reposList = (root.YumiStorage && typeof root.YumiStorage.getExtensionRepos === 'function')
      ? root.YumiStorage.getExtensionRepos()
      : [];
    var exportRepos = [];
    for (i = 0; i < reposList.length; i++) {
      var rp = reposList[i];
      if (!rp || !rp.url) continue;
      exportRepos.push({
        id: rp.id || ('repo_' + i),
        name: rp.name || rp.url,
        url: rp.url,
        jsonUrl: rp.url,
        hidden: rp.enabled === false,
        mode: rp.mode || 'direct-es5-or-bridge'
      });
    }

    return {
      version: '2',
      manga: movies,
      categories: cats,
      chapters: outChapters,
      history: outHistory,
      yomihub: {
        exportedFrom: 'YumiHub Samsung TV 0.7.4',
        exportedAt: Date.now(),
        filmOnly: true,
        repos: {
          anime: exportRepos
        },
        settings: {
          lang: cfg.lang,
          theme: cfg.theme,
          tvDensity: cfg.tvDensity,
          tvFontScale: cfg.tvFontScale,
          tvHomeStyle: cfg.tvHomeStyle,
          libExtLayout: cfg.libExtLayout,
          showNsfw: cfg.showNsfw,
          dnsPreset: cfg.dnsPreset,
          proxyUrl: cfg.proxyUrl,
          bridgeUrl: cfg.bridgeUrl,
          playbackRate: cfg.playbackRate,
          videoFit: cfg.videoFit,
          seekStepSec: cfg.seekStepSec,
          skipIntroSec: cfg.skipIntroSec,
          markSeenPct: cfg.markSeenPct,
          autoResume: cfg.autoResume,
          autoPlayNext: cfg.autoPlayNext,
          autoServerSwitch: cfg.autoServerSwitch,
          subtitleSize: cfg.subtitleSize,
          subtitleColor: cfg.subtitleColor,
          subtitleBg: cfg.subtitleBg,
          subtitlePos: cfg.subtitlePos,
          subtitleEnabled: cfg.subtitleEnabled,
          subOffsetSec: cfg.subOffsetSec,
          defaultServer: cfg.defaultServer,
          defaultQuality: cfg.defaultQuality
        }
      }
    };
  }

  function createQuickBackup(triggerDownload) {
    var lib = root.YumiStorage.getLibrary();
    var payload = exportBackupObject(lib, null, null, null);
    var jsonStr = JSON.stringify(payload);
    var now = Date.now();
    var d = new Date(now);
    var stamp = String(d.getFullYear()) +
      pad2(d.getMonth() + 1) +
      pad2(d.getDate()) + '-' +
      pad2(d.getHours()) +
      pad2(d.getMinutes());
    var filename = 'YomiHub-TV-0.7.4-quickbackup-' + stamp + '.backup.json';

    var meta = {
      createdAt: now,
      filename: filename,
      moviesCount: payload.manga.length,
      chaptersCount: payload.chapters.length,
      historyCount: payload.history.length,
      bytes: jsonStr.length,
      downloaded: false
    };

    var savedLocal = root.YumiStorage.saveQuickBackup(payload, meta);
    if (triggerDownload !== false) {
      try {
        if (typeof Blob !== 'undefined' && root.URL && typeof root.URL.createObjectURL === 'function') {
          var blob = new Blob([jsonStr], { type: 'application/json;charset=utf-8' });
          var url = root.URL.createObjectURL(blob);
          var a = document.createElement('a');
          a.href = url;
          a.download = filename;
          document.body.appendChild(a);
          a.click();
          document.body.removeChild(a);
          setTimeout(function () {
            try { root.URL.revokeObjectURL(url); } catch (eRev) {}
          }, 1500);
          meta.downloaded = true;
          root.YumiStorage.saveQuickBackup(payload, meta);
        }
      } catch (eDl) {
        meta.downloaded = false;
      }
    }

    if (root.YumiLogger) {
      root.YumiLogger.info('Quick backup created: ' + filename + ' (' + meta.moviesCount + ' films, ' + meta.chaptersCount + ' eps, ' + meta.bytes + ' B, local=' + savedLocal + ')');
    }
    return {
      ok: savedLocal || meta.downloaded,
      meta: meta
    };
  }

  function restoreQuickBackupSnapshot() {
    var snap = root.YumiStorage.getQuickBackup();
    var meta = root.YumiStorage.getQuickBackupMeta();
    if (!snap || typeof snap !== 'object') {
      throw new Error('Chưa có bản sao lưu nhanh nào trong localStorage.');
    }
    return importObject(snap, (meta && meta.filename) ? meta.filename : 'Quick Backup Snapshot');
  }

  root.YumiBackup = {
    isFilmItem: isFilmItem,
    isFilmCategory: isFilmCategory,
    episodeKey: episodeKey,
    importObject: importObject,
    importFile: importFile,
    exportBackupObject: exportBackupObject,
    createQuickBackup: createQuickBackup,
    restoreQuickBackupSnapshot: restoreQuickBackupSnapshot
  };
})(window);
