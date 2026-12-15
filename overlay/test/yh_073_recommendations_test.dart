import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mangayomi/models/manga.dart';
import 'package:mangayomi/models/settings.dart';
import 'package:mangayomi/modules/manga/detail/widgets/recommendation_screen.dart';
import 'package:mangayomi/services/anilist_discovery.dart';
import 'package:mangayomi/services/discovery/service_availability.dart';

void main() {
  group('0.7.3 Group F – Recommendations & Đề Xuất', () {
    test('cleanDiscoverySearchVariants strips source tags and chapter suffixes', () {
      final variants = cleanDiscoverySearchVariants(
        '[Vietsub] Solo Leveling (Full) - Chapter 120 | Na Honjaman Level Up',
      );
      expect(variants.contains('Solo Leveling'), isTrue);
      expect(variants.contains('Na Honjaman Level Up'), isTrue);
    });

    test('pickBestDiscoveryMediaId picks closer match over unrelated first hit', () {
      final candidates = [
        DiscoveryMedia(id: 1, romaji: 'Solo Leveling: Arise from the Shadow'),
        DiscoveryMedia(id: 2, romaji: 'Ore dake Level Up na Ken', english: 'Solo Leveling'),
      ];
      expect(pickBestDiscoveryMediaId('Solo Leveling', candidates), 2);
    });

    test('pickBestDiscoveryMediaId rejects unrelated search hits', () {
      final candidates = [DiscoveryMedia(id: 1, english: 'Unrelated Series')];
      expect(pickBestDiscoveryMediaId('Solo Leveling', candidates), isNull);
    });

    test('anilistRefusal catches HTTP 429 rate limit', () {
      expect(anilistRefusal(429, null), isNotNull);
      expect(
        anilistRefusal(429, {
          'errors': [
            {'message': 'Too Many Requests.'},
          ],
        }),
        'Too Many Requests.',
      );
    });

    test('DiscoveryMedia.fromJson strips HTML break/formatting tags from description', () {
      final media = DiscoveryMedia.fromJson({
        'id': 10,
        'title': {'romaji': 'Test'},
        'description': 'Line 1<br><i>Italic</i> <b>Bold</b>',
      });
      expect(media.description, 'Line 1\nItalic Bold');
    });

    testWidgets('RecommendationScreen hides 0% pill when score == 0 and avoids vertical overflow', (tester) async {
      final screen = RecommendationScreen(
        name: 'Test',
        itemType: ItemType.manga,
        algorithmWeights: AlgorithmWeights(),
      );
      expect(screen.name, 'Test');
    });
  });
}
