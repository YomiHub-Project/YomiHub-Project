import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mangayomi/modules/more/settings/appearance/providers/theme_provider.dart';
import 'package:mangayomi/yomihub/ui/mangayomi_v2/mv2_theme.dart';

void main() {
  for (final (name, ring) in [
    ('Cũ', tvFocusTheme),
    ('Mới', Mv2Theme.applyTvFocus),
  ]) {
    testWidgets('TV, giao diện $name: nút trên thanh tiêu đề có viền khi được chọn', (tester) async {
      final node = FocusNode();
      addTearDown(node.dispose);
      await tester.pumpWidget(
        MaterialApp(
          theme: ring(ThemeData(useMaterial3: true)),
          home: Scaffold(
            appBar: AppBar(
              actions: [
                IconButton(focusNode: node, icon: const Icon(Icons.search), onPressed: () {}),
              ],
            ),
          ),
        ),
      );
      double borderWidth() {
        final m = tester.widget<Material>(
          find.descendant(of: find.byType(IconButton), matching: find.byType(Material)).first,
        );
        final side = (m.shape! as OutlinedBorder).side;
        return side.style == BorderStyle.none ? 0 : side.width;
      }

      expect(borderWidth(), 0);
      node.requestFocus();
      await tester.pumpAndSettle();
      expect(borderWidth(), 2.5);
    });
  }
}
