import 'dart:async';
import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/testing.dart';
import 'package:http_interceptor/http_interceptor.dart';
import 'package:mangayomi/models/manga.dart';
import 'package:mangayomi/models/settings.dart';
import 'package:mangayomi/models/source.dart';
import 'package:mangayomi/services/fetch_item_sources.dart';
import 'package:mangayomi/services/fetch_sources_list.dart';
import 'package:mangayomi/utils/log/logger.dart';
import 'package:mangayomi/yomihub/extensions/extension_update_all.dart';
import 'package:mangayomi/yomihub/extensions/repo_log_format.dart';
import 'package:mangayomi/yomihub/prefs/yomi_prefs.dart';

void main() {
  setUp(() {
    AppLogger.resetForTest(verboseMode: true);
    AppLogger.testLogSink = (_, __) {};
  });

  tearDown(() {
    AppLogger.resetForTest();
  });

  group('yh_074_update_all_real_throw_test (Issue #3 item 8)', () {
    test('runSingleSourceUpdate hits only source.repo and propagates TimeoutException for retry', () async {
      final repo = Repo(name: 'YomiHub', jsonUrl: 'https://example.invalid/repo/index.json');
      final other = Repo(name: 'Other', jsonUrl: 'https://example.invalid/other/index.json');
      final ext = Source()
        ..id = 10
        ..name = 'MotPhim'
        ..repo = repo;

      var calls = 0;
      var refreshAllCalled = false;

      final res = await YomiExtensionUpdateAll.runAll(
        [ext],
        (s) => YomiExtensionUpdateAll.runSingleSourceUpdate(
          targetRepo: s.repo,
          repos: [repo, other],
          fetchOne: (r) async {
            expect(r.jsonUrl, repo.jsonUrl);
            calls++;
            if (calls == 1) {
              throw YomiLoggedError(
                TimeoutException('timed out', const Duration(seconds: 35)),
              );
            }
          },
          refreshAll: (list, fn) async {
            refreshAllCalled = true;
            return (ok: 0, failures: const <RepoRefreshFailure>[]);
          },
        ),
        wait: (_) async {},
      );

      expect(refreshAllCalled, isFalse);
      expect(calls, 2);
      expect(res.succeeded, 1);
      expect(res.failed, 0);
      expect(res.retriedCount, 1);
    });

    test('runSingleSourceUpdate fallback throws TimeoutException when all repos fail with timeout', () async {
      final ext = Source()
        ..id = 20
        ..name = 'NoRepoExt';
      var attempts = 0;

      final res = await YomiExtensionUpdateAll.runAll(
        [ext],
        (s) => YomiExtensionUpdateAll.runSingleSourceUpdate(
          targetRepo: s.repo,
          repos: [Repo(name: 'R1', jsonUrl: 'https://example.invalid/r1.json')],
          fetchOne: (_) async {},
          refreshAll: (_, __) async {
            attempts++;
            return (
              ok: 0,
              failures: const [
                RepoRefreshFailure(
                  repoLabel: 'R1',
                  repoUrl: 'https://example.invalid/r1.json',
                  kind: RepoFailureKind.timeout,
                  shortReason: 'hết thời gian',
                ),
              ],
            );
          },
        ),
        wait: (_) async {},
      );

      expect(attempts, 3); // 1 initial + 2 retries
      expect(res.succeeded, 0);
      expect(res.failed, 1);
      expect(res.retriedCount, 2);
      expect(res.failedNames, ['NoRepoExt']);
    });

    test('kho hết giờ thật (fetchSourcesList) được thử lại 2 lần và báo thất bại', () async {
      TestWidgetsFlutterBinding.ensureInitialized();
      final temp = await Directory.systemTemp.createTemp('yh074-updall-');
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger.setMockMethodCallHandler(
        const MethodChannel('plugins.flutter.io/path_provider'),
        (_) async => temp.path,
      );
      await YomiPrefs.open();
      var requests = 0;
      final client = InterceptedClient.build(
        interceptors: const [],
        client: MockClient((_) async {
          requests++;
          throw TimeoutException('Future not completed', const Duration(seconds: 25));
        }),
      );
      final repo = Repo(name: 'YomiHub', jsonUrl: 'https://example.invalid/updall/index.json');
      final ext = Source()
        ..id = 30
        ..name = 'SlowExt'
        ..repo = repo;
      final waits = <Duration>[];
      final res = await YomiExtensionUpdateAll.runAll(
        [ext],
        (s) => YomiExtensionUpdateAll.runSingleSourceUpdate(
          targetRepo: s.repo,
          repos: [repo],
          fetchOne: (r) => fetchSourcesList(
            id: s.id,
            refresh: true,
            androidProxyServer: '',
            autoUpdateExtensions: false,
            itemType: ItemType.manga,
            repo: r,
            client: client,
            appVersion: '0.7.4',
          ),
          refreshAll: (list, fn) async {
            final r = await refreshExtensionReposDetailed(list, fn);
            return (ok: r.ok, failures: r.failures);
          },
        ),
        wait: (d) async => waits.add(d),
      );
      expect(requests, greaterThanOrEqualTo(3));
      expect(waits, hasLength(2));
      expect(res.succeeded, 0);
      expect(res.failedNames, ['SlowExt']);
    });

    test('màn Tiện ích dùng đường cập nhật không nuốt lỗi', () {
      final src = File('lib/modules/browse/extension/extension_screen.dart').readAsStringSync();
      final body = src.substring(src.indexOf('Future<void> _updateSource('));
      expect(body.substring(0, body.indexOf('@override')), contains('runSingleSourceUpdate('));
    });
  });
}
