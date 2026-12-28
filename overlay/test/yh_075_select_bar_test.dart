import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mangayomi/modules/widgets/bottom_select_bar.dart';

void main() {
  Widget page(bool visible) => MaterialApp(
    home: Scaffold(
      // the details page: a scaffold with the select bar inside another one
      // that has the Read button strip under it
      bottomNavigationBar: const SizedBox(height: 60),
      body: Scaffold(
        bottomNavigationBar: BottomSelectBar(
          isVisible: visible,
          actions: [
            BottomSelectButton(icon: const Icon(Icons.done_all), onPressed: () {}),
          ],
        ),
      ),
    ),
  );

  testWidgets('a hidden select bar clips its buttons away', (tester) async {
    await tester.pumpWidget(page(false));
    final bar = find.byType(BottomSelectBar);
    expect(tester.getSize(bar).height, 0);
    final clip = find.descendant(of: bar, matching: find.byType(ClipPath));
    expect(clip, findsOneWidget);
    expect(tester.getSize(clip).height, 0);
    await tester.pumpWidget(page(true));
    await tester.pumpAndSettle();
    expect(tester.getSize(bar).height, 70);
    expect(find.byIcon(Icons.done_all).hitTestable(), findsOneWidget);
  });
}
