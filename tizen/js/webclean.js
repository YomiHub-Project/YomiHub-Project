/* Adverts on the watch page a source shows inside the player (js/webplayer.js): the work YomiAdBlock and the web player
 * do in the other versions (overlay/lib/yomihub/browser/adblock.dart, player/web_player.dart).
 * A widget may read the pages it frames but can not filter their network, so it works inside each document:
 * ad scripts and frames are taken out before they run, ad boxes hidden, marked ad clips muted and skipped.
 * Left alone: browser checks, sign-in and a player's own protection. */
(function (root) {
  'use strict';

  /* the same list as YomiAdBlock.hosts; tizen/tools/test/webclean.test.mjs compares the two */
  var HOSTS = [
    'doubleclick.net', 'googlesyndication.com', 'googleadservices.com', 'google-analytics.com', 'googletagmanager.com', 'googletagservices.com', 'adservice.google.com',
    'pagead2.googlesyndication.com', 'imasdk.googleapis.com', 'adnxs.com', 'adsrvr.org', 'amazon-adsystem.com', 'criteo.com', 'criteo.net', 'taboola.com',
    'outbrain.com', 'pubmatic.com', 'rubiconproject.com', 'openx.net', 'casalemedia.com', 'smartadserver.com', 'scorecardresearch.com', 'quantserve.com', 'moatads.com',
    'adform.net', 'yieldmo.com', 'teads.tv', 'media.net', 'zedo.com', 'popads.net', 'popcash.net', 'propellerads.com', 'propellerclick.com', 'adsterra.com',
    'adsterratools.com', 'highperformanceformat.com', 'profitablecpmrate.com', 'exoclick.com', 'exosrv.com', 'juicyads.com', 'trafficjunky.net', 'trafficjunky.com',
    'trafficstars.com', 'tsyndicate.com', 'hilltopads.net', 'adcash.com', 'clickadu.com', 'onclickads.net', 'onclkds.com', 'popunder.net', 'popmyads.com', 'mgid.com',
    'revcontent.com', 'yllix.com', 'a-ads.com', 'coinzilla.com', 'bidvertiser.com', 'admicro.vn', 'adtima.vn', 'eclick.vn', 'adnet.vn', 'ambient.vn', 'vcmedia.vn/ads',
    'adx.vn', 'yomedia.vn', 'adsota.com', 'adpia.vn', 'admatic.com.tr', 'blueseed.tv', 'ads.yahoo.com', 'advertising.com', 'adtech.de', 'serving-sys.com',
    'sharethrough.com', 'spotxchange.com', 'springserve.com', 'undertone.com', 'zergnet.com', 'adskeeper.com', 'realsrv.com', 'magsrv.com', 'adspyglass.com',
    'dtscout.com', 'vidoomy.com', 'pushnami.com', 'onesignal.com/sdks', 'push.express', 'notix.io', 'richpush.co', 'facebook.com/tr',
    'connect.facebook.net/en_US/fbevents', 'hotjar.com', 'clarity.ms'
  ];
  var AD_HOST = new RegExp('^https?://([a-z0-9-]+\\.)*(' + HOSTS.join('|').replace(/\./g, '\\.') + ')([/:?#]|$)', 'i');

  var HIDE = '.adsbygoogle,ins.adsbygoogle,[id^="google_ads_"],[id^="div-gpt-ad"],' +
    'iframe[src*="doubleclick"],iframe[src*="googlesyndication"],iframe[id^="google_ads"],' +
    '.ad-banner,.ads-banner,.banner-ads,.adsbox,.ad-container,.ads-container,' +
    '.advertisement,.advertising,[class*="ad-slot"],[id*="ad-slot"],' +
    '[class^="popup-ad"],[id^="popup-ad"],.catfish,.catfish-ads,#catfish,' +
    '.balloon-ads,.float-ads,.floating-ads,.sticky-ads,#sticky-ads,' +
    'a[href*="//ad."][target="_blank"] > img,div[data-ad],div[data-ad-slot],' +
    '#preload-ads,.preload-ads,#ads-preload,.ads-preload,.banner-catfish,#banner-catfish,.catfish-bottom,#catfish-bottom,' +
    '.float-left-ads,.float-right-ads,.ads-left,.ads-right,div[id^="adm-"],div[class^="adm-"],a[href*="bet"][target="_blank"] img';
  /* by site, as YomiAdBlock.tmDefaultSites */
  var SITE = {
    'animevietsub.nl': '#ads_location,.ads_location,#Ads,.Ads,#ads-player,.ad-floater',
    'rophimhd.com': '.ads,#ads,.banner-ads',
    'hotphim.org': '.ads,#ads,.ads-banner',
    'anime47.best': '.ads,#ads',
    'animevn.net': '.ads,#ads,.banner'
  };
  var CLOSE = '#close-catfish,.close-catfish,.btn-close-ads,#btn-close-ads,#close-ads,.close-ads';
  var SKIP = '.ytp-skip-ad-button,.ytp-ad-skip-button-modern,.ytp-ad-skip-button,.jw-skip,.videoAdUiSkipButton,' +
    '.vast-skip-button,.preroll-skip-button,.skip-ads,#skip-ads,.skip-ad,#skip-ad,.btn-skip-ads';
  var PLAY = '.jw-icon-display,.jw-display-icon-container,.art-control-play,.art-state,' +
    '.ytp-large-play-button,.vjs-big-play-button,.plyr__control--overlaid,.play-wrapper,.player-poster,' +
    '[class*="play-button"],[class*="btn-play"],[class*="playButton"],#play,.play';
  /* what players write on their own box while an advert runs in it */
  var AD_MARK = /(^|\s)(ad-showing|jw-flag-ads|vjs-ad-playing|vjs-ad-loading|ima-ad-playing|ads?-playing)(\s|$)/;
  var AD_LONGEST = 180;
  var blocked = 0;

  function isAd(url) { return AD_HOST.test(String(url || '').replace(/^\/\//, 'https://')); }
  function tag(n) { return String((n && n.tagName) || '').toUpperCase(); }
  function visible(n) {
    var r = n.getBoundingClientRect();
    var w = n.ownerDocument.defaultView;
    return r.width > 0 && r.height > 0 && !!w && w.getComputedStyle(n, null).visibility !== 'hidden';
  }
  function hide(n) { n.style.setProperty('display', 'none', 'important'); }

  /* a page only a person may pass is not touched at all */
  function isCheck(doc) {
    return /^https?:\/\/challenges\.cloudflare\.com\//i.test(doc.URL) || /^just a moment/i.test(doc.title || '') ||
      !!doc.querySelector('#challenge-form,#challenge-running,#challenge-stage');
  }

  /* false: the node may stay */
  function drop(n) {
    var name = tag(n);
    if ((name !== 'SCRIPT' && name !== 'IFRAME') || !isAd(n.src)) return false;
    blocked++;
    if (name === 'SCRIPT') n.type = 'javascript/blocked'; else n.src = 'about:blank';
    if (n.parentNode) n.parentNode.removeChild(n);
    /* one already being fetched runs all the same, unless it belongs to another document by then
     * (Chromium 47, Tizen 3.0, runs it even so: only the very first scripts of a page, met before the first look) */
    if (name === 'SCRIPT') n.ownerDocument.implementation.createDocument(null, 'x', null).adoptNode(n);
    return true;
  }

  /* a script added by another one has to be met before it enters the page, a removed one would still run */
  function guard(win, name) {
    var proto = win.Node.prototype;
    var own = proto[name];
    proto[name] = function (n) {
      if (n && (tag(n) === 'SCRIPT' || tag(n) === 'IFRAME') && isAd(n.src)) {
        blocked++;
        win.setTimeout(function () { try { n.dispatchEvent(new win.Event('error')); } catch (e) {} }, 0);
        return n;
      }
      return own.apply(this, arguments);
    };
  }

  function siteRules(doc) {
    var host = '';
    var k;
    try { host = doc.location.hostname; } catch (e) {}
    for (k in SITE) if (SITE.hasOwnProperty(k) && (host === k || host.slice(-k.length - 1) === '.' + k)) return ',' + SITE[k];
    return '';
  }

  /* once for each document, as early as it is seen. true = installed now */
  function install(doc) {
    var win = doc.defaultView;
    var list, i, st;
    if (!win || !doc.documentElement || doc.__yhClean) return false;
    doc.__yhClean = true;
    if (!win.__yhClean) {
      win.__yhClean = true;
      guard(win, 'appendChild');
      guard(win, 'insertBefore');
    }
    new win.MutationObserver(function (changes) {
      var a, b, n, inner, c;
      for (a = 0; a < changes.length; a++) for (b = 0; b < changes[a].addedNodes.length; b++) {
        n = changes[a].addedNodes[b];
        if (n.nodeType !== 1 || drop(n)) continue;
        inner = n.querySelectorAll('script[src],iframe[src]');
        for (c = 0; c < inner.length; c++) drop(inner[c]);
      }
    }).observe(doc.documentElement, { childList: true, subtree: true });
    list = doc.querySelectorAll('script[src],iframe[src]');
    for (i = 0; i < list.length; i++) drop(list[i]);
    st = doc.createElement('style');
    st.textContent = HIDE + siteRules(doc) + '{display:none!important}';
    (doc.head || doc.documentElement).appendChild(st);
    return true;
  }

  /* a link that would leave the page; only these buttons may be pressed for the viewer */
  function leaves(n) {
    var href;
    for (; n && n.nodeType === 1; n = n.parentNode) {
      if (tag(n) !== 'A') continue;
      href = String(n.getAttribute('href') || '').trim();
      return n.target === '_blank' || !(href === '' || href.charAt(0) === '#' || /^javascript:/i.test(href));
    }
    return false;
  }

  function pressFirst(doc, sel, max) {
    var list = doc.querySelectorAll(sel);
    var i, n;
    for (i = 0; i < list.length; i++) {
      n = list[i];
      if (n.disabled || (n.__yhPressed || 0) >= max || typeof n.click !== 'function' || leaves(n) || !visible(n)) continue;
      n.__yhPressed = (n.__yhPressed || 0) + 1;
      n.click();
      return true;
    }
    return false;
  }

  function adPlaying(v) {
    var n = v;
    var i;
    if (!v) return false;
    if (isAd(v.currentSrc)) return true;
    for (i = 0; n && n.nodeType === 1 && i < 10; i++, n = n.parentNode) if (AD_MARK.test(String(n.getAttribute('class') || ''))) return true;
    return false;
  }

  /* an advert in the film's own player: silent, its skip button pressed, else run to its end */
  function skipAd(v) {
    if (!v.muted) { v.muted = true; v.__yhHushed = true; }
    pressFirst(v.ownerDocument, SKIP, 20);
    if (/(^|\.)youtube(-nocookie)?\.com$/.test(v.ownerDocument.location.hostname)) return;
    if (v.duration > 1 && v.duration <= AD_LONGEST && v.currentTime < v.duration - 0.5) {
      try { v.currentTime = v.duration - 0.1; } catch (e) {}
    }
  }
  function adOver(v) { if (v.__yhHushed) { v.__yhHushed = false; v.muted = false; } }

  /* "Xem tiếp / Xem từ đầu" of the site: the app keeps the place itself, so the film only has to go on */
  var GO_ON = ['xem tiếp', 'continue', 'resume'];
  var AFRESH = ['từ đầu', 'xem từ đầu', 'start over', 'from the beginning'];
  var UNSAFE = /đăng nhập|đăng ký|xác minh|quảng cáo|tải ngay|tải xuống|cài đặt|\b(ads?|log ?in|sign ?in|sign ?up|register|verify|captcha|human|robot|download|install)\b/i;
  function label(n) { return String(n.textContent || n.value || '').replace(/\s+/g, ' ').trim().toLowerCase(); }
  function resume(doc) {
    var sel = 'button,[role="button"],a,input[type="button"],[onclick],[class*="btn"]';
    var list = doc.querySelectorAll(sel);
    var i, j, k, box, near;
    for (i = 0; i < list.length; i++) {
      if (GO_ON.indexOf(label(list[i])) < 0 || list[i].__yhPressed || leaves(list[i]) || !visible(list[i])) continue;
      box = list[i];
      for (j = 0; j < 4 && box.parentNode && box.parentNode !== doc.body && box.parentNode.nodeType === 1; j++) {
        box = box.parentNode;
        if (UNSAFE.test(box.textContent || '') || box.querySelector('input[type="password"],iframe')) break;
        near = box.querySelectorAll(sel);
        for (k = 0; k < near.length; k++) {
          if (AFRESH.indexOf(label(near[k])) < 0) continue;
          list[i].__yhPressed = 1;
          list[i].click();
          return true;
        }
      }
    }
    return false;
  }

  /* a see-through link laid over the player takes the first press on many film sites */
  function isTrap(n) {
    var doc = n.ownerDocument;
    var win = doc.defaultView;
    var r;
    while (n && n.nodeType === 1 && tag(n) !== 'A') n = n.parentNode;
    if (!n || n.nodeType !== 1) return null;
    if (isAd(n.href)) return n;
    r = n.getBoundingClientRect();
    return n.target === '_blank' && /^https?:/i.test(n.href) && n.hostname !== doc.location.hostname &&
      r.width * r.height > win.innerWidth * win.innerHeight * 0.3 ? n : null;
  }
  function under(doc, x, y) {
    var node = doc.elementFromPoint(x, y);
    var i, trap;
    for (i = 0; i < 6 && node; i++) {
      trap = isTrap(node);
      if (!trap) break;
      hide(trap);
      node = doc.elementFromPoint(x, y);
    }
    return node;
  }

  root.YumiClean = {
    HOSTS: HOSTS,
    isAd: isAd,
    isCheck: isCheck,
    install: install,
    closeBoxes: function (doc) { return pressFirst(doc, CLOSE, 3); },
    pressPlay: function (doc) { return pressFirst(doc, PLAY, 3); },
    resume: resume,
    adPlaying: adPlaying,
    skipAd: skipAd,
    adOver: adOver,
    under: under,
    blocked: function () { return blocked; }
  };
})(window);
