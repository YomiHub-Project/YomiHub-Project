import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:mangayomi/yomihub/player/mpv_warm.dart';

void main() {
  test('reads whole files and skips missing ones', () {
    final d = Directory.systemTemp.createTempSync('yh_warm');
    addTearDown(() => d.deleteSync(recursive: true));
    final f = File('${d.path}/a.bin')..writeAsBytesSync(List.filled(2500000, 1));
    expect(readThrough([f.path, '${d.path}/none.bin']), 2500000);
  });
}
