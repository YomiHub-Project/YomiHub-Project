/* Pure ES5 localStorage Manager for YumiHub Samsung TV */
(function (root) {
  'use strict';

  var KEYS = {
    library: 'yumihub_tv_library_v1',
    progress: 'yumihub_tv_progress_v1',
    settings: 'yumihub_tv_settings_v1',
    history: 'yumihub_tv_history_v1',
    quickBackup: 'yumihub_tv_quickbackup_v1',
    quickBackupMeta: 'yumihub_tv_quickbackup_meta_v1',
    extRepos: 'yumihub_tv_ext_repos_v1',
    notifications: 'yumihub_tv_notifications_v1'
  };

  var DEFAULT_REPOS = [
    {
      id: 'yomihub-official-anime',
      name: 'YomiHub Extension Repo (Phim & Điện ảnh)',
      url: 'https://raw.githubusercontent.com/YomiHub-Project/YomiHub-Extension-Repo/main/anime_index.json',
      enabled: true,
      mode: 'direct-es5-or-bridge'
    }
  ];

  var SUGGESTED_REPOS = [
    {
      id: 'yomihub-official-anime',
      name: 'YomiHub Official Repo (anime_index.json)',
      url: 'https://raw.githubusercontent.com/YomiHub-Project/YomiHub-Extension-Repo/main/anime_index.json',
      mode: 'direct-es5-or-bridge'
    },
    {
      id: 'swakshan-anime-json',
      name: 'Swakshan (Film & Movie · Mangayomi JSON)',
      url: 'https://raw.githubusercontent.com/Swakshan/mangayomi-swak-extensions/refs/heads/main/anime_index.json',
      mode: 'direct-es5-or-bridge'
    },
    {
      id: 'mallyd11-anime-json',
      name: 'Mallyd11 (Film & Movie · Mangayomi JSON)',
      url: 'https://raw.githubusercontent.com/Mallyd11/mangayomi-anime-extensions/main/anime_index.json',
      mode: 'direct-es5-or-bridge'
    },
    {
      id: 'lan-bridge-catalog',
      name: 'Cầu nối LAN (ApkBridge /api/catalog)',
      url: 'http://192.168.1.100:8080/api/catalog',
      mode: 'lan-bridge'
    }
  ];

  var MAX_HISTORY = 100;

  function safeGet(key, fallback) {
    try {
      var raw = root.localStorage.getItem(key);
      if (!raw) return fallback;
      return JSON.parse(raw);
    } catch (e) {
      return fallback;
    }
  }

  function safeSet(key, val) {
    try {
      root.localStorage.setItem(key, JSON.stringify(val));
      return true;
    } catch (e) {
      return false;
    }
  }

  function getLibrary() {
    var data = safeGet(KEYS.library, null);
    if (!data || typeof data !== 'object') {
      return {
        sourceLabel: 'Chưa nạp',
        importedAt: 0,
        movies: [],
        categories: [],
        chapters: [],
        history: [],
        stats: { totalRawMovies: 0, filteredMovies: 0, ignoredOtherTypes: 0, formatLabel: '' }
      };
    }
    return data;
  }

  function saveLibrary(libData) {
    return safeSet(KEYS.library, libData);
  }

  function getProgressMap() {
    var map = safeGet(KEYS.progress, {});
    return map && typeof map === 'object' ? map : {};
  }

  function getEpisodeProgress(epKey) {
    if (!epKey) return null;
    var map = getProgressMap();
    return map.hasOwnProperty(epKey) ? map[epKey] : null;
  }

  function saveEpisodeProgress(epKey, timeSec, durationSec, completed) {
    if (!epKey) return null;
    var map = getProgressMap();
    var cleanTime = Math.max(0, Math.floor(Number(timeSec) || 0));
    var cleanDur = Math.max(0, Math.floor(Number(durationSec) || 0));
    var prev = map[epKey] || {};
    var cfg = getSettings();
    var pct = cfg.markSeenPct || 75;
    var reachedThreshold = false;
    if (cleanDur > 0) {
      if (pct >= 100) {
        reachedThreshold = cleanTime >= Math.max(1, cleanDur - 2);
      } else {
        reachedThreshold = (cleanTime / cleanDur) * 100 >= pct;
      }
    }
    var isDone = Boolean(completed) || reachedThreshold;
    map[epKey] = {
      timeSec: isDone && cleanDur > 0 ? cleanDur : cleanTime,
      durationSec: cleanDur || prev.durationSec || 0,
      completed: isDone,
      updatedAt: Date.now()
    };
    safeSet(KEYS.progress, map);
    return map[epKey];
  }

  function countSavedProgress() {
    var map = getProgressMap();
    return Object.keys(map).length;
  }

  function getWatchHistory() {
    var list = safeGet(KEYS.history, []);
    return Array.isArray(list) ? list : [];
  }

  function recordWatchHistory(entry) {
    if (!entry || !entry.movieId) return [];
    var list = getWatchHistory();
    var epKey = entry.epKey || '';
    var clean = {
      epKey: epKey,
      movieId: entry.movieId,
      movieName: entry.movieName || 'Phim YumiHub',
      imageUrl: entry.imageUrl || '',
      epId: entry.epId,
      epName: entry.epName || 'Tập 1',
      epIndex: Number(entry.epIndex) || 0,
      timeSec: Math.max(0, Math.floor(Number(entry.timeSec) || 0)),
      durationSec: Math.max(0, Math.floor(Number(entry.durationSec) || 0)),
      completed: Boolean(entry.completed),
      watchedAt: Number(entry.watchedAt) || Date.now()
    };

    var out = [clean];
    var i;
    for (i = 0; i < list.length; i++) {
      var item = list[i];
      if (!item) continue;
      if (String(item.movieId) === String(clean.movieId) && String(item.epId) === String(clean.epId)) {
        continue;
      }
      out.push(item);
      if (out.length >= MAX_HISTORY) break;
    }
    safeSet(KEYS.history, out);
    return out;
  }

  function importWatchHistory(entries) {
    if (!Array.isArray(entries) || !entries.length) return getWatchHistory();
    var existing = getWatchHistory();
    var seen = {};
    var merged = [];
    var i;
    for (i = 0; i < entries.length; i++) {
      var e = entries[i];
      if (!e || !e.movieId) continue;
      var k = String(e.movieId) + '_' + String(e.epId || e.epIndex || 0);
      if (seen[k]) continue;
      seen[k] = true;
      merged.push(e);
    }
    for (i = 0; i < existing.length; i++) {
      var ex = existing[i];
      if (!ex || !ex.movieId) continue;
      var ek = String(ex.movieId) + '_' + String(ex.epId || ex.epIndex || 0);
      if (seen[ek]) continue;
      seen[ek] = true;
      merged.push(ex);
    }
    merged.sort(function (a, b) {
      return (Number(b.watchedAt) || 0) - (Number(a.watchedAt) || 0);
    });
    if (merged.length > MAX_HISTORY) merged = merged.slice(0, MAX_HISTORY);
    safeSet(KEYS.history, merged);
    return merged;
  }

  function clearWatchHistory() {
    try {
      root.localStorage.removeItem(KEYS.history);
    } catch (e) {}
  }

  function removeWatchHistoryItem(movieId, epId) {
    var list = getWatchHistory();
    var next = [];
    var i;
    var removed = false;
    for (i = 0; i < list.length; i++) {
      var item = list[i];
      if (!removed && String(item.movieId) === String(movieId) && String(item.epId) === String(epId)) {
        removed = true;
        continue;
      }
      next.push(item);
    }
    if (removed) {
      safeSet(KEYS.history, next);
    }
    return removed;
  }

  function setEpisodeCompleted(epKey, durationSec, completed) {
    var map = getProgressMap();
    var prev = map[epKey] || {};
    var dur = Number(durationSec) || Number(prev.durationSec) || 0;
    if (completed) {
      map[epKey] = {
        timeSec: dur > 0 ? dur : (Number(prev.timeSec) || 0),
        durationSec: dur,
        completed: true,
        updatedAt: Date.now()
      };
    } else {
      delete map[epKey];
    }
    safeSet(KEYS.progress, map);
    return map[epKey] || null;
  }

  function estimateStorageBytes() {
    var total = 0;
    var k;
    for (k in KEYS) {
      if (!KEYS.hasOwnProperty(k)) continue;
      try {
        var v = root.localStorage.getItem(KEYS[k]);
        if (v) total += v.length * 2;
      } catch (e) {}
    }
    return total;
  }

  function getWatchStats() {
    var lib = getLibrary();
    var movies = (lib && Array.isArray(lib.movies)) ? lib.movies : [];
    var map = getProgressMap();
    var hist = getWatchHistory();
    var watchedEpisodes = 0;
    var watchSeconds = 0;
    var key;
    for (key in map) {
      if (!map.hasOwnProperty(key)) continue;
      var entry = map[key];
      if (!entry) continue;
      if (entry.completed) watchedEpisodes++;
      watchSeconds += Math.max(0, Number(entry.timeSec) || 0);
    }
    var favCount = 0;
    var i;
    for (i = 0; i < movies.length; i++) {
      if (movies[i] && movies[i].favorite !== false) favCount++;
    }
    return {
      totalMovies: movies.length,
      favoriteCount: favCount,
      watchedEpisodes: watchedEpisodes,
      watchSeconds: Math.round(watchSeconds),
      historyCount: hist.length,
      storageBytes: estimateStorageBytes()
    };
  }

  function getSuggestedRepos() {
    return SUGGESTED_REPOS.slice(0);
  }

  function getSettings() {
    var s = safeGet(KEYS.settings, {});
    var rate = Number(s && s.playbackRate);
    if (!isFinite(rate) || rate < 0.25 || rate > 2.0) rate = 1.0;
    var subSize = (s && s.subtitleSize) ? String(s.subtitleSize) : 'medium';
    if (subSize !== 'small' && subSize !== 'medium' && subSize !== 'large' && subSize !== 'xlarge') {
      subSize = 'medium';
    }
    var subColor = (s && s.subtitleColor) ? String(s.subtitleColor) : 'white';
    if (subColor !== 'white' && subColor !== 'yellow' && subColor !== 'cyan') {
      subColor = 'white';
    }
    var subBg = (s && s.subtitleBg) ? String(s.subtitleBg) : 'dim';
    if (subBg !== 'dim' && subBg !== 'solid' && subBg !== 'none') {
      subBg = 'dim';
    }
    var subPos = (s && s.subtitlePos) ? String(s.subtitlePos) : 'bottom';
    if (subPos !== 'bottom' && subPos !== 'mid' && subPos !== 'high') {
      subPos = 'bottom';
    }
    var videoFit = (s && s.videoFit) ? String(s.videoFit) : 'contain';
    if (videoFit !== 'contain' && videoFit !== 'cover' && videoFit !== 'fill' && videoFit !== 'scale-down') {
      videoFit = 'contain';
    }
    var seekStep = Number(s && s.seekStepSec);
    if (seekStep !== 5 && seekStep !== 10 && seekStep !== 15 && seekStep !== 20 && seekStep !== 30) {
      seekStep = 10;
    }
    var skipIntro = Number(s && s.skipIntroSec);
    if (skipIntro !== 60 && skipIntro !== 85 && skipIntro !== 90 && skipIntro !== 120) {
      skipIntro = 85;
    }
    var markSeenPct = Number(s && s.markSeenPct);
    if (markSeenPct !== 70 && markSeenPct !== 75 && markSeenPct !== 80 && markSeenPct !== 85 && markSeenPct !== 90 && markSeenPct !== 95 && markSeenPct !== 100) {
      markSeenPct = 75;
    }
    var srv = (s && s.defaultServer) ? String(s.defaultServer) : 'auto';
    if (srv !== 'auto' && srv !== 'primary' && srv !== 'lan' && srv !== 'mirror') {
      srv = 'auto';
    }
    var qual = (s && s.defaultQuality) ? String(s.defaultQuality) : 'auto';
    if (qual !== 'auto' && qual !== '1080p' && qual !== '720p' && qual !== '480p' && qual !== '360p') {
      qual = 'auto';
    }
    var subOff = Number(s && s.subOffsetSec);
    if (!isFinite(subOff)) subOff = 0;
    if (subOff < -30) subOff = -30;
    if (subOff > 30) subOff = 30;
    var lang = (s && s.lang) ? String(s.lang) : 'vi';
    if (lang !== 'vi' && lang !== 'en' && lang !== 'ja' && lang !== 'ko' && lang !== 'zh' && lang !== 'fr') {
      lang = 'vi';
    }
    var theme = (s && s.theme) ? String(s.theme) : 'dark';
    if (theme !== 'dark' && theme !== 'oled' && theme !== 'light') {
      theme = 'dark';
    }
    var density = (s && s.tvDensity) ? String(s.tvDensity) : 'comfortable';
    if (density !== 'compact' && density !== 'comfortable' && density !== 'large') {
      density = 'comfortable';
    }
    var fontScale = (s && s.tvFontScale) ? String(s.tvFontScale) : 'normal';
    if (fontScale !== 'normal' && fontScale !== 'large' && fontScale !== 'xlarge') {
      fontScale = 'normal';
    }
    var dnsPreset = (s && s.dnsPreset) ? String(s.dnsPreset) : 'system';
    if (dnsPreset !== 'system' && dnsPreset !== 'cloudflare' && dnsPreset !== 'google' && dnsPreset !== 'quad9' && dnsPreset !== 'adguard') {
      dnsPreset = 'system';
    }
    var homeStyle = (s && s.tvHomeStyle === 'grid') ? 'grid' : 'rows';
    var libExtLayout = (s && s.libExtLayout === 'old') ? 'old' : 'new';
    var showNsfw = (s && typeof s.showNsfw === 'boolean') ? s.showNsfw : false;
    return {
      lang: lang,
      theme: theme,
      tvDensity: density,
      tvFontScale: fontScale,
      tvHomeStyle: homeStyle,
      libExtLayout: libExtLayout,
      showNsfw: showNsfw,
      dnsPreset: dnsPreset,
      proxyUrl: (s && s.proxyUrl) ? String(s.proxyUrl) : '',
      playbackRate: rate,
      videoFit: videoFit,
      seekStepSec: seekStep,
      skipIntroSec: skipIntro,
      markSeenPct: markSeenPct,
      autoResume: (s && typeof s.autoResume === 'boolean') ? s.autoResume : true,
      autoPlayNext: (s && typeof s.autoPlayNext === 'boolean') ? s.autoPlayNext : true,
      autoServerSwitch: (s && typeof s.autoServerSwitch === 'boolean') ? s.autoServerSwitch : true,
      subtitleSize: subSize,
      subtitleColor: subColor,
      subtitleBg: subBg,
      subtitlePos: subPos,
      subtitleEnabled: (s && typeof s.subtitleEnabled === 'boolean') ? s.subtitleEnabled : true,
      subOffsetSec: subOff,
      defaultServer: srv,
      defaultQuality: qual,
      bridgeUrl: (s && s.bridgeUrl) ? String(s.bridgeUrl) : '',
      sortBy: (s && s.sortBy) ? String(s.sortBy) : 'recent',
      sortDir: (s && s.sortDir === 'asc') ? 'asc' : 'desc'
    };
  }

  function saveQuickBackup(payload, meta) {
    var okData = safeSet(KEYS.quickBackup, payload);
    var okMeta = safeSet(KEYS.quickBackupMeta, meta);
    return okData && okMeta;
  }

  function getQuickBackup() {
    return safeGet(KEYS.quickBackup, null);
  }

  function getQuickBackupMeta() {
    return safeGet(KEYS.quickBackupMeta, null);
  }

  function getExtensionRepos() {
    var list = safeGet(KEYS.extRepos, null);
    if (Array.isArray(list) && list.length) return list;
    return DEFAULT_REPOS.slice(0);
  }

  function saveExtensionRepos(list) {
    if (!Array.isArray(list)) return false;
    return safeSet(KEYS.extRepos, list);
  }

  function saveSettings(partial) {
    var cur = getSettings();
    var k;
    for (k in partial) {
      if (partial.hasOwnProperty(k)) {
        cur[k] = partial[k];
      }
    }
    return safeSet(KEYS.settings, cur);
  }

  function getNotifications() {
    var list = safeGet(KEYS.notifications, null);
    var seed = [
      {
        id: 'notif_welcome_076',
        title: 'YumiHub TV 0.7.6',
        body: 'Phiên bản v0.7.6: phát hành cùng YomiHub 0.7.6, đổi kích thước lưới ngay trong Thư viện/Duyệt và điều hướng bằng điều khiển TV mượt hơn.',
        targetTab: 'library',
        createdAt: Date.now(),
        read: false
      }
    ];
    if (Array.isArray(list)) {
      /* after an update the notice of the old version gives way to the one of this version */
      var i;
      for (i = 0; i < list.length; i++) {
        if (list[i] && /^notif_welcome_/.test(list[i].id) && list[i].id !== seed[0].id) {
          list[i] = seed[0];
          safeSet(KEYS.notifications, list);
          break;
        }
      }
      return list;
    }
    safeSet(KEYS.notifications, seed);
    return seed;
  }

  function addNotification(entry) {
    if (!entry || !entry.title) return getNotifications();
    var list = getNotifications();
    var item = {
      id: entry.id || ('n_' + Date.now() + '_' + Math.floor(Math.random() * 1000)),
      title: String(entry.title),
      body: String(entry.body || ''),
      targetTab: entry.targetTab || '',
      createdAt: Number(entry.createdAt) || Date.now(),
      read: Boolean(entry.read)
    };
    list.unshift(item);
    if (list.length > 50) list = list.slice(0, 50);
    safeSet(KEYS.notifications, list);
    return list;
  }

  function markNotificationRead(id) {
    var list = getNotifications();
    var i;
    var changed = false;
    for (i = 0; i < list.length; i++) {
      if (list[i] && String(list[i].id) === String(id) && !list[i].read) {
        list[i].read = true;
        changed = true;
      }
    }
    if (changed) safeSet(KEYS.notifications, list);
    return list;
  }

  function markAllNotificationsRead() {
    var list = getNotifications();
    var i;
    for (i = 0; i < list.length; i++) {
      if (list[i]) list[i].read = true;
    }
    safeSet(KEYS.notifications, list);
    return list;
  }

  function clearNotifications() {
    safeSet(KEYS.notifications, []);
    return [];
  }

  function clearAll() {
    try {
      root.localStorage.removeItem(KEYS.library);
      root.localStorage.removeItem(KEYS.progress);
      root.localStorage.removeItem(KEYS.history);
    } catch (e) {}
  }

  root.YumiStorage = {
    KEYS: KEYS,
    getLibrary: getLibrary,
    saveLibrary: saveLibrary,
    getProgressMap: getProgressMap,
    getEpisodeProgress: getEpisodeProgress,
    saveEpisodeProgress: saveEpisodeProgress,
    countSavedProgress: countSavedProgress,
    getWatchHistory: getWatchHistory,
    recordWatchHistory: recordWatchHistory,
    importWatchHistory: importWatchHistory,
    removeWatchHistoryItem: removeWatchHistoryItem,
    clearWatchHistory: clearWatchHistory,
    setEpisodeCompleted: setEpisodeCompleted,
    getWatchStats: getWatchStats,
    estimateStorageBytes: estimateStorageBytes,
    getSettings: getSettings,
    saveSettings: saveSettings,
    saveQuickBackup: saveQuickBackup,
    getQuickBackup: getQuickBackup,
    getQuickBackupMeta: getQuickBackupMeta,
    getExtensionRepos: getExtensionRepos,
    saveExtensionRepos: saveExtensionRepos,
    getSuggestedRepos: getSuggestedRepos,
    getNotifications: getNotifications,
    addNotification: addNotification,
    markNotificationRead: markNotificationRead,
    markAllNotificationsRead: markAllNotificationsRead,
    clearNotifications: clearNotifications,
    clearAll: clearAll
  };
})(window);
