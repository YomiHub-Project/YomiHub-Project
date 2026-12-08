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

  function parseLastPageToSec(val) {
    if (val === null || typeof val === 'undefined' || val === '') return 0;
    var num = Number(val);
    if (!isFinite(num) || num <= 0) return 0;
    if (num > 86400) {
      return Math.floor(num / 1000);
    }
    return Math.floor(num);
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
      var cleanImg = (item.imageUrl && (String(item.imageUrl).indexOf('http') === 0 || String(item.imageUrl).indexOf('data:') === 0))
        ? item.imageUrl
        : makeFallbackPoster(item.name);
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
          forItemType: 1
        });
      }
    }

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
      var ep = {
        id: epId,
        mangaId: targetMovieId,
        name: ch.name || ('Tập ' + (idxForMovie + 1)),
        url: epUrl,
        dateUpload: ch.dateUpload || String(Date.now()),
        duration: ch.duration || '00:10',
        isRead: Boolean(ch.isRead),
        lastPageRead: ch.lastPageRead || '0',
        updatedAt: ch.updatedAt || 0,
        subtitleUrl: ch.subtitleUrl || ''
      };
      chapters.push(ep);
      chapterMap[String(epId)] = { ep: ep, idx: idxForMovie };

      var epKey = episodeKey(ep.mangaId, ep.id, idxForMovie);
      var sec = parseLastPageToSec(ep.lastPageRead);
      if ((sec > 0 || ep.isRead) && !root.YumiStorage.getEpisodeProgress(epKey)) {
        root.YumiStorage.saveEpisodeProgress(epKey, sec, ep.isRead ? Math.max(sec, 10) : 10, ep.isRead);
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
        var hSec = Number(h.readingTimeSeconds) || (chInfo ? parseLastPageToSec(chInfo.ep.lastPageRead) : 0);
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
            durationSec: chInfo && chInfo.ep.isRead ? Math.max(hSec, 10) : 10,
            completed: chInfo ? Boolean(chInfo.ep.isRead) : false,
            watchedAt: hDate
          });
        }
      }
    }

    if (watchHistoryEntries.length) {
      root.YumiStorage.importWatchHistory(watchHistoryEntries);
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

  root.YumiBackup = {
    isFilmItem: isFilmItem,
    isFilmCategory: isFilmCategory,
    episodeKey: episodeKey,
    importObject: importObject,
    importFile: importFile
  };
})(window);
