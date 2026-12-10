// YomiHub 0.7.0 – Suwayomi index.min.json -> index.json sibling & invalid index handling (log 0.6.9 ×14).
import 'dart:convert';
import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:http_interceptor/http_interceptor.dart';
import 'package:mangayomi/models/manga.dart';
import 'package:mangayomi/models/source.dart';
import 'package:mangayomi/services/extension_store_service.dart';
import 'package:mangayomi/yomihub/prefs/yomi_prefs.dart';
import 'package:mangayomi/yomihub/repos/dead_repos.dart';

InterceptedClient _client(Future<http.Response> Function(http.Request) h) =>
    InterceptedClient.build(interceptors: const [], client: MockClient(h));

const _suwayomiIndexJson = '''
{
  "name": "Suwayomi",
  "badgeLabel": "Suwayomi",
  "signingKey": "263228f0827ca0b66e8aad8eba50d71c0f13927fe6912520f8a05f19667283bc",
  "contact": {
    "website": "https://github.com/Suwayomi/tachiyomi-extension/issues",
    "discord": "https://discord.gg/DDZdqZWaHA"
  },
  "extensionList": {
    "extensions": [
      {
        "name": "Suwayomi",
        "packageName": "eu.kanade.tachiyomi.extension.all.tachidesk",
        "resources": {
          "apkUrl": "https://github.com/Suwayomi/tachiyomi-extension/releases/download/9edc7a6/tachiyomi-all.tachidesk-v1.6.33.apk",
          "iconUrl": "https://cdn.jsdelivr.net/gh/suwayomi/tachiyomi-extension@main/src/all/tachidesk/res/mipmap-xhdpi/ic_launcher.png"
        },
        "extensionLib": "1.6",
        "versionCode": "106033",
        "versionName": "1.6.33",
        "contentWarning": "CONTENT_WARNING_SAFE",
        "sources": [
          {
            "id": "3100117499901280806",
            "name": "Suwayomi",
            "language": "all",
            "homeUrl": "https://127.0.0.1:4567"
          }
        ]
      }
    ]
  }
}
''';

