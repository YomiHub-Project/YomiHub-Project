import 'dart:math' show min;

import 'dart:async';

import 'package:isar_community/isar.dart';
import 'package:mangayomi/main.dart';
import 'package:mangayomi/models/chapter.dart';
import 'package:mangayomi/models/manga.dart';
import 'package:mangayomi/models/history.dart';
import 'package:mangayomi/models/update.dart';
import 'package:mangayomi/repositories/db_write_queue.dart';
import 'package:mangayomi/utils/log/logger.dart';

class ChapterRepository {
  Chapter getById(int id) => isar.chapters.getSync(id)!;

  Future<Chapter?> findById(int id) => isar.chapters.get(id);

  Chapter? findByIdSync(int id) => isar.chapters.getSync(id);

  Chapter? findByMangaIdAndName(int? mangaId, String? name) => isar.chapters
      .filter()
      .mangaIdEqualTo(mangaId)
      .nameEqualTo(name)
      .findFirstSync();

  Future<Chapter?> findByMangaIdAndNameAsync(int? mangaId, String? name) => isar
      .chapters
      .filter()
      .mangaIdEqualTo(mangaId)
      .nameEqualTo(name)
      .findFirst();

  List<Chapter> getAll() => isar.chapters.filter().idIsNotNull().findAllSync();

  List<Chapter> getChangedSince(int since) => isar.chapters
      .filter()
      .updatedAtGreaterThan(since, include: true)
      .findAllSync();

  Chapter? getByClientId(int clientId) => isar.chapters
      .filter()
      .clientIdEqualTo(clientId)
      .or()
      .idEqualTo(clientId)
      .findFirstSync();

  Chapter? findByUrlAndMangaId(String url, int mangaId) => isar.chapters
      .filter()
      .urlEqualTo(url)
      .and()
      .mangaIdEqualTo(mangaId)
      .findFirstSync();

  // Async twin, for callers already inside an async writeTxn/writeTransactionAsync
  // — Isar rejects a sync findAllSync() call from inside an async transaction.
  Future<List<Chapter>> getAllAsync() =>
      isar.chapters.filter().idIsNotNull().findAll();

  Future<List<Chapter>> getAllByMangaIds(Iterable<int?> mangaIds) => isar
      .chapters
      .filter()
      .anyOf(mangaIds, (q, id) => q.mangaIdEqualTo(id))
      .findAll();

  List<Chapter?> getAllByIds(List<int> ids) => isar.chapters.getAllSync(ids);

  Future<List<Chapter?>> getAllByIdsAsync(List<int> ids) => isar.chapters.getAll(ids);

  List<Chapter> getAllByMangaId(int? mangaId) =>
      isar.chapters.filter().mangaIdEqualTo(mangaId).findAllSync();

  Chapter? findLatestByMangaId(int? mangaId) => isar.chapters
      .filter()
      .mangaIdEqualTo(mangaId)
      .sortByDateUploadDesc()
      .findFirstSync();

  int countByMangaId(int? mangaId) =>
      isar.chapters.filter().mangaIdEqualTo(mangaId).countSync();

  Future<int> countByMangaIdAsync(int? mangaId) =>
      isar.chapters.where().mangaIdEqualToAnyIsRead(mangaId).count();

  Future<int> countUnreadByMangaId(int? mangaId) => isar.chapters
      .where()
      .mangaIdIsReadEqualTo(mangaId, false)
      .count();

  // 0.7.5: counting through the `manga` link reads every chapter row and
  // follows its link; a library with hundreds of thousands of chapters kept
  // the statistics page loading for more than 30 s. Uses the
  // (mangaId, isRead) index instead.
  Future<int> countByMangaIdsIndexed(List<int> mangaIds, {bool? isRead}) async {
    var sum = 0;
    for (var i = 0; i < mangaIds.length; i += 200) {
      final part = mangaIds.sublist(i, min(i + 200, mangaIds.length));
      sum += await isar.chapters
          .where()
          .anyOf(
            part,
            (q, id) => isRead == null
                ? q.mangaIdEqualToAnyIsRead(id)
                : q.mangaIdIsReadEqualTo(id, isRead),
          )
          .count();
    }
    return sum;
  }

  int countByMangaIds(List<int> mangaIds) => isar.chapters
      .filter()
      .anyOf(mangaIds, (q, id) => q.mangaIdEqualTo(id))
      .countSync();

