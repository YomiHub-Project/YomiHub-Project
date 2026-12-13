import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mangayomi/modules/main_view/providers/tv_mode_provider.dart';
import 'package:mangayomi/modules/more/settings/appearance/appearance_screen.dart';
import 'package:mangayomi/modules/more/settings/reader/providers/reader_state_provider.dart';
import 'package:mangayomi/providers/l10n_providers.dart';
import 'package:mangayomi/utils/platform_utils.dart';
import 'package:mangayomi/yomihub/ui/ui_style.dart';

class CustomNavigationSettings extends ConsumerStatefulWidget {
  const CustomNavigationSettings({super.key});

  @override
  ConsumerState<CustomNavigationSettings> createState() =>
      _CustomNavigationSettingsState();
}

class _CustomNavigationSettingsState
    extends ConsumerState<CustomNavigationSettings> {
  static const _tvHiddenNavs = {
    '/MangaLibrary',
    '/NovelLibrary',
    '/playBooks',
    '/booru',
    '/bookshelf',
  };

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final navigationOrder = ref.watch(navigationOrderStateProvider);
    final hideItems = ref.watch(hideItemsStateProvider);
    final mergeLibraryNavMobile = ref.watch(mergeLibraryNavMobileStateProvider);
    final animeOnly = ref.watch(animeOnlyTvModeProvider);
    final hideNonAnime = kIsTvBuild || animeOnly;
    final visibleOrder = hideNonAnime
        ? navigationOrder.where((e) => !_tvHiddenNavs.contains(e)).toList()
        : navigationOrder;
    return Scaffold(
      appBar: AppBar(title: Text(l10n.reorder_navigation)),
      body: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 15),
        child: ReorderableListView.builder(
          header: Padding(
            padding: const EdgeInsets.symmetric(vertical: 10),
            child: Column(
              children: [
                if (!kIsTvBuild)
                  SwitchListTile(
                    value: animeOnly,
                    title: const Text('Anime-only TV layout'),
                    subtitle: const Text(
                      'Hide the manga & novel libraries (on by default on TV)',
                    ),
                    onChanged: (value) {
                      ref.read(animeOnlyTvModeProvider.notifier).set(value);
                    },
                  ),
                // YomiHub 0.5.7 (U11): the "Moi" UI style already merges the
                // library, so the switch is hidden there.
                if (!YomiUi.isModern)
                SwitchListTile(
                  value: mergeLibraryNavMobile,
                  title: Text(context.l10n.merge_library_nav_mobile),
                  onChanged: (value) {
                    ref
                        .read(mergeLibraryNavMobileStateProvider.notifier)
                        .set(value);
                  },
                ),
              ],
            ),
          ),
          buildDefaultDragHandles: false,
          itemCount: visibleOrder.length,
          itemBuilder: (context, index) {
            final navigation = visibleOrder[index];
            return Row(
              key: Key('navigation_$navigation'),
              children: [
                ReorderableDragStartListener(
                  index: index,
                  child: const Icon(Icons.drag_handle),
                ),
                Expanded(
                  child: SwitchListTile(
                    key: Key(navigation),
                    dense: true,
                    value: !hideItems.contains(navigation),
                    onChanged:
                        [
                          "/more",
                          "/browse",
                        ].any((element) => element == navigation)
                        ? null
                        : (value) {
                            final temp = hideItems.toList();
                            if (!value && !hideItems.contains(navigation)) {
                              temp.add(navigation);
                            } else if (value) {
                              temp.remove(navigation);
                            }
                            ref.read(hideItemsStateProvider.notifier).set(temp);
                          },
                    title: Text(navigationItems[navigation]!),
                  ),
                ),
              ],
            );
          },
          onReorderItem: (oldIndex, newIndex) {
            final reordered = visibleOrder.toList();
            if (oldIndex < newIndex) {
              final draggedItem = reordered[oldIndex];
              for (var i = oldIndex; i < newIndex - 1; i++) {
                reordered[i] = reordered[i + 1];
              }
              reordered[newIndex - 1] = draggedItem;
            } else {
              final draggedItem = reordered[oldIndex];
              for (var i = oldIndex; i > newIndex; i--) {
                reordered[i] = reordered[i - 1];
              }
              reordered[newIndex] = draggedItem;
            }
            final updatedOrder = hideNonAnime
                ? [
                    ...reordered,
                    ...navigationOrder.where(_tvHiddenNavs.contains),
                  ]
                : reordered;
            ref
                .read(navigationOrderStateProvider.notifier)
                .set(updatedOrder);
          },
        ),
      ),
    );
  }
}
