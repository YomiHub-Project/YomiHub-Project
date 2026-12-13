import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

void main() {
  group('yh_071_mangahome_null_test', () {
    test('manga_home_screen eliminates unsafe null-check operators on state/data', () {
      final file = File('lib/modules/manga/home/manga_home_screen.dart');
      expect(file.existsSync(), isTrue);
      final src = file.readAsStringSync();

      // Fallback & null guard on _getManga before .isLoading / .when
      expect(src.contains('_getManga ??= ref.watch('), isTrue);
      expect(src.contains('_getManga == null || (_getManga?.isLoading ?? false)'), isTrue);
      expect(src.contains('if (data == null) {'), isTrue);

      // Unsafe null assertions eliminated
      expect(src.contains('data!.list'), isFalse);
      expect(src.contains('data!.hasNextPage'), isFalse);
      expect(src.contains('mangaRes!.list'), isFalse);
      expect(src.contains('source.isFullData!'), isFalse);
      expect(src.contains('source.id!'), isFalse);
      expect(src.contains('m.id! < existing.id!'), isFalse);
      expect(src.contains('l10nLocalizations(context)!'), isFalse);
      expect(src.contains('displayTypeNotifier.setMangaHomeDisplayType(a!)'), isFalse);

      // Marquee width guard & scroll controller guard
      expect(src.contains('constraints.maxWidth <= 24'), isTrue);
      expect(src.contains('if (!_scrollController.hasClients) return;'), isTrue);
    });

    test('mangas_card_selector uses null-safe bodyLarge?.color', () {
      final file = File('lib/modules/manga/home/widget/mangas_card_selector.dart');
      expect(file.existsSync(), isTrue);
      final src = file.readAsStringSync();
      expect(src.contains('bodyLarge!.color'), isFalse);
      expect(src.contains('bodyLarge?.color'), isTrue);
    });
  });
}
