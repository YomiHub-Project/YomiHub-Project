// 0.5.9: chapter statistics for the whole library from index/property
// queries instead of loading every `manga.chapters` IsarLinks on the UI thread.
//
// Log 16–17/11: "Giao diện bị treo 3.0 giây • /MangaLibrary", "Khung hình
// chậm: dựng 3127ms" on a library of ~4,490 titles / ~88,000 chapters. The
// filter/sort provider evaluated `element.chapters.any(...)` /
// `unreadChaptersCount` for every title, which synchronously deserialises all
// chapter objects. Property queries return only ints/bools (no objects).
import 'dart:isolate';
import 'dart:typed_data';

import 'package:flutter/foundation.dart' show kIsWeb, mapEquals;
import 'package:isar_community/isar.dart';
import 'package:mangayomi/models/chapter.dart';

class LibraryChapterStats {
  LibraryChapterStats({
    required this.total,
    required this.read,
    required this.bookmarked,
    this.downloaded = const {},
  });

  /// mangaId → number of chapters / read chapters / bookmarked / downloaded.
  final Map<int, int> total;
  final Map<int, int> read;
  final Map<int, int> bookmarked;
  final Map<int, int> downloaded;

  /// Whether chapter rows for [mangaId] carry the `mangaId` field. Titles
  /// without it (very old data, or no chapters) fall back to the IsarLinks.
  bool covers(int mangaId) => total.containsKey(mangaId);
  int totalOf(int mangaId) => total[mangaId] ?? 0;
  int unreadOf(int mangaId) => totalOf(mangaId) - (read[mangaId] ?? 0);
  bool hasBookmark(int mangaId) => (bookmarked[mangaId] ?? 0) > 0;
  bool hasDownload(int mangaId) => (downloaded[mangaId] ?? 0) > 0;

  /// True when every count map holds identical entries to [other].
  bool sameCounts(LibraryChapterStats other) =>
      identical(this, other) ||
      (mapEquals(total, other.total) &&
          mapEquals(read, other.read) &&
          mapEquals(bookmarked, other.bookmarked) &&
          mapEquals(downloaded, other.downloaded));

  static Map<int, int> countIds(Iterable<int?> ids) {
    final m = <int, int>{};
    for (final id in ids) {
      if (id != null) m[id] = (m[id] ?? 0) + 1;
    }
    return m;
  }

  /// Counts per manga for the chapter ids in [chapterIds] given aligned
  /// (same order) lists of all chapter ids and their mangaIds.
  static Map<int, int> countForChapters(
    List<int> allIds,
    List<int?> allMangaIds,
    Set<int> chapterIds,
  ) {
    final m = <int, int>{};
    if (chapterIds.isEmpty) return m;
    for (var i = 0; i < allIds.length && i < allMangaIds.length; i++) {
      final mid = allMangaIds[i];
      if (mid != null && chapterIds.contains(allIds[i])) m[mid] = (m[mid] ?? 0) + 1;
    }
    return m;
  }

  static LibraryChapterStats load(
    Isar isar, {
    Set<int>? downloadedChapterIds,
  }) {
    final c = isar.chapters;
    final total = countIds(c.where().mangaIdProperty().findAllSync());
    final read = countIds(c.where().isReadEqualTo(true).mangaIdProperty().findAllSync());
    final bm = countIds(c.where().isBookmarkedEqualTo(true).mangaIdProperty().findAllSync());
    var dl = const <int, int>{};
    if (downloadedChapterIds != null && downloadedChapterIds.isNotEmpty) {
      // both property queries walk the primary index → same order
      final ids = c.where().idProperty().findAllSync();
      final mids = c.where().mangaIdProperty().findAllSync();
      dl = countForChapters(ids, mids, downloadedChapterIds);
    }
    return LibraryChapterStats(total: total, read: read, bookmarked: bm, downloaded: dl);
  }

  static const int _nullSentinel = -0x8000000000000000;

