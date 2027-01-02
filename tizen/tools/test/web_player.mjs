#!/usr/bin/env node
// The watch page of a source inside the TV player: pointer, handing the film over to the TV player and back, refusals.
// A widget may read the pages it frames; a desktop browser needs --disable-web-security and the app on http for the same.
//   CHROME=<chrome> node tizen/tools/test/web_player.mjs [shots-dir]
// Chromium 47, the engine of Tizen 3.0: YH_OLD=1 as well (it names the http origin of the test app, which the bridge refuses)
import http from 'node:http';
import fs from 'node:fs';
import os from 'node:os';
import path from 'node:path';
import { spawn } from 'node:child_process';
import { fileURLToPath } from 'node:url';

const TV = path.resolve(path.dirname(fileURLToPath(import.meta.url)), '../..');
const SHOTS = process.argv[2], PORT = 9348;
const wait = ms => new Promise(ok => setTimeout(ok, ms));
const film = fs.readFileSync(path.join(TV, 'assets/sample_trailer.webm'));
// 90 s and 6 s of a test picture: an advert is told from a film by its length
const HERE = path.dirname(fileURLToPath(import.meta.url)), clips = { '/long.webm': fs.readFileSync(path.join(HERE, 'clip_90s.webm')), '/advert.webm': fs.readFileSync(path.join(HERE, 'clip_6s.webm')) };
const adHits = []; let films = 0, S = '', S2 = '';
const site = http.createServer((q, r) => {
  const u = new URL(q.url, S), html = (b, h = {}) => { r.writeHead(200, { 'Content-Type': 'text/html; charset=utf-8', ...h }); r.end('<body style="margin:0;background:#234;color:#fff">' + b); };
  if (u.pathname.startsWith('/app/')) { const f = path.join(TV, decodeURIComponent(u.pathname.slice(5))); if (!f.startsWith(TV) || !fs.existsSync(f)) { r.writeHead(404); return r.end(); } r.writeHead(200, { 'Content-Type': { '.html': 'text/html', '.js': 'text/javascript', '.css': 'text/css', '.json': 'application/json', '.svg': 'image/svg+xml' }[path.extname(f)] || 'application/octet-stream' }); return r.end(fs.readFileSync(f)); }
  if (u.pathname === '/refuse') return html('no', { 'X-Frame-Options': 'SAMEORIGIN' });
  // the film sits in a frame of another host, behind a button, and is handed over by script (blob:)
  if (u.pathname === '/watch') return html(`<h1>Trang phim</h1><iframe style="position:absolute;left:25%;top:25%;width:50%;height:50%;border:0" src="${S2}/embed"></iframe><script>setTimeout(function(){try{top.location='${S}/ads'}catch(e){}},300)</script>`);
  if (u.pathname === '/embed') return html(`<button id=b style="position:absolute;left:0;top:0;width:100%;height:100%">Phát</button><script>b.onclick=function(){b.remove();window.open('${S}/ads');var v=document.createElement('video');v.muted=true;v.style.width='100%';document.body.appendChild(v);fetch('/film.webm').then(function(x){return x.blob()}).then(function(x){v.src=URL.createObjectURL(x);v.play()})}</script>`);
  if (u.pathname === '/plain') return html('<video muted autoplay src="/long.webm" style="width:60%"></video>');
  const blob = (v, src) => `fetch('${src}').then(function(x){return x.blob()}).then(function(x){${v}.src=URL.createObjectURL(x);${v}.play()})`;
  // adverts of every kind around a film in a frame of another host: scripts, a banner, a frame, a larger clip, a link over the player
  if (u.pathname === '/adverts') return html(`<script src="${u.searchParams.get('ad')}/tag.js?parser"></script><script>var d=document.createElement('script');d.src='${u.searchParams.get('ad')}/tag.js?dynamic';document.body.appendChild(d);window.ADS=window.ADS||''</script>
    <div class="catfish-ads" style="position:fixed;bottom:0;height:200px;width:100%;background:red">QC</div><iframe id=adf src="${u.searchParams.get('ad')}/frame"></iframe>
    <video id=clip muted loop autoplay src="/advert.webm" style="width:1200px"></video>
    <div style="transform:scale(.5);filter:grayscale(1);position:absolute;right:0;top:0;width:600px;height:300px;overflow:hidden"><iframe id=film style="width:100%;height:100%;border:0" src="${S2}/jw"></iframe></div>`);
  // the film's own player: starts at its play button, a marked advert first, then the film in the same <video>
  if (u.pathname === '/jw') return html(`<div id=p class="jwplayer"><video id=v style="width:100%"></video><div class="jw-icon-display" style="position:absolute;left:0;top:0;width:100%;height:100%">Phát</div></div><script>window.log=[];document.querySelector('.jw-icon-display').onclick=function(){log.push('press');this.parentNode.removeChild(this);p.className='jwplayer jw-flag-ads';${blob('v', '/advert.webm')};v.onended=function(){log.push('advert ended, muted '+v.muted);v.onended=null;p.className='jwplayer';${blob('v', '/long.webm')}}}</script>`);
  if (u.pathname === '/trap') return html(`<button id=b style="position:absolute;left:0;top:0;width:100%;height:100%">Xem</button><a id=a target=_blank href="https://shop.example/x" style="position:absolute;left:0;top:0;width:100%;height:100%"></a><script>b.onclick=function(){b.remove();var v=document.createElement('video');v.muted=true;v.style.width='100%';document.body.appendChild(v);${blob('v', '/long.webm')}}</script>`);
  if (u.pathname === '/ratio') return html(`<div style="position:relative;width:1050px;aspect-ratio:16/9;overflow:hidden"><iframe style="position:absolute;left:0;top:0;width:100%;height:100%;border:0" src="${S2}/jw"></iframe></div>`);
  if (u.pathname === '/resume') return html(`<video id=v muted style="width:60%"></video><div class=dlg><p>Bạn đang xem dở</p><button id=go>Xem tiếp</button><button>Xem từ đầu</button></div><div class=dlg2><p>Đăng nhập</p><button id=bad>Xem tiếp</button><button>Từ đầu</button></div><script>window.log=[];bad.onclick=function(){log.push('bad')};go.onclick=function(){log.push('go');document.querySelector('.dlg').remove();${blob('v', '/long.webm')}}</script>`);
  // lists: a film that is only a blob: on the page, with an advert spliced in; a banner alone; a film under DRM
  const text = b => { r.writeHead(200, { 'Content-Type': 'text/plain', 'Access-Control-Allow-Origin': '*' }); r.end(b); };
  const parts = (n, dir) => Array.from({ length: n }, (_, i) => `#EXTINF:10,\n${dir}/${i}.ts\n`).join('');
  if (u.pathname === '/hls/master.m3u8') return text('#EXTM3U\n#EXT-X-STREAM-INF:BANDWIDTH=1\nlow.m3u8\n#EXT-X-STREAM-INF:BANDWIDTH=9\nbest.m3u8\n');
  if (u.pathname === '/hls/best.m3u8') return text('#EXTM3U\n#EXT-X-TARGETDURATION:10\n' + parts(20, 'film') + '#EXT-X-DISCONTINUITY\n' + parts(2, '/adjump/x') + '#EXT-X-DISCONTINUITY\n' + parts(20, 'film') + '#EXT-X-ENDLIST');
  if (u.pathname === '/hls/banner.m3u8') return text('#EXTM3U\n' + parts(1, 'film') + '#EXT-X-ENDLIST');
  if (u.pathname === '/hls/drm.m3u8') return text('#EXTM3U\n#EXT-X-KEY:METHOD=SAMPLE-AES,URI="skd://x",KEYFORMAT="com.apple.streamingkeydelivery"\n' + parts(20, 'film') + '#EXT-X-ENDLIST');
  if (/\.ts$/.test(u.pathname)) { if (!/^http/.test(q.headers.referer || '')) { r.writeHead(403); return r.end(); } const b = Buffer.alloc(1880); for (let i = 0; i < 1880; i += 188) b[i] = 0x47; r.writeHead(200, { 'Content-Type': 'image/png', 'Content-Length': 1880 }); return r.end(b); }
  if (u.pathname === '/lists') return html(`<script>fetch('/hls/banner.m3u8');fetch('/hls/drm.m3u8');setTimeout(function(){${u.searchParams.get('made') ? `var t='#EXTM3U\\n';for(var i=0;i<20;i++)t+='#EXTINF:10,\\n${S}/hls/film/'+i+'.ts\\n';URL.createObjectURL(new Blob([t+'#EXT-X-ENDLIST']))` : `var x=new XMLHttpRequest();x.open('GET','/hls/master.m3u8');x.send()`}},600)</script>`);
  // an old engine cannot read these scripts when the page itself asks for them; the app reads them by request
  const raw = ['iframe', 'script'].includes(q.headers['sec-fetch-dest']) ? '@@' : '';
  // a page in current syntax: inline, a file that looks for its own folder, a deferred one, one added by script, a pattern old engines refuse
  if (u.pathname === '/modern') return html(`<div id=box></div><script>${raw}window.log=[];const a={b:{c:1}};let {b,...rest}=a;log.push('inline '+(b?.c ?? 0)+Object.keys(rest).length)</script><script src="/lib/player.js"></script><script defer src="/lib/late.js"></script><script>${raw}log.push('after '+typeof Player);new Player(box).start()</script>`);
  if (u.pathname === '/lib/player.js') return text(raw + `class Player{#n=1;constructor(b){this.b=b;this.base=Player.base}static base=document.currentScript.src.replace(/[^/]*$/,'');async start(t=5){for(const [k,v] of new Map([['x',t]]))log.push(k+v+this.#n);const s=document.createElement('script');s.src=this.base+'chunk.js';s.onload=()=>log.push('onload');document.head.appendChild(s);log.push('named '+('ab'.match(/(?<q>a)b/s)?'yes':'no'))}}`);
  if (u.pathname === '/lib/late.js') return text(raw + `log.push('late '+!!document.querySelector('#box')+[1,[2]].flat().length)`);
  if (u.pathname === '/lib/chunk.js') return text(raw + `(async()=>{const v=document.createElement('video');v.muted=true;v.style.width='100%';document.body.append(v);const x=await(await fetch('/long.webm')).blob();v.src=URL.createObjectURL(x);await v.play();log.push('film')})()`);
  if (clips[u.pathname]) { r.writeHead(200, { 'Content-Type': 'video/webm', 'Content-Length': clips[u.pathname].length, 'Access-Control-Allow-Origin': '*' }); return r.end(clips[u.pathname]); }
  if (u.pathname === '/tag.js') { adHits.push(u.search); r.writeHead(200, { 'Content-Type': 'text/javascript' }); return setTimeout(() => r.end(`window.ADS=(window.ADS||'')+'${u.search}'`), 150); }
  if (u.pathname === '/frame') return html('<video autoplay muted src="/advert.webm"></video>');
  if (u.pathname === '/ads') { films = -1e6; return html('ads'); }
  if (u.pathname === '/film.webm') { films++; r.writeHead(200, { 'Content-Type': 'video/webm', 'Content-Length': film.length, 'Accept-Ranges': 'bytes', 'Access-Control-Allow-Origin': '*' }); return r.end(film); }
  r.writeHead(404); r.end();
});
const site2 = http.createServer((q, r) => site.emit('request', q, r));
await new Promise(ok => site.listen(0, '127.0.0.1', ok)); await new Promise(ok => site2.listen(0, '127.0.0.1', ok));
S = 'http://127.0.0.1:' + site.address().port; S2 = 'http://localhost:' + site2.address().port;
const bridge = spawn(process.env.NODE_TV || process.execPath, ['-e', `if(process.env.YH_OLD){var H=require('http').Server.prototype,E=H.emit;H.emit=function(n,q){if(n==='request')delete q.headers.origin;return E.apply(this,arguments)}}var b=require(${JSON.stringify(TV.replace(/\\/g, '/') + '/service/bridge.js')});b.state.allowPrivate=true;b.start(function(e,p){console.log(e?e.message:'bridge '+p+' '+process.version)})`], { stdio: 'inherit' });
const profile = fs.mkdtempSync(path.join(os.tmpdir(), 'yhtvw-'));
const chrome = spawn(process.env.CHROME || 'C:/Program Files/Google/Chrome/Application/chrome.exe', ['--headless=new', '--no-first-run', '--no-sandbox', '--host-resolver-rules=MAP ads.magsrv.com 127.0.0.1', '--window-size=1920,1080', '--remote-debugging-port=' + PORT, '--user-data-dir=' + profile, '--allow-file-access-from-files', '--autoplay-policy=no-user-gesture-required', '--disable-web-security', '--disable-site-isolation-trials', '--disable-features=IsolateOrigins,site-per-process,LocalNetworkAccessChecks', S2 + '/app/index.html'], { stdio: 'ignore' });
let target; for (let i = 0; i < 40 && !target; i++) { await wait(400); try { target = (await (await fetch(`http://127.0.0.1:${PORT}/json`)).json()).find(t => t.type === 'page' && t.url.includes('/app/index.html')); } catch (e) { } }
const ws = new WebSocket(target.webSocketDebuggerUrl); await new Promise(ok => { ws.onopen = ok; });
let seq = 0; const calls = {}; ws.onmessage = e => { const m = JSON.parse(e.data); if (m.id) { calls[m.id](m); delete calls[m.id]; } else if (m.method === 'Runtime.exceptionThrown') console.log('page error', JSON.stringify(m.params).slice(0, 300)); };
const cdp = (method, params = {}) => new Promise(ok => { calls[++seq] = ok; ws.send(JSON.stringify({ id: seq, method, params })); });
const js = async code => { const r = await cdp('Runtime.evaluate', { expression: code, returnByValue: true }); if (r.result.exceptionDetails) throw new Error(JSON.stringify(r.result.exceptionDetails).slice(0, 300)); return r.result.result.value; };
const until = async (code, ms = 12000) => { const t = Date.now(); for (;;) { const v = await js(code); if (v) return v; if (Date.now() - t > ms) throw new Error('waited in vain: ' + code); await wait(120); } };
const key = code => js(`(function(){var e=document.createEvent('Event');e.initEvent('keydown',true,true);e.keyCode=e.which=${code};document.body.dispatchEvent(e)})()`);
const shot = async n => { if (!SHOTS) return; const r = await cdp('Page.captureScreenshot'); fs.mkdirSync(SHOTS, { recursive: true }); fs.writeFileSync(path.join(SHOTS, n + '.png'), Buffer.from(r.result.data, 'base64')); };
let bad = 0; const ONLY = process.env.ONLY && new RegExp(process.env.ONLY); const step = async (n, f) => { if (ONLY && !ONLY.test(n)) return; try { const v = await f(); console.log('ok   ' + n + (v ? ': ' + v : '')); } catch (e) { bad++; console.log('FAIL ' + n + ': ' + e.message); await shot('fail_' + bad); console.log('     ', await js('JSON.stringify({engine:document.getElementById("player-engine-badge").textContent,access:!!(document.querySelector(".player-web-frame")&&document.querySelector(".player-web-frame").contentDocument),toast:window.__t,ptr:YumiWeb.pointer(),b:window.isSecureContext})')); } };
const play = servers => js(`YumiPlayer.close();YumiPlayer.open({id:'m',name:'Phim thử'},[{id:'e'+Date.now(),name:'Tập 1',url:${JSON.stringify(servers[0].url)},servers:${JSON.stringify(servers)}}],0,null,function(m){window.__t=(window.__t||'')+m+'|'});1`);
const engine = 'document.getElementById("player-engine-badge").textContent';

