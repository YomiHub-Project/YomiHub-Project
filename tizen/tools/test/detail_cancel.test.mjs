#!/usr/bin/env node
// Tests late detail callbacks without a browser or network.
import fs from 'node:fs';
import path from 'node:path';
import vm from 'node:vm';
import assert from 'node:assert/strict';
import { fileURLToPath } from 'node:url';

const here = path.dirname(fileURLToPath(import.meta.url));
const code = fs.readFileSync(path.join(here, '../../js/ext_ui.js'), 'utf8');
const sourceCallbacks = [];
const detailCallbacks = [];
const window = { YumiExt: {
  findSource(id, cb) { sourceCallbacks.push(cb); },
  call(src, method, args, cb) { detailCallbacks.push(cb); }
} };
vm.runInNewContext(code, { window });
const ui = window.YumiExtUi;
const movie = { id: 'yhx:1:/film', name: 'before', episodes: [] };
let updates = 0;
ui.loadDetail(movie, () => { updates++; });
ui.cancelDetail();
sourceCallbacks.shift()(null, { id: 1 });
assert.equal(detailCallbacks.length, 0, 'cancelled source lookup must not start detail');
assert.equal(updates, 0);

ui.loadDetail(movie, () => { updates++; });
sourceCallbacks.shift()(null, { id: 1 });
const old = detailCallbacks.shift();
ui.cancelDetail();
ui.loadDetail(movie, () => { updates++; });
sourceCallbacks.shift()(null, { id: 1 });
old(null, { name: 'late', episodes: [{ url: '/old' }] });
assert.equal(movie.name, 'before', 'late result must not mutate movie');
assert.equal(movie.episodes.length, 0);
assert.equal(updates, 0);
detailCallbacks.shift()(null, { name: 'new', episodes: [{ url: '/new', name: '1' }] });
assert.equal(movie.name, 'new');
assert.equal(movie.episodes[0].id, '/new');
assert.equal(updates, 1);
console.log('detail cancellation cases completed');
