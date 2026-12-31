import 'package:flutter_test/flutter_test.dart';
import 'package:mangayomi/modules/anime/widgets/mobile.dart';

void main() {
  final hover = DateTime(2026, 12, 31, 18);

  test('a tap right after the hover keeps the controls', () {
    expect(
      hoverJustRevealed(hover, hover.add(const Duration(milliseconds: 320))),
      isTrue,
    );
  });

  test('a later tap hides them', () {
    expect(
      hoverJustRevealed(hover, hover.add(const Duration(seconds: 1))),
      isFalse,
    );
  });

  test('a finger tap never came from a hover', () {
    expect(hoverJustRevealed(null, hover), isFalse);
  });
}
