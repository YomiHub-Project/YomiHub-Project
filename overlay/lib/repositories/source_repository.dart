import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:isar_community/isar.dart';
import 'package:mangayomi/eval/model/source_preference.dart';
import 'package:mangayomi/main.dart';
import 'package:mangayomi/models/changed.dart';
import 'package:mangayomi/models/manga.dart';
import 'package:mangayomi/models/settings.dart';
import 'package:mangayomi/models/source.dart';
import 'package:mangayomi/modules/more/settings/sync/providers/sync_providers.dart';
import 'package:mangayomi/repositories/db_write_queue.dart';

class SourceRepository {
  Source? getById(int id) => isar.sources.getSync(id);

  List<Source> getAll() => isar.sources.filter().idIsNotNull().findAllSync();

  // YomiHub 0.1.9: start-up checks used getAll(), which loads every source
  // with its script (several MB) on the UI thread. These ask Isar directly.
  bool anyIdBetween(int lo, int hi) =>
      isar.sources.where().idBetween(lo, hi).filter().isAddedEqualTo(true).isNotEmptySync();

  bool anyInstalledWithParamsPrefix(String prefix) => isar.sources
      .filter()
      .isAddedEqualTo(true)
      .additionalParamsStartsWith(prefix)
      .isNotEmptySync();

  bool anyInstalledOfLanguage(SourceCodeLanguage lang) => isar.sources
      .filter()
      .isAddedEqualTo(true)
      .sourceCodeLanguageEqualTo(lang)
      .isNotEmptySync();

  List<Source> getInstalled() =>
      isar.sources.filter().isAddedEqualTo(true).findAllSync();

  /// 0.5.1: start-up check for a Kotatsu source, as an Isar query (the old
  /// check loaded every source with its script on the UI thread).
  Future<bool> anyKotatsuLikeAsync() => isar.sources
      .filter()
      .baseUrlContains('47350')
      .or()
      .sourceCodeUrlContains('kotatsu')
      .or()
      .sourceCodeContains('kotatsu')
      .isNotEmpty();

  /// 0.5.1: installed Aidoku / LNReader sources of one type, async.
  Future<List<Source>> installedAidokuLnreaderAsync(ItemType itemType) => isar.sources
      .filter()
      .isAddedEqualTo(true)
      .itemTypeEqualTo(itemType)
      .group((q) => q
          .sourceCodeLanguageEqualTo(SourceCodeLanguage.aidoku)
          .or()
          .sourceCodeLanguageEqualTo(SourceCodeLanguage.lnreader))
      .findAll();

  /// 0.5.1: id / website / type / active of every installed source, without
  /// loading the sources themselves (their scripts are several MB in total).
  /// Four property queries on the same filter return rows in the same order.
  Future<List<(int, String?, ItemType, bool)>> installedLiteAsync() async {
    QueryBuilder<Source, Source, QAfterFilterCondition> q() =>
        isar.sources.filter().isAddedEqualTo(true);
    final ids = await q().idProperty().findAll();
    final urls = await q().baseUrlProperty().findAll();
    final types = await q().itemTypeProperty().findAll();
    final active = await q().isActiveProperty().findAll();
    final n = [ids.length, urls.length, types.length, active.length]
        .reduce((a, b) => a < b ? a : b);
    return [for (var i = 0; i < n; i++) (ids[i], urls[i], types[i], active[i] ?? true)];
  }

  Future<Source?> findByIdAsync(int id) => isar.sources.get(id);

  /// 0.7.4: installed flag + version of every known source, without the
  /// sources themselves. A repository refresh used to read each full row
  /// (an installed APK extension is several MB of base64) just to compare
  /// versions. One read transaction, so the lists line up.
  Future<
    Map<
      int,
      ({bool isAdded, String? version, String? versionLast, bool badIcon})
    >
  >
  versionIndexAsync() => isar.txn(() async {
    final ids = await isar.sources.where().idProperty().findAll();
    final added = await isar.sources.where().isAddedProperty().findAll();
    final versions = await isar.sources.where().versionProperty().findAll();
    final latest = await isar.sources.where().versionLastProperty().findAll();
    final badIcons = (await isar.sources
            .filter()
            .iconUrlContains('ranchName')
            .idProperty()
            .findAll())
        .toSet();
    return {
      for (var i = 0; i < ids.length; i++)
        ids[i]: (
          isAdded: added[i] ?? false,
          version: versions[i],
          versionLast: latest[i],
          badIcon: badIcons.contains(ids[i]),
        ),
    };
  });

  /// 0.7.4: id / installed / obsolete of the non-local sources that came from
  /// the repository [jsonUrl], without loading the sources.
  Future<List<({int id, bool isAdded, bool isObsolete})>> repoRowsLiteAsync(
    ItemType itemType,
    String? jsonUrl,
  ) => isar.txn(() async {
    QueryBuilder<Source, Source, QAfterFilterCondition> q() => isar.sources
        .filter()
        .itemTypeEqualTo(itemType)
        .isLocalEqualTo(false)
        .repo((r) => r.jsonUrlEqualTo(jsonUrl));
    final ids = await q().idProperty().findAll();
    final added = await q().isAddedProperty().findAll();
    final obsolete = await q().isObsoleteProperty().findAll();
    return [
      for (var i = 0; i < ids.length; i++)
        (
          id: ids[i],
          isAdded: added[i] ?? false,
          isObsolete: obsolete[i] ?? false,
        ),
    ];
  });

