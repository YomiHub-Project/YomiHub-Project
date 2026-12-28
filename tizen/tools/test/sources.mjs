#!/usr/bin/env node
// Runs the bundled ES5 sources against their real sites through the bridge, the way the TV does:
// films -> detail -> servers -> first bytes of the film. Needs a network that reaches the sites (Vietnam).
//   NODE_TV=<node 4.4.3> node tools/test/sources.mjs [--nsfw] [--out result.json] [--original <YomiHub-Extension-Repo>] [source file names without .js…]
import fs from 'node:fs';
import path from 'node:path';
import vm from 'node:vm';
import { spawn } from 'node:child_process';
import { fileURLToPath } from 'node:url';

const TV = path.resolve(path.dirname(fileURLToPath(import.meta.url)), '../..');
const TOKEN = 'c'.repeat(32);
const args = process.argv.slice(2);
const flag = n => { const i = args.indexOf(n); if (i < 0) return false; args.splice(i, 1); return true; };
const nsfw = flag('--nsfw');
const oi = args.indexOf('--out'); const out = oi < 0 ? '' : args.splice(oi, 2)[1];
const ri = args.indexOf('--original'); const original = ri < 0 ? '' : args.splice(ri, 2)[1]; // the repo's own files instead of the ES5 build
const originals = original ? JSON.parse(fs.readFileSync(path.join(original, 'anime_index.json'), 'utf8')) : [];
const codeOf = src => fs.readFileSync(original ? path.join(original, originals.find(s => s.id === src.id).pkgPath) : path.join(TV, 'ext/src', src.tvFile), 'utf8');
const host = fs.readFileSync(path.join(TV, 'ext/host.js'), 'utf8');
const list = JSON.parse(fs.readFileSync(path.join(TV, 'ext/index.json'), 'utf8')).filter(s => (args.length ? args.includes(s.tvFile.replace('.js', '')) : nsfw || !s.isNsfw));

const child = spawn(process.env.NODE_TV || process.execPath, ['-e', `var b=require(${JSON.stringify(path.join(TV, 'service/bridge.js'))});b.start(function(e,p){console.log('PORT '+(e?e.message:p)+' '+process.version)})`], { stdio: ['ignore', 'pipe', 'inherit'] });
const B = await new Promise((ok, no) => { child.stdout.on('data', d => { const m = /PORT (\d+) (\S+)/.exec(d); if (m) { console.log('bridge on Node ' + m[2]); ok('http://127.0.0.1:' + m[1]); } }); child.on('exit', () => no(new Error('bridge did not start'))); });
await fetch(B + '/claim', { method: 'POST', body: JSON.stringify({ token: TOKEN }) });

