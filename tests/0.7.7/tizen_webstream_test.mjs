// node tests/0.7.7/tizen_webstream_test.mjs – tizen/js/webstream.js: a list made by the page, parts behind a picture
import fs from 'fs';
import vm from 'vm';
import assert from 'assert';
const root = { navigator: { userAgent: 'TV' }, URL, setTimeout, clearTimeout };
root.window = root;
vm.runInNewContext(fs.readFileSync(new URL('../../tizen/js/webstream.js', import.meta.url), 'utf8'), { window: root, setTimeout, clearTimeout });
const S = root.YumiStream;
const list = ['#EXTM3U', '#EXT-X-VERSION:4', '#EXT-X-KEY:METHOD=AES-128,URI="https://k.test/key"',
  ...Array.from({ length: 20 }, (_, i) => `#EXTINF:10.2,\n#EXT-X-BYTERANGE:6000592@128\nhttps://f.test/p${i}`), '#EXT-X-ENDLIST'].join('\n');
assert.equal(S._firstByte(list), 128);
assert.equal(S._firstByte('#EXTM3U\n#EXTINF:4,\na.ts\n#EXT-X-BYTERANGE:5@9\nb.ts'), 0);
const run = (text, picture) => new Promise((ok) => {
  const asked = [];
  const net = {
    read: (u, h, cb) => cb(new Error('no')),
    open: (w, cb) => cb(null, 'http://local/x'),
    media: (u, h, cb, from) => { asked.push(from); cb(!(picture && !from)); },
  };
  const f = S.Finder(net, (local) => ok({ local, asked }));
  const win = { location: { href: 'https://p.test/a' }, document: { baseURI: 'https://p.test/a' }, btoa: (s) => s };
  S.hook(win, f.tell);
  win.btoa(text);
  setTimeout(() => ok({ asked }), 50);
});
const got = await run(list, true);
assert.equal(got.local, 'http://local/x');
assert.deepEqual(got.asked, [128]);
assert.equal((await run(list.replace('METHOD=AES-128', 'METHOD=SAMPLE-AES'), true)).local, undefined); // DRM stays on the page
assert.equal((await run('not a list', true)).local, undefined);
console.log('ok: tizen webstream');
