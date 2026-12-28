import 'package:mangayomi/models/manga.dart';
import 'package:mangayomi/repositories/chapter_repository.dart';
import 'package:mangayomi/repositories/download_repository.dart';
import 'package:mangayomi/repositories/history_repository.dart';
import 'package:mangayomi/repositories/manga_repository.dart';
import 'package:mangayomi/yomihub/prefs/yomi_prefs.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
part 'statistics_provider.g.dart';

class StatisticsData {
  final int totalItems;
  final int totalChapters;
  final int readChapters;
  final int completedItems;
  final int downloadedItems;
  final int totalReadingTimeSeconds;

  const StatisticsData({
    required this.totalItems,
    required this.totalChapters,
    required this.readChapters,
    required this.completedItems,
    required this.downloadedItems,
    required this.totalReadingTimeSeconds,
  });
}

@riverpod
Future<StatisticsData> getStatistics(
  Ref ref, {
  required ItemType itemType,
}) async {
  // Only ids are read, never whole entries or chapters: loading those exhausted
  // the heap on Android (issue #543).
  final favoriteIds = await mangaRepository.getFavoriteIds(itemType);
  final completedFavouriteIds = await mangaRepository.getCompletedFavoriteIds(
    itemType,
  );
  final downloadedCount = await downloadRepository
      .countDownloadedByFavoriteItemType(itemType);

  // 0.7.5: one pass over the chapters. Counting all, then read, then twice per
  // completed entry took over 45 s for 4,377 entries with 82,536 chapters.
  final read = await chapterRepository.getMangaIdsByReadState(
    favoriteIds,
    read: true,
  );
  final unread = await chapterRepository.getMangaIdsByReadState(
    favoriteIds,
    read: false,
  );

  // Completed: the source says so and every chapter (at least one) is read.
  final withRead = read.toSet();
  final withUnread = unread.toSet();
  final completedItems = completedFavouriteIds
      .where((id) => withRead.contains(id) && !withUnread.contains(id))
      .length;

  // Sum reading time without loading full History rows. Project just the
  // int field — Isar returns a List<int?> of plain ints, far cheaper than
  // hydrating every history record.
  final readingTimes = await historyRepository.getReadingTimesByItemType(
    itemType,
  );
  final totalReadingTimeSeconds = readingTimes.fold<int>(
    0,
    (sum, v) => sum + (v ?? 0),
  );

  final data = StatisticsData(
    totalItems: favoriteIds.length,
    totalChapters: read.length + unread.length,
    readChapters: read.length,
    completedItems: completedItems,
    downloadedItems: downloadedCount,
    totalReadingTimeSeconds: totalReadingTimeSeconds,
  );
  await _saveLastStatistics(itemType, data);
  return data;
}

String _lastKey(ItemType itemType) => 'statistics075_${itemType.name}';

Future<void> _saveLastStatistics(ItemType itemType, StatisticsData d) async {
  try {
    await YomiPrefs.set(_lastKey(itemType), <int>[
      d.totalItems,
      d.totalChapters,
      d.readChapters,
      d.completedItems,
      d.downloadedItems,
      d.totalReadingTimeSeconds,
    ]);
  } catch (_) {}
}

/// 0.7.5: the figures of the last visit, shown while the new ones are counted.
StatisticsData? loadLastStatistics(ItemType itemType) {
  try {
    final n = YomiPrefs.get<List>(_lastKey(itemType), const []).cast<int>();
    if (n.length != 6) return null;
    return StatisticsData(
      totalItems: n[0],
      totalChapters: n[1],
      readChapters: n[2],
      completedItems: n[3],
      downloadedItems: n[4],
      totalReadingTimeSeconds: n[5],
    );
  } catch (_) {
    return null;
  }
}
