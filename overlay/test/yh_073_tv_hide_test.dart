import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:mangayomi/models/manga.dart';
import 'package:mangayomi/models/source.dart';
import 'package:mangayomi/utils/platform_utils.dart';
import 'package:mangayomi/yomihub/library/library_hub.dart';
import 'package:mangayomi/yomihub/plugins/plugin_manager.dart';
import 'package:mangayomi/yomihub/repos/extensions_repo_screen.dart';
import 'package:mangayomi/yomihub/repos/repo_importer.dart';
import 'package:mangayomi/yomihub/vpn/vpn_screen.dart';

void main() {
  tearDown(() => debugIsTvOverride = null);

  group('0.7.3 TV hiding (Film & Movie only)', () {
    test('libraryHubTabs keeps only AnimeLibrary on TV', () {
      const order = [
        '/MangaLibrary',
        '/AnimeLibrary',
        '/NovelLibrary',
        '/playBooks',
        '/booru',
        '/bookshelf',
      ];
      expect(
        libraryHubTabs(order: order, hidden: const [], tv: true),
        ['/AnimeLibrary'],
      );
      expect(
        libraryHubTabs(order: order, hidden: const [], tv: false).length,
        4, // kLibraryHubRoutes: Manga/Anime/Novel/Play Books (Booru, Tủ Sách là mục riêng)
      );
    });

    test('YomiPluginManager.visiblePlugins excludes Comic, Novel, Booru, Paper Bookcase on TV', () {
      debugIsTvOverride = true;
      final ids = YomiPluginManager.visiblePlugins.map((p) => p.id).toList();
      expect(ids, [
        'yomihub-plugin-filter',
        'yomihub-plugin-film-anime',
        'yomi-vpn',
      ]);

      debugIsTvOverride = false;
      expect(YomiPluginManager.visiblePlugins.length, YomiPluginManager.plugins.length);
    });

    test('VpnScreen hides Booru scope and non-anime sources on TV', () {
      final comic = Source(id: 1, name: 'ComicSrc', itemType: ItemType.manga, isAdded: true);
      final anime = Source(id: 2, name: 'AnimeSrc', itemType: ItemType.anime, isAdded: true);
      final novel = Source(id: 3, name: 'NovelSrc', itemType: ItemType.novel, isAdded: true);

      debugIsTvOverride = true;
      expect(VpnScreen.shouldShowBooruScope(), isFalse);
      expect(VpnScreen.isSourceAllowedInScope(comic), isFalse);
      expect(VpnScreen.isSourceAllowedInScope(anime), isTrue);
      expect(VpnScreen.isSourceAllowedInScope(novel), isFalse);

      debugIsTvOverride = false;
      expect(VpnScreen.shouldShowBooruScope(), isTrue);
      expect(VpnScreen.isSourceAllowedInScope(comic), isTrue);
      expect(VpnScreen.isSourceAllowedInScope(novel), isTrue);
    });

    test('ExtensionsRepoScreen and YomiRepoImporter restrict to ItemType.anime on TV', () {
      debugIsTvOverride = true;
      expect(YomiRepoImporter.allowedItemTypesForPlatform(), [ItemType.anime]);
      expect(YomiRepoImporter.isItemTypeAllowed(ItemType.manga), isFalse);
      expect(YomiRepoImporter.isItemTypeAllowed(ItemType.anime), isTrue);
      expect(YomiRepoImporter.isItemTypeAllowed(ItemType.novel), isFalse);
      expect(ExtensionsRepoScreen.visibleItemTypesFor(true), [ItemType.anime]);

      const comicRepo = YomiSuggestedRepo('https://example.com/c.json', 'Comic', note: 'Comic • Mihon');
      const novelRepo = YomiSuggestedRepo('https://example.com/n.json', 'Novel', note: 'Novel • LNReader');
      const animeRepo = YomiSuggestedRepo('https://example.com/a.json', 'Anime', note: 'Film & Movie • Aniyomi');
      expect(ExtensionsRepoScreen.isSuggestedRepoAllowedForTv(comicRepo, true), isFalse);
      expect(ExtensionsRepoScreen.isSuggestedRepoAllowedForTv(novelRepo, true), isFalse);
      expect(ExtensionsRepoScreen.isSuggestedRepoAllowedForTv(animeRepo, true), isTrue);

      debugIsTvOverride = false;
      expect(YomiRepoImporter.allowedItemTypesForPlatform(), ItemType.values);
      expect(ExtensionsRepoScreen.visibleItemTypesFor(false), ItemType.values);
    });

    test('router.dart and main.dart guard non-film TV entry points', () {
      final routerSrc = File('lib/router/router.dart').readAsStringSync();
      expect(routerSrc, contains('name: "mangaReaderView"'));
      expect(routerSrc, contains('name: "novelReaderView"'));
      expect(routerSrc, contains('name: "ebookPdf"'));
      expect(routerSrc, contains("itemType != ItemType.anime"));

      final mainSrc = File('lib/main.dart').readAsStringSync();
      expect(mainSrc, contains("'/MangaLibrary'"));
      expect(mainSrc, contains("'/NovelLibrary'"));
      expect(mainSrc, contains("'/ebookPdf'"));
      expect(mainSrc, contains('if (!tvOnly) addRepos(ItemType.manga'));
      expect(mainSrc, contains('if (!tvOnly) addRepos(ItemType.novel'));
    });
  });
}
