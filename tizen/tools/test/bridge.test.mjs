#!/usr/bin/env node
// Tests service/bridge.js against a small local site. The bridge runs under the Node of the TV when NODE_TV points to
// a Node.js 4.4.3 binary (Tizen 3.0), otherwise under the current Node.
//   NODE_TV=/path/to/node-v4.4.3/bin/node node tools/test/bridge.test.mjs
import http from 'node:http';
import zlib from 'node:zlib';
import path from 'node:path';
import assert from 'node:assert/strict';
import { spawn } from 'node:child_process';
import { fileURLToPath } from 'node:url';

const HERE = path.dirname(fileURLToPath(import.meta.url));
const TOKEN = 'a'.repeat(32);
const ts = Buffer.alloc(188 * 40); for (let i = 0; i < 40; i++) ts[i * 188] = 0x47;
const png = Buffer.concat([Buffer.from([0x89, 0x50, 0x4e, 0x47, 13, 10, 26, 10]), Buffer.alloc(204, 1), ts]);
const film = Buffer.alloc(200000, 7);
const seen = [];
let mute = false; const known = new WeakSet();
const holds = {};
function held(path) {
  const h = {};
  h.started = new Promise(resolve => { h.start = resolve; });
  h.closed = new Promise(resolve => { h.close = resolve; });
  holds[path] = h;
  return h;
}
function deadline(p) {
  let timer;
  return Promise.race([p, new Promise((_, reject) => { timer = setTimeout(() => reject(new Error('upstream did not close')), 3000); })]).finally(() => clearTimeout(timer));
}
function cancelRequest(endpoint, payload) {
  const req = http.request(B + endpoint, { method: 'POST' });
  req.on('error', () => {});
  req.end(JSON.stringify(payload));
  return req;
}
const site = http.createServer((q, r) => {
  seen.push({ url: q.url, h: q.headers, method: q.method });
  const old = known.has(q.socket); known.add(q.socket); if (mute && old) return;
  const send = (code, type, body, h = {}) => { r.writeHead(code, { 'Content-Type': type, 'Content-Length': body.length, ...h }); r.end(body); };
  let m = '';
  q.on('data', c => { m += c; }); q.on('end', () => {
    const p = q.url.split('?')[0];
    if (holds[p]) {
      const h = holds[p];
      r.on('close', h.close);
      if (p === '/hold-body') { r.writeHead(200, { 'Content-Type': 'text/plain' }); r.write('partial'); }
      h.start();
      return;
    }
    if (p === '/echo') return send(200, 'application/json', Buffer.from(JSON.stringify({ h: q.headers, body: m, method: q.method })));
    if (p === '/raw') return send(200, 'application/json', Buffer.from(JSON.stringify(q.rawHeaders)));
    if (p === '/gz') return send(200, 'text/html; charset=utf-8', zlib.gzipSync('<p>Phim tiếng Việt</p>'), { 'Content-Encoding': 'gzip' });
    if (p === '/login') return send(302, 'text/plain', Buffer.from(''), { Location: '/echo', 'Set-Cookie': ['sid=42; Path=/', 'gone=1; Max-Age=0'] });
    if (p === '/loop') return send(302, 'text/plain', Buffer.from(''), { Location: '/loop' });
    if (p === '/list/master.m3u8') return q.headers.referer === 'https://film.example/' ? send(200, 'text/plain', Buffer.from('#EXTM3U\n#EXT-X-MEDIA:TYPE=AUDIO,GROUP-ID="a",URI="audio/a.m3u8"\n#EXT-X-STREAM-INF:BANDWIDTH=1\nlow/index\n')) : send(403, 'text/plain', Buffer.from('no'));
    if (p === '/list/low/index') return send(200, 'text/html', Buffer.from('#EXTM3U\n#EXT-X-KEY:METHOD=AES-128,URI="/key?a=1"\n#EXTINF:4,\n../seg/1.png\n#EXTINF:4,\nhttps://cdn.example/x.ts\n'));
    if (p === '/list/seg/1.png') return send(200, 'image/png', png);
    if (p === '/hidden.php') return send(200, 'text/html', Buffer.from('#EXTM3U\n#EXTINF:4,\na.ts\n'));
    if (p === '/dash/a.mpd') return send(200, 'application/dash+xml', Buffer.from('<MPD><BaseURL>https://cdn.example/v/</BaseURL><SegmentTemplate media="s-$Number$.m4s"/></MPD>'));
    if (p === '/dash/s-1.m4s') return send(200, 'application/octet-stream', Buffer.from('seg1'));
    if (p === '/film.mp4') {
      const g = /bytes=(\d+)-(\d*)/.exec(q.headers.range || '');
      if (!g) return send(200, 'video/mp4', film, { 'Accept-Ranges': 'bytes' });
      const a = +g[1], b = g[2] ? +g[2] : film.length - 1;
      return send(206, 'video/mp4', film.subarray(a, b + 1), { 'Content-Range': `bytes ${a}-${b}/${film.length}` });
    }
    if (p === '/poster') return send(200, 'image/jpeg', Buffer.from([0xff, 0xd8, 0xff, 1, 2, 3]));
    if (p === '/cut') { r.writeHead(200, { 'Content-Length': 100 }); r.write('abc'); return setTimeout(() => r.destroy(), 50); }
    send(404, 'text/plain', Buffer.from('missing'));
  });
});
await new Promise(ok => site.listen(0, '127.0.0.1', ok));
const SITE = `http://127.0.0.1:${site.address().port}`;

