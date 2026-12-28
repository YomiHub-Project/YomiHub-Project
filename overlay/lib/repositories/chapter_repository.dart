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

  /// In the order they were stored. 0.7.5: through the index; the filter read
  /// the whole chapter table for one title.
  List<Chapter> getAllByMangaId(int? mangaId) => isar.chapters
      .where()
      .mangaIdEqualToAnyIsRead(mangaId)
      .findAllSync()
    ..sort((a, b) => a.id!.compareTo(b.id!));

  Future<List<Chapter>> getAllByMangaIdAsync(int? mangaId) async =>
      (await isar.chapters.where().mangaIdEqualToAnyIsRead(mangaId).findAll())
        ..sort((a, b) => a.id!.compareTo(b.id!));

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

  // 0.7.5: the entry id of every read (or not read) chapter of [mangaIds], from
  // the (mangaId, isRead) index. Isar loads the row behind each index entry, so
  // on a library with 80,000 chapters every extra pass costs seconds: ask once
  // and count in Dart. Four queries at a time keep the storage busy.
  Future<List<int?>> getMangaIdsByReadState(
    List<int> mangaIds, {
    required bool read,
  }) async {
    final parts = [
      for (var i = 0; i < mangaIds.length; i += 100)
        mangaIds.sublist(i, min(i + 100, mangaIds.length)),
    ];
    final out = <int?>[];
    for (var i = 0; i < parts.length; i += 4) {
      final found = await Future.wait([
        for (final part in parts.sublist(i, min(i + 4, parts.length)))
          isar.chapters
              .where()
              .anyOf(
                part,
                (q, id) => read
                    ? q.mangaIdIsReadEqualTo(id, true)
                    : q.mangaIdEqualToIsReadNotEqualTo(id, true),
              )
              .mangaIdProperty()
              .findAll(),
      ]);
      for (final ids in found) {
        out.addAll(ids);
      }
    }
    return out;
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
