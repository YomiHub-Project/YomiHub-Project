import 'package:mangayomi/yomihub/i18n/yomi_tr.dart';
import 'dart:async';
import 'dart:collection';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_inappwebview/flutter_inappwebview.dart';
import 'package:mangayomi/eval/model/m_bridge.dart' show botToast;
import 'package:mangayomi/main.dart' show webViewEnvironment;
import 'package:mangayomi/models/chapter.dart';
import 'package:mangayomi/models/video.dart' as vid;
import 'package:mangayomi/repositories/chapter_repository.dart';
import 'package:mangayomi/models/history.dart';
import 'package:mangayomi/repositories/history_repository.dart';
import 'package:mangayomi/repositories/manga_repository.dart';
import 'package:mangayomi/utils/log/logger.dart';
import 'package:mangayomi/yomihub/browser/adblock.dart';
import 'package:mangayomi/modules/widgets/tv_pill.dart';
import 'package:mangayomi/utils/platform_utils.dart';
import 'package:mangayomi/yomihub/player/yomi_pip.dart';
import 'package:mangayomi/yomihub/player/youtube_link.dart';
import 'package:mangayomi/yomihub/player/resume_store.dart';
import 'package:mangayomi/yomihub/player/web_stream.dart';
import 'package:mangayomi/modules/manga/download/download_page_widget.dart';
import 'package:mangayomi/providers/l10n_providers.dart';
import 'package:mangayomi/yomihub/prefs/yomi_prefs.dart';

/// YomiHub 0.1.4: plays a server through the site's own web player.
///
/// Some servers only exist as an embedded player page (encrypted MSE
/// players such as AnimeVietsub "DU", Abyss/Hydrax…), so their stream can't
/// be handed to mpv. Extensions return those as videos whose url starts with
/// `yhweb:`; YomiHub opens them here, full screen, with pop-ups and ad
/// redirects blocked.
///
/// 0.1.8: plays by itself as soon as the episode is chosen (also inside the
/// player iframe), Picture-in-Picture (system PiP on Android 8.0+, the
/// browser's own PiP window on Windows) and the full AdBlock (network lists,
/// element hiding, pop-up / redirect blocking) like the in-app browser.
class YomiWebPlayer extends StatefulWidget {
  static const prefix = 'yhweb:';
  final Chapter episode;
  final List<vid.Video> servers;

  /// Where the native player stopped; null = the stored place.
  final Duration? startAt;

  /// 0.7.6: takes the film found inside the page into the app's own player.
  /// Null when that was tried already.
  final void Function(vid.Video video, String page)? onStream;

  /// Opens the next (1) or the previous (-1) episode.
  final void Function(int step)? onNeighbour;
  final bool hasNext, hasPrevious;

  /// The episode is over; true when the next one should start by itself.
  final bool Function()? autoNext;
  const YomiWebPlayer({
    super.key,
    required this.episode,
    required this.servers,
    this.startAt,
    this.onStream,
    this.onNeighbour,
    this.hasNext = false,
    this.hasPrevious = false,
    this.autoNext,
  });

  /// Whether films found in web pages go to the app's player by themselves.
  static bool get autoNative => YomiPrefs.get<bool>('webToNative', true);

  static bool isWeb(vid.Video v) => v.url.startsWith(prefix);

  /// Web-only servers of the episode being played, for the automatic
  /// server switch to fall back on.
  static List<vid.Video> pending = [];

  @override
  State<YomiWebPlayer> createState() => _YomiWebPlayerState();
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

class _YomiWebPlayerState extends State<YomiWebPlayer> {
  int _i = 0;
  bool _ui = true;
  bool _pipSupported = false;
  InAppWebViewController? _c;
  Timer? _hide;
  final _watch = Stopwatch()..start();
  final _playFocus = FocusNode(debugLabel: 'webPlayerPlay');

  /// The bar is opened with a tap strip, which a remote cannot reach.
  /// Position, length and whether it is paused, for the bar.
  final _bar = ValueNotifier<(double, double, bool)>((0, 0, false));
  double? _drag;
  double _speed = 1;
  YomiWebStreamFinder? _finder;
  vid.Video? _stream;

