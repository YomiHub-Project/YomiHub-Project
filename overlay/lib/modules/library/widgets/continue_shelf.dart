import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:mangayomi/models/chapter.dart';
import 'package:mangayomi/models/history.dart';
import 'package:mangayomi/models/manga.dart';
import 'package:mangayomi/modules/history/providers/isar_providers.dart';
import 'package:mangayomi/modules/library/widgets/library_entry_utils.dart';
import 'package:mangayomi/modules/widgets/tv_pill.dart';
import 'package:mangayomi/repositories/chapter_repository.dart';
import 'package:mangayomi/repositories/manga_repository.dart';
import 'package:mangayomi/utils/extensions/chapter_extensions.dart';
import 'package:mangayomi/utils/platform_utils.dart' as platform;
import 'package:mangayomi/yomihub/i18n/yomi_tr.dart';
import 'package:mangayomi/yomihub/library/library_badge_stats.dart';
import 'package:mangayomi/yomihub/prefs/yomi_prefs.dart';

/// Hive preference key for showing the "Continue" row in the library.
/// Stored in [YomiPrefs] to avoid Isar schema changes.
const String kShowContinueShelfPrefKey = 'libShowContinueShelf';

bool _isTvEnvironment() => platform.kIsTvBuild || platform.isTv;

/// Returns whether the "Continue" shelf is allowed for [itemType].
///
/// Android TV builds/devices only expose Anime — Comic (`ItemType.manga`) and
/// Novel (`ItemType.novel`) must never appear on TV.
bool isContinueShelfItemTypeAllowed(ItemType itemType, {bool? isTv}) {
  final tv = isTv ?? _isTvEnvironment();
  return !tv || itemType == ItemType.anime;
}

/// True for the TV remote / keyboard Menu key used across the TV UI.
bool isContinueShelfMenuKey(LogicalKeyboardKey key) =>
    key == LogicalKeyboardKey.contextMenu;

int _historyTimestamp(History h) => int.tryParse(h.date ?? '') ?? 0;

int _compareHistoryNewestFirst(History a, History b) {
  final cmp = _historyTimestamp(b).compareTo(_historyTimestamp(a));
  if (cmp != 0) return cmp;
  return (b.updatedAt ?? 0).compareTo(a.updatedAt ?? 0);
}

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
  bool? isTv,
}) {
  final tv = isTv ?? _isTvEnvironment();
  if (!isContinueShelfItemTypeAllowed(itemType, isTv: tv)) return const [];
  if (limit <= 0 || history.isEmpty) return const [];
  final sorted = [...history]..sort(_compareHistoryNewestFirst);
  final seen = <int>{};
  final out = <ContinueEntry>[];
  for (final h in sorted) {
    final chapter = chapterById[h.chapterId];
    final manga = mangaById[chapter?.mangaId ?? h.mangaId];
    if (chapter == null || manga == null || manga.id == null) continue;
    if (manga.itemType != itemType) continue;
    if (tv && manga.itemType != ItemType.anime) continue;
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
/// (ported from Mangayomi 0.9.96). Hidden when disabled or empty, and never
/// shown for Comic/Novel on Android TV.
class ContinueShelf extends ConsumerWidget {
  const ContinueShelf({super.key, required this.itemType});

  final ItemType itemType;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final tv = _isTvEnvironment();
    if (!isContinueShelfItemTypeAllowed(itemType, isTv: tv)) {
      return const SizedBox.shrink();
    }
    if (!ref.watch(continueShelfProvider)) return const SizedBox.shrink();
    final history = ref.watch(getAllHistoryStreamProvider(itemType: itemType));
    final stats = ref.watch(libraryBadgeStatsProvider).asData?.value;
    final entries = history.whenOrNull(
      data: (all) {
        if (all.isEmpty) return const <ContinueEntry>[];
        // Twelve series are shown: no need to read the chapters of a history
        // with thousands of rows each time the library is drawn.
        final rows = ([...all]..sort(_compareHistoryNewestFirst))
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
          isTv: tv,
        );
      },
    );
    if (entries == null || entries.isEmpty) return const SizedBox.shrink();

    return ContinueShelfView(
      itemType: itemType,
      entries: entries,
      coverBuilder: (context, entry) => Image(
        image: resolveCoverImage(entry.manga, ref),
        fit: BoxFit.cover,
      ),
      onOpenChapter: (entry) {
        try {
          if (!entry.chapter.manga.isLoaded) entry.chapter.manga.loadSync();
        } catch (_) {} // removed meanwhile: the entry's own title
        entry.chapter.manga.value ??= entry.manga;
        entry.chapter.pushToReaderView(context);
      },
      onOpenDetail: (entry) =>
          context.push('/manga-reader/detail', extra: entry.manga.id),
    );
  }
}

