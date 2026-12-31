import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mangayomi/eval/javascript/preferences.dart';
import 'package:mangayomi/models/chapter.dart';
import 'package:mangayomi/models/history.dart';
import 'package:mangayomi/models/manga.dart';
import 'package:mangayomi/models/settings.dart';
import 'package:mangayomi/models/source.dart';
import 'package:mangayomi/modules/more/data_and_storage/providers/restore.dart';
import 'package:mangayomi/services/extension_store_service.dart';
import 'package:mangayomi/services/fetch_item_sources.dart';
import 'package:mangayomi/utils/log/logger.dart';
import 'package:mangayomi/yomihub/extensions/ext_install_log.dart';
import 'package:mangayomi/yomihub/extensions/ext_update_failure_cache.dart';
import 'package:mangayomi/yomihub/prefs/yomi_hive.dart';
import 'package:mangayomi/yomihub/prefs/yomi_prefs.dart';
import 'package:mangayomi/yomihub/vbook/vbook_bridge.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late Directory tmp;
  final logLines = <(LogLevel, String)>[];

  setUpAll(() async {
    tmp = await Directory.systemTemp.createTemp('yh_076_ext_restore_test_');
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

  setUp(() async {
    AppLogger.resetForTest();
    logLines.clear();
    AppLogger.testLogSink = (level, message) => logLines.add((level, message));
    VBookBridge.resetEncryptedCacheForTest();
    YomiExtFailureCache.resetSessionForTest();
    await YomiPrefs.set('vbookEncrypted', const []);
    await YomiPrefs.set('extUpdateFailures076', const {});
  });

  tearDown(AppLogger.resetForTest);

  group('Item 1: JsPreferences defaults & non-blocking getHeaders', () {
    test('resolveJsStringPrefFallback returns empty string when unset or null', () {
      expect(resolveJsStringPrefFallback(['ua']), '');
      expect(resolveJsStringPrefFallback(['ua', null]), '');
      expect(resolveJsStringPrefFallback([]), '');
      expect(resolveJsStringPrefFallback(null), '');
      expect(resolveJsStringPrefFallback(['ua', 'custom']), 'custom');
      expect(resolveJsStringPrefFallback(['num', 42]), '42');
    });

    test('resolveJsPrefValue honours non-string explicit defaults and source pref defaults', () {
      final prefs = [
        {
          'key': 'mirror',
          'editTextPreference': {'value': null},
        },
        {
          'key': 'lang',
          'listPreference': {
            'entryValues': ['en', 'vi'],
            'valueIndex': 1,
          },
        },
        {
          'key': 'bad_list',
          'listPreference': {
            'entryValues': ['en'],
            'valueIndex': 5,
          },
        },
        {
          'key': 'flag',
          'checkBoxPreference': {'value': false},
        },
        {
          'key': 'sw',
          'switchPreferenceCompat': {'value': true},
        },
        {
          'key': 'langs',
          'multiSelectListPreference': {'values': null},
        },
      ];

      expect(resolveJsPrefValue('stored', hasDefault: true, defaultValue: 'fallback'), 'stored');
      expect(resolveJsPrefValue(null, hasDefault: true, defaultValue: false), isFalse);
      expect(resolveJsPrefValue(null, hasDefault: true, defaultValue: 0), 0);
      expect(resolveJsPrefValue(null, hasDefault: true, defaultValue: const []), const []);
      expect(resolveJsPrefValue(null, key: 'mirror', sourcePreferences: prefs), '');
      expect(resolveJsPrefValue(null, key: 'lang', sourcePreferences: prefs), 'vi');
      expect(resolveJsPrefValue(null, key: 'bad_list', sourcePreferences: prefs), isNull);
      expect(resolveJsPrefValue(null, key: 'flag', sourcePreferences: prefs), isFalse);
      expect(resolveJsPrefValue(null, key: 'sw', sourcePreferences: prefs), isTrue);
      expect(resolveJsPrefValue(null, key: 'langs', sourcePreferences: prefs), isEmpty);
      expect(resolveJsPrefValue(null, key: 'unknown', sourcePreferences: prefs), isNull);
    });

    test('fetch_sources_list wraps JS getHeaders and guards auto-update retries', () {
      final src = File('lib/services/fetch_sources_list.dart').readAsStringSync();
      final idx = src.indexOf("serviceType: 'getHeaders'");
      expect(idx, isNonNegative);
      final before = src.substring(idx > 260 ? idx - 260 : 0, idx);
      expect(before, contains('try {'));
      expect(src, contains('YomiExtFailureCache.shouldSkip('));
      expect(src, contains('YomiExtFailureCache.recordFailure('));
    });

    test('YomiExtFailureCache limits auto-update retries per version and resets on new version', () async {
      final bato = Source(
        id: 475512204,
        name: 'Bato.to',
        lang: 'all',
        version: '0.0.11',
        versionLast: '0.0.12',
        itemType: ItemType.manga,
      );
      final batoNew = Source(
        id: 475512204,
        name: 'Bato.to',
        lang: 'all',
        version: '0.0.11',
        versionLast: '0.0.13',
        itemType: ItemType.manga,
      );

      expect(YomiExtFailureCache.shouldSkip(bato), isFalse);
      await YomiExtFailureCache.recordFailure(bato);
      expect(YomiExtFailureCache.shouldSkip(bato), isTrue);
      expect(YomiExtFailureCache.shouldSkip(batoNew), isFalse);

      // Simulate app restart: persisted non-network failure remains blocked.
      YomiExtFailureCache.resetSessionForTest();
      expect(YomiExtFailureCache.shouldSkip(bato), isTrue);

      await YomiExtFailureCache.clear(bato);
      expect(YomiExtFailureCache.shouldSkip(bato), isFalse);

      // Network failures are session-only.
      await YomiExtFailureCache.recordFailure(bato, isNetwork: true);
      expect(YomiExtFailureCache.shouldSkip(bato), isTrue);
      YomiExtFailureCache.resetSessionForTest();
      expect(YomiExtFailureCache.shouldSkip(bato), isFalse);
    });
  });

  group('Item 2: Encrypted vBook extensions version-keyed skip & warning level', () {
    Source vbook(String name, String ver, {String? last, String? url, Repo? repo}) =>
        Source(
          name: name,
          lang: 'vi',
          version: ver,
          versionLast: last,
          sourceCodeUrl: url ?? 'https://example.invalid/$name/$ver.zip',
          itemType: ItemType.novel,
          additionalParams: VBookBridge.marker,
          repo: repo,
        );

    test('marks newer versionLast instead of installed version and retries when version changes', () async {
      final repo = Repo(
        name: 'kychi (vBook)',
        jsonUrl: 'https://raw.githubusercontent.com/kychitoge/vbook-ext/main/plugin.json',
      );
      final installedOldWithEncryptedUpdate = vbook('HHHTQ', '2.0.4', last: '3.0.4', repo: repo);
      final sameUpdate = vbook('HHHTQ', '3.0.4', last: '3.0.4', repo: repo);
      final nextUpdate = vbook('HHHTQ', '2.0.4', last: '3.0.5', repo: repo);

      expect(VBookBridge.targetVersionOf(installedOldWithEncryptedUpdate), '3.0.4');
      await VBookBridge.markEncrypted(installedOldWithEncryptedUpdate, repo: repo.jsonUrl);

      expect(VBookBridge.isKnownEncrypted(installedOldWithEncryptedUpdate, repo: repo.jsonUrl), isTrue);
      expect(VBookBridge.isKnownEncrypted(sameUpdate, repo: repo.jsonUrl), isTrue);
      expect(VBookBridge.isKnownEncrypted(nextUpdate, repo: repo.jsonUrl), isFalse);

      // Logging dedupe per session per (repo, name, version).
      expect(VBookBridge.noteEncryptedLogOnce(installedOldWithEncryptedUpdate, repo: repo.jsonUrl), isTrue);
      expect(VBookBridge.noteEncryptedLogOnce(sameUpdate, repo: repo.jsonUrl), isFalse);
      expect(VBookBridge.noteEncryptedLogOnce(nextUpdate, repo: repo.jsonUrl), isTrue);
    });

    test('YomiExtInstallLog writes VBookEncryptedException as warning, not error', () {
      final hako = vbook('Hako Novel', '13.0.4');
      YomiExtInstallLog.failed(hako, VBookEncryptedException('Hako Novel'));
      expect(logLines, hasLength(1));
      expect(logLines.single.$1, LogLevel.warning);
      expect(logLines.single.$2, contains('Hako Novel'));
    });
  });

  group('Item 3: Parallel repo refresh with per-repo timeout', () {
    test('uses shorter default index timeouts', () {
      expect(ExtensionStoreService.indexTimeout.inSeconds, lessThanOrEqualTo(12));
      expect(ExtensionStoreService.indexRetryTimeout.inSeconds, lessThanOrEqualTo(20));
    });

    test('fetches repos concurrently, isolates dead/slow repo, and preserves failure order', () async {
      final dead = Repo(name: 'm2k3a', jsonUrl: 'https://m2k3a.invalid/index.json');
      final fastA = Repo(name: 'fastA', jsonUrl: 'https://a.invalid/index.json');
      final fastB = Repo(name: 'fastB', jsonUrl: 'https://b.invalid/index.json');
      final bad = Repo(name: 'bad', jsonUrl: 'https://bad.invalid/index.json');

      var inFlight = 0;
      var maxInFlight = 0;

      final res = await refreshExtensionReposDetailed(
        [dead, fastA, fastB, bad],
        (repo) async {
          inFlight++;
          if (inFlight > maxInFlight) maxInFlight = inFlight;
          try {
            if (repo == dead) {
              await Future<void>.delayed(const Duration(seconds: 5));
            } else if (repo == bad) {
              await Future<void>.delayed(const Duration(milliseconds: 20));
              throw const HttpException('Repository removed: HTTP 404');
            } else {
              await Future<void>.delayed(const Duration(milliseconds: 40));
            }
          } finally {
            inFlight--;
          }
        },
        maxConcurrency: 4,
        perRepoTimeout: const Duration(milliseconds: 150),
      );

      expect(maxInFlight, greaterThanOrEqualTo(2));
      expect(res.ok, 2);
      expect(res.failed, 2);
      expect(res.failures.map((f) => f.repoLabel).toList(), [
        'm2k3a (m2k3a.invalid)',
        'bad (bad.invalid)',
      ]);
      expect(res.failures[0].kind, RepoFailureKind.timeout);
      expect(res.failures[1].httpStatus, 404);
    });
  });

  group('Item 4: Replace restore preserves History for series outside Library', () {
    History hist(int id, {int? mangaId, int? chapterId, String? date = '1765600000000'}) =>
        History(
          id: id,
          itemType: ItemType.manga,
          mangaId: mangaId,
          chapterId: chapterId,
          date: date,
        );

    test('keeps backup and pre-existing outside-library rows without duplicates or wrong links', () {
      final restoredMangaIds = <int>{1};
      final chapterMap = <int, Chapter>{
        10: Chapter(id: 10, mangaId: 1, name: 'Ch 1'),
        // Reused chapter ID belonging to restored manga 1, NOT outside manga 99.
        20: Chapter(id: 20, mangaId: 1, name: 'Reused Ch'),
      };

      final selected = yhSelectHistoryForReplaceRestore(
        backupHistory: [
          hist(1, mangaId: 1, chapterId: 10), // in library with valid chapter
          hist(2, mangaId: 1, chapterId: 999), // in library, chapter lost (R-TB4)
          hist(3, mangaId: 2, chapterId: 20), // outside library, reused chapterId -> unlink
          hist(4, mangaId: 2, chapterId: 20), // duplicate (mangaId, chapterId)
          hist(5, mangaId: null, chapterId: null), // invalid orphan -> drop
          hist(6, mangaId: 3, chapterId: null, date: ''), // invalid date -> drop
        ],
        preExistingHistory: [
          hist(7, mangaId: 99, chapterId: 20), // outside library, reused chapterId -> keep unlinked
          hist(8, mangaId: 1, chapterId: 10), // in library -> replaced by backup
          hist(9, mangaId: 2, chapterId: 55), // backup already has mangaId 2 -> skip
          hist(3, mangaId: 88, chapterId: 66), // collides with backup id 3 -> skip
          hist(10, mangaId: 77, chapterId: null, date: 'invalid'), // invalid date -> drop
        ],
        chapterMap: chapterMap,
        restoredMangaIds: restoredMangaIds,
      );

      expect(selected.map((h) => h.id).toList(), [1, 2, 3, 7]);
      expect(selected[0].chapter.value?.id, 10);
      expect(selected[1].chapter.value, isNull);
      expect(selected[2].chapter.value, isNull);
      expect(selected[3].chapter.value, isNull);
    });
  });
}
