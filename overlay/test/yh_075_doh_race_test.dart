import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:mangayomi/yomihub/net/doh_fallback.dart';

void main() {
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

  Uri at(String host) => Uri.parse('http://$host:${server.port}/a.m3u8');

  test('dead addresses do not hold up the one that answers', () async {
    // 192.0.2.x (TEST-NET-1) never answers.
    YomiDohFallback.markBlockedForTest('film.test', [
      '192.0.2.1',
      '192.0.2.2',
      '127.0.0.1',
    ]);
    for (var i = 0; i < 3; i++) {
      final spent = Stopwatch()..start();
      final task = await YomiDohFallback.connect(at('film.test'), null, null);
      final s = await task.socket;
      expect(s.remoteAddress.address, '127.0.0.1');
      expect(spent.elapsed, lessThan(const Duration(seconds: 3)));
      s.destroy();
    }
  });

  test('all addresses closed: an error, and the host is asked again', () async {
    final port = server.port;
    await server.close();
    YomiDohFallback.markBlockedForTest('gone.test', ['127.0.0.1']);
    final task = await YomiDohFallback.connect(
      Uri.parse('http://gone.test:$port/'),
      null,
      null,
    );
    await expectLater(task.socket, throwsA(isA<SocketException>()));
    expect(YomiDohFallback.isBlocked('gone.test'), isFalse);
  });

  test('cancel ends the wait', () async {
    YomiDohFallback.markBlockedForTest('slow.test', ['192.0.2.1']);
    final task = await YomiDohFallback.connect(at('slow.test'), null, null);
    final ends = expectLater(task.socket, throwsA(isA<SocketException>()));
    task.cancel();
    await ends;
  });
}
