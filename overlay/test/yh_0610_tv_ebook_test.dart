// YomiHub 0.6.10 – bản TV ẩn mục "Ebook & PDF" (quyết định của chủ dự án 08/12/2026).
import 'package:flutter_test/flutter_test.dart';
import 'package:mangayomi/modules/more/more_screen.dart' show showEbookPdfEntry;
import 'package:mangayomi/utils/platform_utils.dart';

void main() {
  tearDown(() => debugIsTvOverride = null);

  test('điện thoại / máy tính: hiện Ebook & PDF', () {
    debugIsTvOverride = false;
    expect(showEbookPdfEntry, isTrue);
  });

  test('TV: ẩn Ebook & PDF', () {
    debugIsTvOverride = true;
    expect(showEbookPdfEntry, isFalse);
  });
}
