import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

void main() {
  test('detail genre chips avoid per-chip BackdropFilter blur', () {
    final src = File(
      'lib/modules/manga/detail/widgets/manga_info_header.dart',
    ).readAsStringSync();
    expect(src, isNot(contains('LiquidGlassSurface(')));
    expect(src, contains('_buildGlassGenreChip('));
    expect(src, contains('width: double.infinity,'));
  });

  test('two-column detail view isolates both columns with RepaintBoundary', () {
    final src = File(
      'lib/modules/manga/detail/manga_detail_view.dart',
    ).readAsStringSync().replaceAll('\r\n', '\n');
    expect(src, contains('child: RepaintBoundary(\n                      child: SingleChildScrollView('));
    expect(src, contains('child: RepaintBoundary(\n                    child: Scrollbar('));
  });
}
