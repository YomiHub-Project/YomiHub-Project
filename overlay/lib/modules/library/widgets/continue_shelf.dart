import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:mangayomi/models/chapter.dart';
import 'package:mangayomi/models/history.dart';
import 'package:mangayomi/models/manga.dart';
import 'package:mangayomi/modules/history/providers/isar_providers.dart';
import 'package:mangayomi/modules/library/widgets/library_entry_utils.dart';
import 'package:mangayomi/repositories/chapter_repository.dart';
import 'package:mangayomi/repositories/manga_repository.dart';
import 'package:mangayomi/utils/extensions/chapter_extensions.dart';
import 'package:mangayomi/yomihub/i18n/yomi_tr.dart';
import 'package:mangayomi/yomihub/library/library_badge_stats.dart';
import 'package:mangayomi/yomihub/prefs/yomi_prefs.dart';

/// Hive preference key for showing the "Continue" row in the library.
/// Stored in [YomiPrefs] to avoid Isar schema changes.
const String kShowContinueShelfPrefKey = 'libShowContinueShelf';

class ContinueShelfState extends Notifier<bool> {
  @override
  bool build() =>
      YomiPrefs.isOpen ? YomiPrefs.get<bool>(kShowContinueShelfPrefKey, true) : true;

  void set(bool value) {
    state = value;
    if (YomiPrefs.isOpen) {
      YomiPrefs.set(kShowContinueShelfPrefKey, value);
    }
  }
}

final continueShelfProvider = NotifierProvider<ContinueShelfState, bool>(
  ContinueShelfState.new,
);

/// A series to pick up again: where the reader stopped, and how far through
/// the series that is.
class ContinueEntry {
  const ContinueEntry({
    required this.manga,
    required this.chapter,
    required this.progress,
  });

  final Manga manga;
  final Chapter chapter;

  /// Read chapters over total chapters, 0 to 1.
  final double progress;
}

/// Resolves the most recently read/watched series still in the library for
/// [itemType], each at most once, capped at [limit].
///
/// [chapterById] and [mangaById] are fetched in batch by the caller so the
/// shelf avoids per-row Isar lookups. [chapterProgressByMangaId] comes from
/// background stats so this never triggers synchronous IsarLinks loads.
List<ContinueEntry> continueEntries(
  List<History> history, {
  required ItemType itemType,
  required Map<int, Chapter> chapterById,
  required Map<int, Manga> mangaById,
  Map<int, ({int read, int total})>? chapterProgressByMangaId,
  int limit = 12,
}) {
  if (limit <= 0 || history.isEmpty) return const [];
  int when(History h) => int.tryParse(h.date ?? '') ?? 0;
  final sorted = [...history]
    ..sort((a, b) {
      final cmp = when(b).compareTo(when(a));
      if (cmp != 0) return cmp;
      return (b.updatedAt ?? 0).compareTo(a.updatedAt ?? 0);
    });
  final seen = <int>{};
  final out = <ContinueEntry>[];
  for (final h in sorted) {
    final chapter = chapterById[h.chapterId];
    final manga = mangaById[chapter?.mangaId ?? h.mangaId];
    if (chapter == null || manga == null || manga.id == null) continue;
    if (manga.itemType != itemType) continue;
    if (!(manga.favorite ?? false) || !seen.add(manga.id!)) continue;
    final counts = chapterProgressByMangaId?[manga.id!];
    final progress = counts == null || counts.total <= 0
        ? 0.0
        : (counts.read / counts.total).clamp(0.0, 1.0).toDouble();
    out.add(
      ContinueEntry(manga: manga, chapter: chapter, progress: progress),
    );
    if (out.length == limit) break;
  }
  return out;
}

/// Horizontal "Continue" shelf at the top of the standard library view
/// (ported from Mangayomi 0.9.96). Hidden when disabled or empty.
class ContinueShelf extends ConsumerWidget {
  const ContinueShelf({super.key, required this.itemType});

  final ItemType itemType;

