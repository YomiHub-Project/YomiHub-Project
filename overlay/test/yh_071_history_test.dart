// YomiHub 0.7.1 – Lịch Sử: chuẩn hoá ngày, phân tab theo loại bộ, chương đã
// xoá, tìm kiếm, sắp xếp mới → cũ, một bộ một ô trong lưới.
import 'package:flutter_test/flutter_test.dart';
import 'package:mangayomi/models/chapter.dart';
import 'package:mangayomi/models/history.dart';
import 'package:mangayomi/models/manga.dart';
import 'package:mangayomi/yomihub/history/history_rows.dart';

Manga _m(int id, String name, ItemType t, {String source = 'NguonA'}) =>
    Manga(
      id: id,
      source: source,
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

Chapter _c(int id, int mangaId, String name) =>
    Chapter(id: id, mangaId: mangaId, name: name);

History _h(
  int id, {
  int? chapterId,
  int? mangaId,
  String? date,
  ItemType t = ItemType.manga,
}) => History(
  id: id,
  itemType: t,
  chapterId: chapterId,
  mangaId: mangaId,
  date: date,
);

void main() {
  group('yhHistoryMillis', () {
    test('mili-giây giữ nguyên', () {
      expect(yhHistoryMillis('1765600000000'), 1765600000000);
    });
    test('giây đổi sang mili-giây', () {
      expect(yhHistoryMillis('1765600000'), 1765600000000);
    });
    test('rỗng / sai / âm → null, không ném', () {
      expect(yhHistoryMillis(''), isNull);
      expect(yhHistoryMillis('   '), isNull);
      expect(yhHistoryMillis(null), isNull);
      expect(yhHistoryMillis('abc'), isNull);
      expect(yhHistoryMillis('0'), isNull);
      expect(yhHistoryMillis('-5'), isNull);
    });
    test('ISO-8601', () {
      expect(
        yhHistoryMillis('2026-12-13T04:00:00Z'),
        DateTime.utc(2026, 12, 13, 4).millisecondsSinceEpoch,
      );
    });
  });

  group('yhBuildHistoryRows', () {
    final mangas = {
      1: _m(1, 'One Piece', ItemType.manga),
      2: _m(2, 'Frieren', ItemType.anime, source: 'AnimeVN'),
      3: _m(3, 'Mushoku Tensei', ItemType.novel),
      4: _m(4, 'Dandadan', ItemType.manga, source: 'TruyenQQ'),
    };
    final chapters = {
      11: _c(11, 1, 'Chương 1100'),
      21: _c(21, 2, 'Tập 12'),
      31: _c(31, 3, 'Chương 5'),
      41: _c(41, 4, 'Chương 170'),
    };

    test('sắp mới → cũ theo số, không theo chuỗi', () {
      final rows = yhBuildHistoryRows(
        entries: [
          _h(1, chapterId: 11, mangaId: 1, date: '999999999999'),
          _h(2, chapterId: 41, mangaId: 4, date: '1765600000'), // giây
        ],
        mangaById: mangas,
        chapterById: chapters,
        itemType: ItemType.manga,
      );
      expect(rows.map((r) => r.manga.id), [4, 1]);
    });

    test('ngày rỗng bị bỏ qua, không làm hỏng cả danh sách', () {
      final rows = yhBuildHistoryRows(
        entries: [
          _h(1, chapterId: 11, mangaId: 1, date: ''),
          _h(2, chapterId: 41, mangaId: 4, date: '1765600000000'),
        ],
        mangaById: mangas,
        chapterById: chapters,
        itemType: ItemType.manga,
      );
      expect(rows.map((r) => r.manga.id), [4]);
    });

    test('chương đã xoá vẫn hiện bộ (theo mangaId), chapter = null', () {
      final rows = yhBuildHistoryRows(
        entries: [_h(1, chapterId: 999, mangaId: 1, date: '1765600000000')],
        mangaById: mangas,
        chapterById: chapters,
        itemType: ItemType.manga,
      );
      expect(rows, hasLength(1));
      expect(rows.single.chapter, isNull);
      expect(rows.single.manga.name, 'One Piece');
    });

    test('tab theo loại của BỘ, không theo itemType sai của bản ghi', () {
      // Bản sao lưu cũ không có itemType → đọc thành manga (0).
      final h = _h(1, chapterId: 21, mangaId: 2, date: '1765600000000');
      final manga = yhBuildHistoryRows(
        entries: [h],
        mangaById: mangas,
        chapterById: chapters,
        itemType: ItemType.manga,
      );
      final anime = yhBuildHistoryRows(
        entries: [h],
        mangaById: mangas,
        chapterById: chapters,
        itemType: ItemType.anime,
      );
      expect(manga, isEmpty);
      expect(anime.single.manga.name, 'Frieren');
    });

    test('tìm theo tên bộ, tên chương và tên nguồn', () {
      final entries = [
        _h(1, chapterId: 11, mangaId: 1, date: '1765600000001'),
        _h(2, chapterId: 41, mangaId: 4, date: '1765600000002'),
      ];
      List<int?> q(String s) => yhBuildHistoryRows(
        entries: entries,
        mangaById: mangas,
        chapterById: chapters,
        itemType: ItemType.manga,
        search: s,
      ).map((r) => r.manga.id).toList();
      expect(q('one'), [1]);
      expect(q('CHƯƠNG 170'), [4]);
      expect(q('truyenqq'), [4]);
      expect(q('khongco'), isEmpty);
    });

    test('tìm không dấu ra tên có dấu (kiểm thử Note 9 13/12)', () {
      final rows = yhBuildHistoryRows(
        entries: [_h(1, chapterId: 41, mangaId: 4, date: '1765600000000')],
        mangaById: {
          4: _m(4, 'Chainsaw Man', ItemType.manga),
        },
        chapterById: {41: _c(41, 4, 'Ch.232 Tạm biệt nhé, Chainsaw Man')},
        itemType: ItemType.manga,
        search: 'biet nhe',
      );
      expect(rows, hasLength(1));
      expect(yhFoldSearch('Đảo Hải Tặc'), 'dao hai tac');
    });

    test('lưới: mỗi bộ một ô, giữ thứ tự mới nhất', () {
      final rows = yhBuildHistoryRows(
        entries: [
          _h(1, chapterId: 11, mangaId: 1, date: '1765600000001'),
          _h(2, chapterId: 41, mangaId: 4, date: '1765600000003'),
          _h(3, chapterId: 11, mangaId: 1, date: '1765600000002'),
        ],
        mangaById: mangas,
        chapterById: chapters,
        itemType: ItemType.manga,
      );
      final latest = yhLatestPerManga(rows);
      expect(latest.map((r) => r.manga.id), [4, 1]);
      expect(latest.last.history.id, 3);
    });
  });
}
