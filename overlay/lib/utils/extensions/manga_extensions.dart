import 'package:mangayomi/models/chapter.dart';
import 'package:mangayomi/models/manga.dart';
import 'package:mangayomi/models/settings.dart';
import 'package:mangayomi/repositories/download_repository.dart';
import 'package:mangayomi/repositories/settings_repository.dart';
import 'package:mangayomi/utils/chapter_recognition.dart';
import 'package:mangayomi/yomihub/merge/chapter_origins.dart';

/// Sort/identity keys that only bucket by season if numbering actually
/// repeats across seasons (a real reset) — otherwise chapters key by raw
/// number. Precise (not truncated) so split chapters (12, 12.1, 12.5, ...)
/// sort and dedup correctly instead of colliding at the same integer. A
/// null value means the name had no detectable number at all (e.g.
/// "Special") — distinct from a genuine chapter 0, so callers know not to
/// treat every such chapter as a duplicate of every other one.
const int _maxRawSortKeyCacheSize = 10000;
final _rawSortKeyCache = <(String, String), (int, double?)>{};
final _volumePattern = RegExp(
  r'\b(?:vol|volume|quyển|quyen|tome|band)\.?\s*([0-9]+)',
  caseSensitive: false,
);

/// Single-pass snapshot of filtered/sorted chapters and derived counts so
/// detail screens avoid repeating Isar link copies, sorts, and regex passes.
class SortedFilteredChaptersResult {
  final List<Chapter> chapters;
  final int missingChapterCount;
  final int unrecognizedChapterCount;

  const SortedFilteredChaptersResult({
    required this.chapters,
    required this.missingChapterCount,
    required this.unrecognizedChapterCount,
  });
}

(int, double?) _rawSeasonAndNumberCached(
  ChapterRecognition recognition,
  String mangaTitle,
  String chapterName,
) {
  final key = (mangaTitle, chapterName);
  final cached = _rawSortKeyCache[key];
  if (cached != null) return cached;
  final result = recognition.rawSeasonAndNumber(mangaTitle, chapterName);
  if (_rawSortKeyCache.length >= _maxRawSortKeyCacheSize) {
    _rawSortKeyCache.clear();
  }
  _rawSortKeyCache[key] = result;
  return result;
}

Map<int?, (int, double?)> _rawChapterPairs(
  String mangaTitle,
  List<Chapter> chapterList,
) {
  final recognition = ChapterRecognition();
  return <int?, (int, double?)>{
    for (final c in chapterList)
      c.id: _rawSeasonAndNumberCached(recognition, mangaTitle, c.name ?? ''),
  };
}

Map<int?, double?> _chapterSortKeysFromRaw(
  List<Chapter> chapterList,
  Map<int?, (int, double?)> raw,
) {
  final episodeToSeasons = <double, Set<int>>{};
  for (final pair in raw.values) {
    if (pair.$2 == null) continue;
    episodeToSeasons.putIfAbsent(pair.$2!, () => {}).add(pair.$1);
  }
  final numbered = raw.values.where((pair) => pair.$2 != null).length;
  final seasonLabelled = raw.values
      .where((pair) => pair.$2 != null && pair.$1 > 0)
      .length;
  final mostlySeasonLabelled = numbered > 0 && seasonLabelled / numbered >= 0.5;
  // A single collision is more likely a stray "S1-5 Recap"-style title
  // falsely matching the season regex than a real reset — require several
  // before trusting it, since a genuine per-season reset repeats numbers
  // across many chapters, not just one.
  final collisions = episodeToSeasons.values
      .where((seasons) => seasons.length > 1)
      .length;
  final resets = collisions >= 3 || (collisions >= 1 && mostlySeasonLabelled);
  // YomiHub: light novels (and some manga) restart chapter numbers in every
  // volume ("Volume 2 - Chương 1"). Without the volume, every volume's
  // chapter 1 shares one key, the reading list de-duplicates them away and
  // "next chapter" jumps or stops. When every numbered chapter names its
  // volume and numbers repeat across volumes, sort by (volume, chapter).
  if (!resets) {
    final vols = <int?, int>{};
    var allHaveVol = true;
    for (final c in chapterList) {
      final m = _volumePattern.firstMatch((c.name ?? '').toLowerCase());
      if (m == null) {
        if (raw[c.id]?.$2 == null) continue;
        allHaveVol = false;
        break;
      }
      vols[c.id] = int.parse(m.group(1)!);
    }
    if (allHaveVol && vols.isNotEmpty) {
      final epToVols = <double, Set<int>>{};
      for (final c in chapterList) {
        final ep = raw[c.id]?.$2;
        final v = vols[c.id];
        if (ep == null || v == null) continue;
        epToVols.putIfAbsent(ep, () => {}).add(v);
      }
      final volResets = epToVols.values.where((v) => v.length > 1).length;
      if (volResets >= 2) {
        // Unnumbered parts of a volume (illustrations, prologue…) go to the
        // start of their volume, each with its own key so none is dropped.
        var extra = 0;
        return {
          for (final c in chapterList)
            c.id: vols[c.id] == null
                ? null
                : raw[c.id]?.$2 == null
                ? vols[c.id]! * 100000 + 0.001 * (++extra)
                : vols[c.id]! * 100000 + raw[c.id]!.$2!,
        };
      }
    }
  }
  return {
    for (final entry in raw.entries)
      entry.key: switch (entry.value.$2) {
        null => null,
        final ep =>
          resets
              ? (entry.value.$1 > 0 ? entry.value.$1 * 100000 + ep : ep)
              : ep,
      },
  };
}

