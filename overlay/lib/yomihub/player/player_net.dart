import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:media_kit/media_kit.dart';
import 'package:mangayomi/yomihub/player/mpv_async.dart';
import 'package:mangayomi/utils/log/logger.dart';
import 'package:mangayomi/yomihub/i18n/yomi_tr.dart';
import 'package:mangayomi/yomihub/vpn/vpn_state.dart';
import 'package:mangayomi/services/http/m_client.dart' show cfPort;
import 'package:mangayomi/yomihub/net/doh_fallback.dart';
import 'package:mangayomi/yomihub/net/http2_proxy.dart';

/// YomiHub 0.5.3 (logs 3: "Shorts FapReel (18+): lỗi phát video: Failed to
/// open https://cdncontent.imctransfer.com/…?token=…").
///
/// Tor, Mihon Proxy (Xray) and the custom proxy route an extension's HTTP
/// requests through a local HTTP proxy, but libmpv connected to the video
/// directly. A CDN token issued to the proxy's exit IP (or a CDN host the
/// network blocks) then failed only in the player. The player now uses the
/// same route as the extension that produced the stream.
class YomiPlayerNet {
  /// 0.7.2 (việc tồn 0.7.1): video trực tiếp (MP4/WebM… không phải HLS) trên
  /// tên miền bị DNS nhà mạng chặn – mpv/ffmpeg chỉ dùng DNS hệ thống nên
  /// "Failed to resolve hostname". Khi DNS hệ thống không phân giải được mà
  /// DoH được, phát qua `127.0.0.1/yh_seg` (tải bằng IP DoH, chuyển tiếp
  /// Range/Content-Range nên tua vẫn được). HLS đã đi qua `/yh_hls` từ 0.7.1.
  static Future<String> viaDohIfBlocked(
    String url,
    Map<String, String>? headers,
  ) async {
    if (cfPort == 0) return url;
    final uri = Uri.tryParse(url.trim());
    if (uri == null || !(uri.scheme == 'http' || uri.scheme == 'https')) {
      return url;
    }
    final host = uri.host;
    if (host.isEmpty || YomiVpnState.isLoopbackHost(host)) return url;
    if (uri.path.toLowerCase().endsWith('.m3u8')) return url;
    List<String>? ips;
    try {
      ips = await YomiDohFallback.ipsIfBlocked(host);
    } catch (_) {
      ips = null;
    }
    if (ips == null || ips.isEmpty) return url;
    final enc = base64Url.encode(utf8.encode(jsonEncode(headers ?? const {})));
    AppLogger.logOnce(
      'doh-direct:$host',
      '[Mạng] DNS của nhà mạng không phân giải được $host – phát video trực tiếp qua DNS-over-HTTPS (${ips.first})',
      logLevel: LogLevel.info,
    );
    return 'http://127.0.0.1:$cfPort/yh_seg?u=${Uri.encodeComponent(url)}&h=$enc';
  }

  static ({Uri uri, Map<String, String>? headers})? _unwrapLocalProxy(
    String url,
    Map<String, String>? headers,
  ) {
    final start = Uri.tryParse(url.trim());
    if (start == null || !(start.scheme == 'http' || start.scheme == 'https')) {
      return null;
    }
    if (YomiVpnState.isLoopbackHost(start.host) &&
        (start.path == '/yh_hls' ||
            start.path == '/yh_seg' ||
            start.path == '/yh_chunk' ||
            start.path == '/yh_h2')) {
      final inner = Uri.tryParse(start.queryParameters['u'] ?? '');
      if (inner == null || !(inner.scheme == 'http' || inner.scheme == 'https')) {
        return null;
      }
      Map<String, String>? merged = headers;
      final enc = start.queryParameters['h'];
      if (enc != null && enc.isNotEmpty) {
        try {
          final m = jsonDecode(utf8.decode(base64Url.decode(base64Url.normalize(enc))));
          if (m is Map) {
            merged = {
              ...?headers,
              for (final e in m.entries) '${e.key}': '${e.value}',
            };
          }
        } catch (_) {}
      }
      return (uri: inner, headers: merged);
    }
    return null;
  }

