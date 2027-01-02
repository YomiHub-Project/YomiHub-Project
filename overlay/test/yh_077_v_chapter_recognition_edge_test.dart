import 'package:flutter_test/flutter_test.dart';
import 'package:mangayomi/utils/chapter_recognition.dart';

void main() {
  final rec = ChapterRecognition();

  test('recognizes core formats and Vietnamese chapter names', () {
    expect(rec.rawSeasonAndNumber('', 'S2 E05'), (2, 5.0));
    expect(rec.rawSeasonAndNumber('', 'Chap 10.5'), (0, 10.5));
    expect(rec.rawSeasonAndNumber('', 'Ngoại truyện 3'), (0, 3.0));
    expect(rec.rawSeasonAndNumber('', 'Đặc biệt 2'), (0, 2.0));
    expect(rec.rawSeasonAndNumber('', 'T7'), (0, 7.0));
    expect(rec.rawSeasonAndNumber('', 'Tập 10: Cap 2'), (0, 10.0));
  });

  test('recognizes bare cap with colon separator', () {
    expect(rec.rawSeasonAndNumber('', 'Tomo 3 Cap: 12'), (0, 12.0));
    expect(rec.rawSeasonAndNumber('', 'Tomo 3 - Cap: 12'), (0, 12.0));
    expect(rec.rawSeasonAndNumber('', 'Vol. 1 - Cap: 10'), (0, 10.0));
    expect(rec.rawSeasonAndNumber('', 'Tomo 3 Cap: 12.5'), (0, 12.5));
    expect(rec.rawSeasonAndNumber('', 'Tập 10: Cap: 2'), (0, 10.0));
  });

  test('preserves alpha postfix on episode keywords', () {
    expect(rec.rawSeasonAndNumber('', 'Ép. 5a'), (0, 5.1));
    expect(rec.rawSeasonAndNumber('', 'Ep. 5a'), (0, 5.1));
    expect(rec.rawSeasonAndNumber('', 'S2 E05a'), (2, 5.1));
    expect(rec.rawSeasonAndNumber('', 'T2 E05a'), (2, 5.1));
    expect(rec.rawSeasonAndNumber('', 'S2 E05 raw'), (2, 5.0));
    expect(
      rec.chapterIdentityKey('', 'S2 E05a'),
      isNot(rec.chapterIdentityKey('', 'S2 E05')),
    );
  });

  test('a version mark or a word after the number is not a part letter', () {
    expect(rec.rawSeasonAndNumber('', 'Ep 12v2'), (0, 12.0));
    expect(rec.rawSeasonAndNumber('', 'S01E05END'), (1, 5.0));
    expect(rec.rawSeasonAndNumber('', 'S01E05v2'), (1, 5.0));
  });
}