void main() {
  late Directory temp;

  setUpAll(() async {
    TestWidgetsFlutterBinding.ensureInitialized();
    temp = await Directory.systemTemp.createTemp('yomihub-070-suwayomi-');
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(
          const MethodChannel('plugins.flutter.io/path_provider'),
          (_) async => temp.path,
        );
    await YomiPrefs.open();
  });

  setUp(() async {
    ExtensionStoreService.lastFailure.clear();
    ExtensionStoreService.indexTimeout = const Duration(milliseconds: 200);
    ExtensionStoreService.indexRetryTimeout = const Duration(milliseconds: 400);
    await YomiPrefs.set('deadRepos068', <String, dynamic>{});
  });

  group('0.7.0 Suwayomi index.min.json sibling & invalid index handling', () {
    test('siblingIndexUrl swaps index.min.json <-> index.json with query preserved', () {
      expect(
        ExtensionStoreService.siblingIndexUrl(
          'https://raw.githubusercontent.com/Suwayomi/tachiyomi-extension/repo/index.min.json',
        ),
        'https://raw.githubusercontent.com/Suwayomi/tachiyomi-extension/repo/index.json',
      );
      expect(
        ExtensionStoreService.siblingIndexUrl('https://x.org/repo/index.json?v=1'),
        'https://x.org/repo/index.min.json?v=1',
      );
      expect(
        ExtensionStoreService.siblingIndexUrl('https://x.org/repo/index.pb'),
        isNull,
      );
    });

    test('fetchStore falls back from 404 index.min.json to index.json and parses Suwayomi store', () async {
      const url = 'https://raw.githubusercontent.com/Suwayomi/tachiyomi-extension/repo/index.min.json';
      final requested = <String>[];
      final res = await ExtensionStoreService.fetchStore(
        url,
        _client((req) async {
          requested.add(req.url.toString());
          if (req.url.path.endsWith('/index.min.json')) {
            return http.Response('404: Not Found', 404);
          }
          if (req.url.path.endsWith('/index.json')) {
            return http.Response(_suwayomiIndexJson, 200);
          }
          return http.Response('unexpected', 500);
        }),
      );

      expect(requested, [
        url,
        'https://raw.githubusercontent.com/Suwayomi/tachiyomi-extension/repo/index.json',
      ]);
      expect(res, isNotNull);
      expect(res!.name, 'Suwayomi');
      expect(res.sources.length, 1);
      final src = res.sources.first;
      expect(src.name, 'Suwayomi');
      expect(src.lang, 'all');
      expect(src.itemType, ItemType.manga);
      expect(src.sourceCodeLanguage, SourceCodeLanguage.mihon);
      expect(src.isNsfw, isFalse);
      expect(ExtensionStoreService.lastFailure.containsKey(url), isFalse);
    });

    test('isRecognizedStoreMap & parseJsonMap accept valid Map stores and reject error Maps', () async {
      final suwayomiMap = jsonDecode(_suwayomiIndexJson) as Map<String, dynamic>;
      expect(ExtensionStoreService.isRecognizedStoreMap(suwayomiMap), isTrue);
      final parsed = await ExtensionStoreService.parseJsonMap(
        'https://raw.githubusercontent.com/Suwayomi/tachiyomi-extension/repo/index.json',
        suwayomiMap,
        _client((_) async => http.Response('', 404)),
      );
      expect(parsed, isNotNull);
      expect(parsed!.sources.length, 1);

      expect(
        ExtensionStoreService.isRecognizedStoreMap({'error': 'not found'}),
        isFalse,
      );
      expect(
        ExtensionStoreService.isRecognizedStoreMap({'sources': const []}),
        isTrue,
      );
    });

    test('YomiDeadRepos remembers repeated invalid format repos and clears on recovery', () async {
      const badUrl = 'https://example.org/broken/index.min.json';
      final t0 = DateTime(2026, 12, 10, 12, 0);

      expect(YomiDeadRepos.shouldSkip(badUrl, now: t0), isFalse);
      await YomiDeadRepos.markInvalid(badUrl, now: t0);
      expect(YomiDeadRepos.strikes(badUrl), 1);
      expect(YomiDeadRepos.codeOf(badUrl), YomiDeadRepos.invalidFormatCode);
      expect(YomiDeadRepos.shouldSkip(badUrl, now: t0), isFalse);

      await YomiDeadRepos.markInvalid(badUrl, now: t0);
      expect(YomiDeadRepos.strikes(badUrl), 2);
      expect(YomiDeadRepos.shouldSkip(badUrl, now: t0.add(const Duration(hours: 1))), isTrue);
      expect(YomiDeadRepos.shouldSkip(badUrl, now: t0.add(const Duration(days: 4))), isFalse);

      await YomiDeadRepos.markAlive(badUrl);
      expect(YomiDeadRepos.strikes(badUrl), 0);
      expect(YomiDeadRepos.shouldSkip(badUrl, now: t0), isFalse);
    });

    test('fetch_sources_list.dart logs FormatException once as warning without stack trace', () {
      final src = File('lib/services/fetch_sources_list.dart')
          .readAsStringSync()
          .replaceAll('\r\n', '\n');
      expect(src, contains('else if (e is FormatException)'));
      expect(src, contains("AppLogger.logOnce(\n          'repo-fmt:\$url',"));
      expect(src, contains('logLevel: LogLevel.warning,'));
      expect(src, contains('YomiDeadRepos.markInvalid(url)'));
      expect(src, contains('ExtensionStoreService.isRecognizedStoreMap'));
      expect(src, contains('ExtensionStoreService.parseJsonMap'));
      expect(src, contains('YomiDeadRepos.invalidFormatCode'));
    });
  });
}
