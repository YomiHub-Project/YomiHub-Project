/* The watch page of a source as the last server of an episode ("yhweb:" links), shown inside the player.
 * The page runs in a frame that may not open windows or replace the app. The film is taken out of it to fill the screen
 * and adverts are dealt with by js/webclean.js. Nothing of the page's own protection is removed: a page that refuses
 * frames, asks for a check or needs a newer engine is reported as such. */
(function (root) {
  'use strict';

  var STEP = 40;
  var POLL = 700;
  var WATCH = 60;          /* looking for new documents while the page loads: an ad script has to be met before it runs */
  var WATCH_LATER = 500;
  var LOADING = 20000;
  var CLIP_WAIT = 8000;
  var SHORT = 60;          /* seconds; an advert or a trailer is shorter, a film is not */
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

  /* every document of the page that can be read */
  function eachDoc(doc, depth, fn) {
    var list, i;
    if (!doc || !doc.documentElement || depth > DEPTH) return;
    fn(doc);
    list = doc.getElementsByTagName('iframe');
    for (i = 0; i < list.length; i++) eachDoc(docOf(list[i]), depth + 1, fn);
  }

  function isLong(v) { return v.duration >= SHORT; }

  /* the film on the page or in the frames inside it, with the elements that lead to it. What runs for a minute or more
   * comes before a larger advert or trailer */
  function findVideo(doc, depth) {
    var best = null;
    var list, i, r, inner;
    function better(x) { return !best || (x.lasts !== best.lasts ? x.lasts : x.size > best.size); }
    if (!doc || depth > DEPTH) return null;
    list = doc.getElementsByTagName('video');
    for (i = 0; i < list.length; i++) {
      r = list[i].getBoundingClientRect();
      inner = { video: list[i], chain: [list[i]], size: r.width * r.height, lasts: isLong(list[i]) };
      if ((list[i].currentSrc || list[i].src || list[i].readyState) && inner.size > 0 && better(inner)) best = inner;
    }
    list = doc.getElementsByTagName('iframe');
    for (i = 0; i < list.length; i++) {
      inner = findVideo(docOf(list[i]), depth + 1);
      if (!inner || !better(inner)) continue;
      inner.chain.push(list[i]);
      best = inner;
    }
    return best;
  }

  /* only the film is left to see. A parent with a transform or a filter would hold it inside its own box */
  var UP = 'transform:none!important;-webkit-transform:none!important;filter:none!important;-webkit-filter:none!important;' +
    'perspective:none!important;contain:none!important;will-change:auto!important;clip:auto!important;-webkit-clip-path:none!important;' +
    'opacity:1!important;overflow:visible!important;animation:none!important;transition:none!important;';
  var FILM = 'visibility:visible!important;position:fixed!important;left:0!important;top:0!important;width:100%!important;height:100%!important;' +
    'min-width:0!important;min-height:0!important;max-width:none!important;max-height:none!important;margin:0!important;padding:0!important;border:0!important;' +
    'z-index:2147483647!important;background:#000!important;transform:none!important;-webkit-transform:none!important;opacity:1!important;';
  var FILL = 'body *{visibility:hidden!important}[data-yh-fill="up"]{' + UP + '}[data-yh-fill="film"]{' + FILM + '}video[data-yh-fill="film"]{object-fit:contain!important}' +
    'html,body{background:#000!important;overflow:hidden!important}';

  function unfill(run) {
    var i;
    for (i = 0; i < (run.marked || []).length; i++) run.marked[i].removeAttribute('data-yh-fill');
    for (i = 0; i < (run.sheets || []).length; i++) if (run.sheets[i].parentNode) run.sheets[i].parentNode.removeChild(run.sheets[i]);
    run.marked = [];
    run.sheets = [];
  }
  function fill(run) {
    var i, n, st, doc;
    unfill(run);
    /* the last one is a frame of the page itself, not the frame of the app */
    for (i = 0; i < run.found.chain.length; i++) {
      n = run.found.chain[i];
      doc = n.ownerDocument;
      st = doc.createElement('style');
      st.textContent = FILL;
      (doc.head || doc.documentElement).appendChild(st);
      run.sheets.push(st);
      n.setAttribute('data-yh-fill', 'film');
      run.marked.push(n);
      for (n = n.parentNode; n && n.nodeType === 1; n = n.parentNode) { n.setAttribute('data-yh-fill', 'up'); run.marked.push(n); }
    }
  }

  /* an advert in the player of the page is not the film: no place to keep, nothing to control */
  function video() { return cur && cur.found && !cur.ad ? cur.found.video : null; }

  function cursor(on) {
    var c = el('player-web-cursor');
    if (!cur || !c) return;
    cur.pointer = !!on;
    /* the pointer is for the page, so the page is shown with it */
    if (cur.filled) { if (on) unfill(cur); else if (!cur.marked.length) fill(cur); }
    c.className = 'player-web-cursor' + (on ? '' : ' is-hidden');
    c.style.left = cur.x + 'px';
    c.style.top = cur.y + 'px';
  }

  function adopt(found) {
    var run = cur;
    var v = found.video;
    var last = -1;
    var since = Date.now();
    if (run.filled) unfill(run);
    run.filled = false;
    cur.found = found;
    run.ad = !!root.YumiClean && root.YumiClean.adPlaying(v);
    /* by object: the page may take the same <video> out and put it back, which adopts it again */
    function mine() { return cur === run && run.found === found; }
    function begin() {
      if (!mine() || run.ad) return;
      /* a clip before the film had used up the place, and the film has come in the same or another <video> */
      if (!run.sec && run.saved > 0 && run.placedOn < SHORT && isLong(v)) run.sec = run.saved;
      if (run.sec > v.duration && !isLong(v)) return;  /* the place belongs to something longer */
      if (run.sec > 0 && v.duration > 1) {
        if (v.readyState < 1) return;  /* too early to move; loadedmetadata comes next */
        try { v.currentTime = Math.min(run.sec, v.duration - 1); } catch (e) {
          run.tries = (run.tries || 0) + 1;
          if (run.tries < 4) return;  /* not ready to move yet: the next tick tries again */
        }
        run.sec = 0;
        run.placedOn = v.duration;
      } else if (v.duration === Infinity || (v.duration > 0 && v.duration <= 1)) {
        run.sec = 0;  /* live, or too short: no place to go back to. NaN waits for durationchange */
      }
    }
    v.addEventListener('loadedmetadata', begin);
    v.addEventListener('durationchange', begin);
    if (v.readyState >= 1) begin();
    v.addEventListener('timeupdate', function () {
      if (!mine() || run.ad) return;
      if (run.sec > 0) begin();
      if (run.sec > 0) return;
      /* a short clip may run beside the film or before it: the page stays in view until it has lasted */
      if (!run.filled && v.currentTime > 0 && !v.paused && (isLong(v) || Date.now() - since > CLIP_WAIT)) {
        run.filled = true;
        fill(run);
        if (v.muted && isLong(v)) v.muted = false;  /* the sound button of the page is out of reach now */
        cursor(false);
        if (run.opts.onPlaying) run.opts.onPlaying();
      }
      if (Math.abs(v.currentTime - last) >= 1) { last = v.currentTime; run.opts.onTick(); }
    });
    v.addEventListener('pause', function () { if (mine()) run.opts.onTick(); });
    v.addEventListener('ended', function () {
      if (!mine() || run.ad) return;
      if (v.duration > 300) { run.opts.onEnded(); return; }
      /* an advert ends as well, but then the film takes its place */
      setTimeout(function () { if (mine() && !run.ad && v.ended) run.opts.onEnded(); }, isLong(v) ? 3000 : 5000);
    });
  }

  /* a plain file or playlist can be played by the player of the TV; a film handed over piece by piece stays on the page */
  function offerStream(run) {
    var v = video();
    var src = v && v.currentSrc;
    /* a short clip may be an advert before the film: handing it over would close the page of the film */
    if (run.offered || !v || !isLong(v) || v.mediaKeys || !/^https?:/i.test(src || '') || v.readyState < 1) return;
    run.offered = true;
    if (run.opts.onStream) run.opts.onStream(src, run.url);
  }

  /* pages give the player its height with "aspect-ratio", which came with Chromium 88. On an older TV the box is
   * 0 high: nothing to see, and the player in it may not start */
  function giveHeight(doc) {
    var win = doc.defaultView;
    var tags = ['iframe', 'video'];
    var i, j, k, list, n, w;
    if (!win || (win.CSS && win.CSS.supports && win.CSS.supports('aspect-ratio', '1'))) return;
    for (i = 0; i < tags.length; i++) {
      list = doc.getElementsByTagName(tags[i]);
      for (j = 0; j < list.length; j++) {
        n = list[j];
        w = n.getBoundingClientRect().width;
        if (w < 300) continue;
        for (k = 0; k < 4 && n && n !== doc.body && n.getBoundingClientRect().height < 8; k++, n = n.parentElement) n.style.setProperty('height', Math.round(w * 9 / 16) + 'px', 'important');
      }
    }
  }

  function start(run, doc) {
    var v = run.found && run.found.video;
    if (run.filled || Date.now() - run.at > LOADING || (v && !v.paused && !v.ended && isLong(v))) return;
    if (v && v.paused && !v.ended && v.readyState > 1) {
      try { var p = v.play(); if (p && p['catch']) p['catch'](function () {}); } catch (e) {}
      return;
    }
    eachDoc(doc, 0, function (d) { if (d.__yhClean && !root.YumiClean.isCheck(d)) root.YumiClean.pressPlay(d); });
  }

  /* an engine too old for the scripts of the page: true while the page is being read and written anew */
  function modern(run, d) {
    var M = root.YumiModern;
    var win = d.defaultView;
    var key = String(d.URL).split('#')[0];
    if (!M || !win || !M.needed() || run.plain[key]) return false;
    if (win.__yhNew) return !win.__yhDone;
    if (run.checked && d.readyState === 'loading') return true;
    if (root.YumiClean.isCheck(d) || !/^https?:/i.test(key)) return false;
    if (!M.renew(d, done)) return false;
    run.renewing = (run.renewing || 0) + 1;
    return true;
    function done(ok) {
      win.__yhDone = true;
      run.renewing--;
      if (!ok) run.plain[key] = true;
      if (cur === run) run.at = Math.max(run.at, Date.now() - POLL);  /* the page starts now */
    }
  }

  /* the film as an address of its own: the page and its adverts are left behind */
  function found(run, local, c) {
    if (cur !== run || run.offered || !run.opts.onStream) return;
    run.offered = true;
    run.opts.onStream(c.url || 'list', run.url, local);
  }

  /* what the source asks to hide on its page (#yhhide=), e.g. a box in front of the film. Hides only, runs nothing */
  function hideRules(url) {
    var m = /#(?:.*&)?yhhide=([^&]+)/.exec(url || '');
    var text = '';
    try { text = m ? decodeURIComponent(m[1]) : ''; } catch (e) {}
    return text.split('\n').slice(0, 20).filter(function (x) { return x && x.length < 200 && !/[{}<>;@\\]|\/\*/.test(x); })
      .map(function (x) { return (x.indexOf(':') === -1 ? x + ':not(video)' : x) + '{display:none!important}'; }).join('\n');
  }
  function hideIn(d, css) {
    var st;
    if (!css || d.__yhHide || !(d.head || d.documentElement)) return;
    d.__yhHide = true;
    st = d.createElement('style');
    st.textContent = css;
    (d.head || d.documentElement).appendChild(st);
  }

  /* often while the page loads, then now and then for what it adds later */
  function watch(run) {
    var clean = root.YumiClean;
    var v;
    if (cur !== run || !clean) return;
    try {
      eachDoc(docOf(run.frame), 0, function (d) {
        if (d.defaultView && run.finder && !clean.isCheck(d)) root.YumiStream.hook(d.defaultView, run.finder.tell);
        if (d.__yhClean || d.URL === 'about:blank' || modern(run, d)) return;
        /* the bridge met a browser check here: wait until the page can be told from it */
        if ((run.checked && d.readyState === 'loading') || clean.isCheck(d)) return;
        clean.install(d);
        hideIn(d, run.hide);
      });
      eachDoc(docOf(run.frame), 0, function (d) {
        var list = d.getElementsByTagName('video');
        for (var i = 0; i < list.length; i++) if (clean.adPlaying(list[i])) clean.skipAd(list[i]); else clean.adOver(list[i]);
      });
      v = run.found && run.found.video;
      run.ad = !!v && clean.adPlaying(v);
    } catch (e) {}
    run.watcher = setTimeout(function () { watch(run); }, run.ad || Date.now() - run.at < LOADING ? WATCH : WATCH_LATER);
  }

  /* Tizen 3.0 and older have no let or class outside strict mode, which the players of many pages are written in */
  function oldEngine() { try { new Function('let a = 1; class B {}'); return false; } catch (e) { return true; } }

  /* why no film yet, from the page itself: a check met by the bridge may have let the TV in */
  function help(doc, checked) {
    if (!doc) return checked ? 'web_check' : 'web_no_control';
    if (root.YumiClean && root.YumiClean.isCheck(doc)) return 'web_check';
    return oldEngine() ? 'web_old' : 'web_help';
  }

  function poll(run) {
    var doc, found;
    if (cur !== run) return;
    doc = docOf(run.frame);
    run.access = !!(doc && doc.body && doc.URL !== 'about:blank');
    /* keys belong to the app, or Return would no longer work */
    if (document.activeElement === run.frame) { try { run.frame.blur(); root.focus(); } catch (e) {} }
    if (run.found && !(run.found.video.ownerDocument && run.found.video.ownerDocument.defaultView && run.found.video.ownerDocument.documentElement.contains(run.found.video))) { unfill(run); run.found = null; run.filled = false; run.ad = false; }
    /* an advert sent the frame to its own page */
    if (run.access && root.YumiClean && root.YumiClean.isAd(doc.URL) && (run.back = (run.back || 0) + 1) < 3) { run.frame.src = run.url; return; }
    if (run.access && !run.filled) eachDoc(doc, 0, function (d) { if (d.__yhClean) giveHeight(d); });
    if (run.access && (!run.found || !isLong(run.found.video))) {
      found = findVideo(doc, 0);
      if (found && (!run.found || (found.lasts && found.video !== run.found.video))) {
        if (run.found) { try { run.found.video.pause(); } catch (e) {} }
        adopt(found);
      }
    }
    if (run.access && root.YumiClean) {
      if (run.filled && !run.pointer && !run.found.video.hasAttribute('data-yh-fill')) fill(run);
      start(run, doc);
      eachDoc(doc, 0, function (d) { if (d.__yhClean) { root.YumiClean.closeBoxes(d); if (!run.filled || !(run.found.video.currentTime > 30)) root.YumiClean.resume(d); } });
    }
    offerStream(run);
    /* lowering the scripts of a page takes half a minute on a slow TV */
    if (!run.helped && !run.found && !(run.renewing > 0 && Date.now() - run.at < 120000) && Date.now() - run.at > HELP_AFTER) {
      /* part of the page ran before it was written anew, and its player gave up: once more, its scripts are at hand now */
      if (run.access && !run.again && root.YumiModern && root.YumiModern.needed() && !root.YumiClean.isCheck(doc)) {
        run.again = true;
        run.at = Date.now();
        run.frame.src = 'about:blank';
        setTimeout(function () { if (cur === run && !run.offered) { run.at = Date.now(); run.frame.src = run.url; } }, 300);
        return;
      }
      run.helped = true;
      run.opts.onHelp(t(help(run.access ? doc : null, run.checked)));
    }
  }

  /* opts: url, sec, info(url, cb), onFail(text), onHelp(text), onTick(), onEnded(), onPlaying(), onStream(url, page, local), net (YumiExt.streamNet) */
  function open(opts) {
    var box = el('player-web');
    close();
    if (!box) { opts.onFail(t('web_no_frame')); return; }
    var run = cur = { opts: opts, url: opts.url, sec: opts.sec || 0, saved: opts.sec || 0, placedOn: 0, marked: [], sheets: [], at: Date.now(), x: Math.round(root.innerWidth / 2), y: Math.round(root.innerHeight / 2), plain: {} };
    run.hide = hideRules(opts.url);
    if (root.YumiStream && opts.net) run.finder = root.YumiStream.Finder(opts.net, function (local, c) { found(run, local, c); });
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
      watch(run);
    });
  }

  function close() {
    var run = cur;
    var box = el('player-web');
    var c = el('player-web-cursor');
    cur = null;
    if (run && run.timer) clearInterval(run.timer);
    if (run && run.watcher) clearTimeout(run.watcher);
    if (run && run.finder) run.finder.stop();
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
      node = root.YumiClean ? root.YumiClean.under(doc, x, y) : doc.elementFromPoint(x, y);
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
    /* what runs now may be a clip before the film: its place is not that of the episode */
    clip: function () { return !!(cur && cur.found && (cur.ad || !isLong(cur.found.video))); },
    _refusal: refusal,
    _help: help
  };
})(window);
