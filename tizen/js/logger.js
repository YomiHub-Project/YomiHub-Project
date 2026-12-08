/* Pure ES5 Application Logger for YumiHub Samsung TV (localStorage) */
(function (root) {
  'use strict';

  var APP_VERSION = '0.6.8';
  var LOG_STORAGE_KEY = 'yumihub_tv_logs_v1';
  var MAX_ENTRIES = 200;

  function pad2(n) {
    return n < 10 ? ('0' + n) : String(n);
  }

  function formatTimestamp(ms) {
    var d = new Date(ms || Date.now());
    return pad2(d.getDate()) + '/' +
      pad2(d.getMonth() + 1) + '/' +
      d.getFullYear() + ' ' +
      pad2(d.getHours()) + ':' +
      pad2(d.getMinutes()) + ':' +
      pad2(d.getSeconds());
  }

  function detectDeviceLabel() {
    var ua = '';
    try {
      ua = (root.navigator && root.navigator.userAgent) ? String(root.navigator.userAgent) : '';
    } catch (e) {}

    var isTizenEnv = (typeof root.tizen !== 'undefined') || /Tizen/i.test(ua);
    if (isTizenEnv) {
      var model = '';
      try {
        if (root.webapis && root.webapis.productinfo && typeof root.webapis.productinfo.getRealModel === 'function') {
          model = root.webapis.productinfo.getRealModel() || '';
        }
      } catch (e2) {}
      var tizenVerMatch = ua.match(/Tizen\s+([0-9.]+)/i);
      var tizenVer = tizenVerMatch ? ('Tizen ' + tizenVerMatch[1]) : 'Tizen';
      return model ? ('Samsung TV ' + model + ' (' + tizenVer + ')') : ('Samsung TV (' + tizenVer + ')');
    }

    if (/Edg\//i.test(ua)) return 'Browser (Edge)';
    if (/Chrome\//i.test(ua)) return 'Browser (Chrome)';
    if (/Firefox\//i.test(ua)) return 'Browser (Firefox)';
    return 'Browser';
  }

  function readRawLogs() {
    try {
      var raw = root.localStorage.getItem(LOG_STORAGE_KEY);
      if (!raw) return [];
      var parsed = JSON.parse(raw);
      return Array.isArray(parsed) ? parsed : [];
    } catch (e) {
      return [];
    }
  }

  function writeRawLogs(list) {
    try {
      root.localStorage.setItem(LOG_STORAGE_KEY, JSON.stringify(list));
      return true;
    } catch (e) {
      return false;
    }
  }

  function add(level, message) {
    var cleanLevel = String(level || 'INFO').toUpperCase();
    if (cleanLevel !== 'WARN' && cleanLevel !== 'ERROR') cleanLevel = 'INFO';
    var now = Date.now();
    var entry = {
      id: now + '_' + Math.floor(Math.random() * 10000),
      ts: now,
      timeStr: formatTimestamp(now),
      level: cleanLevel,
      version: APP_VERSION,
      device: detectDeviceLabel(),
      message: String(message || '')
    };

    var list = readRawLogs();
    list.unshift(entry);
    if (list.length > MAX_ENTRIES) {
      list = list.slice(0, MAX_ENTRIES);
    }
    writeRawLogs(list);
    return entry;
  }

  function formatLine(entry) {
    if (!entry) return '';
    return '[' + (entry.timeStr || formatTimestamp(entry.ts)) + '][' +
      (entry.level || 'INFO') + '][YH ' +
      (entry.version || APP_VERSION) + ' • ' +
      (entry.device || detectDeviceLabel()) + '] ' +
      (entry.message || '');
  }

  function getAll(levelFilter) {
    var list = readRawLogs();
    if (!levelFilter || levelFilter === 'ALL') return list;
    var out = [];
    var i;
    for (i = 0; i < list.length; i++) {
      if (list[i] && list[i].level === levelFilter) {
        out.push(list[i]);
      }
    }
    return out;
  }

  function clear() {
    try {
      root.localStorage.removeItem(LOG_STORAGE_KEY);
    } catch (e) {}
  }

  root.YumiLogger = {
    APP_VERSION: APP_VERSION,
    LOG_STORAGE_KEY: LOG_STORAGE_KEY,
    detectDeviceLabel: detectDeviceLabel,
    add: add,
    info: function (msg) { return add('INFO', msg); },
    warn: function (msg) { return add('WARN', msg); },
    error: function (msg) { return add('ERROR', msg); },
    formatLine: formatLine,
    getAll: getAll,
    clear: clear
  };
})(window);
