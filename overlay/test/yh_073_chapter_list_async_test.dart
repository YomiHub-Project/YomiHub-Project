import 'package:flutter/material.dart';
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
  test('yhRefreshChapterStatesAsync refreshes fields asynchronously and tolerates errors', () async {
    final list = [_ch(1), _ch(2, bm: true, page: '3')];
    final db = {
      1: _ch(1, bm: true, read: true, page: '9'),
      2: _ch(2, bm: false, read: false, page: '7'),
    };
    final out = await yhRefreshChapterStatesAsync(
      list,
      load: (ids) async => [for (final i in ids) db[i]],
    );
    expect(identical(out, list), isTrue);
    expect(out[0].isBookmarked, isTrue);
    expect(out[0].isRead, isTrue);
    expect(out[0].lastPageRead, '9');
    expect(out[1].isBookmarked, isFalse);

    final fallback = await yhRefreshChapterStatesAsync(
      [_ch(4, bm: true)],
      load: (_) async => throw StateError('db closed'),
    );
    expect(fallback.single.isBookmarked, isTrue);
  });

  testWidgets('ChapterListTile updates bookmark icon when parent rebuilds after async refresh', (
    tester,
  ) async {
    final chapter = _ch(10, bm: false);
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: ChapterListTile(chapter: chapter, currentChap: false),
        ),
      ),
    );
    expect(find.byIcon(Icons.bookmark_outline_rounded), findsOneWidget);

    chapter.isBookmarked = true;
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: ChapterListTile(chapter: chapter, currentChap: false),
        ),
      ),
    );
    expect(find.byIcon(Icons.bookmark_rounded), findsOneWidget);
  });
}
