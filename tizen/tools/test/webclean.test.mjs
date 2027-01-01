#!/usr/bin/env node
// The TV blocks the same ad hosts as the other versions.   node tizen/tools/test/webclean.test.mjs
import assert from 'node:assert/strict';
import fs from 'node:fs';
import vm from 'node:vm';
const read = p => fs.readFileSync(new URL(p, import.meta.url), 'utf8');
const win = {}; vm.runInNewContext(read('../../js/webclean.js'), { window: win });
const dart = read('../../../overlay/lib/yomihub/browser/adblock.dart').split('static const List<String> hosts = [')[1].split('];')[0];
assert.deepEqual([...win.YumiClean.HOSTS], [...dart.matchAll(/'([^']+)'/g)].map(m => m[1]), 'host lists differ');
const { isAd } = win.YumiClean;
for (const u of ['https://a.magsrv.com/x.js', '//imasdk.googleapis.com/js/sdkloader/ima3.js', 'https://www.facebook.com/tr?id=1']) assert.ok(isAd(u), u);
for (const u of ['https://fonts.googleapis.com/css', 'https://www.facebook.com/trang', 'https://film.example/?u=https://magsrv.com/', 'blob:https://x/1', '', null]) assert.ok(!isAd(u), String(u));
console.log('ok   ad hosts');
