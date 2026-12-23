// YomiHub 0.7.4 – numbers shown on the navigation bar and the Extensions tabs.
//
// CPU profile, Note 9, seconds 2–45 after launch: 74% of the UI thread was
// `_sourceDeserialize`. The extension badge watched every active source and
// read all of them again, scripts included, after each write to the table; the
// repository refresh at launch wrote once per outdated extension.
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:isar_community/isar.dart';
import 'package:mangayomi/main.dart' show isar;
import 'package:mangayomi/models/manga.dart';
import 'package:mangayomi/models/source.dart';
import 'package:mangayomi/models/update.dart';
import 'package:mangayomi/repositories/update_repository.dart';
import 'package:mangayomi/services/fetch_sources_list.dart' show compareVersions;
import 'package:mangayomi/yomihub/perf/coalesced_watch.dart';

/// Libraries left out of a count.
typedef HiddenTypes = ({bool manga, bool anime, bool novel});

Duration _countInterval() => const Duration(seconds: 1);

/// Installed extensions of each type that have a newer version.
final extensionUpdateCountsProvider = StreamProvider<Map<ItemType, int>>(
  (ref) => yhCoalescedWatch(
    isar.sources.watchLazy(),
    countExtensionUpdates,
    interval: _countInterval,
  ),
);

Future<Map<ItemType, int>> countExtensionUpdates() => isar.txn(() async {
  final q = isar.sources
      .where()
      .isActiveEqualTo(true)
      .filter()
      .isAddedEqualTo(true)
      .not()
      .isObsoleteEqualTo(true);
  final types = await q.itemTypeProperty().findAll();
  final versions = await q.versionProperty().findAll();
  final latest = await q.versionLastProperty().findAll();
  final counts = {for (final t in ItemType.values) t: 0};
  for (var i = 0; i < types.length; i++) {
    if (compareVersions(versions[i] ?? '', latest[i] ?? '') < 0) {
      counts[types[i]] = counts[types[i]]! + 1;
    }
  }
  return counts;
});

/// Unread rows of the Updates screen.
final unreadUpdateCountProvider = StreamProvider.family<int, HiddenTypes>(
  (ref, hidden) => yhCoalescedWatch(
    isar.updates.watchLazy(),
    () => updateRepository.countUnreadExcludingHiddenItemTypes(
      hideManga: hidden.manga,
      hideAnime: hidden.anime,
      hideNovel: hidden.novel,
    ),
    interval: _countInterval,
  ),
);
