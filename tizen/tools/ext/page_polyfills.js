// What watch pages use and Chromium 47 (Tizen 3.0) lacks, next to the language itself (polyfills.js).
import './polyfills.js';
const add = (o, name, fn) => { if (o && !(name in o)) Object.defineProperty(o, name, { value: fn, writable: true, configurable: true }); };
const nodes = list => { const f = document.createDocumentFragment(); list.forEach(n => f.appendChild(typeof n === 'string' ? document.createTextNode(n) : n)); return f; };
window.__yhRe = (body, flags) => { try { return new RegExp(body, flags); } catch (e) { return /(?!)/; } };
[Element.prototype, Document.prototype, DocumentFragment.prototype].forEach(p => {
  add(p, 'append', function (...a) { this.appendChild(nodes(a)); });
  add(p, 'prepend', function (...a) { this.insertBefore(nodes(a), this.firstChild); });
  add(p, 'replaceChildren', function (...a) { while (this.firstChild) this.removeChild(this.firstChild); this.appendChild(nodes(a)); });
});
[Element.prototype, CharacterData.prototype].forEach(p => {
  add(p, 'before', function (...a) { if (this.parentNode) this.parentNode.insertBefore(nodes(a), this); });
  add(p, 'after', function (...a) { if (this.parentNode) this.parentNode.insertBefore(nodes(a), this.nextSibling); });
  add(p, 'replaceWith', function (...a) { if (this.parentNode) this.parentNode.replaceChild(nodes(a), this); });
});
add(Element.prototype, 'toggleAttribute', function (n, on) { const has = this.hasAttribute(n); const want = on === undefined ? !has : !!on; if (want && !has) this.setAttribute(n, ''); if (!want && has) this.removeAttribute(n); return want; });
add(Element.prototype, 'getAttributeNames', function () { return Array.from(this.attributes, a => a.name); });
add(NodeList.prototype, 'forEach', Array.prototype.forEach);
if (typeof Symbol === 'function') [NodeList, HTMLCollection].forEach(C => add(C.prototype, Symbol.iterator, Array.prototype[Symbol.iterator]));
add(window, 'queueMicrotask', fn => { Promise.resolve().then(fn); });
add(window, 'requestIdleCallback', fn => setTimeout(() => fn({ didTimeout: false, timeRemaining: () => 10 }), 50));
add(window, 'cancelIdleCallback', id => clearTimeout(id));
if (!window.AbortController) {
  // requests go on; whoever listens is told
  window.AbortController = function () {
    const s = document.createElement('i'); s.aborted = false; this.signal = s;
    this.abort = () => { if (s.aborted) return; s.aborted = true; const e = new Event('abort'); if (s.onabort) s.onabort(e); s.dispatchEvent(e); };
  };
  window.AbortSignal = function () {};
}
const watcher = entry => function (fn) {
  const seen = []; let timer = 0;
  const look = () => { const out = []; seen.forEach(s => { const r = s.n.getBoundingClientRect(); const k = entry.key(r); if (k !== s.k) { s.k = k; out.push(entry.make(s.n, r)); } }); if (out.length) fn(out, this); };
  this.observe = n => { seen.push({ n }); if (!timer) timer = setInterval(look, 400); setTimeout(look, 0); };
  this.unobserve = n => { const i = seen.findIndex(s => s.n === n); if (i >= 0) seen.splice(i, 1); };
  this.disconnect = () => { seen.length = 0; clearInterval(timer); timer = 0; };
  this.takeRecords = () => [];
};
if (!window.IntersectionObserver) window.IntersectionObserver = watcher({ key: r => r.bottom > 0 && r.top < innerHeight && r.width > 0, make: (target, r) => { const isIntersecting = r.bottom > 0 && r.top < innerHeight && r.width > 0; return { target, isIntersecting, intersectionRatio: isIntersecting ? 1 : 0, boundingClientRect: r, intersectionRect: r, rootBounds: null, time: performance.now() }; } });
if (!window.ResizeObserver) window.ResizeObserver = watcher({ key: r => r.width + 'x' + r.height, make: (target, r) => ({ target, contentRect: { x: 0, y: 0, top: 0, left: 0, width: target.clientWidth || r.width, height: target.clientHeight || r.height } }) });
// play() answered nothing before Chromium 50
if (!document.createElement('video').play.__yh) {
  const play = HTMLMediaElement.prototype.play;
  const probe = document.createElement('audio');
  let answer; try { answer = probe.play(); } catch (e) {}
  if (answer) answer.catch(() => {}); else HTMLMediaElement.prototype.play = function () {
    const r = play.call(this);
    if (r) return r;
    return new Promise((ok, no) => {
      if (!this.paused && this.readyState > 2) return ok();
      const done = f => () => { this.removeEventListener('playing', a); this.removeEventListener('error', b); f(); };
      const a = done(ok), b = done(() => no(this.error || new Error('play')));
      this.addEventListener('playing', a); this.addEventListener('error', b);
    });
  };
}
