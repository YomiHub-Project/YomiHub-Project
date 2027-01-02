import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mangayomi/modules/widgets/base_library_tab_screen.dart';
import 'package:mangayomi/modules/widgets/custom_sliver_grouped_list_view.dart';
import 'package:mangayomi/repositories/manga_repository.dart';
import 'package:mangayomi/repositories/update_repository.dart';
import 'package:mangayomi/models/chapter.dart';
import 'package:mangayomi/models/update.dart';
import 'package:mangayomi/models/manga.dart';
import 'package:mangayomi/modules/updates/widgets/series_updates.dart';
import 'package:mangayomi/modules/updates/widgets/update_chapter_list_tile_widget.dart';
import 'package:mangayomi/modules/updates/update_errors_screen.dart';
import 'package:mangayomi/services/update_errors_provider.dart';
import 'package:mangayomi/modules/history/providers/isar_providers.dart';
import 'package:mangayomi/providers/l10n_providers.dart';
import 'package:mangayomi/services/library_updater.dart';
import 'package:mangayomi/utils/date.dart';
import 'package:mangayomi/utils/platform_utils.dart';
import 'package:mangayomi/yomihub/perf/updates_preload.dart';
import 'package:mangayomi/yomihub/ui/keyed_stream_builder.dart';
import 'package:mangayomi/modules/widgets/error_text.dart';
import 'package:mangayomi/modules/widgets/progress_center.dart';
import 'package:mangayomi/utils/extensions/build_context_extensions.dart';

class UpdatesScreen extends ConsumerStatefulWidget {
  const UpdatesScreen({super.key});

  @override
  ConsumerState<UpdatesScreen> createState() => _UpdatesScreenState();
}

class _UpdatesScreenState extends BaseLibraryTabScreenState<UpdatesScreen> {
  bool _isLoading = false;

  @override
  String get title => l10nLocalizations(context)!.updates;

  @override
  Widget buildTab(ItemType type) {
    return Padding(
      padding: const EdgeInsets.only(top: 10),
      child: UpdateTab(
        itemType: type,
        query: textEditingController.text,
        isLoading: _isLoading,
      ),
    );
  }