  /// The remote address behind a loopback bridge URL (`/yh_hls`, `/yh_h2`…),
  /// or [url] itself.
  static Uri originOf(String url) =>
      _unwrapLocalProxy(url, null)?.uri ?? Uri.parse(url.trim());

  /// Resolves a remote stream URL through `/yh_h2` when HTTP/2 is required
  /// (including when previously wrapped by `/yh_hls` or `/yh_seg`),
  /// otherwise falling back to [viaDohIfBlocked].
  static Future<String> resolveNetworkStreamUrl(
    String url,
    Map<String, String>? headers,
  ) async {
    final unwrapped = _unwrapLocalProxy(url, headers);
    if (unwrapped != null) {
      final innerUrl = unwrapped.uri.toString();
      if (YomiHttp2Proxy.needs(innerUrl)) {
        return YomiHttp2Proxy.wrap(innerUrl, unwrapped.headers);
      }
      return url;
    }
    if (YomiHttp2Proxy.needs(url)) {
      return YomiHttp2Proxy.wrap(url, headers);
    }
    return viaDohIfBlocked(url, headers);
  }

  static Future<int?> _probeHttp1Status(
    Uri uri,
    Map<String, String>? headers, {
    required Duration timeout,
  }) async {
    final client = HttpClient()..connectionTimeout = timeout;
    if (YomiHttp2Proxy.isInsecureCertAllowed(uri.host)) {
      client.badCertificateCallback =
          (_, host, __) => YomiHttp2Proxy.isInsecureCertAllowed(host);
    }
    try {
      final req = await client.getUrl(uri).timeout(timeout);
      headers?.forEach((k, v) {
        if (k.toLowerCase() != 'host') {
          try {
            req.headers.set(k, v);
          } catch (_) {}
        }
      });
      req.headers.set(HttpHeaders.rangeHeader, 'bytes=0-0');
      final res = await req.close().timeout(timeout);
      final code = res.statusCode;
      unawaited(res.drain<void>().catchError((_) {}));
      return code;
    } catch (_) {
      return null;
    } finally {
      client.close(force: true);
    }
  }

  static Future<bool> _probeSupportsHttp2(
    Uri uri,
    Map<String, String>? headers, {
    required Duration timeout,
  }) async {
    try {
      final port = uri.hasPort ? uri.port : 443;
      final socket = await SecureSocket.connect(
        uri.host,
        port,
        supportedProtocols: const ['h2', 'http/1.1'],
        timeout: timeout,
        onBadCertificate: YomiHttp2Proxy.isInsecureCertAllowed(uri.host)
            ? (_) => true
            : null,
      );
      final alpn = socket.selectedProtocol;
      socket.destroy();
      if (alpn != 'h2') return false;
      final h2Status = await YomiHttp2Proxy.probeStatus(
        uri,
        headers: headers,
        timeout: timeout,
      );
      // 0.7.3 (rà mã r2/R3): null = lỗi TLS/hết giờ khi thăm dò → KHÔNG coi là hỗ trợ HTTP/2.
      return h2Status != null && h2Status < 400;
    } catch (_) {
      return false;
    }
  }

  /// Checks whether [url] returns HTTP 403 over HTTP/1.1 while supporting
  /// HTTP/2 (`h2`). When true, marks the host via [YomiHttp2Proxy.markNeedsHttp2].
  static Future<bool> checkNeedsHttp2On403(
    String url, {
    Map<String, String>? headers,
    Duration timeout = const Duration(seconds: 6),
    Future<int?> Function(Uri uri, Map<String, String>? headers)? http1Probe,
    Future<bool> Function(Uri uri, Map<String, String>? headers)? h2Probe,
  }) async {
    final unwrapped = _unwrapLocalProxy(url, headers);
    final uri = unwrapped?.uri ?? Uri.tryParse(url.trim());
    final effectiveHeaders = unwrapped?.headers ?? headers;
    if (uri == null || uri.scheme != 'https' || uri.host.isEmpty) {
      return false;
    }
    if (YomiVpnState.isLoopbackHost(uri.host)) return false;
    if (YomiHttp2Proxy.isHttp2Host(uri.host)) return false;

    final status = http1Probe != null
        ? await http1Probe(uri, effectiveHeaders)
        : await _probeHttp1Status(uri, effectiveHeaders, timeout: timeout);
    if (status != 403) return false;

    final supportsH2 = h2Probe != null
        ? await h2Probe(uri, effectiveHeaders)
        : await _probeSupportsHttp2(uri, effectiveHeaders, timeout: timeout);
    if (!supportsH2) return false;

    YomiHttp2Proxy.markNeedsHttp2(uri.host);
    return true;
  }

