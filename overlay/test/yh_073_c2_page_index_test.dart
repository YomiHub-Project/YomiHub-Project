import 'package:flutter_test/flutter_test.dart';
import 'package:mangayomi/modules/manga/reader/utils/reader_page_index_math.dart';

void main() {
  test('stale spread indices do not become valid progress', () {
    final math = ReaderPageIndexMath(
      isDoublePageActive: true, singleFirst: false, pageCount: 4,
    );
    expect(math.tryPageViewToActualIndex(-1), isNull);
    expect(math.tryPageViewToActualIndex(2), isNull);
    expect(math.tryPageViewToActualIndex(1), 2);
  });

  test('empty and single-page mode reject invalid indices', () {
    final empty = ReaderPageIndexMath(
      isDoublePageActive: true, singleFirst: false, pageCount: 0,
    );
    final single = ReaderPageIndexMath(
      isDoublePageActive: false, singleFirst: false, pageCount: 2,
    );
    expect(empty.tryPageViewToActualIndex(0), isNull);
    expect(single.tryPageViewToActualIndex(2), isNull);
    expect(single.tryPageViewToActualIndex(1), 1);
  });
}
