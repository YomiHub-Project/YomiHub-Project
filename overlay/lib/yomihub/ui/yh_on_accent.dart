import 'package:flutter/material.dart';

/// 0.7.5: text and icons on a surface filled with [accent]. White on the light
/// accent of the dark themes could hardly be read, above all from a sofa.
Color yhOnAccent(Color accent) =>
    accent.computeLuminance() > 0.36 ? const Color(0xFF10151A) : Colors.white;
