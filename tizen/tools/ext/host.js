// Extension host of the Samsung TV app: runs one source inside a Web Worker and gives it the same API as the phone
// app (overlay/lib/eval/javascript). All traffic goes through the loopback bridge (tizen/service/bridge.js).
import './polyfills.js';
import { Document, Element } from './dom.js';

const G = self;
let bridge = null; // {base, token}
let source = {};
let prefs = {};
let defaults = null;
let ext = null;

function post(path, value, timeout) {
  return new Promise((resolve, reject) => {
    const xhr = new XMLHttpRequest();
    xhr.open('POST', bridge.base + path + '?k=' + bridge.token, true);
    xhr.timeout = timeout;
    xhr.onload = () => { let v = null; try { v = nativeParse(xhr.responseText); } catch (e) { } if (v && !v.error) resolve(v); else reject(new Error((v && v.error) || 'Cầu mạng của TV trả lời HTTP ' + xhr.status)); };
    xhr.onerror = () => reject(new Error('Mất kết nối với cầu mạng của TV'));
    xhr.ontimeout = () => reject(new Error('Hết thời gian chờ trang'));
    xhr.send(JSON.stringify(value)); // text/plain: no CORS preflight
  });
}

const nativeParse = JSON.parse;
JSON.parse = function (text, reviver) {
  try { return nativeParse(text, reviver); } catch (e) {
    const t = ('' + text).trim();
    if (t.charAt(0) === '<') throw new Error(/cf-chl|challenge-platform|cloudflare|Just a moment/i.test(t) ? 'Trang đang bật kiểm tra Cloudflare, TV chưa mở được' : 'Máy chủ trả về trang HTML thay vì dữ liệu (trang lỗi, cần đăng nhập hoặc đã đổi)');
    if (!t) throw new Error('Máy chủ trả về dữ liệu rỗng');
    throw e;
  }
};

const form = map => Object.keys(map).map(k => encodeURIComponent(k) + '=' + encodeURIComponent(map[k] === null || map[k] === undefined ? '' : map[k])).join('&');
async function send(method, url, headers, body, opts) {
  const h = {}; let type = '';
  Object.keys(headers || {}).forEach(k => {
    const v = headers[k];
    if (v === null || v === undefined) return;
    h[k] = Array.isArray(v) ? v.join(k.toLowerCase() === 'cookie' ? '; ' : ', ') : String(v);
    if (k.toLowerCase() === 'content-type') type = h[k].toLowerCase();
  });
  let data = null;
  if (body !== null && body !== undefined) {
    if (typeof body === 'string') data = body;
    else if (type.indexOf('application/json') !== -1) data = JSON.stringify(body);
    else { data = form(body); if (!type) h['Content-Type'] = 'application/x-www-form-urlencoded; charset=utf-8'; }
    if (typeof body === 'string' && !type) h['Content-Type'] = 'text/plain; charset=utf-8';
  }
  let u = String(url || '').trim();
  if (u.indexOf('//') === 0) u = 'https:' + u;
  else if (!/^https?:/i.test(u) && source.baseUrl) u = source.baseUrl.replace(/\/+$/, '') + (u.charAt(0) === '/' ? '' : '/') + u;
  const follow = !(opts && opts.followRedirects === false);
  const r = await post('/fetch', { method, url: u, headers: h, body: data, follow, timeout: 25000 }, 70000);
  return { statusCode: r.statusCode, body: r.body, headers: r.headers, isRedirect: r.url !== u, request: { url: r.url, method, headers: h } };
}
class Client {
  constructor(reqcopyWith) { this.reqcopyWith = reqcopyWith; }
  head(u, h) { return send('HEAD', u, h, null, this.reqcopyWith); }
  get(u, h) { return send('GET', u, h, null, this.reqcopyWith); }
  post(u, h, b) { return send('POST', u, h, b, this.reqcopyWith); }
  put(u, h, b) { return send('PUT', u, h, b, this.reqcopyWith); }
  delete(u, h, b) { return send('DELETE', u, h, b, this.reqcopyWith); }
  patch(u, h, b) { return send('PATCH', u, h, b, this.reqcopyWith); }
}

function preferenceDefault(p) {
  if (p.listPreference) return (p.listPreference.entryValues || [])[p.listPreference.valueIndex || 0];
  if (p.multiSelectListPreference) return p.multiSelectListPreference.values;
  const o = p.editTextPreference || p.switchPreferenceCompat || p.checkBoxPreference || {};
  return o.value;
}
class SharedPreferences {
  get(key, def) {
    if (key in prefs) return prefs[key];
    if (!defaults && ext) {
      defaults = {};
      try { ext.getSourcePreferences().forEach(p => { defaults[p.key] = preferenceDefault(p); }); } catch (e) { }
    }
    const v = defaults ? defaults[key] : undefined;
    return v === undefined || v === null ? (def === undefined ? null : def) : v;
  }
  getString(key, def) { return key in prefs ? prefs[key] : def; }
  setString(key, value) { prefs[key] = value; G.postMessage({ op: 'pref', key, value }); }
}

