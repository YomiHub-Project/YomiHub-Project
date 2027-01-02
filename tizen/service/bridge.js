/* YomiHub TV network bridge.
 *
 * Runs as a Tizen web service (Node.js 4.4.3 on Tizen 3.0), next to the web app. The web runtime can not
 * set Referer / User-Agent / Cookie / Origin on requests and AVPlay can not add Referer to a stream, so the
 * extensions and the player go through this loopback server.
 *
 *   POST /claim              {token}                      -> first caller owns the bridge
 *   GET  /ping?k=                                         -> {ok, node, version}
 *   POST /config?k=          {dns}                        -> resolver choice
 *   POST /fetch?k=           {url, method, headers, body, timeout, follow}
 *                                                         -> {statusCode, url, headers, body}
 *   POST /open?k=            {url, headers, probe}        -> {path} of the proxied stream
 *                            {urls, headers}              -> {paths}, for a page of posters
 *                            {list, base, headers}        -> {path} of a playlist a page put together itself
 *   GET  /s/<token>/<session>/<base64url of the URL>/_.<ext>   the stream itself (HLS playlists rewritten)
 *
 * It listens on 127.0.0.1 only, needs the token everywhere and never connects to loopback or LAN addresses.
 * Keep it plain ES5: this file is also checked by tools/check_es5.mjs.
 */
'use strict';

var http = require('http');
var https = require('https');
var urlLib = require('url');
var zlib = require('zlib');
var dns = require('dns');
var net = require('net');
var crypto = require('crypto');

var VERSION = 1;
var PORTS = [18474, 18475, 18476];
var DEFAULT_UA = 'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/131.0.0.0 Safari/537.36';
var MAX_TEXT = 12 * 1024 * 1024;
var MAX_REDIRECTS = 8;
var CONNECT_WAIT = 4000;
var IDLE_EXIT_MS = 10 * 60 * 1000;

/* DNS over HTTPS servers, reached by IP so that a blocked or rewritten DNS does not matter. */
var DOH = {
  cloudflare: { ip: '1.1.1.1', host: 'cloudflare-dns.com' },
  google: { ip: '8.8.8.8', host: 'dns.google' },
  quad9: { ip: '9.9.9.9', host: 'dns.quad9.net' },
  adguard: { ip: '94.140.14.14', host: 'dns.adguard-dns.com' }
};

var state = {
  token: '',
  dns: 'system',
  allowPrivate: false, /* only the tests turn this on */
  sessions: {},
  sessionSeq: 0,
  jar: {},
  dnsCache: {},
  lastUse: Date.now(),
  server: null,
  timer: null
};

var agentOptions = { keepAlive: true, maxSockets: 12, maxFreeSockets: 4 };
var httpAgent = new http.Agent(agentOptions);
var roots;
try { roots = require('./roots.js'); } catch (eRoots) { roots = undefined; }
var httpsAgent = new https.Agent({ keepAlive: true, maxSockets: 12, maxFreeSockets: 4, ca: roots });

function toBuffer(data, enc) {
  return (Buffer.from && Buffer.from !== Uint8Array.from) ? Buffer.from(data, enc) : new Buffer(data, enc);
}

