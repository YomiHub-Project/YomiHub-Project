import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mangayomi/models/chapter.dart';
import 'package:mangayomi/modules/manga/reader/widgets/btn_chapter_list_dialog.dart';

void main() {
  group('0.7.1 ChapterListWidget RangeError (-1) & _jumpTo guards', () {
    test('findCurrentChapterIndex matches exact fields and falls back to id', () {
      final c1 = Chapter(id: 1, mangaId: 10, name: 'Ch 1', url: '/c1');
      final c2 = Chapter(id: 2, mangaId: 10, name: 'Ch 2 (edited)', url: '/c2-new');
      final currentRenamed = Chapter(id: 2, mangaId: 10, name: 'Ch 2', url: '/c2');
      final missing = Chapter(id: 99, mangaId: 10, name: 'Ch 99', url: '/c99');

      expect(findCurrentChapterIndex([c1, c2], c1), 0);
      expect(findCurrentChapterIndex([c1, c2], currentRenamed), 1);
      expect(findCurrentChapterIndex([c1, c2], missing), -1);
      expect(findCurrentChapterIndex(const [], missing), -1);
    });

    test('computeChapterListJumpOffset clamps negative, out-of-range, and empty lists', () {
      expect(
        computeChapterListJumpOffset(
          maxScrollExtent: 800,
          listLength: 12,
          currentIndex: -1,
        ),
        0.0,
      );
      expect(
        computeChapterListJumpOffset(
          maxScrollExtent: 800,
          listLength: 0,
          currentIndex: -1,
        ),
        0.0,
      );
      expect(
        computeChapterListJumpOffset(
          maxScrollExtent: 800,
          listLength: 12,
          currentIndex: 99,
        ),
        closeTo(800 / 12 * 11, 0.001),
      );
    });

    testWidgets('ChapterListWidget builds cleanly when current chapter is missing (index -1)', (
      tester,
    ) async {
      final orphan = Chapter(id: 999, mangaId: 10, name: 'Missing', url: '/missing');
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: ChapterListWidget(chapter: orphan),
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
    });

    testWidgets('ChapterListWidget disposes before endOfFrame without throwing', (
      tester,
    ) async {
      final orphan = Chapter(id: 999, mangaId: 10, name: 'Missing', url: '/missing');
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: ChapterListWidget(chapter: orphan),
          ),
        ),
      );
      // Dispose immediately before _jumpTo's endOfFrame callback fires
      await tester.pumpWidget(const MaterialApp(home: SizedBox.shrink()));
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
    });
  });
}
