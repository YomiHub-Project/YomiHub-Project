import 'package:mangayomi/modules/widgets/app_ui_scale.dart';
import 'package:mangayomi/yomihub/i18n/yomi_tr.dart';
import 'dart:async';
import 'dart:collection';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_inappwebview/flutter_inappwebview.dart';
import 'package:mangayomi/eval/model/m_bridge.dart' show botToast;
import 'package:mangayomi/main.dart' show webViewEnvironment;
import 'package:mangayomi/models/video.dart' as vid;
import 'package:mangayomi/utils/log/logger.dart';
import 'package:mangayomi/yomihub/browser/adblock.dart';
import 'package:mangayomi/utils/platform_utils.dart';
import 'package:mangayomi/yomihub/player/yomi_pip.dart';
import 'package:mangayomi/yomihub/player/youtube_link.dart';
import 'package:mangayomi/yomihub/player/web_stream.dart';
import 'package:mangayomi/yomihub/player/web_engine.dart';
import 'package:mangayomi/yomihub/prefs/yomi_prefs.dart';

/// Servers that only exist as an embedded player page (encrypted MSE players
/// such as AnimeVietsub "DU", Abyss/Hydrax…). Extensions return those as videos
/// whose url starts with `yhweb:`.
class YomiWebPlayer {
  static const prefix = 'yhweb:';

  /// Whether films found in web pages go to the app's player by themselves.
  static bool get autoNative => YomiPrefs.get<bool>('webToNative', true);

  static bool isWeb(vid.Video v) => v.url.startsWith(prefix);

  /// Web-only servers of the episode being played, for the automatic
  /// server switch to fall back on.
}

class YomiWebPip {
  static const _ch = MethodChannel('yomihub/web_pip');
  static final inPip = ValueNotifier<bool>(false);
  static bool _handler = false;

  static void _listen() {
    if (_handler) return;
    _handler = true;
    _ch.setMethodCallHandler((call) async {
      if (call.method == 'pipChanged') inPip.value = call.arguments == true;
      return null;
    });
  }

  static Future<bool> supported() async {
    if (!Platform.isAndroid) return false;
    try {
      return await _ch.invokeMethod<bool>('supported') ?? false;
    } catch (_) {
      return false;
    }
  }

  static Future<void> setup({required bool auto, int w = 16, int h = 9}) async {
    if (!Platform.isAndroid) return;
    _listen();
    try {
      await _ch.invokeMethod('setup', {'auto': auto, 'w': w, 'h': h});
    } catch (_) {}
  }

  static Future<bool> enter() async {
    if (!Platform.isAndroid) return false;
    _listen();
    try {
      return await _ch.invokeMethod<bool>('enter') ?? false;
    } catch (_) {
      return false;
    }
  }
}

/// 0.7.6: the site's page under the controls of the app's own player.
///
/// The film is taken as the Picture-in-Picture extensions take it (the page's
/// largest `<video>`) and fills the view; [YomiWebEngine] passes the commands
/// of the player on to it. Pop-ups and ad redirects are blocked.
/// Cache key for AdBlock artifacts inside `YomiWebSurface`.
/// Reuses `contentBlockers()` and `pageScript()` across widget rebuilds until
/// the server URL, reload counter, or AdBlock state changes.
String yhWebPlayerAdblockCacheKey({
  required String url,
  required int reload,
  required bool block,
  required int listUpdated,
  required bool enabled,
  required bool tampermonkey,
  required int userRuleCount,
  required int userScriptCount,
  required int genericCount,
  int listHostCount = 0,
  int listSiteCount = 0,
  int rulesHash = 0,
}) =>
    '$url|$reload|${block ? 1 : 0}|$listUpdated|${enabled ? 1 : 0}|${tampermonkey ? 1 : 0}|$userRuleCount|$userScriptCount|$genericCount|$listHostCount|$listSiteCount|$rulesHash';

class YomiWebSurface extends StatefulWidget {
  final YomiWebEngine engine;
  final String title;

  /// Whether to look for a film the app's own engine can play.
  final bool lookInside;
  const YomiWebSurface({
    super.key,
    required this.engine,
    required this.title,
    this.lookInside = false,
  });

  @override
  State<YomiWebSurface> createState() => _YomiWebSurfaceState();
}

class _YomiWebSurfaceState extends State<YomiWebSurface> {
  YomiWebEngine get _engine => widget.engine;
  InAppWebViewController? _c;
  YomiWebStreamFinder? _finder;
  bool _pipSupported = false, _listsReady = false, _playLogged = false;
  Timer? _silent, _afterPip;
  int _adverts = 0;
  Timer? _slow;
  StreamSubscription<bool>? _running;
  var _pipW = 0, _pipH = 0;

  vid.Video get _cur => _engine.server.value!;
  String get _url => webPlayerPage(
    _cur.url.substring(YomiWebPlayer.prefix.length),
  );
  bool get _block => YomiAdBlock.activeFor(_url);

  String? _cachedAdblockKey;
  String _cachedAdblockScript = '';
  List<ContentBlocker> _cachedContentBlockers = const [];

  void _syncAdblockCache(String url, int reload, bool block) {
    final key = yhWebPlayerAdblockCacheKey(
      url: url,
      reload: reload,
      block: block,
      listUpdated: YomiAdBlock.listUpdated,
      enabled: YomiAdBlock.enabled,
      tampermonkey: YomiAdBlock.tampermonkey,
      userRuleCount: YomiAdBlock.userRules.length,
      userScriptCount: YomiAdBlock.userScripts.length,
      genericCount: YomiAdBlock.listGeneric.length,
      listHostCount: YomiAdBlock.listHosts.length,
      listSiteCount: YomiAdBlock.listSite.length,
      rulesHash: Object.hash(
        Object.hashAll(YomiAdBlock.userRules),
        Object.hashAllUnordered(YomiAdBlock.allowed),
        YomiAdBlock.tmSites.length,
        Object.hashAllUnordered(YomiAdBlock.tmSites.keys),
        Object.hashAll([
          for (final s in YomiAdBlock.userScripts)
            Object.hash(s['enabled'], s['name'], s['code']),
        ]),
      ),
    );
    if (key == _cachedAdblockKey) return;
    _cachedAdblockKey = key;
    if (!block) {
      _cachedAdblockScript = '';
      _cachedContentBlockers = const [];
      return;
    }
    _cachedContentBlockers = YomiAdBlock.contentBlockers();
    _cachedAdblockScript = YomiAdBlock.pageScript(
      YomiAdBlock.hostOf(url),
      page: url,
    );
  }

  @override
  void initState() {
    super.initState();
    _engine
      ..send = _post
      ..capture = _capture
      ..pictureInPicture = _pip;
    _engine.server.addListener(_onPage);
    _engine.reloads.addListener(_onPage);
    _engine.film.addListener(_onFilm);
    _engine.ready.addListener(_setupPip);
    _engine.pageAsked.addListener(_setupPip);
    _running = _engine.stream.playing.listen((_) => _setupPip());
    _watchSilent();
    // The page is opened once the ad lists are there (a moment, the first time).
    YomiAdBlock.ensureLoaded()
        .timeout(const Duration(seconds: 4), onTimeout: () {})
        .whenComplete(() {
          if (mounted) setState(() => _listsReady = true);
        });
    YomiWebPip.inPip.addListener(_onPip);
    YomiPip.open().then((_) async {
      _pipSupported = await YomiWebPip.supported();
      // Left already: Home must not open the small window any more.
      if (!mounted) return;
      _setupPip();
    });
  }

  @override
  void dispose() {
    _silent?.cancel();
    _slow?.cancel();
    _afterPip?.cancel();
    _finder?.close();
    _engine.server.removeListener(_onPage);
    _engine.reloads.removeListener(_onPage);
    _engine.film.removeListener(_onFilm);
    _engine.ready.removeListener(_setupPip);
    _engine.pageAsked.removeListener(_setupPip);
    _running?.cancel();
    if (_engine.send == _post) {
      _engine
        ..send = null
        ..capture = null
        ..pictureInPicture = null;
    }
    YomiWebPip.inPip.removeListener(_onPip);
    // leaving the web player: the app must not go into PiP on Home any more
    YomiWebPip.setup(auto: false);
    super.dispose();
  }

