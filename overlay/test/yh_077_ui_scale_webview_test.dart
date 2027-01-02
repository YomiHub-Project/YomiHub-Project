import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mangayomi/modules/widgets/app_ui_scale.dart';

void main() {
  testWidgets('trang web giữ cỡ thật trong giao diện đã thu phóng', (t) async {
    const key = Key('page');
    for (final scale in [1.0, 0.75, 1.5]) {
      await t.pumpWidget(
        MediaQuery(
          data: const MediaQueryData(size: Size(800, 600)),
          child: Directionality(
            textDirection: TextDirection.ltr,
            child: AppUiScale(
              scale: scale,
              child: const AppUiNative(
                child: SizedBox.expand(key: key),
              ),
            ),
          ),
        ),
      );
      final size = t.getSize(find.byKey(key));
      expect(size.width, closeTo(800, 0.01), reason: 'scale $scale');
      expect(size.height, closeTo(600, 0.01), reason: 'scale $scale');
      final box = t.renderObject<RenderBox>(find.byKey(key));
      final end = box.localToGlobal(Offset(size.width, size.height));
      expect(end.dx, closeTo(800, 0.01));
      expect(end.dy, closeTo(600, 0.01));
    }
  });
}
