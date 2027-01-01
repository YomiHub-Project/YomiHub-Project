import 'dart:async';
import 'dart:collection';
import 'dart:convert';
import 'dart:io' show InternetAddress;

import 'package:flutter/foundation.dart';
import 'package:flutter_inappwebview/flutter_inappwebview.dart';
import 'package:http/http.dart' as http;
import 'package:mangayomi/main.dart' show webViewEnvironment;
import 'package:mangayomi/models/video.dart' as vid;
import 'package:mangayomi/services/download_manager/m3u8/m3u8_downloader.dart';
import 'package:mangayomi/utils/log/logger.dart';
import 'package:mangayomi/yomihub/net/media_sniffer.dart';
import 'package:mangayomi/yomihub/player/player_net.dart';
import 'package:mangayomi/yomihub/player/web_player.dart'
    show yomiAntiDevtoolsScript;
import 'package:mangayomi/yomihub/player/youtube_link.dart';
import 'package:mangayomi/yomihub/video/dash_media.dart';
import 'package:mangayomi/yomihub/video/fmp4_join.dart';
import 'package:mangayomi/yomihub/video/hls_media.dart';

/// 0.7.6: finds the film a site's web player is playing, so that the app's own
/// player can show it and it can be downloaded.
///
/// The page is left alone: a script notes which streams it asks for, and lists
/// of parts it puts together by itself (they never have an address of their
/// own). Every candidate is tried the way the player would open it before it is
/// handed over. Films under DRM are refused.
class YomiWebStream {
  YomiWebStream._();

  static const prefix = 'yhweb:';

  static String pageOf(vid.Video server) =>
      webPlayerPage(server.url.substring(prefix.length));

  /// YouTube has its own route: its servers stop serving other players.
  static bool canLookInto(String page) {
    final uri = Uri.tryParse(page);
    final host = (uri?.host ?? '').toLowerCase();
    return host.isNotEmpty &&
        const {'http', 'https'}.contains(uri!.scheme) &&
        !RegExp(r'(^|\.)(youtube(-nocookie)?\.com|youtu\.be)$').hasMatch(host);
  }

  static final _found = <String, (vid.Video, DateTime)>{};
  static final _webOnly = <String>{};

  /// Stream addresses carry tokens that run out.
  @visibleForTesting
  static Duration keepFor = const Duration(minutes: 10);

  static void remember(String page, vid.Video video) {
    if (_found.length > 60) _found.remove(_found.keys.first);
    _found[page] = (video, DateTime.now());
  }

  static vid.Video? cached(String page) {
    final hit = _found[page];
    if (hit == null) return null;
    if (DateTime.now().difference(hit.$2) < keepFor) return hit.$1;
    _found.remove(page);
    return null;
  }

  /// The page that [url] was found on.
  static String? pageOfFilm(String url) {
    for (final e in _found.entries) {
      if (e.value.$1.url == url) return e.key;
    }
    return null;
  }

  /// The app's player could not play what was found on [page]: the site's own
  /// player keeps this page until the app is started again.
  static void markWebOnly(String page) {
    _found.remove(page);
    _webOnly.add(page);
  }

  static bool isWebOnly(String page) => _webOnly.contains(page);

  @visibleForTesting
  static void resetForTest() {
    _found.clear();
    _webOnly.clear();
  }

  static Future<void> _turn = Future.value();

