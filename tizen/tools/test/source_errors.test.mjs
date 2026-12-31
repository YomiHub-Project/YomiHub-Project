import assert from 'node:assert/strict';

globalThis.window = {};
globalThis.document = { documentElement: {} };
await import('../../js/i18n.js');
await import('../../js/ext_ui.js');

const ui = window.YumiExtUi;
ui.init({ t: window.YumiI18n.t });
let currentError = null;
let currentResult = null;
window.YumiExt = {
  findSource: (_id, cb) => cb(null, { id: 1 }),
  listSources: cb => cb(null, [{ id: 1, name: 'Test', lang: 'vi' }]),
  call: (_src, _method, _args, cb) => cb(currentError),
  videos: (_src, _episode, cb) => cb(currentError, currentResult)
};
const movie = { id: 'yhx:1:/film' };
const detail = error => {
  currentError = error;
  return new Promise(resolve => ui.loadDetail(movie, resolve));
};
const episode = (error, result) => {
  currentError = error;
  currentResult = result;
  return new Promise(resolve => ui.resolveEpisode(movie, { id: '/episode' }, (err, value) => resolve({ err, value })));
};

window.YumiI18n.setLang('vi');
assert.equal((await detail(new Error('CLOUDFLARE: trang example yêu cầu xác minh. Mở nguồn bằng WebView.'))).message,
  'Nguồn báo yêu cầu xác minh Cloudflare; TV chưa hỗ trợ bước này.');
assert.equal((await episode(new Error('Trang đang bật kiểm tra Cloudflare, TV chưa mở được'))).err.message,
  'Nguồn báo yêu cầu xác minh Cloudflare; TV chưa hỗ trợ bước này.');
assert.equal((await detail(new Error('HTTP 403'))).message, 'Yêu cầu nhận HTTP 403.');

window.YumiI18n.setLang('en');
assert.equal((await episode(new Error('HTTP 503'))).err.message, 'The request returned HTTP 503.');
assert.equal((await detail(new Error('CLOUDFLARE: verification'))).message,
  'The source reports a Cloudflare verification requirement; this TV does not support it.');

const unknown = new Error('HTTP 403: another explanation');
assert.equal(await detail(unknown), unknown);
const value = { servers: [{ id: 'one' }] };
assert.deepEqual(await episode(null, value), { err: null, value });

/* a Vietnamese source is only replaced by a Vietnamese upload of the same episode */
const uploads = ['EP 12 - Dark Summoner to Dekiteiru Sub Indo TAMAT', 'Dark Summoner to Dekiteiru 12', 'Dark Summoner to Dekiteiru - Tập 11'];
const film = { id: 'yhx:1:/film', name: 'Dark Summoner To Dekiteiru' };
const spare = lang => new Promise(resolve => {
  const list = [{ id: 1, name: 'Test', lang }, { id: 1644229026, name: 'Bilibili', lang: 'vi' }];
  window.YumiExt = {
    listSources: cb => cb(null, list),
    findSource: (id, cb) => { const s = list.find(x => String(x.id) === String(id)); cb(s ? null : new Error('none'), s); },
    call: (_src, method, args, cb) => cb(null, method === 'search' ? { list: uploads.map(name => ({ name, link: name })) } : { episodes: [{ name: 'Xem video', url: args[0] }] }),
    videos: (src, url, cb) => src.id === 1 ? cb(new Error('no stream')) : cb(null, { servers: [{ id: 'sv0', label: url, url }], subtitles: [] })
  };
  ui.resolveEpisode(film, { id: '/e12', name: 'Tập 12' }, (err, value) => resolve({ err, value }));
});
assert.equal((await spare('vi')).err.message, 'no stream');
uploads.push('Dark Summoner to Dekiteiru - Tập 12 Vietsub');
assert.equal((await spare('vi')).value.servers[0].url, 'Dark Summoner to Dekiteiru - Tập 12 Vietsub');
assert.equal((await spare('en')).err.message, 'no stream');
console.log('source error cases completed');