  // Composite-index where() lookup: every chapter for a manga, any isRead value.
  List<Chapter> getAllByMangaIdIndex(int? mangaId) =>
      isar.chapters.where().mangaIdEqualToAnyIsRead(mangaId).findAllSync();

  Stream<List<Chapter>> watchByMangaId(int mangaId) => isar.chapters
      .filter()
      .manga((q) => q.idEqualTo(mangaId))
      .watch(fireImmediately: true);

  // Stamps updatedAt for callers that just want to persist a mutated Chapter
  // they already hold, without setting the timestamp themselves.
  Future<void> save(Chapter chapter) => isar.writeTxnSyncSafe(() {
    chapter.updatedAt = DateTime.now().millisecondsSinceEpoch;
    isar.chapters.putSync(chapter);
  });

  Future<void> savePlaybackPositionAsync(Chapter chapter) => isar.writeTxnQ(() async {
    chapter.updatedAt = DateTime.now().millisecondsSinceEpoch;
    await isar.chapters.put(chapter);
  });

  void saveSync(Chapter chapter) {
    unawaited(
      save(chapter).catchError((Object err, StackTrace errSt) {
        AppLogger.log(
          '[ChapterRepo] Lỗi khi lưu chapter ${chapter.id}: $err\n$errSt',
          logLevel: LogLevel.error,
        );
      }),
    );
  }

  /// Moving a chapter must update both its indexed parent ID and Isar link.
  Future<void> saveWithMangaLink(Chapter chapter) => isar.writeTxnSyncSafe(() {
    chapter.updatedAt = DateTime.now().millisecondsSinceEpoch;
    isar.chapters.putSync(chapter);
    chapter.manga.saveSync();
    final history = isar.historys
        .filter()
        .chapterIdEqualTo(chapter.id)
        .findAllSync();
    for (final entry in history) {
      entry.mangaId = chapter.mangaId;
    }
    isar.historys.putAllSync(history);
    final updates = isar.updates
        .filter()
        .chapter((q) => q.idEqualTo(chapter.id))
        .findAllSync();
    for (final entry in updates) {
      entry.mangaId = chapter.mangaId;
    }
    isar.updates.putAllSync(updates);
  });

  Future<void> putAll(List<Chapter> chapters) => dbWriteQueue.run(
    () => isar.writeTxnSyncSafe(() => isar.chapters.putAllSync(chapters)),
  );

  // Same transaction as putAll, plus the parent Manga (e.g. bumping its
  // updatedAt/read state alongside a batch of chapter changes).
  Future<void> putAllWithManga(List<Chapter> chapters, Manga manga) =>
      dbWriteQueue.run(() {
        isar.writeTxnSyncSafe(() {
          isar.chapters.putAllSync(chapters);
          isar.mangas.putSync(manga);
        });
      });

  Future<void> deleteAll(List<int> ids) =>
      dbWriteQueue.run(() => isar.writeTxnQ(() => isar.chapters.deleteAll(ids)));

  // Sync primitives below are for callers already inside a write transaction
  // opened by transaction()/writeTransaction() — they don't queue on their own.

  void deleteSync(int id) => isar.chapters.deleteSync(id);

  int putSync(Chapter chapter) => isar.chapters.putSync(chapter);

  void putAllSync(List<Chapter> chapters) => isar.chapters.putAllSync(chapters);

  void clearSync() => isar.chapters.clearSync();

  Future<int> putAsync(Chapter chapter) => isar.chapters.put(chapter);

  Future<bool> deleteAsync(int id) => isar.chapters.delete(id);

  Future<void> putAllAsync(List<Chapter> chapters) =>
      isar.chapters.putAll(chapters);

  Future<void> deleteAllAsync(List<int> ids) => isar.chapters.deleteAll(ids);

  // Escape hatch for chapter-rooted transactions too specific to name
  // (linking a fresh batch to their manga, page-index + sibling-chapter
  // combined writes, etc.) — still queued through dbWriteQueue, just without
  // inventing a one-call-site method for each shape.
  Future<T> transaction<T>(FutureOr<T> Function() body) =>
      dbWriteQueue.run(body);

  // Same, but opens the write transaction too, so callers never touch isar.
  Future<T> writeTransaction<T>(T Function() body) =>
      dbWriteQueue.run(() => isar.writeTxnSyncSafe(body));

  Future<T> writeTransactionAsync<T>(Future<T> Function() body) =>
      dbWriteQueue.run(() => isar.writeTxnQ(body));
}

final chapterRepository = ChapterRepository();