const child = spawn(process.env.NODE_TV || process.execPath, ['-e', `var b=require(${JSON.stringify(path.join(HERE, '../../service/bridge.js'))});
var P=b.isPrivateAddress;var bad=['127.0.0.1','10.1.2.3','192.168.1.1','172.16.0.1','169.254.1.1','::1','fe80::1','::ffff:10.0.0.1'].filter(function(x){return !P(x)}).concat(['1.1.1.1','172.32.0.1','2606:4700::1'].filter(P));
if(bad.length)throw new Error('addresses '+bad);
process.on('message',function(m){if(m&&m.ips)b.state.dnsCache['system|'+m.host]={ips:m.ips,until:Date.now()+60000};else b.state.allowPrivate=m});
b.start(function(e,p){console.log('PORT '+(e?e.message:p)+' '+process.version)})`], { stdio: ['ignore', 'pipe', 'inherit', 'ipc'] });
const B = await new Promise((ok, no) => { child.stdout.on('data', d => { const m = /PORT (\d+) (\S+)/.exec(d); if (m) { console.log('bridge on Node', m[2]); ok(`http://127.0.0.1:${m[1]}`); } }); child.on('exit', c => no(new Error('bridge stopped ' + c))); });

const j = async (p, body, headers) => { const r = await fetch(B + p, { method: body ? 'POST' : 'GET', body: body && JSON.stringify(body), headers }); return { status: r.status, v: await r.json() }; };
const get = v => j(`/fetch?k=${TOKEN}`, v).then(r => r.v);
const open = v => j(`/open?k=${TOKEN}`, v).then(r => r.v);
let n = 0; const test = async (name, fn) => { try { await fn(); n++; console.log('ok   ' + name); } catch (e) { process.exitCode = 1; console.log('FAIL ' + name + '\n     ' + e.message); } };