/// Presentation widget for [ContinueShelf], separated from Isar/Riverpod reads
/// so the TV focus, scrolling, key actions, and TV Anime-only guard can be
/// exercised directly in widget tests.
class ContinueShelfView extends StatelessWidget {
  const ContinueShelfView({
    super.key,
    required this.itemType,
    required this.entries,
    required this.onOpenChapter,
    required this.onOpenDetail,
    this.coverBuilder,
    this.scrollController,
  });

  final ItemType itemType;
  final List<ContinueEntry> entries;
  final void Function(ContinueEntry entry) onOpenChapter;
  final void Function(ContinueEntry entry) onOpenDetail;
  final Widget Function(BuildContext context, ContinueEntry entry)? coverBuilder;
  final ScrollController? scrollController;

  static const double _coverWidth = 96;
  static const double _coverHeight = 144;
  static const double _focusBorderWidth = 3;
  static const double _tileVerticalPadding = 4;

  @override
  Widget build(BuildContext context) {
    final tv = _isTvEnvironment();
    if (!isContinueShelfItemTypeAllowed(itemType, isTv: tv)) {
      return const SizedBox.shrink();
    }
    final visibleEntries = tv
        ? entries.where((e) => e.manga.itemType == ItemType.anime).toList()
        : entries;
    if (visibleEntries.isEmpty) return const SizedBox.shrink();

    final theme = Theme.of(context);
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
        (_tileVerticalPadding * 2) +
        (_coverHeight + _focusBorderWidth * 2) +
        6 +
        linesOf(titleStyle, 2) +
        2 +
        linesOf(subStyle, 1) +
        4;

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
            controller: scrollController,
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 16),
            itemCount: visibleEntries.length,
            separatorBuilder: (_, _) => const SizedBox(width: 12),
            itemBuilder: (context, i) {
              final e = visibleEntries[i];
              return _ContinueShelfTile(
                entry: e,
                coverWidth: _coverWidth,
                coverHeight: _coverHeight,
                focusBorderWidth: _focusBorderWidth,
                verticalPadding: _tileVerticalPadding,
                titleStyle: titleStyle,
                subStyle: subStyle,
                cover: coverBuilder?.call(context, e),
                onOpenChapter: () => onOpenChapter(e),
                onOpenDetail: () => onOpenDetail(e),
              );
            },
          ),
        ),
        const SizedBox(height: 8),
      ],
    );
  }
}

class _ContinueShelfTile extends StatefulWidget {
  const _ContinueShelfTile({
    required this.entry,
    required this.coverWidth,
    required this.coverHeight,
    required this.focusBorderWidth,
    required this.verticalPadding,
    required this.titleStyle,
    required this.subStyle,
    required this.cover,
    required this.onOpenChapter,
    required this.onOpenDetail,
  });

  final ContinueEntry entry;
  final double coverWidth;
  final double coverHeight;
  final double focusBorderWidth;
  final double verticalPadding;
  final TextStyle titleStyle;
  final TextStyle subStyle;
  final Widget? cover;
  final VoidCallback onOpenChapter;
  final VoidCallback onOpenDetail;

  @override
  State<_ContinueShelfTile> createState() => _ContinueShelfTileState();
}

class _ContinueShelfTileState extends State<_ContinueShelfTile> {
  final TvSelectKey _selectKey = TvSelectKey();
  bool _hasFocus = false;
  bool _focused = false;

  @override
  void initState() {
    super.initState();
    FocusManager.instance.addHighlightModeListener(_onHighlightModeChanged);
  }

  @override
  void dispose() {
    FocusManager.instance.removeHighlightModeListener(_onHighlightModeChanged);
    super.dispose();
  }

