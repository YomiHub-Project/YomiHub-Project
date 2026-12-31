// YomiHub 0.7.6 – Nhóm A: mạng của trình phát (doh_fallback, chunk_proxy, youtube_link).
import 'dart:async';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:mangayomi/services/http/m_client.dart';
import 'package:mangayomi/yomihub/net/chunk_proxy.dart';
import 'package:mangayomi/yomihub/net/doh_fallback.dart';
import 'package:mangayomi/yomihub/player/youtube_link.dart';

void main() {
  group('YomiDohFallback', () {
    late ServerSocket server;

    setUp(() async {
      server = await ServerSocket.bind(InternetAddress.loopbackIPv4, 0);
      server.listen((s) => s.destroy());
      YomiDohFallback.resetForTest();
    });

    tearDown(() async {
      YomiDohFallback.resetForTest();
      await server.close();
    });

    test('IP is cached in _good only after TLS completes', () async {
      final tlsStarted = Completer<void>();
      final finishTls = Completer<void>();
      YomiDohFallback.secureSocket = (socket, host) async {
        tlsStarted.complete();
        await finishTls.future;
        return socket;
      };
      YomiDohFallback.markBlockedForTest('tls.test', ['127.0.0.1']);

      final task = await YomiDohFallback.connect(
        Uri.parse('https://tls.test:${server.port}/a.m3u8'),
        null,
        null,
      );
      await tlsStarted.future;
      expect(YomiDohFallback.goodForTest('tls.test'), isNull);

      finishTls.complete();
      final s = await task.socket;
      expect(YomiDohFallback.goodForTest('tls.test'), '127.0.0.1');
      s.destroy();
    });

    test('TLS failure does not cache IP and does not clear replaced _blocked/_good', () async {
      final port = server.port;
      final tlsStarted = Completer<void>();
      final failTls = Completer<void>();
      YomiDohFallback.secureSocket = (socket, host) async {
        tlsStarted.complete();
        await failTls.future;
        throw const HandshakeException('TLS failed');
      };
      YomiDohFallback.markBlockedForTest('swap.test', ['127.0.0.1']);

      final task = await YomiDohFallback.connect(
        Uri.parse('https://swap.test:$port/a.m3u8'),
        null,
        null,
      );
      await tlsStarted.future;

      // Replace the host's IP list with a newer snapshot before the old fails.
      YomiDohFallback.markBlockedForTest('swap.test', ['198.51.100.10']);
      failTls.complete();

      await expectLater(task.socket, throwsA(isA<HandshakeException>()));
      expect(YomiDohFallback.isBlocked('swap.test'), isTrue);
      expect(YomiDohFallback.goodForTest('swap.test'), isNull);
    });

    test('IPv6 addresses are kept alongside IPv4 (IPv4 first)', () async {
      YomiDohFallback.systemLookup =
          (h) async => throw const SocketException('DNS blocked');
      YomiDohFallback.dohLookup = (h) async => [
            '2606:4700::1',
            '85.149.233.58',
            '2606:4700::1',
            '85.149.232.106',
          ];

      final ips = await YomiDohFallback.ipsIfBlocked('dual.example');
      expect(ips, ['85.149.233.58', '85.149.232.106', '2606:4700::1']);
    });

    test('default DoH path queries AAAA record type', () async {
      final queriedTypes = <String>[];
      YomiDohFallback.systemLookup =
          (h) async => throw const SocketException('DNS blocked');
      YomiDohFallback.dohRecordLookup = (host, recordType) async {
        queriedTypes.add('$host:$recordType');
        return recordType == 'AAAA' ? ['2001:db8::1'] : const [];
      };

      final ips = await YomiDohFallback.ipsIfBlocked('ipv6-only.invalid');
      expect(queriedTypes, contains('ipv6-only.invalid:AAAA'));
      expect(ips, contains('2001:db8::1'));
    });
  });

  group('YomiHlsAdFilter', () {
    late HttpServer cdn;
    late HttpServer bridge;
    late Future<void> Function(HttpRequest req) onCdn;
    var asked = 0;

    setUp(() async {
      HttpOverrides.global = null;
      asked = 0;
      YomiHlsAdFilter.playlistTimeoutForTest = null;
      onCdn = (r) async {
        r.response
          ..statusCode = HttpStatus.ok
          ..write('#EXTM3U\n#EXTINF:4,\n1.ts\n#EXT-X-ENDLIST');
        await r.response.close();
      };
      cdn = await HttpServer.bind(InternetAddress.loopbackIPv4, 0);
      cdn.listen((r) {
        asked++;
        unawaited(onCdn(r));
      });
      bridge = await HttpServer.bind(InternetAddress.loopbackIPv4, 0);
      bridge.listen((r) => unawaited(YomiHlsAdFilter.handle(r)));
      cfPort = bridge.port;
      YomiDohFallback.systemLookup = (h) async => [InternetAddress.loopbackIPv4];
      YomiDohFallback.markBlockedForTest('film.blocked', ['127.0.0.1']);
    });

    tearDown(() async {
      YomiHlsAdFilter.playlistTimeoutForTest = null;
      YomiDohFallback.resetForTest();
      await cdn.close(force: true);
      await bridge.close(force: true);
    });

    Future<HttpClientResponse> openBridge(String host, {String path = '/a.m3u8'}) async {
      final u = Uri.encodeComponent('http://$host:${cdn.port}$path');
      final client = HttpClient();
      try {
        final req = await client.getUrl(
          Uri.parse('http://127.0.0.1:${bridge.port}/yh_hls?u=$u&h='),
        )..followRedirects = false;
        return await req.close();
      } finally {
        client.close();
      }
    }

    test('aborts upstream request on timeout against unresponsive server', () async {
      YomiHlsAdFilter.playlistTimeoutForTest = const Duration(milliseconds: 200);
      final received = Completer<HttpRequest>();
      onCdn = (r) async {
        if (!received.isCompleted) received.complete(r);
        // Intentionally hang without writing headers or closing.
        await Completer<void>().future;
      };

      final spent = Stopwatch()..start();
      final res = await openBridge('film.blocked');
      await res.drain<void>();
      expect(res.statusCode, HttpStatus.badGateway);
      expect(spent.elapsed, lessThan(const Duration(seconds: 3)));
      expect(asked, 1);

      final upstreamReq = await received.future;
      // The first write after a reset may still be accepted by the system.
      var aborted = false;
      for (var i = 0; i < 40 && !aborted; i++) {
        await Future<void>.delayed(const Duration(milliseconds: 50));
        aborted = upstreamReq.response.connectionInfo == null;
        if (aborted) break;
        try {
          upstreamReq.response.write('late' * 4096);
          await upstreamReq.response.flush();
        } catch (_) {
          aborted = true;
        }
      }
      expect(aborted, isTrue);
    });

    for (final code in const [401, 403, 404, 410, 451]) {
      test('HTTP $code is requested exactly 1 time (no retry)', () async {
        onCdn = (r) async {
          r.response.statusCode = code;
          await r.response.close();
        };
        final res = await openBridge('film.blocked');
        await res.drain<void>();
        expect(res.statusCode, HttpStatus.badGateway);
        expect(asked, 1);
      });
    }

    test('oversized playlist with Content-Length is rejected', () async {
      final payload = '#EXTM3U\n${'A' * YomiHlsAdFilter.maxPlaylistBytes}';
      onCdn = (r) async {
        r.response
          ..statusCode = HttpStatus.ok
          ..headers.contentType = ContentType('application', 'vnd.apple.mpegurl')
          ..contentLength = payload.length
          ..write(payload);
        try {
          await r.response.close();
        } catch (_) {}
      };
      final res = await openBridge('film.blocked');
      await res.drain<void>();
      expect(res.statusCode, HttpStatus.requestEntityTooLarge);
      expect(asked, 1);
    });

    test('oversized chunked playlist without Content-Length is rejected', () async {
      final chunk = List<int>.filled(64 * 1024, 0x41);
      onCdn = (r) async {
        r.response
          ..statusCode = HttpStatus.ok
          ..bufferOutput = false
          ..write('#EXTM3U\n');
        try {
          for (var sent = 0; sent <= YomiHlsAdFilter.maxPlaylistBytes; sent += chunk.length) {
            r.response.add(chunk);
            await r.response.flush();
          }
          await r.response.close();
        } catch (_) {}
      };
      final res = await openBridge('film.blocked');
      await res.drain<void>();
      expect(res.statusCode, HttpStatus.requestEntityTooLarge);
      expect(asked, 1);
    });

    test('RedirectException is not retried as a dropped connection', () async {
      onCdn = (r) async {
        r.response.statusCode = HttpStatus.found;
        r.response.headers.set(HttpHeaders.locationHeader, '/a.m3u8');
        await r.response.close();
      };
      final res = await openBridge('film.blocked');
      await res.drain<void>();
      expect(res.statusCode, HttpStatus.badGateway);
      expect(asked, lessThanOrEqualTo(2));
    });
  });

  group('youtube_link', () {
    test('malformed %FF percent-encoding never throws', () {
      expect(
        () => youtubeWatchUrl(
          'https://www.youtube.com/watch?v=aqz-KE-bpKQ&bad=%FF',
          Duration.zero,
        ),
        returnsNormally,
      );
      expect(
        youtubeWatchUrl(
          'https://www.youtube.com/watch?v=aqz-KE-bpKQ&bad=%FF&list=PL99&t=15s',
          Duration.zero,
        ),
        'https://www.youtube.com/watch?v=aqz-KE-bpKQ&list=PL99&t=15s',
      );
      expect(
        webPlayerPage(
          'https://www.youtube.com/embed/aqz-KE-bpKQ?bad=%FF&start=42&list=PL7',
        ),
        'https://www.youtube.com/watch?v=aqz-KE-bpKQ&list=PL7&t=42s',
      );
      expect(
        () => youtubeWatchUrl(
          'https://www.youtube.com/watch?v=aqz-KE-bpKQ&list=%FF',
          Duration.zero,
        ),
        returnsNormally,
      );
    });

    test('preserves t= and list= parameters', () {
      expect(
        youtubeWatchUrl(
          'https://www.youtube.com/watch?v=aqz-KE-bpKQ&list=PL123&t=95s',
          Duration.zero,
        ),
        'https://www.youtube.com/watch?v=aqz-KE-bpKQ&list=PL123&t=95s',
      );
      expect(
        youtubeWatchUrl(
          'https://www.youtube.com/watch?list=PL123&v=aqz-KE-bpKQ&t=95s',
          const Duration(seconds: 50),
        ),
        'https://www.youtube.com/watch?v=aqz-KE-bpKQ&list=PL123&t=50s',
      );
      expect(
        youtubeWatchUrl(
          'https://youtu.be/aqz-KE-bpKQ?list=PL456&t=30',
          Duration.zero,
        ),
        'https://www.youtube.com/watch?v=aqz-KE-bpKQ&list=PL456&t=30',
      );
      expect(
        webPlayerPage(
          'https://www.youtube-nocookie.com/embed/UaVTIH8mujA?start=30&list=PL1',
        ),
        'https://www.youtube.com/watch?v=UaVTIH8mujA&list=PL1&t=30s',
      );
    });

    test('validates host using Uri.host', () {
      expect(
        youtubeWatchUrl(
          'https://evil.example/https://www.youtube.com/watch?v=aqz-KE-bpKQ',
          const Duration(seconds: 10),
        ),
        isNull,
      );
      expect(
        youtubeWatchUrl(
          'https://notyoutube.com/watch?v=aqz-KE-bpKQ',
          const Duration(seconds: 10),
        ),
        isNull,
      );
      const spoofedEmbed = 'https://evil.example/youtube.com/embed/UaVTIH8mujA';
      expect(webPlayerPage(spoofedEmbed), spoofedEmbed);
      const listEmbed = 'https://www.youtube.com/embed/videoseries?list=PL1';
      expect(webPlayerPage(listEmbed), listEmbed);
    });
  });
}
