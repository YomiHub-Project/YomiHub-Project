import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mangayomi/models/chapter.dart';
import 'package:mangayomi/models/history.dart';
import 'package:mangayomi/models/manga.dart';
import 'package:mangayomi/modules/library/widgets/continue_shelf.dart';
import 'package:mangayomi/utils/platform_utils.dart' as platform;

Manga _manga(
  int id,
  String name, {
  ItemType type = ItemType.anime,
  bool? favorite = true,
}) => Manga(
  id: id,
  source: 'Src',
  author: '',
  artist: '',
  genre: const [],
  imageUrl: '',
  lang: 'vi',
  link: '',
  name: name,
  status: Status.ongoing,
  description: '',
  sourceId: 1,
  itemType: type,
  favorite: favorite,
);

Chapter _chapter(int id, int mangaId, String name) =>
    Chapter(id: id, mangaId: mangaId, name: name);

History _history(
  int id, {
  required int chapterId,
  required int mangaId,
  required String? date,
  int updatedAt = 0,
  ItemType type = ItemType.anime,
}) => History(
  id: id,
  itemType: type,
  chapterId: chapterId,
  mangaId: mangaId,
  date: date,
  updatedAt: updatedAt,
);

ContinueEntry _entry(
  int id, {
  ItemType type = ItemType.anime,
  String? title,
  String? chapterName,
  double progress = 0.5,
}) => ContinueEntry(
  manga: _manga(id, title ?? 'Series $id', type: type),
  chapter: _chapter(id * 10, id, chapterName ?? 'Ep. $id'),
  progress: progress,
);