  /// Opens the page of [server] unseen and without sound, for a download.
  /// Null when nothing playable showed up; [ProtectedFilmException] for DRM.
  static Future<vid.Video?> resolve(
    vid.Video server, {
    Duration timeout = const Duration(seconds: 40),
    bool Function()? cancelled,
  }) async {
    final page = pageOf(server);
    if (!canLookInto(page)) return null;
    final known = cached(page);
    if (known != null) return known;
    // One hidden page at a time: each is a browser of its own.
    final before = _turn;
    final mine = Completer<void>();
    _turn = mine.future;
    await before;
    if (cancelled?.call() ?? false) {
      mine.complete();
      return null;
    }
    HeadlessInAppWebView? web;
    final done = Completer<vid.Video?>();
    final finder = YomiWebStreamFinder(
      quality: server.quality,
      onFound: (v) {
        if (!done.isCompleted) done.complete(v);
      },
      onProtected: () {
        if (!done.isCompleted)
          done.completeError(const ProtectedFilmException());
      },
    );
    try {
      web = HeadlessInAppWebView(
        webViewEnvironment: webViewEnvironment,
        initialSettings: InAppWebViewSettings(
          mediaPlaybackRequiresUserGesture: false,
          useShouldInterceptRequest: true,
          javaScriptCanOpenWindowsAutomatically: false,
          supportMultipleWindows: false,
        ),
        initialUserScripts: UnmodifiableListView([
          for (final source in const [
            script,
            yomiAntiDevtoolsScript,
            YomiMediaSniffer.frameScript,
          ])
            UserScript(
              source: source,
              injectionTime: UserScriptInjectionTime.AT_DOCUMENT_START,
              forMainFrameOnly: false,
            ),
        ]),
        initialUrlRequest: URLRequest(
          url: WebUri(page),
          headers: server.headers,
        ),
        onWebViewCreated: finder.attach,
        shouldInterceptRequest: (c, req) async {
          finder.onRequest(req.url.toString(), req.headers);
          return null;
        },
        onCreateWindow: (c, action) async => false,
      );
      await web.run().timeout(timeout);
      final watch = Timer.periodic(const Duration(seconds: 1), (_) {
        if (!done.isCompleted && (cancelled?.call() ?? false)) {
          done.complete(null);
        }
      });
      final vid.Video? video;
      try {
        video = await done.future.timeout(timeout, onTimeout: () => null);
      } finally {
        watch.cancel();
      }
      if (video != null) {
        remember(page, video);
      } else if (!(cancelled?.call() ?? false)) {
        final hosts = finder.refused.where((h) => h.isNotEmpty).take(5);
        AppLogger.log(
          '[Trình phát web] Trang ${Uri.tryParse(page)?.host ?? ''}: '
          '${hosts.isEmpty ? 'không thấy địa chỉ phim nào' : 'có địa chỉ phim nhưng không mở được, máy chủ: ${hosts.join(', ')}'}',
          logLevel: LogLevel.warning,
        );
      }
      return video;
    } on ProtectedFilmException {
      rethrow;
    } catch (e) {
      AppLogger.log(
        '[Trình phát web] Không mở được trang ${Uri.tryParse(page)?.host ?? ''} để tìm phim: ${e.runtimeType}',
        logLevel: LogLevel.warning,
      );
      return null;
    } finally {
      finder.close();
      try {
        await web?.dispose().timeout(const Duration(seconds: 5));
      } catch (_) {}
      mine.complete();
    }
  }