  /// Another server, or the same page once more.
  void _onPage() {
    if (!mounted) return;
    _afterPip?.cancel();
    _playedInPip = false;
    _pipW = 0;
    _pipH = 0;
    _finder?.close();
    _playLogged = false;
    setState(() => _c = null);
    _watchSilent();
  }

  void _onFilm() {
    _setupPip();
    if (_engine.film.value && !_engine.ready.value) _watchSlow();
    if (!_engine.film.value || _playLogged) return;
    _playLogged = true;
    AppLogger.log(
      '[Trình phát web] Đang phát ${_cur.quality} – ${widget.title}',
      logLevel: LogLevel.info,
    );
  }

  /// The viewer sees only the spinner: say so when the site needs a person.
  void _offerPage(InAppWebViewController c) {
    if (mounted && _c == c && !_engine.film.value) {
      _engine.needsPage.value = true;
    }
  }

  void _watchSlow() {
    _slow?.cancel();
    _slow = Timer(const Duration(seconds: 15), () {
      if (mounted && !_engine.ready.value && _engine.server.value != null) {
        _engine.needsPage.value = true;
      }
    });
  }

  void _watchSilent() {
    _adverts = 0;
    _watchSlow();
    _silent?.cancel();
    _silent = Timer(const Duration(seconds: 20), () {
      if (!mounted || _engine.film.value || _engine.server.value == null) {
        return;
      }
      AppLogger.log(
        '[Trình phát web] Sau 20 giây vẫn chưa phát – ${_cur.quality} – '
        '${Uri.tryParse(_url)?.host ?? ''}',
        logLevel: LogLevel.warning,
      );
    });
  }

  void _look(InAppWebViewController c) {
    _finder?.close();
    final page = _url;
    if (!widget.lookInside ||
        YomiWebStream.isWebOnly(page) ||
        !YomiWebStream.canLookInto(page)) {
      return;
    }
    _finder = YomiWebStreamFinder(
      quality: _cur.quality,
      onFound: (v) {
        YomiWebStream.remember(page, v);
        if (!mounted || _c != c) return;
        AppLogger.log(
          '[Trình phát web] Tìm thấy luồng phim trong trang ${Uri.tryParse(page)?.host ?? ''} – ${_cur.quality}',
          logLevel: LogLevel.info,
        );
        _engine.found.value = v;
      },
      onProtected: () => AppLogger.log(
        '[Trình phát web] Trang ${Uri.tryParse(page)?.host ?? ''} dùng khoá bản quyền (DRM) – chỉ phát được trong trang',
        logLevel: LogLevel.info,
      ),
    )..attach(c);
  }

  /// Home opens the small window only while the film runs: not for a paused
  /// one, nor for the page itself (a check, a sign-in).
  void _setupPip() {
    if (!mounted || !_pipSupported) return;
    YomiWebPip.setup(
      auto:
          YomiPip.autoEnter &&
          _engine.showsFilm &&
          _engine.ready.value &&
          _engine.state.playing,
      w: _pipW > 0 ? _pipW : 16,
      h: _pipH > 0 ? _pipH : 9,
    );
  }

  Future<Uint8List?> _capture() async {
    try {
      return await _c?.takeScreenshot();
    } catch (_) {
      return null;
    }
  }

  /// Was it running when the small window opened? A paused one stays paused.
  bool _playedInPip = false;

  void _onPip() {
    _afterPip?.cancel();
    if (!mounted) return;
    final p = YomiWebPip.inPip.value;
    _engine.inPip.value = p;
    if (p) {
      _post('fill');
      _playedInPip = _engine.state.playing;
      if (_playedInPip) _post('play');
      return;
    }
    _post(_engine.showsFilm ? 'fill' : 'unfill');
    // YouTube's page pauses itself while the window is this small. Back at
    // full size it goes on, but not when the window was closed instead: that
    // would leave the sound on in the background.
    if (!_playedInPip ||
        !(Uri.tryParse(_url)?.host ?? '').endsWith('youtube.com')) {
      return;
    }
    // Android tells "resumed" up to a few seconds after the window has grown.
    var steady = 0;
    _afterPip = Timer.periodic(const Duration(milliseconds: 300), (timer) {
      final resumed =
          WidgetsBinding.instance.lifecycleState == AppLifecycleState.resumed;
      steady = resumed ? steady + 1 : 0;
      if (steady == 3) _post('play');
      if (steady == 3 || timer.tick >= 20) timer.cancel();
    });
  }

  /// What the page says is only a claim.
  static num _number(List<dynamic> a, int i) {
    final v = i < a.length ? a[i] : null;
    return v is num && v.isFinite ? v : 0;
  }

  static bool _flag(List<dynamic> a, int i) => i < a.length && a[i] == true;

  void _onInfo(List<dynamic> a) {
    if (a.length < 2) return;
    final v = a[1];
    switch (a.first) {
      case 'lines' when v is List:
        _engine.reportLines([for (final l in v.take(12)) '$l']);
      case 'tracks' when v is List:
        _engine.reportTracks([
          for (final t in v.take(80))
            if (t is List && t.length > 2) ('${t[0]}', '${t[1]}', t[2] == 1),
        ]);
      case 'advert' when !_engine.film.value:
        // Told every 3 seconds: a stuck advert must not hide the page for good.
        if (_adverts++ < 20) {
          _engine.needsPage.value = false;
          _watchSlow();
        }
      case 'stats':
        if (_engine.stats.value != null) {
          _engine.stats.value =
              '${Uri.tryParse(_url)?.host ?? ''} – ${_cur.quality}\n$v';
        }
    }
  }

  void _post(String cmd) {
    final c = _c;
    if (c == null) return;
    final js = "window.__yhCommand && window.__yhCommand('$cmd');";
    // WebView2 ignores mediaPlaybackRequiresUserGesture. The viewer did press
    // play, in the app: pass that on, or the video starts without sound.
    final Future<dynamic> sent = Platform.isWindows && (cmd == 'play' || cmd == 'pip' || cmd == 'mute:0')
        ? c.callDevToolsProtocolMethod(
            methodName: 'Runtime.evaluate',
            parameters: {'expression': js, 'userGesture': true},
          )
        : c.evaluateJavascript(source: js);
    sent.catchError((_) => null);
  }

  /// The page's answer to 'pip' (Windows).
  Future<void> _onPagePip(InAppWebViewController c, List<dynamic> a) async {
    final state = a.isEmpty ? '' : '${a.first}';
    if (state == 'click') {
      for (final type in const ['mousePressed', 'mouseReleased']) {
        if (!mounted || _c != c) return;
        await c.callDevToolsProtocolMethod(
          methodName: 'Input.dispatchMouseEvent',
          parameters: {
            'type': type,
            'x': _number(a, 2),
            'y': _number(a, 3),
            'button': 'left',
            'clickCount': 1,
          },
        );
      }
    } else if (state == 'on' || state == 'off') {
      if (mounted && Platform.isWindows) _engine.inPip.value = state == 'on';
    } else if (state == 'no' && mounted) {
      final msg = a.length > 1 ? '${a[1]}' : '';
      AppLogger.log('[Trình phát web] Hình trong hình: $msg', logLevel: LogLevel.warning);
      botToast(tr('Không bật được Hình trong hình: {p0}', {'p0': msg}), second: 3);
    }
  }

