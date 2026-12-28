// YomiHub 0.7.5 r3 – Nhóm I (F-11): Giữ vị trí cuộn ở Mẫu Thư Viện bằng
// PageStorageKey<String> riêng theo loại (ItemType) và danh mục.
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mangayomi/models/manga.dart';
import 'package:mangayomi/modules/widgets/gridview_widget.dart';
import 'package:mangayomi/modules/widgets/listview_widget.dart';
import 'package:mangayomi/yomihub/library/library_template.dart';

double _offsetOf(WidgetTester tester, Finder scrollableContainer) {
  final scrollable = find.descendant(
    of: scrollableContainer,
    matching: find.byType(Scrollable),
  );
  return tester.state<ScrollableState>(scrollable.first).position.pixels;
}

Future<void> _jumpTo(
  WidgetTester tester,
  Finder scrollableContainer,
  double offset,
) async {
  final scrollable = find.descendant(
    of: scrollableContainer,
    matching: find.byType(Scrollable),
  );
  tester.state<ScrollableState>(scrollable.first).position.jumpTo(offset);
  await tester.pumpAndSettle();
}

class _CategorySwitchHarness extends StatefulWidget {
  const _CategorySwitchHarness({required this.useList});
  final bool useList;

  @override
  State<_CategorySwitchHarness> createState() => _CategorySwitchHarnessState();
}

class _CategorySwitchHarnessState extends State<_CategorySwitchHarness> {
  int? _categoryId = 1;

  @override
  Widget build(BuildContext context) {
    final key = PageStorageKey<String>(
      yhLibraryVerticalKey(
        ItemType.manga,
        categoryId: _categoryId,
        isList: widget.useList,
      ),
    );
    return Scaffold(
      appBar: AppBar(
        actions: [
          TextButton(
            key: const ValueKey('cat_1'),
            onPressed: () => setState(() => _categoryId = 1),
            child: const Text('C1'),
          ),
          TextButton(
            key: const ValueKey('cat_2'),
            onPressed: () => setState(() => _categoryId = 2),
            child: const Text('C2'),
          ),
        ],
      ),
      body: KeyedSubtree(
        key: ValueKey('body_$_categoryId'),
        child: widget.useList
            ? SuperListViewWidget(
                scrollKey: key,
                estimatedItemExtent: 60,
                itemCount: 80,
                itemBuilder: (context, index) => SizedBox(
                  height: 60,
                  child: Text('Row $_categoryId-$index'),
                ),
              )
            : GridViewWidget(
                scrollKey: key,
                gridSize: 2,
                childAspectRatio: 0.7,
                itemCount: 80,
                itemBuilder: (context, index) => Card(
                  child: Center(child: Text('Tile $_categoryId-$index')),
                ),
              ),
      ),
    );
  }
}

class _TemplateScrollHarness extends StatefulWidget {
  const _TemplateScrollHarness();

  @override
  State<_TemplateScrollHarness> createState() => _TemplateScrollHarnessState();
}

