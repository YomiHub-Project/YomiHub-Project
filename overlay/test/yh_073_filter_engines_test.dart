import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mangayomi/eval/model/filter.dart';
import 'package:mangayomi/services/fetch_sources_list.dart';
import 'package:mangayomi/yomihub/filters/filter_profiles.dart';
import 'package:mangayomi/yomihub/filters/multi_select_search.dart';

void main() {
  group('0.7.3 Group F – extension filter engines & checkbox UI', () {
    testWidgets('KotatsuFilterView renders Select/Sort/Text/nested Group inside GroupFilter without chips or dropdowns', (tester) async {
      final innerText = TextFilter('text', 'Từ khóa phụ', null, state: 'abc');
      final innerSelect = SelectFilter('SelectFilter', 'Quốc gia', 0, [
        SelectFilterOption('Tất cả', '', 'SelectOption'),
        SelectFilterOption('Nhật', 'jp', 'SelectOption'),
      ], 'SelectFilter');
      final nested = GroupFilter('GroupFilter', 'Nhóm con', [innerSelect, innerText], 'GroupFilter');
      final group = GroupFilter('GroupFilter', 'Thể loại', [
        TriStateFilter(null, 'Hành động', 'action', null),
        nested,
      ], 'GroupFilter');
      var filters = <dynamic>[group];

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: SingleChildScrollView(
              child: StatefulBuilder(
                builder: (context, setState) => Column(
                  children: [
                    TextButton(
                      onPressed: () => setState(() {
                        filters = [
                          GroupFilter('GroupFilter', 'Thể loại', [
                            TriStateFilter(null, 'Hành động', 'action', null),
                            GroupFilter('GroupFilter', 'Nhóm con', [
                              SelectFilter('SelectFilter', 'Quốc gia', 0, [
                                SelectFilterOption('Tất cả', '', 'SelectOption'),
                                SelectFilterOption('Nhật', 'jp', 'SelectOption'),
                              ], 'SelectFilter'),
                              TextFilter('text', 'Từ khóa phụ', null, state: ''),
                            ], 'GroupFilter'),
                          ], 'GroupFilter'),
                        ];
                      }),
                      child: const Text('Reset'),
                    ),
                    KotatsuFilterView(filters: filters, onChanged: () {}),
                  ],
                ),
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.byWidgetPredicate((w) => w is DropdownButton), findsNothing);
      expect(find.byType(FilterChip), findsNothing);
      expect(find.text('Hành động'), findsOneWidget);
      expect(find.textContaining('Nhóm con'), findsOneWidget); // tiêu đề có số mục đang chọn: "Nhóm con (1)"
      expect(find.text('Nhật'), findsOneWidget);
      expect(find.widgetWithText(TextField, 'abc'), findsOneWidget);

      await tester.tap(find.text('Nhật'));
      await tester.pumpAndSettle();
      expect(innerSelect.state, 1);

      await tester.tap(find.text('Reset'));
      await tester.pumpAndSettle();
      expect(find.widgetWithText(TextField, 'abc'), findsNothing);
    });

    test('yomiExpandMultiSelect expands SelectFilter nested inside GroupFilter', () {
      final sf = SelectFilter('SelectFilter', 'Thể loại', 1, [
        SelectFilterOption('Tất cả', '', 'SelectOption'),
        SelectFilterOption('Action', 'action', 'SelectOption'),
        SelectFilterOption('Comedy', 'comedy', 'SelectOption'),
      ], 'SelectFilter', [1, 2]);
      final g = GroupFilter('GroupFilter', 'Bộ lọc nhóm', [sf], 'GroupFilter');

      final variants = yomiExpandMultiSelect([g]);
      expect(variants.length, 2);
      final states = variants
          .map((v) => ((v.first as GroupFilter).state.first as SelectFilter).state)
          .toList();
      expect(states, [1, 2]);
      expect(
        variants.every((v) => ((v.first as GroupFilter).state.first as SelectFilter).multi.isEmpty),
        isTrue,
      );
    });

    test('filtersFromJson decodes DamCoNuong-style GroupFilter TriState, Select, Sort', () {
      final decoded = filtersFromJson([
        {
          'name': 'Thể loại',
          'state': [
            {'name': '16+', 'state': 0},
            {'name': 'Manhwa', 'state': 1},
            {'name': 'NTR', 'state': 2},
          ],
        },
        {
          'name': 'Trạng thái',
          'state': 0,
          'values': [
            {'name': 'Tất cả', 'value': 'all'},
            {'name': 'Đang tiến hành', 'value': 'ongoing'},
          ],
        },
        {'name': 'Top TriState', 'state': 1, 'type': 'TriStateFilter'},
      ]);
      expect(decoded[0], isA<GroupFilter>());
      final g = decoded[0] as GroupFilter;
      expect(g.state.every((e) => e is TriStateFilter), isTrue);
      expect(decoded[1], isA<SelectFilter>());
      expect(decoded[2], isA<TriStateFilter>());
      expect((decoded[2] as TriStateFilter).state, 1);
    });
  });
}