  void _look(InAppWebViewController c) {
    _finder?.close();
    _stream = null;
    final page = _url;
    if (widget.onStream == null ||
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
        setState(() => _stream = v);
        if (YomiWebPlayer.autoNative && !YomiWebPip.inPip.value) _toNative();
      },
      onProtected: () => AppLogger.log(
        '[Trình phát web] Trang ${Uri.tryParse(page)?.host ?? ''} dùng khoá bản quyền (DRM) – chỉ phát được trong trang',
        logLevel: LogLevel.info,
      ),
    )..attach(c);
  }

  void _toNative() {
    final v = _stream;
    if (v == null) return;
    _post('pause');
    _saveNow(force: true);
    widget.onStream?.call(v, _url);
  }

  bool _onRemoteKey(KeyEvent e) {
    if (e is KeyUpEvent || !mounted) return false;
    if (!(ModalRoute.of(context)?.isCurrent ?? true)) return false;
    final k = e.logicalKey;
    if (k == LogicalKeyboardKey.mediaPlayPause) {
      if (e is KeyDownEvent) _post('toggle');
      return true;
    }
    final side = k == LogicalKeyboardKey.arrowLeft
        ? -10
        : k == LogicalKeyboardKey.arrowRight
        ? 10
        : 0;
    final select = tvIsSelectKey(k);
    if (side == 0 &&
        !select &&
        k != LogicalKeyboardKey.arrowUp &&
        k != LogicalKeyboardKey.arrowDown) {
      return false;
    }
    if (_ui) {
      _autoHide();
      return false;
    }
    if (side != 0) {
      _post('skip:$side');
      return true;
    }
    if (e is! KeyDownEvent) return true;
    if (select) _post('toggle');
    setState(() => _ui = true);
    _autoHide();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted && _ui) _playFocus.requestFocus();
    });
    return true;
  }

  vid.Video get _cur => widget.servers[_i];

  @override
  void didUpdateWidget(covariant YomiWebPlayer old) {
    super.didUpdateWidget(old);
    if (_i >= widget.servers.length) _i = 0;
  }
  String get _url => webPlayerPage(_cur.url.substring(YomiWebPlayer.prefix.length));
  bool get _block => YomiAdBlock.activeFor(_url);

  @override
  void initState() {
    super.initState();
    SystemChrome.setPreferredOrientations([
      DeviceOrientation.landscapeLeft,
      DeviceOrientation.landscapeRight,
    ]);
    SystemChrome.setEnabledSystemUIMode(SystemUiMode.immersiveSticky);
    _autoHide();
    _watchSilent();
    // The page is opened once the ad lists are there (a moment, the first time).
    YomiAdBlock.ensureLoaded()
        .timeout(const Duration(seconds: 4), onTimeout: () {})
        .whenComplete(() {
          if (mounted) setState(() => _listsReady = true);
        });
    if (isTv) HardwareKeyboard.instance.addHandler(_onRemoteKey);
    YomiWebPip.inPip.addListener(_onPip);
    YomiPip.open().then((_) async {
      _pipSupported = await YomiWebPip.supported();
      // Left already: Home must not open the small window any more.
      if (!mounted) return;
      await YomiWebPip.setup(auto: YomiPip.autoEnter && _pipSupported);
      if (mounted) setState(() {});
    });
  }

  bool _listsReady = false;

  void _autoHide() {
    _hide?.cancel();
    _hide = Timer(const Duration(seconds: 4), () {
      if (!mounted) return;
      // 0.7.5: a page that shows nothing yet left a black screen without a
      // way back. The bar stays until the video runs.
      if (_ui && yhKeepWebBar(playing: _lastT > 0, waited: _wait.elapsed)) {
        _autoHide();
        return;
      }
      setState(() => _ui = false);
    });
  }

  /// Time since this server was opened.
  final _wait = Stopwatch()..start();
  Timer? _silent;

  void _watchSilent() {
    _silent?.cancel();
    _silent = Timer(const Duration(seconds: 20), () {
      if (!mounted || _lastT > 0) return;
      AppLogger.log(
        '[Trình phát web] Sau 20 giây vẫn chưa phát – ${_cur.quality} – '
        '${Uri.tryParse(_url)?.host ?? ''}',
        logLevel: LogLevel.warning,
      );
    });
  }

  void _openServer(int k) {
    // The same page is not built again, so its controller would be lost.
    if (k == _i) return;
    // The new server goes on where this one was.
    _saveNow(force: true);
    if (_lastT >= 10) _savedSec = _lastT;
    setState(() {
      _i = k;
      _c = null;
      _lastT = 0;
      _lastD = 0;
      _lastSaveMs = 0;
      _resumed = false;
      _playLogged = false;
      _stream = null;
      _endSeen = false;
    });
    _finder?.close();
    _bar.value = (0, 0, false);
    _wait.reset();
    _autoHide();
    _watchSilent();
  }

  void _onHover() {
    if (YomiWebPip.inPip.value) return;
    if (!_ui) setState(() => _ui = true);
    _autoHide();
  }

  Timer? _afterPip;

  void _onPip() {
    _afterPip?.cancel();
    if (!mounted) return;
    final p = YomiWebPip.inPip.value;
    setState(() => _ui = !p);
    _post(p ? 'fill' : 'unfill');
    if (p) {
      _post('play');
      return;
    }
    _autoHide();
    // YouTube's page pauses itself while the window is this small. Back at
    // full size it goes on, but not when the window was closed instead: that
    // would leave the sound on in the background.
    if (!(Uri.tryParse(_url)?.host ?? '').endsWith('youtube.com')) return;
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

  @override
  void dispose() {
    _silent?.cancel();
    _hide?.cancel();
    _afterPip?.cancel();
    HardwareKeyboard.instance.removeHandler(_onRemoteKey);
    _playFocus.dispose();
    _finder?.close();
    YomiWebPip.inPip.removeListener(_onPip);
    // leaving the web player: the app must not go into PiP on Home any more
    YomiWebPip.setup(auto: false);
    SystemChrome.setPreferredOrientations(DeviceOrientation.values);
    SystemChrome.setEnabledSystemUIMode(SystemUiMode.edgeToEdge);
    // 0.4.3: the last known position is written when leaving (it was only
    // saved every few seconds, so the end of the session was lost), the
    // episode is marked as watched only when really watched (≥ 85 %, it used
    // to be after 3 minutes of any playback) and History is updated like the
    // native player does (History tab / Comic-Anime-Novel history in sync).
    _saveNow(force: true);
    _touchHistory(_watch.elapsed.inSeconds);
    _bar.dispose();
    super.dispose();
  }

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
  function videos() {
    var found = list('video');
    if (!found.length) {
      if (Date.now() - deepAt > 3000) { deepAt = Date.now(); deep = inside(document, []); }
      found = deep;
    }
    if (found.length < 2) return found.slice();
    return found.map(function (v) { return [area(v), v]; }).sort(function (a, b) { return b[0] - a[0]; }).map(function (x) { return x[1]; });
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
  var quiet = new WeakSet(), soundAsked = false;
  function playQuietly(v) {
    v.muted = true;
    quiet.add(v);
    start(v, function () { soundOn(v); }, none);
  }
  function soundOn(v) {
    setTimeout(function () {
      if (!quiet.has(v)) return;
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
        if (!isTop && !soundAsked) {
          soundAsked = true;
          askClick(function () { if (!quiet.has(v)) return; quiet.delete(v); v.muted = false; if (v.paused) start(v, none, none); }, 'sound');
        }
      }, 150);
    }, 400);
  }
  // YouTube's mobile page starts its video muted by itself. The viewer already
  // pressed play in the app: turn the sound on, then leave it to them. The page
  // may mute a moment after "playing" or mute again (0.7.5), so this keeps
  // watching for 10 s, three times at most, and stops at the viewer's first tap.
  var soundFrom = 0, soundTries = 0;
  function siteMuted(v) {
    if (!v || v.tagName !== 'VIDEO' || !started) return;
    if (!/(^|\.)youtube\.com$/.test(location.hostname)) return;
    if (!soundFrom) {
      soundFrom = Date.now();
      [1000, 3000, 6000].forEach(function (ms) { setTimeout(function () { siteMuted(v); }, ms); });
    }
    if (soundTries >= 3 || Date.now() - soundFrom > 10000) return;
    if (navigator.userActivation && navigator.userActivation.hasBeenActive) return;
    if (v.muted && !v.paused && !quiet.has(v)) { soundTries++; quiet.add(v); soundOn(v); }
  }
  function tryPlay(force) {
    if (userPaused && !force) return;
    var any = false;
    videos().forEach(function (v) {
      any = true;
      v.playsInline = true;
      v.setAttribute('playsinline', '');
      if (!v.paused && !v.ended) { started = true; if (force && quiet.has(v)) { quiet.delete(v); v.muted = false; } return; }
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
  var FILL_VIDEO = 'html,body{overflow:hidden!important;background:#000!important}'
    + 'body *{visibility:hidden!important}'
    + '[data-yh-fill="up"]{transform:none!important;translate:none!important;scale:none!important;rotate:none!important;'
    + 'filter:none!important;backdrop-filter:none!important;perspective:none!important;contain:none!important;'
    + 'container-type:normal!important;content-visibility:visible!important;will-change:auto!important;'
    + 'clip-path:none!important;mask:none!important;opacity:1!important;overflow:visible!important;'
    + 'animation:none!important;transition:none!important}'
    + 'video[data-yh-fill="video"],iframe[data-yh-fill="video"]{visibility:visible!important;position:fixed!important;inset:0!important;'
    + 'width:100vw!important;height:100vh!important;min-width:0!important;min-height:0!important;'
    + 'max-width:none!important;max-height:none!important;margin:0!important;transform:none!important;'
    + 'transition:none!important;opacity:1!important;z-index:2147483647!important;background:#000!important;object-fit:contain!important}';
  var FILL_FRAME = 'iframe{position:fixed!important;inset:0!important;width:100vw!important;height:100vh!important;z-index:2147483647!important;border:0!important}';
  var fillStyle = null, fillMarked = [], filmFrame = null;
  function fill(on) {
    fillMarked.forEach(function (e) { e.removeAttribute('data-yh-fill'); });
    fillMarked = [];
    // 0.7.6: a film embedded from another page keeps the whole view to itself.
    if (!on && !filmFrame) { if (fillStyle) fillStyle.textContent = ''; return; }
    var v = (on && (first(sized) || videos()[0])) || filmFrame;
    if (!fillStyle) { fillStyle = document.createElement('style'); (document.head || document.documentElement).appendChild(fillStyle); }
    for (var e = v; e; e = e.parentElement) {
      e.setAttribute('data-yh-fill', e === v ? 'video' : 'up');
      fillMarked.push(e);
    }
    fillStyle.textContent = v ? FILL_VIDEO : FILL_FRAME;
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
    if (first(sized)) return;
    var f = frameOf(w);
    if (!f || f === filmFrame) return;
    filmFrame = f;
    fill(false);
  }
  function forward(msg) {
    list('iframe').forEach(function (f) { try { f.contentWindow.postMessage(msg, '*'); } catch (e) {} });
  }
  // YomiHub 0.1.9: report the position (resume where the user stopped)
  var pendingSeek = 0;
  function pos() {
    // The page put another player there: show the page again.
    if (filmFrame && !document.documentElement.contains(filmFrame)) { filmFrame = null; fill(false); }
    // An advert in the same <video> is not the episode (YouTube).
    if (document.querySelector('.ad-showing')) return;
    var v = first(timed);
    if (!v) return;
    if (pendingSeek > 0 && v.readyState >= 1) { try { v.currentTime = pendingSeek; } catch (e) {} pendingSeek = 0; }
    if (isTop) { try { window.flutter_inappwebview.callHandler('yhPos', v.currentTime, v.duration, v.paused, v.ended); } catch (e) {} }
    else { try { window.top.postMessage({ yh: 'pos', t: v.currentTime, d: v.duration, p: v.paused, e: v.ended }, '*'); } catch (e) {} }
  }
  setInterval(pos, 1000);
  document.addEventListener('play', pos, true);
  document.addEventListener('seeked', pos, true);
  document.addEventListener('pause', pos, true);
  document.addEventListener('ended', pos, true);
  document.addEventListener('loadedmetadata', function () { if (pendingSeek > 0) pos(); }, true);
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
      videos().forEach(function (v) { try { v.playbackRate = parseFloat(c.slice(6)) || 1; } catch (e) {} });
      forward({ yh: 'cmd', c: c });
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
      pendingSeek = parseFloat(c.slice(5)) || 0;
      pos();
      forward({ yh: 'cmd', c: c });
      return;
    }
    if (c === 'play') { userPaused = false; tryPlay(true); }
    else if (c === 'fill' || c === 'unfill') fill(c === 'fill');
    else if (c === 'pip') {
      var v = first(sized);
      if (v && v.requestPictureInPicture) pip(v, true);
      else pipClick = Date.now();
    }
    forward({ yh: 'cmd', c: c });
  }
  window.__yhCommand = command;
  window.addEventListener('message', function (e) {
    var d = e.data;
    if (!d || typeof d !== 'object') return;
    if (d.yh === 'cmd') command(d.c);
    else if (d.yh === 'size' && isTop) { try { window.flutter_inappwebview.callHandler('yhSize', d.w, d.h); } catch (x) {} }
    else if (d.yh === 'pip' && isTop) {
      // The click goes to the middle of the window: only for the frame there,
      // never on an advert or the site's own button.
      if (d.s !== 'click' || inMiddle(e.source)) pipSay(String(d.s), String(d.m || ''));
      else if (d.m !== 'sound') pipSay('no', 'covered');
    }
    else if (d.yh === 'pos' && isTop) {
      // A minute or longer and running: the film, not an advert.
      if (d.d >= 60 && !d.p) filmIn(e.source);
      try { window.flutter_inappwebview.callHandler('yhPos', d.t, d.d, !!d.p, !!d.e); } catch (x) {}
    }
  });
  document.addEventListener('pause', function (e) { if (e.isTrusted && e.target && e.target.tagName === 'VIDEO' && started && document.visibilityState === 'visible') userPaused = true; }, true);
  document.addEventListener('playing', function (e) { started = true; userPaused = false; report(); siteMuted(e.target); }, true);
  document.addEventListener('loadedmetadata', report, true);
  document.addEventListener('loadeddata', function () { tryPlay(false); }, true);
  document.addEventListener('canplay', function () { tryPlay(false); }, true);
  var iv = setInterval(function () { if (Date.now() - t0 > 30000) { clearInterval(iv); return; } if (!started) tryPlay(false); }, 700);
  tryPlay(false);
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

  // ───── YomiHub 0.1.9: resume position (every Film & Movie extension) ─────
  bool _resumed = false;
  int _lastSaveMs = 0;

  /// 0.4.3: the episode as stored now. The [Chapter] handed to the player
  /// can be a stale copy from the episode list, so a position saved by the
  /// previous session was not seen and playback restarted from 0.
  Chapter get _fresh =>
      (widget.episode.id != null
          ? chapterRepository.findByIdSync(widget.episode.id!)
          : null) ??
      widget.episode;

  double _lastT = 0, _lastD = 0;
  bool _playLogged = false;

  void _saveNow({bool force = false}) {
    if (_lastD <= 0 || _lastT <= 0) return;
    if (!_resumed && _savedSec > 0 && _lastT < 5) return;
    final now = DateTime.now().millisecondsSinceEpoch;
    if (!force && now - _lastSaveMs < 4000) return;
    _lastSaveMs = now;
    final ep = _fresh
      ..lastPageRead = (_lastT * 1000).round().toString()
      ..duration = (_lastD * 1000).round().toString()
      ..updatedAt = now;
    if (_lastT >= _lastD * 0.85) ep.isRead = true;
    YomiResumeStore.remember(
      ep.id,
      Duration(milliseconds: (_lastT * 1000).round()),
      Duration(milliseconds: (_lastD * 1000).round()),
    );
    widget.episode
      ..lastPageRead = ep.lastPageRead
      ..duration = ep.duration
      ..updatedAt = now
      ..isRead = ep.isRead;
    try {
      chapterRepository.saveSync(ep);
    } catch (e) {
      AppLogger.logOnce(
        'webpos:${ep.id}',
        '[Trình phát web] Không lưu được vị trí đã xem của tập "${ep.name}": $e',
        logLevel: LogLevel.error,
      );
    }
  }

  void _touchHistory(int elapsedSeconds) {
    try {
      final ep = _fresh;
      final manga = ep.manga.value;
      if (manga == null || manga.id == null) return;
      manga.lastRead = DateTime.now().millisecondsSinceEpoch;
      mangaRepository.save(manga);
      final old = historyRepository.findFirstByMangaId(manga.id);
      final h = (old ??
              History(
                mangaId: manga.id,
                date: '',
                itemType: manga.itemType,
                chapterId: ep.id,
              ))
        ..chapterId = ep.id
        ..chapter.value = ep
        ..date = DateTime.now().millisecondsSinceEpoch.toString();
      if (elapsedSeconds > 0) {
        h.readingTimeSeconds = (h.readingTimeSeconds ?? 0) + elapsedSeconds;
      }
      historyRepository.save(h);
    } catch (e) {
      AppLogger.logOnce(
        'webhist:${widget.episode.id}',
        '[Trình phát web] Không cập nhật được Lịch sử: $e',
        logLevel: LogLevel.warning,
      );
    }
  }

  /// Saved position of this episode in seconds (0 = from the start).
  late double _savedSec = () {
    final e = _fresh;
    // The save made just before the hand-over may still be in the queue.
    final ms =
        widget.startAt?.inMilliseconds ??
        int.tryParse(e.lastPageRead ?? '') ??
        0;
    final total = int.tryParse(e.duration ?? '') ?? 0;
    if (ms < 10000) return 0.0;
    if (total > 0 && ms > total * 0.95) return 0.0; // finished: start over
    return ms / 1000;
  }();

  void _resumeOnce() {
    if (_resumed) return;
    _resumed = true;
    final s = _savedSec;
    if (s > 0) {
      _post('seek:${s.toStringAsFixed(1)}');
      ScaffoldMessenger.maybeOf(context)?.showSnackBar(
        SnackBar(
          duration: const Duration(seconds: 3),
          content: Text(tr('Xem tiếp từ {p0}', {'p0': _fmt(s)})),
        ),
      );
    }
  }

  static String _fmt(double s) {
    final d = Duration(seconds: s.round());
    final h = d.inHours, m = d.inMinutes % 60, sec = d.inSeconds % 60;
    String two(int v) => v.toString().padLeft(2, '0');
    return h > 0 ? '$h:${two(m)}:${two(sec)}' : '${two(m)}:${two(sec)}';
  }

  bool _endSeen = false;

  /// What the page says is only a claim.
  static num _number(List<dynamic> a, int i) {
    final v = i < a.length ? a[i] : null;
    return v is num && v.isFinite ? v : 0;
  }

  void _onPos(num t, num d, {bool paused = false, bool ended = false}) {
    if (d <= 0 || t <= 0 || !d.isFinite || !t.isFinite) return;
    _bar.value = (t.toDouble(), d.toDouble(), paused);
    if (ended && !_endSeen && d > 120 && (_resumed || _savedSec <= 0)) {
      _endSeen = true;
      _lastT = t.toDouble();
      _lastD = d.toDouble();
      _saveNow(force: true);
      if (widget.hasNext && (widget.autoNext?.call() ?? false)) {
        widget.onNeighbour?.call(1);
      }
      return;
    }
    if (!_resumed && _savedSec > 0 && t < 5) return; // not resumed yet
    if (!_playLogged && _lastT > 0 && t > _lastT) {
      _playLogged = true;
      AppLogger.log(
        '[Trình phát web] Đang phát ở ${_fmt(t.toDouble())} – ${_cur.quality}',
        logLevel: LogLevel.info,
      );
    }
    _lastT = t.toDouble();
    _lastD = d.toDouble();
    _saveNow();
  }

  void _post(String cmd) {
    final c = _c;
    if (c == null) return;
    final js = "window.__yhCommand && window.__yhCommand('$cmd');";
    // WebView2 ignores mediaPlaybackRequiresUserGesture. The viewer did press
    // play, in the app: pass that on, or the video starts without sound.
    final Future<dynamic> sent = Platform.isWindows && (cmd == 'play' || cmd == 'pip')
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
    } else if (state == 'no' && mounted) {
      AppLogger.log('[Trình phát web] Hình trong hình: ${a[1]}', logLevel: LogLevel.warning);
      botToast(tr('Không bật được Hình trong hình: {p0}', {'p0': '${a[1]}'}), second: 3);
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
      setState(() => _ui = false);
      final ok = await YomiWebPip.enter();
      if (!ok) _post('unfill');
    } else {
      // Windows (WebView2): the browser's own floating PiP window
      _post('pip');
    }
  }

  /// Below the title and not at the bottom, where the site has its own bar.
  Widget _controls(BuildContext context) {
    Widget button(IconData icon, String tip, VoidCallback onTap) => IconButton(
      tooltip: tip,
      visualDensity: VisualDensity.compact,
      icon: Icon(icon, color: Colors.white),
      onPressed: () {
        _autoHide();
        onTap();
      },
    );
    return ValueListenableBuilder(
      valueListenable: _bar,
      builder: (context, bar, _) {
        final (t, d, paused) = bar;
        final at = _drag ?? t;
        return Row(
          children: [
            if (widget.hasPrevious)
              button(
                Icons.skip_previous,
                context.l10n.previous(context.l10n.episode),
                () => widget.onNeighbour?.call(-1),
              ),
            if (d > 0) button(Icons.replay_10, '-10 s', () => _post('skip:-10')),
            IconButton(
              focusNode: _playFocus,
              autofocus: isTv,
              tooltip: tr('Phát'),
              icon: Icon(
                d > 0 && !paused ? Icons.pause : Icons.play_arrow,
                color: Colors.white,
              ),
              onPressed: () {
                _autoHide();
                _post(isTv || d > 0 ? 'toggle' : 'play');
              },
            ),
            if (d > 0) button(Icons.forward_10, '+10 s', () => _post('skip:10')),
            if (widget.hasNext)
              button(
                Icons.skip_next,
                context.l10n.next_episode,
                () => widget.onNeighbour?.call(1),
              ),
            if (d > 0) ...[
              Text(
                '${_fmt(at)} / ${_fmt(d)}',
                style: const TextStyle(color: Colors.white, fontSize: 12),
              ),
              Expanded(
                // The remote seeks with left and right while the bar is hidden.
                child: ExcludeFocus(
                  excluding: isTv,
                  child: Slider(
                    value: at.clamp(0, d),
                    max: d,
                    onChanged: (v) {
                      _autoHide();
                      setState(() => _drag = v);
                    },
                    onChangeEnd: (v) {
                      _post('seek:${v.toStringAsFixed(1)}');
                      _bar.value = (v, d, paused);
                      setState(() => _drag = null);
                    },
                  ),
                ),
              ),
              PopupMenuButton<double>(
                tooltip: context.l10n.playback_speed,
                initialValue: _speed,
                onSelected: (v) {
                  setState(() => _speed = v);
                  _post('speed:$v');
                },
                itemBuilder: (_) => [
                  for (final v in const [0.5, 0.75, 1.0, 1.25, 1.5, 1.75, 2.0])
                    PopupMenuItem(value: v, child: Text('${v}x')),
                ],
                child: Padding(
                  padding: const EdgeInsets.all(8),
                  child: Text(
                    '${_speed}x',
                    style: const TextStyle(color: Colors.white),
                  ),
                ),
              ),
            ],
          ],
        );
      },
    );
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
    // YomiHub 0.1.9: the system Back key puts the video in PiP (Android)
    final backPip = Platform.isAndroid && YomiPip.backToPip && _pipSupported && !YomiWebPip.inPip.value;
    return PopScope(
      canPop: !backPip,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop && backPip) _pip();
      },
      child: _page(context),
    );
  }

  Widget _page(BuildContext context) {
    final block = _block;
    return Scaffold(
      backgroundColor: Colors.black,
      body: MouseRegion(
        // A mouse has no reason to click the invisible strip at the top.
        onHover: isTv ? null : (_) => _onHover(),
        child: Stack(
        children: [
          // With a remote the keys stay with the bar; the page would keep them.
          ExcludeFocus(
            excluding: isTv,
            child: !_listsReady ? const SizedBox.expand() : InAppWebView(
            key: ValueKey(_i),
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
                  ? block || widget.onStream != null
                  : Platform.isWindows && block,
              contentBlockers: block ? YomiAdBlock.contentBlockers() : [],
            ),
            initialUserScripts: UnmodifiableListView([
              // YomiHub 0.2.0: AVSub's player showed "Developer Tools đang
              // mở" in the WebView (outer/inner size heuristics, debugger
              // traps): make the page see a normal browser window.
              UserScript(
                source: _antiDevtoolsScript,
                injectionTime: UserScriptInjectionTime.AT_DOCUMENT_START,
                forMainFrameOnly: false,
              ),
              if (widget.onStream != null && YomiWebStream.canLookInto(_url))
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
                  source: YomiAdBlock.pageScript(YomiAdBlock.hostOf(_url)),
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
                  _onPos(
                    _number(a, 0),
                    _number(a, 1),
                    paused: a.length > 2 && a[2] == true,
                    ended: a.length > 3 && a[3] == true,
                  );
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
                  _resumeOnce();
                  final w = _number(a, 0), h = _number(a, 1);
                  if (w <= 0 || h <= 0) return null;
                  YomiWebPip.setup(
                    auto: YomiPip.autoEnter && _pipSupported,
                    w: w.round(),
                    h: h.round(),
                  );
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
                if (block) {
                  await c.evaluateJavascript(
                    source: YomiAdBlock.pageScript(YomiAdBlock.hostOf(_url)),
                  );
                }
                _post('play');
              } catch (error) {
                AppLogger.log(
                  'Web player script failed: $error',
                  logLevel: LogLevel.warning,
                );
              }
            },
            onReceivedError: (c, r, e) {
              if (r.isForMainFrame ?? false) {
                AppLogger.log(
                  'Web player ${widget.servers[_i].quality} ${r.url}: ${e.description}',
                  logLevel: LogLevel.error,
                );
              }
            },
          ),
          ),
          // tap strip at the top toggles the overlay
          Positioned(
            top: 0,
            left: 0,
            right: 0,
            height: 36,
            child: GestureDetector(
              behavior: HitTestBehavior.translucent,
              onTap: () {
                setState(() => _ui = !_ui);
                if (_ui) _autoHide();
              },
            ),
          ),
          if (_ui)
            Positioned(
              top: 0,
              left: 0,
              right: 0,
              child: SafeArea(
                bottom: false,
                child: Container(
                  color: Colors.black54,
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                  Row(
                    children: [
                      IconButton(
                        icon: const Icon(Icons.arrow_back, color: Colors.white),
                        onPressed: () => Navigator.pop(context),
                      ),
                      Expanded(
                        child: Text(
                          widget.episode.name ?? '',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(color: Colors.white),
                        ),
                      ),
                      if (_stream != null)
                        IconButton(
                          tooltip: tr('Phát bằng trình phát của ứng dụng'),
                          icon: const Icon(
                            Icons.smart_display_outlined,
                            color: Colors.white,
                          ),
                          onPressed: _toNative,
                        ),
                      if (YomiWebStream.canLookInto(_url))
                        IconTheme(
                          data: const IconThemeData(color: Colors.white),
                          child: ChapterPageDownload(chapter: widget.episode),
                        ),
                      if (YomiPip.showButton)
                        IconButton(
                          tooltip: tr('Hình trong hình'),
                          icon: const Icon(
                            Icons.picture_in_picture_alt_outlined,
                            color: Colors.white,
                          ),
                          onPressed: _pip,
                        ),
                      Flexible(
                        child: SingleChildScrollView(
                          scrollDirection: Axis.horizontal,
                          child: Row(
                            children: [
                              for (var k = 0; k < widget.servers.length; k++)
                                Padding(
                                  padding: const EdgeInsets.only(left: 6),
                                  child: ChoiceChip(
                                    label: Text(widget.servers[k].quality),
                                    selected: k == _i,
                                    onSelected: (_) => _openServer(k),
                                  ),
                                ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                  _controls(context),
                    ],
                  ),
                ),
              ),
            ),
        ],
        ),
      ),
    );
  }
}

/// 0.7.5: whether the web player's bar must stay on screen. It leaves once the
/// video runs, or after 45 s for pages that never report a position.
bool yhKeepWebBar({required bool playing, required Duration waited}) =>
    !playing && waited < const Duration(seconds: 45);

/// YomiHub 0.2.0: hides the signals sites use to detect "DevTools open"
/// (window outer size vs inner size, `debugger` loops, devtools-detector /
/// disable-devtool libraries) inside the web player.
const String _antiDevtoolsScript = r'''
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
