import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:flutter/foundation.dart' show visibleForTesting;
import 'package:http/http.dart' as http;
import 'package:mangayomi/services/http/rhttp/rhttp.dart' as rh;
import 'package:mangayomi/services/http/rhttp/src/model/settings.dart' as rhs show TimeoutSettings;
import 'package:mangayomi/utils/log/logger.dart';
import 'package:mangayomi/yomihub/vpn/vpn_state.dart';

/// 0.7.2 (Issue #3 #7): Local HTTP/1.1 -> HTTP/2 loopback bridge (`/yh_h2`)
/// for video streams hosted on HTTP/2-only CDNs (such as `streamc.xyz`)
/// where `libmpv`/`ffmpeg` and `dart:io` `HttpClient` receive HTTP 403 over
/// HTTP/1.1.
///
/// Production upstream requests go through `RhttpCompatibleClient` (Rust
/// `reqwest` + `rustls`, which negotiates ALPN `h2` + `http/1.1` and supports
/// Tor/custom proxies). Tests can inject [testClientFactory].
class YomiHttp2Proxy {
  YomiHttp2Proxy._();

  /// Loopback server port bound by `webviewServer()` in `m_client.dart`.
  static int localPort = 0;

  /// Seed list of hosts known to reject HTTP/1.1 stream requests with HTTP 403.
  static const Set<String> builtInHttp2Hosts = {'streamc.xyz'};

  static final Set<String> _dynamicHosts = <String>{};
  static final Map<String, http.Client> _clients = <String, http.Client>{};

  @visibleForTesting
  static http.Client Function(String? proxyUrl)? testClientFactory;

  static void markHostRequired(String host) {
    final clean = host.trim().toLowerCase();
    if (clean.isNotEmpty) _dynamicHosts.add(clean);
  }

  static bool isHttp2Host(String host) {
    final h = host.trim().toLowerCase();
    if (h.isEmpty) return false;
    for (final known in builtInHttp2Hosts) {
      if (h == known || h.endsWith('.$known')) return true;
    }
    for (final dyn in _dynamicHosts) {
      if (h == dyn || h.endsWith('.$dyn')) return true;
    }
    return false;
  }

  /// True when [url] should be routed through the local `/yh_h2` bridge.
  static bool needs(String url, {int? port}) {
    final activePort = port ?? localPort;
    if (activePort == 0) return false;
    final uri = Uri.tryParse(url.trim());
    if (uri == null || !(uri.scheme == 'http' || uri.scheme == 'https')) {
      return false;
    }
    if (YomiVpnState.isLoopbackHost(uri.host)) return false;
    return isHttp2Host(uri.host);
  }

  /// Wraps [url] as `http://127.0.0.1:<port>/yh_h2?u=...&h=...` when [needs]
  /// is true (or when [force] is true).
  static String wrap(
    String url,
    Map<String, dynamic>? headers, {
    int? port,
    bool force = false,
  }) {
    final activePort = port ?? localPort;
    if (activePort == 0) return url;
    if (!force && !needs(url, port: activePort)) return url;
    final h = <String, String>{};
    headers?.forEach((k, v) {
      final key = k.trim();
      if (key.isNotEmpty && key.toLowerCase() != 'host') {
        h[key] = '$v';
      }
    });
    final enc = base64Url.encode(utf8.encode(jsonEncode(h)));
    return 'http://127.0.0.1:$activePort/yh_h2?u=${Uri.encodeComponent(url)}&h=$enc';
  }

  static Map<String, String> decodeHeaders(String? enc) {
    if (enc == null || enc.isEmpty) return const {};
    try {
      final decoded = jsonDecode(utf8.decode(base64Url.decode(enc)));
      if (decoded is! Map) return const {};
      return {
        for (final e in decoded.entries)
          if ('${e.key}'.trim().isNotEmpty) '${e.key}'.trim(): '${e.value}',
      };
    } catch (_) {
      return const {};
    }
  }

  static http.Client _upstreamClientFor(Uri target) {
    final rawProxy = YomiVpnState.proxyFor(null);
    final proxy = (rawProxy != null &&
            rawProxy.isNotEmpty &&
            !YomiVpnState.isLoopbackHost(target.host))
        ? rawProxy
        : null;
    if (testClientFactory != null) {
      return testClientFactory!(proxy);
    }
    final key = proxy ?? 'direct';
    final existing = _clients[key];
    if (existing is rh.RhttpCompatibleClient && existing.client.ref.isDisposed) {
      _clients.remove(key);
    }
    return _clients.putIfAbsent(key, () {
      final settings = rh.ClientSettings(
        throwOnStatusCode: false,
        proxySettings: proxy != null
            ? rh.StaticProxy(url: proxy, condition: rh.ProxyCondition.all)
            : null,
        timeoutSettings: const rhs.TimeoutSettings(
          connectTimeout: Duration(seconds: 15),
          keepAliveTimeout: Duration(seconds: 30),
        ),
        tlsSettings: const rh.TlsSettings(verifyCertificates: false),
      );
      return rh.RhttpCompatibleClient.createSync(settings: settings);
    });
  }

  static const Set<String> _hopByHop = {
    'host',
    'connection',
    'keep-alive',
    'proxy-connection',
    'transfer-encoding',
    'te',
    'trailer',
    'upgrade',
  };