  /// Runs in every frame before the page's own scripts.
  static const script = r'''
(function(){
  if (window.__yhStream) return; window.__yhStream = true;
  var isTop = window === window.top, sent = {}, count = 0, MAX = 3000000;
  var MEDIA = /\.(m3u8|m3u|mpd|mp4|m4v|webm|mkv)([?#&\/]|$)|\/hls\/|playlist|master|manifest|videoplayback|mime=video/i;
  function call(m, n){
    try { window.flutter_inappwebview.callHandler('yhStream', m); }
    catch (e) { if (n < 20) setTimeout(function(){ call(m, n + 1); }, 250); }
  }
  function tell(m){
    var u = '' + (m.url || '');
    var k = m.kind + ':' + u.slice(0, 400) + ':' + u.slice(-200) + ':' + u.length + ':' + (m.text ? m.text.length + m.text.slice(-80) : 0);
    if (sent[k] || count > 300) return;
    sent[k] = 1; count++;
    m.yh = 'stream'; m.page = location.href; m.ua = navigator.userAgent;
    call(m, 0);
    if (!isTop) { try { window.top.postMessage(m, '*'); } catch (e) {} }
  }
  if (isTop) window.addEventListener('message', function(e){
    var d = e.data;
    if (d && typeof d === 'object' && d.yh === 'stream') call(d, 0);
  });
  function full(u, base){ try { return new URL(u, base || document.baseURI).href; } catch (e) { return ''; } }
  function url(u){
    try {
      if (!u || typeof u !== 'string' || !MEDIA.test(u)) return;
      u = full(u);
      if (/^https?:/.test(u)) tell({ kind: 'url', url: u });
    } catch (e) {}
  }
  // A list the page made itself: its parts need full addresses.
  function list(text, from){
    try {
      if (typeof text !== 'string' || text.length > MAX || !/^\s*#EXTM3U/.test(text)) return;
      var base = from && /^https?:/.test(from) ? from : '';
      var whole = function(u){ return /^(https?|data):/.test(u) ? u : (base ? full(u, base) : ''); };
      var ok = true;
      var out = text.split(/\r?\n/).map(function(l){
        var t = l.trim();
        if (!t) return '';
        if (t.charAt(0) !== '#') { var w = whole(t); if (!w) ok = false; return w; }
        return t.replace(/URI="([^"]*)"/g, function(a, u){ var w = whole(u); if (!w) ok = false; return 'URI="' + w + '"'; });
      }).join('\n');
      if (ok) tell({ kind: 'list', url: base, text: out });
    } catch (e) {}
  }
  function bytes(b, from){
    try {
      var u = b instanceof ArrayBuffer ? new Uint8Array(b) : new Uint8Array(b.buffer, b.byteOffset, b.byteLength);
      if (u.length < 8 || u.length > MAX || u[0] !== 35 || u[1] !== 69 || u[2] !== 88 || u[3] !== 84) return;
      list(decode.call(new TextDecoder(), u), from);
    } catch (e) {}
  }
  function wrap(obj, name, before, after){
    try {
      var o = obj[name];
      if (typeof o !== 'function') return;
      // Chromium 49 and later: a Proxy still looks like the original.
      if (window.Proxy && window.Reflect) {
        obj[name] = new Proxy(o, { apply: function(f, self, args){
          if (before) { try { before(self, args); } catch (e) {} }
          var r = Reflect.apply(f, self, args);
          if (after) { try { after(self, args, r); } catch (e) {} }
          return r;
        } });
        return;
      }
      obj[name] = function(){
        if (before) { try { before(this, arguments); } catch (e) {} }
        var r = o.apply(this, arguments);
        if (after) { try { after(this, arguments, r); } catch (e) {} }
        return r;
      };
    } catch (e) {}
  }
  var decode = window.TextDecoder ? TextDecoder.prototype.decode : null;
  wrap(window, 'fetch', function(s, a){ url(typeof a[0] === 'string' ? a[0] : (a[0] && (a[0].url || a[0].href))); });
  wrap(XMLHttpRequest.prototype, 'open', function(x, a){
    url('' + a[1]);
    if (x.__yhSeen) return;
    x.__yhSeen = true;
    x.addEventListener('load', function(){
      try {
        if (x.responseType === '' || x.responseType === 'text') { if (x.responseText.slice(0, 40).indexOf('#EXTM3U') >= 0) list(x.responseText, x.responseURL); }
        else if (x.responseType === 'arraybuffer' && x.response) bytes(x.response, x.responseURL);
      } catch (e) {}
    });
  });
  if (window.Response) {
    wrap(Response.prototype, 'text', null, function(s, a, r){ r.then(function(t){ list(t, s.url); }, function(){}); });
    wrap(Response.prototype, 'arrayBuffer', null, function(s, a, r){ r.then(function(b){ bytes(b, s.url); }, function(){}); });
  }
  if (decode) wrap(TextDecoder.prototype, 'decode', null, function(s, a, r){ if (r && r.length > 40 && r.charCodeAt(0) === 35) list(r, ''); });
  wrap(window, 'atob', null, function(s, a, r){ if (r && r.length > 40 && r.charCodeAt(0) === 35) list(r, ''); });
  function readBlob(b, fn){
    if (b.text) { b.text().then(fn, function(){}); return; }
    if (typeof FileReader !== 'function') return;
    var fr = new FileReader();
    fr.onload = function(){ if (typeof fr.result === 'string') fn(fr.result); };
    fr.readAsText(b);
  }
  wrap(URL, 'createObjectURL', function(s, a){
    var b = a[0];
    if (b instanceof Blob && b.size > 40 && b.size < MAX) {
      readBlob(b.slice(0, 40), function(h){ if (/^\s*#EXTM3U/.test(h)) readBlob(b, function(t){ list(t, ''); }); });
    }
  });
  // DRM in use, not only asked about.
  if (window.HTMLMediaElement) wrap(HTMLMediaElement.prototype, 'setMediaKeys', function(s, a){ if (a[0]) tell({ kind: 'drm' }); });
  document.addEventListener('encrypted', function(){ tell({ kind: 'drm' }); }, true);
  function hidden(root, out){
    [].forEach.call(root.querySelectorAll('*'), function(e){
      if (!e.shadowRoot) return;
      [].push.apply(out, [].slice.call(e.shadowRoot.querySelectorAll('video')));
      hidden(e.shadowRoot, out);
    });
  }
  var n = 0;
  var t = setInterval(function(){
    if (++n > 90) clearInterval(t);
    try {
      var films = [].slice.call(document.querySelectorAll('video'));
      // players built as web components keep the video in a shadow root
      if (!films.length && n % 3 === 0) hidden(document, films);
      films.forEach(function(v){
        [v.currentSrc, v.src].concat([].slice.call(v.querySelectorAll('source')).map(function(s){ return s.src; })).forEach(function(u){
          if (u && /^https?:/.test(u)) tell({ kind: 'url', url: u, video: true });
        });
        v.querySelectorAll('track').forEach(function(k){
          if (k.src && /^(subtitles|captions)?$/.test(k.kind || '')) tell({ kind: 'sub', url: k.src, label: k.label || k.srclang || '' });
        });
      });
      if (window.jwplayer) {
        var p = window.jwplayer(), it = p && p.getPlaylistItem && p.getPlaylistItem();
        if (it) {
          [it.file].concat((it.sources || []).map(function(s){ return s.file; })).forEach(url);
          (it.tracks || []).forEach(function(k){ if (k.file && /^(captions|subtitles)$/.test(k.kind || 'captions')) tell({ kind: 'sub', url: full(k.file), label: k.label || '' }); });
        }
      }
    } catch (e) {}
  }, 1000);
})();
''';
}

