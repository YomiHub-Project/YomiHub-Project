import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:math';

import 'package:mangayomi/services/http/m_client.dart';
import 'package:mangayomi/utils/log/logger.dart';
import 'package:mangayomi/yomihub/browser/adblock.dart';
import 'package:mangayomi/yomihub/net/doh_fallback.dart';
import 'package:mangayomi/yomihub/net/http2_proxy.dart';
import 'package:mangayomi/yomihub/player/player_net.dart';
import 'package:mangayomi/yomihub/prefs/yomi_prefs.dart';
import 'package:mangayomi/yomihub/vpn/vpn_state.dart';

/// YomiHub: local range-chunking proxy.
///
/// Some CDNs (YouTube's googlevideo.com) refuse open-ended requests
/// ("Range: bytes=0-" or none at all) and only serve bounded ranges, which is
/// what mpv/ffmpeg sends. The player is pointed at this loopback endpoint and
/// the proxy fetches the file in bounded chunks, streaming them back as one
/// continuous response, the same trick NewPipe and yt-dlp use.
class YomiChunkProxy {
  static const _chunk = 2 * 1024 * 1024;
  static Duration requestTimeout = const Duration(seconds: 20);
  static final HttpClient _client = HttpClient()
    ..connectionTimeout = const Duration(seconds: 20)
    ..idleTimeout = const Duration(seconds: 30);

  static void _abortQuietly(HttpClientRequest? req) {
    if (req == null) return;
    try {
      req.abort();
    } catch (_) {}
  }

  /// How often a CDN refused part of a file after it had started. The player
  /// compares it with the value at open: mpv only sees the file end early.
  /// Kept per video: a request of the previous one may still be refused.
  static final _refusals = <String, int>{};

  static String _videoKey(Uri u) => u.queryParameters['id'] ?? u.host;

  /// [url] as given to the player, through the bridge or not.
  static int refusalsOf(String url) {
    var u = Uri.tryParse(url);
    if (u == null) return 0;
    if (u.path == '/yh_chunk') u = Uri.tryParse(u.queryParameters['u'] ?? '');
    return u == null ? 0 : _refusals[_videoKey(u)] ?? 0;
  }

  static bool needs(String url) =>
      url.contains('.googlevideo.com/videoplayback') && !url.contains('/manifest/');

  static String wrap(
    String url,
    Map<String, dynamic>? headers, {
    bool forceHttp2 = false,
  }) {
    // 0.7.4 (Issue #3 mục 7): host yêu cầu HTTP/2 (streamc.xyz hoặc http2: true
    // từ tiện ích) PHẢI đi qua /yh_h2 trước khi YomiHlsAdFilter bọc thành /yh_hls
    // (dùng HttpClient HTTP/1.1 → 403).
    if (forceHttp2) {
      YomiHttp2Proxy.markNeedsHttp2(url);
      if (cfPort != 0) {
        return YomiHttp2Proxy.wrap(url, headers, port: cfPort, force: true);
      }
      return url;
    }
    if (YomiHttp2Proxy.needs(url, port: cfPort)) {
      return YomiHttp2Proxy.wrap(url, headers, port: cfPort);
    }
    if (YomiHlsAdFilter.needs(url)) return YomiHlsAdFilter.wrap(url, headers);
    if (cfPort == 0 || !needs(url)) return url;
    final ua = (headers?['User-Agent'] ?? headers?['user-agent'] ?? '').toString();
    return 'http://127.0.0.1:$cfPort/yh_chunk?u=${Uri.encodeComponent(url)}'
        '${ua.isNotEmpty ? '&ua=${Uri.encodeComponent(ua)}' : ''}';
  }

  /// Rewrites a video map coming from an extension (url, originalUrl and the
  /// external audio tracks).
  static Map<String, dynamic> wrapVideoJson(Map<String, dynamic> v) {
    final h = (v['headers'] is Map) ? Map<String, dynamic>.from(v['headers']) : null;
    final rawHttp2 = v['http2'];
    final forceHttp2 = rawHttp2 == true ||
        rawHttp2 == 1 ||
        '$rawHttp2'.trim().toLowerCase() == 'true';
    final out = Map<String, dynamic>.from(v);
    if (out['url'] is String) {
      out['url'] = wrap(out['url'], h, forceHttp2: forceHttp2);
    }
    if (out['originalUrl'] is String) {
      out['originalUrl'] = wrap(out['originalUrl'], h, forceHttp2: forceHttp2);
    }
    if (out['audios'] is List) {
      out['audios'] = [
        for (final a in out['audios'])
          if (a is Map)
            (Map<String, dynamic>.from(a)
              ..update(
                'file',
                (f) => f is String ? wrap(f, h, forceHttp2: forceHttp2) : f,
                ifAbsent: () => null,
              ))
          else
            a,
      ];
    }
    return out;
  }

