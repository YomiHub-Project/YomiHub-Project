import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:mangayomi/utils/log/logger.dart';
import 'package:mangayomi/yomihub/net/http2_proxy.dart';
import 'package:mangayomi/yomihub/player/player_net.dart';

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

  group('0.7.3 HTTP/2 player wire & TLS allowlist', () {
    test('TLS verification defaults to strict and only bypasses allowlisted hosts', () {
      expect(YomiHttp2Proxy.effectiveVerifyCertificatesForHost('streamc.xyz'), isTrue);
      expect(YomiHttp2Proxy.effectiveVerifyCertificatesForHost('example.com'), isTrue);

      YomiHttp2Proxy.allowInsecureCertForHost('selfsigned.example');
      expect(YomiHttp2Proxy.isInsecureCertAllowed('selfsigned.example'), isTrue);
      expect(YomiHttp2Proxy.isInsecureCertAllowed('cdn.selfsigned.example'), isTrue);
      expect(YomiHttp2Proxy.effectiveVerifyCertificatesForHost('selfsigned.example'), isFalse);
      expect(YomiHttp2Proxy.effectiveVerifyCertificatesForHost('other.example'), isTrue);

      final src = File('lib/yomihub/net/http2_proxy.dart')
          .readAsStringSync()
          .replaceAll('\r\n', '\n');
      expect(src, isNot(contains('TlsSettings(verifyCertificates: false)')));
      expect(src, contains('TlsSettings(verifyCertificates: !insecure)'));
    });

    test('checkNeedsHttp2On403 marks host on HTTP/1.1 403 + h2 and wraps URL via /yh_h2', () async {
      YomiHttp2Proxy.localPort = 45789;
      const streamUrl = 'https://h2only.cdn.example/video/1080p.m3u8';

      // Before detection, URL is not wrapped by /yh_h2
      expect(YomiHttp2Proxy.needs(streamUrl), isFalse);

      final marked = await YomiPlayerNet.checkNeedsHttp2On403(
        streamUrl,
        http1Probe: (_, __) async => 403,
        h2Probe: (_, __) async => true,
      );
      expect(marked, isTrue);
      expect(YomiHttp2Proxy.isHttp2Host('h2only.cdn.example'), isTrue);
      expect(YomiHttp2Proxy.needs(streamUrl), isTrue);

      final resolved = await YomiPlayerNet.resolveNetworkStreamUrl(
        streamUrl,
        {'Referer': 'https://h2only.cdn.example/'},
      );
      final parsed = Uri.parse(resolved);
      expect(parsed.host, '127.0.0.1');
      expect(parsed.port, 45789);
      expect(parsed.path, '/yh_h2');
      expect(parsed.queryParameters['u'], streamUrl);
    });

    test('checkNeedsHttp2On403 does not mark host when HTTP/1.1 is not 403 or h2 unsupported', () async {
      YomiHttp2Proxy.localPort = 45789;
      const okUrl = 'https://normal.cdn.example/v.mp4';
      const noH2Url = 'https://blocked11.cdn.example/v.mp4';

      expect(
        await YomiPlayerNet.checkNeedsHttp2On403(
          okUrl,
          http1Probe: (_, __) async => 404,
          h2Probe: (_, __) async => true,
        ),
        isFalse,
      );
      expect(YomiHttp2Proxy.isHttp2Host('normal.cdn.example'), isFalse);

      expect(
        await YomiPlayerNet.checkNeedsHttp2On403(
          noH2Url,
          http1Probe: (_, __) async => 403,
          h2Probe: (_, __) async => false,
        ),
        isFalse,
      );
      expect(YomiHttp2Proxy.isHttp2Host('blocked11.cdn.example'), isFalse);
    });

    test('player_net.dart & anime_player_view.dart wire /yh_h2', () {
      final netSrc = File('lib/yomihub/player/player_net.dart').readAsStringSync();
      final viewSrc = File('lib/modules/anime/anime_player_view.dart').readAsStringSync();
      expect(netSrc, contains("start.path == '/yh_h2'"));
      expect(viewSrc, contains('YomiPlayerNet.resolveNetworkStreamUrl'));
      expect(viewSrc, contains('YomiPlayerNet.checkNeedsHttp2On403'));
    });
  });
}
