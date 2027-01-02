// YomiHub 0.7.7 – from Mangayomi 0.9.96 (`series_updates.dart`), rewritten with
// plain Material: several new chapters of one series on one day make one row.
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:mangayomi/models/chapter.dart';
import 'package:mangayomi/models/manga.dart';
import 'package:mangayomi/models/update.dart';
import 'package:mangayomi/modules/library/widgets/library_entry_utils.dart';
import 'package:mangayomi/modules/updates/widgets/update_chapter_list_tile_widget.dart';
import 'package:mangayomi/modules/widgets/deferred_cover_image.dart';
import 'package:mangayomi/providers/l10n_providers.dart';
import 'package:mangayomi/yomihub/i18n/yomi_tr.dart';

/// One series' new chapters on one day.
class SeriesDayUpdates {
  SeriesDayUpdates({
    required this.mangaId,
    required this.day,
    required this.updates,
  });

  final int mangaId;

  /// The day key the list groups under.
  final String day;

  /// Newest first.
  final List<Update> updates;

  /// When the newest of them arrived, for ordering within the day.
  int get latest => int.tryParse(updates.first.date ?? '') ?? 0;

  String get key => '$mangaId|$day';
}

/// Folds [updates] into one entry per series and day. With [fold] off every
/// update stays an entry of its own (TV, where the remote walks row by row).
List<SeriesDayUpdates> groupUpdatesBySeries(
  List<Update> updates, {
  required int? Function(Update) mangaIdOf,
  required String Function(Update) dayOf,
  bool fold = true,
}) {
  int when(Update u) => int.tryParse(u.date ?? '') ?? 0;
  final groups = <(int, String), List<Update>>{};
  final single = <SeriesDayUpdates>[];
  for (final u in updates) {
    final mangaId = mangaIdOf(u);
    if (mangaId == null) continue;
    final day = dayOf(u);
    if (fold) {
      (groups[(mangaId, day)] ??= []).add(u);
    } else {
      single.add(SeriesDayUpdates(mangaId: mangaId, day: day, updates: [u]));
    }
  }
  if (!fold) return single;
  return [
    for (final MapEntry(key: (mangaId, day), value: list) in groups.entries)
      SeriesDayUpdates(
        mangaId: mangaId,
        day: day,
        updates: list..sort((a, b) => when(b).compareTo(when(a))),
      ),
  ];
}

/// The folded row: cover, name, how many are new; opens onto the chapters.
/// The list owns [open], so a row keeps its state after scrolling away.
class SeriesUpdatesTile extends ConsumerWidget {
  const SeriesUpdatesTile({
    super.key,
    required this.manga,
    required this.chapters,
    required this.open,
    required this.onToggle,
  });

  final Manga manga;

  /// Newest first.
  final List<Chapter> chapters;
  final bool open;
  final VoidCallback onToggle;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final n = chapters.length;
    final count = manga.itemType == ItemType.anime
        ? tr('{p0} tập mới', {'p0': n})
        : context.l10n.n_chapters(n);
    final color = Theme.of(context).textTheme.bodyLarge?.color;
    final allRead = chapters.every((c) => c.isRead ?? false);
    final hints = MaterialLocalizations.of(context);
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Semantics(
          expanded: open,
          child: InkWell(
            onTap: onToggle,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 5),
              child: Row(
                children: [
                  GestureDetector(
                    onTap: () =>
                        context.push('/manga-reader/detail', extra: manga.id),
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(5),
                      child: DeferredCoverImage(
                        width: 40,
                        height: 45,
                        builder: (context) => Image(
                          image: resolveCoverImage(manga, ref),
                          width: 40,
                          height: 45,
                          fit: BoxFit.cover,
                          gaplessPlayback: true,
                          errorBuilder: (_, _, _) =>
                              const SizedBox(width: 40, height: 45),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          manga.name ?? '',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(fontSize: 14, color: color),
                        ),
                        Text(
                          '$count · ${chapters.first.name ?? ''}',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontSize: 11,
                            color: color?.withValues(alpha: allRead ? 0.5 : 1),
                          ),
                        ),
                      ],
                    ),
                  ),
                  Icon(
                    open ? Icons.expand_less : Icons.expand_more,
                    semanticLabel: open ? hints.expandedHint : hints.collapsedHint,
                  ),
                ],
              ),
            ),
          ),
        ),
        if (open)
          Padding(
            padding: const EdgeInsetsDirectional.only(start: 24),
            child: Column(
              children: [
                for (final c in chapters)
                  UpdateChapterListTileWidget(
                    key: ValueKey(c.id),
                    chapter: c,
                    manga: manga,
                    sourceExist: true,
                  ),
              ],
            ),
          ),
      ],
    );
  }
}