  static Future<int?> _totalSize(Uri u, String ua) async {
    final clen = int.tryParse(u.queryParameters['clen'] ?? '');
    if (clen != null && clen > 0) return clen;
    HttpClientRequest? req;
    final timer = Timer(requestTimeout, () => _abortQuietly(req));
    try {
      final r = await _client.getUrl(u).timeout(requestTimeout);
      req = r;
      if (ua.isNotEmpty) r.headers.set(HttpHeaders.userAgentHeader, ua);
      r.headers.set(HttpHeaders.rangeHeader, 'bytes=0-0');
      final res = await r.close().timeout(requestTimeout);
      await res.drain<void>().timeout(requestTimeout);
      final cr = res.headers.value(HttpHeaders.contentRangeHeader) ?? '';
      return int.tryParse(cr.split('/').last);
    } catch (_) {
      _abortQuietly(req);
      return null;
    } finally {
      timer.cancel();
    }
  }

  static Future<void> handle(HttpRequest request) async {
    final response = request.response;
    try {
      final target = Uri.parse(request.uri.queryParameters['u'] ?? '');
      final ua = request.uri.queryParameters['ua'] ?? '';
      final total = await _totalSize(target, ua);
      if (total == null) {
        response.statusCode = HttpStatus.badGateway;
        await response.close();
        return;
      }
      var start = 0;
      var end = total - 1;
      final range = request.headers.value(HttpHeaders.rangeHeader);
      final m = range == null ? null : RegExp(r'bytes=(\d*)-(\d*)').firstMatch(range);
      if (m != null) {
        if (m.group(1)!.isNotEmpty) start = int.parse(m.group(1)!);
        if (m.group(2)!.isNotEmpty) end = int.parse(m.group(2)!).clamp(0, total - 1);
        if (m.group(1)!.isEmpty && m.group(2)!.isNotEmpty) {
          // suffix range: last N bytes
          start = total - int.parse(m.group(2)!);
          end = total - 1;
        }
      }
      if (start >= total || start > end) {
        response.statusCode = HttpStatus.requestedRangeNotSatisfiable;
        response.headers.set(HttpHeaders.contentRangeHeader, 'bytes */$total');
        await response.close();
        return;
      }
      final mime = target.queryParameters['mime'] ?? 'application/octet-stream';
      response.statusCode = m != null ? HttpStatus.partialContent : HttpStatus.ok;
      response.headers
        ..set(HttpHeaders.contentTypeHeader, mime)
        ..set(HttpHeaders.acceptRangesHeader, 'bytes')
        ..contentLength = end - start + 1;
      if (m != null) {
        response.headers.set(HttpHeaders.contentRangeHeader, 'bytes $start-$end/$total');
      }
      if (request.method == 'HEAD') {
        await response.close();
        return;
      }
      var pos = start;
      while (pos <= end) {
        final to = (pos + _chunk - 1) > end ? end : pos + _chunk - 1;
        var ok = false;
        int? refused;
        for (var attempt = 0; attempt < 3 && !ok; attempt++) {
          HttpClientRequest? req;
          final headerTimer = Timer(requestTimeout, () => _abortQuietly(req));
          try {
            final r = await _client.getUrl(target).timeout(requestTimeout);
            req = r;
            if (ua.isNotEmpty) r.headers.set(HttpHeaders.userAgentHeader, ua);
            r.headers.set(HttpHeaders.rangeHeader, 'bytes=$pos-$to');
            final res = await r.close().timeout(requestTimeout);
            headerTimer.cancel();
            if (res.statusCode != 206 && res.statusCode != 200) {
              refused = res.statusCode;
              await res.drain<void>().timeout(requestTimeout);
              if (YomiHlsAdFilter.isNoRetryStatus(refused)) break;
              continue;
            }
            // Counted as it goes: a retry continues after the bytes already
            // sent instead of repeating them.
            await response.addStream(
              res.map((part) {
                pos += part.length;
                return part;
              }),
            );
            ok = pos > to;
          } on TimeoutException {
            _abortQuietly(req);
          } on RedirectException {
            _abortQuietly(req);
            break;
          } on HttpException {
            _abortQuietly(req);
            // client went away or upstream hiccup
          } on SocketException {
            _abortQuietly(req);
            return;
          } finally {
            headerTimer.cancel();
          }
        }
        if (!ok) {
          if (refused != null) {
            _refusals.update(_videoKey(target), (n) => n + 1, ifAbsent: () => 1);
            AppLogger.logOnce(
              'chunk-refused:${target.host}:$refused',
              '[Trình phát] Máy chủ ${target.host} ngừng gửi video giữa chừng (HTTP $refused, sau ${pos ~/ 1024} KB)',
              logLevel: LogLevel.warning,
            );
          }
          break;
        }
      }
      await response.close();
    } catch (_) {
      try {
        await response.close();
      } catch (_) {}
    }
  }
}