void main() {
  tearDown(() {
    platform.debugIsTvOverride = null;
    FocusManager.instance.highlightStrategy = FocusHighlightStrategy.automatic;
  });

  group('ContinueShelf TV guard (data & widget)', () {
    test('continueEntries blocks Comic and Novel on TV and keeps Anime', () {
      final mangas = {
        1: _manga(1, 'ComicOne', type: ItemType.manga),
        2: _manga(2, 'NovelOne', type: ItemType.novel),
        3: _manga(3, 'AnimeOne', type: ItemType.anime),
      };
      final chapters = {
        10: _chapter(10, 1, 'Ch. 1'),
        20: _chapter(20, 2, 'Ch. 2'),
        30: _chapter(30, 3, 'Ep. 3'),
      };
      final history = [
        _history(1, chapterId: 10, mangaId: 1, date: '100', type: ItemType.manga),
        _history(2, chapterId: 20, mangaId: 2, date: '200', type: ItemType.novel),
        _history(3, chapterId: 30, mangaId: 3, date: '300', type: ItemType.anime),
      ];

      expect(
        continueEntries(
          history,
          itemType: ItemType.manga,
          chapterById: chapters,
          mangaById: mangas,
          isTv: true,
        ),
        isEmpty,
      );
      expect(
        continueEntries(
          history,
          itemType: ItemType.novel,
          chapterById: chapters,
          mangaById: mangas,
          isTv: true,
        ),
        isEmpty,
      );
      final animeRes = continueEntries(
        history,
        itemType: ItemType.anime,
        chapterById: chapters,
        mangaById: mangas,
        isTv: true,
      );
      expect(animeRes.map((e) => e.manga.id).toList(), [3]);
    });

    testWidgets('ContinueShelf and ContinueShelfView hide Comic/Novel on TV', (
      tester,
    ) async {
      platform.debugIsTvOverride = true;

      await tester.pumpWidget(
        ProviderScope(
          child: MaterialApp(
            home: Scaffold(
              body: Column(
                children: [
                  const ContinueShelf(itemType: ItemType.manga),
                  const ContinueShelf(itemType: ItemType.novel),
                  ContinueShelfView(
                    itemType: ItemType.manga,
                    entries: [_entry(1, type: ItemType.manga)],
                    onOpenChapter: (_) {},
                    onOpenDetail: (_) {},
                  ),
                  ContinueShelfView(
                    itemType: ItemType.novel,
                    entries: [_entry(2, type: ItemType.novel)],
                    onOpenChapter: (_) {},
                    onOpenDetail: (_) {},
                  ),
                ],
              ),
            ),
          ),
        ),
      );
      await tester.pump();

      expect(find.text('Tiếp tục'), findsNothing);
      expect(find.text('Series 1'), findsNothing);
      expect(find.text('Series 2'), findsNothing);
    });

    testWidgets('ContinueShelfView filters out Comic/Novel entries on TV', (
      tester,
    ) async {
      platform.debugIsTvOverride = true;

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: ContinueShelfView(
              itemType: ItemType.anime,
              entries: [
                _entry(1, type: ItemType.manga, title: 'LeakComic'),
                _entry(2, type: ItemType.novel, title: 'LeakNovel'),
                _entry(3, type: ItemType.anime, title: 'ValidAnime'),
              ],
              onOpenChapter: (_) {},
              onOpenDetail: (_) {},
            ),
          ),
        ),
      );
      await tester.pump();

      expect(find.text('LeakComic'), findsNothing);
      expect(find.text('LeakNovel'), findsNothing);
      expect(find.text('ValidAnime'), findsOneWidget);
    });
  });

  group('ContinueShelfView TV focus, scrolling, and keys', () {
    testWidgets('shows clear border, highlight, and elevation when focused', (
      tester,
    ) async {
      platform.debugIsTvOverride = true;
      final theme = ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.teal),
      );

      await tester.pumpWidget(
        MaterialApp(
          theme: theme,
          home: Scaffold(
            body: ContinueShelfView(
              itemType: ItemType.anime,
              entries: [_entry(1), _entry(2)],
              onOpenChapter: (_) {},
              onOpenDetail: (_) {},
            ),
          ),
        ),
      );
      await tester.pump();

      final cardFinder = find.byKey(const ValueKey('continue_shelf_card_1'));
      final coverFinder = find.byKey(const ValueKey('continue_shelf_cover_1'));

      // Unfocused state: transparent border, zero elevation, no shadow.
      var material = tester.widget<Material>(cardFinder);
      var coverBox = tester.widget<AnimatedContainer>(coverFinder);
      var decoration = coverBox.decoration! as BoxDecoration;
      expect(material.elevation, 0);
      expect((decoration.border! as Border).top.color, Colors.transparent);
      expect(decoration.boxShadow, isNull);

      // Focus the first tile via keyboard navigation.
      Focus.of(tester.element(coverFinder)).requestFocus();
      await tester.pumpAndSettle();

      material = tester.widget<Material>(cardFinder);
      coverBox = tester.widget<AnimatedContainer>(coverFinder);
      decoration = coverBox.decoration! as BoxDecoration;
      expect(material.elevation, greaterThan(0));
      expect(material.color, isNot(Colors.transparent));
      expect(
        (decoration.border! as Border).top.color,
        theme.colorScheme.primary,
      );
      expect((decoration.border! as Border).top.width, 3);
      expect(decoration.boxShadow, isNotEmpty);
    });

    testWidgets('scrolls horizontally to keep focused card visible', (
      tester,
    ) async {
      platform.debugIsTvOverride = true;
      final controller = ScrollController();
      addTearDown(controller.dispose);

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: SizedBox(
              width: 320,
              child: ContinueShelfView(
                itemType: ItemType.anime,
                scrollController: controller,
                entries: List.generate(10, (i) => _entry(i + 1)),
                onOpenChapter: (_) {},
                onOpenDetail: (_) {},
              ),
            ),
          ),
        ),
      );
      await tester.pump();
      expect(controller.offset, 0);

      final firstCover = find.byKey(const ValueKey('continue_shelf_cover_1'));
      Focus.of(tester.element(firstCover)).requestFocus();
      await tester.pumpAndSettle();

      for (var i = 0; i < 4; i++) {
        await tester.sendKeyEvent(LogicalKeyboardKey.arrowRight);
        await tester.pumpAndSettle();
      }

      expect(controller.offset, greaterThan(0));
    });

    testWidgets('OK opens chapter; held OK and Menu open detail', (
      tester,
    ) async {
      platform.debugIsTvOverride = true;
      final openedChapters = <int>[];
      final openedDetails = <int>[];

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: ContinueShelfView(
              itemType: ItemType.anime,
              entries: [_entry(7)],
              onOpenChapter: (e) => openedChapters.add(e.manga.id!),
              onOpenDetail: (e) => openedDetails.add(e.manga.id!),
            ),
          ),
        ),
      );
      await tester.pump();

      final cover = find.byKey(const ValueKey('continue_shelf_cover_7'));
      Focus.of(tester.element(cover)).requestFocus();
      await tester.pump();

      // Quick OK press -> opens chapter.
      await tester.sendKeyEvent(LogicalKeyboardKey.select);
      await tester.pump();
      expect(openedChapters, [7]);
      expect(openedDetails, isEmpty);

      // Held OK (Down + Repeat + Up) -> opens detail only.
      await tester.sendKeyDownEvent(LogicalKeyboardKey.select);
      await tester.sendKeyRepeatEvent(LogicalKeyboardKey.select);
      await tester.sendKeyUpEvent(LogicalKeyboardKey.select);
      await tester.pump();
      expect(openedChapters, [7]);
      expect(openedDetails, [7]);

      // Menu key (contextMenu) -> opens detail only.
      await tester.sendKeyEvent(LogicalKeyboardKey.contextMenu);
      await tester.pump();
      expect(openedChapters, [7]);
      expect(openedDetails, [7, 7]);
    });

    testWidgets('Up and Down arrows exit the horizontal shelf', (tester) async {
      platform.debugIsTvOverride = true;
      final topFocus = FocusNode(debugLabel: 'top');
      final bottomFocus = FocusNode(debugLabel: 'bottom');
      addTearDown(topFocus.dispose);
      addTearDown(bottomFocus.dispose);

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                TextButton(
                  focusNode: topFocus,
                  onPressed: () {},
                  child: const Text('Top'),
                ),
                ContinueShelfView(
                  itemType: ItemType.anime,
                  entries: [_entry(1), _entry(2)],
                  onOpenChapter: (_) {},
                  onOpenDetail: (_) {},
                ),
                TextButton(
                  focusNode: bottomFocus,
                  onPressed: () {},
                  child: const Text('Bottom'),
                ),
              ],
            ),
          ),
        ),
      );
      await tester.pump();

      final cover = find.byKey(const ValueKey('continue_shelf_cover_1'));
      final tileFocus = Focus.of(tester.element(cover));

      tileFocus.requestFocus();
      await tester.pump();
      expect(tileFocus.hasFocus, isTrue);

      // Down arrow leaves shelf to bottom button.
      await tester.sendKeyEvent(LogicalKeyboardKey.arrowDown);
      await tester.pump();
      expect(bottomFocus.hasFocus, isTrue);
      expect(tileFocus.hasFocus, isFalse);

      // Up returns to the tile it came from (Flutter keeps the path), and a
      // second Up leaves the shelf to the top button.
      await tester.sendKeyEvent(LogicalKeyboardKey.arrowUp);
      await tester.pump();
      expect(tileFocus.hasFocus, isTrue);

      await tester.sendKeyEvent(LogicalKeyboardKey.arrowUp);
      await tester.pump();
      expect(topFocus.hasFocus, isTrue);
      expect(tileFocus.hasFocus, isFalse);
    });

    testWidgets('touch tap and long-press remain unchanged off-TV', (
      tester,
    ) async {
      platform.debugIsTvOverride = false;
      FocusManager.instance.highlightStrategy =
          FocusHighlightStrategy.alwaysTouch;
      final openedChapters = <int>[];
      final openedDetails = <int>[];

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: ContinueShelfView(
              itemType: ItemType.manga,
              entries: [_entry(5, type: ItemType.manga)],
              onOpenChapter: (e) => openedChapters.add(e.manga.id!),
              onOpenDetail: (e) => openedDetails.add(e.manga.id!),
            ),
          ),
        ),
      );
      await tester.pump();

      final card = find.byKey(const ValueKey('continue_shelf_card_5'));
      final cover = find.byKey(const ValueKey('continue_shelf_cover_5'));

      await tester.tap(card);
      await tester.pump();
      expect(openedChapters, [5]);
      expect(openedDetails, isEmpty);

      // Touch mode should not paint the TV focus ring/elevation.
      final material = tester.widget<Material>(card);
      final decoration =
          tester.widget<AnimatedContainer>(cover).decoration! as BoxDecoration;
      expect(material.elevation, 0);
      expect((decoration.border! as Border).top.color, Colors.transparent);

      await tester.longPress(card);
      await tester.pump();
      expect(openedChapters, [5]);
      expect(openedDetails, [5]);
    });
  });
}