  Future<void> _pip() async {
    if (Platform.isAndroid) {
      if (!_pipSupported) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              tr('Máy này chưa có Hình trong hình của hệ thống (cần Android 8.0+). Hãy dùng máy chủ phát bằng trình phát YomiHub để có cửa sổ nổi.'),
            ),
          ),
        );
        return;
      }
      _post('fill');
      final ok = await YomiWebPip.enter();
      if (!ok && !_engine.showsFilm) _post('unfill');
    } else {
      // Windows (WebView2): the browser's own floating PiP window
      _post('pip');
    }
  }

  bool _sameSite(String a, String b) {
    String root(String u) {
      final h = Uri.tryParse(u)?.host ?? '';
      final p = h.split('.');
      const shared = {'com', 'net', 'org', 'edu', 'gov', 'co', 'ac', 'info'};
      final n =
          p.length >= 3 && p.last.length == 2 && shared.contains(p[p.length - 2])
          ? 3
          : 2;
      return p.length >= n ? p.sublist(p.length - n).join('.') : h;
    }

    return root(a) == root(b);
  }

  @override
  Widget build(BuildContext context) {
    // The ad lists may be there before the player has told its server.
    if (!_listsReady || _engine.server.value == null) {
      return const ColoredBox(color: Colors.black);
    }
    final url = _url;
    final reload = _engine.reloads.value;
    final block = YomiAdBlock.activeFor(url);
    _syncAdblockCache(url, reload, block);
    final contentBlockers = _cachedContentBlockers;
    final adblockScript = _cachedAdblockScript;
    return ColoredBox(
      color: Colors.black,
      // With a remote the keys stay with the bar; the page would keep them.
      child: ExcludeFocus(
        excluding: isTv,
        child: AppUiNative(child: InAppWebView(
            key: ValueKey((_cur.url, reload)),
            // 0.6.5 (log 14, Windows 23/11 09:05 "Cannot create the
            // InAppWebView instance!"): WebView2 refuses a second
            // environment with other options in the same process – use the
            // app's shared one like every other WebView screen.
            webViewEnvironment: Platform.isWindows ? webViewEnvironment : null,
            initialUrlRequest: URLRequest(
              url: WebUri(_url),
              headers: _cur.headers,
            ),
            initialSettings: InAppWebViewSettings(
              mediaPlaybackRequiresUserGesture: false,
              allowsInlineMediaPlayback: true,
              allowsPictureInPictureMediaPlayback: true,
              javaScriptCanOpenWindowsAutomatically: false,
              supportMultipleWindows: true,
              useWideViewPort: true,
              transparentBackground: true,
              useShouldOverrideUrlLoading: true,
              // AdBlock lists (AdGuard, EasyList, ABPVN…) on sub-resources;
              // the built-in ad hosts are also blocked natively
              useShouldInterceptRequest:
                  Platform.isAndroid
                  ? block || widget.lookInside
                  : Platform.isWindows && block,
              contentBlockers: block ? contentBlockers : const [],
            ),
            initialUserScripts: UnmodifiableListView([
              // YomiHub 0.2.0: AVSub's player showed "Developer Tools đang
              // mở" in the WebView (outer/inner size heuristics, debugger
              // traps): make the page see a normal browser window.
              UserScript(
                source: yomiAntiDevtoolsScript,
                injectionTime: UserScriptInjectionTime.AT_DOCUMENT_START,
                forMainFrameOnly: false,
              ),
              if (widget.lookInside && YomiWebStream.canLookInto(_url))
                UserScript(
                  source: YomiWebStream.script,
                  injectionTime: UserScriptInjectionTime.AT_DOCUMENT_START,
                  forMainFrameOnly: false,
                ),
              UserScript(
                source: _frameScript,
                injectionTime: UserScriptInjectionTime.AT_DOCUMENT_END,
                forMainFrameOnly: false,
              ),
              if (block)
                UserScript(
                  source: adblockScript,
                  injectionTime: UserScriptInjectionTime.AT_DOCUMENT_END,
                  forMainFrameOnly: false,
                ),
            ]),
            onWebViewCreated: (c) {
              _c = c;
              _look(c);
              YomiAdBlock.attach(c);
              c.addJavaScriptHandler(
                handlerName: 'yhPos',
                callback: (a) {
                  if (!mounted || _c != c) return null;
                  _engine.report(
                    at: _number(a, 0).toDouble(),
                    total: _number(a, 1).toDouble(),
                    paused: _flag(a, 2),
                    ended: _flag(a, 3),
                    waiting: _flag(a, 4),
                    loaded: _number(a, 5).toDouble(),
                    sure: _flag(a, 6),
                  );
                  return null;
                },
              );
              c.addJavaScriptHandler(
                handlerName: 'yhInfo',
                callback: (a) {
                  if (mounted && _c == c) _onInfo(a);
                  return null;
                },
              );
              c.addJavaScriptHandler(
                handlerName: 'yhPip',
                callback: (a) {
                  if (Platform.isWindows && mounted && _c == c) {
                    _onPagePip(c, a).catchError((_) {});
                  }
                  return null;
                },
              );
              c.addJavaScriptHandler(
                handlerName: 'yhSize',
                callback: (a) {
                  if (!mounted || _c != c) return null;
                  final w = _number(a, 0), h = _number(a, 1);
                  if (w <= 0 || h <= 0) return null;
                  _engine.reportSize(w.round(), h.round());
                  _pipW = w.round();
                  _pipH = h.round();
                  _setupPip();
                  return null;
                },
              );
            },
            shouldInterceptRequest: (c, r) async {
              final blocked = YomiAdBlock.intercept(_url, r.url.toString());
              if (blocked == null && Platform.isAndroid) {
                _finder?.onRequest(r.url.toString(), r.headers);
              }
              return blocked;
            },
            onCreateWindow: (c, a) async => false, // no pop-ups
            shouldOverrideUrlLoading: (c, a) async {
              final u = a.request.url?.toString() ?? '';
              if (!a.isForMainFrame) {
                return block && YomiAdBlock.isAd(u)
                    ? NavigationActionPolicy.CANCEL
                    : NavigationActionPolicy.ALLOW;
              }
              if ((block && YomiAdBlock.isAd(u)) || !_sameSite(u, _url)) {
                return NavigationActionPolicy.CANCEL;
              }
              return NavigationActionPolicy.ALLOW;
            },
            onLoadStop: (c, u) async {
              try {
                await c.evaluateJavascript(source: _frameScript);
                final urlNow = _url;
                if (YomiAdBlock.activeFor(urlNow)) {
                  _syncAdblockCache(urlNow, _engine.reloads.value, true);
                  await c.evaluateJavascript(source: _cachedAdblockScript);
                }
                _post('play');
                final check = await c.evaluateJavascript(source: _checkScript);
                if (check == true) _offerPage(c);
              } catch (error) {
                AppLogger.log(
                  'Web player script failed: $error',
                  logLevel: LogLevel.warning,
                );
              }
            },
            // A page that refuses the app often shows a check instead.
            onReceivedHttpError: (c, r, e) {
              if ((r.isForMainFrame ?? false) && (e.statusCode ?? 0) >= 400) {
                _offerPage(c);
              }
            },
            onReceivedError: (c, r, e) {
              if (r.isForMainFrame ?? false) {
                AppLogger.log(
                  'Web player ${_cur.quality} ${r.url}: ${e.description}',
                  logLevel: LogLevel.error,
                );
                _offerPage(c);
              }
            },
          )),
      ),
    );
  }

  /// A check only a person can pass (Cloudflare's page).
  static const _checkScript =
      "!!document.querySelector('#challenge-form,#challenge-running,"
      "#challenge-stage,.cf-turnstile,iframe[src*=\"challenges.cloudflare\"]')"
      " || /^just a moment/i.test(document.title)";

  /// Runs in every frame (the site page and the player iframes). It starts
  /// the video as soon as it can (clicking the usual "play" overlays of
  /// JW Player, ArtPlayer, Video.js, Plyr, Clappr… when needed), reports the
  /// video size up to the page, and obeys commands sent down by YomiHub
  /// through postMessage ("play", "fill", "unfill", "pip").
  static const _frameScript = r"""
(function () {
  if (window.__yhWebPlayer) return;
  window.__yhWebPlayer = true;
  var isTop = window === window.top;
  var tried = new WeakMap();
  var userPaused = false, started = false, t0 = Date.now();
  var PLAY_SEL = '.jw-icon-display,.jw-display-icon-container,.art-control-play,.art-state,'
    + '.ytp-large-play-button,.vjs-big-play-button,.plyr__control--overlaid,.play-wrapper,.player-poster,'
    + '[class*="play-button"],[class*="btn-play"],[class*="playButton"],#play,.play';
  // Android 6 may still have Chromium 44: no arrows, let, for-of or find here,
  // and play() gives nothing back there.
  function list(sel) { return Array.prototype.slice.call(document.querySelectorAll(sel)); }
  // As the Picture-in-Picture extension does it: the film is the largest video
  // of the page. A player built as a web component keeps it in a shadow root.
  var deep = [], deepAt = 0;
  function inside(root, out) {
    var all = root.querySelectorAll('*');
    for (var i = 0; i < all.length; i++) {
      if (!all[i].shadowRoot) continue;
      var v = all[i].shadowRoot.querySelectorAll('video');
      for (var j = 0; j < v.length; j++) out.push(v[j]);
      inside(all[i].shadowRoot, out);
    }
    return out;
  }
  function area(v) { var r = v.getBoundingClientRect(); return r.width * r.height; }
  // A trailer or an advert may be the larger picture: what runs for a minute or
  // more comes first (Firefox's Picture-in-Picture leaves short clips out too).
  function long(v) { return v.duration >= 60 && v.videoWidth > 0 ? 1 : 0; }
  function videos() {
    if (Date.now() - deepAt > 3000) { deepAt = Date.now(); deep = inside(document, []); }
    var found = list('video').concat(deep);
    if (found.length < 2) return found;
    return found.map(function (v) { return [long(v), area(v), v]; }).sort(function (a, b) { return b[0] - a[0] || b[1] - a[1]; }).map(function (x) { return x[2]; });
  }
  function first(ok) { return videos().filter(ok)[0]; }
  function sized(v) { return v.videoWidth > 0; }
  function timed(v) { return v.duration > 0 && isFinite(v.duration); }
  function start(v, then, refused) {
    try {
      var r = v.play();
      if (r && r.then) r.then(then, refused);
      else setTimeout(function () { (v.paused ? refused : then)(); }, 350);
    } catch (e) {}
  }
  function none() {}
  // Sound needs a user gesture on some sites: start without it, then try to
  // turn it on. The browser pauses the video when it refuses that.
  var quiet = new WeakSet(), soundAsking = false;
  function playQuietly(v) {
    v.muted = true;
    quiet.add(v);
    start(v, function () { soundOn(v); }, none);
  }
  function soundOn(v) {
    setTimeout(function () {
      if (!quiet.has(v)) return;
      if (hushed) { quiet.delete(v); return; }
      // Paused while still silent: that was the viewer, not the browser.
      if (v.paused) { quiet.delete(v); return; }
      // YouTube's own player keeps its mute state and would restore it.
      try { var y = document.getElementById('movie_player'); if (y && y.unMute) y.unMute(); } catch (e) {}
      v.muted = false;
      setTimeout(function () {
        if (!v.paused) { quiet.delete(v); return; }
        userPaused = false;
        v.muted = true;
        start(v, none, none);
        // An embedded film gets nothing from the button pressed in the app.
        if (!isTop) askSound(v, 20, 5);
      }, 150);
    }, 400);
  }
  // The first request can come before the film fills the view: the click would
  // land beside it, so the page drops it. Asked again until there is sound.
  function askSound(v, rounds, clicks) {
    // Android needs no click for sound, and none would come.
    if (!/^Win/.test(navigator.platform)) { quiet.delete(v); v.muted = want.mute; return; }
    // An empty second <video> must not use up the film's turn.
    if (soundAsking || first(sized) !== v) return;
    if (!rounds || !clicks || !quiet.has(v) || !v.muted) return;
    if (want.fill && !want.mute && !v.paused && !pipClick) {
      clicks--;
      askClick(function () { if (!quiet.has(v)) return; quiet.delete(v); v.muted = false; if (v.paused) start(v, none, none); }, 'sound');
    }
    soundAsking = true;
    setTimeout(function () {
      soundAsking = false;
      // A click that never came must not swallow the viewer's own.
      if (pipClick && Date.now() - pipClick > 2500) { pipClick = 0; onClick = null; }
      askSound(v, rounds - 1, clicks);
    }, 3000);
  }
  // YouTube's mobile page starts its video muted by itself. The viewer already
  // pressed play in the app: turn the sound on, then leave it to them. The page
  // may mute a moment after "playing" or mute again (0.7.5), so this keeps
  // watching for 10 s, three times at most, and stops at the viewer's first tap.
  var soundFrom = 0, soundTries = 0;
  var onYoutube = /(^|\.)youtube(-nocookie)?\.com$/.test(location.hostname);
  function siteMuted(v) {
    if (!v || v.tagName !== 'VIDEO' || !started) return;
    if (!onYoutube || hushed || document.querySelector('.ad-showing')) return;
    if (!soundFrom) {
      soundFrom = Date.now();
      [1000, 3000, 6000].forEach(function (ms) { setTimeout(function () { siteMuted(v); }, ms); });
    }
    if (soundTries >= 3 || Date.now() - soundFrom > 10000) return;
    if (navigator.userActivation && navigator.userActivation.hasBeenActive) return;
    if (v.muted && !v.paused && !quiet.has(v)) { soundTries++; quiet.add(v); soundOn(v); }
  }
  function tryPlay(force) {
    // The film is in a frame of its own: the page's clips stay quiet.
    if (filmFrame || (userPaused && !force)) return;
    var any = false;
    videos().forEach(function (v) {
      any = true;
      v.playsInline = true;
      v.setAttribute('playsinline', '');
      if (!v.paused && !v.ended) { started = true; if (force && quiet.has(v)) { if (isTop) { quiet.delete(v); v.muted = false; } else askSound(v, 5, 3); } return; }
      var n = (tried.get(v) || 0);
      if (!force && n > 30) return;
      tried.set(v, n + 1);
      start(v, none, function () { if (v.paused) playQuietly(v); });
    });
    try { if (window.jwplayer) { var j = window.jwplayer(); if (j && j.getState && j.getState() !== 'playing' && j.play) j.play(true); } } catch (e) {}
    try { if (window.art && window.art.play && !window.art.playing) window.art.play(); } catch (e) {}
    if (!started && Date.now() - t0 < 20000) {
      var b = document.querySelector(PLAY_SEL);
      if (b && b.offsetParent !== null && (!any || videos().every(function (v) { return v.paused; }))) { try { b.click(); } catch (e) {} }
    }
  }
  function report() {
    var v = first(sized);
    if (!v) return;
    var msg = { yh: 'size', w: v.videoWidth, h: v.videoHeight };
    if (isTop) { try { window.flutter_inappwebview.callHandler('yhSize', v.videoWidth, v.videoHeight); } catch (e) {} }
    else { try { window.top.postMessage(msg, '*'); } catch (e) {} }
  }
  // A parent with a transform, a filter or paint containment holds a fixed
  // child inside its own box, so the video covered only a part of the PiP
  // window on YouTube's mobile page: the parents are neutralised meanwhile.
  // What the player asked for. The page may put another video in place at any
  // time, so it is applied again and again; a frame opened later gets it too.
  var want = { fill: false, fit: 'contain', rate: 0, vol: -1, mute: false, sharp: 0, stats: false, track: -2, delay: 0, pace: 1, page: false };
  function fitOf(v) {
    var c = want.fit;
    if (c === 'scaleDown') return 'scale-down';
    if (c !== 'fitWidth' && c !== 'fitHeight') return c;
    var wide = v && v.videoWidth / v.videoHeight >= innerWidth / innerHeight;
    return (c === 'fitWidth') === !!wide ? 'contain' : 'cover';
  }
  // Sharpens the picture: the browser's stand-in for mpv's shaders.
  function sharpen() {
    var old = document.getElementById('yh-sharp-box');
    if (old && old.getAttribute('data-k') === String(want.sharp)) return;
    if (old) old.parentNode.removeChild(old);
    if (!want.sharp) return;
    var k = want.sharp, ns = 'http://www.w3.org/2000/svg';
    var svg = document.createElementNS(ns, 'svg'), fl = document.createElementNS(ns, 'filter'), m = document.createElementNS(ns, 'feConvolveMatrix');
    svg.id = 'yh-sharp-box';
    svg.setAttribute('data-k', String(k));
    svg.setAttribute('width', '0'); svg.setAttribute('height', '0');
    svg.setAttribute('style', 'position:absolute');
    fl.id = 'yh-sharp';
    fl.setAttribute('color-interpolation-filters', 'sRGB');
    m.setAttribute('order', '3');
    m.setAttribute('preserveAlpha', 'true');
    m.setAttribute('kernelMatrix', [0, -k, 0, -k, 1 + 4 * k, -k, 0, -k, 0].join(' '));
    fl.appendChild(m); svg.appendChild(fl); document.documentElement.appendChild(svg);
  }
  function look(v) {
    sharpen();
    return 'video[data-yh-fill="video"]{object-fit:' + fitOf(v) + '!important;filter:' + (want.sharp ? 'url("#yh-sharp")' : 'none') + '!important}';
  }
  var FILL_VIDEO = 'html,body{overflow:hidden!important;background:#000!important}'
    + 'body *{visibility:hidden!important}'
    + '[data-yh-fill="up"]{transform:none!important;translate:none!important;scale:none!important;rotate:none!important;'
    + 'filter:none!important;backdrop-filter:none!important;perspective:none!important;contain:none!important;'
    + 'container-type:normal!important;content-visibility:visible!important;will-change:auto!important;'
    + 'clip-path:none!important;mask:none!important;opacity:1!important;overflow:visible!important;'
    + 'animation:none!important;transition:none!important}'
    + 'html[data-yh-fill],body[data-yh-fill]{overflow:hidden!important}'
    + '::-webkit-scrollbar{display:none!important}'
    + 'video[data-yh-fill="video"],iframe[data-yh-fill="video"]{visibility:visible!important;position:fixed!important;top:0!important;right:0!important;bottom:0!important;left:0!important;inset:0!important;'
    + 'width:100vw!important;height:100vh!important;min-width:0!important;min-height:0!important;'
    + 'max-width:none!important;max-height:none!important;margin:0!important;transform:none!important;'
    + 'transition:none!important;opacity:1!important;z-index:2147483647!important;background:#000!important;object-fit:contain!important}';
  var FILL_FRAME = 'iframe{position:fixed!important;top:0!important;right:0!important;bottom:0!important;left:0!important;inset:0!important;width:100vw!important;height:100vh!important;z-index:2147483647!important;border:0!important}';
  var fillStyle = null, innerStyles = [], fillMarked = [], filmFrame = null, filled = null, filmAt = 0, pageAsked = false;
  function fill(on) {
    fillMarked.forEach(function (e) { e.removeAttribute('data-yh-fill'); });
    innerStyles.forEach(function (s) { if (s.parentNode) s.parentNode.removeChild(s); });
    fillMarked = [];
    innerStyles = [];
    filled = null;
    // 0.7.6: a film embedded from another page keeps the whole view to itself,
    // unless the viewer asked for the page.
    if (!on && (!filmFrame || pageAsked)) { if (fillStyle) fillStyle.textContent = ''; return; }
    var v = (on && (filmFrame || first(sized) || videos()[0])) || filmFrame;
    if (on) filled = v;
    if (!fillStyle) { fillStyle = document.createElement('style'); (document.head || document.documentElement).appendChild(fillStyle); }
    var css = v ? FILL_VIDEO + (v.tagName === 'VIDEO' ? look(v) : '') : FILL_FRAME;
    for (var e = v; e;) {
      e.setAttribute('data-yh-fill', e === v ? 'video' : 'up');
      fillMarked.push(e);
      var box = e.parentNode;
      if (box && box.host) {
        // A web component: the page's style does not reach inside.
        var s = document.createElement('style');
        s.textContent = css;
        box.appendChild(s);
        innerStyles.push(s);
        e = box.host;
      } else e = e.parentElement;
    }
    fillStyle.textContent = css;
  }
  // The frame a message came from; it may sit deeper than one level.
  function frameOf(w) {
    try {
      for (var i = 0; w && i < 6; i++, w = w.parent) {
        var hit = list('iframe').filter(function (f) { return f.contentWindow === w; })[0];
        if (hit || w === w.parent) return hit || null;
      }
    } catch (e) {}
    return null;
  }
  function filmIn(w) {
    if (first(long)) return;
    var f = frameOf(w);
    if (!f) return;
    if (f === filmFrame) { filmAt = Date.now(); return; }
    // Two long videos: the one that is running keeps its place.
    if (filmFrame && Date.now() - filmAt < 5000) return;
    filmFrame = f;
    filmAt = Date.now();
    videos().forEach(function (v) { v.pause(); });
    fill(want.fill);
  }
  function forward(msg) {
    list('iframe').forEach(function (f) { try { f.contentWindow.postMessage(msg, '*'); } catch (e) {} });
  }
  // YomiHub 0.1.9: report the position (resume where the user stopped)
  var pendingSeek = -1;
  // An advert runs behind the app's spinner: not to be heard there, passed over
  // as soon as the site allows it, and no reason to call the page slow.
  var hushed = null, advertAt = 0;
  function advert() {
    if (want.page) { if (hushed) { hushed.muted = want.mute; hushed = null; } return; }
    var a = first(sized) || first(timed);
    if (a) { hushed = a; if (!a.muted) a.muted = true; }
    var b = document.querySelector('.ytp-skip-ad-button,.ytp-ad-skip-button-modern,.ytp-ad-skip-button');
    if (b && b.offsetParent !== null && !b.disabled) { try { b.click(); } catch (e) {} }
    if (Date.now() - advertAt > 3000) { advertAt = Date.now(); say('advert', 1); }
  }
  function pos() {
    // The page put another player there: show the page again.
    if (filmFrame && !document.documentElement.contains(filmFrame)) { filmFrame = null; fill(want.fill); }
    // An advert in the same <video> is not the episode (YouTube).
    if (document.querySelector('.ad-showing')) { advert(); return; }
    var v = first(timed);
    if (!v) return;
    // The film follows in the same <video>, still silent.
    if (hushed) {
      var prev = hushed;
      hushed = null;
      quiet.delete(v);
      unmuted.delete(v);
      if (prev !== v) prev.muted = want.mute;
      if (!want.mute && v.muted) {
        if (v.paused) {
          try { var mp = document.getElementById('movie_player'); if (mp && mp.unMute) mp.unMute(); } catch (e) {}
          v.muted = false;
        } else { quiet.add(v); soundOn(v); }
      }
    }
    // The page's own short clip next to the film.
    if (filmFrame && v.duration < 60) { if (!v.paused) v.pause(); return; }
    if (pendingSeek >= 0 && v.readyState >= 1) { try { v.currentTime = pendingSeek; } catch (e) {} pendingSeek = -1; }
    settle(v);
    var wait = v.readyState < 3 && !v.paused && !v.ended, end = 0;
    try { for (var i = 0; i < v.buffered.length; i++) if (v.buffered.start(i) <= v.currentTime + 1) end = Math.max(end, v.buffered.end(i)); } catch (e) {}
    if (isTop) {
      try { window.flutter_inappwebview.callHandler('yhPos', v.currentTime, v.duration, v.paused, v.ended, wait, end, onYoutube); } catch (e) {}
    }
    else { try { window.top.postMessage({ yh: 'pos', t: v.currentTime, d: v.duration, p: v.paused, e: v.ended, w: wait, b: end, s: onYoutube }, '*'); } catch (e) {} }
    subtitles(v);
    if (want.stats) numbers(v, end);
  }
  // The site's own sound button lies under the film, so a film the site
  // starts muted gets its sound here, once.
  var unmuted = new WeakSet();
  function unmute(v) {
    if (!v.muted) return;
    if (quiet.has(v)) { if (!isTop) askSound(v, 5, 3); return; }
    if (v.paused) { v.muted = false; return; }
    quiet.add(v);
    soundOn(v);
  }
  function settle(v) {
    if (want.fill && !want.mute && !v.paused && long(v) && !unmuted.has(v)) { unmuted.add(v); unmute(v); }
    try {
      if (want.rate && v.playbackRate !== want.rate) v.playbackRate = want.rate;
      if (want.vol >= 0 && Math.abs(v.volume - want.vol) > 0.01) v.volume = want.vol;
      if (want.mute && !v.muted) v.muted = true;
    } catch (e) {}
    if (want.fill && !filmFrame && filled !== v) fill(true);
  }
  function say(k, x) {
    if (isTop) { try { window.flutter_inappwebview.callHandler('yhInfo', k, x); } catch (e) {} }
    else { try { window.top.postMessage({ yh: 'info', k: k, x: x }, '*'); } catch (e) {} }
  }
  // The film covers what the site draws, so the app draws its subtitles.
  var trackKey = '[]', lastLines = '';
  function subtitles(v) {
    var l = Array.prototype.slice.call(v.textTracks || []).filter(function (t) { return t.kind === 'subtitles' || t.kind === 'captions'; });
    var key = JSON.stringify(l.map(function (t) { return [t.label, t.language]; }));
    if (key !== trackKey) {
      trackKey = key;
      say('tracks', l.map(function (t) { return [t.label || t.language || '', t.language || '', t.mode !== 'disabled' ? 1 : 0]; }));
    }
    if (want.track < -1) return;
    var out = [];
    l.forEach(function (t, i) {
      var mode = i === want.track ? 'hidden' : 'disabled';
      if (t.mode !== mode) { try { t.mode = mode; } catch (e) {} }
      if (i !== want.track) return;
      var shown = t.activeCues || [];
      if (want.delay || want.pace !== 1) {
        var at = (v.currentTime - want.delay) / want.pace;
        shown = Array.prototype.filter.call(t.cues || [], function (c) { return c.startTime <= at && at < c.endTime; });
      }
      for (var n = 0; n < shown.length; n++) {
        String(shown[n].text || '').replace(/<[^>]*>/g, '').replace(/&nbsp;/g, ' ').replace(/&lt;/g, '<').replace(/&gt;/g, '>').replace(/&amp;/g, '&')
          .split('\n').forEach(function (s) { if (s.trim()) out.push(s.trim()); });
      }
    });
    var now = out.join('\n');
    if (now !== lastLines) { lastLines = now; say('lines', out); }
  }
  var numbersAt = 0;
  function numbers(v, end) {
    if (Date.now() - numbersAt < 1000) return;
    numbersAt = Date.now();
    var q = v.getVideoPlaybackQuality ? v.getVideoPlaybackQuality() : { totalVideoFrames: v.webkitDecodedFrameCount || 0, droppedVideoFrames: v.webkitDroppedFrameCount || 0 };
    say('stats', v.videoWidth + ' × ' + v.videoHeight + '\n' + q.totalVideoFrames + ' / −' + q.droppedVideoFrames + '\n+' + Math.max(0, end - v.currentTime).toFixed(1) + ' s\n' + v.playbackRate + 'x · ' + Math.round(v.volume * 100) + '%' + (v.muted ? ' (0)' : ''));
  }
  window.addEventListener('resize', function () { if (want.fill && want.fit.indexOf('fit') === 0) fill(true); });
  setInterval(pos, 250);
  document.addEventListener('play', pos, true);
  document.addEventListener('seeked', pos, true);
  document.addEventListener('pause', pos, true);
  document.addEventListener('ended', pos, true);
  document.addEventListener('loadedmetadata', function () { if (pendingSeek >= 0) pos(); }, true);
  // Picture-in-Picture and sound need a real click inside the page that holds
  // the video, and a film embedded from another site never sees the app's
  // button. Such a page asks for one; the app clicks once and no site script
  // gets to see it.
  var pipClick = 0, onClick = null;
  function askClick(then, why) { onClick = then; pipClick = Date.now(); pipSay('click', why); }
  function inMiddle(w) {
    var el = document.elementFromPoint(innerWidth / 2, innerHeight / 2);
    try { while (w && w.parent !== window && w.parent !== w) w = w.parent; } catch (e) {}
    return !!(el && w && el.contentWindow === w);
  }
  function pipSay(s, m) {
    if (isTop) { try { window.flutter_inappwebview.callHandler('yhPip', s, m || '', innerWidth / 2, innerHeight / 2); } catch (e) {} }
    else { try { window.top.postMessage({ yh: 'pip', s: s, m: m || '' }, '*'); } catch (e) {} }
  }
  function pip(v, again) {
    try {
      if (document.pictureInPictureElement) { document.exitPictureInPicture().then(none, none); return; }
      v.removeAttribute('disablepictureinpicture');
      v.disablePictureInPicture = false;
      v.requestPictureInPicture().then(function () { pipSay('on'); }, function (e) {
        if (again && e && e.name === 'NotAllowedError') askClick(function () { pip(v, false); });
        else pipSay('no', String((e && e.message) || e));
      });
    } catch (e) { pipSay('no', String((e && e.message) || e)); }
  }
  document.addEventListener('leavepictureinpicture', function () { pipSay('off'); }, true);
  ['pointerdown', 'mousedown', 'pointerup', 'mouseup', 'click'].forEach(function (n) {
    window.addEventListener(n, function (e) {
      if (!pipClick) return;
      if (Date.now() - pipClick > 2500) { pipClick = 0; onClick = null; return; }
      e.stopImmediatePropagation();
      // A cancelled pointerdown would keep the mouse events back.
      if (n.indexOf('pointer') !== 0) e.preventDefault();
      if (n === 'mouseup' && onClick) { var f = onClick; onClick = null; f(); }
      if (n === 'click') pipClick = 0;
    }, true);
  });
  function command(c) {
    if (typeof c === 'string' && c.indexOf('skip:') === 0) {
      var v = first(timed);
      if (v) { try { v.currentTime = Math.max(0, Math.min(v.duration - 1, v.currentTime + parseFloat(c.slice(5)))); } catch (e) {} }
      forward({ yh: 'cmd', c: c });
      return;
    }
    if (typeof c === 'string' && c.indexOf('speed:') === 0) {
      want.rate = parseFloat(c.slice(6)) || 1;
      videos().forEach(function (v) { try { v.playbackRate = want.rate; } catch (e) {} });
      forward({ yh: 'cmd', c: c });
      return;
    }
    var cut = typeof c === 'string' ? c.indexOf(':') : -1, name = cut > 0 ? c.slice(0, cut) : '', arg = cut > 0 ? c.slice(cut + 1) : '';
    if (name === 'fit' || name === 'volume' || name === 'mute' || name === 'sharp' || name === 'stats' || name === 'track' || name === 'delay' || name === 'pace') {
      if (name === 'fit') want.fit = arg;
      else if (name === 'volume') want.vol = Math.max(0, Math.min(1, parseFloat(arg)));
      else if (name === 'mute') {
        want.mute = arg === '1';
        if (!want.mute) videos().slice(0, 1).forEach(unmute);
      }
      else if (name === 'sharp') want.sharp = parseFloat(arg) || 0;
      else if (name === 'stats') want.stats = arg === '1';
      else if (name === 'delay') want.delay = parseFloat(arg) || 0;
      else if (name === 'pace') want.pace = parseFloat(arg) || 1;
      else want.track = parseInt(arg, 10);
      if ((name === 'fit' || name === 'sharp') && want.fill) fill(true);
      forward({ yh: 'cmd', c: c });
      pos();
      return;
    }
    if (c === 'pause') {
      userPaused = true;
      videos().forEach(function (v) { try { v.pause(); } catch (e) {} });
      forward({ yh: 'cmd', c: c });
      return;
    }
    if (c === 'toggle') {
      var v = first(sized);
      if (v && !v.paused) v.pause();
      else if (v) { userPaused = false; tryPlay(true); }
      forward({ yh: 'cmd', c: c });
      return;
    }
    if (typeof c === 'string' && c.indexOf('seek:') === 0) {
      var seekAt = parseFloat(c.slice(5));
      if (isFinite(seekAt) && seekAt >= 0) {
        pendingSeek = seekAt;
        pos();
      }
      forward({ yh: 'cmd', c: c });
      return;
    }
    if (c === 'play') { userPaused = false; tryPlay(true); }
    else if (c === 'page:1' || c === 'page:0') want.page = c === 'page:1';
    else if (c === 'fill' || c === 'unfill') { want.fill = c === 'fill'; pageAsked = !want.fill; fill(want.fill); }
    else if (c === 'pip') {
      var v = first(sized);
      if (v && v.requestPictureInPicture) pip(v, true);
    }
    forward({ yh: 'cmd', c: c });
  }
  window.__yhCommand = command;
  var told = [];
  window.addEventListener('message', function (e) {
    var d = e.data;
    if (!d || typeof d !== 'object') return;
    if (d.yh === 'cmd') command(d.c);
    else if (d.yh === 'want' && d.w) { want = d.w; if (want.fill) fill(true); }
    else if (d.yh === 'info' && isTop) { if (!filmFrame || frameOf(e.source) === filmFrame) say(d.k, d.x); }
    else if (d.yh === 'size' && isTop) { try { window.flutter_inappwebview.callHandler('yhSize', d.w, d.h); } catch (x) {} }
    else if (d.yh === 'pip' && isTop) {
      // The click goes to the middle of the window: only for the frame there,
      // never on an advert or the site's own button.
      if (d.s !== 'click' || inMiddle(e.source)) pipSay(String(d.s), String(d.m || ''));
      else if (d.m !== 'sound') pipSay('no', 'covered');
    }
    else if (d.yh === 'pos' && isTop) {
      // A minute or longer and running: the film, not an advert.
      if (!d.p && (d.d >= 60 || d.s || (want.fill && !first(timed)))) filmIn(e.source);
      if (told.indexOf(e.source) < 0) { told.push(e.source); try { e.source.postMessage({ yh: 'want', w: want }, '*'); } catch (x) {} }
      if (filmFrame ? frameOf(e.source) !== filmFrame : (d.d < 60 && first(timed))) return;
      try { window.flutter_inappwebview.callHandler('yhPos', d.t, d.d, !!d.p, !!d.e, !!d.w, d.b || 0, !!d.s); } catch (x) {}
    }
  });
  document.addEventListener('pause', function (e) { if (e.isTrusted && e.target && e.target.tagName === 'VIDEO' && started && document.visibilityState === 'visible') userPaused = true; }, true);
  document.addEventListener('playing', function (e) { started = true; userPaused = false; report(); siteMuted(e.target); }, true);
  document.addEventListener('loadedmetadata', report, true);
  document.addEventListener('loadeddata', function () { tryPlay(false); }, true);
  document.addEventListener('canplay', function () { tryPlay(false); }, true);
  var iv = setInterval(function () { if (Date.now() - t0 > 30000) { clearInterval(iv); return; } if (!started) tryPlay(false); }, 700);
  tryPlay(false);
  // 0.7.6: dismiss site resume dialogs (such as AVSub) by clicking continue
  // once when both continue and start-over controls appear in the same box.
  function watchResumeDialog() {
    var RESUME_WORDS = ['xem tiếp', 'continue', 'resume'];
    var RESET_WORDS = ['từ đầu', 'xem từ đầu', 'start over', 'from the beginning'];
    var BLOCK_ASCII = /\b(?:ad|ads|login|log\s+in|sign\s+in|register|sign\s+up|verify|verification|captcha|cloudflare|human|robot|turnstile|recaptcha|hcaptcha|sponsor|sponsored|download|install)\b/i;
    var BLOCK_VI = ['đăng nhập', 'đăng ký', 'xác minh', 'quảng cáo', 'tải ngay', 'tải xuống', 'cài đặt'];
    var UNSAFE_SEL = 'input[type="password"],iframe[src*="challenges."],iframe[src*="captcha"],.cf-turnstile,.g-recaptcha,.h-captcha';
    var BTN_SEL = 'button,[role="button"],a,input[type="button"],input[type="submit"],[onclick],[class*="btn"],[class*="button"]';
    var CUTOFF_MS = 60000;
    var seen = [];
    var startAt = Date.now();
    function norm(s) {
      return String(s || '').replace(/\s+/g, ' ').replace(/^\s+|\s+$/g, '').toLowerCase();
    }
    function inList(text, arr) {
      if (!text) return false;
      for (var i = 0; i < arr.length; i++) {
        if (text === arr[i]) return true;
      }
      return false;
    }
    function labelOf(el) {
      var tag = (el.tagName || '').toUpperCase();
      if (tag === 'INPUT') return norm(el.value);
      return norm(el.textContent || el.innerText);
    }
    function isBlockedText(raw) {
      var text = norm(raw);
      if (!text) return false;
      if (BLOCK_ASCII.test(text)) return true;
      for (var i = 0; i < BLOCK_VI.length; i++) {
        if (text.indexOf(BLOCK_VI[i]) !== -1) return true;
      }
      return false;
    }
    function attrText(el) {
      var cls = typeof el.className === 'string' ? el.className : '';
      var parts = [
        el.id || '',
        cls,
        el.getAttribute ? (el.getAttribute('aria-label') || '') : '',
        el.getAttribute ? (el.getAttribute('title') || '') : ''
      ];
      return parts.join(' ').replace(/[_-]+/g, ' ');
    }
    function isBlockedEl(el) {
      return isBlockedText(attrText(el));
    }
    function isBlockedBox(box) {
      if (isBlockedEl(box)) return true;
      if (isBlockedText(box.textContent || box.innerText)) return true;
      try {
        if (box.querySelector && box.querySelector(UNSAFE_SEL)) return true;
      } catch (e) {}
      return false;
    }
    function isUnsafeAnchor(a) {
      var target = a.getAttribute ? norm(a.getAttribute('target')) : '';
      if (target === '_blank') return true;
      if (!a.hasAttribute || !a.hasAttribute('href')) return false;
      var raw = String(a.getAttribute('href') || '').replace(/^\s+|\s+$/g, '');
      if (!raw) return false;
      var low = raw.toLowerCase();
      if (low.charAt(0) === '#') return false;
      if (low.indexOf('javascript:') === 0) return false;
      return true;
    }
    function hasUnsafeLink(el, stopAt) {
      for (var cur = el; cur && cur !== document.body && cur !== document.documentElement; cur = cur.parentElement) {
        if ((cur.tagName || '').toUpperCase() === 'A' && isUnsafeAnchor(cur)) return true;
        if (cur === stopAt) break;
      }
      return false;
    }
    function isVisible(el) {
      if (!el || el.nodeType !== 1) return false;
      var r = el.getBoundingClientRect ? el.getBoundingClientRect() : null;
      var w = r ? r.width : (el.offsetWidth || 0);
      var h = r ? r.height : (el.offsetHeight || 0);
      if (!(w > 0 && h > 0)) return false;
      for (var cur = el; cur && cur.nodeType === 1; cur = cur.parentElement) {
        var st = null;
        try { st = window.getComputedStyle ? window.getComputedStyle(cur, null) : null; } catch (e) {}
        if (st) {
          if (st.display === 'none' || st.visibility === 'hidden' || st.visibility === 'collapse') return false;
          if (st.opacity === '0' || parseFloat(st.opacity) === 0) return false;
        }
      }
      return true;
    }
    function isDialogRole(el) {
      if (!el || !el.getAttribute) return false;
      var role = norm(el.getAttribute('role'));
      return role === 'dialog' || role === 'alertdialog' || norm(el.getAttribute('aria-modal')) === 'true';
    }
    function pickBox(cont, reset) {
      var minLen = labelOf(cont).length + labelOf(reset).length + 20;
      var box = null;
      var cur = cont.parentElement;
      for (var depth = 0; cur && cur !== document.body && cur !== document.documentElement && depth < 12; depth++, cur = cur.parentElement) {
        if (cur.contains && cur.contains(reset)) { box = cur; break; }
      }
      if (!box) return null;
      while (box.parentElement && box.parentElement !== document.body && box.parentElement !== document.documentElement) {
        if (isDialogRole(box)) break;
        if (norm(box.textContent || box.innerText).length > minLen) break;
        var up = box.parentElement;
        var upLen = norm(up.textContent || up.innerText).length;
        if (!isDialogRole(up) && upLen > 1500) break;
        var hasChrome = false;
        try { hasChrome = !!(up.querySelector && up.querySelector('header,nav')); } catch (e) {}
        if (hasChrome) break;
        box = up;
      }
      return box;
    }
    function isNativeBtn(el) {
      var tag = (el.tagName || '').toUpperCase();
      return tag === 'BUTTON' || tag === 'A' || tag === 'INPUT';
    }
    function keepControl(el, arr, words) {
      var lbl = labelOf(el);
      if (!inList(lbl, words)) return;
      if (!isNativeBtn(el)) {
        for (var p = el.parentElement; p && p !== document.body && p !== document.documentElement; p = p.parentElement) {
          if (isNativeBtn(p) && labelOf(p) === lbl) return;
        }
      }
      for (var i = arr.length - 1; i >= 0; i--) {
        if (arr[i].contains && arr[i].contains(el)) arr.splice(i, 1);
        else if (el.contains && el.contains(arr[i])) return;
      }
      arr.push(el);
    }
    function dismissOnce() {
      var nodes = [];
      try { nodes = Array.prototype.slice.call(document.querySelectorAll(BTN_SEL)); } catch (e) { return false; }
      var contList = [];
      var resetList = [];
      for (var i = 0; i < nodes.length; i++) {
        var el = nodes[i];
        if (!el || el.nodeType !== 1) continue;
        keepControl(el, contList, RESUME_WORDS);
        keepControl(el, resetList, RESET_WORDS);
      }
      if (!contList.length || !resetList.length) return false;
      for (var c = 0; c < contList.length; c++) {
        var cont = contList[c];
        if (cont.disabled) continue;
        if (cont.getAttribute && norm(cont.getAttribute('aria-disabled')) === 'true') continue;
        if (cont.getAttribute && cont.getAttribute('data-yh-resume-clicked') === '1') continue;
        if (!isVisible(cont)) continue;
        for (var r = 0; r < resetList.length; r++) {
          var reset = resetList[r];
          if (reset === cont) continue;
          if ((cont.contains && cont.contains(reset)) || (reset.contains && reset.contains(cont))) continue;
          if (!isVisible(reset)) continue;
          var box = pickBox(cont, reset);
          if (!box || box === document.body || box === document.documentElement) continue;
          if (seen.indexOf(box) !== -1) continue;
          if (box.getAttribute && box.getAttribute('data-yh-resume-clicked') === '1') continue;
          if (!isVisible(box)) continue;
          if (isBlockedBox(box) || isBlockedEl(cont) || hasUnsafeLink(cont, box)) continue;
          seen.push(box);
          try { if (box.setAttribute) box.setAttribute('data-yh-resume-clicked', '1'); } catch (e) {}
          try { if (cont.setAttribute) cont.setAttribute('data-yh-resume-clicked', '1'); } catch (e) {}
          try { cont.click(); } catch (e) {}
          return true;
        }
      }
      return false;
    }
    try { dismissOnce(); } catch (e) {}
    var timer = setInterval(function () {
      if (Date.now() - startAt >= CUTOFF_MS) { clearInterval(timer); return; }
      try { dismissOnce(); } catch (e) {}
    }, 800);
  }
  watchResumeDialog();
  // 0.7.6: an embedded player sometimes hangs the first time it is opened and
  // works the second time. It is loaded again once, never while the viewer is
  // busy with it or a check of the site is on screen.
  if (!isTop) setTimeout(function () {
    try {
      if (started || userPaused || videos().some(timed)) return;
      if (navigator.userActivation && navigator.userActivation.hasBeenActive) return;
      if (/just a moment|attention required/i.test(document.title)) return;
      if (document.querySelector('iframe[src*="challenges."],iframe[src*="captcha"],.cf-turnstile,.g-recaptcha,.h-captcha')) return;
      if (!window.jwplayer && !videos().length && !document.querySelector('script[src*="player"]')) return;
      var key = 'yh_again_' + location.pathname;
      if (sessionStorage.getItem(key)) return;
      sessionStorage.setItem(key, '1');
      location.reload();
    } catch (e) {}
  }, 20000);
})();
""";
}

