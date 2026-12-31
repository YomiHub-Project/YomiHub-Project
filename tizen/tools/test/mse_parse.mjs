/* Unit checks of the readers in tizen/js/mse.js: node tizen/tools/test/mse_parse.mjs */
import fs from 'node:fs';
import vm from 'node:vm';
import assert from 'node:assert';
const win = { MediaSource: { isTypeSupported: () => true } };
vm.runInNewContext(fs.readFileSync(new URL('../../js/mse.js', import.meta.url), 'utf8'), { window: win, Uint8Array });
const M = win.YumiMse;
const plain = (x) => JSON.parse(JSON.stringify(x));
const be = (n) => [n >>> 24 & 255, n >>> 16 & 255, n >>> 8 & 255, n & 255];
const box = (t, body) => [...be(body.length + 8), ...Buffer.from(t), ...body];

const avcC = box('avcC', [1, 0x64, 0, 0x28, 0xff]);
const esds = box('esds', [0, 0, 0, 0, 3, 25, 0, 1, 0, 4, 17, 0x40, 0x15, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 5, 2, 0x12, 0x10, 6, 1, 2, 0, 0, 0, 0, 0]);
const moov = box('moov', [...box('free', avcC), ...box('free', esds)]);
const sidx = box('sidx', [0, 0, 0, 0, ...be(1), ...be(1000), ...be(0), ...be(0), 0, 0, 0, 2, ...be(500), ...be(5000), ...be(0), ...be(700), ...be(4000), ...be(0)]);
const file = Uint8Array.from([...box('ftyp', [1, 2, 3, 4]), ...moov, ...sidx, ...box('moof', [0])]);
const h = M._readHead(file);
assert.equal(h.end, 12 + moov.length);
assert.equal(h.sidxEnd, h.end + sidx.length);
assert.deepEqual(plain(M._readSidx(file, h.sidx, h.sidxEnd)), [
  { from: h.sidxEnd, to: h.sidxEnd + 499, start: 0, end: 5 },
  { from: h.sidxEnd + 500, to: h.sidxEnd + 1199, start: 5, end: 9 }]);
assert.equal(M._readCodecs(file.subarray(0, h.end)), 'avc1.640028,mp4a.40.2');
assert.equal(M._readCodecs(Uint8Array.from([...moov, ...box('encv', [0, 0, 0, 0, 0, 0])])), '', 'protected films are refused');
assert.ok(M._readHead(file.subarray(0, 40)).need > 40);

const media = M._readList('#EXTM3U\n#EXT-X-MAP:URI="init.mp4"\n#EXTINF:4,\na.m4s\n#EXTINF:3.5,\n/b.m4s?x=1\n#EXT-X-ENDLIST', 'http://h/p/i.m3u8?u=/z');
assert.equal(media.map.url, 'http://h/p/init.mp4');
assert.deepEqual(plain(media.pieces), [{ url: 'http://h/p/a.m4s', start: 0, end: 4 }, { url: 'http://h/b.m4s?x=1', start: 4, end: 7.5 }]);
assert.ok(media.ended && !media.locked);
const ranged = M._readList('#EXT-X-MAP:URI="v.mp4",BYTERANGE="700@0"\n#EXTINF:4,\n#EXT-X-BYTERANGE:100@700\nv.mp4\n#EXTINF:4,\n#EXT-X-BYTERANGE:50\nv.mp4', 'http://h/i.m3u8');
assert.deepEqual([ranged.map.from, ranged.map.to, ranged.pieces[0].from, ranged.pieces[0].to, ranged.pieces[1].from, ranged.pieces[1].to], [0, 699, 700, 799, 800, 849]);
assert.ok(M._readList('#EXT-X-KEY:METHOD=AES-128,URI="k"\n#EXTINF:4,\na.ts', 'http://h/').locked);
const master = M._readList('#EXT-X-MEDIA:TYPE=AUDIO,GROUP-ID="a",DEFAULT=YES,URI="s.m3u8"\n#EXT-X-STREAM-INF:BANDWIDTH=900,CODECS="avc1.64,mp4a",AUDIO="a"\nv.m3u8', 'http://h/d/m.m3u8');
assert.deepEqual([master.master[0].url, master.audio.a, master.master[0].band], ['http://h/d/v.m3u8', 'http://h/d/s.m3u8', 900]);
console.log('mse_parse: OK');
