// A drag back to the first minute was taken for a stream that starts over, and
// leaving there kept the old place.
import 'dart:async';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:mangayomi/yomihub/net/chunk_proxy.dart';

void main() {
  test('every seek of the viewer in the player controls is announced', () {
    for (final f in [
      'desktop',
      'mobile',
      'tv_player_controls',
      'custom_seekbar',
    ]) {
      final src = File('lib/modules/anime/widgets/$f.dart').readAsStringSync();
      expect(src, contains('.userSeek('), reason: f);
      expect(src, isNot(contains('.seek(')), reason: f);
    }
  });

  test('a refusal counts for its own video only', () async {
    HttpOverrides.global = null;
    var asked = 0;
    final cdn = await HttpServer.bind(InternetAddress.loopbackIPv4, 0);
    cdn.listen((r) async {
      asked++;
      r.response.statusCode = 403;
      await r.response.close();
    });
    final bridge = await HttpServer.bind(InternetAddress.loopbackIPv4, 0);
    final done = Completer<void>();
    bridge.listen((r) => YomiChunkProxy.handle(r).whenComplete(done.complete));
    final cdnPort = cdn.port, bridgePort = bridge.port;
    String film(String id) =>
        'http://127.0.0.1:$cdnPort/videoplayback?id=$id&clen=1000';
    String wrapped(String id) =>
        'http://127.0.0.1:$bridgePort/yh_chunk?u=${Uri.encodeComponent(film(id))}';
    final client = HttpClient();
    try {
      final res = await (await client.getUrl(Uri.parse(wrapped('a')))).close();
      await res.drain<void>();
    } catch (_) {}
    await done.future;
    client.close(force: true);
    await cdn.close(force: true);
    await bridge.close(force: true);
    expect(asked, greaterThan(0));
    expect(YomiChunkProxy.refusalsOf(film('a')), 1);
    expect(YomiChunkProxy.refusalsOf(wrapped('a')), 1);
    expect(YomiChunkProxy.refusalsOf(film('b')), 0);
  });
}
