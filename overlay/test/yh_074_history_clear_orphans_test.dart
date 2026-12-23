import 'package:flutter_test/flutter_test.dart';
import 'package:mangayomi/models/chapter.dart';
import 'package:mangayomi/models/history.dart';
import 'package:mangayomi/models/manga.dart';
import 'package:mangayomi/yomihub/history/history_rows.dart';

Manga _m(int id, String name, ItemType t) => Manga(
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
  itemType: t,
);

void main() {
  group('0.7.4 Group F – yhHistoryIdsForItemType', () {
    final mangas = {
      1: _m(1, 'Manga A', ItemType.manga),
      2: _m(2, 'Anime B', ItemType.anime),
    };
    final chapters = {
      11: Chapter(id: 11, mangaId: 1, name: 'Ch 1'),
      21: Chapter(id: 21, mangaId: 2, name: 'Ep 1'),
    };

    test('includes orphaned deleted-chapter rows and follows manga.itemType', () {
      final entries = [
        // Normal manga entry
        History(id: 100, itemType: ItemType.manga, chapterId: 11, mangaId: 1, date: '1765600000000'),
        // Deleted chapter, valid mangaId -> must be cleared with manga tab
        History(id: 101, itemType: ItemType.manga, chapterId: 999, mangaId: 1, date: '1765600000000'),
        // Legacy wrong history.itemType (0=manga) on an anime manga -> belongs to anime tab
        History(id: 102, itemType: ItemType.manga, chapterId: 21, mangaId: 2, date: '1765600000000'),
        // Deleted chapter with anime mangaId and corrupt date -> still cleared with anime tab
        History(id: 103, itemType: ItemType.manga, chapterId: 888, mangaId: 2, date: ''),
      ];

      expect(
        yhHistoryIdsForItemType(
          entries: entries,
          mangaById: mangas,
          chapterById: chapters,
          itemType: ItemType.manga,
        ),
        [100, 101],
      );
      expect(
        yhHistoryIdsForItemType(
          entries: entries,
          mangaById: mangas,
          chapterById: chapters,
          itemType: ItemType.anime,
        ),
        [102, 103],
      );
    });
  });
}
