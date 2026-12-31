import 'dart:async';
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

  test('https race finishes TLS before caching address and skips dead peers', () async {
    final tlsStarted = Completer<void>();
    final allowTls = Completer<void>();
    YomiDohFallback.secureSocket = (socket, host) async {
      if (!tlsStarted.isCompleted) tlsStarted.complete();
      await allowTls.future;
      return socket;
    };
    YomiDohFallback.markBlockedForTest('https-film.test', [
      '192.0.2.1',
      '192.0.2.2',
      '127.0.0.1',
    ]);
    final spent = Stopwatch()..start();
    final task = await YomiDohFallback.connect(
      Uri.parse('https://https-film.test:${server.port}/a.m3u8'),
      null,
      null,
    );
    await tlsStarted.future;
    expect(YomiDohFallback.goodForTest('https-film.test'), isNull);
    allowTls.complete();
    final s = await task.socket;
    expect(s.remoteAddress.address, '127.0.0.1');
    expect(YomiDohFallback.goodForTest('https-film.test'), '127.0.0.1');
    expect(spent.elapsed, lessThan(const Duration(seconds: 3)));
    s.destroy();
  });

  test('https race moves to next address on TLS failure and closes failed socket', () async {
    final v4 = await ServerSocket.bind(InternetAddress.loopbackIPv4, 0);
    ServerSocket? v6;
    try {
      v6 = await ServerSocket.bind(InternetAddress.loopbackIPv6, v4.port);
    } catch (_) {
      await v4.close();
      return;
    }
    final v4Closed = Completer<void>();
    var v4Accepted = false;
    v4.listen((s) {
      v4Accepted = true;
      s.listen(
        (_) {},
        onDone: () {
          if (!v4Closed.isCompleted) v4Closed.complete();
        },
        onError: (_) {
          if (!v4Closed.isCompleted) v4Closed.complete();
        },
      );
    });
    v6.listen((s) => s.listen((_) {}, onError: (_) {}));

    try {
      YomiDohFallback.secureSocket = (socket, host) async {
        if (socket.remoteAddress.type == InternetAddressType.IPv4) {
          throw const HandshakeException('simulated TLS failure on IPv4');
        }
        return socket;
      };
      YomiDohFallback.markBlockedForTest('tls-race.test', [
        '127.0.0.1',
        '::1',
      ]);
      final task = await YomiDohFallback.connect(
        Uri.parse('https://tls-race.test:${v4.port}/a.m3u8'),
        null,
        null,
      );
      final s = await task.socket;
      expect(s.remoteAddress.type, InternetAddressType.IPv6);
      expect(YomiDohFallback.goodForTest('tls-race.test'), '::1');
      s.destroy();
      // If 127.0.0.1 was tried (and failed TLS), its socket must be closed.
      if (v4Accepted) {
        await v4Closed.future.timeout(const Duration(seconds: 2));
      }
    } finally {
      await v4.close();
      await v6.close();
    }
  });

  test('cancel during TLS handshake destroys raw socket', () async {
    final openServer = await ServerSocket.bind(InternetAddress.loopbackIPv4, 0);
    final serverSawClose = Completer<void>();
    openServer.listen((s) {
      s.listen(
        (_) {},
        onDone: () {
          if (!serverSawClose.isCompleted) serverSawClose.complete();
        },
        onError: (_) {
          if (!serverSawClose.isCompleted) serverSawClose.complete();
        },
      );
    });
    try {
      final tlsStarted = Completer<void>();
      YomiDohFallback.secureSocket = (socket, host) async {
        if (!tlsStarted.isCompleted) tlsStarted.complete();
        await Completer<void>().future;
        return socket;
      };
      YomiDohFallback.markBlockedForTest('cancel-tls.test', ['127.0.0.1']);
      final task = await YomiDohFallback.connect(
        Uri.parse('https://cancel-tls.test:${openServer.port}/a.m3u8'),
        null,
        null,
      );
      await tlsStarted.future;
      final ends = expectLater(task.socket, throwsA(isA<SocketException>()));
      task.cancel();
      await ends;
      await serverSawClose.future.timeout(const Duration(seconds: 2));
      expect(YomiDohFallback.goodForTest('cancel-tls.test'), isNull);
    } finally {
      await openServer.close();
    }
  });
}