/// The player's own buttons over a page that is being looked at: before the
/// film runs, or when the viewer asked for the page. They step aside after a
/// while, since the site may have something of its own up there.
class YomiWebPageBar extends StatefulWidget {
  final Widget child;
  const YomiWebPageBar({super.key, required this.child});

  @override
  State<YomiWebPageBar> createState() => _YomiWebPageBarState();
}

class _YomiWebPageBarState extends State<YomiWebPageBar> {
  final _open = Stopwatch()..start();
  bool _shown = true;
  Timer? _hide;

  @override
  void initState() {
    super.initState();
    _later();
  }

  @override
  void dispose() {
    _hide?.cancel();
    super.dispose();
  }

  void _later() {
    _hide?.cancel();
    _hide = Timer(const Duration(seconds: 4), () {
      if (!mounted) return;
      // 0.7.5: a page that shows nothing left a black screen without a way back.
      if (yhKeepWebBar(playing: false, waited: _open.elapsed)) return _later();
      setState(() => _shown = false);
    });
  }

  void _show() {
    if (!_shown) setState(() => _shown = true);
    _later();
  }

  @override
  Widget build(BuildContext context) => Positioned(
    top: 0,
    left: 0,
    right: 0,
    child: MouseRegion(
      onHover: (_) => _show(),
      child: _shown || isTv
          ? DecoratedBox(
              decoration: const BoxDecoration(color: Colors.black54),
              child: SafeArea(
                bottom: false,
                child: Material(
                  type: MaterialType.transparency,
                  child: widget.child,
                ),
              ),
            )
          : GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: _show,
              child: const SafeArea(
                bottom: false,
                child: SizedBox(height: 28, width: double.infinity),
              ),
            ),
    ),
  );
}

