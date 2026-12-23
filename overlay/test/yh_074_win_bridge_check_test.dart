import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:mangayomi/yomihub/win/win_diag.dart';
import 'package:path/path.dart' as p;

void main() {
  group('0.7.4 Windows bridge jar validation', () {
    late Directory tmp;

    setUp(() async {
      tmp = await Directory.systemTemp.createTemp('yh_074_bridge_');
    });

    tearDown(() async {
      if (tmp.existsSync()) await tmp.delete(recursive: true);
    });

    test('missing or empty bridge/lib directory is reported as missing', () {
      expect(WinDiag.hasBridgeJars(tmp.path), isFalse);
      expect(
        WinDiag.checkFiles(tmp.path).any((m) => m.contains('bridge')),
        isTrue,
      );

      final libDir = Directory(p.join(tmp.path, 'yomihub_bin', 'bridge', 'lib'))
        ..createSync(recursive: true);
      expect(WinDiag.hasBridgeJars(tmp.path), isFalse);
      expect(
        WinDiag.checkFiles(tmp.path).any((m) => m.contains('bridge')),
        isTrue,
      );

      File(p.join(libDir.path, 'readme.txt')).writeAsStringSync('not a jar');
      expect(WinDiag.hasBridgeJars(tmp.path), isFalse);
    });

    test('bridge/lib containing a jar file passes validation', () {
      final libDir = Directory(p.join(tmp.path, 'yomihub_bin', 'bridge', 'lib'))
        ..createSync(recursive: true);
      File(p.join(libDir.path, 'yomihub-bridge-0.2.1.jar')).writeAsBytesSync([1, 2, 3]);
      expect(WinDiag.hasBridgeJars(tmp.path), isTrue);
      expect(
        WinDiag.checkFiles(tmp.path).any((m) => m.contains('bridge')),
        isFalse,
      );
    });

    test('jvm_bridge.dart validates .jar presence before launching Java', () {
      final src = File('lib/yomihub/win/jvm_bridge.dart').readAsStringSync();
      expect(src, contains("endsWith('.jar')"));
    });
  });
}
