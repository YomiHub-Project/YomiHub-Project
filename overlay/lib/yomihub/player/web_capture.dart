import 'dart:async';
import 'dart:collection';
import 'dart:convert';
import 'dart:io';
import 'dart:isolate';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart' show AppLifecycleState, WidgetsBinding;
import 'package:flutter_inappwebview/flutter_inappwebview.dart';
import 'package:mangayomi/main.dart' show webViewEnvironment;
import 'package:mangayomi/models/video.dart' as vid;
import 'package:mangayomi/utils/log/logger.dart';
import 'package:mangayomi/yomihub/i18n/yomi_tr.dart';
import 'package:mangayomi/yomihub/net/media_sniffer.dart';
import 'package:mangayomi/yomihub/player/web_player.dart'
    show yomiAntiDevtoolsScript;
import 'package:mangayomi/yomihub/player/web_stream.dart';
import 'package:mangayomi/yomihub/video/capture_arrange.dart';
import 'package:mangayomi/yomihub/video/fmp4_join.dart';
import 'package:mangayomi/yomihub/video/hls_media.dart';
import 'package:path/path.dart' as path;

/// 0.7.7: saves a film that only its own web page can read (parts hidden in
/// pictures, addresses that work once, hosts that answer nobody but the page).
///
/// Whatever the page does to get its parts, it hands plain MP4 to the browser
/// in the end (`SourceBuffer.appendBuffer`). A copy of that is kept, the film
/// is moved forward as soon as a stretch has arrived, and the parts are joined
/// into an ordinary .mp4. The idea is the "cache capture" of cat-catch
/// (GPL-3.0); the code is our own. Films under DRM are refused.
class YomiWebCapture {
  YomiWebCapture._();

  /// A [vid.Video] with this in front of its page is saved by [save].
  static const prefix = 'yhcap:';

  static bool isCapture(String url) => url.startsWith(prefix);

  /// What to say when a page gave no film. An old system WebView refuses the
  /// players that ask for parts of a file on another host (a `Range` header
  /// needed the host's permission there), so the page cannot play either and
  /// only an update helps.
  static String notFoundText(String webViewVersion) {
    final none = tr('Không tìm thấy phim trong trang web của máy chủ này');
    final major = int.tryParse(webViewVersion.split('.').first) ?? 0;
    if (major == 0 || major >= 110) return none;
    return '$none. ${tr('⚠️ Bản WebView đã cũ, nhiều trang có thể lỗi. Hãy cập nhật Android System WebView / Chrome (Windows: WebView2).')}';
  }

  static Future<String> notFound() async {
    var version = '';
    try {
      if (Platform.isAndroid) {
        final pkg = await InAppWebViewController.getCurrentWebViewPackage();
        version = pkg?.versionName ?? '';
      }
    } catch (_) {}
    return notFoundText(version);
  }

  static vid.Video videoFor(vid.Video server) {
    final url = '$prefix${YomiWebStream.pageOf(server)}';
    return vid.Video(
      url,
      server.quality,
      url,
      headers: server.headers,
      subtitles: server.subtitles,
    );
  }

  static String clock(double seconds) {
    final s = seconds.round();
    String two(int n) => '$n'.padLeft(2, '0');
    return '${s >= 3600 ? '${s ~/ 3600}:' : ''}${two(s ~/ 60 % 60)}:${two(s % 60)}';
  }

  /// How long nothing has come in. Android and iOS put off opening a film
  /// while the app is not on screen (Note 9, 02/01/2027: a download started
  /// just before leaving the app failed), so time spent away does not count.
  @visibleForTesting
  static Duration quietFor(DateTime now, DateTime since, DateTime? lastAway) =>
      now.difference(
        lastAway != null && lastAway.isAfter(since) ? lastAway : since,
      );

  static bool get _away =>
      (Platform.isAndroid || Platform.isIOS) &&
      const {
        AppLifecycleState.hidden,
        AppLifecycleState.paused,
      }.contains(WidgetsBinding.instance.lifecycleState);

