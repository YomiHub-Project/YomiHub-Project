import 'package:flutter/material.dart';

/// 0.7.5: text and icons on a surface filled with [accent]. White on the light
/// accent of the dark themes could hardly be read, above all from a sofa.
/// Takes whichever of the two has the higher contrast ratio (WCAG).
Color yhOnAccent(Color accent) {
  const dark = Color(0xFF10151A);
  final l = accent.computeLuminance() + 0.05;
  return l / (dark.computeLuminance() + 0.05) > 1.05 / l ? dark : Colors.white;
}