Map<int?, double?> _chapterSortKeys(
  String mangaTitle,
  List<Chapter> chapterList,
) => _chapterSortKeysFromRaw(chapterList, _rawChapterPairs(mangaTitle, chapterList));

int _missingChapterCountFromRaw(
  List<Chapter> list,
  Map<int?, (int, double?)> raw,
) {
  final numbers = <int>{};
  for (final c in list) {
    final ep = raw[c.id]?.$2;
    if (ep != null) numbers.add(ep.floor());
  }
  if (numbers.length < 2) return 0;
  var lowest = numbers.first;
  var highest = numbers.first;
  for (final n in numbers) {
    if (n < lowest) lowest = n;
    if (n > highest) highest = n;
  }
  return (highest - lowest + 1) - numbers.length;
}

/// Exposed for unit testing only (avoids needing IsarLinks for [Manga.chapters]).
Map<int?, double?> debugChapterSortKeys(
  String mangaTitle,
  List<Chapter> chapterList,
) => _chapterSortKeys(mangaTitle, chapterList);

extension MangaExtensions on Manga {
  /// Number of unread chapters, excluding chapters from scanlators the user has
  /// filtered out for this manga. Mirrors the chapter list's scanlator filter,
  /// so the library "unread" badge and the unread sort reflect what the user
  /// actually sees rather than counting duplicate chapters from hidden
  /// scanlators (#796).
  int unreadChaptersCount(Settings settings) {
    final filter = settings.filterScanlatorList
        ?.where((e) => e.mangaId == id)
        .firstOrNull
        ?.scanlators;
    if (filter == null || filter.isEmpty) {
      return chapters.where((c) => !(c.isRead ?? false)).length;
    }
    final filterSet = filter.toSet();
    return chapters
        .where((c) => !(c.isRead ?? false) && !filterSet.contains(c.scanlator))
        .length;
  }

