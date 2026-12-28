import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mangayomi/yomihub/library/library_hub_bar.dart';

void main() {
  const names = ['Truyện tranh', 'Phim & Điện ảnh', 'Tiểu thuyết', 'Play Books'];

  Future<void> show(WidgetTester tester, double width, double scale) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = Size(width, 700);
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      MaterialApp(
        home: MediaQuery(
          data: MediaQueryData(
            size: Size(width, 700),
            textScaler: TextScaler.linear(scale),
          ),
          child: Column(
            children: [
              LibraryHubTabBar(
                pill: true,
                current: '/0',
                onSelect: (_) {},
                tabs: [
                  for (final (i, n) in names.indexed)
                    LibraryHubTab(
                      route: '/$i',
                      label: n,
                      icon: Icons.book_outlined,
                      selectedIcon: Icons.book,
                    ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  for (final (width, scale) in [(320.0, 1.0), (411.0, 1.0), (411.0, 1.5)]) {
    testWidgets('all names whole and apart at $width x$scale', (tester) async {
      await show(tester, width, scale);
      expect(tester.takeException(), isNull);
      expect(find.byType(Icon), findsNothing);
      var last = 0.0;
      for (final n in names) {
        final r = tester.getRect(find.text(n));
        expect(r.left, greaterThanOrEqualTo(last));
        last = r.right;
      }
      expect(last, lessThanOrEqualTo(width));
    });
  }

  testWidgets('a wide window keeps the icons', (tester) async {
    await show(tester, 1400, 1);
    expect(find.byType(Icon), findsNWidgets(4));
  });
}
