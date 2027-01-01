import 'package:flutter_test/flutter_test.dart';
import 'package:mangayomi/models/chapter.dart';
import 'package:mangayomi/models/history.dart';
import 'package:mangayomi/models/manga.dart';
import 'package:mangayomi/modules/library/widgets/continue_shelf.dart';

Manga _m(
  int id,
  String name, {
  ItemType type = ItemType.manga,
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

Chapter _c(int id, int mangaId, String name) =>
    Chapter(id: id, mangaId: mangaId, name: name);

History _h(
  int id, {
  required int chapterId,
  required int mangaId,
  required String? date,
  int updatedAt = 0,
  ItemType type = ItemType.manga,
}) => History(
  id: id,
  itemType: type,
  chapterId: chapterId,
  mangaId: mangaId,
  date: date,
  updatedAt: updatedAt,
);

void main() {
  group('continueEntries', () {
    test('sorts newest first, deduplicates per manga, filters itemType', () {
      final mangas = {
        1: _m(1, 'Alpha'),
        2: _m(2, 'Beta'),
        3: _m(3, 'AnimeOne', type: ItemType.anime),
        4: _m(4, 'NotInLibrary', favorite: false),
      };
      final chapters = {
        10: _c(10, 1, 'Ch. 1'),
        11: _c(11, 1, 'Ch. 2'),
        20: _c(20, 2, 'Ch. 5'),
        30: _c(30, 3, 'Ep. 1'),
        40: _c(40, 4, 'Ch. 9'),
      };
      final history = [
        _h(1, chapterId: 10, mangaId: 1, date: '100'),
        _h(2, chapterId: 20, mangaId: 2, date: '200'),
        _h(3, chapterId: 11, mangaId: 1, date: '300'),
        _h(4, chapterId: 30, mangaId: 3, date: '400', type: ItemType.anime),
        _h(5, chapterId: 40, mangaId: 4, date: '500'),
      ];

      final res = continueEntries(
        history,
        itemType: ItemType.manga,
        chapterById: chapters,
        mangaById: mangas,
        chapterProgressByMangaId: {
          1: (read: 2, total: 4),
          2: (read: 5, total: 5),
        },
      );

      expect(res.map((e) => e.manga.id).toList(), [1, 2]);
      expect(res[0].chapter.id, 11);
      expect(res[0].progress, closeTo(0.5, 1e-9));
      expect(res[1].progress, closeTo(1.0, 1e-9));
    });

    test('handles missing records, zero total, invalid date, and limit', () {
      final mangas = {
        1: _m(1, 'One'),
        2: _m(2, 'Two'),
        3: _m(3, 'Three'),
      };
      final chapters = {
        10: _c(10, 1, 'Ch. 1'),
        20: _c(20, 2, 'Ch. 1'),
        30: _c(30, 3, 'Ch. 1'),
      };
      final history = [
        _h(1, chapterId: 999, mangaId: 1, date: '900'), // missing chapter
        _h(2, chapterId: 10, mangaId: 1, date: 'not-a-number', updatedAt: 10),
        _h(3, chapterId: 20, mangaId: 2, date: '100'),
        _h(4, chapterId: 30, mangaId: 3, date: '200'),
      ];

      final res = continueEntries(
        history,
        itemType: ItemType.manga,
        chapterById: chapters,
        mangaById: mangas,
        chapterProgressByMangaId: {
          3: (read: 0, total: 0),
          2: (read: 9, total: 3), // clamped to 1.0
        },
        limit: 2,
      );

      expect(res.map((e) => e.manga.id).toList(), [3, 2]);
      expect(res[0].progress, 0.0);
      expect(res[1].progress, 1.0);
    });

    test('returns empty list when history is empty or limit <= 0', () {
      expect(
        continueEntries(
          const [],
          itemType: ItemType.manga,
          chapterById: const {},
          mangaById: const {},
        ),
        isEmpty,
      );
      expect(
        continueEntries(
          [_h(1, chapterId: 10, mangaId: 1, date: '10')],
          itemType: ItemType.manga,
          chapterById: {10: _c(10, 1, 'Ch. 1')},
          mangaById: {1: _m(1, 'One')},
          limit: 0,
        ),
        isEmpty,
      );
    });
  });
}
