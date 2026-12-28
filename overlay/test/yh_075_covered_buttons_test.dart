import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mangayomi/yomihub/ui/mangayomi_v2/mv2_nav_shell.dart';
import 'package:mangayomi/yomihub/ui/shiori/shiori_nav_bar.dart';

Widget _wrap(Widget child, {double textScale = 1.0, EdgeInsets padding = EdgeInsets.zero}) =>
    ProviderScope(child: MaterialApp(
      home: Builder(
        builder: (context) => MediaQuery(
          data: MediaQuery.of(context).copyWith(
            textScaler: TextScaler.linear(textScale),
            padding: padding,
          ),
          child: Scaffold(
            body: const SizedBox.expand(),
            bottomNavigationBar: Material(child: child),
          ),
        ),
      ),
    ));

void main() {
  group('0.7.5 r3 Nhóm H – Không nút nào bị che / tràn', () {
    final mv2Dests = const [
      Mv2NavDestination(id: 'lib', label: 'Thư viện', icon: Icon(Icons.book)),
      Mv2NavDestination(id: 'act', label: 'Hoạt động', icon: Icon(Icons.notifications)),
      Mv2NavDestination(id: 'brw', label: 'Duyệt', icon: Icon(Icons.explore)),
      Mv2NavDestination(id: 'boo', label: 'Booru', icon: Icon(Icons.photo)),
      Mv2NavDestination(id: 'shf', label: 'Tủ Sách', icon: Icon(Icons.shelves)),
      Mv2NavDestination(id: 'mor', label: 'Thêm', icon: Icon(Icons.more_horiz)),
    ];

    for (final (size, showLabels, scale) in const [
      (Size(320, 568), false, 1.5),
      (Size(568, 320), true, 1.5),
      (Size(800, 600), true, 1.5),
    ]) {
      testWidgets(
        'Mv2FloatingNavBar không tràn ở ${size.width.toInt()}x${size.height.toInt()} labels=$showLabels x$scale',
        (tester) async {
          tester.view.physicalSize = size;
          tester.view.devicePixelRatio = 1;
          addTearDown(tester.view.reset);

          await tester.pumpWidget(
            _wrap(
              Mv2FloatingNavBar(
                destinations: mv2Dests,
                currentIndex: 0,
                showLabels: showLabels,
                onSelected: (_) {},
              ),
              textScale: scale,
            ),
          );
          await tester.pumpAndSettle();
          expect(tester.takeException(), isNull);
        },
      );
    }

    final shioriDests = const [
      ShioriNavDestination(label: 'Thư viện', icon: Icon(Icons.book)),
      ShioriNavDestination(label: 'Hoạt động', icon: Icon(Icons.notifications)),
      ShioriNavDestination(label: 'Duyệt', icon: Icon(Icons.explore)),
      ShioriNavDestination(label: 'Thêm', icon: Icon(Icons.more_horiz)),
    ];

    for (final (size, scale) in const [
      (Size(320, 568), 1.5),
      (Size(24, 300), 1.0),
    ]) {
      testWidgets(
        'ShioriFloatingNavBar không âm chiều rộng / không tràn ở ${size.width.toInt()}x${size.height.toInt()} x$scale',
        (tester) async {
          tester.view.physicalSize = size;
          tester.view.devicePixelRatio = 1;
          addTearDown(tester.view.reset);

          await tester.pumpWidget(
            _wrap(
              ShioriFloatingNavBar(
                destinations: shioriDests,
                selectedIndex: 0,
                onDestinationSelected: (_) {},
              ),
              textScale: scale,
            ),
          );
          await tester.pumpAndSettle();
          expect(tester.takeException(), isNull);
        },
      );
    }
  });
}
