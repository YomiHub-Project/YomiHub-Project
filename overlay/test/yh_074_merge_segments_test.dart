import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:mangayomi/services/download_manager/m3u8/m3u8_downloader.dart';
import 'package:path/path.dart' as p;

void main() {
  late Directory dir;
  setUp(() => dir = Directory.systemTemp.createTempSync('yh_merge'));
  tearDown(() => dir.deleteSync(recursive: true));

  File segment(int i) => File(p.join(dir.path, 'TS_$i.ts'));

  test('segments are joined in order and removed', () async {
    for (var i = 1; i <= 12; i++) {
      segment(i).writeAsStringSync('$i,');
    }
    final out = p.join(dir.path, 'Full.mp4');
    await mergeM3u8Segments(out, dir.path, 12);
    expect(File(out).readAsStringSync(), '1,2,3,4,5,6,7,8,9,10,11,12,');
    expect(dir.listSync().map((e) => p.basename(e.path)), ['Full.mp4']);
  });

  test('a missing segment stops the joining before anything is removed', () async {
    segment(1).writeAsStringSync('1');
    segment(3).writeAsStringSync('3');
    await expectLater(
      mergeM3u8Segments(p.join(dir.path, 'Full.mp4'), dir.path, 3),
      throwsStateError,
    );
    expect(segment(1).existsSync() && segment(3).existsSync(), isTrue);
    expect(File(p.join(dir.path, 'Full.mp4.part')).existsSync(), isFalse);
  });

  test('a full disk is reported, once', () async {
    segment(1).writeAsBytesSync(List.filled(1 << 16, 7));
    // Every write to /dev/full fails with ENOSPC.
    final out = p.join(dir.path, 'Full.mp4');
    Link('$out.part').createSync('/dev/full');
    Object? error;
    try {
      await mergeM3u8Segments(out, dir.path, 1);
    } catch (e) {
      error = e;
    }
    expect(error, isNotNull);
    expect(isStorageFull(error!), isTrue);
    expect(isStorageFull(M3u8DownloaderException('Failed to merge', error)), isTrue);
    expect(isStorageFull(const SocketException('Connection refused')), isFalse);
  }, skip: !Platform.isLinux);
}
