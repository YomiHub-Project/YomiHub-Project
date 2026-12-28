// 0.7.5: tiện ích không cài được phải luôn có dòng trong Nhật ký ứng dụng.
import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:mangayomi/models/source.dart';
import 'package:mangayomi/services/fetch_item_sources.dart';
import 'package:mangayomi/services/fetch_sources_list.dart';
import 'package:mangayomi/models/settings.dart';
import 'package:mangayomi/utils/log/logger.dart';
import 'package:mangayomi/yomihub/extensions/ext_install_log.dart';

void main() {
  final lines = <(LogLevel, String)>[];
  setUp(() {
    AppLogger.resetForTest();
    lines.clear();
    AppLogger.testLogSink = (level, message) => lines.add((level, message));
  });
  tearDown(AppLogger.resetForTest);

  Source src({bool added = false, String? code, String? last}) => Source()
    ..id = 7
    ..name = 'Truyen X'
    ..lang = 'vi'
    ..version = '1.2.0'
    ..versionLast = last ?? '1.2.0'
    ..isAdded = added
    ..sourceCode = code;

  test('ghi đủ tên, phiên bản, lý do và không cắt lần thứ hai', () {
    for (var i = 0; i < 2; i++) {
      YomiExtInstallLog.failed(src(), Exception('HTTP 404 (0 byte)'), engine: 'kotatsu');
    }
    expect(lines, hasLength(2));
    expect(lines.first.$2, contains('Không cài được "Truyen X" (vi, kotatsu, v1.2.0)'));
    expect(lines.first.$2, contains('HTTP 404'));
    expect(lines.first.$1, LogLevel.error);
  });

  test('lỗi mạng cũng ghi lại ở mỗi lần bấm, mức cảnh báo', () {
    for (var i = 0; i < 2; i++) {
      YomiExtInstallLog.failed(src(), YomiLoggedError(TimeoutException('timed out')));
    }
    expect(lines, hasLength(2));
    expect(lines.last.$1, LogLevel.warning);
  });

  test('không ghi tài khoản hay khoá nằm trong địa chỉ kho', () {
    final s = YomiExtInstallLog.format(
      name: 'A',
      repoName: 'Kho',
      repoUrl: 'https://user:matkhau@kho.example/index.json?token=abc',
      error: Exception('x'),
    );
    expect(s, contains('<https://kho.example/index.json>'));
    expect(s, isNot(contains('matkhau')));
    expect(s, isNot(contains('abc')));
  });

  test('isInstalled: chưa có mã hoặc còn bản mới hơn thì chưa xong', () {
    expect(YomiExtInstallLog.isInstalled(null), isFalse);
    expect(YomiExtInstallLog.isInstalled(src()), isFalse);
    expect(YomiExtInstallLog.isInstalled(src(added: true, code: 'x')), isTrue);
    expect(YomiExtInstallLog.isInstalled(src(added: true, code: 'x', last: '1.3.0')), isFalse);
  });

  test('chọn lỗi của đúng kho chứa tiện ích', () async {
    final r = await refreshExtensionReposDetailed(
      [Repo(jsonUrl: 'https://a.example/i.json'), Repo(jsonUrl: 'https://b.example/i.json')],
      (repo) async => throw YomiLoggedError(Exception('loi ${repo.jsonUrl}')),
    );
    final c = YomiExtInstallLog.pickCause(r.failures, 'https://b.example/i.json');
    expect('$c', contains('b.example'));
    expect('$c', isNot(contains('a.example')));
    expect(YomiExtInstallLog.pickCause(const [], null), YomiExtInstallLog.notFound);
  });
}
