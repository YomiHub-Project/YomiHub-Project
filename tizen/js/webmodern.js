/* Watch pages on the engine of older TVs (Tizen 3.0 is Chromium 47). Their scripts are written for current browsers and stop at
 * the first "let" or "?.", so no film ever starts. The page is read once more and written into its own document with the syntax
 * of its scripts lowered (ext/lower.js) and what the engine lacks added (ext/page_polyfills.js).
 * Only the syntax changes: a page's protection stays in place, and a browser check is never touched. */
(function (root) {
  'use strict';

  var MAX = 3000000;
  var WAIT = 15000;
  var KEEP = 40;            /* scripts kept between films */
  var worker = null, jobs = {}, seq = 0, polyfills = null, store = null;
  var memory = {}, order = [];
  var old = null;

  function needed() {
    if (api.force !== null) return api.force;
    if (old === null) { try { new Function('let a = 1; class B {} var c = a?.b, { d, ...e } = {}; async function f(g = 1) {}'); old = false; } catch (e) { old = true; } }
    return old;
  }

  function parses(code) { if (api.force) return false; try { new Function(code); return true; } catch (e) { return false; } }
  function hash(s) { var h = 5381, i; for (i = 0; i < s.length; i++) h = ((h * 33) ^ s.charCodeAt(i)) >>> 0; return s.length + '-' + h; }

  /* ---- kept between films, in the database of the app ---- */
  function db(cb) {
    var q;
    if (store !== null) { cb(store); return; }
    try {
      q = root.indexedDB.open('yh-lower', 1);
      q.onupgradeneeded = function () { q.result.createObjectStore('s'); };
      q.onsuccess = function () { store = q.result; cb(store); };
      q.onerror = function () { store = false; cb(false); };
    } catch (e) { store = false; cb(false); }
  }
  function load(key, cb) {
    if (memory[key]) { cb(memory[key]); return; }
    db(function (d) {
      var q;
      if (!d) { cb(null); return; }
      try { q = d.transaction('s').objectStore('s').get(key); q.onsuccess = function () { cb(q.result || null); }; q.onerror = function () { cb(null); }; } catch (e) { cb(null); }
    });
  }
  function keep(key, code) {
    memory[key] = code;
    order.push(key);
    if (order.length > KEEP) delete memory[order.shift()];
    if (code.length < 20000) return;
    db(function (d) {
      var s, c;
      if (!d) return;
      try {
        s = d.transaction('s', 'readwrite').objectStore('s');
        s.put(code, key);
        c = s.count();
        c.onsuccess = function () { if (c.result > KEEP) s.clear(); };
      } catch (e) {}
    });
  }

  /* code the engine can read; the script itself when it cannot be lowered */
  function lower(code, cb) {
    var key;
    if (!code || code.length > MAX || parses(code)) { cb(code); return; }
    key = hash(code);
    load(key, function (got) {
      var id;
      if (got) { cb(got); return; }
      if (!worker) {
        try { worker = new root.Worker('ext/lower.js'); } catch (e) { cb(code); return; }
        worker.onmessage = function (e) { var f = jobs[e.data.id]; delete jobs[e.data.id]; if (f) f(e.data); };
        worker.onerror = function () { var k, l = jobs; jobs = {}; worker = null; for (k in l) if (l.hasOwnProperty(k)) l[k]({}); };
      }
      id = ++seq;
      jobs[id] = function (r) { if (r.code) keep(key, r.code); cb(r.code || code); };
      worker.postMessage({ id: id, code: code });
    });
  }

  function read(win, url, cb) {
    var x = new win.XMLHttpRequest();
    var done = false;
    function end(text) { if (!done) { done = true; cb(text, x); } }
    try {
      x.open('GET', url, true);
      x.timeout = WAIT;
      x.onload = function () { end(x.status >= 200 && x.status < 300 ? x.responseText : null); };
      x.onerror = x.ontimeout = function () {
        /* a host that lets only script tags in: through the bridge */
        if (done || !root.YumiExt || !root.YumiExt.read) { end(null); return; }
        root.YumiExt.read(url, win.location.href, function (e, text) { end(e ? null : text); });
      };
      x.send();
    } catch (e) { end(null); }
  }

  function ownPolyfills(cb) {
    var x;
    if (polyfills !== null) { cb(polyfills); return; }
    x = new root.XMLHttpRequest();
    x.open('GET', 'ext/page_polyfills.js', true);
    x.onload = function () { polyfills = x.responseText || ''; cb(polyfills); };
    x.onerror = function () { cb(''); };
    x.send();
  }

  /* players look at their own <script> for the folder of their other files */
  function named(code, url) {
    if (!url) return code;
    return '(function(){var s=document.currentScript;if(s)try{Object.defineProperty(s,"src",{value:' + JSON.stringify(url).replace(/</g, '\\u003c') + ',configurable:true})}catch(e){}})();\n' + code;
  }
  function inline(code) { return code.replace(/<\/(script)/gi, '<\\/$1').replace(/<!--/g, '<\\!--'); }
  function isScript(n) { return !n.type || /^(text|application)\/(x-)?(java|ecma)script/i.test(n.type); }

  /* a script added by another one: read, lowered and put in as text; order among async scripts was never promised */
  function guard(win) {
    var names = ['appendChild', 'insertBefore'];
    function wrap(name) {
      var proto = win.Node.prototype;
      var own = proto[name];
      proto[name] = function (n) {
        var self = this, args = arguments, url;
        /* the page runs while it is written, before webclean.js has had its first look at it */
        if (n && /^(SCRIPT|IFRAME)$/i.test(n.tagName) && root.YumiClean && root.YumiClean.isAd(n.src)) {
          win.setTimeout(function () { try { n.dispatchEvent(new win.Event('error')); } catch (e) {} }, 0);
          return n;
        }
        if (!n || String(n.tagName).toUpperCase() !== 'SCRIPT' || n.__yhLow || !isScript(n)) return own.apply(self, args);
        url = n.getAttribute('src') ? n.src : '';
        if (!url && parses(n.text)) return own.apply(self, args);
        if (url && !/^https?:/i.test(url)) return own.apply(self, args);
        n.__yhLow = true;
        function put(code) {
          if (code !== null && (url || code !== n.text)) { n.removeAttribute('src'); n.text = named(code, url); }
          try { if (self.ownerDocument && self.ownerDocument.defaultView === win) own.call(self, n, name === 'insertBefore' && args[1] && args[1].parentNode === self ? args[1] : null); } catch (e) { try { win.document.head.appendChild(n); } catch (e2) {} }
          if (url && code !== null) win.setTimeout(function () { try { n.dispatchEvent(new win.Event('load')); } catch (e) {} }, 0);
        }
        /* text runs where it is added: what follows counts on it */
        if (!url) { lower(n.text, put); return n; }
        read(win, url, function (text) { if (text === null) put(null); else lower(text, put); });
        return n;
      };
      if (name === 'appendChild') proto[name].__yhOwn = own;
    }
    if (win.__yhLower) return;
    win.__yhLower = true;
    /* insertBefore(n, null) is appendChild: one way in */
    for (var i = 0; i < names.length; i++) wrap(names[i]);
  }

  /* false: the page is left as it is. cb() once its own document has been written anew */
  function renew(doc, cb) {
    var win = doc.defaultView;
    if (!needed() || !win || !/^https?:/i.test(doc.URL) || win.__yhNew) return false;
    win.__yhNew = true;
    try { win.stop(); } catch (e) {}
    read(win, doc.URL, function (html, x) {
      var next, list, left, i;
      function giveUp(why) { if (root.YumiLogger) root.YumiLogger.warn('Web page left as it is: ' + why); win.__yhPlain = true; try { win.location.reload(); } catch (e) {} cb(false); }
      if (html === null || !/<(script|iframe|video|body)/i.test(html)) { giveUp(html === null ? 'not read, HTTP ' + (x && x.status) : 'no page'); return; }
      next = new root.DOMParser().parseFromString(html, 'text/html');
      if (root.YumiClean && root.YumiClean.isCheck(next)) { giveUp('browser check'); return; }
      list = [].filter.call(next.querySelectorAll('script'), isScript);
      left = list.length + 1;
      function ready() {
        var late = [], k, head, first;
        if (--left) return;
        if (!doc.defaultView || doc.defaultView !== win) return;
        for (k = 0; k < list.length; k++) if (list[k].hasAttribute('data-yh-late')) { late.push(list[k]); }
        for (k = 0; k < late.length; k++) { late[k].removeAttribute('data-yh-late'); next.body.appendChild(late[k]); }
        head = next.head || next.documentElement;
        first = next.createElement('script');
        ownPolyfills(function (code) {
          first.text = inline(code);
          head.insertBefore(first, head.firstChild);
          /* only the page itself may open its document again */
          win.__yhWrite = {
            html: '<!DOCTYPE html>' + next.documentElement.outerHTML,
            opened: function () { doc.__yhClean = false; guard(win); },
            end: function (e) { delete win.__yhWrite; if (e) giveUp(e.message); else cb(true); }
          };
          win.setTimeout(new win.Function('var w=window.__yhWrite;try{document.open();w.opened();document.write(w.html);document.close();w.end()}catch(e){w.end(e)}'), 0);
        });
      }
      function one(n) {
        var raw = n.getAttribute('src');
        var url = '';
        if (raw) { try { url = new root.URL(raw, baseOf(next, doc.URL)).href; } catch (e) {} }
        function put(code) {
          if (code !== null) {
            if (url) { n.removeAttribute('src'); if (n.defer && !n.async) n.setAttribute('data-yh-late', ''); n.removeAttribute('defer'); n.removeAttribute('async'); n.removeAttribute('integrity'); }
            n.textContent = inline(named(code, url));
          }
          ready();
        }
        if (raw && root.YumiClean && root.YumiClean.isAd(url)) { n.parentNode.removeChild(n); ready(); return; }
        if (!raw) { lower(n.textContent, function (c) { if (c !== n.textContent) put(c); else ready(); }); return; }
        if (!/^https?:/i.test(url)) { ready(); return; }
        read(win, url, function (text) { if (text === null) put(null); else if (parses(text)) ready(); else lower(text, put); });
      }
      for (i = 0; i < list.length; i++) one(list[i]);
      ready();
    });
    return true;
  }
  function baseOf(doc, url) { var b = doc.querySelector('base[href]'); try { return b ? new root.URL(b.getAttribute('href'), url).href : url; } catch (e) { return url; } }

  var api = root.YumiModern = {
    force: null,            /* the tests say so on a current browser */
    needed: needed,
    lower: lower,
    renew: renew,
    stop: function () { if (worker) { worker.terminate(); worker = null; } jobs = {}; }
  };
})(window);
