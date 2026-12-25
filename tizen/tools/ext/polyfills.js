// What the extensions expect from a current engine and Chromium 47 (Tizen 3.0) lacks. Runs before everything else.
const def = (o, name, fn) => { if (!o[name]) Object.defineProperty(o, name, { value: fn, writable: true, configurable: true, enumerable: false }); };
const G = self;
if (typeof G.globalThis === 'undefined') Object.defineProperty(G, 'globalThis', { value: G, writable: true, configurable: true });
def(Object, 'entries', o => Object.keys(o).map(k => [k, o[k]]));
def(Object, 'values', o => Object.keys(o).map(k => o[k]));
def(Object, 'fromEntries', it => { const o = {}; Array.from(it).forEach(e => { o[e[0]] = e[1]; }); return o; });
def(Object, 'getOwnPropertyDescriptors', o => { const r = {}; Reflect_ownKeys(o).forEach(k => { r[k] = Object.getOwnPropertyDescriptor(o, k); }); return r; });
function Reflect_ownKeys(o) { return Object.getOwnPropertyNames(o).concat(Object.getOwnPropertySymbols(o)); }
def(Object, 'hasOwn', (o, k) => Object.prototype.hasOwnProperty.call(o, k));
def(Array.prototype, 'includes', function (x, from) { for (let i = from || 0; i < this.length; i++) if (this[i] === x || (x !== x && this[i] !== this[i])) return true; return false; });
def(Array.prototype, 'flat', function (depth) {
  const d = depth === undefined ? 1 : depth, out = [];
  this.forEach(x => { if (Array.isArray(x) && d >= 1) Array.prototype.push.apply(out, x.flat(d - 1)); else out.push(x); });
  return out;
});
def(Array.prototype, 'flatMap', function (fn, self_) { return this.map(fn, self_).flat(1); });
def(Array.prototype, 'at', function (i) { i = Math.trunc(i) || 0; return this[i < 0 ? this.length + i : i]; });
def(Array.prototype, 'findLast', function (fn) { for (let i = this.length - 1; i >= 0; i--) if (fn(this[i], i, this)) return this[i]; });
const pad = (s, n, f) => { f = f === undefined ? ' ' : String(f); let p = ''; if (!f) return ''; while (p.length < n - s.length) p += f; return p.slice(0, Math.max(0, n - s.length)); };
def(String.prototype, 'padStart', function (n, f) { const s = String(this); return pad(s, n, f) + s; });
def(String.prototype, 'padEnd', function (n, f) { const s = String(this); return s + pad(s, n, f); });
def(String.prototype, 'trimStart', function () { return String(this).replace(/^[\s\uFEFF\xA0]+/, ''); });
def(String.prototype, 'trimEnd', function () { return String(this).replace(/[\s\uFEFF\xA0]+$/, ''); });
def(String.prototype, 'at', function (i) { const s = String(this); i = Math.trunc(i) || 0; return s.charAt(i < 0 ? s.length + i : i) || undefined; });
def(String.prototype, 'replaceAll', function (a, b) {
  if (a instanceof RegExp) return this.replace(a, b);
  const s = String(this), find = String(a);
  return s.replace(new RegExp(find.replace(/[.*+?^${}()|[\]\\]/g, '\\$&'), 'g'), typeof b === 'function' ? b : () => String(b));
});
def(String.prototype, 'matchAll', function (re) {
  const s = String(this), r = new RegExp(re instanceof RegExp ? re.source : re, re instanceof RegExp ? re.flags : 'g'), out = [];
  r.lastIndex = 0;
  let m;
  while ((m = r.exec(s))) { out.push(m); if (m[0] === '') r.lastIndex++; }
  return out[Symbol.iterator]();
});
if (!('flags' in RegExp.prototype)) Object.defineProperty(RegExp.prototype, 'flags', { configurable: true, get() { return (this.global ? 'g' : '') + (this.ignoreCase ? 'i' : '') + (this.multiline ? 'm' : '') + (this.unicode ? 'u' : '') + (this.sticky ? 'y' : ''); } });
def(Promise.prototype, 'finally', function (fn) { return this.then(v => Promise.resolve(fn()).then(() => v), e => Promise.resolve(fn()).then(() => { throw e; })); });
def(Promise, 'allSettled', it => Promise.all(Array.from(it).map(p => Promise.resolve(p).then(value => ({ status: 'fulfilled', value }), reason => ({ status: 'rejected', reason })))));
def(Promise, 'any', it => new Promise((ok, no) => { const l = Array.from(it), errs = []; let n = l.length; if (!n) no(new Error('All promises were rejected')); l.forEach((p, i) => Promise.resolve(p).then(ok, e => { errs[i] = e; if (!--n) { const x = new Error('All promises were rejected'); x.errors = errs; no(x); } })); }));

