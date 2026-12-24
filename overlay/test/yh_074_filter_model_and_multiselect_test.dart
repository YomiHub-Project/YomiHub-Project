import 'package:flutter_test/flutter_test.dart';
import 'package:mangayomi/eval/model/filter.dart';
import 'package:mangayomi/yomihub/filters/multi_select_search.dart';

void main() {
  group('0.7.4 Group F – Filter JSON round-trip & single-select sort/search', () {
    test('HeaderFilter round-trip preserves type and keeps legacy value fallback', () {
      final header = HeaderFilter('Quốc gia', 'HeaderFilter', type: 'country');
      final decoded = FilterList.fromJson(FilterList([header]).toJson()).filters;
      expect(decoded.single, isA<HeaderFilter>());
      expect((decoded.single as HeaderFilter).type, 'country');

      final legacy = HeaderFilter.fromJson({
        'name': 'Old note',
        'type_name': 'HeaderFilter',
        'value': 'legacy_type',
      });
      expect(legacy.type, 'legacy_type');
    });

    test('TextFilter round-trip preserves Aidoku RangeFrom/RangeTo subtype', () {
      final rangeGroup = GroupFilter(
        'year',
        'Year (1990–2026)',
        [
          TextFilter('year_from', 'Min', 'RangeFrom', state: '2000'),
          TextFilter('year_to', 'Max', 'RangeTo', state: '2025'),
        ],
        'GroupFilter',
      );
      final json = FilterList([rangeGroup]).toJson();
      final rawItems = (json['filters'] as List).single['state'] as List;
      expect(rawItems[0]['type_name'], 'TextFilter');
      expect(rawItems[0]['yh_sub_type'], 'RangeFrom');
      expect(rawItems[1]['yh_sub_type'], 'RangeTo');

      final decoded = FilterList.fromJson(json).filters.single as GroupFilter;
      final minFilter = decoded.state[0] as TextFilter;
      final maxFilter = decoded.state[1] as TextFilter;
      expect(minFilter.typeName, 'RangeFrom');
      expect(minFilter.state, '2000');
      expect(maxFilter.typeName, 'RangeTo');
      expect(maxFilter.state, '2025');
    });

    test('yomiSelectMultiAllowed blocks sort/search-by by type and multilingual name', () {
      List<SelectFilterOption> opts() => [
        SelectFilterOption('A', 'a', 'SelectOption'),
        SelectFilterOption('B', 'b', 'SelectOption'),
        SelectFilterOption('C', 'c', 'SelectOption'),
      ];

      expect(yomiSelectMultiAllowed(SelectFilter('sort', 'Custom', 0, opts(), 'SelectFilter')), isFalse);
      expect(yomiSelectMultiAllowed(SelectFilter('ir_sort', 'Custom', 0, opts(), 'SelectFilter')), isFalse);
      expect(yomiSelectMultiAllowed(SelectFilter('search_by', 'Field', 0, opts(), 'SelectFilter')), isFalse);
      expect(yomiSelectMultiAllowed(SelectFilter(null, 'Сортировка', 0, opts(), 'SelectFilter')), isFalse);
      expect(yomiSelectMultiAllowed(SelectFilter(null, 'Urutkan', 0, opts(), 'SelectFilter')), isFalse);
      expect(yomiSelectMultiAllowed(SelectFilter(null, 'Classificar', 0, opts(), 'SelectFilter')), isFalse);
      expect(yomiSelectMultiAllowed(SelectFilter(null, '排列', 0, opts(), 'SelectFilter')), isFalse);
      expect(yomiSelectMultiAllowed(SelectFilter(null, 'เรียงตาม', 0, opts(), 'SelectFilter')), isFalse);
      expect(yomiSelectMultiAllowed(SelectFilter('vb_genre', 'Thể loại', 0, opts(), 'SelectFilter')), isTrue);
      expect(yomiSelectMultiAllowed(SelectFilter('status', 'Status', 0, opts(), 'SelectFilter')), isTrue);
    });
  });
}
