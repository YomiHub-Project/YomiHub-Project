// YomiHub 0.7.1 – chẩn đoán "Failed to open" của trình phát (log Windows
// 13/12/2026 10:52: playlist pl.vlogphim.net trả 200, đoạn video trên
// cdn*.nonprofitimgs.asia bị Cloudflare chặn 403).
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:mangayomi/yomihub/player/player_net.dart';

void main() {
  late HttpServer server;
  late String base;
  var segStatus = 403;
  var segHtml = false;
  String? seenReferer;

  setUp(() async {
    server = await HttpServer.bind(InternetAddress.loopbackIPv4, 0);
    base = 'http://127.0.0.1:${server.port}';
    server.listen((req) async {
      final res = req.response;
      switch (req.uri.path) {
        case '/file/master':
          seenReferer = req.headers.value('referer');
          res.headers.contentType = ContentType(
            'application',
            'vnd.apple.mpegurl',
          );
          res.write(
            '#EXTM3U\n#EXT-X-STREAM-INF:BANDWIDTH=375000\n/m3u8/low?x=1\n',
          );
        case '/m3u8/low':
          res.headers.contentType = ContentType(
            'application',
            'vnd.apple.mpegurl',
          );
          res.write('#EXTM3U\n#EXTINF:10,\n/img/seg1?verify=k\n');
        case '/img/seg1':
          res.statusCode = segHtml ? 200 : segStatus;
          res.headers.contentType = ContentType.html;
          res.write('<!DOCTYPE html><html>blocked</html>');
        case '/gone':
          res.statusCode = 404;
        default:
          res.statusCode = 200;
          res.write('#EXTM3U\n#EXTINF:10,\n/ok.ts\n');
      }
      await res.close();
    });
  });

  tearDown(() async {
    await server.close(force: true);
    segStatus = 403;
    segHtml = false;
    seenReferer = null;
  });

  test('đoạn video bị 403 → báo host + mã, gửi kèm header của nguồn', () async {
    final why = await YomiPlayerNet.diagnoseStreamFailure(
      '$base/file/master',
      headers: const {'Referer': 'https://vlogphim.net/'},
    );
    expect(why, isNotNull);
    expect(why, contains('403'));
    expect(why, contains('127.0.0.1'));
    expect(seenReferer, 'https://vlogphim.net/');
  });

  test('đoạn video trả trang HTML → báo trang web thay vì video', () async {
    segHtml = true;
    final why = await YomiPlayerNet.diagnoseStreamFailure('$base/file/master');
    expect(why, isNotNull);
    expect(why!.toLowerCase(), contains('127.0.0.1'));
    expect(why, isNot(contains('HTTP 200')));
  });

  test('playlist 404 → báo mã của máy chủ phát', () async {
    final why = await YomiPlayerNet.diagnoseStreamFailure('$base/gone');
    expect(why, contains('404'));
  });

  test('luồng tốt hoặc URL không phải http → null, không ném', () async {
    expect(await YomiPlayerNet.diagnoseStreamFailure('$base/ok'), isNull);
    expect(await YomiPlayerNet.diagnoseStreamFailure('file:///x.mp4'), isNull);
    expect(await YomiPlayerNet.diagnoseStreamFailure(''), isNull);
  });

  test('máy chủ không tồn tại → báo không kết nối được, không treo', () async {
    final why = await YomiPlayerNet.diagnoseStreamFailure(
      'http://127.0.0.1:9/x.m3u8',
      timeout: const Duration(seconds: 2),
    );
    expect(why, isNotNull);
  });
}
