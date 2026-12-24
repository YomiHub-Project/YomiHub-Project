import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:isar_community/isar.dart';
import 'package:mangayomi/main.dart';
import 'package:mangayomi/models/changed.dart';
import 'package:mangayomi/models/chapter.dart';
import 'package:mangayomi/models/history.dart';
import 'package:mangayomi/models/manga.dart';
import 'package:mangayomi/modules/more/settings/sync/providers/sync_providers.dart';
import 'package:mangayomi/repositories/db_write_queue.dart';
import 'package:mangayomi/yomihub/history/history_rows.dart';

class HistoryRepository {
  History? findByMangaId(int mangaId) =>
      isar.historys.where().mangaIdEqualTo(mangaId).findFirstSync();

  bool isEmptyForManga(int? mangaId) =>
      isar.historys.filter().mangaIdEqualTo(mangaId).isEmptySync();

  Future<bool> isEmptyForMangaAsync(int? mangaId) =>
      isar.historys.filter().mangaIdEqualTo(mangaId).isEmpty();

  History? findFirstByMangaId(int? mangaId) =>
      isar.historys.filter().mangaIdEqualTo(mangaId).findFirstSync();

  Future<History?> findFirstByMangaIdAsync(int? mangaId) =>
      isar.historys.filter().mangaIdEqualTo(mangaId).findFirst();

  History? findByChapterId(int? chapterId) =>
      isar.historys.filter().chapterIdEqualTo(chapterId).findFirstSync();

  History? getLatestHistory([ItemType? itemType]) {
    if (itemType == null) {
      return isar.historys
          .filter()
          .chapterIdIsNotNull()
          .sortByDateDesc()
          .findFirstSync();
    }
    return isar.historys
        .filter()
        .chapterIdIsNotNull()
        .and()
        .group(
          (q) => q
              .itemTypeEqualTo(itemType)
              .or()
              .chapter((q) => q.manga((q) => q.itemTypeEqualTo(itemType))),
        )
        .sortByDateDesc()
        .findFirstSync();
  }

  List<History> getAll() => isar.historys.filter().idIsNotNull().findAllSync();

  List<History> getChangedSince(int since) => isar.historys
      .filter()
      .updatedAtGreaterThan(since, include: true)
      .findAllSync();

  History? getByClientId(int clientId) => isar.historys
      .filter()
      .clientIdEqualTo(clientId)
      .or()
      .idEqualTo(clientId)
      .findFirstSync();

  // Async twin, for callers already inside an async writeTxn/writeTransactionAsync
  // — Isar rejects a sync findAllSync() call from inside an async transaction.
  Future<List<History>> getAllAsync() =>
      isar.historys.filter().idIsNotNull().findAll();

  // YomiHub 0.7.1: Lịch Sử lấy MỌI bản ghi (sắp mới → cũ) rồi phân tab theo
  // loại của bộ trong Dart (yhBuildHistoryRows). Lọc qua liên kết
  // chương → bộ làm mất mục khi chương bị xoá, và bản sao lưu cũ không có
  // itemType bị đọc thành Truyện tranh.
  Stream<List<History>> watchAllSorted() =>
      isar.historys.where().sortByDateDesc().watch(fireImmediately: true);

  Stream<List<History>> watchByItemType(ItemType itemType) => isar.historys
      .filter()
      .idIsNotNull()
      .and()
      .chapter((q) => q.manga((q) => q.itemTypeEqualTo(itemType)))
      .watch(fireImmediately: true);

  // idIsNotNull() removed — every Isar document has a non-null id.
  // The itemType hash-index on History + the link traversal does the filtering.
  Stream<List<History>> watchByItemTypeAndSearch(
    ItemType itemType,
    String search,
  ) => isar.historys
      .filter()
      .chapter(
        (q) => q.manga(
          (q) => q
              .itemTypeEqualTo(itemType)
              .and()
              .nameContains(search, caseSensitive: false),
        ),
      )
      .watch(fireImmediately: true);