// URLSearchParams (Chromium 49) and URL.searchParams (51)
if (typeof G.URLSearchParams === 'undefined') {
  const enc = s => encodeURIComponent(s).replace(/%20/g, '+').replace(/[!'()~]/g, c => '%' + c.charCodeAt(0).toString(16).toUpperCase());
  const dec = s => { s = s.replace(/\+/g, ' '); try { return decodeURIComponent(s); } catch (e) { return s; } };
  G.URLSearchParams = class URLSearchParams {
    constructor(init) {
      this._l = [];
      if (init === undefined || init === null) return;
      if (typeof init === 'object' && typeof init[Symbol.iterator] === 'function') Array.from(init).forEach(e => this._l.push([String(e[0]), String(e[1])]));
      else if (typeof init === 'object') Object.keys(init).forEach(k => this._l.push([k, String(init[k])]));
      else String(init).replace(/^\?/, '').split('&').forEach(p => { if (!p) return; const i = p.indexOf('='); this._l.push(i < 0 ? [dec(p), ''] : [dec(p.slice(0, i)), dec(p.slice(i + 1))]); });
    }
    _c() { if (this._u) this._u(this.toString()); }
    get(k) { const e = this._l.find(x => x[0] === String(k)); return e ? e[1] : null; }
    getAll(k) { return this._l.filter(x => x[0] === String(k)).map(x => x[1]); }
    has(k) { return this._l.some(x => x[0] === String(k)); }
    append(k, v) { this._l.push([String(k), String(v)]); this._c(); }
    delete(k) { this._l = this._l.filter(x => x[0] !== String(k)); this._c(); }
    set(k, v) { const i = this._l.findIndex(x => x[0] === String(k)); if (i < 0) this._l.push([String(k), String(v)]); else { this._l[i] = [String(k), String(v)]; this._l = this._l.filter((x, j) => j <= i || x[0] !== String(k)); } this._c(); }
    forEach(fn, t) { this._l.forEach(e => fn.call(t, e[1], e[0], this)); }
    keys() { return this._l.map(e => e[0])[Symbol.iterator](); }
    values() { return this._l.map(e => e[1])[Symbol.iterator](); }
    entries() { return this._l.map(e => e.slice())[Symbol.iterator](); }
    [Symbol.iterator]() { return this.entries(); }
    sort() { this._l.sort((a, b) => (a[0] < b[0] ? -1 : a[0] > b[0] ? 1 : 0)); this._c(); }
    toString() { return this._l.map(e => enc(e[0]) + '=' + enc(e[1])).join('&'); }
  };
}
if (typeof G.URL === 'function' && !('searchParams' in G.URL.prototype)) {
  Object.defineProperty(G.URL.prototype, 'searchParams', { configurable: true, get() { const p = new G.URLSearchParams(this.search); p._u = s => { this.search = s; }; return p; } });
}
if (typeof G.AbortController === 'undefined') {
  G.AbortController = class AbortController { constructor() { this.signal = { aborted: false, addEventListener() {}, removeEventListener() {} }; } abort() { this.signal.aborted = true; } };
}
