import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:mangayomi/utils/log/logger.dart';
import 'package:mangayomi/yomihub/perf/perf_watchdog.dart';

void main() {
  final logs = <(LogLevel, String)>[];

  setUpAll(() {
    TestWidgetsFlutterBinding.ensureInitialized();
  });

  setUp(() {
    logs.clear();
    AppLogger.resetForTest(verboseMode: true);
    AppLogger.testLogSink = (level, msg) => logs.add((level, msg));
  });

  tearDown(() {
    AppLogger.resetForTest();
  });

  group('0.7.3 L3 Memory trim level consumption & strict logging', () {
    test('didHaveMemoryPressure consumes pending trimLevel once', () async {
      YomiPerf.totalRamMb = 11366;
      YomiPerf.instance.setPendingAndroidTrimLevelForTest(
        YomiPerf.trimRunningLow,
      );
      YomiPerf.instance.didHaveMemoryPressure();
      await Future<void>.delayed(const Duration(milliseconds: 50));
      final firstCount = logs.length;

      // Second callback without fresh Android trimLevel must not reuse RUNNING_LOW.
      YomiPerf.instance.didHaveMemoryPressure();
      await Future<void>.delayed(const Duration(milliseconds: 50));
      expect(logs.length, firstCount);
      if (Platform.isAndroid) {
        expect(firstCount, 1);
      }
    });

    test('UI_HIDDEN, BACKGROUND, MODERATE, and Android null trimLevel never log', () async {
      for (final lvl in [
        YomiPerf.trimUiHidden,
        YomiPerf.trimBackground,
        YomiPerf.trimRunningModerate,
        YomiPerf.trimModerate,
      ]) {
        await YomiPerf.instance.handleMemoryPressure(trimLevel: lvl);
      }
      expect(logs, isEmpty);
      expect(
        YomiPerf.memoryPressureLabelForTrimLevel(YomiPerf.trimComplete),
        'COMPLETE',
      );
      expect(
        YomiPerf.memoryPressureLabelForTrimLevel(YomiPerf.trimRunningCritical),
        'RUNNING_CRITICAL',
      );
    });
  });
}
