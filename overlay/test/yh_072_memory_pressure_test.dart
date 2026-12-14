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

  group('0.7.2 L3 Memory pressure level filtering & labeling', () {
    test('memoryPressureLabelForTrimLevel accepts only RUNNING_LOW / RUNNING_CRITICAL / COMPLETE', () {
      expect(
        YomiPerf.memoryPressureLabelForTrimLevel(YomiPerf.trimRunningLow),
        'RUNNING_LOW',
      );
      expect(
        YomiPerf.memoryPressureLabelForTrimLevel(YomiPerf.trimRunningCritical),
        'RUNNING_CRITICAL',
      );
      expect(
        YomiPerf.memoryPressureLabelForTrimLevel(YomiPerf.trimComplete),
        'COMPLETE',
      );
      expect(
        YomiPerf.memoryPressureLabelForTrimLevel(YomiPerf.trimUiHidden),
        isNull,
      );
      expect(
        YomiPerf.memoryPressureLabelForTrimLevel(YomiPerf.trimBackground),
        isNull,
      );
      expect(
        YomiPerf.memoryPressureLabelForTrimLevel(YomiPerf.trimRunningModerate),
        isNull,
      );
      expect(
        YomiPerf.memoryPressureLabelForTrimLevel(YomiPerf.trimModerate),
        isNull,
      );
    });

    test('UI_HIDDEN and BACKGROUND do not log low-memory warnings', () async {
      await YomiPerf.instance.handleMemoryPressure(
        trimLevel: YomiPerf.trimUiHidden,
      );
      await YomiPerf.instance.handleMemoryPressure(
        trimLevel: YomiPerf.trimBackground,
      );
      expect(logs, isEmpty);
    });

    test('RUNNING_LOW logs accurate label', () async {
      YomiPerf.totalRamMb = 11366;
      await YomiPerf.instance.handleMemoryPressure(
        trimLevel: YomiPerf.trimRunningLow,
      );
      expect(logs.length, 1);
      expect(logs.single.$2, contains('RUNNING_LOW'));
      expect(logs.single.$2, contains('RAM máy 11.1 GB'));
    });

    test('MainActivity.kt filters onTrimMemory to RUNNING_LOW / RUNNING_CRITICAL / COMPLETE', () {
      final kt = File(
        'android/app/src/main/kotlin/com/kodjodevf/mangayomi/MainActivity.kt',
      ).readAsStringSync();
      expect(kt, contains('TRIM_MEMORY_RUNNING_LOW'));
      expect(kt, contains('TRIM_MEMORY_RUNNING_CRITICAL'));
      expect(kt, contains('TRIM_MEMORY_COMPLETE'));
      expect(kt, contains('com.yomihub/memory'));
      expect(kt, isNot(contains('level >= android.content.ComponentCallbacks2.TRIM_MEMORY_RUNNING_LOW')));
    });
  });
}