/// What one candidate turned out to be.
///
/// 0.7.7: an [advert] is never taken. HihiSex: the page shows a banner video
/// of 10 seconds long before the film, and that banner was saved as the film.
enum WebStreamKind { film, clip, advert, no }

/// Nothing shorter is taken for a film; the capture of a page has the same
/// limit.
const shortestFilm = 60.0;

/// Gathers what one page asks for and tries it, one after the other.
class YomiWebStreamFinder {
  YomiWebStreamFinder({
    required this.quality,
    required this.onFound,
    this.onProtected,
    Future<WebStreamKind> Function(String url, Map<String, String> headers)?
    probe,
    Future<String> Function(String url)? cookies,
    this.clipPatience = const Duration(seconds: 10),
  }) : _probe = probe ?? probeWebStream,
       _cookies = cookies ?? _webViewCookies;

  final String quality;
  final void Function(vid.Video video) onFound;
  final VoidCallback? onProtected;

  /// A short video may be an advert before the film. It is only taken when
  /// nothing longer shows up for this long.
  final Duration clipPatience;
  final Future<WebStreamKind> Function(String, Map<String, String>) _probe;
  final Future<String> Function(String) _cookies;

  final _seen = <String>{};
  final _queue = Queue<({String url, String page, String ua})>();
  final _requestHeaders = <String, Map<String, String>>{};
  final _subtitles = <String, vid.Track>{};
  bool _busy = false, _over = false;

  /// Hosts whose films the page played and the app could not open.
  final refused = <String>{};
  Timer? _clipTimer;
  vid.Video? _clip;

  static final _ignore = RegExp(
    r'googlesyndication|doubleclick|google-analytics|googletagmanager|'
    r'(^|[/._-])(vast|vpaid|preroll|midroll|adserver|ads?)([/._?-]|$)|'
    r'\.(jpe?g|png|gif|webp|svg|css|js|woff2?|vtt|srt|ts|m4s|key)([?#]|$)',
    caseSensitive: false,
  );
  static final _media = RegExp(
    r'\.(m3u8|m3u|mpd|mp4|m4v|webm|mkv)([?#&/]|$)|/hls/|playlist|master|'
    r'manifest|videoplayback|mime=video',
    caseSensitive: false,
  );

  void attach(InAppWebViewController controller) {
    controller.addJavaScriptHandler(
      handlerName: 'yhStream',
      callback: (args) {
        if (args.isNotEmpty) onMessage(args.first);
        return null;
      },
    );
  }

