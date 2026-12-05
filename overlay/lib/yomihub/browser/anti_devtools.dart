import 'package:mangayomi/yomihub/prefs/yomi_prefs.dart';

/// YomiHub 0.6.8 (YomiHub Update: "DevTools Project" – AEPKILL/
/// devtools-detector, neokatin/Bypass-DevTools-Detection).
///
/// Many reading/streaming sites ship a "devtools detector": when they think
/// the developer tools are open (or that the page is automated) they blank
/// the page, redirect to about:blank / Google, or freeze in an endless
/// `debugger` loop. Inside YomiHub's own browser (WebView2 on Windows,
/// Android WebView) these checks misfire: the window/viewport size test sees
/// the app chrome as "docked devtools", and the `debugger`-timing test fires
/// whenever the WebView inspector is enabled. The script below, injected at
/// document start in browser tabs (never in the Cloudflare-solving WebView),
/// neutralises the common detection methods:
///  * `debugger` timing loops – `Function`/`eval`/`setInterval` bodies that
///    are only a `debugger` statement are dropped;
///  * window outer/inner size difference – `outerWidth/outerHeight` report
///    the inner size, so "docked devtools" is never inferred;
///  * console getter traps (`Object.defineProperty(el, 'id', {get})`,
///    `RegExp.toString`, `Date.toString` printed with `console.log`) –
///    console.log/table/dir/clear stop formatting objects for the page;
///  * `devtoolschange` events / `window.devtools.isOpen` flags – frozen to
///    "closed".
/// The page's real console output is not lost: it is still available to the
/// app (browser "Nhật ký trang" uses `onConsoleMessage`).
class YomiAntiDevtools {
  YomiAntiDevtools._();

  static const prefKey = 'browser_anti_devtools';

  /// On by default: the detection only ever breaks pages inside the app.
  static bool get enabled => YomiPrefs.get<bool>(prefKey, true);

  static String scriptOrEmpty() => enabled ? script : '';

  static const script = r'''
(function(){
  try {
    if (window.__yhAdt) return; window.__yhAdt = 1;
    var onlyDebugger = /^\s*(?:debugger\s*;?\s*)+$/;
    function isTrap(src){ try { return typeof src === 'string' && onlyDebugger.test(src); } catch(e){ return false; } }
    // 1) debugger loops through Function / eval / timers
    var F = window.Function;
    var NF = function(){
      var a = Array.prototype.slice.call(arguments);
      if (a.length && isTrap(a[a.length - 1])) return function(){};
      return F.apply(this, a);
    };
    NF.prototype = F.prototype;
    try { F.prototype.constructor = NF; } catch(e){}
    try { window.Function = NF; } catch(e){}
    var ev = window.eval;
    window.eval = function(s){ return isTrap(s) ? undefined : ev.call(this, s); };
    ['setInterval','setTimeout'].forEach(function(k){
      var o = window[k];
      window[k] = function(fn){
        try {
          var body = typeof fn === 'function' ? Function.prototype.toString.call(fn) : String(fn);
          var inner = body.replace(/^[^{]*\{/, '').replace(/\}\s*$/, '');
          if (isTrap(inner) || isTrap(body)) return 0;
        } catch(e){}
        return o.apply(this, arguments);
      };
    });
    // 2) docked-devtools size test
    function def(o, k, g){ try { Object.defineProperty(o, k, { get: g, configurable: true }); } catch(e){} }
    def(window, 'outerWidth', function(){ return window.innerWidth; });
    def(window, 'outerHeight', function(){ return window.innerHeight; });
    // 3) console formatting traps
    var c = window.console || {};
    ['log','debug','info','table','dir','dirxml','clear','profile','profileEnd'].forEach(function(k){
      var o = c[k];
      if (typeof o !== 'function') return;
      c[k] = function(){
        var safe = [];
        for (var i = 0; i < arguments.length; i++) {
          var v = arguments[i];
          safe.push(v === null || typeof v !== 'object' && typeof v !== 'function' ? v : '[object]');
        }
        try { return o.apply(c, safe); } catch(e){}
      };
    });
    // 4) devtools-detector style flags / events
    try { Object.defineProperty(window, 'devtools', { value: { isOpen: false, orientation: undefined }, writable: false, configurable: false }); } catch(e){}
    var ael = window.addEventListener;
    window.addEventListener = function(type){
      if (type === 'devtoolschange' || type === 'devtoolsopen') return;
      return ael.apply(this, arguments);
    };
  } catch(e){}
})();
''';
}
