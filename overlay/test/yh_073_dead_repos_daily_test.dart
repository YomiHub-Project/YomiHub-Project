import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mangayomi/models/manga.dart';
import 'package:mangayomi/models/settings.dart';
import 'package:mangayomi/services/fetch_sources_list.dart';
import 'package:mangayomi/utils/log/logger.dart';
import 'package:mangayomi/yomihub/prefs/yomi_hive.dart';
import 'package:mangayomi/yomihub/prefs/yomi_prefs.dart';
import 'package:mangayomi/yomihub/repos/dead_repos.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late Directory tmp;

  setUpAll(() async {
    tmp = await Directory.systemTemp.createTemp('yh_073_dead_repos_daily_');
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(
          const MethodChannel('plugins.flutter.io/path_provider'),
          (_) async => tmp.path,
        );
    await YomiHive.ensure();
    await YomiPrefs.open();
  });

  tearDownAll(() async {
    if (tmp.existsSync()) {
      try {
        await tmp.delete(recursive: true);
      } on FileSystemException catch (_) {}
    }
  });

  group('0.7.3 L4 Dead repos daily 1-line cap & 7-day auto-disable prompt', () {
    final logs = <(LogLevel, String)>[];

    setUp(() async {
      logs.clear();
      AppLogger.resetForTest(verboseMode: true);
      AppLogger.testLogSink = (level, msg) => logs.add((level, msg));
      YomiDeadRepos.resetSessionLogsForTest();
      await YomiPrefs.set('deadRepos068', {});
    });

    tearDown(() {
      AppLogger.testLogSink = null;
    });

    test('dead repo summary logs at most 1 line per day across restarts', () async {
      const dead1 = 'https://example.invalid/m2k3a/anime_index.json';
      const dead2 = 'https://example.invalid/m2k3a/novel_index.json';
      final day1 = DateTime(2026, 12, 15, 7, 37);

      await YomiDeadRepos.markGone(dead1, 404, now: day1);
      await YomiDeadRepos.markGone(dead1, 404, now: day1);
      await YomiDeadRepos.markGone(dead2, 404, now: day1);
      await YomiDeadRepos.markGone(dead2, 404, now: day1);

      YomiDeadRepos.logGoneSummaryOnce(dead1, invalid: false, now: day1);
      expect(logs.length, 1);
      // Mốc ngày được lưu xuống Hive bất đồng bộ; một lần mở lại app thật cách
      // xa hơn nhiều so với vài ms này (Claude 0.7.3).
      await Future<void>.delayed(const Duration(milliseconds: 300));

      // Simulate reopening the app 30 minutes later on the same day.
      YomiDeadRepos.resetSessionLogsForTest();
      AppLogger.resetForTest(verboseMode: true);
      AppLogger.testLogSink = (level, msg) => logs.add((level, msg));
      YomiDeadRepos.logGoneSummaryOnce(
        dead2,
        invalid: false,
        now: day1.add(const Duration(minutes: 30)),
      );
      expect(logs.length, 1);

      // After > 24h, 1 line is allowed again.
      YomiDeadRepos.resetSessionLogsForTest();
      AppLogger.resetForTest(verboseMode: true);
      AppLogger.testLogSink = (level, msg) => logs.add((level, msg));
      YomiDeadRepos.logGoneSummaryOnce(
        dead1,
        invalid: false,
        now: day1.add(const Duration(hours: 25)),
      );
      expect(logs.length, 2);
    });

    test('concurrent markGone calls do not lose entries', () async {
      const u1 = 'https://example.invalid/r1.json';
      const u2 = 'https://example.invalid/r2.json';
      await Future.wait([
        YomiDeadRepos.markGone(u1, 404),
        YomiDeadRepos.markGone(u2, 404),
      ]);
      expect(YomiDeadRepos.strikes(u1), 1);
      expect(YomiDeadRepos.strikes(u2), 1);
    });

    test('candidatesForAutoDisable triggers after 7 days and marks prompted once', () async {
      const dead = 'https://example.invalid/old_404.json';
      final start = DateTime(2026, 12, 1, 10, 0);
      await YomiDeadRepos.markGone(dead, 404, now: start);
      await YomiDeadRepos.markGone(dead, 404, now: start.add(const Duration(days: 3)));

      expect(
        YomiDeadRepos.candidatesForAutoDisable([dead], now: start.add(const Duration(days: 6))),
        isEmpty,
      );
      expect(
        YomiDeadRepos.candidatesForAutoDisable([dead], now: start.add(const Duration(days: 8))),
        [dead],
      );

      await YomiDeadRepos.markAutoDisablePrompted([dead]);
      expect(
        YomiDeadRepos.candidatesForAutoDisable([dead], now: start.add(const Duration(days: 9))),
        isEmpty,
      );
    });

    test('fetchSourcesList respects shouldSkip when persisted dead repos exist', () async {
      const dead = 'https://example.invalid/skip_me.json';
      await YomiDeadRepos.markGone(dead, 404);
      await YomiDeadRepos.markGone(dead, 404);
      await expectLater(
        fetchSourcesList(
          refresh: false,
          androidProxyServer: '',
          autoUpdateExtensions: false,
          itemType: ItemType.anime,
          repo: Repo(name: 'Dead', jsonUrl: dead),
          appVersion: '0.7.3',
        ),
        throwsA(isA<YomiLoggedError>()),
      );
      expect(logs.length, 1);
      expect(logs.single.$1, LogLevel.info);
    });
  });
}
