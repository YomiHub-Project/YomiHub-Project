import 'package:flutter_test/flutter_test.dart';
import 'package:mangayomi/yomihub/win/win_diag.dart';

void main() {
  test('Windows 11 is told apart from Windows 10 by its build', () {
    expect(
      yhWindowsName('"Windows 10 Pro" 10.0 (Build 26300)'),
      '"Windows 11 Pro" 10.0 (Build 26300)',
    );
    expect(
      yhWindowsName('"Windows 10 Pro" 10.0 (Build 19045)'),
      '"Windows 10 Pro" 10.0 (Build 19045)',
    );
    expect(yhWindowsName('unknown'), 'unknown');
  });
}