  /// Filtered chapters respecting the user's active filters (unread,
  /// bookmarked, downloaded, scanlator). Sorted by chapter number ascending.
  /// Base list — no user-chosen sort, no deduplication.
  (List<Chapter>, Map<int?, double?>, Map<int?, (int, double?)>, int)
  _filteredChaptersWithKeys(
    Settings settings, {
    List<Chapter>? chaptersOverride,
  }) {
    final filterUnread =
        (settings.chapterFilterUnreadList ?? const <ChapterFilterUnread>[])
            .where((e) => e.mangaId == id)
            .firstOrNull
            ?.type ??
        0;

    final filterBookmarked =
        (settings.chapterFilterBookmarkedList ??
                const <ChapterFilterBookmarked>[])
            .where((e) => e.mangaId == id)
            .firstOrNull
            ?.type ??
        0;

    final filterDownloaded =
        (settings.chapterFilterDownloadedList ??
                const <ChapterFilterDownloaded>[])
            .where((e) => e.mangaId == id)
            .firstOrNull
            ?.type ??
        0;

    final scanlators = settings.filterScanlatorList ?? const <FilterScanlator>[];
    final filterScanlatorList =
        scanlators.where((e) => e.mangaId == id).firstOrNull?.scanlators ??
        const <String>[];
    final filterScanlatorSet = filterScanlatorList.isEmpty
        ? const <String>{}
        : filterScanlatorList.toSet();

    final data = chaptersOverride != null
        ? List<Chapter>.from(chaptersOverride)
        : chapters.toList();
    final totalCount = data.length;
    final raw = _rawChapterPairs(name ?? '', data);
    final sortKeys = _chapterSortKeysFromRaw(data, raw);
    // List.sort isn't stable, so chapters tying at the same key (notably
    // every unrecognized-number chapter, which falls back to 0) would
    // otherwise shuffle unpredictably between rebuilds. Break ties by
    // original position to keep them in a consistent, deterministic order.
    final originalIndex = {for (var i = 0; i < data.length; i++) data[i].id: i};
    data.sort((a, b) {
      final cmp = (sortKeys[a.id] ?? 0).compareTo(sortKeys[b.id] ?? 0);
      if (cmp != 0) return cmp;
      return (originalIndex[a.id] ?? 0).compareTo(originalIndex[b.id] ?? 0);
    });

    Set<int> downloadedIds = const <int>{};
    if (filterDownloaded != 0 && data.isNotEmpty) {
      final chapterIds = data.map((c) => c.id).whereType<int>().toList();
      if (chapterIds.isNotEmpty) {
        downloadedIds =
            downloadRepository.getDownloadedIdsAmong(chapterIds).toSet();
      }
    }

    final filtered = <Chapter>[];
    for (final e in data) {
      if (filterUnread == 1 && e.isRead != false) continue;
      if (filterUnread == 2 && e.isRead != true) continue;
      if (filterBookmarked == 1 && e.isBookmarked != true) continue;
      if (filterBookmarked == 2 && e.isBookmarked != false) continue;
      if (filterDownloaded != 0) {
        final dl = downloadedIds.contains(e.id);
        if (filterDownloaded == 1 ? !dl : dl) continue;
      }
      if (filterScanlatorSet.isNotEmpty &&
          filterScanlatorSet.contains(e.scanlator)) {
        continue;
      }
      filtered.add(e);
    }
    return (filtered, sortKeys, raw, totalCount);
  }

  List<Chapter> _applySort(
    List<Chapter> list,
    Map<int?, double?> sortKeys,
    int sortIndex,
    bool reverse,
  ) {
    switch (sortIndex) {
      case 0: // by scanlator, then chapter number
        // Same stability concern as getFilteredChapters: break remaining
        // ties by list's current (already deterministic) order.
        final originalIndex = {
          for (var i = 0; i < list.length; i++) list[i].id: i,
        };
        list.sort((a, b) {
          final s = (a.scanlator ?? '').compareTo(b.scanlator ?? '');
          if (s != 0) return s;
          final cmp = (sortKeys[a.id] ?? 0).compareTo(sortKeys[b.id] ?? 0);
          if (cmp != 0) return cmp;
          return (originalIndex[a.id] ?? 0).compareTo(
            originalIndex[b.id] ?? 0,
          );
        });
        break;
      case 2: // by upload date
        final parsedDates = <int?, int>{
          for (final c in list)
            if (c.dateUpload != null) c.id: int.tryParse(c.dateUpload!) ?? 0,
        };
        list.sort((a, b) {
          if (a.dateUpload == null || b.dateUpload == null) return 0;
          return (parsedDates[a.id] ?? 0).compareTo(parsedDates[b.id] ?? 0);
        });
        break;
      case 3: // by name
        list.sort((a, b) {
          if (a.name == null || b.name == null) return 0;
          return a.name!.compareTo(b.name!);
        });
        break;
      case 1:
      default:
        // _filteredChaptersWithKeys already sorted by chapter number.
        break;
    }

    return reverse ? list : list.reversed.toList();
  }

  List<Chapter> getFilteredChapters([Settings? settingsOverride]) {
    final settings =
        settingsOverride ?? settingsRepository.currentOrNull ?? Settings();
    return _filteredChaptersWithKeys(settings).$1;
  }

  /// Filtered chapters for display in the chapter list UI: same filters as
  /// [getFilteredChapters] with the user's chosen sort order and direction applied.
  List<Chapter> getSortedFilteredChapters() {
    final settings = settingsRepository.currentOrNull ?? Settings();
    final sortChapterEntry =
        (settings.sortChapterList ?? const <SortChapter>[])
            .where((e) => e.mangaId == id)
            .firstOrNull ??
        SortChapter(mangaId: id, index: 1, reverse: false);
    final sortIndex = sortChapterEntry.index ?? 1;
    final reverse = sortChapterEntry.reverse ?? false;

    final (list, sortKeys, _, _) = _filteredChaptersWithKeys(settings);
    return _applySort(list, sortKeys, sortIndex, reverse);
  }