/// YomiHub 0.1.8: AdBlock for video streams.
///
/// Vietnamese film sites (phimapi/kkphim, ophim, HotPhim…) splice their own
/// ads into the HLS playlist, between #EXT-X-DISCONTINUITY tags, so the
/// browser-style AdBlock never sees them. The player gets the playlist
/// through this loopback endpoint, which drops those blocks: segments that
/// come from another host / folder than the film itself, or whose path says
/// "ad". Segment and key URIs are made absolute so they still go straight to
/// the CDN (with the extension's headers, as before).
class YomiHlsAdFilter {
  /// AdBlock on + "Lọc quảng cáo trong video" (default on).
  static bool get enabled =>
      YomiAdBlock.enabled && YomiPrefs.get<bool>('hlsAdFilter', true);
  static final HttpClient _client = HttpClient()
    ..connectionTimeout = const Duration(seconds: 20)
    ..idleTimeout = const Duration(seconds: 30)
    ..findProxy = (uri) {
      final active = YomiVpnState.activeProxy();
      if (active != null && active.isNotEmpty) {
        final u = Uri.tryParse(active);
        if (u != null && u.host.isNotEmpty && u.port > 0) {
          return 'PROXY ${u.host}:${u.port}';
        }
      }
      return 'DIRECT';
    };

  static final _adWord = RegExp(
    r'adjump|/ads?/|[/_-]ads?[_-]|quangcao|qc_|advert|/promo/|doubleclick',
    caseSensitive: false,
  );

  static bool needs(String url) {
    // 0.7.1: luôn qua proxy nội bộ (kể cả khi tắt lọc quảng cáo) để bắt được
    // tên miền bị nhà mạng chặn DNS; tắt lọc + DNS tốt → proxy chuyển 302
    // về máy chủ gốc như trước.
    if (cfPort == 0) return false;
    final u = url.toLowerCase();
    if (!u.startsWith('http') ||
        !u.contains('.m3u8') ||
        u.contains('googlevideo.com')) {
      return false;
    }
    if (YomiVpnState.isLoopbackHost(Uri.tryParse(url.trim())?.host ?? '')) {
      return false;
    }
    // 0.7.4 (Issue #3 mục 7): không bọc HLS của host HTTP/2 vào /yh_hls (HTTP/1.1).
    final uri = Uri.tryParse(url);
    if (uri != null && YomiHttp2Proxy.isHttp2Host(uri.host)) {
      return false;
    }
    return true;
  }

  static String wrap(String url, Map<String, dynamic>? headers) {
    if (!needs(url)) return url;
    final h = <String, String>{};
    headers?.forEach((k, v) => h[k] = '$v');
    final enc = base64Url.encode(utf8.encode(jsonEncode(h)));
    return 'http://127.0.0.1:$cfPort/yh_hls?u=${Uri.encodeComponent(url)}&h=$enc';
  }

  static Map<String, String> _headers(String? enc) {
    if (enc == null || enc.isEmpty) return {};
    try {
      return Map<String, String>.from(
        jsonDecode(utf8.decode(base64Url.decode(base64Url.normalize(enc)))) as Map,
      );
    } catch (_) {
      return {};
    }
  }

