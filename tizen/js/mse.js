/* Pure ES5 MediaSource player for YomiHub Samsung TV.
 * AVPlay opens one address only and cannot read fragmented MP4 on Tizen 3.0. This joins a picture file and a
 * sound file (BiliBili, YouTube) or plays an HLS list of fMP4 pieces in the <video> of the player.
 * Protected films (EXT-X-KEY, encrypted tracks) are left alone. */
(function (root) {
  'use strict';

  var AHEAD = 30;        /* seconds kept ready */
  var BEHIND = 20;       /* seconds kept behind before the memory is freed */
  var HEAD = 65536;
  var sounds = {};       /* picture address -> sound address */
  var lists = {};        /* addresses known to be HLS lists of fMP4 pieces */
  var job = null;

  function supported() {
    return !!(root.MediaSource && root.MediaSource.isTypeSupported && root.MediaSource.isTypeSupported('video/mp4; codecs="avc1.640028,mp4a.40.2"'));
  }

  function register(url, soundUrl) { if (url && soundUrl) sounds[url] = soundUrl; }
  function needs(url) { return supported() && !!(sounds[url] || lists[url]); }

  /* ---- MP4 boxes ---- */

  function u32(b, p) { return ((b[p] << 24) | (b[p + 1] << 16) | (b[p + 2] << 8) | b[p + 3]) >>> 0; }
  function u64(b, p) { return u32(b, p) * 4294967296 + u32(b, p + 4); }
  function tag(b, p) { return String.fromCharCode(b[p], b[p + 1], b[p + 2], b[p + 3]); }

  /* {end: end of moov, sidx: position or -1, sidxEnd} of the first bytes of a file */
  function readHead(b) {
    var out = { end: 0, sidx: -1, sidxEnd: 0, need: 0 };
    var p = 0;
    while (p + 8 <= b.length) {
      var size = u32(b, p);
      var type = tag(b, p + 4);
      if (size === 1) size = p + 16 <= b.length ? u64(b, p + 8) : 0;
      if (size < 8) break;
      if (type === 'moov') out.end = p + size;
      if (type === 'sidx') { out.sidx = p; out.sidxEnd = p + size; }
      if ((type === 'moov' || type === 'sidx') && p + size > b.length) out.need = p + size + 32768;
      if (type === 'moof' || type === 'mdat' || out.sidx >= 0) break;
      p += size;
    }
    return out;
  }

  /* pieces listed by a sidx box: [{from, to, start, end}] */
  function readSidx(b, p, fileEnd) {
    var version = b[p + 8];
    var scale = u32(b, p + 16);
    var q = p + 20;
    var time, offset;
    if (version === 0) { time = u32(b, q); offset = u32(b, q + 4); q += 8; }
    else { time = u64(b, q); offset = u64(b, q + 8); q += 16; }
    var count = (b[q + 2] << 8) | b[q + 3];
    q += 4;
    var at = fileEnd + offset;
    var first = time;
    var out = [];
    var i;
    for (i = 0; i < count; i++, q += 12) {
      if (b[q] & 0x80) return [];
      var size = u32(b, q) & 0x7fffffff;
      var len = u32(b, q + 4);
      out.push({ from: at, to: at + size - 1, start: (time - first) / scale, end: (time - first + len) / scale });
      at += size;
      time += len;
    }
    return out;
  }

  function hex(n) { return ('0' + n.toString(16)).slice(-2); }

  /* codecs named by an init piece; '' when there is one the TV player must not or cannot open */
  function readCodecs(b) {
    var found = [];
    var i, j;
    for (i = 4; i + 4 <= b.length; i++) {
      var c = b[i];
      if (c !== 97 && c !== 101 && c !== 104) continue; /* a e h */
      var name = tag(b, i);
      if (name === 'encv' || name === 'enca') return '';
      if (name === 'avcC' && i + 8 <= b.length) found.push('avc1.' + hex(b[i + 5]) + hex(b[i + 6]) + hex(b[i + 7]));
      else if (name === 'hvcC') return '';
      else if (name === 'esds') {
        var aot = 2;
        for (j = i + 8; j < i + 48 && j + 2 < b.length; j++) {
          if (b[j] !== 5) continue;
          var k = j + 1;
          while (b[k] & 0x80) k++;
          if (b[k] >= 2 && b[k] <= 16) { aot = b[k + 1] >> 3; break; }
        }
        found.push('mp4a.40.' + (aot === 5 || aot === 29 ? aot : 2));
      }
    }
    return found.join(',');
  }

  /* ---- HLS ---- */

  function resolve(base, u) {
    if (/^[a-z]+:/i.test(u)) return u;
    var m = /^([a-z]+:\/\/[^\/?#]+)([^?#]*)/i.exec(base) || ['', '', ''];
    if (u.charAt(0) === '/') return m[1] + u;
    return m[1] + m[2].replace(/[^\/]*$/, '') + u;
  }

  function attr(line, name) {
    var m = new RegExp('(?:^|[:,])' + name + '=(?:"([^"]*)"|([^,]*))').exec(line);
    return m ? (m[1] !== undefined ? m[1] : m[2]) : '';
  }

  /* {master:[{url,band,audio}], audio:{group:url}} or {map, pieces, ended, locked} */
  function readList(text, base) {
    var lines = String(text || '').split(/\r?\n/);
    var out = { master: [], audio: {}, map: null, pieces: [], ended: false, locked: false };
    var time = 0, len = 0, range = null, next = 0, variant = null;
    var i;
    function span(v, start) {
      var p = v.split('@');
      var from = p.length > 1 ? Number(p[1]) : start;
      return { from: from, to: from + Number(p[0]) - 1 };
    }
    for (i = 0; i < lines.length; i++) {
      var l = lines[i].replace(/^\s+|\s+$/g, '');
      if (!l) continue;
      if (l.indexOf('#EXT-X-STREAM-INF') === 0) variant = { band: Number(attr(l, 'BANDWIDTH')) || 0, audio: attr(l, 'AUDIO'), codecs: attr(l, 'CODECS') };
      else if (l.indexOf('#EXT-X-MEDIA:') === 0) {
        if (attr(l, 'TYPE') === 'AUDIO' && attr(l, 'URI')) {
          var g = attr(l, 'GROUP-ID');
          if (!out.audio[g] || attr(l, 'DEFAULT') === 'YES') out.audio[g] = resolve(base, attr(l, 'URI'));
        }
      } else if (l.indexOf('#EXT-X-KEY') === 0) { if (attr(l, 'METHOD') !== 'NONE') out.locked = true; }
      else if (l.indexOf('#EXT-X-MAP') === 0) {
        if (!out.map) { out.map = { url: resolve(base, attr(l, 'URI')) }; if (attr(l, 'BYTERANGE')) { var mr = span(attr(l, 'BYTERANGE'), 0); out.map.from = mr.from; out.map.to = mr.to; } }
      } else if (l.indexOf('#EXTINF:') === 0) len = parseFloat(l.slice(8)) || 0;
      else if (l.indexOf('#EXT-X-BYTERANGE:') === 0) range = l.slice(17);
      else if (l.indexOf('#EXT-X-ENDLIST') === 0) out.ended = true;
      else if (l.charAt(0) !== '#') {
        if (variant) { variant.url = resolve(base, l); out.master.push(variant); variant = null; continue; }
        var piece = { url: resolve(base, l), start: time, end: time + len };
        if (range) { var s = span(range, next); piece.from = s.from; piece.to = s.to; next = s.to + 1; range = null; }
        out.pieces.push(piece);
        time += len;
      }
    }
    return out;
  }

  /* ---- network ---- */

  function get(url, from, to, text, cb) {
    var x = new XMLHttpRequest();
    var over = false;
    function done(err, r) { if (over) return; over = true; cb(err, r); }
    x.open('GET', url, true);
    x.responseType = text ? 'text' : 'arraybuffer';
    x.timeout = 25000;
    if (to !== undefined && to !== null) x.setRequestHeader('Range', 'bytes=' + from + '-' + to);
    x.onload = function () {
      if (x.status !== 200 && x.status !== 206) { done(new Error('HTTP ' + x.status)); return; }
      if (text) { done(null, x.response); return; }
      var b = x.response;
      /* a server without ranges sends the whole file */
      if (x.status === 200 && to && b.byteLength > to - from + 1) b = b.slice(from, to + 1);
      done(null, b);
    };
    x.onerror = function () { done(new Error('network')); };
    x.ontimeout = function () { done(new Error('timeout')); };
    x.send();
    return { stop: function () { over = true; try { x.abort(); } catch (e) {} } };
  }

  /* ---- tracks: {init, codecs, pieces} ---- */

  function fileTrack(url, cb) {
    function read(size, again) {
      get(url, 0, size - 1, false, function (err, buf) {
        if (err) { cb(err); return; }
        var b = new Uint8Array(buf);
        var h = readHead(b);
        if (h.need > size && again) { read(Math.min(h.need, 4194304), false); return; }
        var codecs = h.end && h.end <= b.length ? readCodecs(b.subarray(0, h.end)) : '';
        var pieces = h.sidx >= 0 && h.sidxEnd <= b.length ? readSidx(b, h.sidx, h.sidxEnd) : [];
        if (!codecs || !pieces.length) { cb(new Error('unreadable file')); return; }
        var i;
        for (i = 0; i < pieces.length; i++) pieces[i].url = url;
        cb(null, { init: buf.slice(0, h.end), codecs: codecs, pieces: pieces });
      });
    }
    read(HEAD, true);
  }

  function listTrack(list, cb) {
    if (list.locked || !list.map || !list.pieces.length || !list.ended) { cb(new Error('unsupported list')); return; }
    get(list.map.url, list.map.from, list.map.to, false, function (err, buf) {
      if (err) { cb(err); return; }
      var codecs = readCodecs(new Uint8Array(buf));
      if (!codecs) { cb(new Error('unreadable list')); return; }
      cb(null, { init: buf, codecs: codecs, pieces: list.pieces });
    });
  }

  /* the media lists behind an address: [picture] or [picture, sound] */
  function openList(url, cb) {
    get(url, null, null, true, function (err, text) {
      if (err) { cb(err); return; }
      var l = readList(text, url);
      if (!l.master.length) { cb(null, [l]); return; }
      var ok = l.master.filter(function (v) { return !/hvc1|hev1|av01|vp09/.test(v.codecs); });
      ok.sort(function (a, b) { return b.band - a.band; });
      if (!ok.length) { cb(new Error('no variant')); return; }
      var want = [ok[0].url];
      if (ok[0].audio && l.audio[ok[0].audio]) want.push(l.audio[ok[0].audio]);
      var out = [];
      var left = want.length;
      var failed = false;
      want.forEach(function (u, n) {
        get(u, null, null, true, function (e2, t2) {
          if (failed) return;
          if (e2) { failed = true; cb(e2); return; }
          out[n] = readList(t2, u);
          if (--left === 0) cb(null, out);
        });
      });
    });
  }

  /* true when the address is a list of fMP4 pieces this file can play */
  function check(url, cb) {
    if (!supported()) { cb(false); return; }
    openList(url, function (err, all) {
      var ok = !err && all.every(function (l) { return !!l.map && !l.locked && l.ended && l.pieces.length > 0; });
      if (ok) lists[url] = true;
      cb(ok);
    });
  }

  /* picture or sound on its own: one file, or a list of fMP4 pieces */
  function partTrack(url, cb) {
    if (!/\.m3u8([?#]|$)/i.test(url)) { fileTrack(url, cb); return; }
    openList(url, function (err, all) { if (err) cb(err); else listTrack(all[0], cb); });
  }

  function loadTracks(url, cb) {
    var out = [];
    var left = 2;
    var failed = false;
    function got(n) {
      return function (err, tr) {
        if (failed) return;
        if (err) { failed = true; cb(err); return; }
        out[n] = tr;
        if (--left === 0) cb(null, out);
      };
    }
    if (sounds[url]) {
      partTrack(url, got(0));
      partTrack(sounds[url], got(1));
      return;
    }
    openList(url, function (err, all) {
      if (err) { cb(err); return; }
      left = all.length;
      all.forEach(function (l, n) { listTrack(l, got(n)); });
    });
  }

  /* ---- playing ---- */

  function readyUntil(tr, pos) {
    var r = tr.sb.buffered;
    var i;
    for (i = 0; i < r.length; i++) if (r.start(i) <= pos + 0.5 && r.end(i) > pos) return r.end(i);
    return pos;
  }

  function pieceAt(tr, sec) {
    var i;
    for (i = 0; i < tr.pieces.length; i++) if (tr.pieces[i].end > sec + 0.05) return i;
    return -1;
  }

  function attach(video, url, onError) {
    detach();
    var me = { video: video, tracks: [], over: false, timer: null, url: '' };
    var ms = new root.MediaSource();
    job = me;

    function fail(err) {
      if (me.over) return;
      if (root.YumiLogger) root.YumiLogger.warn('MSE: ' + (err && err.message || err));
      if (job === me) detach();
      onError(err);
    }

    function free(tr, pos) {
      var r = tr.sb.buffered;
      if (!r.length || r.start(0) > pos - BEHIND - 10) return false;
      try { tr.sb.remove(r.start(0), pos - BEHIND); } catch (e) { return false; }
      return true;
    }

    function feed(tr) {
      if (tr.sb.updating || tr.load) return;
      var pos = video.currentTime;
      if (tr.wait) {
        var data = tr.wait;
        try { tr.sb.appendBuffer(data); tr.wait = null; } catch (e) {
          if (e.name !== 'QuotaExceededError') { fail(e); return; }
          free(tr, pos);
        }
        return;
      }
      if (free(tr, pos)) return;
      var until = readyUntil(tr, pos);
      if (until - pos > AHEAD) return;
      var n = pieceAt(tr, until);
      /* a piece may end a little before its written time: do not ask for it twice */
      if (n >= 0 && n === tr.last && until > pos) n = n + 1 < tr.pieces.length ? n + 1 : -1;
      if (n < 0) { tr.done = true; finish(); return; }
      tr.done = false;
      var p = tr.pieces[n];
      tr.at = n;
      tr.load = get(p.url, p.from, p.to, false, function (err, buf) {
        tr.load = null;
        if (me.over) return;
        if (err) {
          tr.bad = (tr.bad || 0) + 1;
          if (tr.bad >= 4) fail(err);
          return;
        }
        tr.bad = 0;
        tr.last = n;
        tr.wait = buf;
        feed(tr);
      });
    }

    function finish() {
      var i;
      if (ms.readyState !== 'open') return;
      for (i = 0; i < me.tracks.length; i++) if (!me.tracks[i].done || me.tracks[i].sb.updating || me.tracks[i].wait) return;
      try { ms.endOfStream(); } catch (e) {}
    }

    function tick() {
      if (me.over) return;
      me.tracks.forEach(feed);
    }

    function seeking() {
      me.tracks.forEach(function (tr) {
        var pos = video.currentTime;
        tr.last = -1;
        tr.done = false;
        /* before the first piece there is only the init part, and that one is always needed */
        var piece = tr.at !== undefined ? tr.pieces[tr.at] : null;
        if (!piece || (pos >= piece.start && pos <= piece.end)) return;
        if (tr.load) { tr.load.stop(); tr.load = null; }
        if (tr.wait !== tr.init) tr.wait = null;
      });
      tick();
    }

    me.stop = function () {
      me.over = true;
      if (me.timer) clearInterval(me.timer);
      video.removeEventListener('seeking', seeking);
      me.tracks.forEach(function (tr) { if (tr.load) tr.load.stop(); tr.wait = null; });
      try { root.URL.revokeObjectURL(me.url); } catch (e) {}
    };

    var opened = false, ready = null;
    function begin() {
      if (me.over || !opened || !ready || me.tracks.length) return;
      var total = 0;
      var i;
      try {
        for (i = 0; i < ready.length; i++) {
          var tr = ready[i];
          var mime = (/avc1/.test(tr.codecs) ? 'video' : 'audio') + '/mp4; codecs="' + tr.codecs + '"';
          if (!root.MediaSource.isTypeSupported(mime)) throw new Error('unsupported ' + mime);
          tr.sb = ms.addSourceBuffer(mime);
          tr.last = -1;
          total = Math.max(total, tr.pieces[tr.pieces.length - 1].end);
        }
        ms.duration = total;
        for (i = 0; i < ready.length; i++) {
          ready[i].wait = ready[i].init;
          ready[i].sb.addEventListener('updateend', tick);
          me.tracks.push(ready[i]);
        }
      } catch (e) { fail(e); return; }
      video.addEventListener('seeking', seeking);
      me.timer = setInterval(tick, 500);
      tick();
    }
    ms.addEventListener('sourceopen', function () { opened = true; begin(); });
    me.url = root.URL.createObjectURL(ms);
    video.src = me.url;
    video.load();
    loadTracks(url, function (err, tracks) {
      if (me.over) return;
      if (err) { fail(err); return; }
      ready = tracks;
      begin();
    });
  }

  function detach() {
    if (!job) return;
    var old = job;
    job = null;
    old.stop();
  }

  root.YumiMse = {
    supported: supported,
    register: register,
    needs: needs,
    check: check,
    attach: attach,
    detach: detach,
    _readHead: readHead,
    _readSidx: readSidx,
    _readCodecs: readCodecs,
    _readList: readList
  };
})(window);
