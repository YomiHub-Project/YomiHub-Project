import 'package:flutter_test/flutter_test.dart';
import 'package:mangayomi/models/chapter.dart';
import 'package:mangayomi/models/manga.dart';
import 'package:mangayomi/modules/manga/detail/merged_sources_stamp.dart';

Manga _manga({
  int? id = 1,
  int? sourceId = 10,
  String? source = 'Alpha',
  String? lang = 'vi',
}) => Manga(
  id: id,
  sourceId: sourceId,
  source: source,
  lang: lang,
  author: 'Author',
  artist: 'Artist',
  genre: const [],
  imageUrl: '',
  link: '/m/1',
  name: 'Series',
  status: Status.ongoing,
  description: '',
);

Chapter _chapter({
  int? id,
  String name = 'Ch',
  String? url = '/c',
  String? scanlator = '',
  int? updatedAt = 0,
}) => Chapter(
  id: id,
  mangaId: 1,
  name: name,
  url: url,
  scanlator: scanlator,
  updatedAt: updatedAt,
);

void main() {
  group('mergedSourcesCacheStamp (D9-2)', () {
    test('returns identical stamp for identical inputs', () {
      final manga = _manga();
      final chapters = [
        _chapter(id: 1, url: '/1', scanlator: 'A', updatedAt: 10),
        _chapter(id: 2, url: '/2', scanlator: 'B', updatedAt: 20),
        _chapter(id: 3, url: '/3', scanlator: 'C', updatedAt: 30),
      ];
      expect(
        mergedSourcesCacheStamp(manga, chapters, 5),
        equals(mergedSourcesCacheStamp(_manga(), chapters, 5)),
      );
    });

    test('detects changes to a middle chapter id, url, scanlator, updatedAt', () {
      final manga = _manga();
      final base = [
        _chapter(id: 1, url: '/1', scanlator: 'A', updatedAt: 10),
        _chapter(id: 2, url: '/2', scanlator: 'B', updatedAt: 20),
        _chapter(id: 3, url: '/3', scanlator: 'C', updatedAt: 30),
      ];
      final baseStamp = mergedSourcesCacheStamp(manga, base, 5);

      final changedId = [
        base[0],
        _chapter(id: 99, url: '/2', scanlator: 'B', updatedAt: 20),
        base[2],
      ];
      final changedUrl = [
        base[0],
        _chapter(id: 2, url: '/2-alt', scanlator: 'B', updatedAt: 20),
        base[2],
      ];
      final changedScanlator = [
        base[0],
        _chapter(id: 2, url: '/2', scanlator: 'Z', updatedAt: 20),
        base[2],
      ];
      final changedUpdatedAt = [
        base[0],
        _chapter(id: 2, url: '/2', scanlator: 'B', updatedAt: 99),
        base[2],
      ];

      expect(mergedSourcesCacheStamp(manga, changedId, 5), isNot(baseStamp));
      expect(mergedSourcesCacheStamp(manga, changedUrl, 5), isNot(baseStamp));
      expect(
        mergedSourcesCacheStamp(manga, changedScanlator, 5),
        isNot(baseStamp),
      );
      expect(
        mergedSourcesCacheStamp(manga, changedUpdatedAt, 5),
        isNot(baseStamp),
      );
    });

    test('detects middle chapter reordering', () {
      final manga = _manga();
      final a = [
        _chapter(id: 1, url: '/1'),
        _chapter(id: 2, url: '/2'),
        _chapter(id: 3, url: '/3'),
        _chapter(id: 4, url: '/4'),
      ];
      final b = [a[0], a[2], a[1], a[3]];
      expect(
        mergedSourcesCacheStamp(manga, a, 0),
        isNot(mergedSourcesCacheStamp(manga, b, 0)),
      );
    });

    test('detects manga source identity, prefsVersion, and empty list', () {
      final base = [_chapter(id: 1, url: '/1')];
      final baseStamp = mergedSourcesCacheStamp(_manga(), base, 1);

      expect(
        mergedSourcesCacheStamp(_manga(id: 2), base, 1),
        isNot(baseStamp),
      );
      expect(
        mergedSourcesCacheStamp(_manga(sourceId: 11), base, 1),
        isNot(baseStamp),
      );
      expect(
        mergedSourcesCacheStamp(_manga(source: 'Beta'), base, 1),
        isNot(baseStamp),
      );
      expect(
        mergedSourcesCacheStamp(_manga(lang: 'en'), base, 1),
        isNot(baseStamp),
      );
      expect(
        mergedSourcesCacheStamp(_manga(), base, 2),
        isNot(baseStamp),
      );
      expect(
        mergedSourcesCacheStamp(_manga(), const [], 1),
        isNot(baseStamp),
      );
    });

    test('tolerates null optional fields without throwing', () {
      final manga = _manga(id: null, sourceId: null, source: null, lang: null);
      final chapters = [
        _chapter(id: null, url: null, scanlator: null, updatedAt: null),
      ];
      expect(
        mergedSourcesCacheStamp(manga, chapters, 0),
        equals(mergedSourcesCacheStamp(manga, chapters, 0)),
      );
    });
  });
}
