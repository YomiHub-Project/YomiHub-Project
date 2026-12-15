// YomiHub 0.7.0 (A3) – phân loại lỗi mạng tiện ích (kể cả statusCode: 500 từ bridge)
// và gom log lỗi kho / mạng tiện ích tối đa 1 dòng WARNING/INFO mỗi phiên.
import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:http_interceptor/http_interceptor.dart';
import 'package:mangayomi/models/manga.dart';
import 'package:mangayomi/models/settings.dart';
import 'package:mangayomi/models/source.dart';
import 'package:mangayomi/services/extension_store_service.dart';
import 'package:mangayomi/services/fetch_sources_list.dart';
import 'package:mangayomi/services/isolate_service.dart';
import 'package:mangayomi/utils/log/logger.dart';
import 'package:mangayomi/yomihub/extensions/ext_errors.dart';
import 'package:mangayomi/yomihub/prefs/yomi_prefs.dart';
import 'package:mangayomi/yomihub/repos/dead_repos.dart';

InterceptedClient _mockHttp(Future<http.Response> Function(http.Request) h) =>
    InterceptedClient.build(interceptors: const [], client: MockClient(h));

Source _source({
  required int id,
  required String name,
  required SourceCodeLanguage engine,
  String lang = 'vi',
  String version = '1.0.0',
  String? repoName,
  String? repoUrl,
}) {
  return Source(
    id: id,
    name: name,
    lang: lang,
    version: version,
    repo: repoUrl == null ? null : Repo(name: repoName, jsonUrl: repoUrl),
  )..sourceCodeLanguage = engine;
}