  YomiPlayerNet._();

  /// The mpv `http-proxy` value for [sourceId]: an http:// proxy, or '' for
  /// a direct connection (mpv/ffmpeg cannot use SOCKS proxies).
  static String proxyFor(int? sourceId) {
    final p = YomiVpnState.proxyFor(sourceId);
    if (p == null || p.isEmpty) return '';
    final u = Uri.tryParse(p);
    if (u == null || u.scheme != 'http' || u.host.isEmpty) return '';
    return p;
  }

  /// Progressive files (mp4, webm…) only. Note 9 test (06/11/2026): an HLS
  /// stream (HotPhim) through Tor's HTTP tunnel port never started in mpv,
  /// so playlists keep the direct route they always used.
  static bool isProgressive(String url) {
    final path = (Uri.tryParse(url)?.path ?? '').toLowerCase();
    return RegExp(r'\.(mp4|m4v|webm|mkv|mov)$').hasMatch(path);
  }

  /// 0.5.8: HLS stream hosts blocked by ISPs (Pornhub, phncdn, FikFap, FapReel)
  /// that must route through the source's proxy even for .m3u8 playlists.
  static bool needsProxyForHls(String url) {
    final host = (Uri.tryParse(url)?.host ?? '').toLowerCase();
    return host.contains('pornhub') ||
        host.contains('phncdn') ||
        host.contains('fikfap') ||
        host.contains('imctransfer');
  }

  /// Applies [proxyFor] to [player] before `open()` and returns true when a
  /// proxy was set; local files and streaming playlists use a direct
  /// connection unless the host is ISP-blocked (Pornhub HLS). Never throws.
  static Future<bool> apply(Player player, int? sourceId, {String? url}) async {
    var proxy = '';
    // 0.5.7: a clip served by the app itself (loopback chunk / HLS proxy,
    // torrent server) is never sent to Tor / the kill switch.
    final local = url != null && YomiVpnState.isLoopbackHost(Uri.tryParse(url)?.host ?? '');
    if (!local && (url == null || (url.startsWith('http') && (isProgressive(url) || needsProxyForHls(url))))) {
      proxy = proxyFor(sourceId);
    }
    try {
      final native = player.platform;
      if (native is NativePlayer) {
        await native.setAsync('http-proxy', proxy);
      }
    } catch (e) {
      AppLogger.logOnce('mpv-proxy:$e', '[Trình phát] Không đặt được proxy cho trình phát: $e',
          logLevel: LogLevel.warning);
      return false;
    }
    return proxy.isNotEmpty;
  }

  /// Back to a direct connection (used to retry a clip that failed through
  /// the proxy).
  static Future<void> clear(Player player) async {
    try {
      final native = player.platform;
      if (native is NativePlayer) await native.setAsync('http-proxy', '');
    } catch (_) {}
  }

  static int _tempUriSeq = 0;

  static final RegExp _ffurlNetworkRegex = RegExp(
    r'ffurl_read\s+returned\s+0xffffff[0-9a-f]+|ffurl_connect|ffurl_open|'
    r'0xffffff9[29]|connection\s+timed\s*out|connection\s+reset|'
    r'failed\s+to\s+open\s+https?://|failed\s+to\s+resolve\s+hostname|'
    r'no\s+address\s+associated',
    caseSensitive: false,
  );

  /// True when [raw] is an inline RFC-2397 `data:` URI (for example
  /// `data:application/x-mpegURL;base64,...`) that libmpv/ffmpeg cannot open
  /// directly and may misinterpret as a relative local file path.
  static bool isDataUri(String raw) =>
      raw.trimLeft().toLowerCase().startsWith('data:');

