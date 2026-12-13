import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:http_interceptor/http_interceptor.dart';
import 'package:mangayomi/models/manga.dart';
import 'package:mangayomi/models/settings.dart';
import 'package:mangayomi/services/extension_store_service.dart';
import 'package:mangayomi/services/fetch_sources_list.dart';
import 'package:mangayomi/utils/log/logger.dart';
import 'package:mangayomi/yomihub/prefs/yomi_prefs.dart';
import 'package:mangayomi/yomihub/repos/dead_repos.dart';

InterceptedClient _mockHttp(Future<http.Response> Function(http.Request) h) =>
    InterceptedClient.build(interceptors: const [], client: MockClient(h));

void main() {
  late Directory temp;
  final logs = <(LogLevel, String)>[];

  setUpAll(() async {
    TestWidgetsFlutterBinding.ensureInitialized();
    temp = await Directory.systemTemp.createTemp('yomihub-071-dead-repo-');
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(
          const MethodChannel('plugins.flutter.io/path_provider'),
          (_) async => temp.path,
        );
    await YomiPrefs.open();
  });

  tearDownAll(() async {
    AppLogger.resetForTest();
    try {
      if (await temp.exists()) await temp.delete(recursive: true);
    } on FileSystemException catch (_) {}
  });

  setUp(() async {
    logs.clear();
    AppLogger.resetForTest(verboseMode: true);
    AppLogger.testLogSink = (level, msg) => logs.add((level, msg));
    YomiDeadRepos.resetSessionLogsForTest();
    ExtensionStoreService.lastFailure.clear();
    ExtensionStoreService.indexTimeout = const Duration(milliseconds: 200);
    ExtensionStoreService.indexRetryTimeout = const Duration(milliseconds: 400);
    await YomiPrefs.set('deadRepos068', <String, dynamic>{});
  });

  group('0.7.1 Dead & invalid repository handling', () {
    test('FormatException & HTTP 403/400 log WARNING via logOnce (0 ERROR, no stack)', () async {
      const badJsonUrl = 'https://example.invalid/suwayomi/index.min.json';
      const http403Url = 'https://example.invalid/hollow/index.min.json';
      final client = _mockHttp((req) async {
        if (req.url.toString() == http403Url) {
          return http.Response('Forbidden', 403);
        }
        return http.Response('{"not_a_store": true}', 200);
      });

      for (var i = 0; i < 3; i++) {
        await expectLater(
          fetchSourcesList(
            refresh: true,
            androidProxyServer: '',
            autoUpdateExtensions: false,
            itemType: ItemType.manga,
            repo: Repo(name: 'Bad', jsonUrl: badJsonUrl),
            client: client,
            appVersion: '0.7.1',
          ),
          throwsA(isA<YomiLoggedError>()),
        );
        await expectLater(
          fetchSourcesList(
            refresh: true,
            androidProxyServer: '',
            autoUpdateExtensions: false,
            itemType: ItemType.manga,
            repo: Repo(name: 'Forbidden', jsonUrl: http403Url),
            client: client,
            appVersion: '0.7.1',
          ),
          throwsA(isA<YomiLoggedError>()),
        );
      }

      expect(logs.where((e) => e.$1 == LogLevel.error), isEmpty);
      expect(YomiDeadRepos.shouldSkip(badJsonUrl), isTrue);
      expect(YomiDeadRepos.codeOf(badJsonUrl), YomiDeadRepos.invalidFormatCode);
      expect(YomiDeadRepos.uiStatusHint(badJsonUrl), isNotNull);
    });

    test('Unexpected character in JSON marks invalid format after repeat without ERROR', () async {
      const brokenUrl = 'https://example.invalid/evamirion/plugin.json';
      final client = _mockHttp(
        (_) async => http.Response('{\n  "data": [\n    @bad_token\n  ]\n}', 200),
      );

      for (var i = 0; i < 2; i++) {
        await expectLater(
          fetchSourcesList(
            refresh: true,
            androidProxyServer: '',
            autoUpdateExtensions: false,
            itemType: ItemType.novel,
            repo: Repo(name: 'Evamirion', jsonUrl: brokenUrl),
            client: client,
            appVersion: '0.7.1',
          ),
          throwsA(isA<YomiLoggedError>()),
        );
      }

      expect(logs.where((e) => e.$1 == LogLevel.error), isEmpty);
      expect(YomiDeadRepos.strikes(brokenUrl), greaterThanOrEqualTo(2));
      expect(YomiDeadRepos.shouldSkip(brokenUrl), isTrue);
    });

    test('m2k3a 404 rechecks after 3 days and suggests removal once per session', () async {
      const m2k3a = 'https://raw.githubusercontent.com/m2k3a/mangayomi-extensions/refs/heads/main/index.json';
      final t0 = DateTime(2026, 12, 10);
      await YomiDeadRepos.markGone(m2k3a, 404, now: t0);
      await YomiDeadRepos.markGone(m2k3a, 404, now: t0);

      expect(YomiDeadRepos.shouldSkip(m2k3a, now: t0.add(const Duration(days: 2))), isTrue);
      expect(YomiDeadRepos.shouldSkip(m2k3a, now: t0.add(const Duration(days: 4))), isFalse);
      expect(YomiDeadRepos.uiStatusHint(m2k3a), contains('HTTP 404'));

      YomiDeadRepos.suggestRemovalOnce(m2k3a, invalid: false);
      YomiDeadRepos.suggestRemovalOnce(m2k3a, invalid: false);
      final suggestLogs = logs.where((e) => e.$2.contains('Gợi ý xoá kho')).toList();
      expect(suggestLogs.length, 1);
      expect(suggestLogs.single.$1, LogLevel.info);
    });
  });
}
