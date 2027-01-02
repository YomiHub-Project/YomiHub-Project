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

  group('Vietnamese chapter names', () {
    final rec = ChapterRecognition();
    const names = {
      'Tập đặc biệt 2': (0, 2.0),
      'Hồi kết 1': (0, 1.0),
      'Bí mật 2': (0, 2.0),
      'Chốt 10': (0, 10.0),
      'T7': (0, 7.0),
      'T.7': (0, 7.0),
      'tổ2': (0, 2.0),
      'Tập 7': (0, 7.0),
      'Chương 10 (T7)': (0, 10.0),
      'Tập 2 Chương 10.5': (0, 10.5),
      'Thứ 7 - Chương 10': (0, 10.0),
      'S2 Ep 3': (2, 3.0),
      'T2 E5': (2, 5.0),
      'Season 2 Chapter 5': (2, 5.0),
      'Vol.3 Ch.12': (0, 12.0),
      'v2 15': (0, 15.0),
      'T.2 E3': (2, 3.0),
      'T2/E3': (2, 3.0),
      'T2 Épisode 1': (2, 1.0),
      'Parte 1 - T2 Cap 3': (2, 3.0),
      'Tập 2 - Chương: 10': (0, 10.0),
      'Tập 2 - Chương-10': (0, 10.0),
      'Tập 5: Huy chương 1': (0, 5.0),
      'v1ch.5b': (0, 5.2),
      'Chapter 12.5': (0, 12.5),
      'Chapter 10: The Red Cap 2': (0, 10.0),
      'Tập 5: Watch. 1': (0, 5.0),
      'Vol.2Ch.3': (0, 3.0),
      'Tập 1 - T2 E3': (2, 3.0),
      'Part 1 - Ep: 5': (0, 5.0),
      'T2 Ép. 3': (2, 3.0),
      'Cap. 7': (0, 7.0),
      'Tomo 3 Cap 12': (0, 12.0),
      'Parte 2 - Cap 12': (0, 12.0),
      '2024 - Cap 5': (0, 5.0),
      'Vol. 1 - Cap 10': (0, 10.0),
      'Temporada 2 - Parte 1 - Cap 3': (2, 3.0),
      'Tập 10: Cap 2': (0, 10.0),
      'Part 2 - Eps 12': (0, 12.0),
      'Tome 2 Chapitre 5': (0, 5.0),
    };
    for (final e in names.entries) {
      test(e.key, () => expect(rec.rawSeasonAndNumber('Demo', e.key), e.value));
    }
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
