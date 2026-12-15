import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:isar_community/isar.dart';
import 'package:mangayomi/models/chapter.dart';
import 'package:mangayomi/models/download.dart';
import 'package:mangayomi/models/history.dart';
import 'package:mangayomi/models/manga.dart';
import 'package:mangayomi/models/settings.dart';
import 'package:mangayomi/models/source.dart';
import 'package:mangayomi/models/track.dart';
import 'package:mangayomi/modules/more/data_and_storage/providers/auto_backup.dart';
import 'package:mangayomi/yomihub/library/library_chapter_stats.dart';

void main() {
  group('0.7.3 L1/L2 UI freeze & badge stats optimization', () {
    test('LibraryChapterStats.buildAsync produces accurate counts via TransferableTypedData', () async {
      final st = await LibraryChapterStats.buildAsync(
        mangaIds: const [10, 10, null, 20, 10],
        readMangaIds: const [10],
        bookmarkedMangaIds: const [20],
        allIds: const [1, 2, 3, 4, 5],
        downloadedChapterIds: const {2, 4},
      );

      expect(st.totalOf(10), 3);
      expect(st.unreadOf(10), 2);
      expect(st.downloaded[10], 1);
      expect(st.hasBookmark(20), isTrue);
      expect(st.downloaded[20], 1);

      final same = LibraryChapterStats(
        total: const {10: 3, 20: 1},
        read: const {10: 1},
        bookmarked: const {20: 1},
        downloaded: const {10: 1, 20: 1},
      );
      expect(st.sameCounts(same), isTrue);

      final diff = LibraryChapterStats(
        total: const {10: 3, 20: 1},
        read: const {10: 2},
        bookmarked: const {20: 1},
        downloaded: const {10: 1, 20: 1},
      );
      expect(st.sameCounts(diff), isFalse);
    });

    test('LibraryChapterStats.loadLastUploadDates reads last dateUpload per manga without IsarLinks', () async {
      await Isar.initializeIsarCore(download: true);
      final dir = await Directory.systemTemp.createTemp('yh-073-upload-');
      final db = await Isar.open(
        [MangaSchema, ChapterSchema, DownloadSchema, SettingsSchema, SourceSchema, HistorySchema, TrackSchema],
        directory: dir.path,
        name: 'yh_073_upload_test',
      );
      try {
        await db.writeTxn(() async {
          await db.chapters.putAll([
            Chapter(id: 1, mangaId: 100, name: 'C1', dateUpload: '1000'),
            Chapter(id: 2, mangaId: 100, name: 'C2', dateUpload: '2000'),
            Chapter(id: 3, mangaId: 200, name: 'C1', dateUpload: '1500'),
          ]);
        });
        final dates = LibraryChapterStats.loadLastUploadDates(db);
        expect(dates[100], '2000');
        expect(dates[200], '1500');
      } finally {
        await db.close(deleteFromDisk: true);
        if (await dir.exists()) await dir.delete(recursive: true);
      }
    });

    test('isActiveMediaRoute pauses auto-backup on active player/reader routes', () {
      expect(isActiveMediaRoute('/animePlayerView'), isTrue);
      expect(isActiveMediaRoute('/manga-reader'), isTrue);
      expect(isActiveMediaRoute('/mangaReaderView'), isTrue);
      expect(isActiveMediaRoute('/novelReaderView'), isTrue);
      expect(isActiveMediaRoute('/MangaLibrary'), isFalse);
      expect(isActiveMediaRoute('/browse'), isFalse);
      expect(isActiveMediaRoute(null), isFalse);
    });

    test('library cards use Riverpod .select and backup writes JSON before Isolate.run', () {
      final grid = File('lib/modules/library/widgets/library_gridview_widget.dart').readAsStringSync();
      expect(grid, contains('libraryBadgeStatsProvider.select'));

      final badge = File('lib/modules/library/widgets/library_entry_utils.dart').readAsStringSync();
      expect(badge, contains('libraryBadgeStatsProvider.select'));

      final backup = File('lib/modules/more/data_and_storage/providers/backup.dart').readAsStringSync();
      expect(backup, contains('_writeBackupJsonInBatches'));
      expect(backup, isNot(contains('writeAsString(jsonEncode(datas))')));
    });
  });
}