  /// Maximum HLS playlist size accepted by the bridge (4 MiB).
  static const int maxPlaylistBytes = 4 * 1024 * 1024;

  /// Chỉ cho kiểm thử: ghi đè thời gian chờ tải playlist.
  static Duration? playlistTimeoutForTest;

  /// HTTP statuses representing permanent/policy refusals that must not be
  /// retried by the proxy.
  static bool isNoRetryStatus(int? status) =>
      status == 401 ||
      status == 403 ||
      status == 404 ||
      status == 410 ||
      status == 451;

  static void _abortQuietly(HttpClientRequest? req) {
    if (req == null) return;
    try {
      req.abort();
    } catch (_) {}
  }

  static Future<HttpClient> _clientFor(Uri u) async =>
      (await YomiDohFallback.ipsIfBlocked(u.host)) != null
      ? YomiDohFallback.client
      : _client;

  static Future<({String? body, int? status, bool tooLarge})> _fetchWithStatus(
    Uri u,
    Map<String, String> h, {
    Duration timeout = const Duration(seconds: 25),
  }) async {
    final watch = Stopwatch()..start();
    Duration remaining() {
      final left = timeout - watch.elapsed;
      return left > Duration.zero ? left : Duration.zero;
    }

    HttpClientRequest? req;
    var timedOut = false;
    final timer = Timer(timeout, () {
      timedOut = true;
      _abortQuietly(req);
    });
    try {
      final client = await _clientFor(u).timeout(remaining());
      if (timedOut) {
        throw TimeoutException('Playlist request timed out', timeout);
      }
      final r = await client.getUrl(u).timeout(remaining());
      req = r;
      if (timedOut) {
        _abortQuietly(r);
        throw TimeoutException('Playlist request timed out', timeout);
      }
      h.forEach((k, v) {
        if (k.toLowerCase() != 'host') r.headers.set(k, v);
      });
      final res = await r.close().timeout(remaining());
      if (res.statusCode >= 400) {
        if (res.contentLength > maxPlaylistBytes) {
          _abortQuietly(r);
        } else {
          await res.drain<void>().timeout(remaining());
        }
        return (body: null, status: res.statusCode, tooLarge: false);
      }
      if (res.contentLength > maxPlaylistBytes) {
        _abortQuietly(r);
        return (
          body: null,
          status: HttpStatus.requestEntityTooLarge,
          tooLarge: true,
        );
      }
      final bytes = <int>[];
      await for (final chunk in res.timeout(remaining())) {
        bytes.addAll(chunk);
        if (bytes.length > maxPlaylistBytes) {
          _abortQuietly(r);
          return (
            body: null,
            status: HttpStatus.requestEntityTooLarge,
            tooLarge: true,
          );
        }
      }
      return (
        body: utf8.decode(bytes, allowMalformed: true),
        status: res.statusCode,
        tooLarge: false,
      );
    } on TimeoutException {
      _abortQuietly(req);
      rethrow;
    } catch (_) {
      _abortQuietly(req);
      if (timedOut) {
        throw TimeoutException('Playlist request timed out', timeout);
      }
      rethrow;
    } finally {
      timer.cancel();
    }
  }

  /// 0.7.4: a host whose name the ISP blocks is only reachable from here, so a
  /// refused or broken first answer is asked for again before giving up (a
  /// film through Tor needed 40 s because the player was sent to the host).
  static Future<({String? body, int? status, bool tooLarge})> _fetchPlaylist(
    Uri u,
    Map<String, String> h, {
    required bool retry,
  }) async {
    final spent = Stopwatch()..start();
    for (var attempt = 1; ; attempt++) {
      final last =
          !retry || attempt == 3 || spent.elapsed > const Duration(seconds: 12);
      final timeout =
          playlistTimeoutForTest ??
          Duration(seconds: max(5, 25 - spent.elapsed.inSeconds));
      try {
        final r = await _fetchWithStatus(u, h, timeout: timeout);
        if (last || r.body != null || r.tooLarge || isNoRetryStatus(r.status)) {
          return r;
        }
      } catch (e) {
        if (e is RedirectException || e is TimeoutException) rethrow;
        // 0.7.5: the server had closed the kept connection. A new one works at
        // once; without it the film took 17 s to start (Windows, 28/12).
        final dropped =
            e is HttpException &&
            attempt == 1 &&
            spent.elapsed < const Duration(seconds: 5);
        // A host that let the first request time out has used up the wait.
        if (!dropped &&
            (last || spent.elapsed > const Duration(seconds: 12))) {
          rethrow;
        }
      }
      await Future<void>.delayed(Duration(milliseconds: 500 * attempt));
    }
  }

