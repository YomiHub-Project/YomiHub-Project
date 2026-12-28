#!/usr/bin/env node
// Walks the TV app the way a remote control does, in the browser engine of a 2017 TV and with the Node of that TV:
// every bundled source must load in a worker, then one test source goes list -> search -> detail -> servers -> film.
//   NODE_TV=<node 4.4.3> CHROME_CMD="<command that starts Chromium 47, gets: profile-dir url>" node tools/test/tv_e2e.mjs [shots-dir]
import http from 'node:http';
import fs from 'node:fs';
import os from 'node:os';
import path from 'node:path';
import { spawn } from 'node:child_process';
import { fileURLToPath } from 'node:url';

const TV = path.resolve(path.dirname(fileURLToPath(import.meta.url)), '../..');
const SHOTS = process.argv[2];
const wait = ms => new Promise(ok => setTimeout(ok, ms));
const film = fs.readFileSync(path.join(TV, 'assets/sample_trailer.webm'));
const png = fs.readFileSync(path.join(TV, 'assets/icon.png'));
const log = [];
const source = site => `var DefaultExtension = (function (S) { function E() { this.client = new Client(); } E.prototype = Object.create(S.prototype); E.prototype.constructor = E;
Object.defineProperty(E.prototype, 'supportsLatest', { get: function () { return true; } });
E.prototype.getHeaders = function () { return { Referer: '${site}/' }; };
function list(d) { return { list: d.select('a.f').map(function (a) { return { name: a.text, link: a.getHref, imageUrl: '${site}/poster?' + encodeURIComponent(a.getHref) }; }), hasNextPage: true }; }
function page(self, u) { return self.client.get('${site}' + u, { Referer: '${site}/' }).then(function (r) { return new Document(r.body); }); }
E.prototype.getPopular = function (p) { return page(this, '/films?p=' + p).then(list); };
E.prototype.getLatestUpdates = function () { return Promise.reject(new Error('Trang mới nhất lỗi')); };
E.prototype.search = function (q) { return page(this, '/films?q=' + encodeURIComponent(q)).then(list); };
E.prototype.getDetail = function (u) { return page(this, u).then(function (d) { return { name: d.selectFirst('h1').text, description: d.selectFirst('p').text, status: 0, genre: ['Hài'], episodes: d.select('li').map(function (x) { return { name: x.text, url: x.attr('data-u') }; }).reverse() }; }); };
E.prototype.getVideoList = function (u) { return Promise.resolve([{ url: '${site}/broken.webm', originalUrl: 'x', quality: 'Máy chủ hỏng', headers: {} }, { url: '${site}/v' + u, originalUrl: 'y', quality: 'Máy chủ tốt', headers: { Referer: '${site}/' }, subtitles: [{ file: '${site}/s.vtt', label: 'Tiếng Việt' }] }]); };
E.prototype.getSourcePreferences = function () { return [{ key: 'DOMAIN', listPreference: { title: 'Tên miền', valueIndex: 0, entries: ['a', 'b'], entryValues: ['a', 'b'] } }]; };
return E; })(MProvider);`;
const site = http.createServer((q, r) => {
  log.push(q.url);
  const S = 'http://127.0.0.1:' + site.address().port; const u = new URL(q.url, S);
  const ok = (t, b) => { r.writeHead(200, { 'Content-Type': t, 'Access-Control-Allow-Origin': '*' }); r.end(b); };
  if (u.pathname === '/index.json') return ok('application/json', JSON.stringify([{ id: 777, name: 'Nguồn thử', lang: 'vi', version: '1.0.0', baseUrl: S, iconUrl: S + '/poster', itemType: 1, sourceCodeLanguage: 1, tvPkgPath: 'src.js' }]));
  if (u.pathname === '/src.js') return ok('text/javascript', source(S));
  if (q.headers.referer !== S + '/') { r.writeHead(403); return r.end(); }
  if (u.pathname === '/films') { const k = u.searchParams.get('q') || 'Phim trang ' + u.searchParams.get('p'); return ok('text/html; charset=utf-8', [1, 2, 3, 4, 5, 6].map(i => `<a class=f href="/f/${encodeURIComponent(k)}-${i}">${k} số ${i}</a>`).join('')); }
  if (u.pathname.startsWith('/f/')) return ok('text/html; charset=utf-8', '<h1>Phim đầy đủ</h1><p>Mô tả của phim.</p><ul><li data-u="/1.webm">Tập 1</li><li data-u="/2.webm">Tập 2</li></ul>');
  if (u.pathname.startsWith('/v/')) { const g = /bytes=(\d+)-(\d*)/.exec(q.headers.range || ''); if (!g) return ok('video/webm', film); const a = +g[1], b = g[2] ? +g[2] : film.length - 1; r.writeHead(206, { 'Content-Type': 'video/webm', 'Content-Range': `bytes ${a}-${b}/${film.length}`, 'Content-Length': b - a + 1 }); return r.end(film.subarray(a, b + 1)); }
  if (u.pathname === '/poster') return ok('image/png', png);
  if (u.pathname === '/s.vtt') return ok('text/vtt', 'WEBVTT\n\n00:00.000 --> 00:59.000\nPhụ đề thử\n');
  r.writeHead(404); r.end();
});
await new Promise(ok => site.listen(0, '127.0.0.1', ok));
const S = 'http://127.0.0.1:' + site.address().port;
const bridge = spawn(process.env.NODE_TV || process.execPath, ['-e', `var b=require(${JSON.stringify(TV + '/service/bridge.js')});b.state.allowPrivate=true;b.start(function(e,p){console.log(e?e.message:'bridge '+p+' '+process.version)})`], { stdio: 'inherit' });
const profile = fs.mkdtempSync(path.join(os.tmpdir(), 'yhtv-'));
const chrome = spawn(process.env.CHROME_CMD, [profile, 'file://' + TV + '/index.html'], { stdio: 'ignore', detached: true });
let target; for (let i = 0; i < 40 && !target; i++) { await wait(500); try { target = (await (await fetch('http://127.0.0.1:9347/json')).json()).find(t => t.type === 'page' && t.url.startsWith('file')); } catch (e) { } }
const ws = new WebSocket(target.webSocketDebuggerUrl); await new Promise(ok => { ws.onopen = ok; });
let seq = 0; const calls = {};
ws.onmessage = e => { const m = JSON.parse(e.data); if (m.id) { calls[m.id](m); delete calls[m.id]; } else if (m.method === 'Runtime.exceptionThrown' || (m.method === 'Console.messageAdded' && m.params.message.level === 'error' && m.params.message.source !== 'network')) console.log('PAGE', JSON.stringify(m.params).slice(0, 300)); };
const cdp = (method, params = {}) => new Promise(ok => { calls[++seq] = ok; ws.send(JSON.stringify({ id: seq, method, params })); });
const js = async code => { const r = await cdp('Runtime.evaluate', { expression: code, returnByValue: true }); if (r.result.wasThrown || r.result.exceptionDetails) throw new Error(JSON.stringify(r.result).slice(0, 400)); return r.result.result.value; };
const until = async (code, ms = 15000) => { const t = Date.now(); for (;;) { const v = await js(code); if (v) return v; if (Date.now() - t > ms) throw new Error('waited in vain: ' + code); await wait(150); } };
const key = async (code, n = 1) => { for (let i = 0; i < n; i++) { await js(`(function(){var e=document.createEvent('Event');e.initEvent('keydown',true,true);e.keyCode=e.which=${code};(document.activeElement||document.body).dispatchEvent(e)})()`); await wait(60); } };
const shot = async name => { if (!SHOTS) return; await wait(400); const r = await cdp('Page.captureScreenshot'); fs.mkdirSync(SHOTS, { recursive: true }); fs.writeFileSync(path.join(SHOTS, name + '.png'), Buffer.from(r.result.data, 'base64')); };
let bad = 0; const step = async (name, fn) => { try { const v = await fn(); console.log('ok   ' + name + (v ? ': ' + v : '')); } catch (e) { bad++; console.log('FAIL ' + name + ': ' + e.message); await shot('fail_' + bad); } };
const click = sel => js(`(function(){var b=document.querySelector(${JSON.stringify(sel)});if(!b)throw new Error('no ${sel.replace(/['"]/g, '')}');b.click();return true})()`);

