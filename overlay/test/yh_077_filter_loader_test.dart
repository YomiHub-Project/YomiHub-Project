// YomiHub 0.7.7 (r10 S) – FC #7 / #32: accurate timeout and empty-filter logging.
import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:mangayomi/models/source.dart';
import 'package:mangayomi/utils/log/logger.dart';
import 'package:mangayomi/yomihub/filters/filter_loader.dart';

Source _source(int id, SourceCodeLanguage lang) => Source(
  id: id,
  name: 'Src$id',
  lang: 'vi',
)..sourceCodeLanguage = lang;

void main() {
  setUp(() {
    AppLogger.resetForTest(verboseMode: true);
  });

  tearDown(() {
    AppLogger.resetForTest();
  });

  test('refresh timeout logs timeout reason instead of 3-retry fallback', () async {
    final logs = <(LogLevel, String)>[];
    AppLogger.testLogSink = (level, message) => logs.add((level, message));
    final src = _source(101, SourceCodeLanguage.mihon);

    final res = await YomiFilterLoader.loadAllWith(
      src,
      const [],
      supportsRefresh: (_) => true,
      loadRefresh: (_) => Completer<List<dynamic>?>().future,
      loadDirect: (_) async => const [],
      lastErrorOf: (_) => null,
      needsLoadFn: (_) => false,
      refreshTimeout: const Duration(milliseconds: 20),
    );

    expect(res.filters, isNull);
    expect(res.error, isNotNull);
    expect(logs, hasLength(1));
    expect(logs.first.$1, LogLevel.warning);
    expect(logs.first.$2, contains('hết thời gian chờ'));
    expect(logs.first.$2, isNot(contains('sau 3 lần thử')));
  });

  test('refresh returning null still logs 3-retry fallback when no lastError', () async {
    final logs = <(LogLevel, String)>[];
    AppLogger.testLogSink = (level, message) => logs.add((level, message));
    final src = _source(102, SourceCodeLanguage.mihon);

    final res = await YomiFilterLoader.loadAllWith(
      src,
      const [],
      supportsRefresh: (_) => true,
      loadRefresh: (_) async => null,
      loadDirect: (_) async => const [],
      lastErrorOf: (_) => null,
      needsLoadFn: (_) => false,
    );

    expect(res.filters, isNull);
    expect(res.error, isNotNull);
    expect(logs, hasLength(1));
    expect(logs.first.$1, LogLevel.warning);
    expect(logs.first.$2, contains('sau 3 lần thử'));
  });

  test('direct branch logs info when extension has no filters', () async {
    final logs = <(LogLevel, String)>[];
    AppLogger.testLogSink = (level, message) => logs.add((level, message));
    final src = _source(103, SourceCodeLanguage.javascript);

    final res = await YomiFilterLoader.loadAllWith(
      src,
      const [],
      supportsRefresh: (_) => false,
      loadRefresh: (_) async => null,
      loadDirect: (_) async => const [],
      lastErrorOf: (_) => null,
      needsLoadFn: (_) => false,
    );

    expect(res.filters, isNull);
    expect(res.error, isNull);
    expect(logs, hasLength(1));
    expect(logs.first.$1, LogLevel.info);
    expect(logs.first.$2, contains('không có bộ lọc'));
    expect(AppLogger.hasLoggedKey('filter_none:103'), isTrue);
  });
}
