import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mangayomi/eval/model/m_manga.dart';
import 'package:mangayomi/models/manga.dart';
import 'package:mangayomi/models/source.dart';
import 'package:mangayomi/modules/widgets/in_library_badge.dart';
import 'package:mangayomi/modules/widgets/manga_image_card_widget.dart';
import 'package:mangayomi/utils/headers.dart';
import 'package:mangayomi/yomihub/browse/source_overview.dart';

final _kOnePixelPng = Uint8List.fromList([
  0x89, 0x50, 0x4E, 0x47, 0x0D, 0x0A, 0x1A, 0x0A,
  0x00, 0x00, 0x00, 0x0D, 0x49, 0x48, 0x44, 0x52,
  0x00, 0x00, 0x00, 0x01, 0x00, 0x00, 0x00, 0x01,
  0x08, 0x06, 0x00, 0x00, 0x00, 0x1F, 0x15, 0xC4,
  0x89, 0x00, 0x00, 0x00, 0x0A, 0x49, 0x44, 0x41,
  0x54, 0x78, 0x9C, 0x63, 0x00, 0x01, 0x00, 0x00,
  0x05, 0x00, 0x01, 0x0D, 0x0A, 0x2D, 0xB4, 0x00,
  0x00, 0x00, 0x00, 0x49, 0x45, 0x4E, 0x44, 0xAE,
  0x42, 0x60, 0x82,
]);

Manga _makeManga({
  required int id,
  required String name,
  required String link,
  bool favorite = false,
  List<int>? categories,
}) {
  return Manga(
    id: id,
    source: 'Test',
    author: '',
    artist: '',
    favorite: favorite,
    genre: const [],
    imageUrl: '',
    lang: 'vi',
    link: link,
    name: name,
    status: Status.ongoing,
    description: '',
    sourceId: 1,
    categories: categories,
    customCoverImage: _kOnePixelPng,
  );
}

void main() {
  group('0.7.3 Group F – Category & library checkmark badge', () {
    test('YhSourceLibraryIndex prefers favorited/categorized row over earlier non-favorite duplicate', () {
      final stub = _makeManga(
        id: 10,
        name: 'Solo Leveling',
        link: 'https://example.com/solo/',
        favorite: false,
      );
      final categorized = _makeManga(
        id: 42,
        name: 'Solo Leveling',
        link: 'https://example.com/solo',
        favorite: true,
        categories: [3],
      );

      final index = YhSourceLibraryIndex.build([stub, categorized], 1);
      final hit = index.lookup(MManga()..name = ' Solo Leveling '..link = 'http://www.example.com/solo');
      expect(hit, isNotNull);
      expect(hit!.id, 42);
      expect(hit.favorite, isTrue);
      expect(hit.categories, [3]);
    });

    testWidgets('MangaImageCardWidget shows the in-library badge when libraryManga from index is favorited', (tester) async {
      final source = Source(id: 1, name: 'Test', lang: 'vi');
      final item = MManga()..name = 'One Piece'..link = '/one-piece';
      final lib = _makeManga(
        id: 5,
        name: 'One Piece',
        link: '/one-piece',
        favorite: true,
        categories: [2],
      );
      final index = YhSourceLibraryIndex.build([lib], 1);

      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            headersProvider(source: 'Test', lang: 'vi', sourceId: 1)
                .overrideWith((_) => const {}),
          ],
          child: MaterialApp(
            home: Scaffold(
              body: SizedBox(
                width: 120,
                height: 200,
                child: MangaImageCardWidget(
                  source: source,
                  itemType: ItemType.manga,
                  getMangaDetail: item,
                  libraryManga: index.lookup(item),
                  isComfortableGrid: true,
                ),
              ),
            ),
          ),
        ),
      );
      await tester.pump();
      // 0.7.7: the grid card shows the "In library" label instead of the icon.
      expect(find.byType(InLibraryBadge), findsOneWidget);
    });
  });
}