/// Below the player's spinner while a site is being opened out of sight.
class YomiWebPageHint extends StatelessWidget {
  final YomiWebEngine engine;
  const YomiWebPageHint({super.key, required this.engine});

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: Listenable.merge([engine.needsPage, engine.ready]),
    builder: (context, _) => !engine.needsPage.value || engine.ready.value
        ? const SizedBox.shrink()
        : Align(
            alignment: const Alignment(0, 0.45),
            child: Material(
              type: MaterialType.transparency,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 24),
                    child: Text(
                      tr('Trang web tải lâu hoặc đang chờ bạn thao tác'),
                      textAlign: TextAlign.center,
                      style: const TextStyle(color: Colors.white70),
                    ),
                  ),
                  // A remote cannot point at anything in a page.
                  if (!isTv)
                    TextButton.icon(
                      onPressed: () => engine.askPage(true),
                      icon: const Icon(Icons.public, color: Colors.white),
                      label: Text(
                        tr('Xem trang gốc'),
                        style: const TextStyle(color: Colors.white),
                      ),
                    ),
                ],
              ),
            ),
          ),
  );
}

/// 0.7.5: whether the web player's bar must stay on screen. It leaves once the
/// video runs, or after 45 s for pages that never report a position.
bool yhKeepWebBar({required bool playing, required Duration waited}) =>
    !playing && waited < const Duration(seconds: 45);