class Xhr {
  open(method, url) { this.m = method; this.u = url; }
  send(body) { fetch(this.u, { method: this.m, body }).then(async r => { this.responseText = await r.text(); this.status = r.status; this.onload(); }, () => this.onerror()); }
}
function worker(src) {
  const pending = {}; let seq = 0; const logs = [];
  const self = { XMLHttpRequest: Xhr, setTimeout, clearTimeout, setInterval, clearInterval, atob, btoa, URL, TextDecoder, TextEncoder };
  self.self = self;
  self.postMessage = m => { if (m.op === 'log') logs.push(m.text); if (pending[m.id]) { const p = pending[m.id]; delete pending[m.id]; m.ok ? p[0](JSON.parse(m.json)) : p[1](new Error(m.error)); } };
  vm.createContext(self); vm.runInContext(host, self, { filename: 'host.js' });
  const ask = msg => new Promise((ok, no) => { msg.id = ++seq; pending[msg.id] = [ok, no]; setTimeout(() => no(new Error('timeout')), 90000).unref(); self.onmessage({ data: msg }); });
  return { logs, load: () => ask({ op: 'load', bridge: { base: B, token: TOKEN }, source: src, prefs: {}, code: codeOf(src) }), call: (method, ...a) => ask({ op: 'call', method, args: a }) };
}
async function firstBytes(v) {
  const o = await (await fetch(`${B}/open?k=${TOKEN}`, { method: 'POST', body: JSON.stringify({ url: v.url || v.originalUrl, headers: v.headers || {}, probe: true }) })).json();
  if (o.error) throw new Error(o.error);
  let url = B + o.path; let kind = o.ext;
  for (let i = 0; i < 4; i++) {
    const c = new AbortController(); const t = setTimeout(() => c.abort(), 30000);
    try {
      const r = await fetch(url, { signal: c.signal, headers: /_\.(m3u8|ts)$/.test(url) ? {} : { Range: 'bytes=0-65535' } });
      if (r.status >= 400) throw new Error('HTTP ' + r.status + ' at ' + (i ? 'step ' + i : 'the first address'));
      if (/mpegurl/.test(r.headers.get('content-type') || '')) { kind = 'm3u8'; const x = (await r.text()).split('\n').find(l => l && l[0] !== '#'); if (!x) throw new Error('empty playlist'); url = new URL(x, url).href; continue; }
      const { value } = await r.body.getReader().read(); const b = Buffer.from(value || []); c.abort();
      const what = b[0] === 0x47 ? 'ts' : b.slice(4, 8).toString() === 'ftyp' || b.slice(4, 8).toString() === 'styp' ? 'mp4' : b.slice(0, 3).toString() === 'ID3' ? 'aac' : b.slice(0, 40).toString('hex');
      if (!/^(ts|mp4|aac)$/.test(what) && what.indexOf('1a45dfa3') !== 0) throw new Error('not a film: ' + (r.headers.get('content-type') || '') + ' ' + what);
      return kind + ' -> ' + what;
    } finally { clearTimeout(t); }
  }
  throw new Error('playlists without end');
}
async function run(src) {
  const r = { name: src.name, version: src.version, stage: 'load' }; const t0 = Date.now(); const w = worker(src);
  try {
    await w.load(); r.stage = 'films';
    const p = await w.call('getPopular', 1); r.films = (p.list || []).length; if (!r.films) throw new Error('no films');
    r.stage = 'detail'; let eps = []; let item;
    for (item of p.list.slice(0, 3)) { const d = await w.call('getDetail', item.link); eps = d.episodes || d.chapters || []; if (eps.length) break; }
    r.film = item.name; r.episodes = eps.length; if (!eps.length) throw new Error('no episodes');
    r.stage = 'servers'; const vs = await w.call('getVideoList', eps[eps.length - 1].url); const play = vs.filter(v => /^https?:/i.test(v.url || v.originalUrl)); r.servers = play.length; r.web = vs.length - play.length; r.noSound = play.filter(v => (v.audios || []).length).length;
    if (!play.length) throw new Error(vs.length ? 'web page only' : 'no servers');
    r.stage = 'stream'; const errs = [];
    for (const v of play.slice(0, 6)) { try { r.stream = await firstBytes(v); r.server = v.quality; break; } catch (e) { errs.push((v.quality || '?') + ': ' + e.message); } }
    if (!r.stream) throw new Error(errs.join(' | '));
    r.stage = 'ok';
  } catch (e) { r.error = String(e.message || e).slice(0, 400); r.logs = w.logs.slice(-4); }
  r.ms = Date.now() - t0; console.log((r.stage === 'ok' ? 'ok   ' : 'FAIL ') + src.name + ' ' + JSON.stringify({ ...r, name: undefined, version: undefined })); return r;
}
const queue = list.slice(); const results = [];
await Promise.all(Array.from({ length: 5 }, async () => { while (queue.length) results.push(await run(queue.shift())); }));
console.log(results.filter(r => r.stage === 'ok').length + '/' + results.length + ' sources reach the film');
if (out) fs.writeFileSync(out, JSON.stringify(results, null, 1));
child.kill(); process.exit();