void main() {
  late Directory temp;
  final logs = <(LogLevel, String)>[];

  setUpAll(() async {
    TestWidgetsFlutterBinding.ensureInitialized();
    temp = await Directory.systemTemp.createTemp('yomihub-070-log-dedup-');
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(
          const MethodChannel('plugins.flutter.io/path_provider'),
          (_) async => temp.path,
        );
    await YomiPrefs.open();
  });

  tearDownAll(() async {
    AppLogger.resetForTest();
    // Windows: Hive still holds the box files open – leave the temp folder.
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

  test('daily gate keeps and persists a newer in-memory timestamp', () async {
    final now = DateTime(2026, 12, 15, 9);
    expect(YomiDeadRepos.consumeDailyDeadLog(now: now), isTrue);
    // Simulates preferences opening after the first warning with an older value.
    await YomiPrefs.set('deadRepos068', {
      '__lastDeadLogAt__': now.subtract(const Duration(days: 2)).millisecondsSinceEpoch,
    });
    expect(YomiDeadRepos.consumeDailyDeadLog(now: now.add(const Duration(minutes: 1))), isFalse);
    final saved = YomiPrefs.get<Map>('deadRepos068', const {});
    expect(saved['__lastDeadLogAt__'], now.millisecondsSinceEpoch);
  });

  group('A3 – phân loại lỗi mạng tiện ích (bao gồm APK bridge statusCode: 500)', () {
    test('các mẫu lỗi mạng chuẩn (IPv6/IPv4, AVSub, timeout, DNS, TLS, closed, abort) đều là mạng', () {
      const cases = [
        'Failed to connect to cuutruyen.net/[2606:4700:3035::6815:2850]:443 \n\n\nstatusCode: 500',
        'Failed to connect to cuutruyen.net/104.21.1.2:443 \n\n\nstatusCode: 500',
        'Error: Không thể kết nối đến máy chủ AnimeVietsub sau khi thử các tên miền dự phòng: HTTP lỗi\n    at _e (<eval>:22:7092)',
        'Connection timed out \n\n\nstatusCode: 500',
        'Unable to resolve host "truyenggvn.com" \n\n\nstatusCode: 500',
        'tls handshake eof \n\n\nstatusCode: 500',
        'connection closed \n\n\nstatusCode: 500',
        'Software caused connection abort \n\n\nstatusCode: 500',
      ];

      for (final err in cases) {
        expect(YomiExtErrors.isNetworkError(err), isTrue, reason: err);
        final short = YomiExtErrors.short(err);
        expect(short, isNot(contains('statusCode: 500')), reason: err);
        expect(short, isNot(contains('at _e (<eval>')), reason: err);
        final classified = AppLogger.classifyMessage(
          'Extension "Test" (id: 1, v1.0, vi, engine: mihon, repo: R) getPopular 1: $short',
          LogLevel.warning,
        );
        expect(classified, startsWith('[Lỗi Mạng'), reason: classified);
        expect(classified, isNot(startsWith('[Lỗi Nguồn]')), reason: classified);
      }

      for (final nonNet in [
        'HTTP error 404',
        'Error: Kotatsu: . Status=500, URL=[https://example.com]',
        'Bad state: No element',
      ]) {
        expect(YomiExtErrors.isNetworkError(nonNet), isFalse, reason: nonNet);
      }
    });

    test('CuuTruyen IPv6 & AVSub lặp nhiều lần chỉ ghi tối đa 1 WARNING mỗi nguồn/phiên, 0 ERROR', () {
      final cuuTruyen = _source(
        id: 658301699,
        name: 'CuuTruyen',
        engine: SourceCodeLanguage.mihon,
        version: '1.6.3',
        repoName: 'Keiyoushi',
        repoUrl: 'https://github.com/keiyoushi/extensions/raw/repo/index.pb',
      );
      final avSub = _source(
        id: 920260010,
        name: 'AVSub – AnimeVietsub',
        engine: SourceCodeLanguage.javascript,
        version: '0.6.8',
        repoName: 'YomiHub Extension Repo',
        repoUrl: 'https://raw.githubusercontent.com/YomiHub-Project/YomiHub-Extension-Repo/main/repo/index.json',
      );
      final truyenGg = _source(
        id: 619345273,
        name: 'TruyenGGVN',
        engine: SourceCodeLanguage.mihon,
        version: '1.6.3',
      );
      final st = StackTrace.fromString('#0 mockStack');

      const cuuErr =
          'Failed to connect to cuutruyen.net/[2606:4700:3035::6815:2850]:443 \n\n\nstatusCode: 500';
      const avErr =
          'Error: Không thể kết nối đến máy chủ AnimeVietsub sau khi thử các tên miền dự phòng: HTTP lỗi\n    at _e (<eval>:22:7092)';

      // Gọi lặp lại qua nhiều phương thức trong cùng một phiên
      GetIsolateService.logFailure(cuuErr, st, source: cuuTruyen, serviceType: 'getPopular', page: 1);
      GetIsolateService.logFailure(cuuErr, st, source: cuuTruyen, serviceType: 'search', query: 'abc');
      GetIsolateService.logFailure(cuuErr, st, source: cuuTruyen, serviceType: 'getDetail', url: '/1');
      GetIsolateService.logFailure(cuuErr, st, source: cuuTruyen, serviceType: 'getPageList', url: '/c1');

      GetIsolateService.logFailure(avErr, st, source: avSub, serviceType: 'search', query: 'Slime');
      GetIsolateService.logFailure(avErr, st, source: avSub, serviceType: 'search', query: 'Yasei');
      GetIsolateService.logFailure(avErr, st, source: avSub, serviceType: 'getVideoList', url: '/ep1');

      GetIsolateService.logFailure(
        'Unable to resolve host "truyenggvn.com" \n\n\nstatusCode: 500',
        st,
        source: truyenGg,
        serviceType: 'getPopular',
        page: 1,
      );

      expect(logs.where((e) => e.$1 == LogLevel.error), isEmpty);
      expect(logs.where((e) => e.$2.contains('"CuuTruyen"')).length, 1);
      expect(logs.where((e) => e.$2.contains('"AVSub – AnimeVietsub"')).length, 1);
      expect(logs.where((e) => e.$2.contains('"TruyenGGVN"')).length, 1);
      for (final entry in logs) {
        expect(entry.$1, LogLevel.warning);
        expect(entry.$2, startsWith('[Lỗi Mạng] '));
        expect(entry.$2, isNot(contains('#0 mockStack')));
        expect(entry.$2, isNot(contains('statusCode: 500')));
        expect(entry.$2, isNot(contains('at _e (<eval>')));
      }
    });
  });

  group('A3 – gom log kho tiện ích (m2k3a 404/skip & FormatException)', () {
    test('kho m2k3a đã bỏ qua gọi lại nhiều lần chỉ ghi tối đa 1 INFO mỗi phiên', () async {
      const m2k3aUrl =
          'https://raw.githubusercontent.com/m2k3a/mangayomi-extensions/refs/heads/main/anime_index.json';
      await YomiDeadRepos.markGone(m2k3aUrl, 404);
      await YomiDeadRepos.markGone(m2k3aUrl, 404);
      expect(YomiDeadRepos.shouldSkip(m2k3aUrl), isTrue);

      final repo = Repo(name: 'm2k3a', jsonUrl: m2k3aUrl);
      for (final type in [ItemType.manga, ItemType.anime, ItemType.novel, ItemType.anime]) {
        await expectLater(
          fetchSourcesList(
            refresh: true,
            androidProxyServer: '',
            autoUpdateExtensions: false,
            itemType: type,
            repo: repo,
            appVersion: '0.7.0',
          ),
          throwsA(isA<YomiLoggedError>()),
        );
      }

      expect(logs.where((e) => e.$1 == LogLevel.error), isEmpty);
      expect(logs.length, 1);
      expect(logs.single.$1, LogLevel.info);
      expect(logs.single.$2, contains('[Kho tiện ích] Bỏ qua kho $m2k3aUrl'));

      // 0.7.3 (log 13–15/12): sang phiên mới TRONG CÙNG NGÀY không ghi lại
      // (tối đa 1 dòng/ngày – YomiDeadRepos.consumeDailyDeadLog)
      logs.clear();
      AppLogger.resetForTest(verboseMode: true);
      AppLogger.testLogSink = (level, msg) => logs.add((level, msg));
      YomiDeadRepos.resetSessionLogsForTest();

      await expectLater(
        fetchSourcesList(
          refresh: false,
          androidProxyServer: '',
          autoUpdateExtensions: false,
          itemType: ItemType.anime,
          repo: repo,
          appVersion: '0.7.0',
        ),
        throwsA(isA<YomiLoggedError>()),
      );
      expect(logs, isEmpty);
    });

    test('kho m2k3a 404 chuyển sang skip trong cùng phiên vẫn chỉ ghi tối đa 1 dòng', () async {
      const m2k3aUrl =
          'https://raw.githubusercontent.com/m2k3a/mangayomi-extensions/refs/heads/main/novel_index.json';
      final repo = Repo(name: 'm2k3a', jsonUrl: m2k3aUrl);
      final client = _mockHttp((_) async => http.Response('404 Not Found', 404));

      for (var i = 0; i < 4; i++) {
        await expectLater(
          fetchSourcesList(
            refresh: true,
            androidProxyServer: '',
            autoUpdateExtensions: false,
            itemType: ItemType.novel,
            repo: repo,
            client: client,
            appVersion: '0.7.0',
          ),
          throwsA(isA<YomiLoggedError>()),
        );
      }

      expect(YomiDeadRepos.shouldSkip(m2k3aUrl), isTrue);
      expect(logs.where((e) => e.$1 == LogLevel.error), isEmpty);
      expect(logs.length, 1);
      expect(logs.single.$1, LogLevel.warning);
      expect(logs.single.$2, contains('không còn tồn tại (HTTP 404)'));
    });

    test('FormatException của kho lặp nhiều lần chỉ ghi tối đa 1 WARNING/phiên và được ghi nhớ', () async {
      const badRepoUrl = 'https://example.org/broken/index.min.json';
      final repo = Repo(name: 'Broken Repo', jsonUrl: badRepoUrl);
      final client = _mockHttp((_) async => http.Response('{"error":"not a store"}', 200));

      for (var i = 0; i < 4; i++) {
        await expectLater(
          fetchSourcesList(
            refresh: true,
            androidProxyServer: '',
            autoUpdateExtensions: false,
            itemType: ItemType.manga,
            repo: repo,
            client: client,
            appVersion: '0.7.0',
          ),
          throwsA(isA<YomiLoggedError>()),
        );
      }

      expect(YomiDeadRepos.strikes(badRepoUrl), greaterThanOrEqualTo(2));
      expect(YomiDeadRepos.codeOf(badRepoUrl), YomiDeadRepos.invalidFormatCode);
      expect(YomiDeadRepos.shouldSkip(badRepoUrl), isTrue);
      expect(logs.where((e) => e.$1 == LogLevel.error), isEmpty);
      expect(logs.length, 1);
      expect(logs.single.$1, LogLevel.warning);
      expect(logs.single.$2, contains('không hợp lệ'));

      // Sang phiên mới, kho được bỏ qua với tối đa 1 dòng INFO
      logs.clear();
      AppLogger.resetForTest(verboseMode: true);
      AppLogger.testLogSink = (level, msg) => logs.add((level, msg));
      YomiDeadRepos.resetSessionLogsForTest();

      for (var i = 0; i < 3; i++) {
        await expectLater(
          fetchSourcesList(
            refresh: true,
            androidProxyServer: '',
            autoUpdateExtensions: false,
            itemType: ItemType.manga,
            repo: repo,
            client: client,
            appVersion: '0.7.0',
          ),
          throwsA(isA<YomiLoggedError>()),
        );
      }
      expect(logs.where((e) => e.$1 == LogLevel.error), isEmpty);
      expect(logs.length, 1);
      expect(logs.single.$1, LogLevel.info);
      expect(logs.single.$2, contains('chỉ mục không hợp lệ'));
    });

    test('JSON hỏng hoàn toàn trong ExtensionStoreService.fetchStore chỉ ghi 1 WARNING và markInvalid', () async {
      const corruptUrl = 'https://example.org/corrupt/index.json';
      final repo = Repo(name: 'Corrupt', jsonUrl: corruptUrl);
      final client = _mockHttp((_) async => http.Response('{not valid json at all', 200));

      for (var i = 0; i < 3; i++) {
        await expectLater(
          fetchSourcesList(
            refresh: true,
            androidProxyServer: '',
            autoUpdateExtensions: false,
            itemType: ItemType.manga,
            repo: repo,
            client: client,
            appVersion: '0.7.0',
          ),
          throwsA(isA<YomiLoggedError>()),
        );
      }

      expect(YomiDeadRepos.shouldSkip(corruptUrl), isTrue);
      expect(logs.where((e) => e.$1 == LogLevel.error), isEmpty);
      expect(logs.length, 1);
      expect(logs.single.$1, LogLevel.warning);
    });
  });
}
