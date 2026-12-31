/* Which upload counts as the same episode (tizen/js/ext_ui.js): node tizen/tools/test/spare_match.mjs */
import fs from 'node:fs';
import vm from 'node:vm';
import assert from 'node:assert';
const win = {};
vm.runInNewContext(fs.readFileSync(new URL('../../js/ext_ui.js', import.meta.url), 'utf8'), { window: win, document: {} });
const U = win.YumiExtUi;
for (const [n, want] of [['Tập 12', 12], ['[Vietsub] Tập 08', 8], ['EP 12 - Dark Summoner to Dekiteiru Sub Indo TAMAT', 12], ['Dark Summoner to Dekiteiru 07', 7],
  ['Shinja Zero No Megami-Sama To Hajimeru Isekai Kouryaku - 11', 11], ['Xem video', 0], ['Tập 12.5', 0], ['Phim 2026 Full HD', 0]]) assert.equal(U._episodeNumber(n), want, n);
const film = { name: 'Phá Đảo Dị Giới Cùng Nữ Thần Không Tín Đồ', description: 'x\nTên gốc: Full Clearing Another World Under A Goddess With Zero Believers\ny' };
const titles = [...U._titlesOf(film, { id: 'https://phim.nguonc.com/phim/shinja-zero-no-megami-sama-to-hajimeru-isekai-kouryaku?tap=12' })];
assert.deepEqual(titles, ['shinja zero no megami sama to hajimeru isekai kouryaku', 'full clearing another world under a goddess with zero believers', 'pha dao di gioi cung nu than khong tin do']);
assert.ok(U._sameEpisode('EP 12 - Shinja Zero no Megami-sama to Hajimeru Isekai Kouryaku Sub Indo END', titles[0], 12));
assert.ok(U._sameEpisode('Phá đảo dị giới cùng nữ thần không tín đồ - Tập 11', titles[2], 11));
assert.ok(!U._sameEpisode('Phá đảo dị giới cùng nữ thần không tín đồ - Tập 11', titles[2], 12));
assert.ok(!U._sameEpisode('Triệu Hồi Sư Áo Đen tập 12', 'dark summoner to dekiteiru', 12));
assert.ok(!U._sameEpisode('Dark Summoner to Dekiteiru Omake Shorts 06', 'dark summoner to dekiteiru', 6));
assert.deepEqual([...U._titlesOf({ name: 'Naruto' }, { id: 'x' })], [], 'a short name is not enough to be sure');
for (const n of ['EP 12 - Dark Summoner to Dekiteiru Sub Indo TAMAT', 'Shinja Zero no Megami sama to Hajimeru Isekai Kouryaku 12', "I'm Dating a Dark Summoner Episode 5", 'Phim ABC tập 3 Eng Sub']) assert.ok(!U._isVietnamese(n), n);
for (const n of ['Phá đảo dị giới cùng nữ thần không tín đồ - Tập 11', 'Dark Summoner to Dekiteiru 12 Vietsub', 'ABC 3 Thuyết Minh']) assert.ok(U._isVietnamese(n), n);
assert.ok(U._sameFilm('Phá Đảo Dị Giới Cùng Nữ Thần Không Tín Đồ (Tập 8)', titles[2]));
assert.ok(!U._sameFilm('Phá Đảo Dị Giới Cùng Nữ Thần Không Tín Đồ Phần 2', titles[2]));
console.log('spare_match: OK');
