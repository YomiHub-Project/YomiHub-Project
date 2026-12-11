// 0.7.0 (10/12/2026): Windows – đóng cửa sổ bị màn đen 15–30 s (tồn đọng 0.6.9).
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:mangayomi/yomihub/win/win_process.dart';

String _src(String rel) {
  for (final prefix in const ['', 'overlay/']) {
    final f = File('$prefix$rel');
    if (f.existsSync()) return f.readAsStringSync().replaceAll('\r\n', '\n');
  }
  throw StateError('Missing $rel');
}

void main() {
  test('killAllNow with no helper running returns 0', () {
    expect(WinProc.killAllNow(), 0);
  });

  test('onWindowClose hides first, restores proxy, kills helpers, exits', () {
    final s = _src('lib/main.dart');
    final i = s.indexOf('void onWindowClose()');
    expect(i, greaterThan(0));
    final body = s.substring(i, s.indexOf('Future<void> _initDeepLinks'));
    final hide = body.indexOf('windowManager.hide()');
    final proxy = body.indexOf('setSystemProxy(null)');
    final kill = body.indexOf('WinProc.killAllNow()');
    final exitAt = body.indexOf('WinProc.terminateSelf(0)', kill);
    expect(hide, greaterThan(0));
    expect(proxy, greaterThan(hide));
    expect(kill, greaterThan(proxy));
    expect(exitAt, greaterThan(kill));
    // the old slow path is gone
    expect(body.contains('windowManager.destroy()'), isFalse);
    expect(body.contains('Duration(seconds: 4)'), isFalse);
  });

  test('closing for an update frees helper processes before exit', () {
    final s = _src('lib/modules/more/about/providers/download_file_screen.dart');
    final i = s.indexOf('static Future<void> _closeForUpdate()');
    final body = s.substring(i, s.indexOf('Future<void> _runWindowsInstaller'));
    expect(body.indexOf('WinProc.killAllNow()'), lessThan(body.indexOf('WinProc.terminateSelf(0)')));
    expect(body, contains('setSystemProxy(null)'));
  });
}