  /// Materializes `data:` URIs (such as base64-encoded HLS playlists) into a
  /// temporary local file so libmpv opens it cleanly on Android and Windows.
  /// Returns `(resource, isLocal, tempFilePath)`. Non-data URIs pass through.
  static Future<({String resource, bool isLocal, String? tempFilePath})>
  resolvePlayableSource(
    String rawResource, {
    required bool isLocal,
    Directory? tempDir,
  }) async {
    final trimmed = rawResource.trim();
    if (isLocal || !isDataUri(trimmed)) {
      return (resource: rawResource, isLocal: isLocal, tempFilePath: null);
    }
    final comma = trimmed.indexOf(',');
    if (comma <= 5) {
      return (resource: rawResource, isLocal: isLocal, tempFilePath: null);
    }
    final meta = trimmed.substring(5, comma).toLowerCase();
    final payload = trimmed.substring(comma + 1);
    final isBase64 = meta.split(';').any((part) => part.trim() == 'base64');

    final List<int> bytes;
    try {
      if (isBase64) {
        // 0.7.4 (Issue #3 mục 4): hỗ trợ base64 thiếu dấu đệm '=' và base64url
        // ('-'/'_') đồng bộ với M3u8Downloader.decodeDataUriBytes.
        final normalized = payload
            .replaceAll(RegExp(r'\s+'), '')
            .replaceAll('-', '+')
            .replaceAll('_', '/');
        bytes = base64Decode(base64.normalize(normalized));
      } else {
        bytes = utf8.encode(Uri.decodeComponent(payload));
      }
    } catch (_) {
      return (resource: rawResource, isLocal: isLocal, tempFilePath: null);
    }
    if (bytes.isEmpty) {
      return (resource: rawResource, isLocal: isLocal, tempFilePath: null);
    }

    var ext = '.bin';
    if (meta.contains('mpegurl') || meta.contains('m3u8')) {
      ext = '.m3u8';
    } else if (meta.contains('mp4')) {
      ext = '.mp4';
    } else if (meta.contains('webm')) {
      ext = '.webm';
    } else {
      final head = utf8.decode(
        bytes.length > 32 ? bytes.sublist(0, 32) : bytes,
        allowMalformed: true,
      );
      if (head.contains('#EXTM3U')) {
        ext = '.m3u8';
      }
    }

    final dir = tempDir ?? Directory.systemTemp;
    await dir.create(recursive: true);
    _tempUriSeq++;
    final sep = Platform.pathSeparator;
    final outPath =
        '${dir.path}${dir.path.endsWith(sep) ? '' : sep}'
        'yomihub_stream_${DateTime.now().microsecondsSinceEpoch}_$_tempUriSeq$ext';
    await File(outPath).writeAsBytes(bytes, flush: true);
    return (resource: outPath, isLocal: true, tempFilePath: outPath);
  }

  /// True for transient player stream/socket errors such as
  /// `ffurl_read returned 0xffffff92` / `0xffffff99`.
  static bool isPlayerNetworkError(String message) =>
      _ffurlNetworkRegex.hasMatch(message);

  /// User-facing troubleshooting hint when [message] indicates a stream network failure.
  static String? playerNetworkHint(String message) =>
      isPlayerNetworkError(message)
      ? 'lỗi mạng hoặc luồng phát bị ngắt – hãy thử đổi máy chủ phát hoặc bật VPN/Tor'
      : null;

