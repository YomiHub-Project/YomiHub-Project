// YomiHub 0.7.0: closing on Windows must leave with TerminateProcess, not exit()
// (ExitProcess hung in DLL clean-up with one core busy after the window closed).
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

String _src(String path) => File(path).readAsStringSync().replaceAll('\r\n', '\n');

void main() {
  test('WinProc.terminateSelf calls TerminateProcess on the current process', () {
    final s = _src('lib/yomihub/win/win_process.dart');
    final i = s.indexOf('static Never terminateSelf');
    expect(i, greaterThan(0));
    final body = s.substring(i, s.indexOf('/// Folder holding', i));
    expect(body, contains("'GetCurrentProcess'"));
    expect(body, contains("'TerminateProcess'"));
    expect(body.indexOf('TerminateProcess'), lessThan(body.lastIndexOf('exit(code)')));
  });

  test('window close on Windows uses terminateSelf after the clean-up', () {
    final s = _src('lib/main.dart');
    final i = s.indexOf('void onWindowClose()');
    final body = s.substring(i, s.indexOf('Future<void> _initDeepLinks', i));
    final win = body.substring(body.indexOf('if (Platform.isWindows)'));
    expect(win, contains('WinProc.killAllNow()'));
    expect(win, contains('WinProc.terminateSelf(0)'));
    expect(win.contains(RegExp(r'^\s*exit\(0\);', multiLine: true)), isFalse);
  });

  test('closing for an update uses terminateSelf too', () {
    final s = _src('lib/modules/more/about/providers/download_file_screen.dart');
    expect(s.contains(RegExp(r'^\s*exit\(0\);', multiLine: true)), isFalse);
    expect('WinProc.terminateSelf(0)'.allMatches(s).length, 2);
  });
}
