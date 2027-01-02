import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:mangayomi/models/video.dart' as vid;
import 'package:mangayomi/yomihub/player/web_capture.dart';
import 'package:mangayomi/yomihub/video/capture_arrange.dart';
import 'package:mangayomi/yomihub/video/hls_media.dart';

Uint8List u32(List<int> v) {
  final d = ByteData(v.length * 4);
  for (var i = 0; i < v.length; i++) {
    d.setUint32(i * 4, v[i]);
  }
  return d.buffer.asUint8List();
}

Uint8List box(String type, List<List<int>> parts) {
  final body = [for (final p in parts) ...p];
  return Uint8List.fromList([
    ...u32([body.length + 8]),
    ...latin1.encode(type),
    ...body,
  ]);
}

/// A header with one track, 1000 ticks a second.
Uint8List header([int mark = 0]) => box('moov', [
  box('trak', [
    box('tkhd', [u32([0, 0, 0, 1, mark])]),
    box('mdia', [
      box('mdhd', [u32([0, 0, 0, 1000, 0])]),
    ]),
  ]),
  box('mvex', [
    box('trex', [u32([0, 1, 1, 0, 0, 0])]),
  ]),
]);

/// One sample of [seconds]; its only byte tells the parts apart.
Uint8List part(int at, String name, {int seconds = 4}) => Uint8List.fromList([
  ...box('moof', [
    box('traf', [
      box('tfhd', [u32([0, 1])]),
      box('tfdt', [u32([0, at * 1000])]),
      box('trun', [u32([0x100, 1, seconds * 1000])]),
    ]),
  ]),
  ...box('mdat', [latin1.encode(name)]),
]);

void main() {
  late Directory dir;
  setUp(() => dir = Directory.systemTemp.createTempSync('yh_cap'));
  tearDown(() => dir.deleteSync(recursive: true));

  Future<(double, String)> arrange(List<(List<int>, double, bool)> calls) async {
    final bytes = <int>[];
    final pieces = <CapturePiece>[];
    for (final (b, offset, fresh) in calls) {
      pieces.add(CapturePiece(bytes.length, offset: offset, fresh: fresh));
      bytes.addAll(b);
    }
    final input = '${dir.path}/in';
    File(input).writeAsBytesSync(bytes);
    final covered = await arrangeCapture(input, pieces, '${dir.path}/out');
    if (covered == 0) return (0.0, '');
    final out = latin1.decode(File('${dir.path}/out').readAsBytesSync());
    return (
      covered,
      RegExp(r'mdat([a-z])|(moov)')
          .allMatches(out)
          .map((m) => m[1] ?? '|')
          .join(),
    );
  }

  test('đoạn tải lùi và tải trùng được xếp lại, mỗi đoạn một lần', () async {
    final r = await arrange([
      (header(), 0, false),
      (part(8, 'c'), 0, false),
      (part(0, 'a'), 0, false),
      (part(4, 'b'), 0, false),
      (part(8, 'x'), 0, false),
    ]);
    expect(r, (12.0, '|abc'));
  });

  test('đoạn bị cắt dở trước khi tua không làm hỏng đoạn sau', () async {
    final whole = part(4, 'x');
    final r = await arrange([
      (header(), 0, false),
      (part(0, 'a'), 0, false),
      (whole.sublist(0, whole.length - 5), 0, false),
      (part(4, 'b'), 0, true),
    ]);
    expect(r, (8.0, '|ab'));
  });

  test('đổi chất lượng giữa phim ghi lại phần đầu đúng chỗ', () async {
    final r = await arrange([
      (header(), 0, false),
      (part(0, 'a'), 0, false),
      (header(7), 0, false),
      (part(4, 'b'), 0, false),
      (header(), 0, false),
      (part(8, 'c'), 0, false),
    ]);
    expect(r, (12.0, '|a|b|c'));
  });

  test('timestampOffset được cộng vào giờ của đoạn', () async {
    final r = await arrange([
      (header(), 0, false),
      (part(0, 'b'), 4, false),
      (part(0, 'a'), 0, false),
    ]);
    expect(r, (8.0, '|ab'));
  });

  test('dữ liệu không phải fMP4 bị từ chối', () async {
    expect((await arrange([(utf8.encode('webm' * 20), 0.0, false)])).$1, 0);
  });

  group('CaptureStore', () {
    Map<String, Object> data(String s, int t) => {
      'kind': 'data',
      's': s,
      't': t,
      'mime': 'video/mp4',
      'off': 0,
      'fresh': false,
      'b': base64Encode([1, 2, 3]),
    };

    test('phim có DRM dừng ngay', () async {
      Object? error;
      final store = CaptureStore('${dir.path}/t')..onError = (e) => error = e;
      await store.open();
      expect(await store.onMessage(data('ab_0', 0)), 'ok');
      expect(await store.onMessage({'kind': 'drm'}), 'stop');
      expect(error, isA<ProtectedFilmException>());
      await store.drop();
      expect(Directory('${dir.path}/t').existsSync(), false);
    });

    test('trang web không chọn được nơi ghi tệp', () async {
      final store = CaptureStore('${dir.path}/t');
      await store.open();
      await store.onMessage(data('../x_0', 0));
      await store.onMessage(data('ab_0', 99));
      expect(Directory('${dir.path}/t').listSync(), isEmpty);
      await store.drop();
    });

    test('nhớ chỗ phim thiếu đoạn, quên khi phim chạy tiếp', () async {
      final store = CaptureStore('${dir.path}/t');
      await store.open();
      await store.onMessage({'kind': 'broken', 's': 'ab_0', 'at': 51.9});
      expect(store.brokenAt, 51.9);
      expect(YomiWebCapture.clock(51.9), '00:52');
      expect(YomiWebCapture.clock(3725), '1:02:05');
      await store.onMessage({'kind': 'state', 's': 'ab_0', 'at': 60, 'of': 100});
      expect(store.brokenAt, isNull);
      await store.drop();
    });

    test('tiến độ chỉ tăng, xong thì báo một lần', () async {
      final seen = <double>[];
      String? session;
      final store = CaptureStore('${dir.path}/t')
        ..onProgress = seen.add
        ..onDone = (s) => session = s;
      await store.open();
      for (final at in [10, 50, 30, 100]) {
        await store.onMessage({'kind': 'state', 's': 'ab_0', 'at': at, 'of': 100});
      }
      expect(seen, [0.1, 0.5, 1.0]);
      await store.onMessage({'kind': 'done', 's': 'ab_0', 'tracks': [0]});
      expect(session, 'ab_0');
      expect(await store.onMessage(data('ab_0', 0)), 'stop');
      await store.drop();
    });
  });

  test('thời gian ứng dụng ở nền không tính vào hạn chờ', () {
    final began = DateTime(2027, 1, 2, 4);
    DateTime at(int s) => began.add(Duration(seconds: s));
    expect(YomiWebCapture.quietFor(at(80), began, null).inSeconds, 80);
    expect(YomiWebCapture.quietFor(at(600), began, at(595)).inSeconds, 5);
    expect(YomiWebCapture.quietFor(at(90), at(60), at(10)).inSeconds, 30);
  });

  test('địa chỉ trang giữ nguyên khi chuyển sang ghi từ trang', () {
    final v = YomiWebCapture.videoFor(
      vid.Video('yhweb:https://a.example/x?y=1', 'HD', 'yhweb:https://a.example/x?y=1'),
    );
    expect(YomiWebCapture.isCapture(v.url), true);
    expect(v.url, contains('https://a.example/x?y=1'));
  });
}
