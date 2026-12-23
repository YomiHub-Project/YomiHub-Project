import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:mangayomi/services/http/m_client.dart' as mclient;
import 'package:mangayomi/yomihub/net/chunk_proxy.dart';
import 'package:mangayomi/yomihub/net/http2_proxy.dart';

void main() {
  setUp(() {
    YomiHttp2Proxy.resetForTest();
    mclient.cfPort = 45888;
    YomiHttp2Proxy.localPort = 45888;
  });

  tearDown(() {
    YomiHttp2Proxy.resetForTest();
    mclient.cfPort = 0;
  });

  group('yh_074_http2_chunk_proxy_test (Issue #3 item 7)', () {
    test('streamc.xyz .m3u8 routes to /yh_h2 instead of /yh_hls', () {
      const streamUrl = 'https://streamc.xyz/v/68/master.m3u8';
      expect(YomiHlsAdFilter.needs(streamUrl), isFalse);

      final wrapped = YomiChunkProxy.wrapVideoJson({
        'url': streamUrl,
        'originalUrl': streamUrl,
        'headers': {'Referer': 'https://motphim.example/'},
      });
      final uri = Uri.parse(wrapped['url'] as String);
      expect(uri.host, '127.0.0.1');
      expect(uri.port, 45888);
      expect(uri.path, '/yh_h2');
      expect(uri.queryParameters['u'], streamUrl);
    });

    test('http2: true flag marks arbitrary host and wraps stream + audio via /yh_h2', () {
      const url = 'https://h2-flag.example/hls/index.m3u8';
      const audio = 'https://h2-flag.example/hls/audio.m3u8';

      final wrapped = YomiChunkProxy.wrapVideoJson({
        'url': url,
        'originalUrl': url,
        'http2': true,
        'audios': [
          {'file': audio, 'label': 'VI'},
        ],
      });
      expect(YomiHttp2Proxy.isHttp2Host('h2-flag.example'), isTrue);
      expect(YomiHlsAdFilter.needs(url), isFalse);
      expect(Uri.parse(wrapped['url'] as String).path, '/yh_h2');
      expect(Uri.parse(wrapped['originalUrl'] as String).path, '/yh_h2');
      final audios = wrapped['audios'] as List;
      expect(Uri.parse((audios.first as Map)['file'] as String).path, '/yh_h2');
    });

    test('yomi_shorts.dart resolves network URLs through resolveNetworkStreamUrl', () {
      final shortsSrc = File('lib/yomihub/player/yomi_shorts.dart')
          .readAsStringSync()
          .replaceAll('\r\n', '\n');
      expect(shortsSrc, contains('YomiPlayerNet.resolveNetworkStreamUrl('));
    });
  });
}