  /// 0.7.1 (log Windows 13/12 10:52 "Failed to open https://pl.vlogphim.net/
  /// file/…"): mpv chỉ báo "Failed to open", không nói vì sao. Kiểm thử từ
  /// máy chủ dựng: playlist trả 200 nhưng mọi đoạn video trên
  /// cdn*.nonprofitimgs.asia bị Cloudflare chặn 403. Hàm này tải lại
  /// playlist (+ biến thể đầu) và vài byte của đoạn đầu với cùng header để
  /// nói rõ lỗi ở đâu. Trả `null` khi không xác định được. Không ném.
  static Future<String?> diagnoseStreamFailure(
    String url, {
    Map<String, String>? headers,
    Duration timeout = const Duration(seconds: 8),
    HttpClient Function()? clientFactory,
  }) async {
    var start = Uri.tryParse(url.trim());
    if (start == null || !(start.scheme == 'http' || start.scheme == 'https')) {
      return null;
    }
    // 0.7.1 (Note 9 13/12 13:05): URL là proxy nội bộ 127.0.0.1/yh_hls →
    // chẩn đoán máy chủ gốc (tham số u) với header gốc (tham số h).
    final unwrapped = _unwrapLocalProxy(url, headers);
    if (unwrapped != null) {
      start = unwrapped.uri;
      headers = unwrapped.headers;
    } else if (YomiVpnState.isLoopbackHost(start.host) &&
        (start.path == '/yh_hls' ||
            start.path == '/yh_seg' ||
            start.path == '/yh_h2')) {
      return null;
    }
    // DNS trước: nhà mạng chặn tên miền là nguyên nhân hay gặp nhất ở VN.
    try {
      await InternetAddress.lookup(start.host).timeout(timeout);
    } catch (_) {
      if (InternetAddress.tryParse(start.host) == null) {
        return tr(
          'không phân giải được tên miền {host} (DNS nhà mạng chặn hoặc tên miền đã chết)',
          {'host': start.host},
        );
      }
    }
    final client = (clientFactory ?? HttpClient.new)()
      ..connectionTimeout = timeout;
    Future<({int status, String type, List<int> body})?> get(
      Uri u, {
      bool range = false,
    }) async {
      try {
        final req = await client.getUrl(u).timeout(timeout);
        headers?.forEach((k, v) {
          try {
            req.headers.set(k, v);
          } catch (_) {}
        });
        if (range) req.headers.set(HttpHeaders.rangeHeader, 'bytes=0-1023');
        final res = await req.close().timeout(timeout);
        final body = <int>[];
        await for (final chunk in res.timeout(timeout)) {
          body.addAll(chunk);
          if (body.length > 262144) break;
        }
        return (
          status: res.statusCode,
          type: res.headers.contentType?.mimeType ?? '',
          body: body,
        );
      } catch (_) {
        return null;
      }
    }

    String? firstUri(String text) {
      for (final raw in const LineSplitter().convert(text)) {
        final l = raw.trim();
        if (l.isNotEmpty && !l.startsWith('#')) return l;
      }
      return null;
    }

    try {
      var cur = start;
      var r = await get(cur);
      if (r == null) {
        return tr('không kết nối được máy chủ phát {host}', {'host': cur.host});
      }
      if (r.status >= 400) {
        return tr('máy chủ phát {host} trả lỗi HTTP {code}', {
          'host': cur.host,
          'code': r.status,
        });
      }
      var text = utf8.decode(r.body, allowMalformed: true);
      if (!text.trimLeft().startsWith('#EXTM3U')) {
        if (r.type.contains('html')) {
          return tr(
            'máy chủ phát {host} trả về trang web thay vì video (liên kết hết hạn hoặc bị chặn)',
            {'host': cur.host},
          );
        }
        return null;
      }
      // Danh sách chính → biến thể đầu tiên.
      if (text.contains('#EXT-X-STREAM-INF')) {
        final v = firstUri(text);
        if (v == null) return null;
        cur = cur.resolve(v);
        r = await get(cur);
        if (r == null) {
          return tr('không kết nối được máy chủ phát {host}', {'host': cur.host});
        }
        if (r.status >= 400) {
          return tr('máy chủ phát {host} trả lỗi HTTP {code}', {
            'host': cur.host,
            'code': r.status,
          });
        }
        text = utf8.decode(r.body, allowMalformed: true);
      }
      final segRaw = firstUri(text);
      if (segRaw == null) return null;
      final seg = cur.resolve(segRaw);
      final s = await get(seg, range: true);
      if (s == null) {
        return tr(
          'không kết nối được máy chủ chứa đoạn video {host} (mạng hoặc nhà mạng chặn)',
          {'host': seg.host},
        );
      }
      if (s.status >= 400) {
        return tr(
          'máy chủ chứa đoạn video {host} chặn tải (HTTP {code}) – nguồn đã hết hạn hoặc chặn liên kết',
          {'host': seg.host, 'code': s.status},
        );
      }
      if (s.type.contains('html')) {
        return tr(
          'máy chủ chứa đoạn video {host} trả về trang web thay vì video (liên kết hết hạn hoặc bị chặn)',
          {'host': seg.host},
        );
      }
      return null;
    } finally {
      client.close(force: true);
    }
  }
}