await test('refuses everything before the claim and with a wrong token', async () => {
  assert.equal((await j('/ping?k=')).status, 403);
  assert.equal((await j('/claim', { token: 'short' })).status, 400);
  assert.equal((await j('/claim', { token: TOKEN })).v.ok, true);
  assert.equal((await j('/claim', { token: 'b'.repeat(32) })).status, 403);
  assert.equal((await j('/ping?k=' + 'b'.repeat(32))).status, 403);
  assert.equal((await fetch(`${B}/s/${'b'.repeat(32)}/x/y/_.ts`)).status, 403);
});
await test('refuses web pages', async () => { assert.equal((await j('/ping?k=' + TOKEN, null, { Origin: 'https://evil.example' })).status, 403); });
await test('refuses loopback and LAN targets', async () => { assert.match((await get({ url: SITE + '/echo' })).error, /nội bộ/); });
child.send(true); await new Promise(ok => setTimeout(ok, 100));
await test('sends the headers a browser can not', async () => {
  const h = JSON.parse((await get({ url: SITE + '/echo', headers: { Referer: 'https://a.example/', 'User-Agent': 'X', Origin: 'https://a.example', cookie: 'a=1', Host: 'evil', 'X-Ten': 'Việt' } })).body).h;
  assert.equal(h.referer, 'https://a.example/'); assert.equal(h['user-agent'], 'X'); assert.equal(h.origin, 'https://a.example'); assert.equal(h.cookie, 'a=1'); assert.equal(h.host, SITE.slice(7));
});
await test('writes header names like a browser', async () => { const r = JSON.parse((await get({ url: SITE + '/raw', headers: { referer: 'https://a.example/' } })).body); assert.equal(r[0], 'Host'); assert.ok(r.includes('Referer') && r.includes('User-Agent') && r.includes('Accept-Encoding'), r.join()); });
await test('does not wait for a dead kept-alive connection', async () => { await get({ url: SITE + '/echo' }); mute = true; const t = Date.now(); const r = await get({ url: SITE + '/echo' }); mute = false; assert.equal(r.statusCode, 200, r.error); assert.ok(Date.now() - t < 12000); });
await test('goes on to the next address when one is dead', async () => {
  const port = new URL(SITE).port;
  for (const [host, bad] of [['refused.test', '127.0.0.9'], ['silent.test', '192.0.2.1']]) {
    child.send({ host, ips: [bad, '127.0.0.1'] }); await new Promise(r => setTimeout(r, 100));
    const url = 'http://' + host + ':' + port + '/echo';
    let t = Date.now(); let r = await get({ url, timeout: 12000 }); assert.equal(r.statusCode, 200, r.error); assert.ok(Date.now() - t < 6500, 'too slow');
    t = Date.now(); r = await get({ url, timeout: 12000 }); assert.equal(r.statusCode, 200); assert.ok(Date.now() - t < 1500, 'dead address used again');
  }
});
await test('posts a UTF-8 body', async () => { const r = JSON.parse((await get({ url: SITE + '/echo', method: 'POST', body: 'q=phim lẻ', headers: { 'content-type': 'text/plain' } })).body); assert.equal(r.body, 'q=phim lẻ'); assert.equal(r.method, 'POST'); });
await test('unzips and decodes', async () => { const r = await get({ url: SITE + '/gz' }); assert.equal(r.body, '<p>Phim tiếng Việt</p>'); });
await test('follows redirects with cookies, stops at loops', async () => {
  const r = await get({ url: SITE + '/login' }); assert.equal(r.url, SITE + '/echo'); assert.equal(JSON.parse(r.body).h.cookie, 'sid=42');
  assert.equal((await get({ url: SITE + '/login', follow: false })).statusCode, 302); assert.match((await get({ url: SITE + '/loop' })).error, /Chuyển hướng/);
});
await test('reports a cut page instead of hanging', async () => { assert.ok((await get({ url: SITE + '/cut' })).error); });
await test('cancelling fetch closes an upstream waiting for headers', async () => {
  const h = held('/hold-before');
  const req = cancelRequest('/fetch?k=' + TOKEN, { url: SITE + '/hold-before' });
  try { await deadline(h.started); req.destroy(); await deadline(h.closed); } finally { req.destroy(); }
});
await test('cancelling fetch closes a partially received upstream body', async () => {
  const h = held('/hold-body');
  const req = cancelRequest('/fetch?k=' + TOKEN, { url: SITE + '/hold-body' });
  try {
    await deadline(h.started); await new Promise(resolve => setTimeout(resolve, 200));
    req.destroy(); await deadline(h.closed);
  } finally { req.destroy(); }
});
await test('cancelling an open probe closes the upstream request', async () => {
  const h = held('/hold-probe');
  const req = cancelRequest('/open?k=' + TOKEN, { url: SITE + '/hold-probe', probe: true });
  try { await deadline(h.started); req.destroy(); await deadline(h.closed); } finally { req.destroy(); }
});
await test('keeps the headers through a whole HLS film', async () => {
  const o = await open({ url: SITE + '/list/master.m3u8', headers: { Referer: 'https://film.example/' } });
  const base = B + o.path; assert.match(base, /_\.m3u8$/);
  const master = await (await fetch(base)).text(); const lines = master.split('\n');
  assert.match(lines[1], /URI="\/s\/.*_\.m3u8"/); assert.match(lines[3], /^\/s\/.*_\.m3u8$/);
  const media = (await (await fetch(B + lines[3])).text()).split('\n');
  assert.match(media[1], /URI="\/s\/.*_\.key"/); assert.match(media[5], /^\/s\/.*_\.ts$/);
  const seg = await fetch(B + media[3]); const body = Buffer.from(await seg.arrayBuffer());
  assert.equal(seg.headers.get('content-type'), 'video/mp2t'); assert.ok(body.equals(ts), 'fake picture removed');
  assert.equal(seen.at(-1).h.referer, 'https://film.example/');
});
await test('takes spliced adverts out of a playlist like the other versions', async () => {
  const { createRequire } = await import('node:module'); const { rewritePlaylist } = createRequire(import.meta.url)('../../service/bridge.js');
  const names = (t, base = 'https://cdn.film/v/1/index.m3u8') => rewritePlaylist(t, base, 'x').split('\n').map(l => l[0] === '#' ? l : Buffer.from(l.split('/')[4].replace(/-/g, '+').replace(/_/g, '/'), 'base64').toString().split('/').pop());
  const seg = (n, u) => `#EXTINF:${n},\n${u}`, D = '#EXT-X-DISCONTINUITY', film = [1, 2, 3, 4].map(i => seg(100, `f${i}.ts`));
  const list = (ad, end = '#EXT-X-ENDLIST', key = '') => ['#EXTM3U', '#EXT-X-TARGETDURATION:100', key, film[0], film[1], D, ad, D, film[2], film[3], end].filter(Boolean).join('\n');
  const ts = a => a.filter(l => l[0] !== '#').join();
  const out = names(list(seg(15, 'https://qc.other/a/ad1.ts'))); assert.equal(ts(out), 'f1.ts,f2.ts,f3.ts,f4.ts'); assert.equal(out.filter(l => l === D).length, 1); assert.equal(out.at(-1), '#EXT-X-ENDLIST'); assert.equal(out[0], '#EXTM3U');
  assert.equal(ts(names(list(seg(200, 'https://cdn2.film/part2/a.ts')))), 'f1.ts,f2.ts,a.ts,f3.ts,f4.ts', 'a long part from another place is the film');
  assert.equal(ts(names(list(seg(15, 'adjump/x.ts')))), 'f1.ts,f2.ts,f3.ts,f4.ts');
  assert.equal(ts(names(list(seg(25, 'convertv7/c.ts')))), 'f1.ts,f2.ts,c.ts,f3.ts,f4.ts', 'a folder inside the film folder is the film');
  assert.match(ts(names(list(seg(15, 'https://qc.other/a/ad1.ts'), ''))), /ad1/, 'live lists stay whole');
  assert.match(ts(names(list(seg(15, 'https://qc.other/a/ad1.ts'), '#EXT-X-ENDLIST', '#EXT-X-KEY:METHOD=AES-128,URI="k.key"'))), /ad1/, 'keys counted by segment stay right');
});
await test('finds a playlist behind an unknown name', async () => { assert.match((await open({ url: SITE + '/hidden.php?id=1', probe: true })).path, /_\.m3u8$/); assert.match((await open({ url: SITE + '/film.mp4?x=1', probe: true })).path, /_\.mp4$/); });
await test('serves DASH manifests and their relative segments', async () => {
  const o = await open({ url: SITE + '/dash/a.mpd' }); const x = await (await fetch(B + o.path)).text(); assert.match(x, /<BaseURL>\/s\/[^<]+\/<\/BaseURL>/);
  assert.equal(await (await fetch(new URL('s-1.m4s', B + o.path))).text(), 'seg1');
});
await test('seeks in an mp4', async () => {
  const o = await open({ url: SITE + '/film.mp4' }); const r = await fetch(B + o.path, { headers: { Range: 'bytes=100-199' } });
  assert.equal(r.status, 206); assert.equal(r.headers.get('content-range'), 'bytes 100-199/200000'); assert.equal((await r.arrayBuffer()).byteLength, 100);
  assert.equal((await (await fetch(B + o.path)).arrayBuffer()).byteLength, film.length);
});
await test('opens a page of posters at once', async () => { const o = await open({ urls: [SITE + '/poster', SITE + '/poster?2'], headers: { Referer: 'https://p.example/' } }); assert.equal(o.paths.length, 2); const r = await fetch(B + o.paths[1]); assert.equal(r.headers.get('content-type'), 'image/jpeg'); assert.equal((await r.arrayBuffer()).byteLength, 6); });
await test('passes the error of a film host', async () => { const o = await open({ url: SITE + '/none.mp4' }); assert.equal((await fetch(B + o.path)).status, 404); });
if (process.env.YH_NET) await test('real HTTPS with the bundled certificates', async () => { const r = await get({ url: 'https://raw.githubusercontent.com/YomiHub-Project/YomiHub-Extension-Repo/main/anime_index.json' }); assert.equal(r.statusCode, 200, r.error); });
console.log(n + ' passed'); child.kill(); site.close(); site.closeAllConnections(); process.exit();
