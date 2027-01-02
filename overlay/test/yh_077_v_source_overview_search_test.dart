import 'package:flutter_test/flutter_test.dart';
import 'package:mangayomi/modules/manga/home/genre_filter.dart';

void main() {
  test('shouldOpenGenreAsSearch routes empty or blank genre to search mode', () {
    expect(shouldOpenGenreAsSearch(null), isTrue);
    expect(shouldOpenGenreAsSearch(''), isTrue);
    expect(shouldOpenGenreAsSearch('   \t '), isTrue);
    expect(shouldOpenGenreAsSearch('Action'), isFalse);
    expect(shouldOpenGenreAsSearch('  Action  '), isFalse);
  });
}
