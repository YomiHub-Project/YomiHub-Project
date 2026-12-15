import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mangayomi/l10n/generated/app_localizations.dart';
import 'package:mangayomi/models/chapter.dart';
import 'package:mangayomi/models/manga.dart';
import 'package:mangayomi/modules/manga/reader/widgets/reader_app_bar.dart';
import 'package:mangayomi/modules/more/settings/reader/providers/reader_state_provider.dart';

class _FakeFullScreenReaderState extends FullScreenReaderState {
  @override
  bool build() => false;
}

void main() {
  group('0.7.3 ReaderAppBar bookmark sync on chapter list close', () {
    testWidgets('syncs toolbar bookmark icon immediately when chapter list dialog closes', (tester) async {
      final manga = Manga(
        source: 'local',
        author: '',
        artist: '',
        genre: const [],
        imageUrl: '',
        lang: 'en',
        link: '',
        name: 'Test Manga',
        status: Status.ongoing,
        description: '',
        isLocalArchive: true,
        sourceId: 1,
      )..id = 1;
      final chapter = Chapter(mangaId: 1, name: 'Ch.1', url: 'u1')
        ..id = 10
        ..isBookmarked = false
        ..manga.value = manga;

      var dbBookmarked = false;

      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            fullScreenReaderStateProvider.overrideWith(_FakeFullScreenReaderState.new),
          ],
          child: MaterialApp(
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            locale: const Locale('en'),
            home: StatefulBuilder(
              builder: (context, setState) {
                return Scaffold(
                  body: Stack(
                    children: [
                      ReaderAppBar(
                        chapter: chapter,
                        mangaName: 'Test Manga',
                        chapterTitle: 'Ch.1',
                        isVisible: true,
                        isBookmarked: dbBookmarked,
                        backgroundColor: (_) => Colors.black,
                        onBackPressed: () {},
                        onBookmarkPressed: () => setState(() => dbBookmarked = !dbBookmarked),
                        onChapterListClosed: () => setState(() {}),
                      ),
                    ],
                  ),
                );
              },
            ),
          ),
        ),
      );
      await tester.pump();

      expect(find.byIcon(Icons.bookmark_border_outlined), findsOneWidget);
      expect(find.byIcon(Icons.bookmark), findsNothing);

      // Open the chapter list dialog via ReaderAppBar's button
      await tester.tap(find.byIcon(Icons.format_list_numbered_outlined).first);
      await tester.pump();

      // Simulate user toggling bookmark inside the dialog before closing it
      dbBookmarked = true;
      await tester.tap(find.byIcon(Icons.close_rounded));
      await tester.pumpAndSettle();

      // Toolbar icon updates immediately after dialog closes
      expect(find.byIcon(Icons.bookmark), findsOneWidget);
      expect(find.byIcon(Icons.bookmark_border_outlined), findsNothing);
    });

    test('reader_view.dart and novel_reader_view.dart wire onChapterListClosed', () {
      final mangaReader = File('lib/modules/manga/reader/reader_view.dart').readAsStringSync();
      final novelReader = File('lib/modules/novel/novel_reader_view.dart').readAsStringSync();
      expect(mangaReader, contains('onChapterListClosed:'));
      expect(mangaReader, contains('_readerController.getChapterBookmarked()'));
      expect(novelReader, contains('onChapterListClosed:'));
    });
  });
}
