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
    temp = await Directory.systemTemp.createTemp('yomihub-072-suwayomi-inv-');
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

  group('0.7.2 Suwayomi / invalid repository index handling', () {
    test('corrupt JSON counts 1 strike per fetch (no double-strike) and skips after 2 failures', () async {
      const url = 'https://example.invalid/suwayomi-corrupt/index.json';
      var requests = 0;
      final client = _mockHttp((_) async {
        requests++;
        return http.Response('{not valid json', 200);
      });

      await expectLater(
        fetchSourcesList(
          refresh: true,
          androidProxyServer: '',
          autoUpdateExtensions: false,
          itemType: ItemType.manga,
          repo: Repo(name: 'Suwayomi1', jsonUrl: url),
          client: client,
          appVersion: '0.7.2',
        ),
        throwsA(isA<YomiLoggedError>()),
      );
      expect(requests, 1);
      expect(YomiDeadRepos.strikes(url), 1);
      expect(YomiDeadRepos.shouldSkip(url), isFalse);

      await expectLater(
        fetchSourcesList(
          refresh: true,
          androidProxyServer: '',
          autoUpdateExtensions: false,
          itemType: ItemType.manga,
          repo: Repo(name: 'Suwayomi1', jsonUrl: url),
          client: client,
          appVersion: '0.7.2',
        ),
        throwsA(isA<YomiLoggedError>()),
      );
      expect(requests, 2);
      expect(YomiDeadRepos.strikes(url), 2);
      expect(YomiDeadRepos.codeOf(url), YomiDeadRepos.invalidFormatCode);
      expect(YomiDeadRepos.shouldSkip(url), isTrue);

      // 3rd call is skipped without network request
      await expectLater(
        fetchSourcesList(
          refresh: true,
          androidProxyServer: '',
          autoUpdateExtensions: false,
          itemType: ItemType.anime,
          repo: Repo(name: 'Suwayomi1', jsonUrl: url),
          client: client,
          appVersion: '0.7.2',
        ),
        throwsA(isA<YomiLoggedError>()),
      );
      expect(requests, 2);
      expect(logs.where((e) => e.$1 == LogLevel.error), isEmpty);
    });

    test('unrecognized JSON object & plain-text non-JSON fail once per call without double fetch', () async {
      const mapUrl = 'https://example.invalid/suwayomi-map/index.json';
      const txtUrl = 'https://example.invalid/suwayomi-txt/index.json';
      final hits = <String, int>{};
      final client = _mockHttp((req) async {
        final u = req.url.toString();
        hits[u] = (hits[u] ?? 0) + 1;
        if (u == mapUrl) return http.Response('{"status": "not a store"}', 200);
        return http.Response('plain text not json or protobuf', 200);
      });

      for (var i = 0; i < 2; i++) {
        await expectLater(
          fetchSourcesList(
            refresh: true,
            androidProxyServer: '',
            autoUpdateExtensions: false,
            itemType: ItemType.manga,
            repo: Repo(name: 'MapBad', jsonUrl: mapUrl),
            client: client,
            appVersion: '0.7.2',
          ),
          throwsA(isA<YomiLoggedError>()),
        );
        await expectLater(
          fetchSourcesList(
            refresh: true,
            androidProxyServer: '',
            autoUpdateExtensions: false,
            itemType: ItemType.manga,
            repo: Repo(name: 'TxtBad', jsonUrl: txtUrl),
            client: client,
            appVersion: '0.7.2',
          ),
          throwsA(isA<YomiLoggedError>()),
        );
      }

      expect(hits[mapUrl], 2);
      expect(hits[txtUrl], 2);
      expect(YomiDeadRepos.shouldSkip(mapUrl), isTrue);
      expect(YomiDeadRepos.shouldSkip(txtUrl), isTrue);
    });

    test('multiple skipped invalid-format repos emit at most 1 summary INFO line per session', () async {
      final urls = [
        'https://example.invalid/s1/index.json',
        'https://example.invalid/s2/index.json',
        'https://example.invalid/s3/index.json',
      ];
      for (final u in urls) {
        await YomiDeadRepos.markInvalid(u);
        await YomiDeadRepos.markInvalid(u);
      }

      for (final u in urls) {
        await expectLater(
          fetchSourcesList(
            refresh: true,
            androidProxyServer: '',
            autoUpdateExtensions: false,
            itemType: ItemType.manga,
            repo: Repo(name: 'Invalid', jsonUrl: u),
            appVersion: '0.7.2',
          ),
          throwsA(isA<YomiLoggedError>()),
        );
      }

      expect(YomiDeadRepos.skippedInvalidCountThisSession, 3);
      expect(logs.length, 1);
      expect(logs.single.$1, LogLevel.info);
      expect(logs.single.$2, contains('chỉ mục không hợp lệ'));
      expect(logs.where((e) => e.$1 == LogLevel.error), isEmpty);
    });
  });
}