  Future<List<Id>> getIdsByItemType(ItemType itemType) async {
    final all = await isar.historys.filter().idIsNotNull().findAll();
    final chapterIds = all
        .map((e) => e.chapterId)
        .whereType<int>()
        .toSet()
        .toList();
    final chapters = await isar.chapters.getAll(chapterIds);
    final chapterById = {
      for (final c in chapters)
        if (c != null && c.id != null) c.id!: c,
    };
    final mangaIds = <int>{
      for (final c in chapterById.values)
        if (c.mangaId != null) c.mangaId!,
      for (final e in all)
        if (e.mangaId != null) e.mangaId!,
    }.toList();
    final mangas = await isar.mangas.getAll(mangaIds);
    final mangaById = {
      for (final m in mangas)
        if (m != null && m.id != null) m.id!: m,
    };
    return yhHistoryIdsForItemType(
      entries: all,
      mangaById: mangaById,
      chapterById: chapterById,
      itemType: itemType,
    );
  }

  Future<List<int?>> getReadingTimesByItemType(ItemType itemType) => isar
      .historys
      .filter()
      .itemTypeEqualTo(itemType)
      .readingTimeSecondsProperty()
      .findAll();

  List<History> getAllByMangaId(int? mangaId) =>
      isar.historys.filter().mangaIdEqualTo(mangaId).findAllSync();

  int countByMangaIds(List<int> mangaIds) => isar.historys
      .filter()
      .anyOf(mangaIds, (q, id) => q.mangaIdEqualTo(id))
      .countSync();

  List<History> getAllByMangaIdSortedByDate(int? mangaId) =>
      isar.historys.filter().mangaIdEqualTo(mangaId).sortByDate().findAllSync();

  // Stamps updatedAt for callers that just want to persist a mutated History
  // they already hold, without setting the timestamp themselves. Also saves
  // its chapter link, since every current caller needs that too.
  // 0.7.4 (Issue #4 mục 4): asynchronous. writeTxnSync waits on the UI thread
  // while another isolate (library update, download) holds the write lock, and
  // the player saves history while playing.
  Future<void> save(History history) => isar.writeTxnQ(() async {
    history.updatedAt = DateTime.now().millisecondsSinceEpoch;
    await isar.historys.put(history);
    await history.chapter.save();
  });

  Future<void> deleteAll(List<int> ids) =>
      dbWriteQueue.run(() => isar.writeTxnQ(() => isar.historys.deleteAll(ids)));

  Future<void> delete(WidgetRef ref, int id) => isar.writeTxnSyncSafe(() {
    final clientId = isar.historys.getSync(id)?.clientId;
    isar.historys.deleteSync(id);
    ref
        .read(synchingProvider(syncId: 1).notifier)
        .addChangedPart(
          ActionType.removeHistory,
          id,
          "{}",
          false,
          clientId: clientId,
        );
  });

  // Sync primitives below are for callers already inside a write transaction
  // opened by transaction()/writeTransaction() — they don't queue on their own.

  void deleteSync(int id) => isar.historys.deleteSync(id);

  void putSync(History history) => isar.historys.putSync(history);

  void putAllSync(List<History> histories) =>
      isar.historys.putAllSync(histories);

  void clearSync() => isar.historys.clearSync();

  Future<int> putAsync(History history) => isar.historys.put(history);

  Future<bool> deleteAsync(int id) => isar.historys.delete(id);

  // Escape hatch for history-rooted transactions too specific to name.
  Future<T> transaction<T>(FutureOr<T> Function() body) =>
      dbWriteQueue.run(body);

  // Same, but opens the write transaction too, so callers never touch isar.
  Future<T> writeTransaction<T>(T Function() body) =>
      isar.writeTxnSyncSafe(body);

  Future<T> writeTransactionAsync<T>(Future<T> Function() body) =>
      dbWriteQueue.run(() => isar.writeTxnQ(body));
}

final historyRepository = HistoryRepository();