  static const double _coverWidth = 96;
  static const double _coverHeight = 144;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    if (!ref.watch(continueShelfProvider)) return const SizedBox.shrink();
    final history = ref.watch(getAllHistoryStreamProvider(itemType: itemType));
    final stats = ref.watch(libraryBadgeStatsProvider).asData?.value;
    final entries = history.whenOrNull(
      data: (all) {
        if (all.isEmpty) return const <ContinueEntry>[];
        // Twelve series are shown: no need to read the chapters of a history
        // with thousands of rows each time the library is drawn.
        int when(History h) => int.tryParse(h.date ?? '') ?? 0;
        final rows = ([...all]..sort((a, b) => when(b).compareTo(when(a))))
            .take(200)
            .toList();
        final chapterIds = rows.map((h) => h.chapterId).nonNulls.toList();
        if (chapterIds.isEmpty) return const <ContinueEntry>[];
        final chapterById = {
          for (final c in chapterRepository.getAllByIds(chapterIds).nonNulls)
            if (c.id != null) c.id!: c,
        };
        final mangaIds = {
          for (final c in chapterById.values)
            if (c.mangaId != null) c.mangaId!,
          for (final h in rows)
            if (h.mangaId != null) h.mangaId!,
        }.toList();
        if (mangaIds.isEmpty) return const <ContinueEntry>[];
        final mangaById = {
          for (final m in mangaRepository.getAllByIds(mangaIds).nonNulls)
            if (m.id != null) m.id!: m,
        };
        final progressMap = stats == null
            ? null
            : <int, ({int read, int total})>{
                for (final id in mangaById.keys)
                  if (stats.covers(id))
                    id: (read: stats.read[id] ?? 0, total: stats.totalOf(id)),
              };
        return continueEntries(
          rows,
          itemType: itemType,
          chapterById: chapterById,
          mangaById: mangaById,
          chapterProgressByMangaId: progressMap,
        );
      },
    );
    if (entries == null || entries.isEmpty) return const SizedBox.shrink();

    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final titleStyle =
        theme.textTheme.bodySmall?.copyWith(fontWeight: FontWeight.w600) ??
        const TextStyle(fontSize: 12, fontWeight: FontWeight.w600);
    final subStyle =
        theme.textTheme.labelSmall?.copyWith(color: theme.hintColor) ??
        TextStyle(fontSize: 10, color: theme.hintColor);
    final scaler = MediaQuery.textScalerOf(context);
    final ambient = DefaultTextStyle.of(context).style;
    double linesOf(TextStyle style, int count) {
      final painter = TextPainter(
        text: TextSpan(
          text: List.filled(count, 'Hg').join('\n'),
          style: ambient.merge(style),
        ),
        textDirection: TextDirection.ltr,
        textScaler: scaler,
      )..layout();
      final height = painter.height;
      painter.dispose();
      return height;
    }

    final tileHeight =
        _coverHeight + 6 + linesOf(titleStyle, 2) + 2 + linesOf(subStyle, 1);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 6),
          child: Text(
            tr('Tiếp tục'),
            style: theme.textTheme.labelLarge?.copyWith(
              color: theme.hintColor,
            ),
          ),
        ),
        SizedBox(
          height: tileHeight,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 16),
            itemCount: entries.length,
            separatorBuilder: (_, _) => const SizedBox(width: 12),
            itemBuilder: (context, i) {
              final e = entries[i];
              return SizedBox(
                width: _coverWidth,
                child: InkWell(
                  borderRadius: BorderRadius.circular(8),
                  onTap: () {
                    try {
                      if (!e.chapter.manga.isLoaded) e.chapter.manga.loadSync();
                    } catch (_) {} // removed meanwhile: the entry's own title
                    e.chapter.manga.value ??= e.manga;
                    e.chapter.pushToReaderView(context);
                  },
                  onLongPress: () =>
                      context.push('/manga-reader/detail', extra: e.manga.id),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      ClipRRect(
                        borderRadius: BorderRadius.circular(8),
                        child: SizedBox(
                          width: _coverWidth,
                          height: _coverHeight,
                          child: Stack(
                            fit: StackFit.expand,
                            children: [
                              Image(
                                image: resolveCoverImage(e.manga, ref),
                                fit: BoxFit.cover,
                              ),
                              if (e.progress > 0)
                                Positioned(
                                  left: 0,
                                  right: 0,
                                  bottom: 0,
                                  child: LinearProgressIndicator(
                                    value: e.progress,
                                    minHeight: 3,
                                    backgroundColor:
                                        Colors.black.withValues(alpha: 0.45),
                                    valueColor: AlwaysStoppedAnimation<Color>(
                                      scheme.primary,
                                    ),
                                  ),
                                ),
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        e.manga.name ?? '',
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: titleStyle,
                      ),
                      const SizedBox(height: 2),
                      Text(
                        e.chapter.name ?? '',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: subStyle,
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
        ),
        const SizedBox(height: 8),
      ],
    );
  }
}
