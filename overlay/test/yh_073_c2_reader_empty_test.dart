import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mangayomi/l10n/generated/app_localizations.dart';
import 'package:mangayomi/models/chapter.dart';
import 'package:mangayomi/models/manga.dart';
import 'package:mangayomi/modules/manga/reader/providers/manga_reader_provider.dart';
import 'package:mangayomi/modules/manga/reader/reader_view.dart';
import 'package:mangayomi/services/get_chapter_pages.dart';

void main() {
  testWidgets('a remote chapter with no pages shows a safe empty view', (tester) async {
    final manga = Manga(
      id: 1, source: 'test', author: '', artist: '', genre: const [],
      imageUrl: '', lang: 'en', link: '', name: 'Test',
      status: Status.ongoing, description: '', isLocalArchive: false, sourceId: 1,
    );
    final chapter = Chapter(id: 1, mangaId: 1, name: 'Empty')
      ..manga.value = manga;
    final pages = GetChapterPagesModel(
      path: null, pageUrls: [], isLocaleList: [], archiveImages: [],
      uChapDataPreload: [], localImagePaths: [],
    );
    await tester.pumpWidget(ProviderScope(
      overrides: [
        mangaReaderProvider(1).overrideWith(
          (ref) async => ChapterWithPages(chapter: chapter, pages: pages),
        ),
      ],
      child: const MaterialApp(
        locale: Locale('en'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: MangaReaderView(chapterId: 1),
      ),
    ));
    await tester.pump();
    await tester.pump();
    expect(find.text(lookupAppLocalizations(const Locale('en')).error_no_pages_available), findsOneWidget);
    expect(find.byType(BackButtonIcon), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