  Future<List<Source>> getAllByIdsAsync(List<int> ids) async =>
      (await isar.sources.getAll(ids)).nonNulls.toList();

  /// 0.7.4: one source by id, else by name and language, among those that have
  /// code. Replaces reading the whole table on the UI thread for each lookup.
  Source? findRunnable(
    String lang,
    String name,
    int? id, {
    bool installedOnly = false,
  }) {
    if (id != null) {
      final s = isar.sources.getSync(id);
      if (s != null &&
          s.sourceCode != null &&
          (!installedOnly ||
              ((s.isActive ?? false) && (s.isAdded ?? false)))) {
        return s;
      }
    }
    return isar.sources
        .filter()
        .nameEqualTo(name, caseSensitive: false)
        .langEqualTo(lang)
        .sourceCodeIsNotNull()
        .optional(
          installedOnly,
          (q) => q.isActiveEqualTo(true).isAddedEqualTo(true),
        )
        .findFirstSync();
  }

  List<Source> getAllOrInstalled({bool installedOnly = false}) {
    var sourcesFilter = isar.sources.filter().idIsNotNull();
    if (installedOnly) {
      sourcesFilter = sourcesFilter.isActiveEqualTo(true).isAddedEqualTo(true);
    }
    return sourcesFilter.findAllSync();
  }

  Source? findByNameAndLang(String? name, String? lang) =>
      isar.sources.filter().nameEqualTo(name).langEqualTo(lang).findFirstSync();

  List<Source> getInstalledByItemType(ItemType itemType) => isar.sources
      .filter()
      .isAddedEqualTo(true)
      .itemTypeEqualTo(itemType)
      .findAllSync();

  // Use composite index (itemType, isAdded) via where() for an index scan,
  // then narrow to isActive=true with a secondary filter on the small result set.
  Stream<List<Source>> watchAddedAndActiveByItemType(ItemType itemType) => isar
      .sources
      .where()
      .itemTypeIsAddedEqualTo(itemType, true)
      .filter()
      .isActiveEqualTo(true)
      .watch(fireImmediately: true);

  Stream<List<Source>> watchWithCodeByItemType(ItemType itemType) => isar
      .sources
      .filter()
      .sourceCodeIsNotEmpty()
      .and()
      .itemTypeEqualTo(itemType)
      .watch(fireImmediately: true);

  bool isNotEmptyActiveByItemTypeLangName(
    ItemType itemType,
    String lang,
    String name,
  ) => isar.sources
      .where()
      .itemTypeIsAddedEqualTo(itemType, true)
      .filter()
      .langContains(lang, caseSensitive: false)
      .and()
      .nameContains(name, caseSensitive: false)
      .and()
      .isActiveEqualTo(true)
      .isNotEmptySync();

  List<Source> getActiveByItemTypeLangName(
    ItemType itemType,
    String lang,
    String name,
  ) => isar.sources
      .where()
      .itemTypeIsAddedEqualTo(itemType, true)
      .filter()
      .langContains(lang, caseSensitive: false)
      .and()
      .nameContains(name, caseSensitive: false)
      .and()
      .isActiveEqualTo(true)
      .findAllSync();

  Stream<List<Source>> watchActiveByItemTypeLangName(
    ItemType itemType,
    String lang,
    String name,
  ) => isar.sources
      .where()
      .itemTypeIsAddedEqualTo(itemType, true)
      .filter()
      .langContains(lang, caseSensitive: false)
      .and()
      .nameContains(name, caseSensitive: false)
      .and()
      .isActiveEqualTo(true)
      .watch(fireImmediately: true);

  List<Source> getPinnedByItemType(ItemType itemType) => isar.sources
      .filter()
      .isPinnedEqualTo(true)
      .and()
      .itemTypeEqualTo(itemType)
      .findAllSync();

  List<Source> getAddedByItemType(ItemType itemType) =>
      isar.sources.where().itemTypeIsAddedEqualTo(itemType, true).findAllSync();

  List<Id> getOrphanedLocalIds() => isar.sources
      .filter()
      .idIsNotNull()
      .isLocalEqualTo(true)
      .isAddedEqualTo(false)
      .idProperty()
      .findAllSync();

  List<Source> getByItemType(ItemType itemType) =>
      isar.sources.filter().itemTypeEqualTo(itemType).findAllSync();

  Stream<List<Source>> watchByItemType(ItemType itemType) =>
      isar.sources.filter().itemTypeEqualTo(itemType).watch(fireImmediately: true);