  bool _shouldShowFocus(bool hasFocus) =>
      hasFocus &&
      (_isTvEnvironment() ||
          FocusManager.instance.highlightMode ==
              FocusHighlightMode.traditional);

  void _onHighlightModeChanged(FocusHighlightMode mode) {
    final show = _shouldShowFocus(_hasFocus);
    if (mounted && show != _focused) {
      setState(() => _focused = show);
    }
  }

  void _onFocusChange(bool hasFocus) {
    _hasFocus = hasFocus;
    if (!hasFocus) {
      _selectKey.reset();
    }
    final show = _shouldShowFocus(hasFocus);
    if (mounted && show != _focused) {
      setState(() => _focused = show);
    }
    if (hasFocus && mounted && Scrollable.maybeOf(context) != null) {
      Scrollable.ensureVisible(
        context,
        alignment: 0.5,
        duration: const Duration(milliseconds: 200),
        curve: Curves.easeOut,
      );
    }
  }

  KeyEventResult _handleKeyEvent(FocusNode node, KeyEvent event) {
    if (event is KeyDownEvent && isContinueShelfMenuKey(event.logicalKey)) {
      _selectKey.reset();
      widget.onOpenDetail();
      return KeyEventResult.handled;
    }
    return _selectKey.handle(
      event,
      onTap: widget.onOpenChapter,
      onLongPress: widget.onOpenDetail,
    );
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final tileWidth = widget.coverWidth + widget.focusBorderWidth * 2;
    final outerRadius = BorderRadius.circular(8 + widget.focusBorderWidth);
    final id = widget.entry.manga.id;

    // Wrap above InkWell without taking focus so select/Menu keys resolve here
    // while directional arrow keys (Up/Down/Left/Right) pass through freely.
    return Focus(
      canRequestFocus: false,
      skipTraversal: true,
      onKeyEvent: _handleKeyEvent,
      child: Padding(
        padding: EdgeInsets.symmetric(vertical: widget.verticalPadding),
        child: SizedBox(
          width: tileWidth,
          child: Material(
            key: id != null ? ValueKey('continue_shelf_card_$id') : null,
            color: _focused
                ? scheme.primary.withValues(alpha: 0.12)
                : Colors.transparent,
            elevation: _focused ? 4 : 0,
            shadowColor: scheme.primary.withValues(alpha: 0.35),
            borderRadius: outerRadius,
            child: InkWell(
              borderRadius: outerRadius,
              onFocusChange: _onFocusChange,
              onTap: widget.onOpenChapter,
              onLongPress: widget.onOpenDetail,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  AnimatedContainer(
                    key: id != null ? ValueKey('continue_shelf_cover_$id') : null,
                    duration: const Duration(milliseconds: 130),
                    curve: Curves.easeOut,
                    decoration: BoxDecoration(
                      borderRadius: outerRadius,
                      border: Border.all(
                        color: _focused ? scheme.primary : Colors.transparent,
                        width: widget.focusBorderWidth,
                      ),
                      boxShadow: _focused
                          ? [
                              BoxShadow(
                                color: scheme.primary.withValues(alpha: 0.35),
                                blurRadius: 10,
                                spreadRadius: 1,
                                offset: const Offset(0, 2),
                              ),
                            ]
                          : null,
                    ),
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(8),
                      child: SizedBox(
                        width: widget.coverWidth,
                        height: widget.coverHeight,
                        child: Stack(
                          fit: StackFit.expand,
                          children: [
                            widget.cover ??
                                ColoredBox(
                                  color: scheme.surfaceContainerHighest,
                                ),
                            if (widget.entry.progress > 0)
                              Positioned(
                                left: 0,
                                right: 0,
                                bottom: 0,
                                child: LinearProgressIndicator(
                                  value: widget.entry.progress,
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
                  ),
                  const SizedBox(height: 6),
                  Padding(
                    padding: EdgeInsets.symmetric(
                      horizontal: widget.focusBorderWidth,
                    ),
                    child: Text(
                      widget.entry.manga.name ?? '',
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: widget.titleStyle,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Padding(
                    padding: EdgeInsets.symmetric(
                      horizontal: widget.focusBorderWidth,
                    ),
                    child: Text(
                      widget.entry.chapter.name ?? '',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: widget.subStyle,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
