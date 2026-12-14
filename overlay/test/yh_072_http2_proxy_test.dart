import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:mangayomi/utils/log/logger.dart';
import 'package:mangayomi/yomihub/net/http2_proxy.dart';

void main() {
  setUp(() {
    AppLogger.resetForTest(verboseMode: true);
    AppLogger.testLogSink = (_, __) {};
    YomiHttp2Proxy.resetForTest();
  });

  tearDown(() {
    YomiHttp2Proxy.resetForTest();
    AppLogger.resetForTest();
  });

  group('0.7.2 YomiHttp2Proxy (/yh_h2)', () {
    test('detects streamc.xyz and dynamic HTTP/2 hosts and wraps URL cleanly', () {
      YomiHttp2Proxy.localPort = 45678;
      expect(YomiHttp2Proxy.needs('https://streamc.xyz/v/123/master.m3u8'), isTrue);
      expect(YomiHttp2Proxy.needs('https://cdn1.streamc.xyz/seg01.ts'), isTrue);
      expect(YomiHttp2Proxy.needs('https://example.com/video.mp4'), isFalse);

      YomiHttp2Proxy.markHostRequired('h2only.example.org');
      expect(YomiHttp2Proxy.needs('https://h2only.example.org/play.mp4'), isTrue);

      final wrapped = YomiHttp2Proxy.wrap(
        'https://streamc.xyz/v/123/master.m3u8',
        {'Referer': 'https://streamc.xyz/', 'Host': 'bad-override.test'},
      );
      final parsed = Uri.parse(wrapped);
      expect(parsed.host, '127.0.0.1');
      expect(parsed.port, 45678);
      expect(parsed.path, '/yh_h2');
      expect(parsed.queryParameters['u'], 'https://streamc.xyz/v/123/master.m3u8');
      final decodedHeaders = YomiHttp2Proxy.decodeHeaders(parsed.queryParameters['h']);
      expect(decodedHeaders['Referer'], 'https://streamc.xyz/');
      expect(decodedHeaders.containsKey('Host'), isFalse);
    });

    test('forwards Range requests, headers, and rewrites HLS playlist URLs via local bridge', () async {
      final server = await HttpServer.bind(InternetAddress.loopbackIPv4, 0);
      YomiHttp2Proxy.localPort = server.port;
      addTearDown(() => server.close(force: true));

      final sub = server.listen((req) {
        if (req.uri.path == '/yh_h2') {
          YomiHttp2Proxy.handle(req);
        } else {
          req.response
            ..statusCode = HttpStatus.notFound
            ..close();
        }
      });
      addTearDown(sub.cancel);

      final seenRequests = <http.BaseRequest>[];
      YomiHttp2Proxy.testClientFactory = (_) => MockClient.streaming((req, _) async {
        seenRequests.add(req);
        if (req.url.path.endsWith('.m3u8')) {
          const m3u8 = '#EXTM3U\n'
              '#EXT-X-KEY:METHOD=AES-128,URI="enc.key"\n'
              '#EXTINF:4.0,\n'
              'seg_001.ts\n';
          final bytes = utf8.encode(m3u8);
          return http.StreamedResponse(
            Stream.value(bytes),
            200,
            contentLength: bytes.length,
            headers: {'content-type': 'application/vnd.apple.mpegurl'},
          );
        }
        // Range segment test (simulating 206 Partial Content from HTTP/2 CDN)
        final range = req.headers['range'] ?? req.headers['Range'];
        if (range == 'bytes=0-3') {
          final bytes = [1, 2, 3, 4];
          return http.StreamedResponse(
            Stream.value(bytes),
            206,
            contentLength: bytes.length,
            headers: {
              'content-type': 'video/mp2t',
              'content-range': 'bytes 0-3/100',
              'accept-ranges': 'bytes',
            },
          );
        }
        return http.StreamedResponse(Stream.value([]), 403);
      });

      final client = HttpClient();
      addTearDown(() => client.close(force: true));

      // 1. Playlist fetch through /yh_h2
      final playlistUrl = YomiHttp2Proxy.wrap(
        'https://streamc.xyz/hls/index.m3u8',
        {'Referer': 'https://player.example/'},
      );
      final req1 = await client.getUrl(Uri.parse(playlistUrl));
      final res1 = await req1.close();
      expect(res1.statusCode, 200);
      final body1 = await utf8.decodeStream(res1);
      expect(body1, contains('http://127.0.0.1:${server.port}/yh_h2?u=https%3A%2F%2Fstreamc.xyz%2Fhls%2Fenc.key'));
      expect(body1, contains('http://127.0.0.1:${server.port}/yh_h2?u=https%3A%2F%2Fstreamc.xyz%2Fhls%2Fseg_001.ts'));
      expect(seenRequests.first.headers['Referer'], 'https://player.example/');

      // 2. Range request for rewritten segment URL
      final segUrl = YomiHttp2Proxy.wrap(
        'https://streamc.xyz/hls/seg_001.ts',
        {'Referer': 'https://player.example/'},
      );
      final req2 = await client.getUrl(Uri.parse(segUrl));
      req2.headers.set(HttpHeaders.rangeHeader, 'bytes=0-3');
      final res2 = await req2.close();
      expect(res2.statusCode, 206);
      expect(res2.headers.value(HttpHeaders.contentRangeHeader), 'bytes 0-3/100');
      final segBytes = await res2.fold<List<int>>([], (a, b) => a..addAll(b));
      expect(segBytes, [1, 2, 3, 4]);
    });
  });
}