  /// How long a film without a key may still turn up.
  static Duration keyPatience = const Duration(seconds: 6);
  Timer? _keyTimer;

  void close() {
    _over = true;
    _clipTimer?.cancel();
    _keyTimer?.cancel();
    _queue.clear();
  }

  /// Android shows every request with the headers the page really sent.
  void onRequest(String url, Map<String, String>? headers) {
    if (_over || !_media.hasMatch(url) || _ignore.hasMatch(url)) return;
    final kept = <String, String>{
      for (final e in (headers ?? const <String, String>{}).entries)
        if (const {
          'referer',
          'origin',
          'user-agent',
        }.contains(e.key.toLowerCase()))
          e.key: e.value,
    };
    if (kept.isEmpty) return;
    if (_requestHeaders.length > 200) _requestHeaders.clear();
    _requestHeaders[url] = kept;
  }

  void onMessage(Object? message) {
    if (_over || message is! Map) return;
    final url = '${message['url'] ?? ''}';
    final page = '${message['page'] ?? ''}';
    final ua = '${message['ua'] ?? ''}';
    switch (message['kind']) {
      case 'drm':
        // An advert may ask for a key while the film itself is free.
        _keyTimer ??= Timer(keyPatience, () {
          if (_over) return;
          close();
          onProtected?.call();
        });
      case 'sub':
        if (url.startsWith('http') && !url.contains('thumb')) {
          final label = '${message['label'] ?? ''}'.trim();
          _subtitles[url] = vid.Track(
            file: url,
            label: label.isEmpty ? 'Sub ${_subtitles.length + 1}' : label,
          );
        }
      case 'url':
        if (_ignore.hasMatch(url) ||
            !(message['video'] == true || _media.hasMatch(url))) {
          return;
        }
        _add(url, page, ua);
      case 'list':
        final text = '${message['text'] ?? ''}';
        if (!text.contains('#EXTINF') && !text.contains('#EXT-X-STREAM-INF')) {
          return;
        }
        // The address itself comes first: it can be renewed and seeks better.
        if (url.startsWith('http')) _add(url, page, ua);
        _add(
          'data:application/x-mpegurl;base64,${base64Encode(utf8.encode(text))}',
          page,
          ua,
        );
    }
  }

  static final _named = RegExp(
    r'\.(m3u8|mpd|mp4|m4v|webm|mkv)([?#&/]|$)|^data:',
    caseSensitive: false,
  );

  /// A page may not send the app to the device itself or to the home network,
  /// unless it lives there too.
  static bool isInside(String url) {
    var host = (Uri.tryParse(url)?.host ?? '').toLowerCase();
    // ::ffff:127.0.0.1 and its hexadecimal spelling.
    final raw = InternetAddress.tryParse(host)?.rawAddress;
    if (raw != null &&
        raw.length == 16 &&
        raw.take(10).every((b) => b == 0) &&
        (raw[10] == 0xff || raw[10] == 0)) {
      if (raw[10] == 0) return true; // :: and ::1
      host = raw.skip(12).join('.');
    }
    return host == 'localhost' ||
        // One number instead of four: no real host is written like this.
        RegExp(r'^(\d+|0x[0-9a-f]+)$').hasMatch(host) ||
        host.endsWith('.localhost') ||
        host.endsWith('.local') ||
        host.startsWith('fe80:') ||
        RegExp(r'^f[cd][0-9a-f]{2}:').hasMatch(host) ||
        RegExp(
          r'^(0|10|127|169\.254|192\.168|172\.(1[6-9]|2\d|3[01]))\.[\d.]+$',
        ).hasMatch(host);
  }

  void _add(String url, String page, String ua) {
    // Addresses that only sound like a list leave room for the real ones.
    if (_seen.length > (_named.hasMatch(url) ? 120 : 60)) return;
    if (!url.startsWith('data:') && isInside(url) && !isInside(page)) return;
    if (!_seen.add(url)) return;
    _queue.add((url: url, page: page, ua: ua));
    unawaited(_work());
  }