function b64urlEncode(text) {
  return toBuffer(text, 'utf8').toString('base64').replace(/\+/g, '-').replace(/\//g, '_').replace(/=+$/, '');
}

function b64urlDecode(text) {
  return toBuffer(String(text).replace(/-/g, '+').replace(/_/g, '/'), 'base64').toString('utf8');
}

/* ---- addresses -------------------------------------------------------------------------------------- */

function isPrivateAddress(ip) {
  var p;
  if (net.isIPv6(ip)) {
    var low = ip.toLowerCase();
    if (low.indexOf('::ffff:') === 0 && net.isIPv4(low.slice(7))) return isPrivateAddress(low.slice(7));
    return low === '::1' || low === '::' || /^f[cd]/.test(low) || /^fe[89ab]/.test(low) || low.indexOf('::ffff:') === 0;
  }
  p = ip.split('.');
  p = [Number(p[0]), Number(p[1])];
  return p[0] === 0 || p[0] === 10 || p[0] === 127 || p[0] >= 224 ||
    (p[0] === 100 && p[1] >= 64 && p[1] <= 127) ||
    (p[0] === 169 && p[1] === 254) ||
    (p[0] === 172 && p[1] >= 16 && p[1] <= 31) ||
    (p[0] === 192 && p[1] === 168);
}

function buildDnsQuery(host) {
  var labels = host.split('.');
  var parts = [toBuffer([0, 0, 1, 0, 0, 1, 0, 0, 0, 0, 0, 0])];
  var i;
  for (i = 0; i < labels.length; i++) {
    var l = toBuffer(labels[i], 'ascii');
    parts.push(toBuffer([l.length]), l);
  }
  parts.push(toBuffer([0, 0, 1, 0, 1]));
  return Buffer.concat(parts);
}

function skipDnsName(buf, pos) {
  while (pos < buf.length) {
    var len = buf[pos];
    if (len === 0) return pos + 1;
    if ((len & 0xc0) === 0xc0) return pos + 2;
    pos += len + 1;
  }
  return pos;
}

function parseDnsAnswer(buf) {
  var out = [];
  if (buf.length < 12) return out;
  var qd = buf.readUInt16BE(4);
  var an = buf.readUInt16BE(6);
  var pos = 12;
  var i;
  for (i = 0; i < qd; i++) pos = skipDnsName(buf, pos) + 4;
  for (i = 0; i < an && pos < buf.length; i++) {
    pos = skipDnsName(buf, pos);
    if (pos + 10 > buf.length) break;
    var type = buf.readUInt16BE(pos);
    var len = buf.readUInt16BE(pos + 8);
    pos += 10;
    if (type === 1 && len === 4 && pos + 4 <= buf.length) {
      out.push(buf[pos] + '.' + buf[pos + 1] + '.' + buf[pos + 2] + '.' + buf[pos + 3]);
    }
    pos += len;
  }
  return out;
}

function lookupDoh(name, host, cb) {
  var srv = DOH[name] || DOH.cloudflare;
  var done = false;
  function finish(err, list) {
    if (done) return;
    done = true;
    cb(err, list);
  }
  var q = b64urlFromBuffer(buildDnsQuery(host));
  var req = https.request({
    host: srv.ip,
    servername: srv.host,
    port: 443,
    path: '/dns-query?dns=' + q,
    headers: { Host: srv.host, Accept: 'application/dns-message' },
    agent: httpsAgent
  }, function (res) {
    var chunks = [];
    res.on('data', function (c) { chunks.push(c); });
    res.on('end', function () {
      var list = [];
      if (res.statusCode === 200) {
        try { list = parseDnsAnswer(Buffer.concat(chunks)); } catch (e) { list = []; }
      }
      if (list.length) finish(null, list);
      else finish(new Error('DoH ' + srv.host + ' HTTP ' + res.statusCode + ': no address for ' + host));
    });
    res.on('error', finish);
  });
  req.setTimeout(6000, function () { req.abort(); finish(new Error('DoH timeout')); });
  req.on('error', finish);
  req.end();
}

function b64urlFromBuffer(buf) {
  return buf.toString('base64').replace(/\+/g, '-').replace(/\//g, '_').replace(/=+$/, '');
}

function lookupSystem(host, cb) {
  dns.lookup(host, { family: 4, all: true }, function (err, found) {
    if (!err && found && found.length) { cb(null, found.map(function (a) { return a.address; })); return; }
    dns.lookup(host, function (err2, ip2) {
      if (err2 || !ip2) cb(err2 || new Error('DNS: ' + host));
      else cb(null, [ip2]);
    });
  });
}

/* System DNS first, then DoH when the name does not resolve or resolves to a blocking address (many
 * providers answer 127.0.0.1 for film sites). With a DNS preset chosen, DoH goes first. */
function resolveHost(host, cb) {
  if (net.isIP(host)) { cb(null, host); return; }
  var key = state.dns + '|' + host;
  var hit = state.dnsCache[key];
  if (hit && hit.until > Date.now()) { cb(null, hit.ips[0]); return; }

  function usable(list) {
    var out = (list || []).filter(function (ip) { return state.allowPrivate || !isPrivateAddress(ip); });
    return out.length ? out : null;
  }
  function keep(ips) {
    state.dnsCache[key] = { ips: ips, until: Date.now() + 5 * 60 * 1000 };
    cb(null, ips[0]);
  }
  var preset = !!DOH[state.dns];
  var first = preset ? function (n) { lookupDoh(state.dns, host, n); } : function (n) { lookupSystem(host, n); };
  var second = preset ? function (n) { lookupSystem(host, n); } : function (n) { lookupDoh('cloudflare', host, n); };
  first(function (err, list) {
    var ip = usable(list);
    if (ip) { keep(ip); return; }
    second(function (err2, list2) {
      var ip2 = usable(list2);
      if (ip2) keep(ip2);
      else cb(new Error('Không tìm thấy địa chỉ của ' + host + ' (DNS): ' + ((err && err.message) || (err2 && err2.message) || 'địa chỉ nội bộ')));
    });
  });
}

/* A film host often has several addresses and one of them may be dead: put it last, so that the next request
 * starts with a live one. */
function demoteAddress(host, ip) {
  var hit = state.dnsCache[state.dns + '|' + host];
  if (!hit || hit.ips.length < 2) return 0;
  var at = hit.ips.indexOf(ip);
  if (at !== -1) hit.ips.push(hit.ips.splice(at, 1)[0]);
  return hit.ips.length;
}

/* ---- cookies ---------------------------------------------------------------------------------------- */

function storeCookies(host, list) {
  var i;
  if (!list) return;
  if (!Array.isArray(list)) list = [list];
  for (i = 0; i < list.length; i++) {
    var parts = String(list[i]).split(';');
    var eq = parts[0].indexOf('=');
    if (eq < 1) continue;
    var name = parts[0].slice(0, eq).trim();
    var value = parts[0].slice(eq + 1).trim();
    var domain = host;
    var hostOnly = true;
    var expired = false;
    var j;
    for (j = 1; j < parts.length; j++) {
      var kv = parts[j].trim();
      var low = kv.toLowerCase();
      if (low.indexOf('domain=') === 0) {
        var d = low.slice(7).replace(/^\./, '');
        /* a server may only set cookies for its own domain or a parent with at least two labels */
        if (d && d.indexOf('.') !== -1 && (host === d || host.slice(-(d.length + 1)) === '.' + d)) {
          domain = d;
          hostOnly = false;
        }
      } else if (low.indexOf('max-age=') === 0) {
        if (Number(low.slice(8)) <= 0) expired = true;
      } else if (low.indexOf('expires=') === 0) {
        var when = Date.parse(kv.slice(8));
        if (when && when < Date.now()) expired = true;
      }
    }
    var bag = state.jar[domain] || (state.jar[domain] = {});
    if (expired) delete bag[name];
    else bag[name] = { value: value, hostOnly: hostOnly };
  }
}

function cookieHeader(host, own) {
  var out = {};
  var d;
  var n;
  for (d in state.jar) {
    if (d !== host && host.slice(-(d.length + 1)) !== '.' + d) continue;
    for (n in state.jar[d]) {
      if (state.jar[d][n].hostOnly && d !== host) continue;
      out[n] = state.jar[d][n].value;
    }
  }
  var given = String(own || '').split(';');
  var i;
  for (i = 0; i < given.length; i++) {
    var eq = given[i].indexOf('=');
    if (eq > 0) out[given[i].slice(0, eq).trim()] = given[i].slice(eq + 1).trim();
  }
  var list = [];
  for (n in out) list.push(n + '=' + out[n]);
  return list.join('; ');
}

/* ---- outgoing requests ------------------------------------------------------------------------------- */

function normalizeHeaders(headers) {
  var skip = { host: 1, connection: 1, 'content-length': 1, 'accept-encoding': 1, 'transfer-encoding': 1, 'proxy-connection': 1 };
  var out = {};
  var k;
  for (k in (headers || {})) {
    var v = headers[k];
    if (v === null || v === undefined) continue;
    if (Array.isArray(v)) v = v.join(k.toLowerCase() === 'cookie' ? '; ' : ', ');
    if (skip[k.toLowerCase()]) continue;
    if (!/^[!#$%&'*+.^_`|~0-9A-Za-z-]+$/.test(k)) continue;
    v = String(v).replace(/[\r\n]+/g, ' ');
    /* a header is latin1 on the wire: send other letters as their UTF-8 bytes */
    if (/[^\x00-\xff]/.test(v)) v = toBuffer(v, 'utf8').toString('binary');
    out[k.toLowerCase()] = v;
  }
  if (!out['user-agent']) out['user-agent'] = DEFAULT_UA;
  if (!out.accept) out.accept = '*/*';
  return out;
}

/* Header names as a browser writes them on HTTP/1.1: some sites refuse all-lowercase names. */
function wireName(k) {
  return k.replace(/(^|-)([a-z])/g, function (all, dash, c) { return dash + c.toUpperCase(); });
}

/* opts: {url, method, headers, body(Buffer), timeout, follow, gzip}; cb(err, res, finalUrl, req) */
function request(opts, cb) {
  var redirects = 0;
  var called = false;
  var current = null;
  var currentResponse = null;
  var retryTimer = null;
  var aborted = false;
  var dead = {};
  var headers = normalizeHeaders(opts.headers);

  function finish(err, res, finalUrl) {
    if (aborted) {
      if (res) res.destroy();
      return;
    }
    if (called) {
      if (res) res.resume();
      return;
    }
    called = true;
    cb(err, res, finalUrl);
  }

  function go(target, method, body, retried) {
    if (aborted) return;
    var u = urlLib.parse(target);
    if ((u.protocol !== 'http:' && u.protocol !== 'https:') || !u.hostname) {
      finish(new Error('Địa chỉ không hợp lệ: ' + String(target).slice(0, 120)));
      return;
    }
    if (net.isIP(u.hostname) && isPrivateAddress(u.hostname) && !state.allowPrivate) {
      finish(new Error('Không truy cập địa chỉ nội bộ'));
      return;
    }
    resolveHost(u.hostname, function (err, ip) {
      if (aborted) return;
      if (err) { finish(err); return; }
      var secure = u.protocol === 'https:';
      var h = { Host: u.host };
      var k;
      for (k in headers) h[wireName(k)] = headers[k];
      h['Accept-Encoding'] = opts.gzip ? 'gzip, deflate' : 'identity';
      var ck = cookieHeader(u.hostname, headers.cookie);
      if (ck) h.Cookie = ck;
      if (body && body.length) h['Content-Length'] = body.length;
      else if (method === 'POST' || method === 'PUT' || method === 'PATCH') h['Content-Length'] = 0;
      var ro = {
        host: ip,
        port: u.port || (secure ? 443 : 80),
        path: u.path || '/',
        method: method,
        headers: h,
        agent: retried ? new (secure ? https : http).Agent(secure ? { ca: roots } : {}) : (secure ? httpsAgent : httpAgent)
      };
      if (secure) ro.servername = net.isIP(u.hostname) ? '' : u.hostname;
      var answered = false;
      var retired = false;
      var req;
      try {
        req = (secure ? https : http).request(ro, function (res) {
          if (aborted) { res.destroy(); return; }
          currentResponse = res;
          answered = true;
          storeCookies(u.hostname, res.headers['set-cookie']);
          var loc = res.headers.location;
          if (loc && opts.follow !== false && [301, 302, 303, 307, 308].indexOf(res.statusCode) !== -1) {
            res.resume();
            redirects++;
            if (redirects > MAX_REDIRECTS) { finish(new Error('Chuyển hướng quá nhiều lần')); return; }
            var next = urlLib.resolve(target, toBuffer(loc, 'binary').toString('utf8'));
            var keepBody = res.statusCode === 307 || res.statusCode === 308;
            var m = keepBody || method === 'HEAD' ? method : 'GET';
            if (!keepBody) delete headers['content-type'];
            var nu = urlLib.parse(next);
            if (nu.hostname !== u.hostname) { delete headers.cookie; delete headers.authorization; }
            go(encodeSpaces(next), m, keepBody ? body : null, false);
            return;
          }
          finish(null, res, target);
        });
      } catch (eReq) {
        finish(eReq);
        return;
      }
      current = req;
      var reused = false;
      var spare = null;
      function anew() {
        retired = true;
        req.abort();
        go(target, method, body, true);
      }
      var linked = false;
      var linkTimer = null;
      /* true when another address of the host takes over; nothing has been sent on this one */
      function otherAddress() {
        if (linked || answered || retired || aborted) return false;
        dead[ip] = true;
        if (Object.keys(dead).length >= demoteAddress(u.hostname, ip)) return false;
        retired = true;
        req.abort();
        go(target, method, body, retried);
        return true;
      }
      req.on('socket', function (s) {
        reused = !!s.yhUsed;
        s.yhUsed = true;
        if (reused) linked = true;
        else {
          s.once('connect', function () { linked = true; clearTimeout(linkTimer); });
          linkTimer = setTimeout(otherAddress, CONNECT_WAIT);
        }
        /* a kept-alive connection the server silently dropped never answers: do not wait the whole time for it */
        if (!aborted && reused && !retried && (method === 'GET' || method === 'HEAD')) {
          spare = setTimeout(function () { if (!answered && !aborted && !retired) anew(); }, 8000);
          retryTimer = spare;
        }
      });
      req.on('response', function () { clearTimeout(spare); });
      req.setTimeout(opts.timeout || 25000, function () {
        if (!answered) finish(new Error('Máy chủ không trả lời: ' + u.hostname));
        req.abort();
      });
      req.on('error', function (e) {
        clearTimeout(spare);
        clearTimeout(linkTimer);
        if (retired || otherAddress()) return;
        /* a kept-alive socket that the server closed meanwhile: once more on a fresh one */
        if (!answered && !retried && !aborted && (e.code === 'ECONNRESET' || e.code === 'EPIPE')) {
          go(target, method, body, true);
          return;
        }
        finish(new Error(u.hostname + ': ' + e.message));
      });
      if (body && body.length) req.write(body);
      req.end();
    });
  }

  go(encodeSpaces(String(opts.url || '').trim()), String(opts.method || 'GET').toUpperCase(), opts.body, false);
  return {
    abort: function () {
      if (aborted) return;
      aborted = true;
      clearTimeout(retryTimer);
      if (currentResponse) {
        currentResponse.on('error', function () {});
        try { currentResponse.destroy(); } catch (e) {}
      }
      if (current) { try { current.abort(); } catch (e2) {} }
    }
  };
}

function encodeSpaces(u) {
  return u.replace(/[^\x21-\x7e]+/g, function (s) { return encodeURIComponent(s); });
}

function decoded(res) {
  var enc = String(res.headers['content-encoding'] || '').toLowerCase();
  if (enc.indexOf('gzip') !== -1 || enc.indexOf('deflate') !== -1) {
    var z = zlib.createUnzip();
    res.on('error', function (e) { z.emit('error', e); });
    return res.pipe(z);
  }
  return res;
}

function readAll(res, max, cb) {
  var chunks = [];
  var size = 0;
  var done = false;
  var s = decoded(res);
  function finish(err) {
    if (done) return;
    done = true;
    cb(err, Buffer.concat(chunks));
  }
  s.on('data', function (c) {
    if (done) return;
    size += c.length;
    if (size > max) {
      finish(new Error('Trang quá lớn'));
      res.destroy();
      return;
    }
    chunks.push(c);
  });
  s.on('end', function () { finish(null); });
  s.on('error', finish);
  res.on('aborted', function () { finish(new Error('Kết nối bị ngắt giữa chừng')); });
}

function decodeText(buf, contentType) {
  var m = /charset=["']?([\w-]+)/i.exec(contentType || '');
  var cs = m ? m[1].toLowerCase() : 'utf-8';
  if (cs === 'iso-8859-1' || cs === 'latin1' || cs === 'windows-1252') {
    /* many sites declare latin1 but send UTF-8 */
    var utf = buf.toString('utf8');
    return utf.indexOf('\ufffd') === -1 ? utf : buf.toString('binary');
  }
  return buf.toString('utf8').replace(/^\ufeff/, '');
}

/* ---- streams ---------------------------------------------------------------------------------------- */

function extensionOf(u, fallback) {
  var p = String(u).split(/[?#]/)[0];
  var m = /\.(m3u8|mpd|ts|mp4|m4s|m4a|m4v|aac|mp3|mkv|webm|vtt|srt|key)$/i.exec(p);
  return m ? m[1].toLowerCase() : fallback;
}

function streamPath(sid, target, fallbackExt) {
  return '/s/' + state.token + '/' + sid + '/' + b64urlEncode(target) + '/_.' + extensionOf(target, fallbackExt);
}

/* Film sites splice adverts into the playlist between #EXT-X-DISCONTINUITY lines: the same rules as
 * YomiHlsAdFilter.filterPlaylist (overlay/lib/yomihub/net/chunk_proxy.dart). A live list and one whose key counts on
 * the number of the segment stay as they are, taking segments out would shift both. */
var AD_WORD = /adjump|\/ads?\/|[\/_-]ads?[_-]|quangcao|qc_|advert|\/promo\/|doubleclick/i;
function segmentPlace(abs) {
  var u = urlLib.parse(abs);
  return u.host + '|' + (u.pathname || '').replace(/\/[^\/]*$/, '').replace(/\d+/g, '#');
}
function dropAdverts(lines, base) {
  var header = [], tail = [], blocks = [], places = {};
  var block = null, pending = [], dur = 0, total = 0, main = '', ended = false;
  var i, k, l, at;
  function open() { block = { lines: [], urls: [], places: [], dur: 0 }; blocks.push(block); }
  for (i = 0; i < lines.length; i++) {
    l = lines[i].trim();
    if (!l) continue;
    if (l.indexOf('#EXT-X-STREAM-INF') === 0) return lines;
    if (/^#EXT-X-KEY/.test(l) && !/METHOD=NONE/.test(l) && !/[:,]IV=/.test(l)) return lines;
    if (/^#EXT-X-DISCONTINUITY$/.test(l)) { if (!block || block.urls.length) open(); continue; }
    if (l.indexOf('#EXT-X-ENDLIST') === 0) { ended = true; tail.push(l); continue; }
    if (l.charAt(0) === '#') {
      if (l.indexOf('#EXTINF') === 0) dur = parseFloat(l.slice(8)) || 0;
      if (!block && !pending.length && !/^#(EXTINF|EXT-X-(KEY|MAP|BYTERANGE|PROGRAM-DATE-TIME))/.test(l)) header.push(l); else pending.push(l);
      continue;
    }
    if (!block) open();
    at = urlLib.resolve(base, l);
    block.lines = block.lines.concat(pending, l);
    block.urls.push(at);
    block.places.push(segmentPlace(at));
    block.dur += dur;
    total += dur;
    k = block.places[block.places.length - 1];
    places[k] = (places[k] || 0) + dur;
    pending = [];
    dur = 0;
  }
  if (!ended || blocks.length < 2) return lines;
  for (k in places) if (!main || places[k] > places[main]) main = k;
  var kept = blocks.filter(function (b) {
    var word = b.urls.every(function (u) { return AD_WORD.test(u); });
    /* a folder inside the film's own holds the film as well (KKPhim "convertvN/": 25 s encoded anew) */
    var foreign = b.places.every(function (p) { return p !== main && p.indexOf(main + '/') !== 0; });
    return b.urls.length && !word && !(foreign && b.dur <= 120 && b.dur < total * 0.25);
  });
  if (!kept.length || kept.length === blocks.length) return lines;
  return kept.reduce(function (out, b, n) { return out.concat(n ? ['#EXT-X-DISCONTINUITY'] : [], b.lines); }, header).concat(pending, tail);
}

function rewritePlaylist(text, base, sid) {
  var lines = dropAdverts(text.split(/\r?\n/), base);
  var nextIsVariant = false;
  var i;
  function own(ref, ext) { return streamPath(sid, urlLib.resolve(base, ref), ext); }
  for (i = 0; i < lines.length; i++) {
    var line = lines[i].trim();
    if (!line) continue;
    if (line.charAt(0) === '#') {
      if (line.indexOf('#EXT-X-STREAM-INF') === 0) nextIsVariant = true;
      var ext = /^#EXT-X-(MEDIA|I-FRAME-STREAM-INF)/.test(line) ? 'm3u8' : (/^#EXT-X-KEY|^#EXT-X-SESSION-KEY/.test(line) ? 'key' : 'mp4');
      lines[i] = line.replace(/URI="([^"]+)"/g, function (all, ref) {
        if (/^(data|skd|urn):/i.test(ref)) return all;
        return 'URI="' + own(ref, ext) + '"';
      });
      continue;
    }
    lines[i] = own(line, nextIsVariant ? 'm3u8' : 'ts');
    nextIsVariant = false;
  }
  return lines.join('\n');
}

function rewriteMpd(text, base, sid) {
  return text.replace(/<BaseURL([^>]*)>\s*([^<]+?)\s*<\/BaseURL>/g, function (all, attrs, ref) {
    var plain = ref.replace(/&amp;/g, '&');
    var abs = urlLib.resolve(base, plain);
    if (!/^https?:/i.test(plain) && plain.charAt(0) !== '/') return all;
    var isDir = /\/$/.test(abs.split('?')[0]);
    return '<BaseURL' + attrs + '>' + (isDir
      ? '/s/' + state.token + '/' + sid + '/' + b64urlEncode(abs) + '/'
      : streamPath(sid, abs, 'mp4')) + '</BaseURL>';
  });
}

/* Some hosts hide MPEG-TS segments behind a small fake picture. Returns how many bytes to drop. */
function fakePictureLength(buf) {
  var png = buf.length > 8 && buf[0] === 0x89 && buf[1] === 0x50 && buf[2] === 0x4e;
  var jpg = buf.length > 8 && buf[0] === 0xff && buf[1] === 0xd8 && buf[2] === 0xff;
  var gif = buf.length > 8 && buf[0] === 0x47 && buf[1] === 0x49 && buf[2] === 0x46 && buf[3] === 0x38;
  if (!png && !jpg && !gif) return 0;
  var i;
  for (i = 8; i + 376 < buf.length; i++) {
    if (buf[i] === 0x47 && buf[i + 188] === 0x47 && buf[i + 376] === 0x47) return i;
  }
  return 0;
}

var MIME = {
  m3u8: 'application/vnd.apple.mpegurl', mpd: 'application/dash+xml', ts: 'video/mp2t', mp4: 'video/mp4', m4s: 'video/mp4',
  m4v: 'video/mp4', m4a: 'audio/mp4', aac: 'audio/aac', mp3: 'audio/mpeg', mkv: 'video/x-matroska', webm: 'video/webm',
  vtt: 'text/vtt; charset=utf-8', srt: 'text/plain; charset=utf-8', key: 'application/octet-stream'
};

function serveStream(req, res, parts) {
  /* parts: ['', 's', token, session, encoded URL, name...] */
  var session = state.sessions[parts[3]];
  if (!session) { sendError(res, 404, 'Phiên phát đã hết'); return; }
  session.used = Date.now();
  if (session.list && parts[4] === 'list') {
    var made = toBuffer(rewritePlaylist(session.list, session.base, parts[3]), 'utf8');
    res.writeHead(200, { 'Content-Type': MIME.m3u8, 'Content-Length': made.length, 'Access-Control-Allow-Origin': '*', 'Cache-Control': 'no-cache' });
    res.end(req.method === 'HEAD' ? undefined : made);
    return;
  }
  var target = b64urlDecode(parts[4]);
  var name = parts.slice(5).join('/');
  if (name && name.indexOf('_.') !== 0) {
    /* relative reference of a DASH manifest */
    var q = req.url.indexOf('?');
    target = urlLib.resolve(target, name + (q === -1 ? '' : req.url.slice(q)));
  }
  var ext = extensionOf(name || target, '');
  var headers = {};
  var k;
  for (k in session.headers) headers[k] = session.headers[k];
  /* a whole HLS segment asked as "bytes=0-" is fetched whole, so that a fake picture in front can be cut off */
  if (req.headers.range && !(ext === 'ts' && req.headers.range === 'bytes=0-')) headers.Range = req.headers.range;
  var closed = false;
  var up = request({ url: target, method: req.method, headers: headers, timeout: 30000 }, function (err, r, finalUrl) {
    if (closed) { if (r) r.destroy(); return; }
    if (err) { sendError(res, 502, err.message); return; }
    var type = String(r.headers['content-type'] || '').toLowerCase();
    var isList = ext === 'm3u8' || type.indexOf('mpegurl') !== -1;
    var isMpd = ext === 'mpd' || type.indexOf('dash+xml') !== -1;
    if (r.statusCode >= 400) {
      r.resume();
      sendError(res, r.statusCode, 'Máy chủ phim trả lời HTTP ' + r.statusCode);
      return;
    }
    if (req.method === 'HEAD') {
      r.resume();
      res.writeHead(r.statusCode, streamHeaders(r, isList ? 'm3u8' : ext, type, 0, isList || isMpd));
      res.end();
      return;
    }
    if (isList || isMpd) {
      sendManifest(r, finalUrl, isMpd);
      return;
    }
    /* the first bytes decide: a playlist without the usual name, or a segment behind a fake picture */
    var head = [];
    var size = 0;
    var full = r.statusCode === 200;
    var partial = !!req.headers.range && r.statusCode === 206;
    r.on('data', function sniff(c) {
      head.push(c);
      size += c.length;
      var b = head.length === 1 ? c : Buffer.concat(head);
      var picture = full && b.length > 3 && (b[0] === 0x89 || b[0] === 0xff || (b[0] === 0x47 && b[1] === 0x49));
      if (size < (picture ? 65536 : 16) && !partial) return;
      r.removeListener('data', sniff);
      r.removeListener('end', short);
      start(b);
    });
    function short() { start(Buffer.concat(head), true); }
    r.on('end', short);

    function start(b, ended) {
      if (!partial && b.slice(0, 7).toString('binary') === '#EXTM3U') {
        r.pause();
        sendManifest(r, finalUrl, false, b, ended);
        return;
      }
      var drop = full ? fakePictureLength(b) : 0;
      if (drop) { b = b.slice(drop); type = 'video/mp2t'; }
      res.writeHead(r.statusCode, streamHeaders(r, ext, type, drop, false));
      if (ended) { res.end(b); return; }
      r.pause();
      res.write(b);
      r.pipe(res);
    }
  });

  function sendManifest(r, finalUrl, isMpd, first, ended) {
    function done(err, buf) {
      if (closed) return;
      if (err) { sendError(res, 502, err.message); return; }
      var text = buf.toString('utf8').replace(/^\ufeff/, '');
      var out = isMpd ? rewriteMpd(text, finalUrl, parts[3]) : rewritePlaylist(text, finalUrl, parts[3]);
      if (isMpd && finalUrl !== target) {
        out = out.replace(/(<MPD[^>]*>)/, '$1<BaseURL>/s/' + state.token + '/' + parts[3] + '/' + b64urlEncode(finalUrl) + '/</BaseURL>');
      }
      var body = toBuffer(out, 'utf8');
      res.writeHead(200, {
        'Content-Type': isMpd ? MIME.mpd : MIME.m3u8,
        'Content-Length': body.length,
        'Access-Control-Allow-Origin': '*',
        'Cache-Control': 'no-cache'
      });
      res.end(body);
    }
    if (ended) { done(null, first); return; }
    if (first) r.unshift(first);
    readAll(r, MAX_TEXT, done);
  }

  res.on('close', function () { closed = true; up.abort(); });
}

function streamHeaders(r, ext, type, drop, noLength) {
  var h = { 'Access-Control-Allow-Origin': '*', 'Cache-Control': 'no-cache' };
  var known = MIME[ext];
  /* hosts label segments as pictures or text; the player trusts the label */
  h['Content-Type'] = known && !/^(video|audio)\//.test(type) ? known : (type || known || 'application/octet-stream');
  if (!noLength && r.headers['content-length'] && !r.headers['content-encoding']) h['Content-Length'] = String(Number(r.headers['content-length']) - (drop || 0));
  if (r.headers['content-range']) h['Content-Range'] = r.headers['content-range'];
  if (r.headers['accept-ranges']) h['Accept-Ranges'] = r.headers['accept-ranges'];
  return h;
}

/* ---- server ------------------------------------------------------------------------------------------ */

function sendJson(res, code, value) {
  var body = toBuffer(JSON.stringify(value), 'utf8');
  if (res.headersSent) { res.end(); return; }
  res.writeHead(code, {
    'Content-Type': 'application/json; charset=utf-8',
    'Content-Length': body.length,
    'Access-Control-Allow-Origin': '*',
    'Cache-Control': 'no-store'
  });
  res.end(body);
}

function sendError(res, code, message) { sendJson(res, code, { error: String(message || 'error') }); }

function readJson(req, cb) {
  var chunks = [];
  var size = 0;
  req.on('data', function (c) {
    size += c.length;
    if (size > MAX_TEXT) { req.destroy(); return; }
    chunks.push(c);
  });
  req.on('end', function () {
    var v = null;
    try { v = JSON.parse(Buffer.concat(chunks).toString('utf8')); } catch (e) {}
    cb(v && typeof v === 'object' ? v : null);
  });
}

function sameToken(given) {
  if (!state.token || typeof given !== 'string' || given.length !== state.token.length) return false;
  var diff = 0;
  var i;
  for (i = 0; i < given.length; i++) diff |= given.charCodeAt(i) ^ state.token.charCodeAt(i);
  return diff === 0;
}

function dropOldSessions() {
  var id;
  for (id in state.sessions) {
    if (Date.now() - state.sessions[id].used > 6 * 3600 * 1000) delete state.sessions[id];
  }
}

function handle(req, res) {
  /* A web page opened in the TV browser must not reach the bridge (also stops DNS rebinding). */
  var hostName = String(req.headers.host || '').split(':')[0];
  if ((hostName !== '127.0.0.1' && hostName !== 'localhost') || /^https?:/i.test(req.headers.origin || '')) {
    sendError(res, 403, 'forbidden');
    return;
  }
  var path = req.url.split('?')[0];
  var parts = path.split('/');
  if (parts[1] === 's') {
    if (!sameToken(parts[2])) { sendError(res, 403, 'forbidden'); return; }
    state.lastUse = Date.now();
    if (req.method !== 'GET' && req.method !== 'HEAD') { sendError(res, 405, 'method'); return; }
    serveStream(req, res, parts);
    return;
  }
  if (path === '/claim' && req.method === 'POST') {
    readJson(req, function (v) {
      var t = v && String(v.token || '');
      if (!t || !/^[0-9a-f]{32,64}$/.test(t)) { sendError(res, 400, 'token'); return; }
      if (!state.token) state.token = t;
      if (!sameToken(t)) { sendError(res, 403, 'forbidden'); return; }
      state.lastUse = Date.now();
      sendJson(res, 200, { ok: true, node: process.version, version: VERSION });
    });
    return;
  }
  var query = urlLib.parse(req.url, true).query;
  if (!sameToken(query.k)) { sendError(res, 403, 'forbidden'); return; }
  state.lastUse = Date.now();
  if (path === '/ping') {
    sendJson(res, 200, { ok: true, node: process.version, version: VERSION });
    return;
  }
  if (req.method !== 'POST') { sendError(res, 405, 'method'); return; }
  var clientGone = false;
  res.on('close', function () { clientGone = true; });
  readJson(req, function (v) {
    if (clientGone) return;
    if (!v) { sendError(res, 400, 'json'); return; }
    if (path === '/config') {
      state.dns = DOH[v.dns] ? v.dns : 'system';
      sendJson(res, 200, { ok: true, dns: state.dns });
      return;
    }
    if (path === '/open') {
      openStream(v, res);
      return;
    }
    if (path === '/fetch') {
      var gone = false;
      var up = request({
        url: v.url,
        method: v.method,
        headers: v.headers,
        body: v.body === null || v.body === undefined ? null : toBuffer(String(v.body), 'utf8'),
        timeout: v.timeout,
        follow: v.follow,
        gzip: true
      }, function (err, r, finalUrl) {
        if (gone) { if (r) r.destroy(); return; }
        if (err) { sendJson(res, 200, { error: err.message }); return; }
        if (String(v.method).toUpperCase() === 'HEAD') {
          r.resume();
          sendJson(res, 200, { statusCode: r.statusCode, url: finalUrl, headers: flatHeaders(r.headers), body: '' });
          return;
        }
        readAll(r, MAX_TEXT, function (e2, buf) {
          if (gone) return;
          if (e2) { sendJson(res, 200, { error: e2.message }); return; }
          sendJson(res, 200, {
            statusCode: r.statusCode,
            url: finalUrl,
            headers: flatHeaders(r.headers),
            body: decodeText(buf, r.headers['content-type'])
          });
        });
      });
      res.on('close', function () { gone = true; up.abort(); });
      return;
    }
    sendError(res, 404, 'not found');
  });
}

/* The TV player picks its demuxer from the name in the address, so an address without a known ending is looked at
 * first (probe): playlists named ".txt", ".php"… are common. */
function openStream(v, res) {
  var list = Array.isArray(v.urls) ? v.urls : [v.url];
  var i;
  if (typeof v.list === 'string') {
    if (!/^\s*#EXTM3U/.test(v.list) || (v.base && !/^https?:\/\//i.test(v.base))) { sendError(res, 400, 'Địa chỉ không hợp lệ'); return; }
    dropOldSessions();
    var own = (++state.sessionSeq).toString(36) + crypto.randomBytes(4).toString('hex');
    state.sessions[own] = { headers: v.headers || {}, used: Date.now(), list: v.list, base: String(v.base || '') };
    sendJson(res, 200, { path: '/s/' + state.token + '/' + own + '/list/_.m3u8', ext: 'm3u8' });
    return;
  }
  for (i = 0; i < list.length; i++) {
    list[i] = String(list[i] || '').trim();
    if (!/^https?:\/\//i.test(list[i])) { sendError(res, 400, 'Địa chỉ không hợp lệ'); return; }
  }
  dropOldSessions();
  var sid = (++state.sessionSeq).toString(36) + crypto.randomBytes(4).toString('hex');
  state.sessions[sid] = { headers: v.headers || {}, used: Date.now() };
  if (Array.isArray(v.urls)) {
    sendJson(res, 200, { paths: list.map(function (u) { return streamPath(sid, u, 'jpg'); }) });
    return;
  }
  function answer(ext) { sendJson(res, 200, { path: streamPath(sid, list[0], ext), ext: extensionOf(list[0], ext) }); }
  if (!v.probe || extensionOf(list[0], '')) { answer('mp4'); return; }
  var headers = {};
  var k;
  for (k in state.sessions[sid].headers) headers[k] = state.sessions[sid].headers[k];
  headers.Range = 'bytes=0-1023';
  var answered = false;
  var up = null;
  var timer = setTimeout(function () { once('mp4'); }, 9000);
  res.on('close', function () {
    if (answered) return;
    answered = true;
    clearTimeout(timer);
    delete state.sessions[sid];
    if (up) up.abort();
  });
  up = request({ url: list[0], headers: headers, timeout: 8000 }, function (err, r) {
    if (err) { once('mp4'); return; }
    var type = String(r.headers['content-type'] || '').toLowerCase();
    if (type.indexOf('mpegurl') !== -1) { once('m3u8'); return; }
    if (type.indexOf('dash+xml') !== -1) { once('mpd'); return; }
    r.on('data', function (c) {
      var text = c.toString('binary').replace(/^\xef\xbb\xbf/, '');
      once(text.indexOf('#EXTM3U') === 0 ? 'm3u8' : (text.indexOf('<MPD') !== -1 ? 'mpd' : 'mp4'));
    });
    r.on('end', function () { once('mp4'); });
    r.on('error', function () { once('mp4'); });
  });
  function once(ext) {
    if (answered) return;
    answered = true;
    clearTimeout(timer);
    if (up) up.abort();
    answer(ext);
  }
}

function flatHeaders(h) {
  var out = {};
  var k;
  for (k in h) out[k] = Array.isArray(h[k]) ? h[k].join(', ') : String(h[k]);
  return out;
}

function start(cb) {
  if (state.server) { if (cb) cb(null, state.server.address().port); return; }
  var index = 0;
  var server = http.createServer(function (req, res) {
    try { handle(req, res); } catch (e) { sendError(res, 500, e.message); }
  });
  server.on('error', function (e) {
    index++;
    if (e.code === 'EADDRINUSE' && index < PORTS.length) { server.listen(PORTS[index], '127.0.0.1'); return; }
    state.server = null;
    if (cb) cb(e);
  });
  server.on('listening', function () { if (cb) cb(null, server.address().port); });
  state.server = server;
  server.listen(PORTS[index], '127.0.0.1');
  state.lastUse = Date.now();
  state.timer = setInterval(function () {
    if (Date.now() - state.lastUse > IDLE_EXIT_MS) quit();
  }, 60 * 1000);
}

function stop() {
  if (state.timer) clearInterval(state.timer);
  state.timer = null;
  if (state.server) { try { state.server.close(); } catch (e) {} }
  state.server = null;
}

function quit() {
  stop();
  try { tizen.application.getCurrentApplication().exit(); } catch (e) {}
}

/* One broken film host must not take the bridge down with it. */
process.on('uncaughtException', function (e) {
  try { console.log('YomiHub bridge: ' + (e && e.stack || e)); } catch (e2) {}
});

module.exports.onStart = function () { start(); };
module.exports.onRequest = function () { start(); };
module.exports.onStop = function () { stop(); };
/* for tools/test */
module.exports.start = start;
module.exports.stop = stop;
module.exports.state = state;
module.exports.fakePictureLength = fakePictureLength;
module.exports.parseDnsAnswer = parseDnsAnswer;
module.exports.rewritePlaylist = rewritePlaylist;
module.exports.isPrivateAddress = isPrivateAddress;