  /// Single-pass version of [getSortedFilteredChapters], [missingChapterCount]
  /// and [unrecognizedChapterNumberCount] for the detail screen.
  SortedFilteredChaptersResult getSortedFilteredChaptersWithMetrics({
    List<Chapter>? chaptersOverride,
    bool computeUnrecognized = false,
  }) {
    final settings = settingsRepository.currentOrNull ?? Settings();
    final sortChapterEntry =
        (settings.sortChapterList ?? const <SortChapter>[])
            .where((e) => e.mangaId == id)
            .firstOrNull ??
        SortChapter(mangaId: id, index: 1, reverse: false);
    final sortIndex = sortChapterEntry.index ?? 1;
    final reverse = sortChapterEntry.reverse ?? false;

    final (list, sortKeys, raw, totalCount) = _filteredChaptersWithKeys(
      settings,
      chaptersOverride: chaptersOverride,
    );
    final missingCount = _missingChapterCountFromRaw(list, raw);
    var unrecognizedCount = 0;
    if (computeUnrecognized) {
      final filteredKeys = list.length == totalCount
          ? sortKeys
          : _chapterSortKeysFromRaw(list, raw);
      for (final c in list) {
        if (filteredKeys[c.id] == null) unrecognizedCount++;
      }
    }
    final sorted = _applySort(list, sortKeys, sortIndex, reverse);
    return SortedFilteredChaptersResult(
      chapters: sorted,
      missingChapterCount: missingCount,
      unrecognizedChapterCount: unrecognizedCount,
    );
  }

  /// Filtered chapters ready for sequential reading: same filters as
  /// [getFilteredChapters] but with duplicate chapter numbers collapsed to a
  /// single entry so the reader advances to the next story chapter rather than
  /// another scanlator's copy of the same one. Chapters with no detectable
  /// number (key is null — e.g. "Special") are never collapsed: there is no
  /// reliable way to tell them apart, so treating them all as duplicates
  /// would silently drop real chapters instead of just scanlator copies.
  List<Chapter> getChapterListForReading() {
    final settings = settingsRepository.currentOrNull ?? Settings();
    final (list, allSortKeys, raw, totalCount) = _filteredChaptersWithKeys(
      settings,
    );
    final sortKeys = list.length == totalCount
        ? allSortKeys
        : _chapterSortKeysFromRaw(list, raw);
    // 0.5.7 (Feature Check 37): a merged title with a remembered read source
    // opens that source's copy of each chapter; other sources fill the gaps.
    final preferred = ChapterOrigins.preferredSource(id);
    if (preferred != null) {
      return ChapterOrigins.pickForReading(
        list,
        (c) => sortKeys[c.id],
        owner: this,
        preferred: preferred,
      );
    }
    final seen = <double>{};
    return list.where((c) {
      final key = sortKeys[c.id];
      return key == null || seen.add(key);
    }).toList();
  }

  /// Number of currently-filtered chapters whose name has no detectable
  /// chapter/episode number at all — surfaced to the user since it means
  /// automatic sort/dedup can't place them reliably.
  int unrecognizedChapterNumberCount() {
    final settings = settingsRepository.currentOrNull ?? Settings();
    final (list, allSortKeys, raw, totalCount) = _filteredChaptersWithKeys(
      settings,
    );
    final sortKeys = list.length == totalCount
        ? allSortKeys
        : _chapterSortKeysFromRaw(list, raw);
    return list.where((c) => sortKeys[c.id] == null).length;
  }

  /// Count of whole numbers missing from the recognized chapter sequence —
  /// e.g. chapters 1, 2, 4, 5 present means 1 (chapter 3) is missing. Decimal
  /// extras (12.5) are floored into their whole chapter, since they aren't
  /// part of the main numbering. Season-bucketed keys are unbucketed back to
  /// their raw episode number first, since gaps only make sense within one
  /// season's own numbering, not across a season * 100000 jump.
  int missingChapterCount() {
    final settings = settingsRepository.currentOrNull ?? Settings();
    final (list, _, raw, _) = _filteredChaptersWithKeys(settings);
    return _missingChapterCountFromRaw(list, raw);
  }
}
