import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:isar_community/isar.dart';
import 'package:mangayomi/main.dart' as app;
import 'package:mangayomi/models/chapter.dart';
import 'package:mangayomi/models/download.dart';
import 'package:mangayomi/models/manga.dart';
import 'package:mangayomi/models/settings.dart';
import 'package:mangayomi/models/source.dart';
import 'package:mangayomi/models/history.dart';
import 'package:mangayomi/models/track.dart';
import 'package:mangayomi/yomihub/library/library_badge_stats.dart';

void main() {
  late Directory tempDir;
  late Isar database;

  setUpAll(() async {
    await Isar.initializeIsarCore(download: true);
  });

  setUp(() async {
    resetLibraryBadgeStatsCacheForTest();
    tempDir = await Directory.systemTemp.createTemp('yh-072-lib-stats-');
    database = await Isar.open(
      [MangaSchema, ChapterSchema, DownloadSchema, SettingsSchema, SourceSchema, HistorySchema, TrackSchema],
      directory: tempDir.path,
      name: 'yh_072_lib_stats_test',
    );
    app.isar = database;
  });

  tearDown(() async {
    await database.close(deleteFromDisk: true);
    if (await tempDir.exists()) {
      await tempDir.delete(recursive: true);
    }
  });

  group('0.7.2 L2 Library badge stats off-UI & caching', () {
    test('loadLibraryChapterStatsAsync computes counts in background isolate', () async {
      await database.writeTxn(() async {
        await database.chapters.putAll([
          Chapter(id: 1, mangaId: 10, name: 'Ch 1', isRead: true, isBookmarked: false),
          Chapter(id: 2, mangaId: 10, name: 'Ch 2', isRead: false, isBookmarked: true),
          Chapter(id: 3, mangaId: 10, name: 'Ch 3', isRead: false, isBookmarked: false),
          Chapter(id: 4, mangaId: 20, name: 'Ep 1', isRead: false, isBookmarked: false),
        ]);
      });

      final st = await loadLibraryChapterStatsAsync(
        database,
        downloadedChapterIds: const {2, 4},
      );

      expect(st.totalOf(10), 3);
      expect(st.unreadOf(10), 2);
      expect(st.hasBookmark(10), isTrue);
      expect(st.downloaded[10], 1);
      expect(st.totalOf(20), 1);
      expect(st.unreadOf(20), 1);
      expect(st.downloaded[20], 1);
    });

    test('library_filter_provider & library_body avoid per-item ref.watch and prefer cached background stats', () {
      final filterSrc = File('lib/modules/library/providers/library_filter_provider.dart').readAsStringSync();
      expect(filterSrc, contains('libraryBadgeStatsProvider'));
      expect(filterSrc, contains('cachedLibraryChapterStats'));

      final bodySrc = File('lib/modules/library/widgets/library_body.dart').readAsStringSync();
      expect(bodySrc, contains('final badgeStats ='));
      expect(bodySrc, contains('badgeStatsVal'));

      final tvSrc = File('lib/modules/library/tv_home/tv_anime_home_view.dart').readAsStringSync();
      expect(tvSrc, isNot(contains('m.chapters.any')));
    });
  });
}
