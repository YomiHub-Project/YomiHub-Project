// 0.7.7: a film list whose address has no ".m3u8" on a host the ISP blocks.
import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:mangayomi/yomihub/net/chunk_proxy.dart';

void main() {
  late HttpServer origin;
  late HttpServer bridge;
  final film = List<int>.generate(50000, (i) => i % 251);

  setUp(() async {
    origin = await HttpServer.bind(InternetAddress.loopbackIPv4, 0);
    origin.listen((r) async {
      if (r.uri.path == '/file/list') {
        r.response.write(
          '#EXTM3U\n#EXT-X-STREAM-INF:BANDWIDTH=1\n/m3u8/a/720?sign=1\n',
        );
      } else if (r.headers.value('range') == 'bytes=100-') {
        r.response.statusCode = 206;
        r.response.add(film.sublist(100));
      } else {
        r.response.contentLength = film.length;
        r.response.add(film);
      }
      await r.response.close();
    });
    bridge = await HttpServer.bind(InternetAddress.loopbackIPv4, 0);
    bridge.listen(YomiHlsAdFilter.handleSegment);
  });

  tearDown(() async {
    await origin.close(force: true);
    await bridge.close(force: true);
  });

  Future<(int, List<int>)> get(String path, {String? range}) async {
    final client = HttpClient();
    try {
      final u = Uri.encodeComponent('http://127.0.0.1:${origin.port}$path');
      final req = await client.getUrl(
        Uri.parse('http://127.0.0.1:${bridge.port}/yh_seg?u=$u&h='),
      );
      if (range != null) req.headers.set('range', range);
      final res = await req.close();
      return (res.statusCode, [await for (final c in res) ...c]);
    } finally {
      client.close(force: true);
    }
  }

  for (final range in [null, 'bytes=0-']) {
    test('playlist lines get their host back (range $range)', () async {
      final (status, body) = await get('/file/list', range: range);
      expect(status, 200);
      final line = utf8.decode(body).split('\n')[2];
      expect(
        Uri.parse(line).queryParameters['u'],
        'http://127.0.0.1:${origin.port}/m3u8/a/720?sign=1',
      );
    });
  }

  test('a film passes unchanged, whole and from the middle', () async {
    final (ok, whole) = await get('/film.mp4');
    expect(ok, 200);
    expect(whole, film);
    final (status, body) = await get('/film.mp4', range: 'bytes=100-');
    expect(status, 206);
    expect(body, film.sublist(100));
  });
}
