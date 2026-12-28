import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mangayomi/yomihub/ui/yh_on_accent.dart';
import 'package:mangayomi/yomihub/ui/yh_tabs.dart';

double _contrast(Color a, Color b) {
  final x = a.computeLuminance() + 0.05, y = b.computeLuminance() + 0.05;
  return x > y ? x / y : y / x;
}

void main() {
  test('text on an accent always reaches 4.2:1', () {
    for (var h = 0; h < 360; h += 10) {
      for (final v in [0.15, 0.3, 0.45, 0.6, 0.75, 0.9]) {
        final accent = HSLColor.fromAHSL(1, h.toDouble(), 0.8, v).toColor();
        expect(
          _contrast(accent, yhOnAccent(accent)),
          greaterThan(4.2),
          reason: '$accent',
        );
      }
    }
    expect(yhOnAccent(const Color(0xFF1565C0)), Colors.white);
  });

  testWidgets('three tabs scroll on a 411 dp phone, not on a tablet', (
    tester,
  ) async {
    Future<bool> at(double width, int count) async {
      late bool scroll;
      await tester.pumpWidget(
        MediaQuery(
          data: MediaQueryData(size: Size(width, 800)),
          child: Builder(
            builder: (context) {
              scroll = yhTabsScroll(context, count);
              return const SizedBox();
            },
          ),
        ),
      );
      return scroll;
    }

    expect(await at(411, 3), isTrue);
    expect(await at(411, 2), isFalse);
    expect(await at(800, 3), isFalse);
  });
}
