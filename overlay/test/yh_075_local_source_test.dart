import 'dart:async';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:mangayomi/yomihub/library/local_source_refresh.dart';

void main() {
  group('LocalSourceAccessState', () {
    test('distinguishes Android missing permission from empty folder', () {
      const denied = LocalSourceAccessState(
        isAndroid: true,
        storagePermissionGranted: false,
      );
      expect(denied.needsPermission, isTrue);
      expect(
        denied.emptyReason(hasItems: false),
        LocalSourceEmptyReason.permissionDenied,
      );
      expect(
        denied.emptyReason(hasItems: true),
        LocalSourceEmptyReason.none,
      );

      const grantedEmpty = LocalSourceAccessState(
        isAndroid: true,
        storagePermissionGranted: true,
      );
      expect(grantedEmpty.needsPermission, isFalse);
      expect(
        grantedEmpty.emptyReason(hasItems: false),
        LocalSourceEmptyReason.empty,
      );
    });

    test('reports folderDenied when permission is granted but folder failed', () {
      const state = LocalSourceAccessState(
        isAndroid: true,
        storagePermissionGranted: true,
        deniedFolders: ['/storage/emulated/0/Download/Comics'],
      );
      expect(state.needsPermission, isTrue);
      expect(state.hasDeniedFolders, isTrue);
      expect(
        state.emptyReason(hasItems: false),
        LocalSourceEmptyReason.folderDenied,
      );
      expect(
        state.emptyReason(hasItems: true),
        LocalSourceEmptyReason.none,
      );
    });

    test('non-Android without denied folders treats empty list as empty', () {
      const state = LocalSourceAccessState(
        isAndroid: false,
        storagePermissionGranted: false,
      );
      expect(state.needsPermission, isFalse);
      expect(
        state.emptyReason(hasItems: false),
        LocalSourceEmptyReason.empty,
      );
    });
  });

  group('isPermissionDeniedError', () {
    test('detects PathAccessException and EACCES/EPERM/Windows access denied', () {
      expect(
        isPermissionDeniedError(
          const PathAccessException(
            '/storage/emulated/0/YomiHub/local',
            OSError('Permission denied', 13),
          ),
        ),
        isTrue,
      );
      expect(
        isPermissionDeniedError(
          const FileSystemException(
            'Cannot list',
            '/sdcard/local',
            OSError('Operation not permitted', 1),
          ),
        ),
        isTrue,
      );
      expect(
        isPermissionDeniedError(
          const FileSystemException('Access is denied', r'C:\locked'),
        ),
        isTrue,
      );
    });

    test('ignores non-permission errors and null', () {
      expect(isPermissionDeniedError(null), isFalse);
      expect(
        isPermissionDeniedError(
          const FileSystemException(
            'Not found',
            '/storage/emulated/0/missing',
            OSError('No such file or directory', 2),
          ),
        ),
        isFalse,
      );
      expect(isPermissionDeniedError(StateError('unexpected')), isFalse);
    });
  });

  group('LocalSourceRefreshGate', () {
    test('debounces non-forced refreshes and allows forced refresh', () async {
      var now = DateTime(2026, 12, 28, 9, 0, 0);
      final gate = LocalSourceRefreshGate();
      var runs = 0;

      final first = await gate.run(
        () async => runs++,
        clock: () => now,
      );
      expect(first, isTrue);
      expect(runs, 1);

      now = now.add(const Duration(milliseconds: 300));
      final skipped = await gate.run(
        () async => runs++,
        clock: () => now,
      );
      expect(skipped, isFalse);
      expect(runs, 1);

      final forced = await gate.run(
        () async => runs++,
        force: true,
        clock: () => now,
      );
      expect(forced, isTrue);
      expect(runs, 2);

      now = now.add(const Duration(seconds: 2));
      final afterInterval = await gate.run(
        () async => runs++,
        clock: () => now,
      );
      expect(afterInterval, isTrue);
      expect(runs, 3);
      expect(gate.completedRuns, 3);
    });

    test('coalesces a forced refresh requested while a scan is in flight', () async {
      final gate = LocalSourceRefreshGate();
      final blocker = Completer<void>();
      var runs = 0;

      final active = gate.run(() async {
        runs++;
        if (runs == 1) await blocker.future;
      });
      await Future<void>.delayed(Duration.zero);
      expect(gate.inFlight, isTrue);

      final queued = await gate.run(() async => runs++, force: true);
      expect(queued, isFalse);
      expect(gate.hasPending, isTrue);

      blocker.complete();
      expect(await active, isTrue);
      expect(runs, 2);
      expect(gate.inFlight, isFalse);
      expect(gate.hasPending, isFalse);
    });
  });

  group('localSourcePage & wiring checks', () {
    test('local_source_page computes hasNextPage from page size', () {
      final src = File('lib/services/local_source_page.dart').readAsStringSync();
      expect(src, contains('hasNextPage: result.length >= localSourcePageSize'));
    });

    test('manga_home_screen observes resume, route return, and clears stale list', () {
      final src = File('lib/modules/manga/home/manga_home_screen.dart')
          .readAsStringSync();
      expect(src, contains('WidgetsBindingObserver, RouteAware'));
      expect(src, contains('didPopNext()'));
      expect(src, contains('AppLifecycleState.resumed'));
      expect(src, contains('_mangaList.clear();'));
      expect(src, contains('RefreshIndicator('));
      expect(src, contains('localLibraryScanVersion'));
    });
  });
}
