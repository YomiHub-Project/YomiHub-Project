import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mangayomi/models/manga.dart';
import 'package:mangayomi/models/settings.dart';
import 'package:mangayomi/modules/library/providers/library_state_provider.dart';
import 'package:mangayomi/providers/l10n_providers.dart';
import 'package:mangayomi/yomihub/prefs/yomi_prefs.dart';

/// Hive preference key for showing active filter chips in the library.
/// Stored in [YomiPrefs] to avoid Isar schema changes.
const String kShowActiveFilterChipsPrefKey = 'showActiveFilterChips';

/// Whether libraries display active filters as chips. Defaults to `true`.
class ActiveFilterChipsState extends Notifier<bool> {
  @override
  bool build() => YomiPrefs.isOpen
      ? YomiPrefs.get<bool>(kShowActiveFilterChipsPrefKey, true)
      : true;

  void set(bool value) {
    state = value;
    if (YomiPrefs.isOpen) {
      YomiPrefs.set(kShowActiveFilterChipsPrefKey, value);
    }
  }
}

final activeFilterChipsProvider =
    NotifierProvider<ActiveFilterChipsState, bool>(
  ActiveFilterChipsState.new,
);

/// The library's active filters, one chip each (0.7.7, after Mangayomi
/// 0.9.96): a check when it includes, a no-entry sign when it excludes, and a
/// cross that turns it off. Nothing is shown while no filter is on, or when
/// the display toggle is turned off.
class ActiveFilterChips extends ConsumerWidget {
  const ActiveFilterChips({
    super.key,
    required this.itemType,
    required this.settings,
  });

  final ItemType itemType;
  final Settings settings;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    if (!ref.watch(activeFilterChipsProvider)) return const SizedBox.shrink();
    final l10n = l10nLocalizations(context)!;
    // The provider instances the library screen watches (an empty list), so
    // clearing one here refreshes the grid at once.
    const none = <Manga>[];
    final downloaded = mangaFilterDownloadedStateProvider(
      mangaList: none,
      itemType: itemType,
      settings: settings,
    );
    final unread = mangaFilterUnreadStateProvider(
      mangaList: none,
      itemType: itemType,
      settings: settings,
    );
    final started = mangaFilterStartedStateProvider(
      mangaList: none,
      itemType: itemType,
      settings: settings,
    );
    final bookmarked = mangaFilterBookmarkedStateProvider(
      mangaList: none,
      itemType: itemType,
      settings: settings,
    );
    final completed = mangaFilterCompletedStateProvider(
      mangaList: none,
      itemType: itemType,
      settings: settings,
    );
    final tracking = mangaFilterTrackingStateProvider(
      mangaList: none,
      itemType: itemType,
      settings: settings,
    );
    final filters = <(String, int, VoidCallback)>[
      (
        l10n.downloaded,
        ref.watch(downloaded),
        () => ref.read(downloaded.notifier).setType(0),
      ),
      (
        itemType == ItemType.anime ? l10n.unwatched : l10n.unread,
        ref.watch(unread),
        () => ref.read(unread.notifier).setType(0),
      ),
      (
        l10n.started,
        ref.watch(started),
        () => ref.read(started.notifier).setType(0),
      ),
      (
        l10n.bookmarked,
        ref.watch(bookmarked),
        () => ref.read(bookmarked.notifier).setType(0),
      ),
      (
        l10n.completed,
        ref.watch(completed),
        () => ref.read(completed.notifier).setType(0),
      ),
      (
        l10n.tracked,
        ref.watch(tracking),
        () => ref.read(tracking.notifier).setType(0),
      ),
    ].where((f) => f.$2 != 0).toList();
    if (filters.isEmpty) return const SizedBox.shrink();

    final scheme = Theme.of(context).colorScheme;
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      padding: const EdgeInsets.symmetric(horizontal: 12),
      child: Row(
        children: [
          for (final (label, value, clear) in filters)
            Padding(
              padding: const EdgeInsetsDirectional.only(end: 8),
              child: InputChip(
                avatar: Icon(
                  value == 1 ? Icons.check : Icons.block,
                  size: 18,
                  color: value == 1 ? scheme.primary : scheme.error,
                ),
                label: Text(label),
                deleteButtonTooltipMessage: l10n.remove,
                onDeleted: clear,
              ),
            ),
        ],
      ),
    );
  }
}
