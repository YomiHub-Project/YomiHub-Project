import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:mangayomi/models/source.dart';
import 'package:mangayomi/services/fetch_sources_list.dart';
import 'package:mangayomi/utils/log/logger.dart';
import 'package:mangayomi/yomihub/extensions/extension_update_all.dart';

Source _src(int id, String name) => Source()
  ..id = id
  ..name = name;

void main() {
  setUp(() {
    AppLogger.resetForTest(verboseMode: true);
    AppLogger.testLogSink = (_, __) {};
  });

  tearDown(() {
    AppLogger.resetForTest();
  });

  group('0.7.2 Update All timeout retry & summary', () {
    test('retries timed-out extension up to 2 times with backoff and continues remaining extensions', () async {
      final attempts = <int, int>{};
      final waits = <Duration>[];
      final sources = [_src(1, 'SlowExt'), _src(2, 'FastExt')];

      final res = await YomiExtensionUpdateAll.runAll(
        sources,
        (s) async {
          final id = s.id!;
          attempts[id] = (attempts[id] ?? 0) + 1;
          if (id == 1 && attempts[id]! <= 2) {
            throw TimeoutException('Future not completed', const Duration(seconds: 25));
          }
        },
        wait: (d) async => waits.add(d),
      );

      expect(attempts[1], 3);
      expect(attempts[2], 1);
      expect(waits, [const Duration(seconds: 2), const Duration(seconds: 4)]);
      expect(res.succeeded, 2);
      expect(res.failed, 0);
      expect(res.retriedCount, 2);
      expect(res.failedNames, isEmpty);
      expect(YomiExtensionUpdateAll.summaryMessage(res), contains('2'));
    });

    test('after 2 failed retries, marks extension failed without skipping remaining extensions', () async {
      final attempts = <int, int>{};
      final sources = [
        _src(1, 'AlwaysTimeout'),
        _src(2, 'OtherError'),
        _src(3, 'GoodExt'),
      ];

      final res = await YomiExtensionUpdateAll.runAll(
        sources,
        (s) async {
          final id = s.id!;
          attempts[id] = (attempts[id] ?? 0) + 1;
          if (id == 1) {
            throw YomiLoggedError(TimeoutException('timed out', const Duration(seconds: 25)));
          }
          if (id == 2) {
            throw Exception('HTTP 404');
          }
        },
        wait: (_) async {},
      );

      expect(attempts[1], 3); // 1 initial + 2 retries
      expect(attempts[2], 1); // non-timeout error does not waste retries
      expect(attempts[3], 1); // still executed!
      expect(res.succeeded, 1);
      expect(res.failed, 2);
      expect(res.failedNames, ['AlwaysTimeout', 'OtherError']);
      expect(
        YomiExtensionUpdateAll.summaryMessage(res),
        contains('1 thành công, 2 thất bại'),
      );
    });

    test('extensionDownloadTimeoutFor scales binary packages higher than JS/Dart scripts', () {
      expect(
        extensionDownloadTimeoutFor(SourceCodeLanguage.mihon),
        greaterThan(extensionDownloadTimeoutFor(SourceCodeLanguage.javascript)),
      );
      expect(
        extensionDownloadTimeoutFor(SourceCodeLanguage.aidoku),
        greaterThanOrEqualTo(const Duration(seconds: 60)),
      );
      expect(
        extensionDownloadTimeoutFor(SourceCodeLanguage.javascript),
        greaterThan(const Duration(seconds: 25)),
      );
    });
  });
}