  /// The headers a browser would send for [url] from a frame at [page].
  static Map<String, String> headersFor(
    String page,
    String ua, {
    Map<String, String>? seen,
    String cookie = '',
  }) {
    final from = Uri.tryParse(page);
    return {
      if (from != null && from.scheme.startsWith('http'))
        'Referer': '${from.origin}/',
      if (ua.isNotEmpty) 'User-Agent': ua,
      for (final e in (seen ?? const <String, String>{}).entries)
        switch (e.key.toLowerCase()) {
          'referer' => 'Referer',
          'user-agent' => 'User-Agent',
          'origin' => 'Origin',
          _ => e.key,
        }: e.value,
      if (cookie.isNotEmpty) 'Cookie': cookie,
    };
  }

  static String _cookieUrl(String url, String page) {
    if (!url.startsWith('data:')) return url;
    final text = M3u8Downloader.decodeDataM3u8Uri(url);
    if (text == null) return '';
    try {
      final variant = selectM3u8VariantUrl(url, text);
      if (variant != null && variant.startsWith('http')) {
        final variantHosts = {
          for (final m in RegExp(
            r'https?://[^/\s"?#,]+',
            caseSensitive: false,
          ).allMatches(text))
            (Uri.tryParse(m.group(0)!)?.host ?? '').toLowerCase(),
        }..remove('');
        if (variantHosts.length != 1) return '';
        if (isInside(variant) && !isInside(page)) return '';
        return variant;
      }
      final parts = parseHlsParts(url, text);
      final urls = <String>[
        for (final p in parts) ...[
          if (p.url.startsWith('http')) p.url,
          if (p.keyUrl != null && p.keyUrl!.startsWith('http')) p.keyUrl!,
        ],
      ];
      if (urls.isEmpty) return '';
      final hosts = {
        for (final u in urls) (Uri.tryParse(u)?.host ?? '').toLowerCase(),
      }..remove('');
      // Only borrow cookies when every remote address in the manifest shares
      // one host, so cookies never leak across unrelated CDNs or from page.
      if (hosts.length != 1) return '';
      final target =
          parts
              .where((p) => !p.isMap && p.url.startsWith('http'))
              .map((p) => p.url)
              .firstOrNull ??
          urls.first;
      if (isInside(target) && !isInside(page)) return '';
      return target;
    } on ProtectedFilmException {
      rethrow;
    } catch (_) {
      return '';
    }
  }

  static Future<String> _webViewCookies(String url) async {
    if (!url.startsWith('http')) return '';
    try {
      final all = await CookieManager.instance(
        webViewEnvironment: webViewEnvironment,
      ).getCookies(url: WebUri(url));
      return all.map((c) => '${c.name}=${c.value}').join('; ');
    } catch (_) {
      return '';
    }
  }

  Future<void> _work() async {
    if (_busy) return;
    _busy = true;
    try {
      while (_queue.isNotEmpty && !_over) {
        final c = _queue.removeFirst();
        final headers = headersFor(c.page, c.ua, seen: _requestHeaders[c.url]);
        // One set of headers goes to every host of a stream: the cookies of
        // the first one go along only where nothing works without them.
        var kind = await _probe(c.url, headers);
        var addedOrigin = false;
        if (kind == WebStreamKind.no && !headers.containsKey('Origin')) {
          final from = Uri.tryParse(c.page);
          if (from != null && from.scheme.startsWith('http')) {
            headers['Origin'] = from.origin;
            kind = await _probe(c.url, headers);
            addedOrigin = true;
          }
        }
        if (kind == WebStreamKind.no) {
          final target = _cookieUrl(c.url, c.page);
          final cookie = target.isEmpty ? '' : await _cookies(target);
          if (cookie.isNotEmpty) {
            headers['Cookie'] = cookie;
            kind = await _probe(c.url, headers);
            // Some hosts refuse whatever names an origin.
            if (kind == WebStreamKind.no && addedOrigin) {
              headers.remove('Origin');
              kind = await _probe(c.url, headers);
            }
          }
        }
        if (_over || kind == WebStreamKind.advert) continue;
        if (kind == WebStreamKind.no) {
          refused.add(Uri.tryParse(c.url)?.host ?? '');
          continue;
        }
        final video = vid.Video(c.url, quality, c.url, headers: headers);
        if (kind == WebStreamKind.film) {
          _finish(video);
        } else if (_clip == null) {
          _clip = video;
          _clipTimer = Timer(clipPatience, () => _takeClip(video));
        }
      }
    } on ProtectedFilmException {
      if (!_over) {
        close();
        onProtected?.call();
      }
    } finally {
      _busy = false;
    }
  }