  /// Ends a playlist request that gave no playlist. The player may go to the
  /// origin itself, except when only this bridge can resolve the name.
  static Future<void> _toOrigin(
    HttpResponse response,
    Uri target, {
    required bool dnsBlocked,
    required bool reachable,
    required String enc,
  }) async {
    if (dnsBlocked && !reachable) {
      response.statusCode = HttpStatus.badGateway;
    } else {
      response.statusCode = HttpStatus.found;
      response.headers.set(
        HttpHeaders.locationHeader,
        dnsBlocked
            ? 'http://127.0.0.1:$cfPort/yh_seg?u=${Uri.encodeComponent(target.toString())}&h=$enc'
            : target.toString(),
      );
    }
    await response.close();
  }

  static String _sig(Uri seg) {
    final dir = seg.path.contains('/')
        ? seg.path.substring(0, seg.path.lastIndexOf('/'))
        : '';
    return '${seg.host}|${dir.replaceAll(RegExp(r'\d+'), '#')}';
  }

  /// Removes spliced-in ad blocks from a media playlist. Public for tests.
  static String filterPlaylist(String body, Uri base, {String Function(Uri)? proxify, bool dropAds = true}) {
    final lines = const LineSplitter().convert(body);
    if (lines.any((l) => l.startsWith('#EXT-X-STREAM-INF'))) {
      // master playlist: send the variants through the filter too
      final out = <String>[];
      var nextIsVariant = false;
      for (final l in lines) {
        if (l.startsWith('#EXT-X-STREAM-INF')) {
          nextIsVariant = true;
          out.add(l);
        } else if (nextIsVariant && l.isNotEmpty && !l.startsWith('#')) {
          final abs = base.resolve(l.trim());
          out.add(proxify != null ? proxify(abs) : abs.toString());
          nextIsVariant = false;
        } else {
          out.add(_absUriAttr(l, base));
        }
      }
      return out.join('\n');
    }
    // media playlist: blocks between discontinuities
    final header = <String>[];
    final blocks = <List<String>>[[]];
    final blockSegs = <List<Uri>>[[]];
    final blockDur = <double>[0];
    var pending = <String>[];
    var inSegs = false;
    double dur = 0;
    for (final raw in lines) {
      final l = raw.trimRight();
      if (l.isEmpty) continue;
      if (l.startsWith('#EXTINF')) {
        inSegs = true;
        dur = double.tryParse(l.substring(8).split(',').first.trim()) ?? 0;
        pending.add(l);
      } else if (l.startsWith('#EXT-X-DISCONTINUITY') && !l.startsWith('#EXT-X-DISCONTINUITY-SEQUENCE')) {
        if (blocks.last.isNotEmpty) {
          blocks.add([]);
          blockSegs.add([]);
          blockDur.add(0);
        }
        inSegs = true;
      } else if (l.startsWith('#')) {
        if (!inSegs && pending.isEmpty && !l.startsWith('#EXT-X-KEY') && !l.startsWith('#EXT-X-MAP')) {
          header.add(l);
        } else {
          pending.add(_absUriAttr(l, base));
        }
      } else {
        final abs = base.resolve(l.trim());
        blocks.last.addAll(pending);
        blocks.last.add(abs.toString());
        blockSegs.last.add(abs);
        blockDur[blockDur.length - 1] += dur;
        pending = [];
        dur = 0;
      }
    }
    final tail = pending; // e.g. #EXT-X-ENDLIST
    var keep = List<bool>.filled(blocks.length, true);
    if (blocks.length > 1 && dropAds) {
      final total = blockDur.fold<double>(0, (a, b) => a + b);
      final bySig = <String, double>{};
      for (var i = 0; i < blocks.length; i++) {
        for (final s in blockSegs[i]) {
          bySig[_sig(s)] = (bySig[_sig(s)] ?? 0) + blockDur[i] / (blockSegs[i].isEmpty ? 1 : blockSegs[i].length);
        }
      }
      final main = bySig.entries.isEmpty
          ? ''
          : (bySig.entries.toList()..sort((a, b) => b.value.compareTo(a.value))).first.key;
      for (var i = 0; i < blocks.length; i++) {
        final segs = blockSegs[i];
        if (segs.isEmpty) continue;
        final adWord = segs.every((s) => _adWord.hasMatch(s.toString()));
        // A folder inside the film's own (KKPhim "convertv9/") is the film
        // itself, encoded again with a line of text over it: cutting it lost
        // 23-27 seconds of the story.
        final foreign = segs.every(
          (s) => _sig(s) != main && !_sig(s).startsWith('$main/'),
        );
        final short = blockDur[i] <= 120 && blockDur[i] < total * 0.25;
        if (adWord || (foreign && short)) keep[i] = false;
      }
      if (!keep.contains(true)) keep = List<bool>.filled(blocks.length, true);
    }
    final out = <String>[...header];
    var first = true;
    for (var i = 0; i < blocks.length; i++) {
      if (!keep[i] || blocks[i].isEmpty) continue;
      if (!first) out.add('#EXT-X-DISCONTINUITY');
      out.addAll(blocks[i]);
      first = false;
    }
    out.addAll(tail);
    return out.join('\n');
  }

