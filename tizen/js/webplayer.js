/* The watch page of a source as the last server of an episode ("yhweb:" links), shown inside the player.
 * The page runs in a frame that may not open windows or replace the app. Nothing of the page's own protection is
 * removed: a page that refuses frames, asks for a check or needs a newer engine is reported as such. */
(function (root) {
  'use strict';

  var STEP = 40;
  var POLL = 700;
  var HELP_AFTER = 25000;
  var DEPTH = 4;
  var cur = null;

  function t(key) { return root.YumiI18n ? root.YumiI18n.t(key) : key; }
  function el(id) { return document.getElementById(id); }

  /* the bridge met a browser check: the engine of the TV may still be let in, so the page is tried as it is */
  function checked(info) {
    var h = (info && info.headers) || {};
    return !!(h['cf-mitigated'] || (info && info.statusCode === 403 && /cloudflare/i.test(String(h.server || ''))));
  }

  /* null when the page may be framed, else the reason shown to the viewer */
  function refusal(info) {
    var h = (info && info.headers) || {};
    var csp = String(h['content-security-policy'] || '');
    var anc = /frame-ancestors\s+([^;]*)/i.exec(csp);
    if (checked(info)) return null;
    if (info && info.statusCode >= 400) return t('web_http') + ' ' + info.statusCode;
    if (anc) return /(^|\s)\*(\s|$)/.test(anc[1]) ? null : t('web_no_frame');
    if (/deny|sameorigin/i.test(String(h['x-frame-options'] || ''))) return t('web_no_frame');
    return null;
  }

  function docOf(frame) {
    try { return frame.contentDocument || (frame.contentWindow && frame.contentWindow.document) || null; } catch (e) { return null; }
  }

  /* the largest film on the page or in the frames inside it, with the elements that lead to it */
  function findVideo(doc, depth) {
    var best = null;
    var size = 0;
    var list, i, r, inner;
    if (!doc || depth > DEPTH) return null;
    list = doc.getElementsByTagName('video');
    for (i = 0; i < list.length; i++) {
      r = list[i].getBoundingClientRect();
      if ((list[i].currentSrc || list[i].src || list[i].readyState) && r.width * r.height > size) { size = r.width * r.height; best = { video: list[i], chain: [list[i]] }; }
    }
    if (best) return best;
    list = doc.getElementsByTagName('iframe');
    for (i = 0; i < list.length; i++) {
      inner = findVideo(docOf(list[i]), depth + 1);
      if (inner) { inner.chain.push(list[i]); return inner; }
    }
    return null;
  }

  function fill(chain) {
    var css = { position: 'fixed', left: '0', top: '0', width: '100%', height: '100%', 'max-width': 'none', 'max-height': 'none', margin: '0', 'z-index': '2147483000', background: '#000' };
    var i, k;
    for (i = 0; i < chain.length; i++) for (k in css) if (css.hasOwnProperty(k)) chain[i].style.setProperty(k, css[k], 'important');
  }

  function video() { return cur && cur.found ? cur.found.video : null; }

  function cursor(on) {
    var c = el('player-web-cursor');
    if (!cur || !c) return;
    cur.pointer = !!on;
    c.className = 'player-web-cursor' + (on ? '' : ' is-hidden');
    c.style.left = cur.x + 'px';
    c.style.top = cur.y + 'px';
  }

  function adopt(found) {
    var run = cur;
    var v = found.video;
    var last = -1;
    cur.found = found;
    /* by object: the page may take the same <video> out and put it back, which adopts it again */
    function mine() { return cur === run && run.found === found; }
    function begin() {
      if (!mine()) return;
      if (run.sec > 0 && v.duration > 1) {
        if (v.readyState < 1) return;  /* too early to move; loadedmetadata comes next */
        try { v.currentTime = Math.min(run.sec, v.duration - 1); } catch (e) {
          run.tries = (run.tries || 0) + 1;
          if (run.tries < 4) return;  /* not ready to move yet: the next tick tries again */
        }
        run.sec = 0;
      } else if (v.duration === Infinity || (v.duration > 0 && v.duration <= 1)) {
        run.sec = 0;  /* live, or too short: no place to go back to. NaN waits for durationchange */
      }
    }
    v.addEventListener('loadedmetadata', begin);
    v.addEventListener('durationchange', begin);
    if (v.readyState >= 1) begin();
    v.addEventListener('timeupdate', function () {
      if (!mine()) return;
      if (run.sec > 0) begin();
      if (run.sec > 0) return;
      if (!run.filled && v.currentTime > 0 && !v.paused) {
        run.filled = true;
        fill(found.chain);
        cursor(false);
        if (run.opts.onPlaying) run.opts.onPlaying();
      }
      if (Math.abs(v.currentTime - last) >= 1) { last = v.currentTime; run.opts.onTick(); }
    });
    v.addEventListener('pause', function () { if (mine()) run.opts.onTick(); });
    v.addEventListener('ended', function () { if (mine()) run.opts.onEnded(); });
  }

  /* a plain file or playlist can be played by the player of the TV; a film handed over piece by piece stays on the page */
  function offerStream(run) {
    var v = video();
    var src = v && v.currentSrc;
    if (run.offered || !v || v.mediaKeys || !/^https?:/i.test(src || '') || v.readyState < 1) return;
    run.offered = true;
    if (run.opts.onStream) run.opts.onStream(src, run.url);
  }

  function poll(run) {
    var doc, found;
    if (cur !== run) return;
    doc = docOf(run.frame);
    run.access = !!(doc && doc.body && doc.URL !== 'about:blank');
    /* keys belong to the app, or Return would no longer work */
    if (document.activeElement === run.frame) { try { run.frame.blur(); root.focus(); } catch (e) {} }
    if (run.found && !(run.found.video.ownerDocument && run.found.video.ownerDocument.defaultView && run.found.video.ownerDocument.documentElement.contains(run.found.video))) { run.found = null; run.filled = false; }
    if (run.access && !run.found) {
      found = findVideo(doc, 0);
      if (found) adopt(found);
    }
    offerStream(run);
    if (!run.helped && !run.found && Date.now() - run.at > HELP_AFTER) {
      run.helped = true;
      run.opts.onHelp(t(run.checked ? 'web_check' : run.access ? 'web_help' : 'web_no_control'));
    }
  }

  /* opts: url, sec, info(url, cb), onFail(text), onHelp(text), onTick(), onEnded(), onPlaying(), onStream(url, page) */
  function open(opts) {
    var box = el('player-web');
    close();
    if (!box) { opts.onFail(t('web_no_frame')); return; }
    var run = cur = { opts: opts, url: opts.url, sec: opts.sec || 0, at: Date.now(), x: Math.round(root.innerWidth / 2), y: Math.round(root.innerHeight / 2) };
    opts.info(opts.url, function (err, info) {
      if (cur !== run) return;
      var why = err ? err.message : refusal(info);
      if (why) { close(); opts.onFail(why); return; }
      run.checked = checked(info);
      var f = document.createElement('iframe');
      f.setAttribute('sandbox', 'allow-scripts allow-same-origin allow-forms');
      f.setAttribute('allow', 'autoplay; encrypted-media');
      f.setAttribute('tabindex', '-1');
      f.className = 'player-web-frame';
      f.src = opts.url;
      run.frame = f;
      run.at = Date.now();
      box.appendChild(f);
      box.className = 'player-web';
      cursor(true);
      run.timer = setInterval(function () { poll(run); }, POLL);
    });
  }

  function close() {
    var run = cur;
    var box = el('player-web');
    var c = el('player-web-cursor');
    cur = null;
    if (run && run.timer) clearInterval(run.timer);
    if (run && run.frame) {
      run.frame.src = 'about:blank';
      if (run.frame.parentNode) run.frame.parentNode.removeChild(run.frame);
    }
    if (box) box.className = 'player-web is-hidden';
    if (c) c.className = 'player-web-cursor is-hidden';
  }

  function press() {
    var doc = cur && docOf(cur.frame);
    var x = cur.x, y = cur.y, node = null, r, i, inner, names, ev;
    for (i = 0; i <= DEPTH && doc; i++) {
      node = doc.elementFromPoint(x, y);
      if (!node || String(node.tagName).toUpperCase() !== 'IFRAME') break;
      inner = docOf(node);
      if (!inner) break;
      r = node.getBoundingClientRect();
      x -= r.left;
      y -= r.top;
      doc = inner;
    }
    if (!node) { cur.opts.onHelp(t('web_no_control')); return; }
    names = ['mousemove', 'mousedown', 'mouseup', 'click'];
    for (i = 0; i < names.length; i++) {
      ev = node.ownerDocument.createEvent('MouseEvents');
      ev.initMouseEvent(names[i], true, true, node.ownerDocument.defaultView, 1, x, y, x, y, false, false, false, false, 0, null);
      node.dispatchEvent(ev);
    }
  }

  /* arrows and OK while the pointer is shown; false = the player handles the key as usual */
  function key(code) {
    if (!cur || !cur.frame || !cur.pointer) return false;
    if (code === 13) { press(); return true; }
    if (code < 37 || code > 40) return false;
    var now = Date.now();
    cur.fast = now - (cur.moved || 0) < 220 ? Math.min(4, (cur.fast || 1) + 0.4) : 1;
    cur.moved = now;
    var d = Math.round(STEP * cur.fast);
    var doc = docOf(cur.frame);
    var by = 0;
    if (code === 37) cur.x = Math.max(4, cur.x - d);
    if (code === 39) cur.x = Math.min(root.innerWidth - 8, cur.x + d);
    if (code === 38) { if (cur.y <= 8) by = -160; cur.y = Math.max(4, cur.y - d); }
    if (code === 40) { if (cur.y >= root.innerHeight - 12) by = 160; cur.y = Math.min(root.innerHeight - 8, cur.y + d); }
    if (by && doc && doc.defaultView) doc.defaultView.scrollBy(0, by);
    cursor(true);
    return true;
  }

  root.YumiWeb = {
    open: open,
    close: close,
    video: video,
    key: key,
    cursor: cursor,
    pointer: function () { return !!(cur && cur.pointer); },
    wanted: function () { return cur ? cur.sec : 0; },
    _refusal: refusal
  };
})(window);
