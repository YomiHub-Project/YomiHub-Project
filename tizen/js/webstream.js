/* The film a watch page plays, as an address the player of the TV can open itself: then nothing of the page is left, its adverts
 * included (the same as YomiWebStream in the other versions, overlay/lib/yomihub/player/web_stream.dart).
 * It listens to what the page asks for and to the lists it puts together by itself. Films under DRM stay where they are. */
(function (root) {
  'use strict';

  var FILM = 120, SHORTEST = 60;      /* seconds: a banner of 10 seconds is not a film */
  var CLIP_WAIT = 10000;
  var MAX = 3000000;
  var LIST = /\.(m3u8|m3u)([?#&\/]|$)|\/hls\/|playlist|master|manifest/i;
  var SKIP = /googlesyndication|doubleclick|google-analytics|googletagmanager|(^|[\/._-])(vast|vpaid|preroll|midroll|adserver|ads?)([\/._?-]|$)|\.(jpe?g|png|gif|webp|svg|css|js|woff2?|vtt|srt|ts|m4s|key|mpd)([?#]|$)/i;

  function seconds(text) {
    var re = /#EXTINF:\s*([\d.]+)/g, sum = 0, m;
    while ((m = re.exec(text))) sum += parseFloat(m[1]) || 0;
    return sum;
  }
  function locked(text) {
    return /#EXT-X-(SESSION-)?KEY:[^\n]*(SAMPLE-AES|com\.(apple|widevine|microsoft)|urn:uuid)/i.test(text);
  }
  /* Chromium 47 takes a given "undefined" for a base address, and refuses it */
  function resolve(ref, base) { try { return (base ? new root.URL(ref, base) : new root.URL(ref)).href; } catch (e) { return ''; } }
  /* best quality of a master list; null for a list of parts */
  function variant(text, base) {
    var lines = text.split(/\r?\n/), best = null, most = -1, i, j, m;
    for (i = 0; i < lines.length; i++) {
      if (lines[i].indexOf('#EXT-X-STREAM-INF') !== 0) continue;
      m = /[:,]BANDWIDTH=(\d+)/.exec(lines[i]);
      for (j = i + 1; j < lines.length && (!lines[j].trim() || lines[j].charAt(0) === '#'); j++);
      if (j < lines.length && Number(m ? m[1] : 0) > most) { most = Number(m ? m[1] : 0); best = resolve(lines[j].trim(), base); }
    }
    return best;
  }
  function firstPart(text, base) {
    var lines = text.split(/\r?\n/), i;
    for (i = 0; i < lines.length; i++) if (lines[i].trim() && lines[i].charAt(0) !== '#') return resolve(lines[i].trim(), base);
    return '';
  }

  /* where the first part starts in its file: some hosts keep the film behind a small picture */
  function firstByte(text) {
    var lines = text.split(/\r?\n/), at = 0, i, m;
    for (i = 0; i < lines.length; i++) {
      m = /^#EXT-X-BYTERANGE:\s*\d+@(\d+)/.exec(lines[i]);
      if (m) at = Number(m[1]);
      else if (lines[i].trim() && lines[i].charAt(0) !== '#') return at;
    }
    return 0;
  }

  /* net: read(url, headers, cb(err, text)), open({url|list, base, headers}, cb(err, local)), media(url, headers, cb(ok), first byte) */
  function Finder(net, onFilm) {
    var seen = {}, count = 0, queue = [], busy = false, over = false, clip = null, clipTimer = 0;

    function judge(c, headers, cb) {
      var depth = 0;
      function look(text, base) {
        var next, sec, live;
        if (over) return;
        if (!/^\s*#EXTM3U/.test(text || '') || locked(text)) { cb(0); return; }
        next = variant(text, base);
        if (next) {
          if (++depth > 3) { cb(0); return; }
          net.read(next, headers, function (e, t) { look(e ? '' : t, next); });
          return;
        }
        sec = seconds(text);
        live = text.indexOf('#EXT-X-ENDLIST') < 0;
        if (!firstPart(text, base) || (!live && sec < SHORTEST)) { cb(0); return; }
        net.open(c.text ? { list: c.text, base: c.url, headers: headers } : { url: c.url, headers: headers }, function (e, local) {
          if (over) return;
          if (e) { cb(0); return; }
          net.media(firstPart(text, base), headers, function (ok) { cb(ok ? (live || sec >= FILM ? 2 : 1) : 0, local); }, firstByte(text));
        });
      }
      if (c.text) look(c.text, c.url);
      else net.read(c.url, headers, function (e, t) { look(e ? '' : t, c.url); });
    }

    function work() {
      var c, tries, origin;
      if (busy || over || !queue.length) return;
      busy = true;
      c = queue.shift();
      origin = (/^https?:\/\/[^\/?#]+/i.exec(c.page) || [''])[0];
      tries = [{ Referer: origin + '/', 'User-Agent': c.ua }, { Referer: origin + '/', Origin: origin, 'User-Agent': c.ua }];
      (function next(n) {
        if (over) return;
        if (n >= tries.length) { busy = false; work(); return; }
        judge(c, tries[n], function (kind, local) {
          if (over) return;
          if (!kind) { next(n + 1); return; }
          if (kind === 2) { finish(local, c); return; }
          if (!clip) { clip = [local, c]; clipTimer = setTimeout(function wait() { if (busy) { clipTimer = setTimeout(wait, 1000); return; } finish(clip[0], clip[1]); }, CLIP_WAIT); }
          busy = false;
          work();
        });
      })(0);
    }
    function finish(local, c) { if (over) return; stop(); onFilm(local, c); }
    function stop() { over = true; clearTimeout(clipTimer); queue = []; }

    return {
      tell: function (m) {
        var key = m.text ? m.text.length + m.text.slice(-120) : m.url;
        if (over || seen[key] || count > 80) return;
        if (!m.text && (!/^https?:/i.test(m.url) || SKIP.test(m.url) || !LIST.test(m.url))) return;
        if (m.text && (!/#EXTINF|#EXT-X-STREAM-INF/.test(m.text) || (!/^https?:/i.test(m.url || '') && !/^https?:/i.test(firstPart(m.text, ''))))) return;
        seen[key] = true;
        count++;
        queue.push(m);
        work();
      },
      stop: stop,
      done: function () { return over; }
    };
  }

  /* listens in one window of the page */
  function hook(win, tell) {
    var ua = root.navigator.userAgent;
    function say(url, text) { try { tell({ url: url, text: text || '', page: win.location.href, ua: ua }); } catch (e) {} }
    function full(u) { try { return new win.URL(u, win.document.baseURI).href; } catch (e) { return ''; } }
    function address(u) { u = typeof u === 'string' ? u : (u && (u.url || u.href)) || ''; if (u && LIST.test(u)) say(full(u)); }
    function list(text, from) { if (typeof text === 'string' && text.length < MAX && /^\s*#EXTM3U/.test(text)) say(/^https?:/i.test(from || '') ? from : '', text); }
    function bytes(b, from) {
      var u;
      try {
        u = b.buffer ? new Uint8Array(b.buffer, b.byteOffset, b.byteLength) : new Uint8Array(b);
        if (u.length > 8 && u.length < MAX && u[0] === 35 && u[1] === 69 && u[2] === 88 && u[3] === 84) list(new root.TextDecoder().decode(u), from);
      } catch (e) {}
    }
    function wrap(obj, name, before, after) {
      var own = obj && obj[name];
      if (typeof own !== 'function') return;
      obj[name] = function () {
        var r;
        try { if (before) before(this, arguments); } catch (e) {}
        r = own.apply(this, arguments);
        try { if (after) after(this, r); } catch (e2) {}
        return r;
      };
    }
    if (!win || win.__yhStream) return;
    win.__yhStream = true;
    wrap(win.XMLHttpRequest && win.XMLHttpRequest.prototype, 'open', function (x, a) {
      address('' + a[1]);
      if (x.__yhSeen) return;
      x.__yhSeen = true;
      x.addEventListener('load', function () {
        try {
          if (x.responseType === '' || x.responseType === 'text') list(x.responseText, x.responseURL);
          else if (x.responseType === 'arraybuffer' && x.response) bytes(x.response, x.responseURL);
        } catch (e) {}
      });
    });
    wrap(win, 'fetch', function (s, a) { address(a[0]); });
    if (win.Response) {
      wrap(win.Response.prototype, 'text', null, function (s, r) { r.then(function (t) { list(t, s.url); }, function () {}); });
      wrap(win.Response.prototype, 'arrayBuffer', null, function (s, r) { r.then(function (b) { bytes(b, s.url); }, function () {}); });
    }
    wrap(win.TextDecoder && win.TextDecoder.prototype, 'decode', null, function (s, r) { list(r, ''); });
    /* a list handed to the player as a data: address, known before the film is started */
    wrap(win, 'btoa', function (s, a) { list(a[0], ''); });
    wrap(win, 'atob', null, function (s, r) { list(r, ''); });
    wrap(win.URL, 'createObjectURL', function (s, a) {
      var b = a[0], f;
      if (!b || typeof b.size !== 'number' || b.size < 40 || b.size > MAX || /^(video|audio|image)\//.test(b.type || '')) return;
      f = new root.FileReader();
      f.onload = function () { list(f.result, ''); };
      f.readAsText(b);
    });
  }

  root.YumiStream = { Finder: Finder, hook: hook, _seconds: seconds, _firstByte: firstByte, _variant: variant };
})(window);