await cdp('Runtime.enable'); await cdp('Page.enable'); await wait(1500); await key(13);
await until('document.getElementById("app-shell").className.indexOf("is-hidden")===-1');
await js('YumiExt.ensureBridge(function(e){window.__b=e?String(e):"ok"});1'); await until('window.__b==="ok"');
const page = { id: 'web0', label: 'Trang thử (web)', url: 'yhweb:' + S + '/watch', web: true };
await step('dead stream moves on to the web page', async () => { await play([{ id: 'sv0', label: 'Hỏng', url: S + '/none.webm' }, page]); await until(engine + '==="Trang web"'); await until('!!document.querySelector(".player-web-frame")'); });
await step('pointer presses play inside the frame of another host', async () => { await until('YumiWeb.pointer()'); await wait(1200); await shot('1_pointer'); await key(39); await key(13); await until('YumiWeb.video()&&YumiWeb.video().currentTime>0.3'); await until('!YumiWeb.pointer()'); await shot('2_page_film'); return js('YumiWeb.video().currentSrc.slice(0,5)+" "+YumiWeb.video().getBoundingClientRect().width+"/"+innerWidth'); });
await step('advert windows and page changes are blocked', async () => { if (films < 0) throw new Error('advert opened'); if (!/app\/index/.test(await js('location.href'))) throw new Error('app replaced'); });
await step('a film handed over by script stays on the page', async () => { await wait(1500); if (await js(engine) !== 'Trang web') throw new Error('left the page'); });
await step('pause, seek and saved place work on the page', async () => { await js('YumiPlayer.togglePlay();1'); await until('YumiWeb.video().paused'); const d = await js('YumiWeb.video().duration'); const to = d > 4 && isFinite(d) ? 2 : 0; await js('YumiPlayer.setTimeAndSave(' + to + ');1'); await until('Math.abs(YumiWeb.video().currentTime-' + to + ')<0.6'); return 'length ' + d; });
await step('Back: pointer, controls, close', async () => { await js('YumiPlayer.toggleWebCursor();1'); await key(10009); if (!await js('YumiPlayer.isOpen()&&!YumiPlayer.isOsdIdle()')) throw new Error('closed too early'); await key(10009); await until('!YumiPlayer.isOpen()&&!document.querySelector(".player-web-frame")'); });
await step('a page with a plain file is moved to the TV player, place kept', async () => { await play([{ ...page, url: 'yhweb:' + S + '/plain' }]); await until(engine + '==="Trang web"'); await until(engine + '!=="Trang web"&&document.getElementById("tv-video").currentTime>0.2'); await shot('3_tv_player'); return js('document.getElementById("tv-video").currentTime.toFixed(1)+"s, frame left: "+!!document.querySelector(".player-web-frame")'); });
const AD = 'http://ads.magsrv.com:' + site.address().port;
await step('adverts on the page are taken out, the film behind the play button fills the screen', async () => {
  await play([{ ...page, url: 'yhweb:' + S + '/adverts?ad=' + encodeURIComponent(AD) }]);
  await until('YumiWeb.video()&&YumiWeb.video().duration>60&&YumiWeb.video().currentTime>0.3', 20000); await until('!YumiWeb.pointer()'); await shot('4_no_adverts');
  const got = await js(`(function(){var w=document.querySelector('.player-web-frame').contentWindow,d=w.document,v=YumiWeb.video(),r=v.getBoundingClientRect(),f=d.getElementById('film').getBoundingClientRect();return JSON.stringify({ads:w.ADS,frame:!!d.getElementById('adf'),banner:w.getComputedStyle(d.querySelector('.catfish-ads')).display,clip:d.getElementById('clip').paused,log:v.ownerDocument.defaultView.log,muted:v.muted,film:[r.left,r.top,r.width,r.height],box:[f.left,f.top,f.width,f.height],screen:[w.innerWidth,w.innerHeight]})})()`);
  const g = JSON.parse(got); const full = b => b[0] === 0 && b[1] === 0 && b[2] === g.screen[0] && b[3] === g.screen[1];
  // Chromium 47 still runs a script whose download began before the app saw the page
  if ((process.env.YH_OLD ? /dynamic/.test(g.ads) : g.ads) || g.frame || g.banner !== 'none' || !g.clip || !full(g.film) || !full(g.box) || g.muted || g.log.join() !== 'press,advert ended, muted true') throw new Error(got);
  return g.log.join(' > ') + '; asked of the ad host: ' + (adHits.join() || 'nothing');
});
await step('the pointer brings the page back, then the film again', async () => { await js('YumiWeb.cursor(true);1'); if (await js('YumiWeb.video().hasAttribute("data-yh-fill")')) throw new Error('still filled'); await js('YumiWeb.cursor(false);1'); if (!await js('YumiWeb.video().hasAttribute("data-yh-fill")')) throw new Error('not filled'); });
await step('an advert does not use up the saved place', async () => { await js('YumiWeb.open({url:' + JSON.stringify(S + '/adverts?ad=' + encodeURIComponent(AD)) + ',sec:40,info:YumiExt.pageInfo,onFail:function(){},onHelp:function(){},onTick:function(){},onEnded:function(){window.__e=1}});1'); await until('YumiWeb.video()&&YumiWeb.video().currentTime>=40', 20000); if (await js('window.__e')) throw new Error('advert ended the episode'); await js('YumiWeb.close();1'); });
await step('a see-through link over the player does not take the press', async () => { await play([{ ...page, url: 'yhweb:' + S + '/trap' }]); await until('YumiWeb.pointer()'); await wait(1200); await key(13); await until('YumiWeb.video()&&YumiWeb.video().currentTime>0.2'); });
await step('a player box sized by aspect-ratio is not 0 high on an old engine', async () => { await play([{ ...page, url: 'yhweb:' + S + '/ratio' }]); await until('YumiWeb.video()&&YumiWeb.video().duration>60&&YumiWeb.video().currentTime>0.2', 15000); });
await step('the resume question of the site is answered, other boxes left alone', async () => { await play([{ ...page, url: 'yhweb:' + S + '/resume' }]); await until('YumiWeb.video()&&YumiWeb.video().currentTime>0.2'); const l = await js('YumiWeb.video().ownerDocument.defaultView.log.join()'); if (l !== 'go') throw new Error(l); });
await step('a page that refuses frames is reported', async () => { await js('window.__t="";1'); await play([{ ...page, url: 'yhweb:' + S + '/refuse' }]); await until('/không cho mở/.test(window.__t)'); });
await step('the refused page is handed to the browser of the TV', async () => { await js('window.tizen={ApplicationControl:function(o,u){this.uri=u},application:{launchAppControl:function(c,id){window.__l=id+" "+c.uri}}};document.getElementById("btn-player-web-browser").click();1'); const v = await js('delete window.tizen;window.__l'); if (v !== 'org.tizen.browser ' + S + '/refuse' || !await js('YumiPlayer.isOpen()')) throw new Error(v); });
await step('a browser check met by the bridge leaves the page to the TV', async () => { if (await js('YumiWeb._refusal({statusCode:403,headers:{"cf-mitigated":"challenge"}})') !== null) throw new Error('refused'); });
await step('the reason for no film comes from the page, not from what the bridge met', async () => { const v = await js(`(function(){var d=document.implementation.createHTMLDocument('Phim'),c=document.implementation.createHTMLDocument('Just a moment...');return [YumiWeb._help(d,true),YumiWeb._help(c,false),YumiWeb._help(null,true),YumiWeb._help(null,false)].join()})()`); if (v !== (process.env.YH_OLD ? 'web_old' : 'web_help') + ',web_check,web_check,web_no_control') throw new Error(v); return v; });
await js(`(function(){var o=YumiExt.streamNet.open;YumiExt.streamNet.open=function(w,cb){o(w,function(e,l){if(l)window.__s=l;cb(e,l)})}})();1`);
const served = async () => (await (await fetch(await js('window.__s'))).text());
await step('the film of a page is found by its list and played without the page; the spliced advert is gone', async () => { await js('window.__s=window.__t="";1'); await play([{ ...page, url: 'yhweb:' + S + '/lists' }]); await until('/trình phát của TV/.test(window.__t)', 15000); const m = await served(); const v = /\/s\/\S+/g.exec(m.split('BANDWIDTH=9')[1])[0]; const t = await (await fetch(new URL(v, await js('window.__s')))).text(); const n = t.split('#EXTINF').length - 1; if (n !== 40) throw new Error(n + ' parts'); return n + ' parts of 42'; });
await step('a list the page put together itself is played the same way', async () => { await js('window.__s=window.__t="";1'); await play([{ ...page, url: 'yhweb:' + S + '/lists?made=1' }]); await until('/trình phát của TV/.test(window.__t)', 15000); if (!/\/list\/_\.m3u8$/.test(await js('window.__s'))) throw new Error('not the own list'); return (await served()).split('#EXTINF').length - 1 + ' parts'; });
await step('a page in current syntax runs on an old engine', async () => { await js('YumiModern.force=true;1'); await play([{ ...page, url: 'yhweb:' + S + '/modern' }]); await until('YumiWeb.video()&&YumiWeb.video().duration>60&&YumiWeb.video().currentTime>0.2', 25000); const l = await js('YumiWeb.video().ownerDocument.defaultView.log.join("; ")'); const src = await js('[].map.call(YumiWeb.video().ownerDocument.scripts,function(s){return s.text}).join("")'); await js('YumiModern.force=null;1'); const left = /.{60}(class Player|=>|\?\?|async start).{30}/.exec(src); if (left) throw new Error('not lowered: ' + left[0]); if (l !== 'inline 10; after function; x51; named yes; late true2; onload; film') throw new Error(l); return l; });
console.log(bad ? bad + ' failed' : 'all passed');
ws.close(); chrome.kill(); bridge.kill(); await wait(500); try { fs.rmSync(profile, { recursive: true, maxRetries: 5, retryDelay: 200, force: true }); } catch (e) { } process.exit(bad ? 1 : 0);