  /// Not while something longer is still being tried.
  void _takeClip(vid.Video video) {
    if (_over) return;
    if (_busy) {
      _clipTimer = Timer(clipPatience ~/ 10, () => _takeClip(video));
    } else {
      _finish(video);
    }
  }

  void _finish(vid.Video video) {
    if (_over) return;
    close();
    video.subtitles = _subtitles.values.toList();
    onFound(video);
  }
}

/// Opens [url] the way the app's player and downloader would: the list, then
/// the first bytes of its first part.
Future<WebStreamKind> probeWebStream(
  String url,
  Map<String, String> headers,
) async {
  const timeout = Duration(seconds: 12);
  Future<({int status, String type, int? total, List<int> body})> get(
    String u, {
    int limit = 4 << 20,
    bool range = false,
    int from = 0,
  }) async {
    // What a list names may not lead into the home network either.
    if (YomiWebStreamFinder.isInside(u) && !YomiWebStreamFinder.isInside(url)) {
      throw const FormatException('Địa chỉ nội bộ');
    }
    final request =
        http.Request(
            'GET',
            Uri.parse(await YomiPlayerNet.resolveNetworkStreamUrl(u, headers)),
          )
          ..headers.addAll(headers)
          ..headers.addAll({
            if (range) 'Range': 'bytes=$from-${from + limit - 1}',
          });
    final response = await M3u8Downloader.httpClient
        .send(request)
        .timeout(timeout);
    final body = <int>[];
    await for (final chunk in response.stream.timeout(timeout)) {
      body.addAll(chunk);
      if (body.length >= limit) break;
    }
    return (
      status: response.statusCode,
      type: (response.headers['content-type'] ?? '').toLowerCase(),
      total:
          int.tryParse(
            (response.headers['content-range'] ?? '').split('/').last,
          ) ??
          (response.statusCode == 200 ? response.contentLength : null),
      body: body,
    );
  }

  bool media(({int status, String type, int? total, List<int> body}) r) =>
      (r.status == 200 || r.status == 206) &&
      r.body.length > 16 &&
      !r.type.contains('html') &&
      !r.type.contains('json');

  try {
    String? text = M3u8Downloader.decodeDataM3u8Uri(url);
    var base = url;
    if (text == null) {
      if (!url.startsWith('http')) return WebStreamKind.no;
      var r = await get(url, range: true, limit: 4096);
      if (r.status == 403 &&
          await YomiPlayerNet.checkNeedsHttp2On403(url, headers: headers)) {
        r = await get(url, range: true, limit: 4096);
      }
      if (!media(r)) return WebStreamKind.no;
      final head = utf8.decode(r.body, allowMalformed: true).trimLeft();
      final dash = head.contains('<MPD');
      if (!head.startsWith('#EXTM3U') && !dash) {
        final webm = r.body[0] == 0x1A && r.body[1] == 0x45;
        if (!webm && !looksLikeMp4(r.body)) return WebStreamKind.no;
        // Without a stated length it is not a small file on a file host.
        final size = r.total ?? 1 << 30;
        if (size > 20 << 20) return WebStreamKind.film;
        var seconds = mp4Seconds(r.body);
        if (seconds == null && !webm && size > 4096) {
          // The index may stand behind the film.
          const tail = 512 << 10;
          final end = await get(
            url,
            range: true,
            from: size > tail ? size - tail : 0,
            limit: tail,
          );
          if (media(end)) seconds = mp4Seconds(end.body);
        }
        return seconds != null && seconds < shortestFilm
            ? WebStreamKind.advert
            : WebStreamKind.clip;
      }
      final whole = await get(url);
      if (!media(whole)) return WebStreamKind.no;
      text = utf8.decode(whole.body, allowMalformed: true);
      if (dash) {
        final film = parseDashFilm(url, text);
        final part = film.video.firstWhere(
          (p) => !p.isMap,
          orElse: () => film.video.first,
        );
        final first = await get(part.url, range: true, limit: 4096);
        return media(first) ? WebStreamKind.film : WebStreamKind.no;
      }
    }
    for (var depth = 0; depth < 4; depth++) {
      final variant = selectM3u8VariantUrl(base, text!);
      if (variant == null) break;
      base = variant;
      text = M3u8Downloader.decodeDataM3u8Uri(variant);
      if (text == null) {
        final next = await get(variant);
        if (!media(next)) return WebStreamKind.no;
        text = utf8.decode(next.body, allowMalformed: true);
      }
    }
    final parts = parseHlsParts(base, text!);
    if (parts.isEmpty) return WebStreamKind.no;
    // The header is often open to everyone when the parts are not.
    final film = parts.firstWhere((p) => !p.isMap, orElse: () => parts.first);
    if (film.url.startsWith('http')) {
      final part = await get(film.url, range: true, limit: 4096);
      if (!media(part)) return WebStreamKind.no;
      // A picture in front of the film may be longer than the first bytes.
      if (isOnlyPicture(part.body) &&
          isOnlyPicture((await get(film.url, limit: 64 << 10)).body)) {
        return WebStreamKind.no;
      }
    }
    final key = film.keyUrl;
    if (key != null && key.startsWith('http')) {
      final k = await get(key, limit: 64);
      if (k.status != 200 || k.body.length != 16) return WebStreamKind.no;
    }
    if (!text.contains('#EXT-X-ENDLIST')) return WebStreamKind.film;
    return switch (hlsSeconds(text)) {
      >= 120 => WebStreamKind.film,
      >= shortestFilm => WebStreamKind.clip,
      _ => WebStreamKind.advert,
    };
  } on ProtectedFilmException {
    rethrow;
  } catch (_) {
    return WebStreamKind.no;
  }
}

