import 'package:mangayomi/models/chapter.dart';
import 'package:mangayomi/models/manga.dart';

/// Lightweight O(N) cache stamp for the merged-source dropdown.
///
/// Covers the owner manga's source identity, [prefsVersion] (from
/// `YomiPrefs.changes.value`), chapter count/order, and per-chapter fields
/// that affect `ChapterOrigins.sourceKey` / `ChapterOrigins.sourceLabel`
/// (`id`, `url` checked by `ChapterOrigins.of`, plus `scanlator` and
/// `updatedAt`).
int mergedSourcesCacheStamp(
  Manga manga,
  List<Chapter> chapters,
  int prefsVersion,
) {
  var stamp = Object.hash(
    manga.id,
    manga.sourceId,
    manga.source,
    manga.lang,
    chapters.length,
    prefsVersion,
  );
  for (final chapter in chapters) {
    stamp = Object.hash(
      stamp,
      chapter.id,
      chapter.url,
      chapter.scanlator,
      chapter.updatedAt,
    );
  }
  return stamp;
}
