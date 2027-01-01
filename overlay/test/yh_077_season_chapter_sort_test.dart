import 'package:flutter_test/flutter_test.dart';
import 'package:mangayomi/models/chapter.dart';
import 'package:mangayomi/utils/chapter_recognition.dart';
import 'package:mangayomi/utils/extensions/manga_extensions.dart';

Chapter _ch(int id, String name) => Chapter(id: id, mangaId: 1, name: name);

void main() {
  group('Mangayomi 0.9.96 season-repeating chapter sort keys', () {
    test('buckets by season when >=50% are season-labelled and >=1 collides', () {
      final chapters = [
        _ch(1, 'S1 Ep 1'),
        _ch(2, 'S1 Ep 2'),
        _ch(3, 'S2 Ep 1'),
        _ch(4, 'S2 Ep 2'),
      ];
      final keys = debugChapterSortKeys('Demo Anime', chapters);
      expect(keys[1], 100001.0);
      expect(keys[2], 100002.0);
      expect(keys[3], 200001.0);
      expect(keys[4], 200002.0);
    });

    test('does not bucket when mostly unlabelled and only 1 stray collision', () {
      final chapters = [
        _ch(1, 'Episode 1'),
        _ch(2, 'Episode 2'),
        _ch(3, 'Episode 3'),
        _ch(4, 'Episode 4'),
        _ch(5, 'S1 Ep 1 Recap'),
      ];
      final keys = debugChapterSortKeys('Demo Anime', chapters);
      expect(keys[1], 1.0);
      expect(keys[2], 2.0);
      expect(keys[3], 3.0);
      expect(keys[4], 4.0);
      expect(keys[5], 1.0);
    });

    test('preserves YomiHub volume-reset sorting for light novels', () {
      final chapters = [
        _ch(1, 'Volume 1 - Chương 1'),
        _ch(2, 'Volume 1 - Chương 2'),
        _ch(3, 'Volume 2 - Chương 1'),
        _ch(4, 'Volume 2 - Chương 2'),
      ];
      final keys = debugChapterSortKeys('Demo LN', chapters);
      expect(keys[1], 100001.0);
      expect(keys[2], 100002.0);
      expect(keys[3], 200001.0);
      expect(keys[4], 200002.0);
    });
  });

  group('ChapterRecognition 0.9.96 Spanish/Portuguese tokens', () {
    final rec = ChapterRecognition();

    test('recognizes t<N> season and episodio keywords', () {
      expect(rec.rawSeasonAndNumber('Anime', 'T1 Episodio 3'), (1, 3.0));
      expect(rec.rawSeasonAndNumber('Anime', 'Temporada 2 Episodio 1'), (2, 1.0));
      expect(rec.rawSeasonAndNumber('Anime', 'T2 Ep 4'), (2, 4.0));
    });

    test('does not break Vietnamese chapter labels or YomiHub no-number entries', () {
      expect(rec.rawSeasonAndNumber('Truyện', 'Tập 1'), (0, 1.0));
      expect(rec.rawSeasonAndNumber('Truyện', 'Tập 12'), (0, 12.0));
      expect(rec.rawSeasonAndNumber('Truyện', 'Chương 5'), (0, 5.0));
      expect(rec.rawSeasonAndNumber('Video', 'Xem video'), (0, null));
      expect(rec.rawSeasonAndNumber('Manga', 'Special'), (0, null));
    });
  });
}