class MProvider {
  get source() { return source; }
  get supportsLatest() { throw new Error('supportsLatest not implemented'); }
  getHeaders() { throw new Error('getHeaders not implemented'); }
  async getPopular() { throw new Error('getPopular not implemented'); }
  async getLatestUpdates() { throw new Error('getLatestUpdates not implemented'); }
  async search() { throw new Error('search not implemented'); }
  async getDetail() { throw new Error('getDetail not implemented'); }
  async getPageList() { throw new Error('getPageList not implemented'); }
  async getVideoList() { throw new Error('getVideoList not implemented'); }
  async getHtmlContent() { throw new Error('getHtmlContent not implemented'); }
  async cleanHtmlContent() { throw new Error('cleanHtmlContent not implemented'); }
  getFilterList() { return []; }
  getSourcePreferences() { return []; }
}

const S = String.prototype;
S.substringAfter = function (p) { const i = this.indexOf(p); return i < 0 ? String(this) : this.substring(i + p.length); };
S.substringAfterLast = function (p) { return this.split(p).pop(); };
S.substringBefore = function (p) { const i = this.indexOf(p); return i < 0 ? String(this) : this.substring(0, i); };
S.substringBeforeLast = function (p) { const i = this.lastIndexOf(p); return i < 0 ? String(this) : this.substring(0, i); };
S.substringBetween = function (l, r) { const a = this.indexOf(l); if (a < 0) return ''; const b = this.indexOf(r, a + l.length); return b < 0 ? '' : this.substring(a + l.length, b); };

const log = m => { try { G.postMessage({ op: 'log', text: (typeof m === 'object' ? JSON.stringify(m) : String(m)).slice(0, 500) }); } catch (e) { } };
G.console = { log, warn: log, error: log, info: log, debug: log };
G.Client = Client; G.MProvider = MProvider; G.SharedPreferences = SharedPreferences; G.Document = Document; G.Element = Element;
// Needs a real web page (a script inside a WebView). The TV host has none: sources get an empty answer, like on a timeout.
G.evaluateJavascriptViaWebview = async () => '';
['cryptoHandler', 'encryptAESCryptoJS', 'decryptAESCryptoJS', 'decryptAESGCM', 'deobfuscateJsPassword', 'unpackJs', 'unpackJsAndCombine', 'parseDates'].forEach(n => {
  G[n] = () => { throw new Error('Bản TV chưa có hàm ' + n); };
});

G.yhPref = (key, def) => { try { const v = new SharedPreferences().get(key); return v === undefined || v === null || v === '' ? def : v; } catch (e) { return def; } };
G.yhBase = e => { let d = ('' + G.yhPref('yh_domain', (e && e.source && e.source.baseUrl) || '')).trim(); if (!/^https?:\/\//i.test(d)) d = 'https://' + d; return d.replace(/\/+$/, ''); };
G.yhAbs = (base, u) => { if (!u) return ''; u = ('' + u).trim(); if (u.indexOf('//') === 0) return 'https:' + u; if (/^https?:\/\//i.test(u)) return u; return base.replace(/\/+$/, '') + (u.charAt(0) === '/' ? '' : '/') + u; };
G.yhText = s => (s || '').replace(/\s+/g, ' ').trim();
G.yhStatus = t => {
  if (t === null || t === undefined) return 5;
  if (typeof t === 'number' && t >= 0 && t <= 5) return Math.floor(t);
  t = String(typeof t === 'object' ? t.name || t.status || t.title || t.label || '' : t).toLowerCase();
  if (/hoàn|complete|full|finished|đã kết thúc/.test(t)) return 1;
  if (/tạm ngưng|hiatus|drop/.test(t)) return 2;
  if (/đang|ongoing|airing|updating|cập nhật/.test(t)) return 0;
  return 5;
};

function load(m) {
  bridge = m.bridge; source = m.source || {}; prefs = m.prefs || {};
  // indirect eval = global scope, so `class DefaultExtension` / `var DefaultExtension` can be reached afterwards
  (0, eval)(m.code + '\n;self.__yhExt = typeof extention !== "undefined" && extention ? extention : typeof DefaultExtension !== "undefined" ? new DefaultExtension() : null;');
  ext = G.__yhExt;
  if (!ext) throw new Error('Không thấy phần chạy của nguồn');
  let latest = true;
  try { latest = !!ext.supportsLatest; } catch (e) { }
  return { supportsLatest: latest };
}
const text = v => (v === null || v === undefined ? '' : String(v));
const METHODS = {
  load,
  setPref: m => { prefs[m.key] = m.value; return true; },
  headers: m => { let h = {}; try { h = ext.getHeaders(m.args[0]) || {}; } catch (e) { } const o = {}; Object.keys(h).forEach(k => { o[k] = text(h[k]); }); return o; },
  preferences: () => { try { return ext.getSourcePreferences() || []; } catch (e) { return []; } },
  call: m => ext[m.method].apply(ext, m.args),
};
G.onmessage = async e => {
  const m = e.data;
  try {
    const value = await METHODS[m.op](m);
    G.postMessage({ id: m.id, ok: true, json: JSON.stringify(value === undefined ? null : value) });
  } catch (err) {
    G.postMessage({ id: m.id, ok: false, error: text((err && err.message) || err) || 'Lỗi không rõ' });
  }
};
G.postMessage({ op: 'ready' });
