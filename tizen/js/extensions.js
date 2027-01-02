/* Runs the film extensions on the TV itself. Pure ES5.
 *
 * bridge  : the web service in service/bridge.js (loopback HTTP server) loads pages and streams with the headers
 *           a source needs; the web runtime can not set Referer, User-Agent or Cookie.
 * workers : each source runs in its own Web Worker (ext/host.js), so a slow page never blocks the remote control
 *           and a source that hangs can be stopped.
 * sources : ext/index.json + ext/src/*.js are the ES5 builds shipped with the app; a newer version from an
 *           extension repo is used when this TV can run it. */
(function (root) {
  'use strict';

  var PORTS = [18474, 18475, 18476];
  var SERVICE_SUFFIX = '.BridgeService';
  var KEY_TOKEN = 'yumihub_tv_bridge_token_v1';
  var KEY_PREFS = 'yumihub_tv_ext_prefs_v1';
  var KEY_USED = 'yumihub_tv_ext_used_v1';
  var MAX_WORKERS = 2;
  var LOAD_TIMEOUT = 30000;
  var CALL_TIMEOUT = 90000;

  var bridge = { base: '', info: null, waiting: null, dns: '' };
  var bundled = null;
  var remote = {};
  var workers = {};
  var order = [];
  var hostUrl = '';
  var imageCache = {};

  function log(level, msg) {
    if (root.YumiLogger && typeof root.YumiLogger[level] === 'function') root.YumiLogger[level](msg);
  }

  function readStore(key, fallback) {
    try {
      var v = JSON.parse(root.localStorage.getItem(key) || 'null');
      return v === null ? fallback : v;
    } catch (e) { return fallback; }
  }

  function writeStore(key, value) {
    try { root.localStorage.setItem(key, JSON.stringify(value)); return true; } catch (e) { return false; }
  }

  function xhrJson(method, url, body, timeout, cb) {
    var done = false;
    function finish(err, v) {
      if (done) return;
      done = true;
      cb(err, v);
    }
    try {
      var xhr = new XMLHttpRequest();
      xhr.open(method, url, true);
      xhr.timeout = timeout;
      xhr.onload = function () {
        var v = null;
        try { v = JSON.parse(xhr.responseText); } catch (e) {}
        if (v && !v.error && xhr.status >= 200 && xhr.status < 300) finish(null, v);
        else finish(new Error((v && v.error) || ('HTTP ' + xhr.status)));
      };
      xhr.onerror = function () { finish(new Error('Không kết nối được')); };
      xhr.ontimeout = function () { finish(new Error('Hết thời gian chờ')); };
      xhr.send(body === null || body === undefined ? null : JSON.stringify(body));
    } catch (eX) { finish(eX); }
  }

  /* ext/ files of the app package: file:// answers with status 0 */
  function readLocal(path, cb) {
    var done = false;
    function finish(err, v) {
      if (done) return;
      done = true;
      cb(err, v);
    }
    try {
      var xhr = new XMLHttpRequest();
      xhr.open('GET', path, true);
      xhr.onload = function () {
        if ((xhr.status === 0 || (xhr.status >= 200 && xhr.status < 300)) && xhr.responseText) finish(null, xhr.responseText);
        else finish(new Error('Thiếu tệp ' + path));
      };
      xhr.onerror = function () { finish(new Error('Thiếu tệp ' + path)); };
      xhr.send();
    } catch (e) { finish(e); }
  }

  /* ---- bridge ---- */

  function getToken() {
    var tok = '';
    try { tok = root.localStorage.getItem(KEY_TOKEN) || ''; } catch (e) {}
    if (/^[0-9a-f]{32}$/.test(tok)) return tok;
    var bytes = new Uint8Array(16);
    root.crypto.getRandomValues(bytes);
    tok = '';
    var i;
    for (i = 0; i < 16; i++) tok += (bytes[i] < 16 ? '0' : '') + bytes[i].toString(16);
    try { root.localStorage.setItem(KEY_TOKEN, tok); } catch (e2) {}
    return tok;
  }

  function launchService() {
    try {
      var tz = root.tizen;
      if (!tz || !tz.application) return false;
      var pkg = tz.application.getCurrentApplication().appInfo.packageId;
      tz.application.launchAppControl(
        new tz.ApplicationControl('http://tizen.org/appcontrol/operation/service'),
        pkg + SERVICE_SUFFIX,
        function () { log('info', '[Cầu mạng] Đã gọi dịch vụ'); },
        function (e) { log('error', '[Cầu mạng] Không mở được dịch vụ: ' + (e && (e.message || e.name))); }
      );
      return true;
    } catch (e) {
      log('error', '[Cầu mạng] Không mở được dịch vụ: ' + (e && (e.message || e.name)));
      return false;
    }
  }

  function claim(cb) {
    var token = getToken();
    var left = PORTS.length;
    var ok = false;
    var refused = false;
    var i;
    for (i = 0; i < PORTS.length; i++) {
      (function (port) {
        var base = 'http://127.0.0.1:' + port;
        xhrJson('POST', base + '/claim', { token: token }, 3000, function (err, info) {
          left--;
          if (!err && info && info.ok && !ok) {
            ok = true;
            bridge.base = base;
            bridge.info = info;
            cb(null, info);
            return;
          }
          if (err && err.message === 'forbidden') refused = true;
          if (!ok && left === 0) cb(new Error(refused ? 'Cầu mạng đang bận, mở lại app sau ít phút' : 'Cầu mạng của TV chưa chạy'));
        });
      })(PORTS[i]);
    }
  }

  function applyDns(cb) {
    var want = root.YumiStorage ? String(root.YumiStorage.getSettings().dnsPreset || 'system') : 'system';
    if (bridge.dns === want) { cb(); return; }
    xhrJson('POST', bridge.base + '/config?k=' + getToken(), { dns: want }, 3000, function (err) {
      if (!err) bridge.dns = want;
      cb();
    });
  }

  function ensureBridge(cb) {
    function answer(err, info) {
      var list = bridge.waiting || [];
      bridge.waiting = null;
      var i;
      for (i = 0; i < list.length; i++) list[i](err, info);
    }
    if (bridge.waiting) { bridge.waiting.push(cb); return; }
    bridge.waiting = [cb];
    var known = bridge.base;
    if (known) {
      xhrJson('GET', known + '/ping?k=' + getToken(), null, 3000, function (err, info) {
        if (!err) { applyDns(function () { answer(null, info); }); return; }
        bridge.base = '';
        bridge.dns = '';
        begin();
      });
      return;
    }
    begin();

    function begin() {
      claim(function (err, info) {
        if (!err) { applyDns(function () { answer(null, info); }); return; }
        launchService();
        var tries = 0;
        (function again() {
          setTimeout(function () {
            claim(function (e2, info2) {
              if (!e2) {
                log('info', '[Cầu mạng] Sẵn sàng, Node ' + info2.node);
                applyDns(function () { answer(null, info2); });
                return;
              }
              tries++;
              if (tries < 12) again();
              else { log('error', '[Cầu mạng] ' + e2.message); answer(e2); }
            });
          }, tries < 4 ? 400 : 1000);
        })();
      });
    }
  }

  function bridgePost(path, value, timeout, cb) {
    ensureBridge(function (err) {
      if (err) { cb(err); return; }
      xhrJson('POST', bridge.base + path + '?k=' + getToken(), value, timeout, cb);
    });
  }

  /* While the app is open the service must not stop itself. */
  setInterval(function () {
    if (bridge.base && !document.hidden) xhrJson('GET', bridge.base + '/ping?k=' + getToken(), null, 5000, function () {});
  }, 120000);

  /* ---- sources ---- */

  function compareVersions(a, b) {
    var x = String(a || '0').split('.');
    var y = String(b || '0').split('.');
    var i;
    for (i = 0; i < Math.max(x.length, y.length); i++) {
      var d = (parseInt(x[i], 10) || 0) - (parseInt(y[i], 10) || 0);
      if (d) return d;
    }
    return 0;
  }

  var modern = null;
  /* Extension files of the repos use async/await and class fields of ES2020; TVs before 2022 can not read them. */
  function isModernEngine() {
    if (modern === null) {
      try { modern = typeof root.Function('return async function (a) { return a?.b ?? 1; };')() === 'function'; } catch (e) { modern = false; }
    }
    return modern;
  }

  function loadIndex(cb) {
    if (bundled) { cb(null, bundled); return; }
    readLocal('ext/index.json', function (err, text) {
      if (err) { cb(err); return; }
      try { bundled = JSON.parse(text); } catch (e) { cb(e); return; }
      cb(null, bundled);
    });
  }

  function listSources(cb) {
    loadIndex(function (err, base) {
      var map = {};
      var out = [];
      var i;
      var k;
      for (i = 0; i < (base || []).length; i++) map[base[i].id] = base[i];
      for (k in remote) {
        if (!map[k] || compareVersions(remote[k].version, map[k].version) > 0) map[k] = remote[k];
      }
      var used = readStore(KEY_USED, {});
      for (k in map) out.push(map[k]);
      out.sort(function (a, b) {
        var u = (used[b.id] || 0) - (used[a.id] || 0);
        if (u) return u;
        var l = (a.lang === 'vi' ? 0 : 1) - (b.lang === 'vi' ? 0 : 1);
        return l || String(a.name).localeCompare(String(b.name));
      });
      cb(out.length ? null : err, out);
    });
  }

  function findSource(id, cb) {
    listSources(function (err, list) {
      var i;
      for (i = 0; i < (list || []).length; i++) {
        if (String(list[i].id) === String(id)) { cb(null, list[i]); return; }
      }
      cb(err || new Error('Nguồn này không còn trong app'));
    });
  }

  /* Entries of a fetched anime_index.json that this TV can run. */
  function addRepoEntries(entries, repoUrl) {
    var n = 0;
    var i;
    for (i = 0; i < (entries || []).length; i++) {
      var s = entries[i];
      if (!s || !s.id || s.itemType !== 1 || Number(s.sourceCodeLanguage) !== 1) continue;
      var file = s.tvPkgPath ? new root.URL(s.tvPkgPath, repoUrl).href : (isModernEngine() ? s.sourceCodeUrl : '');
      if (!file) continue;
      if (remote[s.id] && compareVersions(remote[s.id].version, s.version) >= 0) continue;
      remote[s.id] = {
        id: s.id, name: s.name, lang: s.lang, version: s.version, baseUrl: s.baseUrl, apiUrl: s.apiUrl || '', iconUrl: s.iconUrl,
        isNsfw: !!s.isNsfw, itemType: 1, dateFormat: s.dateFormat || '', dateFormatLocale: s.dateFormatLocale || '',
        additionalParams: s.additionalParams || '', notes: s.notes || '', codeUrl: file
      };
      n++;
    }
    return n;
  }

  function readCode(src, cb) {
    if (!src.codeUrl) { readLocal('ext/src/' + src.tvFile, cb); return; }
    bridgePost('/fetch', { method: 'GET', url: src.codeUrl }, 40000, function (err, r) {
      if (!err && r.statusCode === 200 && r.body) { cb(null, r.body); return; }
      loadIndex(function (e2, base) {
        var i;
        for (i = 0; i < (base || []).length; i++) {
          if (base[i].id === src.id) { readLocal('ext/src/' + base[i].tvFile, cb); return; }
        }
        cb(err || new Error('Không tải được tiện ích (HTTP ' + r.statusCode + ')'));
      });
    });
  }

  /* ---- workers ---- */

  function getHostUrl(cb) {
    if (hostUrl) { cb(null, hostUrl); return; }
    readLocal('ext/host.js', function (err, text) {
      if (err) { cb(err); return; }
      try { hostUrl = root.URL.createObjectURL(new root.Blob([text], { type: 'application/javascript' })); } catch (e) { cb(e); return; }
      cb(null, hostUrl);
    });
  }

  function stopWorker(id, reason) {
    var w = workers[id];
    if (!w) return;
    delete workers[id];
    var at = order.indexOf(id);
    if (at !== -1) order.splice(at, 1);
    try { w.worker.terminate(); } catch (e) {}
    var k;
    var pending = w.pending;
    w.pending = {};
    for (k in pending) {
      clearTimeout(pending[k].timer);
      pending[k].cb(new Error(reason || 'Đã dừng'));
    }
  }

  function savePref(id, key, value) {
    var all = readStore(KEY_PREFS, {});
    var mine = all[id] || (all[id] = {});
    if (value === null || value === undefined || value === '') delete mine[key];
    else if (JSON.stringify(value).length > 20000) return;
    else mine[key] = value;
    writeStore(KEY_PREFS, all);
  }

  function ask(w, msg, timeout, cb) {
    var id = ++w.seq;
    msg.id = id;
    w.pending[id] = {
      cb: cb,
      timer: setTimeout(function () {
        if (w.pending[id]) stopWorker(w.id, 'Nguồn không trả lời, thử lại sau');
      }, timeout)
    };
    w.worker.postMessage(msg);
  }

  function getWorker(src, cb) {
    var id = String(src.id);
    var w = workers[id];
    if (w) {
      order.splice(order.indexOf(id), 1);
      order.push(id);
      if (w.ready) cb(null, w);
      else w.waiting.push(cb);
      return;
    }
    w = { id: id, worker: null, ready: false, waiting: [cb], pending: {}, seq: 0, info: null };
    /* a stopped worker rejects its calls, so only an idle one makes room */
    var i = 0;
    while (order.length >= MAX_WORKERS && i < order.length) {
      var old = workers[order[i]];
      if (old && old.worker && !Object.keys(old.pending).length) stopWorker(order[i]);
      else i++;
    }
    workers[id] = w;
    order.push(id);

    function finish(err) {
      var list = w.waiting;
      w.waiting = [];
      if (err) stopWorker(id, err.message);
      else w.ready = true;
      var k;
      for (k = 0; k < list.length; k++) list[k](err, w);
    }

    ensureBridge(function (eB) {
      if (eB) { finish(eB); return; }
      getHostUrl(function (eH, url) {
        if (eH) { finish(eH); return; }
        readCode(src, function (eC, code) {
          if (eC) { finish(eC); return; }
          try { w.worker = new root.Worker(url); } catch (eW) { finish(eW); return; }
          w.worker.onmessage = function (ev) {
            var m = ev.data || {};
            if (m.op === 'pref') { savePref(id, m.key, m.value); return; }
            if (m.op === 'log') { log('info', '[' + src.name + '] ' + m.text); return; }
            var p = w.pending[m.id];
            if (!p) return;
            delete w.pending[m.id];
            clearTimeout(p.timer);
            var value = null;
            if (m.ok) {
              try { value = JSON.parse(m.json); } catch (eJ) { p.cb(eJ); return; }
              p.cb(null, value);
            } else p.cb(new Error(m.error));
          };
          w.worker.onerror = function (ev) {
            if (ev && ev.preventDefault) ev.preventDefault();
            log('error', '[' + src.name + '] ' + (ev && ev.message));
          };
          ask(w, {
            op: 'load',
            bridge: { base: bridge.base, token: getToken() },
            source: src,
            prefs: readStore(KEY_PREFS, {})[id] || {},
            code: code
          }, LOAD_TIMEOUT, function (eL, info) {
            if (!eL) w.info = info;
            finish(eL);
          });
        });
      });
    });
  }

  function call(src, method, args, cb) {
    getWorker(src, function (err, w) {
      if (err) { log('error', '[' + src.name + '] Không chạy được nguồn: ' + err.message); cb(err); return; }
      ask(w, { op: 'call', method: method, args: args }, CALL_TIMEOUT, function (e2, value) {
        if (e2) log('error', '[' + src.name + '] ' + method + ': ' + e2.message);
        cb(e2, value, w.info);
      });
    });
  }

  function askOp(src, op, args, cb) {
    getWorker(src, function (err, w) {
      if (err) { cb(err); return; }
      ask(w, { op: op, args: args }, LOAD_TIMEOUT, cb);
    });
  }

  function markUsed(src) {
    var used = readStore(KEY_USED, {});
    used[src.id] = Date.now();
    writeStore(KEY_USED, used);
  }

  function setPreference(src, key, value) {
    savePref(String(src.id), key, value);
    stopWorker(String(src.id));
  }

  /* ---- pictures and streams through the bridge ---- */

  function proxied(url, headers, probe, cb) {
    bridgePost('/open', { url: url, headers: headers || {}, probe: !!probe }, 15000, function (err, r) {
      if (err) cb(err);
      else cb(null, bridge.base + r.path, r);
    });
  }

  /* a playlist written by the source itself (data: address), e.g. for films whose segments hide in pictures */
  function listOf(url) {
    var m = /^data:[^,;]*mpegurl[^,]*;base64,([A-Za-z0-9+\/=]+)$/i.exec(url || '');
    if (!m) return '';
    try { return decodeURIComponent(root.escape(root.atob(m[1]))); } catch (e) { return ''; }
  }
  function playable(url) { return /^https?:/i.test(url || '') || !!listOf(url); }
  function handed(url, headers, probe, cb) {
    var list = listOf(url);
    if (!list) { proxied(url, headers, probe, cb); return; }
    bridgePost('/open', { list: list, headers: headers || {} }, 15000, function (err, r) {
      if (err) cb(err); else cb(null, bridge.base + r.path, r);
    });
  }

  function images(src, urls, cb) {
    var want = [];
    var i;
    for (i = 0; i < urls.length; i++) {
      if (/^https?:/i.test(urls[i] || '') && !imageCache[urls[i]]) want.push(urls[i]);
    }
    function answer() {
      var out = [];
      for (i = 0; i < urls.length; i++) out.push(imageCache[urls[i]] || urls[i]);
      cb(out);
    }
    if (!want.length) { answer(); return; }
    askOp(src, 'headers', [want[0]], function (err, headers) {
      bridgePost('/open', { urls: want, headers: err ? {} : headers }, 15000, function (e2, r) {
        if (!e2 && r.paths) {
          for (i = 0; i < want.length; i++) imageCache[want[i]] = bridge.base + r.paths[i];
        }
        answer();
      });
    });
  }

  function image(src, url, cb) {
    images(src, [url], function (list) { cb(list[0]); });
  }

  /* getVideoList -> servers the player can open: [{id, label, url}] + subtitles [{label, url}] */
  function videos(src, episodeUrl, cb) {
    call(src, 'getVideoList', [episodeUrl], function (err, list) {
      if (err) { cb(err); return; }
      var usable = [];
      var web = [];
      var i;
      for (i = 0; i < (list || []).length; i++) {
        var v = list[i] || {};
        var u = String(v.url || v.originalUrl || '');
        if (/^yhweb:https?:/i.test(u)) {
          if (web.length < 4) web.push({ id: 'web' + web.length, label: String(v.quality || 'Trang web'), url: u, web: true });
          continue;
        }
        if (playable(u)) usable.push(v);
      }
      if (!usable.length) {
        if (web.length) cb(null, { servers: web, subtitles: [], webOnly: true });
        else cb(new Error('Nguồn không trả về máy chủ nào cho tập này'));
        return;
      }
      /* films whose sound is a separate file: joined by js/mse.js, or last and silent where that is missing */
      var canJoin = !!(root.YumiMse && root.YumiMse.supported());
      var soundOf = function (x) {
        var a = (x.audios || []).filter(function (o) { return o && playable(o.file || o.url); });
        var mp4 = a.filter(function (o) { return !/webm|opus/i.test((o.file || o.url) + ' ' + (o.label || '')); });
        return (mp4[0] || a[0] || null);
      };
      var silent = function (x) { return x.audios && x.audios.length && !(canJoin && soundOf(x)) ? 1 : 0; };
      /* the 2017 TVs join H.264 only */
      var foreign = function (x) { return x.audios && x.audios.length && /hevc|h\.?265|av0?1\b|vp0?9/i.test(x.quality || '') ? 1 : 0; };
      var joined = canJoin && usable.some(function (x) { return !!soundOf(x); });
      var height = function (x) { var m = joined && /(\d{3,4})\s*p/i.exec(x.quality || ''); return m ? Math.min(1080, Number(m[1])) : 0; };
      var sorted = usable.map(function (x, n) { return { v: x, n: n }; });
      sorted.sort(function (a, b) { return silent(a.v) - silent(b.v) || foreign(a.v) - foreign(b.v) || height(b.v) - height(a.v) || a.n - b.n; });
      sorted = sorted.slice(0, 24);
      var left = sorted.length;
      var servers = [];
      sorted.forEach(function (it, n) {
        var x = it.v;
        handed(x.url || x.originalUrl, x.headers, true, function (e2, url) {
          var label = String(x.quality || ('Máy chủ ' + (n + 1)));
          if (silent(x)) label += ' (không có tiếng)';
          servers[n] = e2 ? null : { id: 'sv' + n, label: label, url: url };
          var end = function () { left--; if (left === 0) subs(); };
          var snd = !e2 && canJoin ? soundOf(x) : null;
          if (!snd) { end(); return; }
          handed(snd.file || snd.url, snd.headers || x.headers, false, function (e4, soundUrl) {
            if (!e4) root.YumiMse.register(url, soundUrl);
            end();
          });
        });
      });
      function subs() {
        servers = servers.filter(function (s) { return !!s; }).concat(web);
        if (!servers.length) { cb(new Error('Cầu mạng của TV không mở được máy chủ nào')); return; }
        var raw = [];
        sorted.forEach(function (it) {
          (it.v.subtitles || []).forEach(function (s) {
            if (s && /^https?:/i.test(s.file || '') && !raw.some(function (o) { return o.file === s.file; })) raw.push({ file: s.file, label: s.label || '', headers: it.v.headers });
          });
        });
        var vi = function (s) { return /vi[eệ]t|^vi\b|vie/i.test(s.label) ? 0 : 1; };
        raw.sort(function (a, b) { return vi(a) - vi(b); });
        raw = raw.slice(0, 8);
        var wait = raw.length;
        var out = [];
        if (!wait) { cb(null, { servers: servers, subtitles: [] }); return; }
        raw.forEach(function (s, n) {
          proxied(s.file, s.headers, false, function (e3, url) {
            if (!e3) out.push({ n: n, label: s.label, url: url });
            wait--;
            if (wait === 0) {
              out.sort(function (a, b) { return a.n - b.n; });
              cb(null, { servers: servers, subtitles: out });
            }
          });
        });
      }
    });
  }

  /* status and headers of a page, to know whether it may be shown inside the player */
  function pageInfo(url, cb) {
    bridgePost('/fetch', { method: 'GET', url: url, timeout: 12000, headers: { 'User-Agent': root.navigator.userAgent, Accept: 'text/html' } }, 15000, function (err, r) {
      if (err || !r || r.error) cb(err || new Error((r && r.error) || 'HTTP'));
      else cb(null, { statusCode: r.statusCode, headers: r.headers || {} });
    });
  }

  /* text of an address through the bridge, for js/webmodern.js and js/webstream.js */
  function readText(url, headers, cb) {
    bridgePost('/fetch', { method: 'GET', url: url, timeout: 12000, headers: headers }, 15000, function (err, r) {
      if (err || !r || r.error || r.statusCode >= 400) cb(err || new Error((r && r.error) || 'HTTP ' + (r && r.statusCode)));
      else cb(null, String(r.body || ''), r);
    });
  }

  /* what js/webstream.js needs to try a film the way the player would open it */
  var streamNet = {
    read: readText,
    open: function (what, cb) {
      bridgePost('/open', what.list ? { list: what.list, base: what.base, headers: what.headers } : { url: what.url, headers: what.headers, probe: true }, 15000, function (err, r) {
        if (err) cb(err); else cb(null, bridge.base + r.path);
      });
    },
    /* the first part has to be film: a page or a picture in its place cannot be played */
    media: function (url, headers, cb, from) {
      proxied(url, headers, false, function (err, local) {
        var x, done = false;
        function end(ok) { if (done) return; done = true; try { x.abort(); } catch (e) {} cb(ok); }
        if (err) { cb(false); return; }
        x = new root.XMLHttpRequest();
        x.open('GET', local, true);
        x.responseType = 'arraybuffer';
        x.timeout = 15000;
        x.setRequestHeader('Range', 'bytes=' + (from || 0) + '-' + ((from || 0) + 2047));
        x.onload = function () {
          var b = new Uint8Array(x.response || new ArrayBuffer(0));
          var type = String(x.getResponseHeader('content-type') || '');
          var picture = (b[0] === 0x89 && b[1] === 0x50) || (b[0] === 0xff && b[1] === 0xd8 && b[2] === 0xff) || (b[0] === 0x47 && b[1] === 0x49 && b[2] === 0x46);
          end(x.status < 400 && b.length > 16 && b[0] !== 0x3c && !picture && !/html|json/.test(type));
        };
        x.onerror = x.ontimeout = function () { end(false); };
        x.send();
      });
    }
  };

  root.YumiExt = {
    pageInfo: pageInfo,
    read: function (url, page, cb) { readText(url, { Referer: page, 'User-Agent': root.navigator.userAgent }, cb); },
    streamNet: streamNet,
    proxied: proxied,
    ensureBridge: ensureBridge,
    listSources: listSources,
    findSource: findSource,
    addRepoEntries: addRepoEntries,
    call: call,
    videos: videos,
    image: image,
    images: images,
    preferences: function (src, cb) { askOp(src, 'preferences', [], cb); },
    savedPreferences: function (src) { return readStore(KEY_PREFS, {})[String(src.id)] || {}; },
    setPreference: setPreference,
    markUsed: markUsed,
    stop: stopWorker,
    isModernEngine: isModernEngine,
    compareVersions: compareVersions,
    bridgeInfo: function () { return bridge.info; }
  };
})(window);