  /// 0.7.1: đoạn video / khoá / map nằm trên tên miền bị chặn DNS → đi qua
  /// `/yh_seg` (tải bằng IP DoH). Đoạn trên tên miền tốt vẫn đi thẳng.
  static Future<String> proxifyBlockedSegments(String text, String enc) async {
    final lines = const LineSplitter().convert(text);
    final hosts = <String>{};
    final uriAttr = RegExp(r'URI="(https?://[^"]+)"');
    for (final l in lines) {
      if (l.startsWith('http') && !l.startsWith('http://127.0.0.1')) {
        final host = Uri.tryParse(l.trim())?.host;
        if (host != null && host.isNotEmpty) hosts.add(host);
      } else if (l.startsWith('#') && l.contains('URI="')) {
        for (final m in uriAttr.allMatches(l)) {
          final host = Uri.tryParse(m.group(1)!)?.host;
          if (host != null && host.isNotEmpty) hosts.add(host);
        }
      }
    }
    final blocked = <String>{};
    await Future.wait(
      hosts.map((host) async {
        if ((await YomiDohFallback.ipsIfBlocked(host)) != null) {
          blocked.add(host);
        }
      }),
    );
    if (blocked.isEmpty) return text;
    String seg(String url) =>
        'http://127.0.0.1:$cfPort/yh_seg?u=${Uri.encodeComponent(url)}&h=$enc';
    final out = <String>[];
    for (final l in lines) {
      if (l.startsWith('http') && !l.startsWith('http://127.0.0.1')) {
        final host = Uri.tryParse(l.trim())?.host ?? '';
        out.add(blocked.contains(host) ? seg(l.trim()) : l);
      } else if (l.startsWith('#') && l.contains('URI="')) {
        out.add(l.replaceAllMapped(uriAttr, (m) {
          final host = Uri.tryParse(m.group(1)!)?.host ?? '';
          return blocked.contains(host) ? 'URI="${seg(m.group(1)!)}"' : m.group(0)!;
        }));
      } else {
        out.add(l);
      }
    }
    return out.join('\n');
  }

  static const _playlistTag = '#EXTM3U';

  /// Skips a UTF-8 BOM, as [utf8] does when decoding.
  static bool _startsWithPlaylistTag(List<int> head) {
    final at = head.length > 2 && head[0] == 0xEF && head[1] == 0xBB ? 3 : 0;
    if (head.length < at + _playlistTag.length) return false;
    for (var i = 0; i < _playlistTag.length; i++) {
      if (head[at + i] != _playlistTag.codeUnitAt(i)) return false;
    }
    return true;
  }

