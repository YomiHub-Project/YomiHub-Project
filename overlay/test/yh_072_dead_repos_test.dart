import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mangayomi/models/manga.dart';
import 'package:mangayomi/models/settings.dart';
import 'package:mangayomi/models/source.dart';
import 'package:mangayomi/services/fetch_sources_list.dart';
import 'package:mangayomi/utils/log/logger.dart';
import 'package:mangayomi/yomihub/prefs/yomi_hive.dart';
import 'package:mangayomi/yomihub/prefs/yomi_prefs.dart';
import 'package:mangayomi/yomihub/repos/dead_repos.dart';
import 'package:mangayomi/yomihub/repos/extensions_repo_screen.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late Directory tmp;

  setUpAll(() async {
    tmp = await Directory.systemTemp.createTemp('yh_072_dead_repos_test_');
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
      } on FileSystemException catch (_) {} // Windows: Hive còn giữ tệp
    }
  });

  group('L4 – Dead repos session summary, daily removal hint, retired defaults', () {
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

    test('multiple skipped dead repos collapse to 1 INFO summary line per session', () async {
      const dead1 = 'https://example.invalid/dead/anime_index.json';
      const dead2 = 'https://example.invalid/dead/novel_index.json';
      const dead3 = 'https://example.invalid/dead/index.json';
      for (final u in [dead1, dead2, dead3]) {
        await YomiDeadRepos.markGone(u, 404);
        await YomiDeadRepos.markGone(u, 404);
      }

      for (final u in [dead1, dead2, dead3]) {
        await expectLater(
          fetchSourcesList(
            refresh: false,
            androidProxyServer: '',
            autoUpdateExtensions: false,
            itemType: ItemType.anime,
            repo: Repo(name: 'Dead', jsonUrl: u),
            appVersion: '0.7.2',
          ),
          throwsA(isA<YomiLoggedError>()),
        );
      }

      expect(logs.where((e) => e.$1 == LogLevel.error), isEmpty);
      expect(logs.length, 1);
      expect(logs.single.$1, LogLevel.info);
      expect(logs.single.$2, contains('Bỏ qua 3 kho'));
    });

    test('suggestRemovalOnce obeys 1x/day cooldown across session restarts', () {
      const dead = 'https://example.invalid/dead/index.json';
      final day1 = DateTime(2026, 12, 14, 10, 0);

      YomiDeadRepos.suggestRemovalOnce(dead, invalid: false, now: day1);
      expect(logs.length, 1);

      // Simulate restarting app 6 hours later on the same day.
      YomiDeadRepos.resetSessionLogsForTest();
      AppLogger.resetForTest(verboseMode: true);
      AppLogger.testLogSink = (level, msg) => logs.add((level, msg));
      YomiDeadRepos.suggestRemovalOnce(
        dead,
        invalid: false,
        now: day1.add(const Duration(hours: 6)),
      );
      expect(logs.length, 1);

      // Next day (>24h later): allowed once more.
      YomiDeadRepos.resetSessionLogsForTest();
      AppLogger.resetForTest(verboseMode: true);
      AppLogger.testLogSink = (level, msg) => logs.add((level, msg));
      YomiDeadRepos.suggestRemovalOnce(
        dead,
        invalid: false,
        now: day1.add(const Duration(hours: 25)),
      );
      expect(logs.length, 2);
    });

    test('default suggested repos and retired filter exclude m2k3a', () {
      for (final r in yomiSuggestedRepos) {
        expect(r.url.toLowerCase(), isNot(contains('m2k3a')));
      }
      expect(
        YomiDeadRepos.isKnownRetiredRepoUrl(
          'https://raw.githubusercontent.com/m2k3a/mangayomi-extensions/main/index.json',
        ),
        isTrue,
      );
      expect(
        YomiDeadRepos.isKnownRetiredRepoUrl(
          'https://aidoku-community.github.io/sources/index.min.json',
        ),
        isFalse,
      );
    });
  });
}