/// YomiHub 0.2.0: hides the signals sites use to detect "DevTools open"
/// (window outer size vs inner size, `debugger` loops, devtools-detector /
/// disable-devtool libraries) inside the web player.
const String yomiAntiDevtoolsScript = r'''
(function () {
  try {
    var dp = Object.defineProperty;
    try { dp(window, 'outerWidth', { get: function () { return window.innerWidth; }, configurable: true }); } catch (e) {}
    try { dp(window, 'outerHeight', { get: function () { return window.innerHeight + 80; }, configurable: true }); } catch (e) {}
    var noop = function () {};
    window.DisableDevtool = function () { return { success: false }; };
    window.DisableDevtool.isRunning = false;
    window.devtoolsDetector = { addListener: noop, removeListener: noop, launch: noop, stop: noop, isLaunch: function () { return false; } };
    try { dp(window, 'devtools', { get: function () { return { isOpen: false, orientation: undefined }; }, set: noop, configurable: true }); } catch (e) {}
    ['clear', 'table', 'profile', 'profileEnd'].forEach(function (k) { try { console[k] = noop; } catch (e) {} });
    var F = window.Function;
    var NF = function () {
      var a = Array.prototype.slice.call(arguments);
      if (a.length && typeof a[a.length - 1] === 'string') a[a.length - 1] = a[a.length - 1].replace(/\bdebugger\b/g, '');
      return F.apply(this, a);
    };
    NF.prototype = F.prototype;
    try { F.prototype.constructor = NF; } catch (e) {}
    window.Function = NF;
    var wrap = function (orig) {
      return function (f, t) {
        try {
          if (typeof f === 'string' && /\bdebugger\b/.test(f)) return 0;
          if (typeof f === 'function' && /\bdebugger\b/.test(Function.prototype.toString.call(f))) return 0;
        } catch (e) {}
        return orig.apply(this, arguments);
      };
    };
    window.setInterval = wrap(window.setInterval);
    window.setTimeout = wrap(window.setTimeout);
  } catch (e) {}
})();
''';