  /// Rewrites relative/HTTP2-host URLs inside an `.m3u8` playlist so segments,
  /// variants, keys and init maps continue through `/yh_h2`.
  static String rewritePlaylist(
    String body,
    Uri base,
    String encHeaders, {
    required int port,
  }) {
    String proxify(Uri u) =>
        'http://127.0.0.1:$port/yh_h2?u=${Uri.encodeComponent(u.toString())}&h=$encHeaders';

    bool shouldWrap(Uri u) =>
        (u.scheme == 'http' || u.scheme == 'https') &&
        (u.host == base.host || isHttp2Host(u.host));

    final lines = const LineSplitter().convert(body);
    final out = <String>[];
    final uriAttr = RegExp(r'URI="([^"]+)"');

    for (final raw in lines) {
      final line = raw.trimRight();
      if (line.isEmpty) {
        out.add(line);
        continue;
      }
      if (line.startsWith('#')) {
        if (line.contains('URI="')) {
          out.add(
            line.replaceAllMapped(uriAttr, (m) {
              final abs = base.resolve(m.group(1)!);
              return shouldWrap(abs) ? 'URI="${proxify(abs)}"' : 'URI="$abs"';
            }),
          );
        } else {
          out.add(line);
        }
        continue;
      }
      final abs = base.resolve(line.trim());
      out.add(shouldWrap(abs) ? proxify(abs) : abs.toString());
    }
    return out.join('\n');
  }

  static Future<void> handle(HttpRequest request) async {
    final response = request.response;
    Uri? target;
    var responseStarted = false;
    try {
      final rawUrl = request.uri.queryParameters['u'] ?? '';
      target = Uri.tryParse(rawUrl);
      if (target == null ||
          !(target.scheme == 'http' || target.scheme == 'https') ||
          target.host.isEmpty) {
        response.statusCode = HttpStatus.badRequest;
        response.write('Invalid target URL');
        await response.close();
        return;
      }

      final enc = request.uri.queryParameters['h'] ?? '';
      final reqHeaders = decodeHeaders(enc);
      final method = request.method.toUpperCase() == 'HEAD' ? 'HEAD' : 'GET';
      final upstreamReq = http.Request(method, target)
        ..followRedirects = true
        ..maxRedirects = 8;

      reqHeaders.forEach((k, v) {
        if (!_hopByHop.contains(k.toLowerCase())) {
          upstreamReq.headers[k] = v;
        }
      });
      for (final name in const [
        HttpHeaders.rangeHeader,
        HttpHeaders.ifRangeHeader,
        HttpHeaders.userAgentHeader,
      ]) {
        final v = request.headers.value(name);
        if (v != null &&
            v.isNotEmpty &&
            !upstreamReq.headers.keys.any(
              (k) => k.toLowerCase() == name.toLowerCase(),
            )) {
          upstreamReq.headers[name] = v;
        }
      }

      final client = _upstreamClientFor(target);
      final upstreamRes = await client
          .send(upstreamReq)
          .timeout(const Duration(seconds: 30));

      response.statusCode = upstreamRes.statusCode;
      const forwardHeaders = {
        'content-type',
        'content-range',
        'accept-ranges',
        'cache-control',
        'etag',
        'last-modified',
      };
      upstreamRes.headers.forEach((k, v) {
        final lk = k.toLowerCase();
        if (forwardHeaders.contains(lk)) {
          response.headers.set(k, v);
        }
      });

      final effectiveBase = upstreamRes.request?.url ?? target;
      final ct = (upstreamRes.headers['content-type'] ?? '').toLowerCase();
      final looksPlaylist =
          effectiveBase.path.toLowerCase().endsWith('.m3u8') ||
          ct.contains('mpegurl');

      if (looksPlaylist && upstreamRes.statusCode < 400 && method != 'HEAD') {
        final rawBytes = await upstreamRes.stream.toBytes();
        final text = utf8.decode(rawBytes, allowMalformed: true);
        final activePort = localPort != 0 ? localPort : request.uri.port;
        final bodyText = text.trimLeft().startsWith('#EXTM3U')
            ? rewritePlaylist(text, effectiveBase, enc, port: activePort)
            : text;
        final encoded = utf8.encode(bodyText);
        response.contentLength = encoded.length;
        responseStarted = true;
        response.add(encoded);
        await response.close();
        return;
      }

      if (upstreamRes.contentLength != null && upstreamRes.contentLength! >= 0) {
        response.contentLength = upstreamRes.contentLength!;
      }
      responseStarted = true;
      await response.addStream(upstreamRes.stream);
      await response.close();
    } catch (e) {
      AppLogger.logOnce(
        'h2-proxy:${target?.host ?? ''}',
        '[Trình phát] Proxy HTTP/2 không tải được luồng ${target?.host ?? ''}: ${e.runtimeType}',
        logLevel: LogLevel.warning,
      );
      try {
        if (!responseStarted) {
          response.statusCode = HttpStatus.badGateway;
        }
        await response.close();
      } catch (_) {}
    }
  }

  @visibleForTesting
  static void resetForTest() {
    _dynamicHosts.clear();
    testClientFactory = null;
    localPort = 0;
    for (final c in _clients.values) {
      try {
        c.close();
      } catch (_) {}
    }
    _clients.clear();
  }
}