  /// `/yh_seg?u=…&h=…`: tải một đoạn/khoá qua IP DoH, chuyển tiếp Range.
  static Future<void> handleSegment(HttpRequest request) async {
    final response = request.response;
    HttpClientRequest? req;
    Timer? headerTimer;
    try {
      final target = Uri.tryParse(request.uri.queryParameters['u'] ?? '');
      if (target == null ||
          !(target.scheme == 'http' || target.scheme == 'https') ||
          target.host.isEmpty) {
        response.statusCode = HttpStatus.badRequest;
        await response.close();
        return;
      }
      final h = _headers(request.uri.queryParameters['h']);
      headerTimer = Timer(
        const Duration(seconds: 30),
        () => _abortQuietly(req),
      );
      final r = await (await _clientFor(target))
          .getUrl(target)
          .timeout(const Duration(seconds: 30));
      req = r;
      h.forEach((k, v) {
        if (k.toLowerCase() != 'host') r.headers.set(k, v);
      });
      final range = request.headers.value(HttpHeaders.rangeHeader);
      if (range != null) r.headers.set(HttpHeaders.rangeHeader, range);
      final res = await r.close().timeout(const Duration(seconds: 30));
      headerTimer.cancel();
      // 0.7.7 (log 25/12 02:12, pl.vlogphim.net/file/…): a playlist whose
      // address does not end in .m3u8 reached the player untouched, so its
      // "/m3u8/…" lines had no host ("No protocol handler found to open URL").
      final body = StreamIterator<List<int>>(res);
      final head = <int>[];
      final fromStart = range == null || range.trim() == 'bytes=0-';
      var more = true;
      while (fromStart &&
          res.statusCode < 300 &&
          head.length < _playlistTag.length + 3 &&
          (more = await body.moveNext())) {
        head.addAll(body.current);
      }
      if (_startsWithPlaylistTag(head)) {
        while (head.length <= maxPlaylistBytes &&
            (more = await body.moveNext())) {
          head.addAll(body.current);
        }
        if (more) {
          _abortQuietly(r);
          response.statusCode = HttpStatus.requestEntityTooLarge;
          await response.close();
          return;
        }
        final enc = request.uri.queryParameters['h'] ?? '';
        final text = await proxifyBlockedSegments(
          filterPlaylist(
            utf8.decode(head, allowMalformed: true),
            target,
            dropAds: enabled,
            proxify: (u) =>
                'http://127.0.0.1:$cfPort/yh_hls?u=${Uri.encodeComponent(u.toString())}&h=$enc',
          ),
          enc,
        );
        final bytes = utf8.encode(text);
        response.headers.set(
          HttpHeaders.contentTypeHeader,
          'application/vnd.apple.mpegurl',
        );
        response.contentLength = bytes.length;
        response.add(bytes);
        await response.close();
        return;
      }
      response.statusCode = res.statusCode;
      for (final name in const [
        HttpHeaders.contentTypeHeader,
        HttpHeaders.contentRangeHeader,
        HttpHeaders.acceptRangesHeader,
      ]) {
        final v = res.headers.value(name);
        if (v != null) response.headers.set(name, v);
      }
      if (res.contentLength >= 0) response.contentLength = res.contentLength;
      Stream<List<int>> rest() async* {
        if (head.isNotEmpty) yield head;
        while (more && await body.moveNext()) {
          yield body.current;
        }
      }

      await response.addStream(rest());
      await response.close();
    } catch (e) {
      _abortQuietly(req);
      AppLogger.logOnce(
        'hls-seg:${request.uri.queryParameters['u']?.split('/').take(3).join('/')}',
        '[Trình phát] Proxy DNS không tải được đoạn video (${e.runtimeType})',
        logLevel: LogLevel.warning,
      );
      try {
        response.statusCode = HttpStatus.badGateway;
        await response.close();
      } catch (_) {}
    } finally {
      headerTimer?.cancel();
    }
  }

  static String _absUriAttr(String l, Uri base) {
    if (!l.startsWith('#') || !l.contains('URI="')) return l;
    return l.replaceAllMapped(RegExp(r'URI="([^"]+)"'),
        (m) => 'URI="${base.resolve(m.group(1)!)}"');
  }

