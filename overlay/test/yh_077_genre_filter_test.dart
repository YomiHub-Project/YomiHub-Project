import 'package:flutter_test/flutter_test.dart';
import 'package:mangayomi/eval/model/filter.dart';
import 'package:mangayomi/modules/manga/home/genre_filter.dart';

void main() {
  group('selectGenreFilter', () {
    test('selects matching CheckBoxFilter ignoring case and whitespace', () {
      final action = CheckBoxFilter('CheckBox', 'Action', 'action', 'CheckBox');
      final comedy = CheckBoxFilter('CheckBox', 'Comedy', 'comedy', 'CheckBox');
      final filters = <dynamic>[
        GroupFilter('GroupFilter', 'Genres', [action, comedy], 'GroupFilter'),
      ];

      expect(selectGenreFilter(filters, '  cOmEdY  '), isTrue);
      expect(action.state, isFalse);
      expect(comedy.state, isTrue);
    });

    test('sets matching TriStateFilter to included (1)', () {
      final drama = TriStateFilter('TriState', 'Drama', 'drama', 'TriState');
      final filters = <dynamic>[
        GroupFilter('GroupFilter', 'Tags', [drama], 'GroupFilter'),
      ];

      expect(selectGenreFilter(filters, 'drama'), isTrue);
      expect(drama.state, 1);
    });

    test('selects matching SelectFilterOption index', () {
      final select = SelectFilter(
        'SelectFilter',
        'Genre',
        0,
        [
          SelectFilterOption('All', '', 'SelectOption'),
          SelectFilterOption('Fantasy', 'fantasy', 'SelectOption'),
          SelectFilterOption('Sci-Fi', 'sci-fi', 'SelectOption'),
        ],
        'SelectFilter',
      );
      final filters = <dynamic>[select];

      expect(selectGenreFilter(filters, 'sci-fi'), isTrue);
      expect(select.state, 2);
    });

    test('returns false and mutates nothing when genre does not match', () {
      final action = CheckBoxFilter('CheckBox', 'Action', 'action', 'CheckBox');
      final select = SelectFilter(
        'SelectFilter',
        'Genre',
        0,
        [SelectFilterOption('All', '', 'SelectOption')],
        'SelectFilter',
      );
      final filters = <dynamic>[
        GroupFilter('GroupFilter', 'Genres', [action], 'GroupFilter'),
        select,
      ];

      expect(selectGenreFilter(filters, 'Horror'), isFalse);
      expect(action.state, isFalse);
      expect(select.state, 0);
    });

    test('returns false for empty or whitespace query and empty filters', () {
      final filters = <dynamic>[
        GroupFilter(
          'GroupFilter',
          'Genres',
          [CheckBoxFilter('CheckBox', 'Action', 'action', 'CheckBox')],
          'GroupFilter',
        ),
      ];
      expect(selectGenreFilter(filters, ''), isFalse);
      expect(selectGenreFilter(filters, '   '), isFalse);
      expect(selectGenreFilter(<dynamic>[], 'Action'), isFalse);
    });
  });
}
