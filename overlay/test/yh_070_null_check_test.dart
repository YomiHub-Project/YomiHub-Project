// YomiHub 0.7.0 – ScanlatorsFilterState.set & detail filter/sort null-safety (log 10/12/2026 01:03:44).
import 'dart:ffi';
import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:isar_community/isar.dart';
import 'package:mangayomi/main.dart' as app;
import 'package:mangayomi/models/category.dart';
import 'package:mangayomi/models/chapter.dart';
import 'package:mangayomi/models/download.dart';
import 'package:mangayomi/models/history.dart';
import 'package:mangayomi/models/manga.dart';
import 'package:mangayomi/models/settings.dart';
import 'package:mangayomi/models/source.dart';
import 'package:mangayomi/models/track.dart';
import 'package:mangayomi/modules/manga/detail/providers/state_providers.dart';
import 'package:mangayomi/utils/extensions/manga_extensions.dart';
import 'package:mangayomi/yomihub/library/library_badge_stats.dart';
import 'package:mangayomi/yomihub/library/library_chapter_stats.dart';

Manga _makeManga({int? id, String name = 'Test Series'}) => Manga(
  id: id ?? Isar.autoIncrement,
  name: name,
  source: 'TestSource',
  author: 'Author',
  artist: 'Artist',
  genre: const ['Action'],
  imageUrl: 'https://example.com/cover.jpg',
  lang: 'en',
  link: '/test',
  status: Status.ongoing,
  description: 'Test description',
  sourceId: 1,
);

void main() {
  late Directory databaseDirectory;
  late Isar database;
  late ProviderContainer container;

  setUpAll(() async {
    if (Platform.isWindows) {
      final candidates = [
        'libisar.dll',
        r'build\windows\x64\runner\Release\libisar.dll',
        r'D:\yh\buildwin\mangayomi\build\windows\x64\runner\Release\libisar.dll',
        r'C:\Users\nguye\AppData\Local\Pub\Cache\hosted\pub.dev\isar_community_flutter_libs-3.3.2\windows\libisar.dll',
      ];
      for (final path in candidates) {
        if (File(path).existsSync()) {
          await Isar.initializeIsarCore(
            libraries: {Abi.windowsX64: File(path).absolute.path},
            download: false,
          );
          return;
        }
      }
    }
    final override = HttpOverrides.current;
    HttpOverrides.global = null;
    try {
      await Isar.initializeIsarCore(download: true);
    } finally {
      HttpOverrides.global = override;
    }
  });

  setUp(() async {
    databaseDirectory = await Directory.systemTemp.createTemp(
      'yomihub-070-null-check-',
    );
    database = await Isar.open(
      [
        MangaSchema,
        ChapterSchema,
        HistorySchema,
        SettingsSchema,
        SourceSchema,
        TrackSchema,
        DownloadSchema,
        CategorySchema,
      ],
      directory: databaseDirectory.path,
      name: 'scanlator_null_check_test',
    );
    app.isar = database;
    await database.writeTxn(() => database.settings.put(Settings()));
    container = ProviderContainer();
  });

  tearDown(() async {
    container.dispose();
    await database.close(deleteFromDisk: true);
    if (await databaseDirectory.exists()) {
      await databaseDirectory.delete(recursive: true);
    }
  });

  Future<Manga> seedMangaWithScanlators() async {
    final manga = _makeManga();
    await database.writeTxn(() async {
      await database.mangas.put(manga);
      final c1 = Chapter(
        mangaId: manga.id,
        name: 'Ch. 1',
        url: '/1',
        scanlator: 'Group A',
      )..manga.value = manga;
      final c2 = Chapter(
        mangaId: manga.id,
        name: 'Ch. 2',
        url: '/2',
        scanlator: 'Group B',
      )..manga.value = manga;
      await database.chapters.putAll([c1, c2]);
      await c1.manga.save();
      await c2.manga.save();
    });
    await manga.chapters.load();
    return manga;
  }

  group('0.7.0 ScanlatorsFilterState & detail filter null-safety', () {
    test(
      'ScanlatorsFilterState.set succeeds on first filter when settings has no entry yet',
      () async {
        final manga = await seedMangaWithScanlators();
        final provider = scanlatorsFilterStateProvider(manga);

        final initial = container.read(provider);
        expect(initial.$1, ['Group A', 'Group B']);
        expect(initial.$2, isEmpty);

        // Previously threw "Null check operator used on a null value" at
        // state_providers.dart:369 (_getFilterScanlator()!) because
        // settingsRepository.save(...) is queued asynchronously.
        final notifier = container.read(provider.notifier);
        notifier.setFilteredList('Group A');
        await notifier.set(container.read(provider).$3);

        final updated = container.read(provider);
        expect(updated.$1, ['Group A', 'Group B']);
        expect(updated.$2, ['Group A']);
        expect(updated.$3, ['Group A']);

        final filtered = manga.getSortedFilteredChapters();
        expect(filtered.map((c) => c.scanlator).toList(), ['Group B']);
      },
    );

    test(
      'ScanlatorsFilterState.set tolerates existing FilterScanlator with null scanlators',
      () async {
        final manga = await seedMangaWithScanlators();
        await database.writeTxn(() async {
          final s = (await database.settings.get(227))!;
          s.filterScanlatorList = [
            FilterScanlator(mangaId: manga.id, scanlators: null),
          ];
          await database.settings.put(s);
        });

        final provider = scanlatorsFilterStateProvider(manga);
        await container.read(provider.notifier).set(['Group B']);

        final updated = container.read(provider);
        expect(updated.$2, ['Group B']);
        expect(updated.$3, ['Group B']);
      },
    );

    test(
      'ScanlatorsFilterState.set does not throw if provider is disposed mid-save',
      () async {
        final manga = await seedMangaWithScanlators();
        final provider = scanlatorsFilterStateProvider(manga);
        final future = container.read(provider.notifier).set(['Group A']);
        container.dispose();
        await future;
      },
    );

    test(
      'SortChapterState, ChapterFilter*State & getSortedFilteredChapters handle null lists / missing settings',
      () async {
        final manga = await seedMangaWithScanlators();
        await database.writeTxn(() async {
          await database.settings.clear();
        });

        final sort = container.read(
          sortChapterStateProvider(mangaId: manga.id!),
        );
        expect(sort.index, 1);
        expect(
          container
              .read(sortChapterStateProvider(mangaId: manga.id!).notifier)
              .isReverse(),
          isFalse,
        );
        expect(
          container.read(
            chapterFilterDownloadedStateProvider(mangaId: manga.id!),
          ),
          0,
        );
        expect(
          container.read(
            chapterFilterUnreadStateProvider(mangaId: manga.id!),
          ),
          0,
        );
        expect(
          container.read(
            chapterFilterBookmarkedStateProvider(mangaId: manga.id!),
          ),
          0,
        );
        expect(manga.getSortedFilteredChapters().length, 2);
      },
    );

    test('libraryBadgeStats helpers tolerate null scanlators & missing stats', () {
      final manga = _makeManga(id: 7, name: 'M');
      final settings = Settings()
        ..filterScanlatorList = [
          FilterScanlator(mangaId: 7, scanlators: null),
        ];
      final stats = LibraryChapterStats(
        total: const {7: 5},
        read: const {7: 2},
        bookmarked: const {},
        downloaded: const {7: 1},
      );

      expect(libraryUnreadCount(manga, settings, stats), 3);
      expect(libraryDownloadedCount(manga, stats, const {1, 2}), 1);
      expect(
        libraryUnreadCount(manga, settings, null, statsLoading: true),
        0,
      );
    });
  });
}