  static Future<void> _turn = Future.value();

  /// Plays the page of [video] unseen and writes its film to [output].
  /// Returns the subtitles that the page offers.
  static Future<List<vid.Track>> save(
    vid.Video video, {
    required String output,
    required String tempDir,
    required void Function(double done) onProgress,
    required bool Function() cancelled,
    Duration startPatience = const Duration(seconds: 75),
    Duration stallPatience = const Duration(seconds: 90),
  }) async {
    final before = _turn;
    final mine = Completer<void>();
    _turn = mine.future;
    HeadlessInAppWebView? web;
    Timer? watch;
    final store = CaptureStore(tempDir);
    final subtitles = <String, vid.Track>{
      for (final t in video.subtitles ?? const <vid.Track>[])
        if (t.file != null) t.file!: t,
    };
    try {
      await before;
      if (cancelled()) throw const CaptureException('Đã huỷ');
      await store.open();
      final page = video.url.substring(prefix.length);
      final none = await notFound();
      final done = Completer<String>();
      // An error may come while nobody waits for it yet.
      unawaited(done.future.then<void>((_) {}, onError: (_) {}));
      void fail(Object e) {
        if (!done.isCompleted) done.completeError(e);
      }

      store
        ..onDone = (session) {
          if (!done.isCompleted) done.complete(session);
        }
        ..onError = fail
        ..onProgress = onProgress;
      web = HeadlessInAppWebView(
        webViewEnvironment: webViewEnvironment,
        initialSettings: InAppWebViewSettings(
          mediaPlaybackRequiresUserGesture: false,
          javaScriptCanOpenWindowsAutomatically: false,
          supportMultipleWindows: false,
        ),
        initialUserScripts: UnmodifiableListView([
          for (final source in const [
            script,
            YomiWebStream.script,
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
          headers: video.headers,
        ),
        onWebViewCreated: (c) => c
          ..addJavaScriptHandler(
            handlerName: 'yhCap',
            callback: (args) => args.isEmpty ? '' : store.onMessage(args.first),
          )
          ..addJavaScriptHandler(
            handlerName: 'yhStream',
            callback: (args) {
              final m = args.firstOrNull;
              if (m is! Map || m['kind'] != 'sub') return null;
              final url = '${m['url'] ?? ''}';
              if (!url.startsWith('http') ||
                  url.contains('thumb') ||
                  (YomiWebStreamFinder.isInside(url) &&
                      !YomiWebStreamFinder.isInside(page)) ||
                  subtitles.length > 30) {
                return null;
              }
              final label = '${m['label'] ?? ''}'.trim();
              subtitles[url] = vid.Track(
                file: url,
                label: label.isEmpty ? 'Sub ${subtitles.length + 1}' : label,
              );
              return null;
            },
          ),
        onCreateWindow: (c, action) async => false,
      );
      // A page opened while the app is away never starts its film.
      while (_away) {
        if (cancelled()) throw const CaptureException('Đã huỷ');
        await Future<void>.delayed(const Duration(seconds: 1));
      }
      await web.run().timeout(const Duration(seconds: 40));
      final began = DateTime.now();
      DateTime? lastAway;
      var left = false;
      watch = Timer.periodic(const Duration(seconds: 1), (_) {
        if (cancelled()) fail(const CaptureException('Đã huỷ'));
        final grown = store.lastGrowth;
        final now = DateTime.now();
        if (_away) {
          lastAway = now;
          left = true;
        } else if (left) {
          left = false;
          // Left before the film had begun: the page has to start anew, it
          // does not make up for that by itself (Note 9, 02/01/2027).
          if (grown == null) {
            unawaited(
              web?.webViewController?.reload().catchError((_) {}) ??
                  Future<void>.value(),
            );
          }
        }
        final quiet = quietFor(now, grown ?? began, lastAway);
        final broken = store.brokenAt;
        if (broken != null && quiet > const Duration(seconds: 40)) {
          fail(
            CaptureException(
              tr('Phim trên trang này bị thiếu đoạn từ {p0}, không tải đủ được', {
                'p0': clock(broken),
              }),
            ),
          );
          return;
        }
        if (quiet > (grown == null ? startPatience : stallPatience)) {
          fail(CaptureException(none));
        }
      });
      final session = await done.future;
      watch.cancel();
      try {
        await web.dispose().timeout(const Duration(seconds: 5));
      } catch (_) {}
      web = null;
      if (cancelled()) throw const CaptureException('Đã huỷ');
      await store.join(session, output);
      // Cancelled while the parts were being joined.
      if (cancelled()) {
        await File(output).delete();
        throw const CaptureException('Đã huỷ');
      }
      AppLogger.log(
        '[Tải xuống] Đã ghi phim từ trang ${Uri.tryParse(page)?.host ?? ''}',
      );
      return subtitles.values.toList();
    } finally {
      watch?.cancel();
      try {
        await web?.dispose().timeout(const Duration(seconds: 5));
      } catch (_) {}
      await store.drop();
      mine.complete();
    }
  }

  /// Runs in every frame before the page's own scripts. ES5: the WebView of
  /// Android 6 is Chromium 44.
  static const script = r'''
(function(){
  if (window.__yhCap) return; window.__yhCap = true;
  var MS = window.MediaSource || window.ManagedMediaSource, SB = window.SourceBuffer || window.ManagedSourceBuffer;
  var isTop = window === window.top, toB64 = window.btoa.bind(window), name = Math.random().toString(36).slice(2, 8);
  var PIECE = 786432, HIGH = 33554432;
  // Some WebViews only answer the main frame: others pass their parts up.
  var direct = null, waiting = {}, asked = 0;
  function bridge(m){
    return new Promise(function(ok, no){
      (function ask(n){
        try { window.flutter_inappwebview.callHandler('yhCap', m).then(ok, no); }
        catch (e) { if (n < 40) setTimeout(function(){ ask(n + 1); }, 250); else no(e); }
      })(0);
    });
  }
  function up(m){
    return new Promise(function(ok){
      var id = name + (++asked);
      waiting[id] = ok;
      window.top.postMessage({ yh: 'cap', id: id, m: m }, '*');
    });
  }
  function late(p, ms){ return new Promise(function(ok, no){ setTimeout(no, ms); p.then(ok, no); }); }
  function send(m){
    if (isTop || direct === true) return bridge(m);
    if (direct === false) return up(m);
    return late(bridge({ kind: 'hello' }), 3000).then(function(r){ direct = r === 'ok'; }, function(){ direct = false; }).then(function(){ return send(m); });
  }
  window.addEventListener('message', function(e){
    var d = e.data;
    if (!d || typeof d !== 'object') return;
    if (d.yh === 'cap' && isTop && e.source) {
      bridge(d.m).then(function(r){ e.source.postMessage({ yh: 'capAck', id: d.id, r: r }, '*'); }, function(){});
      e.stopImmediatePropagation();
    } else if (d.yh === 'capAck' && waiting[d.id]) {
      waiting[d.id](d.r); delete waiting[d.id];
      e.stopImmediatePropagation();
    }
  });

  var queue = [], queued = 0, busy = false, over = false;
  function push(m, bytes){ if (over) return; queue.push([m, bytes]); queued += bytes ? bytes.length : 0; pump(); }
  function pump(){
    if (busy || over || !queue.length) return;
    busy = true;
    var q = queue.shift(), m = q[0], b = q[1];
    if (b) {
      var s = '';
      for (var i = 0; i < b.length; i += 24576) s += toB64(String.fromCharCode.apply(null, b.subarray(i, i + 24576)));
      m.b = s;
    }
    send(m).then(function(r){
      queued -= b ? b.length : 0; busy = false;
      if (r === 'stop') { over = true; queue = []; queued = 0; }
      pump();
    }, function(){ over = true; queue = []; });
  }
  function drm(){ push({ kind: 'drm' }); }
  if (window.HTMLMediaElement && HTMLMediaElement.prototype.setMediaKeys) {
    var keys = HTMLMediaElement.prototype.setMediaKeys;
    HTMLMediaElement.prototype.setMediaKeys = function(k){ if (k) drm(); return keys.apply(this, arguments); };
  }
  document.addEventListener('encrypted', drm, true);
  if (!MS || !SB) return;

  var films = [];
  function filmOf(ms){
    for (var i = 0; i < films.length; i++) if (films[i].ms === ms) return films[i];
    var f = { ms: ms, id: name + '_' + films.length, urls: [], tracks: [], stuck: 0, gap: -1, done: false };
    films.push(f); return f;
  }
  // A Proxy still looks like the original to the page.
  function wrap(obj, key, make){
    var o = obj[key];
    if (typeof o !== 'function') return;
    obj[key] = window.Proxy && window.Reflect
      ? new Proxy(o, { apply: function(f, self, args){ return make(function(){ return Reflect.apply(f, self, args); }, self, args); } })
      : function(){ var self = this, args = arguments; return make(function(){ return o.apply(self, args); }, self, args); };
  }
  wrap(MS.prototype, 'addSourceBuffer', function(call, ms, a){
    var sb = call(), f = filmOf(ms);
    var t = { sb: sb, n: f.tracks.length, mime: '' + a[0], cov: [], fresh: false, got: 0 };
    f.tracks.push(t); sb.__yhTrack = t; t.film = f;
    sb.addEventListener('updateend', function(){ cover(t); });
    return sb;
  });
  wrap(SB.prototype, 'appendBuffer', function(call, sb, a){
    var t = sb.__yhTrack, d = a[0], copy = null, off = 0;
    if (t && d && !over) {
      off = sb.timestampOffset || 0;
      copy = new Uint8Array(d instanceof ArrayBuffer ? new Uint8Array(d) : new Uint8Array(d.buffer, d.byteOffset, d.byteLength));
    }
    var r = call(); // throws when the buffer is full: the page tries again
    if (copy && copy.length) {
      t.got += copy.length;
      for (var i = 0; i < copy.length; i += PIECE) {
        push({ kind: 'data', s: t.film.id, t: t.n, mime: t.mime, off: off, fresh: t.fresh }, copy.subarray(i, i + PIECE));
        t.fresh = false;
      }
    }
    return r;
  });
  wrap(SB.prototype, 'abort', function(call, sb){ var r = call(); if (sb.__yhTrack) sb.__yhTrack.fresh = true; return r; });
  wrap(SB.prototype, 'changeType', function(call, sb){ var r = call(); if (sb.__yhTrack) sb.__yhTrack.fresh = true; return r; });
  wrap(URL, 'createObjectURL', function(call, self, a){ var u = call(); if (a[0] instanceof MS) filmOf(a[0]).urls.push(u); return u; });

  // What has arrived, also when the browser has dropped it again since.
  function add(cov, from, to){
    var out = [];
    for (var i = 0; i < cov.length; i++) {
      if (cov[i][1] < from - 0.3 || cov[i][0] > to + 0.3) out.push(cov[i]);
      else { from = Math.min(from, cov[i][0]); to = Math.max(to, cov[i][1]); }
    }
    out.push([from, to]);
    return out.sort(function(x, y){ return x[0] - y[0]; });
  }
  function cover(t){
    try { var b = t.sb.buffered; for (var i = 0; i < b.length; i++) t.cov = add(t.cov, b.start(i), b.end(i)); } catch (e) {}
  }
  function videos(root, out){
    [].push.apply(out, [].slice.call(root.querySelectorAll('video')));
    [].forEach.call(root.querySelectorAll('*'), function(e){ if (e.shadowRoot) videos(e.shadowRoot, out); });
    return out;
  }
  function videoOf(f){
    var all = videos(document, []);
    for (var i = 0; i < all.length; i++) {
      if (all[i].srcObject === f.ms || f.urls.indexOf(all[i].currentSrc) >= 0 || f.urls.indexOf(all[i].src) >= 0) return all[i];
    }
    return null;
  }
  function within(b, x){ for (var i = 0; i < b.length; i++) if (b.start(i) <= x && x < b.end(i)) return true; return false; }
  function drive(f){
    if (f.done) return;
    var used = f.tracks.filter(function(t){ return t.got > 0 && /^(video|audio)\//.test(t.mime); });
    var v = videoOf(f), d = f.ms.duration;
    // The site's player took itself down, or cannot get over a missing part.
    if (v) { f.seen = f.seen || d >= 60; f.lost = 0; }
    else if (f.seen && ++f.lost === 20) push({ kind: 'broken', s: f.id, at: Math.max(0, f.gap) });
    if (!used.length || !v || !(d >= 60)) return;
    if (d === Infinity) { push({ kind: 'live', s: f.id }); f.done = true; return; }
    var gap = d, next = null;
    used.forEach(function(t){
      var c = t.cov.length && t.cov[0][0] <= 1 ? t.cov[0][1] : 0;
      if (c < gap) { gap = c; next = null; for (var i = 0; i < t.cov.length; i++) if (t.cov[i][0] > c + 0.01) { next = [t, t.cov[i][0]]; break; } }
    });
    push({ kind: 'state', s: f.id, at: gap, of: d });
    if (gap >= d - 1) { f.done = true; push({ kind: 'done', s: f.id, tracks: used.map(function(t){ return t.n; }) }); return; }
    if (queued > HIGH) { f.stuck = 0; return; } // the disk is slower than the net
    if (v.paused) { v.muted = true; var p = v.play(); if (p && p.catch) p.catch(function(){}); }
    if (gap - f.gap > 0.05 || gap < f.gap) { f.gap = gap; f.stuck = 0; } else f.stuck++;
    if (f.stuck && f.stuck % 20 === 0) {
      // A hole in the film itself: nothing ever fills it.
      if (f.stuck >= 60 && next && next[1] - gap < 3) { next[0].cov = add(next[0].cov, gap, next[1]); return; }
      v.currentTime = Math.max(0, gap + (f.stuck % 40 ? 0.05 : -2));
      return;
    }
    if (f.stuck === 50 && next && next[1] - gap >= 3) push({ kind: 'broken', s: f.id, at: gap });
    if (v.seeking) return;
    var to = Math.max(0, gap - 0.7);
    if (v.currentTime > gap + 1) v.currentTime = Math.max(0, gap - 0.1);
    else if (v.currentTime < to - 1 && within(v.buffered, to)) v.currentTime = to;
  }
  setInterval(function(){ if (!over) films.forEach(function(f){ try { drive(f); } catch (e) {} }); }, 500);
})();
''';
}

class CaptureException implements Exception {
  final String message;
  const CaptureException(this.message);
  @override
  String toString() => message;
}

class _Track {
  final File file;
  final RandomAccessFile out;
  final String mime;
  final pieces = <CapturePiece>[];
  int length = 0;
  _Track(this.file, this.out, this.mime);
}

/// Keeps what the page hands over, one file for each track.
@visibleForTesting
class CaptureStore {
  CaptureStore(this.dir);

  final String dir;
  void Function(String session)? onDone;
  void Function(Object error)? onError;
  void Function(double done)? onProgress;

  final _tracks = <String, _Track>{};
  final _used = <String, List<int>>{};
  final _at = <String, double>{};
  bool _over = false;

  /// When the film last got longer.
  DateTime? lastGrowth;

  /// Where the page itself has nothing to play, in seconds. Forgotten as soon
  /// as the film goes on.
  double? brokenAt;
  Future<void> _writing = Future.value();

  Future<void> open() async {
    final d = Directory(dir);
    if (await d.exists()) await d.delete(recursive: true);
    await d.create(recursive: true);
  }

  static final _session = RegExp(r'^[a-z0-9]{1,8}_\d{1,3}$');

  /// The page waits for the answer before it sends more.
  Future<String> onMessage(Object? message) {
    final done = _writing.then((_) => _take(message));
    _writing = done.then((_) {}, onError: (_) {});
    return done;
  }

  Future<String> _take(Object? message) async {
    if (_over || message is! Map) return 'stop';
    try {
      final session = '${message['s'] ?? ''}';
      if (message['kind'] == 'hello') return 'ok';
      if (message['kind'] == 'drm') {
        _stop(const ProtectedFilmException());
        return 'stop';
      }
      if (!_session.hasMatch(session)) return 'ok';
      switch (message['kind']) {
        case 'live':
          _stop(CaptureException(tr('Phim trực tiếp, không tải được')));
          return 'stop';
        case 'data':
          final n = (message['t'] as num).toInt();
          final key = '$session.$n';
          var t = _tracks[key];
          if (t == null) {
            if (_tracks.length >= 40 || n < 0 || n > 9) return 'ok';
            final file = File(path.join(dir, '$key.bin'));
            t = _tracks[key] = _Track(
              file,
              await file.open(mode: FileMode.write),
              '${message['mime'] ?? ''}'.toLowerCase(),
            );
          }
          final bytes = base64Decode('${message['b'] ?? ''}');
          t.pieces.add(
            CapturePiece(
              t.length,
              offset: (message['off'] as num?)?.toDouble() ?? 0,
              fresh: message['fresh'] == true,
            ),
          );
          await t.out.writeFrom(bytes);
          t.length += bytes.length;
        case 'state':
          final at = (message['at'] as num).toDouble();
          final of = (message['of'] as num).toDouble();
          if (at > (_at[session] ?? 0)) {
            _at[session] = at;
            lastGrowth = DateTime.now();
            brokenAt = null;
            if (of > 0) onProgress?.call((at / of).clamp(0, 1));
          }
        case 'broken':
          brokenAt = (message['at'] as num).toDouble();
        case 'done':
          _used[session] = [
            for (final n in message['tracks'] as List) (n as num).toInt(),
          ];
          _over = true;
          onDone?.call(session);
          return 'stop';
      }
      return 'ok';
    } catch (e) {
      _stop(e);
      return 'stop';
    }
  }

  void _stop(Object error) {
    _over = true;
    onError?.call(error);
  }

  Future<void> _close() async {
    _over = true;
    await _writing;
    for (final t in _tracks.values) {
      try {
        await t.out.close();
      } catch (_) {}
    }
  }

  Future<void> join(String session, String output) async {
    await _close();
    final tracks = [
      for (final n in _used[session] ?? const <int>[]) ?_tracks['$session.$n'],
    ]..sort((a, b) => a.mime.startsWith('video') ? -1 : 1);
    final inputs = [for (final t in tracks) (t.file.path, t.pieces)];
    final ok = await Isolate.run(() => joinCapture(inputs, output));
    if (!ok) {
      throw CaptureException(
        tr('Trang web này dùng kiểu phim ứng dụng chưa ghép được'),
      );
    }
  }

  Future<void> drop() async {
    await _close();
    try {
      final d = Directory(dir);
      if (await d.exists()) await d.delete(recursive: true);
    } catch (_) {}
  }
}

/// Puts every track in order and joins them into [output].
Future<bool> joinCapture(
  List<(String, List<CapturePiece>)> tracks,
  String output,
) async {
  final ready = <String>[];
  for (final (file, pieces) in tracks) {
    final sorted = '$file.mp4';
    if (await arrangeCapture(file, pieces, sorted) <= 0) return false;
    ready.add(sorted);
    await File(file).delete();
  }
  final part = '$output.part';
  var ok = false;
  try {
    if (ready.isEmpty || !await joinFragmentedMp4(ready, part)) return false;
    await File(part).rename(output);
    return ok = true;
  } finally {
    // It stands beside the episode, not in the folder that is cleared.
    if (!ok && await File(part).exists()) await File(part).delete();
  }
}
