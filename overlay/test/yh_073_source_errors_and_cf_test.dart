import 'dart:async';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:mangayomi/services/crash_report.dart';
import 'package:mangayomi/utils/log/logger.dart';
import 'package:mangayomi/yomihub/extensions/ext_errors.dart';

void main() {
  group('0.7.3 L5/L7 Source error formatting, stack stripping & CF/timeout dedup', () {
    final logs = <(LogLevel, String)>[];

    setUp(() {
      logs.clear();
      AppLogger.resetForTest(verboseMode: true);
      AppLogger.testLogSink = (level, msg) => logs.add((level, msg));
    });

    tearDown(() {
      CrashReports.screen = null;
      AppLogger.resetForTest();
    });

    test('CBHentai Refresh the chapter list statusCode 500 + AOT stack logs 1 clean line', () {
      const err = 'Refresh the chapter list. \n\n\nstatusCode: 500\n'
          '*** *** *** *** *** *** *** *** *** *** *** *** *** *** *** ***\n'
          'pid: 20481, tid: 1, name 1.ui\n'
          '#00 abs 0000007a40551a87 virt 000000000253fa87 _kDartSnapshotText+0x1a4fa87';
      expect(YomiExtErrors.isSourceDataError(err), isTrue);
      expect(YomiExtErrors.isSourceHttp500(err), isTrue);

      final formatted = YomiExtErrors.formatSourceWarning('Extension "CBHentai" getPageList', err);
      expect(formatted, isNot(contains('*** *** ***')));
      expect(formatted, isNot(contains('statusCode: 500')));
      expect(formatted, isNot(contains('\n')));
      expect(formatted.toLowerCase(), contains('làm mới danh sách chương'));
    });

    test('MangaDex Migrate this entry statusCode 500 suggests Migrate on 1 line', () {
      const err = 'Migrate this entry from MangaDex to MangaDex to update it \n\n\nstatusCode: 500\n'
          '*** *** *** *** ***\n'
          'pid: 12938, tid: 1, name 1.ui';
      final formatted = YomiExtErrors.formatSourceWarning('Extension "MangaDex" getPageList', err);
      expect(formatted, contains('Migrate'));
      expect(formatted, isNot(contains('statusCode: 500')));
      expect(formatted, isNot(contains('*** *** ***')));
      expect(formatted, isNot(contains('\n')));
    });

    test('CrashReports.record omits native stack & statusCode 500 for extension faults', () {
      CrashReports.screen = '/manga-reader';
      CrashReports.record(
        source: 'updateMangaDetail',
        error: 'Missing Madara post ID from redirection \n\n\nstatusCode: 500',
        stack: StackTrace.fromString(
          '*** *** *** ***\n#00 abs 0000 _kDartSnapshotText+0x1',
        ),
      );
      expect(logs.length, 1);
      expect(logs.single.$1, LogLevel.warning);
      expect(logs.single.$2, isNot(contains('statusCode: 500')));
      expect(logs.single.$2, isNot(contains('*** *** ***')));
      expect(logs.single.$2, isNot(contains('_kDartSnapshotText')));
    });

    test('90s TimeoutException strips raw TimeoutException prefix and avoids duplicate hint', () {
      final ex = TimeoutException(
        'Trang của tiện ích không phản hồi sau 90 giây – thử bật VPN/Tor cho tiện ích hoặc đổi tên miền.',
        const Duration(seconds: 90),
      );
      final line = YomiExtErrors.formatSourceWarning('Extension "VinaHentai" search', ex);
      expect(line, isNot(contains('TimeoutException after')));
      expect(line, contains('90 giây'));
      expect('VPN/Tor'.allMatches(line).length, 1);
    });

    test('mihon/service.dart no longer emits duplicate cfmihon ERROR line', () {
      final mihonSrc = File('lib/eval/mihon/service.dart').readAsStringSync();
      expect(mihonSrc, isNot(contains("'cfmihon:\${source.id}'")));
      expect(mihonSrc, contains('Failed to bypass Cloudflare (\$url)'));
    });
  });
}
