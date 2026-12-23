import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:mangayomi/services/http/m_client.dart';
import 'package:mangayomi/utils/log/logger.dart';
import 'package:mangayomi/yomihub/net/chunk_proxy.dart';
import 'package:mangayomi/yomihub/net/doh_fallback.dart';
import 'package:mangayomi/yomihub/net/http2_proxy.dart';
import 'package:mangayomi/yomihub/player/player_net.dart';

void main() {
  setUp(() {
    AppLogger.resetForTest(verboseMode: true);
    AppLogger.testLogSink = (_, __) {};
    YomiHttp2Proxy.resetForTest();
    YomiDohFallback.resetForTest();
  });

  tearDown(() {
    YomiHttp2Proxy.resetForTest();
    YomiDohFallback.resetForTest();
    AppLogger.resetForTest();
  });

  group('0.7.4 HLS / HTTP2 unwrap & DoH parallel lookup', () {
    test('YomiChunkProxy.wrap prefers /yh_h2 over /yh_hls for HTTP/2 hosts', () {
      YomiHttp2Proxy.localPort = 45678;
      final oldPort = cfPort;
      cfPort = 45678;
      addTearDown(() => cfPort = oldPort);
      final wrapped = YomiChunkProxy.wrap(
        'https://streamc.xyz/v/123/master.m3u8',
        {'Referer': 'https://streamc.xyz/'},
      );
      final uri = Uri.parse(wrapped);
      expect(uri.host, '127.0.0.1');
      expect(uri.port, 45678);
      expect(uri.path, '/yh_h2');
      expect(uri.queryParameters['u'], 'https://streamc.xyz/v/123/master.m3u8');
    });

    test('resolveNetworkStreamUrl unwraps /yh_hls with unpadded base64url headers to /yh_h2', () async {
      YomiHttp2Proxy.localPort = 45678;
      final unpadded = base64Url
          .encode(utf8.encode(jsonEncode({'Referer': 'https://streamc.xyz/'})))
          .replaceAll('=', '');
      final wrappedHls =
          'http://127.0.0.1:45678/yh_hls?u=${Uri.encodeComponent('https://streamc.xyz/hls/master.m3u8')}&h=$unpadded';

      final resolved = await YomiPlayerNet.resolveNetworkStreamUrl(
        wrappedHls,
        {'User-Agent': 'YomiHub-Test'},
      );
      final uri = Uri.parse(resolved);
      expect(uri.path, '/yh_h2');
      expect(uri.queryParameters['u'], 'https://streamc.xyz/hls/master.m3u8');
      final h = YomiHttp2Proxy.decodeHeaders(uri.queryParameters['h']);
      expect(h['Referer'], 'https://streamc.xyz/');
      expect(h['User-Agent'], 'YomiHub-Test');
    });

    test('checkNeedsHttp2On403 unwraps /yh_hls URLs and probes the inner HTTPS host', () async {
      YomiHttp2Proxy.localPort = 45678;
      const inner = 'https://new-h2.example.org/stream/index.m3u8';
      final enc = base64Url.encode(utf8.encode(jsonEncode({'Referer': 'https://new-h2.example.org/'})));
      final wrappedHls = 'http://127.0.0.1:45678/yh_hls?u=${Uri.encodeComponent(inner)}&h=$enc';

      Uri? probedUri;
      Map<String, String>? probedHeaders;
      final marked = await YomiPlayerNet.checkNeedsHttp2On403(
        wrappedHls,
        http1Probe: (uri, headers) async {
          probedUri = uri;
          probedHeaders = headers;
          return 403;
        },
        h2Probe: (_, __) async => true,
      );

      expect(marked, isTrue);
      expect(probedUri.toString(), inner);
      expect(probedHeaders?['Referer'], 'https://new-h2.example.org/');
      expect(YomiHttp2Proxy.isHttp2Host('new-h2.example.org'), isTrue);
    });

    test('YomiHlsAdFilter.handle delegates HTTP/2 hosts directly to YomiHttp2Proxy.handle', () async {
      final server = await HttpServer.bind(InternetAddress.loopbackIPv4, 0);
      YomiHttp2Proxy.localPort = server.port;
      addTearDown(() => server.close(force: true));

      final sub = server.listen((req) {
        if (req.uri.path == '/yh_hls') {
          YomiHlsAdFilter.handle(req);
        } else {
          req.response
            ..statusCode = HttpStatus.notFound
            ..close();
        }
      });
      addTearDown(sub.cancel);

      YomiHttp2Proxy.testClientFactory = (_) => MockClient.streaming((req, _) async {
            final bytes = utf8.encode('#EXTM3U\n#EXTINF:4.0,\nseg0.ts\n');
            return http.StreamedResponse(
              Stream.value(bytes),
              200,
              contentLength: bytes.length,
              headers: {'content-type': 'application/vnd.apple.mpegurl'},
            );
          });

      final client = HttpClient();
      addTearDown(() => client.close(force: true));
      final req = await client.getUrl(
        Uri.parse('http://127.0.0.1:${server.port}/yh_hls?u=${Uri.encodeComponent('https://streamc.xyz/v/index.m3u8')}&h='),
      );
      req.followRedirects = false;
      final res = await req.close();
      expect(res.statusCode, 200);
      final body = await utf8.decodeStream(res);
      expect(body, contains('/yh_h2?u=https%3A%2F%2Fstreamc.xyz%2Fv%2Fseg0.ts'));
    });

    test('YomiHlsAdFilter.handle returns 400 on malformed target URL', () async {
      final server = await HttpServer.bind(InternetAddress.loopbackIPv4, 0);
      addTearDown(() => server.close(force: true));
      final sub = server.listen(YomiHlsAdFilter.handle);
      addTearDown(sub.cancel);

      final client = HttpClient();
      addTearDown(() => client.close(force: true));
      final req = await client.getUrl(Uri.parse('http://127.0.0.1:${server.port}/yh_hls?u=not-a-url'));
      final res = await req.close();
      expect(res.statusCode, HttpStatus.badRequest);
      await res.drain<void>();
    });

    test('proxifyBlockedSegments checks distinct hosts concurrently', () async {
      var active = 0;
      var maxActive = 0;
      final gate = Completer<void>();

      YomiDohFallback.systemLookup = (host) async {
        active++;
        if (active > maxActive) maxActive = active;
        if (active >= 3 && !gate.isCompleted) gate.complete();
        await gate.future.timeout(const Duration(seconds: 2));
        active--;
        return [InternetAddress('1.2.3.4')];
      };

      const playlist = '#EXTM3U\n'
          '#EXTINF:4.0,\n'
          'https://cdn1.example.test/seg1.ts\n'
          '#EXTINF:4.0,\n'
          'https://cdn2.example.test/seg2.ts\n'
          '#EXTINF:4.0,\n'
          'https://cdn3.example.test/seg3.ts\n';

      await YomiHlsAdFilter.proxifyBlockedSegments(playlist, '');
      expect(maxActive, greaterThanOrEqualTo(3));
    });

    test('YomiHlsAdFilter.needs rejects localhost and IPv6 loopback URLs', () {
      expect(YomiHlsAdFilter.needs('http://localhost:8080/live.m3u8'), isFalse);
      expect(YomiHlsAdFilter.needs('http://[::1]:8080/live.m3u8'), isFalse);
      expect(YomiHlsAdFilter.needs('http://127.0.0.1:8080/live.m3u8'), isFalse);
    });
  });
}