class _TemplateScrollHarnessState extends State<_TemplateScrollHarness>
    with SingleTickerProviderStateMixin {
  static const List<int?> _categories = [null, 1, 2];

  late final TabController _tabController;
  final PageStorageBucket _tabsBucket = PageStorageBucket();
  int _tabIndex = 1; // categoryId = 1
  bool _expanded = false;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(
      length: 12,
      vsync: this,
      initialIndex: _tabIndex,
    );
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final categoryId = _categories[_tabIndex];
    final categoryRow = Row(
      children: [
        Expanded(
          child: TabBar(
            controller: _tabController,
            isScrollable: true,
            tabAlignment: TabAlignment.start,
            onTap: (index) => setState(
              () => _tabIndex = index % _categories.length,
            ),
            tabs: [
              for (var i = 0; i < 12; i++)
                Tab(text: 'Danh mục dài $i'),
            ],
          ),
        ),
        TextButton(
          key: const ValueKey('toggle_expand'),
          onPressed: () => setState(() => _expanded = !_expanded),
          child: Text(_expanded ? 'Thu gọn' : 'Xem thêm'),
        ),
        TextButton(
          key: const ValueKey('pick_cat_1'),
          onPressed: () => setState(() => _tabIndex = 1),
          child: const Text('Cat1'),
        ),
        TextButton(
          key: const ValueKey('pick_cat_2'),
          onPressed: () => setState(() => _tabIndex = 2),
          child: const Text('Cat2'),
        ),
      ],
    );

    if (_expanded) {
      return Scaffold(
        body: Column(
          children: [
            categoryRow,
            Expanded(
              child: GridViewWidget(
                scrollKey: PageStorageKey<String>(
                  yhLibraryVerticalKey(ItemType.manga, categoryId: categoryId),
                ),
                gridSize: 2,
                childAspectRatio: 0.7,
                itemCount: 80,
                itemBuilder: (context, index) => Card(
                  child: Center(child: Text('Grid $categoryId-$index')),
                ),
              ),
            ),
          ],
        ),
      );
    }

    return Scaffold(
      body: ListView(
        key: PageStorageKey<String>(
          yhLibraryTemplateVerticalKey(ItemType.manga),
        ),
        children: [
          SizedBox(
            height: 220,
            child: ListView.separated(
              key: PageStorageKey<String>(yhLibraryHistoryKey(ItemType.manga)),
              scrollDirection: Axis.horizontal,
              itemCount: 30,
              separatorBuilder: (context, index) => const SizedBox(width: 8),
              itemBuilder: (context, index) => SizedBox(
                width: 110,
                child: Card(child: Center(child: Text('Hist $index'))),
              ),
            ),
          ),
          PageStorage(
            bucket: _tabsBucket,
            child: categoryRow,
          ),
          KeyedSubtree(
            key: ValueKey('yh_strip_${categoryId ?? 'all'}'),
            child: SizedBox(
              height: 220,
              child: ListView.separated(
                key: PageStorageKey<String>(
                  yhLibraryStripKey(ItemType.manga, categoryId: categoryId),
                ),
                scrollDirection: Axis.horizontal,
                itemCount: 30,
                separatorBuilder: (context, index) => const SizedBox(width: 8),
                itemBuilder: (context, index) => SizedBox(
                  width: 120,
                  child: Card(
                    child: Center(child: Text('Strip $categoryId-$index')),
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(height: 600),
        ],
      ),
    );
  }
}

void main() {
  test('khoá PageStorage duy nhất theo ItemType, danh mục và chế độ cuộn', () {
    final allKeys = <String>{};
    for (final itemType in ItemType.values) {
      expect(allKeys.add(yhLibraryTemplateVerticalKey(itemType)), isTrue);
      expect(allKeys.add(yhLibraryHistoryKey(itemType)), isTrue);
      final combos = <(int?, bool)>[
        (null, false),
        (null, true),
        (-1, false),
        (0, false),
        (1, false),
        (42, false),
      ];
      for (final (categoryId, withoutCategories) in combos) {
        expect(
          allKeys.add(
            yhLibraryStripKey(
              itemType,
              categoryId: categoryId,
              withoutCategories: withoutCategories,
            ),
          ),
          isTrue,
        );
        expect(
          allKeys.add(
            yhLibraryVerticalKey(
              itemType,
              categoryId: categoryId,
              withoutCategories: withoutCategories,
              isList: false,
            ),
          ),
          isTrue,
        );
        expect(
          allKeys.add(
            yhLibraryVerticalKey(
              itemType,
              categoryId: categoryId,
              withoutCategories: withoutCategories,
              isList: true,
            ),
          ),
          isTrue,
        );
      }
    }
    expect(yhLibraryCategoryKey(), 'all');
    expect(yhLibraryCategoryKey(withoutCategories: true), 'uncat');
    expect(yhLibraryCategoryKey(categoryId: 0), 'c0');
    expect(yhLibraryCategoryKey(categoryId: -1), 'c-1');
  });

  testWidgets('GridViewWidget giữ vị trí cuộn khi đổi danh mục', (tester) async {
    tester.view.physicalSize = const Size(400, 600);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(
      const MaterialApp(home: _CategorySwitchHarness(useList: false)),
    );
    await tester.pumpAndSettle();

    final c1 = find.byKey(
      PageStorageKey<String>(
        yhLibraryVerticalKey(ItemType.manga, categoryId: 1),
      ),
    );
    final c2 = find.byKey(
      PageStorageKey<String>(
        yhLibraryVerticalKey(ItemType.manga, categoryId: 2),
      ),
    );

    await _jumpTo(tester, c1, 260);
    expect(_offsetOf(tester, c1), closeTo(260, 0.5));

    await tester.tap(find.byKey(const ValueKey('cat_2')));
    await tester.pumpAndSettle();
    expect(_offsetOf(tester, c2), closeTo(0, 0.5));
    await _jumpTo(tester, c2, 140);
    expect(_offsetOf(tester, c2), closeTo(140, 0.5));

    await tester.tap(find.byKey(const ValueKey('cat_1')));
    await tester.pumpAndSettle();
    expect(_offsetOf(tester, c1), closeTo(260, 0.5));

    await tester.tap(find.byKey(const ValueKey('cat_2')));
    await tester.pumpAndSettle();
    expect(_offsetOf(tester, c2), closeTo(140, 0.5));
    expect(tester.takeException(), isNull);
  });

  testWidgets('SuperListViewWidget giữ vị trí cuộn khi đổi danh mục', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(400, 600);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(
      const MaterialApp(home: _CategorySwitchHarness(useList: true)),
    );
    await tester.pumpAndSettle();

    final c1 = find.byKey(
      PageStorageKey<String>(
        yhLibraryVerticalKey(ItemType.manga, categoryId: 1, isList: true),
      ),
    );
    final c2 = find.byKey(
      PageStorageKey<String>(
        yhLibraryVerticalKey(ItemType.manga, categoryId: 2, isList: true),
      ),
    );

    await _jumpTo(tester, c1, 220);
    expect(_offsetOf(tester, c1), closeTo(220, 0.5));

    await tester.tap(find.byKey(const ValueKey('cat_2')));
    await tester.pumpAndSettle();
    expect(_offsetOf(tester, c2), closeTo(0, 0.5));
    await _jumpTo(tester, c2, 90);
    expect(_offsetOf(tester, c2), closeTo(90, 0.5));

    await tester.tap(find.byKey(const ValueKey('cat_1')));
    await tester.pumpAndSettle();
    expect(_offsetOf(tester, c1), closeTo(220, 0.5));
    expect(tester.takeException(), isNull);
  });

  testWidgets(
    'Mẫu Thư Viện giữ vị trí cuộn dọc/ngang khi đổi danh mục và Xem thêm/Thu gọn',
    (tester) async {
      tester.view.physicalSize = const Size(400, 500);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);

      await tester.pumpWidget(
        const MaterialApp(home: _TemplateScrollHarness()),
      );
      await tester.pumpAndSettle();

      final tplV = find.byKey(
        PageStorageKey<String>(yhLibraryTemplateVerticalKey(ItemType.manga)),
      );
      final histH = find.byKey(
        PageStorageKey<String>(yhLibraryHistoryKey(ItemType.manga)),
      );
      final strip1 = find.byKey(
        PageStorageKey<String>(
          yhLibraryStripKey(ItemType.manga, categoryId: 1),
        ),
      );
      final strip2 = find.byKey(
        PageStorageKey<String>(
          yhLibraryStripKey(ItemType.manga, categoryId: 2),
        ),
      );
      final grid1 = find.byKey(
        PageStorageKey<String>(
          yhLibraryVerticalKey(ItemType.manga, categoryId: 1),
        ),
      );

      await _jumpTo(tester, tplV, 150);
      await _jumpTo(tester, histH, 180);
      await _jumpTo(tester, strip1, 240);

      // Cuộn TabBar bên trong PageStorage tách biệt không được ghi đè offset dọc.
      await _jumpTo(tester, find.byType(TabBar), 120);
      expect(_offsetOf(tester, tplV), closeTo(150, 0.5));

      // Đổi sang danh mục 2 rồi quay lại danh mục 1.
      await tester.tap(find.byKey(const ValueKey('pick_cat_2')));
      await tester.pumpAndSettle();
      expect(_offsetOf(tester, tplV), closeTo(150, 0.5));
      expect(_offsetOf(tester, histH), closeTo(180, 0.5));
      expect(_offsetOf(tester, strip2), closeTo(0, 0.5));
      await _jumpTo(tester, strip2, 110);

      await tester.tap(find.byKey(const ValueKey('pick_cat_1')));
      await tester.pumpAndSettle();
      expect(_offsetOf(tester, strip1), closeTo(240, 0.5));

      // Mở "Xem thêm", cuộn lưới đầy đủ, rồi bấm "Thu gọn".
      await tester.tap(find.byKey(const ValueKey('toggle_expand')));
      await tester.pumpAndSettle();
      await _jumpTo(tester, grid1, 300);
      expect(_offsetOf(tester, grid1), closeTo(300, 0.5));

      await tester.tap(find.byKey(const ValueKey('toggle_expand')));
      await tester.pumpAndSettle();
      expect(_offsetOf(tester, tplV), closeTo(150, 0.5));
      expect(_offsetOf(tester, histH), closeTo(180, 0.5));
      expect(_offsetOf(tester, strip1), closeTo(240, 0.5));

      // Mở "Xem thêm" lại: lưới đầy đủ giữ nguyên vị trí 300.
      await tester.tap(find.byKey(const ValueKey('toggle_expand')));
      await tester.pumpAndSettle();
      expect(_offsetOf(tester, grid1), closeTo(300, 0.5));
      expect(tester.takeException(), isNull);
    },
  );
}