  // where().isActiveEqualTo() uses the isActive index for an efficient primary
  // scan; itemType and repo-visibility are secondary filters on the smaller set.
  Stream<List<Source>> watchActiveVisibleByItemType(ItemType itemType) => isar
      .sources
      .where()
      .isActiveEqualTo(true)
      .filter()
      .itemTypeEqualTo(itemType)
      .group(
        (q) => q.repoIsNull().or().repo(
          (q) => q.hiddenIsNull().or().hiddenEqualTo(false),
        ),
      )
      .watch(fireImmediately: true);

  // Stamps updatedAt for callers that just want to persist a mutated Source
  // they already hold, without setting the timestamp themselves.
  // 0.7.4: asynchronous, a synchronous transaction blocks the UI thread while
  // another isolate is writing.
  Future<void> save(Source source) => isar.writeTxnQ(() async {
    source.updatedAt = DateTime.now().millisecondsSinceEpoch;
    await isar.sources.put(source);
  });

  /// 0.7.4: sets versionLast of many sources, a few rows per transaction (a
  /// row carries its whole script).
  Future<void> setLatestVersions(Map<int, String?> latest) async {
    final ids = latest.keys.toList();
    for (var i = 0; i < ids.length; i += 20) {
      final part = ids.sublist(i, i + 20 > ids.length ? ids.length : i + 20);
      await isar.writeTxnQ(() async {
        final rows = (await isar.sources.getAll(part)).nonNulls.toList();
        final now = DateTime.now().millisecondsSinceEpoch;
        for (final row in rows) {
          row
            ..versionLast = latest[row.id]
            ..updatedAt = now;
        }
        await isar.sources.putAll(rows);
      });
    }
  }

  Future<void> delete(int id) =>
      dbWriteQueue.run(() => isar.writeTxnQ(() => isar.sources.delete(id)));

  Future<void> clearAll() =>
      isar.writeTxnSyncSafe(() => isar.sources.clearSync());

  // Sync primitive below is for callers already inside a write transaction
  // opened by another repository's transaction()/writeTransaction() (e.g.
  // restoreRepository) — it doesn't queue on its own.
  void putAllSync(List<Source> sources) => isar.sources.putAllSync(sources);

  void clearSync() => isar.sources.clearSync();

  // Marks source as the last one tapped into within itemType, so it sorts
  // first next time; every other source of that itemType loses the flag.
  Future<void> markLastUsed(ItemType itemType, int? sourceId) =>
      dbWriteQueue.run(() => isar.writeTxnQ(() async {
        final sources = await isar.sources
            .filter()
            .idIsNotNull()
            .itemTypeEqualTo(itemType)
            .findAll();
        final updated = sources.map((src) {
          return src
            ..lastUsed = src.id == sourceId
            ..updatedAt = DateTime.now().millisecondsSinceEpoch;
        }).toList();
        await isar.sources.putAll(updated);
      }));

  Future<void> putAll(List<Source> sources) =>
      isar.writeTxnQ(() => isar.sources.putAll(sources));

  Future<void> deleteAll(List<int> ids) =>
      dbWriteQueue.run(() => isar.writeTxnQ(() => isar.sources.deleteAll(ids)));

  // Obsolete/local sources have nothing to reinstall from, so they're fully
  // deleted; everything else just gets its code/flags cleared so it drops
  // back to "not installed" without losing its browse-list entry. Either way
  // its preferences (both value tables) are wiped, since they're meaningless
  // once the source is gone or has no code to read them.
  Future<void> uninstall(WidgetRef ref, Source source) => dbWriteQueue.run(() async {
    final sourcePrefsIds = isar.sourcePreferences
        .filter()
        .sourceIdEqualTo(source.id!)
        .idProperty()
        .findAllSync();
    final sourcePrefsStringIds = isar.sourcePreferenceStringValues
        .filter()
        .sourceIdEqualTo(source.id!)
        .idProperty()
        .findAllSync();
    await isar.writeTxnSyncSafe(() {
      if ((source.isObsolete ?? false) || (source.isLocal ?? false)) {
        isar.sources.deleteSync(source.id!);
        ref
            .read(synchingProvider(syncId: 1).notifier)
            .addChangedPart(ActionType.removeExtension, source.id, "{}", false);
      } else {
        isar.sources.putSync(
          source
            ..sourceCode = ""
            ..isAdded = false
            ..isPinned = false
            ..versionLast = source.version
            ..updatedAt = DateTime.now().millisecondsSinceEpoch,
        );
      }
      isar.sourcePreferences.deleteAllSync(sourcePrefsIds);
      isar.sourcePreferenceStringValues.deleteAllSync(sourcePrefsStringIds);
    });
  });

  // Escape hatch for source-rooted transactions too specific to name.
  // 0.7.1 (restore theo lô, bản vá Antigravity L/02): mở giao dịch ghi như
  // các repository khác để restore.dart không chạm isar trực tiếp.
  Future<T> writeTransaction<T>(T Function() body) =>
      isar.writeTxnSyncSafe(body);

  Future<List<Source>> getAllAsync() =>
      isar.sources.filter().idIsNotNull().findAll();

  Future<T> transaction<T>(FutureOr<T> Function() body) =>
      dbWriteQueue.run(body);
}

final sourceRepository = SourceRepository();