  @override
  Widget buildTabLabel(ItemType type, String label) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Tab(text: label),
        const SizedBox(width: 8),
        _updateNumbers(ref, type),
      ],
    );
  }

  @override
  List<Widget> buildExtraActions(BuildContext context) {
    final l10n = l10nLocalizations(context)!;

    return [
      if (ref.watch(updateErrorsProvider).isNotEmpty)
        IconButton(
          splashRadius: 20,
          tooltip: context.l10n.error,
          icon: Icon(
            Icons.error_outline,
            color: Theme.of(context).colorScheme.error,
          ),
          onPressed: () => Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => const UpdateErrorsScreen()),
          ),
        ),
      // While an update is running this is the way to stop it, the same as on
      // the library screen. Watching the provider rather than this screen's own
      // flag means the button is also correct for an update started elsewhere.
      if (ref.watch(libraryUpdateProvider.select((s) => s.running)))
        IconButton(
          splashRadius: 20,
          tooltip: l10n.cancel,
          icon: Icon(
            Icons.stop_circle_outlined,
            color: Theme.of(context).hintColor,
          ),
          onPressed: () =>
              ref.read(libraryUpdateProvider.notifier).requestCancel(),
        )
      else
        IconButton(
          splashRadius: 20,
          tooltip: l10n.refresh,
          icon: Icon(
            Icons.refresh_outlined,
            color: Theme.of(context).hintColor,
          ),
          onPressed: _updateLibrary,
        ),
      IconButton(
        splashRadius: 20,
        icon: Icon(
          Icons.delete_sweep_outlined,
          color: Theme.of(context).hintColor,
        ),
        onPressed: () {
          showDialog(
            context: context,
            builder: (dialogContext) => AlertDialog(
              title: Text(l10n.remove_everything),
              content: Text(l10n.remove_all_update_msg),
              actions: [
                TextButton(
                  onPressed: () => Navigator.of(dialogContext).pop(),
                  child: Text(l10n.cancel),
                ),
                TextButton(
                  onPressed: () async {
                    Navigator.of(dialogContext).pop();
                    await _clearUpdates();
                  },
                  child: Text(l10n.ok),
                ),
              ],
            ),
          );
        },
      ),
    ];
  }

  Future<void> _updateLibrary() async {
    try {
      setState(() => _isLoading = true);
      final itemType = getCurrentItemType();
      final mangaList = await mangaRepository
          .getFavoritesNonLocalArchiveByItemType(itemType);
      if (!mounted) return;
      await updateLibrary(
        ref: ref,
        context: context,
        mangaList: mangaList,
        itemType: itemType,
      );
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  Future<void> _clearUpdates() async {
    final idsToDelete = await updateRepository.getIdsByItemType(
      getCurrentItemType(),
    );
    if (idsToDelete.isEmpty) return;
    await updateRepository.deleteAll(ref, idsToDelete);
  }
}

class UpdateTab extends ConsumerStatefulWidget {
  final String query;
  final ItemType itemType;
  final bool isLoading;
  const UpdateTab({
    required this.itemType,
    required this.query,
    required this.isLoading,
    super.key,
  });

  @override
  ConsumerState<UpdateTab> createState() => _UpdateTabState();
}

class _UpdateTabState extends ConsumerState<UpdateTab>
    with AutomaticKeepAliveClientMixin {
  @override
  bool get wantKeepAlive => true;

  bool _loadingMore = false;

  /// Folded series rows the reader opened (0.7.7).
  final _openSeries = <String>{};

  // Memoize grouped rows across rebuilds (e.g. toggling a folded row)
  // so CustomSliverGroupedListView's listEquals check can skip re-sorting.
  List<Update>? _groupedSource;
  int _groupedWindow = -1;
  int _groupedGen = -1;
  int _groupedMangasLen = -1;
  int _groupedChaptersLen = -1;
  int _groupedResolvedLen = -1;
  bool _groupedFold = false;
  List<SeriesDayUpdates> _grouped = const [];

  List<SeriesDayUpdates> _groupedUpdates(
    List<Update> entries,
    UpdateTabCache cache,
    List<Update> resolved,
    Map<int, Chapter> chapterByUpdateId,
  ) {
    final fold = !isTv;
    if (identical(_groupedSource, entries) &&
        _groupedWindow == cache.window &&
        _groupedGen == cache.gen &&
        _groupedMangasLen == cache.mangas.length &&
        _groupedChaptersLen == chapterByUpdateId.length &&
        _groupedResolvedLen == resolved.length &&
        _groupedFold == fold) {
      return _grouped;
    }
    _groupedSource = entries;
    _groupedWindow = cache.window;
    _groupedGen = cache.gen;
    _groupedMangasLen = cache.mangas.length;
    _groupedChaptersLen = chapterByUpdateId.length;
    _groupedResolvedLen = resolved.length;
    _groupedFold = fold;
    _grouped = groupUpdatesBySeries(
      resolved,
      fold: fold,
      mangaIdOf: (u) => chapterByUpdateId[u.id]?.mangaId,
      dayOf: (u) => _updateDayKey(u.date),
    );
    return _grouped;
  }

  static String _updateDayKey(String? raw) {
    final dt = DateTime.fromMillisecondsSinceEpoch(
      int.tryParse(raw ?? '') ?? 0,
    );
    return DateTime(dt.year, dt.month, dt.day).toString();
  }

  /// Resolves the next rows off the UI thread, then shows them.
  Future<void> _loadMore(List<Update> entries) async {
    if (_loadingMore) return;
    _loadingMore = true;
    try {
      await growUpdateWindow(entries, widget.itemType);
    } finally {
      _loadingMore = false;
      if (mounted) setState(() {});
    }
  }

  @override
  Widget build(BuildContext context) {
    super.build(context);
    final l10n = l10nLocalizations(context)!;
    final update = ref.watch(
      getAllUpdateStreamProvider(
        itemType: widget.itemType,
        search: widget.query,
      ),
    );
    return Stack(
      children: [
        update.when(
          data: (entries) {
            // Only the rows already resolved off the UI thread are shown;
            // nothing in build() reads the database.
            final cache = updateTabCache(widget.itemType);
            final mangaById = cache.mangas;
            final shown = entries.take(cache.window).toList();
            final chapterByUpdateId = <int, Chapter>{};
            for (final e in shown) {
              final c = e.chapter.isLoaded ? e.chapter.value : null;
              if (c != null) chapterByUpdateId[e.id!] = c;
            }

            // Both maps above skip an entry that no longer resolves, and the
            // itemBuilder below then asserted it was there. An update whose
            // chapter has been deleted (a refresh cleaning up duplicates) or
            // whose manga has left the library therefore threw mid-build, and
            // in a release build a throwing child is replaced by a plain grey
            // box, leaving the list ending in scrollable grey. Drop those
            // updates instead: the row has nothing left to show anyway.
            final resolved = shown.where((e) {
              final chapter = chapterByUpdateId[e.id];
              return chapter != null && mangaById.containsKey(chapter.mangaId);
            }).toList();

            int? lastUpdated;
            for (final c in chapterByUpdateId.values) {
              final value = mangaById[c.mangaId]?.lastUpdate;
              if (value != null &&
                  (lastUpdated == null || value > lastUpdated)) {
                lastUpdated = value;
              }
            }
            final hasMore = shown.length < entries.length;
            // Every row of the window was dropped (deleted chapters): look
            // further down before saying there is nothing.
            if (resolved.isEmpty && hasMore) {
              WidgetsBinding.instance.addPostFrameCallback(
                (_) => _loadMore(entries),
              );
              return const ProgressCenter();
            }
            if (resolved.isNotEmpty) {
              return NotificationListener<ScrollNotification>(
                onNotification: (n) {
                  if (hasMore && n.metrics.extentAfter < 1500) {
                    _loadMore(entries);
                  }
                  return false;
                },
                child: CustomScrollView(
                slivers: [
                  if (lastUpdated != null)
                    SliverPadding(
                      padding: const EdgeInsets.only(
                        left: 10,
                        right: 10,
                        top: 10,
                        bottom: 20,
                      ),
                      sliver: SliverList(
                        delegate: SliverChildListDelegate.fixed([
                          Text(
                            l10n.library_last_updated(
                              dateFormat(
                                lastUpdated.toString(),
                                ref: ref,
                                context: context,
                                showHOURorMINUTE: true,
                              ),
                            ),
                            style: TextStyle(
                              fontStyle: FontStyle.italic,
                              color: context.secondaryColor,
                            ),
                          ),
                        ]),
                      ),
                    ),
                  CustomSliverGroupedListView<SeriesDayUpdates, String>(
                    elements: _groupedUpdates(
                      entries,
                      cache,
                      resolved,
                      chapterByUpdateId,
                    ),
                    groupBy: (element) => element.day,
                    groupSeparatorBuilder: (String groupByValue) => Padding(
                      padding: const EdgeInsets.only(bottom: 8, left: 12),
                      child: Row(
                        children: [
                          Text(
                            dateFormat(
                              null,
                              context: context,
                              stringDate: groupByValue,
                              ref: ref,
                            ),
                          ),
                        ],
                      ),
                    ),
                    itemBuilder: (context, element) {
                      final manga = mangaById[element.mangaId]!;
                      if (element.updates.length > 1) {
                        return SeriesUpdatesTile(
                          key: ValueKey(element.key),
                          manga: manga,
                          chapters: [
                            for (final u in element.updates)
                              chapterByUpdateId[u.id]!,
                          ],
                          open: _openSeries.contains(element.key),
                          onToggle: () => setState(() {
                            if (!_openSeries.remove(element.key)) {
                              _openSeries.add(element.key);
                            }
                          }),
                        );
                      }
                      final chapter =
                          chapterByUpdateId[element.updates.first.id]!;
                      return UpdateChapterListTileWidget(
                        chapter: chapter,
                        manga: manga,
                        sourceExist: true,
                      );
                    },
                    itemComparator: (item1, item2) =>
                        item1.latest.compareTo(item2.latest),
                    order: GroupedListOrder.DESC,
                  ),
                  if (hasMore)
                    const SliverToBoxAdapter(
                      child: Padding(
                        padding: EdgeInsets.all(16),
                        child: ProgressCenter(),
                      ),
                    ),
                ],
                ),
              );
            }
            return Center(child: Text(l10n.no_recent_updates));
          },
          error: (Object error, StackTrace stackTrace) {
            return ErrorText(error);
          },
          loading: () {
            return const ProgressCenter();
          },
        ),
        if (widget.isLoading)
          const Positioned(
            top: 0,
            left: 0,
            right: 0,
            child: Padding(
              padding: EdgeInsets.only(top: 40),
              child: Center(child: RefreshProgressIndicator()),
            ),
          ),
      ],
    );
  }
}

Widget _updateNumbers(WidgetRef ref, ItemType itemType) {
  return KeyedStreamBuilder<int>(
    streamKey: itemType,
    create: () => updateRepository.watchCountByItemType(itemType),
    builder: (context, snapshot) {
      final count = snapshot.data ?? 0;
      if (count == 0) return const SizedBox.shrink();
      return Badge(
        backgroundColor: Theme.of(context).focusColor,
        label: Text(
          count.toString(),
          style: TextStyle(color: Theme.of(context).textTheme.bodySmall!.color),
        ),
      );
    },
  );
}
