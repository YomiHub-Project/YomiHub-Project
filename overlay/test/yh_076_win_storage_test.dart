import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:mangayomi/yomihub/library/download_index.dart';
import 'package:mangayomi/yomihub/player/resume_store.dart';

void main() {
  group('yhSafeDirExists', () {
    test('returns false instead of throwing on Windows errno 21', () {
      expect(
        yhSafeDirExists(
          r'F:\Backup & Sync\Backup Yomi Apps\downloads',
          windows: true,
          exists: (_) => throw FileSystemException(
            'Exists failed',
            r'F:\Backup & Sync\Backup Yomi Apps\downloads',
            const OSError('The device is not ready', 21),
          ),
        ),
        isFalse,
      );
    });

    test('returns underlying result for normal paths', () {
      expect(
        yhSafeDirExists(r'C:\Downloads', windows: true, exists: (_) => true),
        isTrue,
      );
      expect(
        yhSafeDirExists(r'C:\Missing', windows: true, exists: (_) => false),
        isFalse,
      );
    });

    test('yhMovedDrive skips drives throwing errno 21', () {
      final found = yhMovedDrive(
        r'F:\Backup\Apps',
        windows: true,
        exists: (d) {
          if (d.startsWith('F:')) {
            throw FileSystemException(
              'Exists failed',
              d,
              const OSError('The device is not ready', 21),
            );
          }
          return d == r'D:\Backup\Apps';
        },
      );
      expect(found, r'D:\Backup\Apps');
    });

    test('yhMovedDrive returns null when every drive throws errno 21', () {
      final found = yhMovedDrive(
        r'F:\Backup\Apps',
        windows: true,
        exists: (d) => throw FileSystemException(
          'Exists failed',
          d,
          const OSError('The device is not ready', 21),
        ),
      );
      expect(found, isNull);
    });
  });

  group('Windows extended path normalization', () {
    test('adds \\\\?\\ prefix for trailing dot folder from log 11', () {
      const path =
          r'G:\Backup & Sync\Backup Yomi Apps\downloads\downloads\Novel\Hako (Light Novel) (VI)\Cô bạn cùng lớp được yêu quý chỉ mỉm cười với tôi.';
      expect(yhNeedsWinExtendedPath(path, windows: true), isTrue);
      expect(yhWinExtendedPath(path, windows: true), r'\\?\' + path);
    });

    test('adds \\\\?\\ prefix for trailing space segment', () {
      const path = r'C:\Downloads\Novel\Title \Chapter 1';
      expect(yhNeedsWinExtendedPath(path, windows: true), isTrue);
      expect(yhWinExtendedPath(path, windows: true), r'\\?\' + path);
    });

    test('adds \\\\?\\ prefix for paths longer than 260 chars', () {
      final longSeg = 'a' * 100;
      final path = 'C:\\Downloads\\$longSeg\\$longSeg\\$longSeg';
      expect(path.length, greaterThan(260));
      expect(yhNeedsWinExtendedPath(path, windows: true), isTrue);
      expect(yhWinExtendedPath(path, windows: true), r'\\?\' + path);
    });

    test('uses \\\\?\\UNC\\ prefix for UNC paths', () {
      const unc = r'\\server\share\Novel\Title.';
      expect(yhNeedsWinExtendedPath(unc, windows: true), isTrue);
      expect(
        yhWinExtendedPath(unc, windows: true),
        r'\\?\UNC\server\share\Novel\Title.',
      );
    });

    test('converts forward slashes when prefixing on Windows', () {
      const path = 'C:/Downloads/Novel/Title.';
      expect(
        yhWinExtendedPath(path, windows: true),
        r'\\?\C:\Downloads\Novel\Title.',
      );
    });

    test('leaves normal, already-prefixed, relative, and non-Windows paths unchanged', () {
      const normal = r'C:\Downloads\Manga\One Piece';
      expect(yhNeedsWinExtendedPath(normal, windows: true), isFalse);
      expect(yhWinExtendedPath(normal, windows: true), normal);

      const prefixed = r'\\?\C:\Downloads\Title.';
      expect(yhNeedsWinExtendedPath(prefixed, windows: true), isFalse);
      expect(yhWinExtendedPath(prefixed, windows: true), prefixed);

      const uncPrefixed = r'\\?\UNC\server\share\Title.';
      expect(yhNeedsWinExtendedPath(uncPrefixed, windows: true), isFalse);
      expect(yhWinExtendedPath(uncPrefixed, windows: true), uncPrefixed);

      const rel = r'Novel\Title.';
      expect(yhWinExtendedPath(rel, windows: true), rel);

      const unix = '/storage/emulated/0/YomiHub/Novel/Title.';
      expect(yhNeedsWinExtendedPath(unix, windows: false), isFalse);
      expect(yhWinExtendedPath(unix, windows: false), unix);
    });
  });

  group('yhIsTransientAccessError & yhRetryOnAccessDenied', () {
    test('classifies transient Windows locks vs permanent errors', () {
      expect(
        yhIsTransientAccessError(
          const PathAccessException(
            r'D:\db\yomihub_resume.hivec',
            OSError('Access is denied', 5),
            'Cannot rename file',
          ),
        ),
        isTrue,
      );
      expect(
        yhIsTransientAccessError(
          const PathAccessException(
            r'D:\db\yomihub_resume.hivec',
            OSError('Sharing violation', 32),
            'Cannot rename file',
          ),
        ),
        isTrue,
      );
      expect(
        yhIsTransientAccessError(
          const PathAccessException(
            r'D:\db\yomihub_resume.hivec',
            OSError('Lock violation', 33),
            'Cannot rename file',
          ),
        ),
        isTrue,
      );
      expect(
        yhIsTransientAccessError(
          const PathAccessException(
            r'D:\db\yomihub_resume.hivec',
            OSError('Access denied'),
            'Cannot rename file',
          ),
        ),
        isTrue,
      );
      expect(
        yhIsTransientAccessError(
          const PathAccessException(
            '/data/yomihub_resume.hivec',
            OSError('Permission denied', 13),
            'Cannot rename file',
          ),
        ),
        isFalse,
      );
      expect(
        yhIsTransientAccessError(
          const FileSystemException(
            'Exists failed',
            r'F:\Downloads',
            OSError('The device is not ready', 21),
          ),
        ),
        isFalse,
      );
      expect(yhIsTransientAccessError(StateError('closed')), isFalse);
    });

    test('retries transient PathAccessException with exponential backoff', () async {
      var calls = 0;
      final delays = <Duration>[];
      final result = await yhRetryOnAccessDenied<String>(
        () async {
          calls++;
          if (calls < 3) {
            throw const PathAccessException(
              r'D:\db\yomihub_resume.hivec',
              OSError('Access is denied', 5),
              'Cannot rename file',
            );
          }
          return 'ok';
        },
        wait: (d) async => delays.add(d),
      );
      expect(result, 'ok');
      expect(calls, 3);
      expect(delays, const [
        Duration(milliseconds: 50),
        Duration(milliseconds: 100),
      ]);
    });

    test('rethrows after maxAttempts when access error persists', () async {
      var calls = 0;
      final delays = <Duration>[];
      await expectLater(
        yhRetryOnAccessDenied<void>(
          () async {
            calls++;
            throw const PathAccessException(
              r'D:\db\yomihub_resume.hivec',
              OSError('Access is denied', 5),
              'Cannot rename file',
            );
          },
          maxAttempts: 4,
          wait: (d) async => delays.add(d),
        ),
        throwsA(isA<PathAccessException>()),
      );
      expect(calls, 4);
      expect(delays, const [
        Duration(milliseconds: 50),
        Duration(milliseconds: 100),
        Duration(milliseconds: 200),
      ]);
    });

    test('does not retry non-transient errors', () async {
      var calls = 0;
      final delays = <Duration>[];
      await expectLater(
        yhRetryOnAccessDenied<void>(
          () async {
            calls++;
            throw const FileSystemException(
              'Exists failed',
              r'F:\Downloads',
              OSError('The device is not ready', 21),
            );
          },
          wait: (d) async => delays.add(d),
        ),
        throwsA(isA<FileSystemException>()),
      );
      expect(calls, 1);
      expect(delays, isEmpty);
    });
  });

  group('Preserve download count when root is unavailable', () {
    test('preserves previous count when no root is accessible', () {
      expect(
        yhShouldPreserveDownloadCount(
          scannedFiles: 0,
          previousFiles: 87,
          hasDownloadRecords: false,
          hasUnreadable: false,
          anyRootAccessible: false,
        ),
        isTrue,
      );
      expect(
        yhResolvePersistedDownloadCount(
          scannedFiles: 0,
          previousFiles: 87,
          hasDownloadRecords: false,
          hasUnreadable: false,
          anyRootAccessible: false,
        ),
        87,
      );
    });

    test('preserves previous count when folders are unreadable', () {
      expect(
        yhResolvePersistedDownloadCount(
          scannedFiles: 0,
          previousFiles: 87,
          hasDownloadRecords: false,
          hasUnreadable: true,
          anyRootAccessible: true,
        ),
        87,
      );
    });

    test('preserves previous count when records exist and scan sees 0', () {
      expect(
        yhResolvePersistedDownloadCount(
          scannedFiles: 0,
          previousFiles: 87,
          hasDownloadRecords: true,
          hasUnreadable: false,
          anyRootAccessible: true,
        ),
        87,
      );
    });

    test('updates count to 0 when accessible, readable, and no records exist', () {
      expect(
        yhResolvePersistedDownloadCount(
          scannedFiles: 0,
          previousFiles: 12,
          hasDownloadRecords: false,
          hasUnreadable: false,
          anyRootAccessible: true,
        ),
        0,
      );
    });

    test('updates count when scan finds files', () {
      expect(
        yhResolvePersistedDownloadCount(
          scannedFiles: 42,
          previousFiles: 87,
          hasDownloadRecords: true,
          hasUnreadable: true,
          anyRootAccessible: true,
        ),
        42,
      );
    });
  });
}