  static TransferableTypedData? _packNullableIds(List<int?> ids) {
    final buf = Int64List(ids.length);
    for (var i = 0; i < ids.length; i++) {
      final v = ids[i];
      if (v == _nullSentinel) return null;
      buf[i] = v ?? _nullSentinel;
    }
    return TransferableTypedData.fromList([buf.buffer.asUint8List()]);
  }

  static Map<int, int> _countPacked(TransferableTypedData data) {
    final view = data.materialize().asInt64List();
    final m = <int, int>{};
    for (var i = 0; i < view.length; i++) {
      final id = view[i];
      if (id != _nullSentinel) m[id] = (m[id] ?? 0) + 1;
    }
    return m;
  }

  static Map<int, int> _countDownloadsPacked(
    TransferableTypedData allIdsData,
    TransferableTypedData allMangaIdsData,
    Set<int> chapterIds,
  ) {
    final m = <int, int>{};
    if (chapterIds.isEmpty) return m;
    final allIds = allIdsData.materialize().asInt64List();
    final allMids = allMangaIdsData.materialize().asInt64List();
    final len = allIds.length < allMids.length ? allIds.length : allMids.length;
    for (var i = 0; i < len; i++) {
      final mid = allMids[i];
      if (mid != _nullSentinel && chapterIds.contains(allIds[i])) {
        m[mid] = (m[mid] ?? 0) + 1;
      }
    }
    return m;
  }

  /// Reads the last non-empty `dateUpload` per manga using flat property queries
  /// instead of synchronously loading every title's `IsarLinks` chapters.
  static Map<int, String> loadLastUploadDates(Isar isar) {
    final c = isar.chapters;
    final mids = c.where().mangaIdProperty().findAllSync();
    final dates = c.where().dateUploadProperty().findAllSync();
    final out = <int, String>{};
    final len = mids.length < dates.length ? mids.length : dates.length;
    for (var i = 0; i < len; i++) {
      final mid = mids[i];
      if (mid != null) {
        out[mid] = dates[i] ?? '';
      }
    }
    return out;
  }

  /// Builds [LibraryChapterStats] off the UI isolate from raw property lists.
  ///
  /// Uses [TransferableTypedData] when possible so huge chapter lists are not
  /// object-graph serialized on the UI isolate before reaching the worker.
  static Future<LibraryChapterStats> buildAsync({
    required List<int?> mangaIds,
    required List<int?> readMangaIds,
    required List<int?> bookmarkedMangaIds,
    List<int> allIds = const <int>[],
    Set<int> downloadedChapterIds = const <int>{},
  }) {
    final dlCopy = Set<int>.of(downloadedChapterIds);
    if (!kIsWeb) {
      final tMids = _packNullableIds(mangaIds);
      final tRead = _packNullableIds(readMangaIds);
      final tBm = _packNullableIds(bookmarkedMangaIds);
      final tDlMids = dlCopy.isEmpty ? null : _packNullableIds(mangaIds);
      final tAll = dlCopy.isEmpty ? null : _packNullableIds(allIds);
      if (tMids != null &&
          tRead != null &&
          tBm != null &&
          (dlCopy.isEmpty || (tDlMids != null && tAll != null))) {
        return Isolate.run(() {
          final total = _countPacked(tMids);
          final read = _countPacked(tRead);
          final bm = _countPacked(tBm);
          final dl = dlCopy.isEmpty
              ? const <int, int>{}
              : _countDownloadsPacked(tAll!, tDlMids!, dlCopy);
          return LibraryChapterStats(
            total: total,
            read: read,
            bookmarked: bm,
            downloaded: dl,
          );
        });
      }
    }
    return Isolate.run(() {
      final total = countIds(mangaIds);
      final read = countIds(readMangaIds);
      final bm = countIds(bookmarkedMangaIds);
      final dl = dlCopy.isEmpty
          ? const <int, int>{}
          : countForChapters(allIds, mangaIds, dlCopy);
      return LibraryChapterStats(
        total: total,
        read: read,
        bookmarked: bm,
        downloaded: dl,
      );
    });
  }
}
