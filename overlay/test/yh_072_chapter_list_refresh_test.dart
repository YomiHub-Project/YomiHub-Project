import 'package:flutter_test/flutter_test.dart';
import 'package:mangayomi/models/chapter.dart';
import 'package:mangayomi/modules/manga/reader/widgets/btn_chapter_list_dialog.dart';

Chapter _ch(int id, {bool bm = false, bool read = false, String? page}) =>
    Chapter(mangaId: 1, name: 'Ch.$id', url: 'u$id')
      ..id = id
      ..isBookmarked = bm
      ..isRead = read
      ..lastPageRead = page;

void main() {
  test('hộp danh sách chương lấy đánh dấu/đã đọc mới nhất từ DB', () {
    final stale = [_ch(1), _ch(2, bm: true), _ch(3, page: '4')];
    final db = {
      1: _ch(1, bm: true),
      2: _ch(2, bm: false, read: true),
      3: _ch(3, page: '12'),
    };
    final out = yhRefreshChapterStates(
      stale,
      load: (ids) => [for (final i in ids) db[i]],
    );
    expect(identical(out, stale), isTrue);
    expect(out[0].isBookmarked, isTrue);
    expect(out[1].isBookmarked, isFalse);
    expect(out[1].isRead, isTrue);
    expect(out[2].lastPageRead, '12');
  });

  test('chương đã xoá khỏi DB / không có id giữ nguyên, lỗi DB không ném', () {
    final noId = Chapter(mangaId: 1, name: 'x', url: 'x')..id = null..isBookmarked = true;
    final list = [_ch(9, bm: true), noId];
    final out = yhRefreshChapterStates(list, load: (ids) => [null]);
    expect(out[0].isBookmarked, isTrue);
    expect(out[1].isBookmarked, isTrue);
    final out2 = yhRefreshChapterStates(
      [_ch(5)],
      load: (_) => throw StateError('isar closed'),
    );
    expect(out2.single.id, 5);
  });
}
