import 'package:flutter_test/flutter_test.dart';
import 'package:mangayomi/modules/manga/home/genre_filter.dart';

void main() {
  test('genre filter applies only while the fallback search is untouched', () {
    bool f({String? g = ' Action ', bool s = true, String q = 'Action', String t = 'Action'}) =>
        shouldApplyGenreAfterFilterLoad(genre: g, isSearch: s, query: q, typedText: t);
    expect(f(), isTrue);
    expect(f(t: 'Action '), isTrue);
    // typed another search, not submitted yet
    expect(f(t: 'Romance'), isFalse);
    // submitted another search
    expect(f(q: 'Romance', t: 'Romance'), isFalse);
    expect(f(s: false), isFalse);
    expect(f(g: null), isFalse);
    expect(f(g: '  '), isFalse);
  });
}