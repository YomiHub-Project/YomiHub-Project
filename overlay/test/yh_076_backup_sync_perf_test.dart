// YomiHub 0.7.6 – Nhóm F: màn /backupSync không chặn luồng UI ở lần dựng đầu.
import 'dart:async';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:mangayomi/yomihub/backup/backup_dir_probe.dart';

String _readOverlay(String relPath) =>
    File(relPath).readAsStringSync().replaceAll('\r\n', '\n');

void main() {
  group('yhSafeDirExistsAsync', () {
    test('returns false for empty path without invoking probe', () async {
      var called = false;
      final exists = await yhSafeDirExistsAsync(
        '',
        exists: (_) async {
          called = true;
          return true;
        },
      );
      expect(exists, isFalse);
      expect(called, isFalse);
    });

    test('returns true/false from async probe without blocking', () async {
      expect(
        await yhSafeDirExistsAsync('/tmp/ok', exists: (_) async => true),
        isTrue,
      );
      expect(
        await yhSafeDirExistsAsync('/tmp/missing', exists: (_) async => false),
        isFalse,
      );
    });

    test('catches FileSystemException and returns false safely', () async {
      final exists = await yhSafeDirExistsAsync(
        r'F:\Backup & Sync\backup',
        exists: (_) async => throw FileSystemException(
          'Exists failed',
          r'F:\Backup & Sync\backup',
          const OSError('The device is not ready', 21),
        ),
      );
      expect(exists, isFalse);
    });

    test('falls back to raw path when normalized path throws', () async {
      final tried = <String>[];
      final exists = await yhSafeDirExistsAsync(
        r'C:\Backup\Title.',
        normalizePath: (p) => r'\\?\' + p,
        exists: (candidate) async {
          tried.add(candidate);
          if (candidate.startsWith(r'\\?\')) {
            throw const FileSystemException('Extended path rejected');
          }
          return true;
        },
      );
      expect(exists, isTrue);
      expect(tried, [r'\\?\C:\Backup\Title.', r'C:\Backup\Title.']);
    });
  });

  group('YhAsyncDirStatusCache', () {
    test('initial state is null (non-blocking), caches after async load', () async {
      var now = DateTime(2026, 12, 31, 10, 0, 0);
      final cache = YhAsyncDirStatusCache(
        ttl: const Duration(seconds: 60),
        now: () => now,
      );
      const path = '/storage/EC06B2A406B26F68/backup';

      expect(cache.cached(path), isNull);

      final completer = Completer<bool>();
      var calls = 0;
      final f1 = cache.check(
        path,
        exists: (_) {
          calls++;
          return completer.future;
        },
      );
      final f2 = cache.check(
        path,
        exists: (_) {
          calls++;
          return Future<bool>.value(true);
        },
      );
      expect(calls, 1);
      expect(cache.inFlightCount, 1);
      expect(cache.cached(path), isNull);

      completer.complete(false);
      expect(await f1, isFalse);
      expect(await f2, isFalse);
      expect(cache.inFlightCount, 0);
      expect(cache.cached(path), isFalse);

      // Cached hit avoids another I/O probe before TTL expiry.
      final f3 = await cache.check(
        path,
        exists: (_) async {
          calls++;
          return true;
        },
      );
      expect(f3, isFalse);
      expect(calls, 1);

      // After TTL expiry, cache returns null and probes again.
      now = now.add(const Duration(seconds: 61));
      expect(cache.cached(path), isNull);
      final f4 = await cache.check(
        path,
        exists: (_) async {
          calls++;
          return true;
        },
      );
      expect(f4, isTrue);
      expect(calls, 2);
    });

    test('invalidate discards stale in-flight probe result', () async {
      final cache = YhAsyncDirStatusCache();
      const path = r'D:\YomiHub\backup';
      final stale = Completer<bool>();

      final oldFuture = cache.check(path, exists: (_) => stale.future);
      cache.invalidate(path);
      final fresh = await cache.check(path, exists: (_) async => true);
      expect(fresh, isTrue);

      stale.complete(false);
      await oldFuture;
      // Stale completion must not overwrite the fresh cached value.
      expect(cache.cached(path), isTrue);
    });

    test('error during async probe caches false instead of throwing', () async {
      final cache = YhAsyncDirStatusCache();
      const path = r'G:\Removed\backup';
      final result = await cache.check(
        path,
        exists: (_) async => throw const FileSystemException('Device removed'),
      );
      expect(result, isFalse);
      expect(cache.cached(path), isFalse);
    });
  });

  group('/backupSync source assertions (no blocking sync calls)', () {
    test('data_and_storage.dart keeps C.patch yhSafeDirExists on !backupSync '
        'and uses lazy ListView.builder + async probe on /backupSync', () {
      final src = _readOverlay(
        'lib/modules/more/data_and_storage/data_and_storage.dart',
      );
      // C.patch non-backupSync guard stays intact.
      expect(
        src,
        contains('final missingLocation = !backupSync &&'),
      );
      expect(src, contains('!yhSafeDirExists(downloadLocationState.\$2)'));

      // Unused providers are skipped on /backupSync.
      expect(
        src,
        contains("backupSync ? const ('', '') : ref.watch(downloadLocationStateProvider)"),
      );
      expect(src, contains('ListView.builder('));
      expect(src, contains('_BackupLocationSubtitle('));
      expect(src, contains('YhAsyncDirStatusCache.shared'));
      expect(src, contains('await automaticBackupDirectoryAsync('));

      // The backupSync builder section must not call yhSafeDirExists or *Sync.
      final bsStart = src.indexOf('Widget _buildBackupSyncList(');
      expect(bsStart, greaterThan(-1));
      final bsSection = src.substring(bsStart);
      expect(bsSection, isNot(contains('yhSafeDirExists(')));
      expect(bsSection, isNot(contains('existsSync(')));
      expect(bsSection, isNot(contains('statSync(')));
      expect(bsSection, isNot(contains('listSync(')));
      expect(bsSection, isNot(contains('readAsStringSync(')));
      expect(bsSection, isNot(contains('readAsBytesSync(')));
      expect(bsSection, isNot(contains('lengthSync(')));
      expect(bsSection, isNot(contains('countSync(')));
      expect(bsSection, isNot(contains('findAllSync(')));
      expect(bsSection, isNot(contains('getSync(')));
    });

    test('unified_restore.dart preloads installed sources once async and uses '
        'ListView.builder in conflict dialogs', () {
      final src = _readOverlay(
        'lib/modules/more/data_and_storage/widgets/unified_restore.dart',
      );
      expect(src, contains('await installedSourcesByTypeAsync('));
      expect(src, contains('await currentFavoriteMangaCountAsync()'));
      expect(src, isNot(contains('installedSourcesFor(')));
      expect(src, isNot(contains('currentFavoriteMangaCount()')));
      expect(
        'ListView.builder('.allMatches(src).length,
        greaterThanOrEqualTo(2),
      );
    });

    test('backup_decoder.dart avoids openSync/readSync/closeSync', () {
      final src = _readOverlay(
        'lib/modules/more/data_and_storage/providers/backup_decoder.dart',
      );
      expect(src, isNot(contains('openSync(')));
      expect(src, isNot(contains('readSync(')));
      expect(src, isNot(contains('closeSync(')));
      expect(src, contains('await File(path).open()'));
    });

    test('auto_backup.dart uses yhSafeDirExists in sync check and async check '
        'in _checkAndBackup', () {
      final src = _readOverlay(
        'lib/modules/more/data_and_storage/providers/auto_backup.dart',
      );
      expect(src, isNot(contains('.existsSync()')));
      expect(src, contains('yhSafeDirExists('));
      expect(src, contains('await _isUsableBackupLocationAsync('));
      expect(src, contains('await automaticBackupDirectoryAsync('));
    });

    test('backup_format.dart preview methods use async category/source reads', () {
      final src = _readOverlay(
        'lib/modules/more/data_and_storage/providers/backup_format.dart',
      );
      expect(src, contains('Future<Map<ItemType, List<Source>>> installedSourcesByTypeAsync('));
      expect(src, contains('Future<int> currentFavoriteMangaCountAsync()'));
      final tachiStart = src.indexOf('Future<TachiBkImportPreview?> previewTachiBkImport(');
      final tachiEnd = src.indexOf('List<Source> installedSourcesFor(');
      final tachiSlice = src.substring(tachiStart, tachiEnd);
      expect(tachiSlice, isNot(contains('categoryRepository\n      .getAll()')));
      expect(tachiSlice, isNot(contains('sourceRepository\n      .getAll()')));
      expect(tachiSlice, contains('await categoryRepository.getAllAsync()'));
      expect(tachiSlice, contains('await sourceRepository.getAllAsync()'));

      final mgyStart = src.indexOf('Future<TachiBkImportPreview> previewMangayomiBackup(');
      final mgyEnd = src.indexOf('int currentFavoriteMangaCount()');
      final mgySlice = src.substring(mgyStart, mgyEnd);
      expect(mgySlice, isNot(contains('categoryRepository\n      .getAll()')));
      expect(mgySlice, isNot(contains('sourceRepository\n      .getAll()')));
      expect(mgySlice, contains('await categoryRepository.getAllAsync()'));
      expect(mgySlice, contains('await sourceRepository.getAllAsync()'));
    });
  });
}