  static Future<void> handle(HttpRequest request) async {
    final response = request.response;
    Uri? target;
    var dnsBlocked = false;
    try {
      target = Uri.tryParse(request.uri.queryParameters['u'] ?? '');
      if (target == null ||
          !(target.scheme == 'http' || target.scheme == 'https') ||
          target.host.isEmpty) {
        response.statusCode = HttpStatus.badRequest;
        await response.close();
        return;
      }
      if (YomiHttp2Proxy.isHttp2Host(target.host)) {
        return await YomiHttp2Proxy.handle(request);
      }
      final enc = request.uri.queryParameters['h'];
      final h = _headers(enc);
      dnsBlocked =
          (await YomiDohFallback.ipsIfBlocked(target.host)) != null;
      if (!enabled && !dnsBlocked) {
        // Tắt lọc quảng cáo, DNS tốt: để trình phát đi thẳng như trước.
        response.statusCode = HttpStatus.found;
        response.headers.set(HttpHeaders.locationHeader, target.toString());
        await response.close();
        return;
      }
      // 0.6.4 (logs 13, 20/11 21:45 "Failed to open http://127.0.0.1:…/yh_hls"):
      // the playlist fetch could hang or fail (proxy/Tor/CDN reset) and the
      // 502 made mpv give up on a server that plays fine directly. Bound the
      // fetch and fall back to the origin on any failure (catch below).
      final fetched =
          await _fetchPlaylist(target, h, retry: dnsBlocked);
      if (fetched.status == 403 && target.scheme == 'https') {
        final needsH2 = await YomiPlayerNet.checkNeedsHttp2On403(
          target.toString(),
          headers: h,
          http1Probe: (_, __) async => 403,
        );
        if (needsH2) {
          return await YomiHttp2Proxy.handle(request);
        }
      }
      if (fetched.tooLarge) {
        AppLogger.logOnce(
          'hls-too-large:${target.host}',
          '[Trình phát] Máy chủ ${target.host} trả playlist quá lớn (> ${maxPlaylistBytes ~/ (1024 * 1024)} MB) – từ chối đọc',
          logLevel: LogLevel.warning,
        );
        response.statusCode = HttpStatus.requestEntityTooLarge;
        await response.close();
        return;
      }
      final body = fetched.body;
      if (body == null || !body.trimLeft().startsWith('#EXTM3U')) {
        // not a playlist (or refused): let the player go to the origin
        AppLogger.logOnce(
          'hls-no-playlist:${target.host}:${fetched.status}',
          '[Trình phát] Máy chủ ${target.host} không trả về playlist (HTTP ${fetched.status}${body == null ? '' : ', ${body.length} ký tự'})',
          logLevel: LogLevel.warning,
        );
        return await _toOrigin(
          response,
          target,
          dnsBlocked: dnsBlocked,
          reachable: body != null,
          enc: enc ?? '',
        );
      }
      var text = filterPlaylist(
        body,
        target,
        dropAds: enabled,
        proxify: (u) =>
            'http://127.0.0.1:$cfPort/yh_hls?u=${Uri.encodeComponent(u.toString())}&h=${enc ?? ''}',
      );
      text = await proxifyBlockedSegments(text, enc ?? '');
      response.statusCode = HttpStatus.ok;
      response.headers.set(HttpHeaders.contentTypeHeader, 'application/vnd.apple.mpegurl');
      // 0.4.9: a sized (non-chunked) reply, so mpv/ffmpeg treat the playlist
      // as a normal seekable resource.
      final bytes = utf8.encode(text);
      response.contentLength = bytes.length;
      response.add(bytes);
      await response.close();
    } catch (e) {
      final origin = target;
      // 0.6.5 (REVIEW_CODE_064 #3): once per host – variant/live playlists
      // would otherwise repeat the line.
      AppLogger.logOnce('hls-fallback:${origin?.host ?? ''}',
          '[Trình phát] Bộ lọc quảng cáo HLS không đọc được playlist (${e.runtimeType}) – ${dnsBlocked ? 'không tới được' : 'phát thẳng từ'} máy chủ gốc ${origin?.host ?? ''}',
          logLevel: LogLevel.warning);
      try {
        if (origin != null && origin.hasScheme && origin.host.isNotEmpty) {
          await _toOrigin(
            response,
            origin,
            dnsBlocked: dnsBlocked,
            reachable: false,
            enc: '',
          );
        } else {
          response.statusCode = HttpStatus.badGateway;
          await response.close();
        }
      } catch (_) {}
    }
  }
}
