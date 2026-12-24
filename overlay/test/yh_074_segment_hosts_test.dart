import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:mangayomi/yomihub/net/http2_proxy.dart';
import 'package:mangayomi/yomihub/player/player_open_state.dart';

void main() {
  tearDown(YomiHttp2Proxy.resetForTest);

  // The upstream answers a range even where it was not asked for one, and hides
  // the second playlist behind a URL without .m3u8.
  for (final path in ['index.m3u8', 'play']) {
    test('a rewritten playlist ($path) is answered whole, not as a range', () async {
      final server = await HttpServer.bind(InternetAddress.loopbackIPv4, 0);
      addTearDown(() => server.close(force: true));
      server.listen(YomiHttp2Proxy.handle);
      YomiHttp2Proxy.localPort = server.port;
      String? sentRange;
      YomiHttp2Proxy.testClientFactory = (_) => MockClient((req) async {
        sentRange = req.headers['range'];
        return http.Response(
          '#EXTM3U\n#EXTINF:4,\nhttps://cdn.example/a.ts\n#EXT-X-ENDLIST\n',
          206,
          headers: {
            'content-type': 'application/vnd.apple.mpegurl',
            'content-range': 'bytes 0-60/61',
            'accept-ranges': 'bytes',
            'etag': '"x"',
          },
        );
      });

      final client = HttpClient();
      addTearDown(() => client.close(force: true));
      final req = await client.getUrl(
        Uri.parse(YomiHttp2Proxy.wrap('https://embed.example/$path', {}, force: true)),
      );
      req.headers.set('range', 'bytes=0-');
      final res = await req.close();
      final body = await res.transform(utf8.decoder).join();

      expect(res.statusCode, 200);
      for (final h in ['content-range', 'accept-ranges', 'etag']) {
        expect(res.headers.value(h), isNull, reason: h);
      }
      expect(res.contentLength, utf8.encode(body).length);
      expect(body, contains('#EXT-X-ENDLIST'));
      expect(sentRange, path.endsWith('.m3u8') ? isNull : 'bytes=0-');
    });
  }

  test('segments, keys and maps on another host stay on the HTTP/2 bridge', () {
    final out = YomiHttp2Proxy.rewritePlaylist(
      '#EXTM3U\n'
      '#EXT-X-KEY:METHOD=AES-128,URI="https://key.example/k"\n'
      '#EXTINF:4,\n'
      'https://cdn15.example/a.ts?t=1\n'
      '#EXTINF:4,\n'
      'b.ts\n'
      '#EXTINF:4,\n'
      'http://127.0.0.1:9/yh_seg?u=x\n',
      Uri.parse('https://embed.example/p/index.m3u8'),
      'HDR',
      port: 4000,
    ).split('\n');
    const bridge = 'http://127.0.0.1:4000/yh_h2?u=';
    expect(out[1], contains('URI="$bridge${Uri.encodeComponent('https://key.example/k')}&h=HDR"'));
    expect(out[3], '$bridge${Uri.encodeComponent('https://cdn15.example/a.ts?t=1')}&h=HDR');
    expect(out[5], '$bridge${Uri.encodeComponent('https://embed.example/p/b.ts')}&h=HDR');
    expect(out[7], 'http://127.0.0.1:9/yh_seg?u=x');
  });

  test('failures of different segments on one host are the same kind', () {
    String kind(String url) => YhPlayerOpenState.errorKind('Failed to open $url.');
    expect(kind('https://cdn.example/1.ts?t=a'), kind('https://cdn.example/2.ts?t=b'));
    expect(kind('https://cdn.example/1.ts'), isNot(kind('https://other.example/1.ts')));
    expect(
      YhPlayerOpenState.errorKind('Failed to recognize file format.'),
      isNot(kind('https://cdn.example/1.ts')),
    );
  });
}