await cdp('Console.enable'); await cdp('Page.enable');
await step('engine', () => js('navigator.userAgent.replace(/.*Chrome/, "Chrome")'));
await key(13); await until('document.getElementById("app-shell").className.indexOf("is-hidden")===-1');
await step('Browse lists the bundled sources', async () => { await click('[data-nav=browse]'); await until('document.querySelectorAll("[data-ext-source]").length>20'); await shot('1_sources'); return js('document.querySelectorAll("[data-ext-source]").length'); });
await step('all bundled sources load on this engine', async () => {
  await js(`window.__r=null;YumiExt.listSources(function(e,l){var bad=[],n=0,t=Date.now();(function next(i){if(i>=l.length){window.__r=JSON.stringify({n:n,bad:bad,ms:Date.now()-t});return}YumiExt.preferences(l[i],function(err,p){if(err||!(p instanceof Array))bad.push(l[i].name+': '+(err&&err.message));else n++;next(i+1)})})(0)})`);
  const r = JSON.parse(await until('window.__r', 120000)); if (r.bad.length) throw new Error(r.bad.join('; ')); return r.n + ' sources, ' + Math.round(r.ms / r.n) + ' ms each';
});
await step('a repo adds a newer source', async () => { await js(`localStorage.setItem('yumihub_tv_ext_repos_v1',JSON.stringify([{id:'t',name:'t',url:'${S}/index.json',enabled:true}]))`); await click('#btn-browse-repos-toggle'); await click('#btn-browse-repos-fetch'); await until('document.querySelector("[data-ext-source=\\"777\\"]")!==null'); await key(10009); });
await step('films of a source', async () => { await click('[data-ext-source="777"]'); await until('document.querySelectorAll("[data-ext-item]").length===6'); await until('document.querySelector("[data-ext-item] img").naturalWidth>0'); await shot('2_films'); await click('[data-ext-more]'); await until('document.querySelectorAll("[data-ext-item]").length===12'); return js('document.activeElement.getAttribute("data-ext-item")'); });
await step('error of a source is shown', async () => { await click('[data-ext-tab=latest]'); await until('/mới nhất lỗi/.test(document.getElementById("ext-root").textContent)'); });
await step('source settings', async () => { await click('[data-ext-tab=prefs]'); await until('document.querySelector("[data-ext-list]")!==null'); await click('[data-ext-list]'); return until('YumiExt.savedPreferences({id:777}).DOMAIN'); });
await step('search inside a source', async () => { await click('[data-ext-tab=search]'); await js('document.getElementById("ext-query").value="lẻ hay"'); await click('#ext-query-go'); await until('/lẻ hay số 6/.test(document.getElementById("ext-root").textContent)'); await shot('3_search'); });
await step('detail', async () => { await click('[data-ext-item="0"]'); await until('document.querySelectorAll(".episode-row").length===2'); await shot('4_detail'); return js('document.querySelector(".ep-name").textContent+" / "+document.querySelector(".detail-desc").textContent'); });
await step('add to library keeps two episodes', async () => { await click('#btn-detail-lib'); await click('#btn-detail-lib'); await click('#btn-detail-lib'); const n = await js('YumiStorage.getLibrary().chapters.filter(function(c){return /^yhx:777/.test(c.mangaId)}).length'); if (n !== 2) throw new Error(n + ' episodes'); });
await step('film plays, second server after the broken one', async () => { await click('.episode-row'); await until('document.getElementById("tv-video").currentTime>0.3', 20000); await until('/Phụ đề thử/.test(document.getElementById("player-subtitle-box").textContent)'); await shot('5_player'); return js('document.getElementById("player-server-badge").textContent'); });
await step('next episode asks the source again', async () => { await js('YumiPlayer.stepEpisode(1)'); await until('/Tập 2/.test(document.getElementById("player-ep-title").textContent)&&!/máy chủ/.test(document.getElementById("player-ep-title").textContent)&&document.getElementById("tv-video").currentTime>0.2', 20000); if (!log.some(u => u.startsWith('/v/2.webm'))) throw new Error('not loaded'); });
await step('Back goes player -> detail -> films -> sources', async () => { await js('YumiPlayer.close()'); await until('document.getElementById("view-detail").className.indexOf("is-hidden")===-1'); await key(10009); await until('document.querySelectorAll("[data-ext-item]").length===6'); await key(10009); await until('document.querySelector("[data-ext-source]")!==null'); });
await step('resume from history', async () => { await click('[data-nav=history]'); await shot('6_history'); await click('#view-history .update-row'); await until('YumiPlayer.isOpen()&&document.getElementById("tv-video").currentTime>0.2', 20000); await js('YumiPlayer.close()'); });
await step('nothing opaque covers the AVPlay picture', async () => {
  await js(`window.__wa=window.webapis;window.webapis={avplay:{open:function(){},close:function(){},stop:function(){},play:function(){},setDisplayRect:function(){},prepareAsync:function(ok){ok()},getState:function(){return 'PLAYING'}}};1`);
  try {
    for (const theme of ['theme-dark', 'theme-oled', 'theme-light']) {
      await js(`window.__bc=document.body.className;document.body.className='${theme}';1`);
      await click('#view-history .update-row'); await until('YumiPlayer.isOpen()&&/is-avplay/.test(document.getElementById("view-player").className)');
      const cover = await js(`[document.documentElement,document.body].filter(function(e){var c=getComputedStyle(e);return c.backgroundColor!=='rgba(0, 0, 0, 0)'&&c.backgroundColor!=='transparent'||c.backgroundImage!=='none'}).length+(getComputedStyle(document.getElementById('app-shell')).opacity==='0'?0:1)`);
      if (!await js(`(function(){var o=document.querySelector('object[type="application/avplayer"]');return !!o&&o.offsetWidth===innerWidth&&o.offsetHeight===innerHeight})()`)) throw new Error('no AVPlay object on screen');
      await js('YumiPlayer.close();1'); const back = await js(`getComputedStyle(document.getElementById('app-shell')).opacity+' '+/is-tv-video/.test(document.documentElement.className)`);
      await js('document.body.className=window.__bc;1');
      if (cover) throw new Error(theme + ': ' + cover + ' opaque layers'); if (back !== '1 false') throw new Error(theme + ': app stays hidden, ' + back);
    }
  } finally { await js('window.webapis=window.__wa;1'); }
});
await step('Search tab asks the sources', async () => { await click('[data-nav=search]'); await js('YumiApp.setSearchQuery("hai số")'); await until('document.querySelectorAll("#search-grid [data-ext-movie]").length+document.querySelectorAll("#search-grid img").length>=6', 60000); await shot('7_search_all'); });
await step('D-pad reaches the sources', async () => { await click('[data-nav=browse]'); await key(10009); await click('[data-nav=browse]'); await js('YumiRemote.setFocus(document.querySelector("[data-nav=browse]"))'); await key(39); await key(40); await key(40); return js('document.activeElement.getAttribute("data-ext-source")||document.activeElement.id'); });
console.log(bad ? bad + ' failed' : 'all passed');
ws.close(); try { process.kill(-chrome.pid); } catch (e) { } bridge.kill(); fs.rmSync(profile, { recursive: true, maxRetries: 5, retryDelay: 200, force: true }); process.exit(bad ? 1 : 0);
