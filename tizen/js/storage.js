/* Pure ES5 localStorage Manager for YumiHub Samsung TV */
(function (root) {
  'use strict';

  var KEYS = {
    library: 'yumihub_tv_library_v1',
    progress: 'yumihub_tv_progress_v1',
    settings: 'yumihub_tv_settings_v1',
    history: 'yumihub_tv_history_v1'
  };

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
    var isDone = Boolean(completed) || (cleanDur > 0 && cleanTime >= cleanDur - 2);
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

  function getSettings() {
    var s = safeGet(KEYS.settings, {});
    var rate = Number(s && s.playbackRate);
    if (!isFinite(rate) || rate < 0.5 || rate > 2.0) rate = 1.0;
    var subSize = (s && s.subtitleSize) ? String(s.subtitleSize) : 'medium';
    if (subSize !== 'small' && subSize !== 'medium' && subSize !== 'large' && subSize !== 'xlarge') {
      subSize = 'medium';
    }
    var srv = (s && s.defaultServer) ? String(s.defaultServer) : 'auto';
    if (srv !== 'auto' && srv !== 'primary' && srv !== 'lan' && srv !== 'mirror') {
      srv = 'auto';
    }
    return {
      lang: (s && s.lang === 'en') ? 'en' : 'vi',
      playbackRate: rate,
      autoResume: (s && typeof s.autoResume === 'boolean') ? s.autoResume : true,
      subtitleSize: subSize,
      subtitleEnabled: (s && typeof s.subtitleEnabled === 'boolean') ? s.subtitleEnabled : true,
      defaultServer: srv,
      bridgeUrl: (s && s.bridgeUrl) ? String(s.bridgeUrl) : '',
      sortBy: (s && s.sortBy) ? String(s.sortBy) : 'recent'
    };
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
    clearWatchHistory: clearWatchHistory,
    getSettings: getSettings,
    saveSettings: saveSettings,
    clearAll: clearAll
  };
})(window);
