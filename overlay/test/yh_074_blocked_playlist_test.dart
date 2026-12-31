// A playlist host only DNS-over-HTTPS can resolve (a.kvp726.com, 24/12): the
// bridge must never send the player to it.
import 'dart:async';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:mangayomi/services/http/m_client.dart';
import 'package:mangayomi/yomihub/net/chunk_proxy.dart';
import 'package:mangayomi/yomihub/net/doh_fallback.dart';

void main() {
  late HttpServer cdn, bridge;
  late List<(int, String)> answers;
  var asked = 0;

  setUp(() async {
    HttpOverrides.global = null;
    asked = 0;
    cdn = await HttpServer.bind(InternetAddress.loopbackIPv4, 0);
    cdn.listen((r) async {
      final (status, body) = answers[asked.clamp(0, answers.length - 1)];
      asked++;
      r.response
        ..statusCode = status
        ..write(body);
      await r.response.close();
    });
    bridge = await HttpServer.bind(InternetAddress.loopbackIPv4, 0);
    bridge.listen((r) => unawaited(YomiHlsAdFilter.handle(r)));
    cfPort = bridge.port;
    YomiDohFallback.systemLookup = (h) async => [InternetAddress.loopbackIPv4];
    YomiDohFallback.markBlockedForTest('film.blocked', ['127.0.0.1']);
  });
  tearDown(() async {
    YomiDohFallback.resetForTest();
    await cdn.close(force: true);
    await bridge.close(force: true);
  });

  Future<HttpClientResponse> open(String host) async {
    final u = Uri.encodeComponent('http://$host:${cdn.port}/a.m3u8');
    final client = HttpClient();
    final req = await client.getUrl(
      Uri.parse('http://127.0.0.1:${bridge.port}/yh_hls?u=$u&h='),
    )..followRedirects = false;
    final res = await req.close();
    client.close();
    return res;
  }

  test('a refused first answer is asked for again', () async {
    answers = [(503, ''), (200, '#EXTM3U\n#EXTINF:4,\n1.ts\n#EXT-X-ENDLIST')];
    final res = await open('film.blocked');
    expect(res.statusCode, 200);
    expect(asked, 2);
  });

  test('refused every time: an error, not a trip to the blocked name', () async {
    answers = [(503, '')];
    final res = await open('film.blocked');
    expect(res.statusCode, 502);
    expect(asked, 3);
  });

  test('0.7.6: a refusal that will not change is asked for once', () async {
    answers = [(403, '')];
    final res = await open('film.blocked');
    expect(res.statusCode, 502);
    expect(asked, 1);
  });

  test('a plain file on a blocked name goes on through the bridge', () async {
    answers = [(200, 'not a playlist')];
    final res = await open('film.blocked');
    expect(res.statusCode, 302);
    expect(
      res.headers.value('location'),
      startsWith('http://127.0.0.1:${bridge.port}/yh_seg?u='),
    );
  });

  test('a name the system resolves still goes to the origin', () async {
    answers = [(503, '')];
    final res = await open('localhost');
    expect(res.statusCode, 302);
    expect(res.headers.value('location'), contains('localhost:${cdn.port}'));
    expect(asked, 1);
  });
}