/// A part that is a real picture (HihiSex: the page reads the film out of it by
/// itself). The app's player would show that picture for a second and call it
/// the film. Hosts that only put a picture in front of MPEG-TS are fine.
bool isOnlyPicture(List<int> head) {
  bool at(int from, List<int> magic) {
    if (head.length < from + magic.length) return false;
    for (var i = 0; i < magic.length; i++) {
      if (head[from + i] != magic[i]) return false;
    }
    return true;
  }

  final picture =
      at(0, const [0x89, 0x50, 0x4E, 0x47]) || // PNG
      at(0, const [0xFF, 0xD8, 0xFF]) || // JPEG
      at(0, const [0x47, 0x49, 0x46, 0x38]) || // GIF8
      // BMP: two letters are little, so its empty reserved field as well
      (at(0, const [0x42, 0x4D]) && at(6, const [0, 0, 0, 0])) ||
      (at(0, const [0x52, 0x49, 0x46, 0x46]) && // RIFF....WEBP
          at(8, const [0x57, 0x45, 0x42, 0x50]));
  if (!picture) return false;
  for (var i = 4; i + 376 < head.length; i++) {
    if (head[i] == 0x47 && head[i + 188] == 0x47 && head[i + 376] == 0x47) {
      return false;
    }
  }
  return true;
}

/// How long an MP4 plays, from the `mvhd` box somewhere in [bytes]. Null when
/// it is not there or says nothing, as in a fragmented file.
double? mp4Seconds(List<int> bytes) {
  int number(int at, int length) {
    var n = 0;
    for (var i = 0; i < length; i++) {
      n = n * 256 + bytes[at + i];
    }
    return n;
  }

  for (var i = 4; i + 36 <= bytes.length; i++) {
    if (bytes[i] != 0x6D || // mvhd
        bytes[i + 1] != 0x76 ||
        bytes[i + 2] != 0x68 ||
        bytes[i + 3] != 0x64) {
      continue;
    }
    final long = bytes[i + 4] == 1;
    final scale = number(i + (long ? 24 : 16), 4);
    final length = number(i + (long ? 28 : 20), long ? 8 : 4);
    final unknown = length <= 0 || (!long && length == 0xFFFFFFFF);
    return scale == 0 || unknown ? null : length / scale;
  }
  return null;
}

/// How long the parts of a list play together.
double hlsSeconds(String body) =>
    RegExp(r'#EXTINF:\s*([\d.]+)')
        .allMatches(body)
        .fold(0, (sum, m) => sum + (double.tryParse(m.group(1)!) ?? 0));
