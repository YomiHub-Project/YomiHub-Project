import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mangayomi/yomihub/ui/mangayomi_v2/mv2_adaptive.dart';
import 'package:mangayomi/yomihub/ui/mangayomi_v2/mv2_nav_shell.dart';

const _labels = ['Thư viện', 'Hoạt động', 'Booru', 'Tủ Sách', 'Duyệt', 'Thêm'];

Future<void> _pump(WidgetTester t, {required bool expanded}) async {
  // A phone held sideways (Galaxy Note 9: 797 x 387 dp).
  t.view.physicalSize = const Size(797, 387);
  t.view.devicePixelRatio = 1;
  addTearDown(t.view.reset);
  await t.pumpWidget(
    ProviderScope(
      child: MaterialApp(
        home: Scaffold(
          body: Row(
            children: [
              Mv2AdaptiveRail(
                isTvOverride: false,
                initialExpanded: expanded,
                expanded: expanded,
                selectedIndex: 0,
                onDestinationSelected: (_) {},
                destinations: [
                  for (final l in _labels)
                    Mv2NavDestination(
                      id: l,
                      label: l,
                      tooltip: l,
                      icon: Badge(
                        // Width of "999+" in Roboto 11: the test font draws
                        // square letters, almost twice as wide.
                        label: SizedBox(key: ValueKey('b$l'), width: 26, height: 12),
                        child: Icon(Icons.circle, key: ValueKey('i$l')),
                      ),
                    ),
                ],
              ),
              const Expanded(child: SizedBox.expand()),
            ],
          ),
        ),
      ),
    ),
  );
  await t.pumpAndSettle();
}

void main() {
  testWidgets('Thanh bên mở rộng: số đếm không đè lên nhãn', (t) async {
    await _pump(t, expanded: true);
    expect(t.takeException(), isNull);
    for (var i = 0; i < _labels.length; i++) {
      final count = t.getRect(find.byKey(ValueKey('b${_labels[i]}')));
      final label = t.getRect(find.text(_labels[i]));
      expect(count.overlaps(label), isFalse, reason: _labels[i]);
      expect(label.left - count.right, greaterThanOrEqualTo(6));
    }
  });

  testWidgets('Thanh bên thu gọn ở màn ngang thấp: thấy đủ mọi mục', (t) async {
    await _pump(t, expanded: false);
    expect(t.takeException(), isNull);
    for (final l in _labels) {
      final r = t.getRect(find.byKey(ValueKey('i$l')));
      expect(r.bottom, lessThanOrEqualTo(387), reason: l);
      expect(find.byKey(ValueKey('i$l')).hitTestable(), findsOneWidget);
    }
  });
}
