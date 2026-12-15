import 'package:flutter_test/flutter_test.dart';
import 'package:mangayomi/models/history.dart';
import 'package:mangayomi/models/manga.dart';
import 'package:mangayomi/yomihub/library/library_template.dart';

History _h(int id, int chapterId, String date) => History(
  itemType: ItemType.manga,
  chapterId: chapterId,
  mangaId: id * 10,
  date: date,
)..id = id;

void main() {
  test('computeHistorySignature detects middle-item date and chapterId changes', () {
    final base = [
      _h(1, 100, '1700000001000'),
      _h(2, 200, '1700000002000'),
      _h(3, 300, '1700000003000'),
    ];
    final same = [
      _h(1, 100, '1700000001000'),
      _h(2, 200, '1700000002000'),
      _h(3, 300, '1700000003000'),
    ];
    final midDateChanged = [
      _h(1, 100, '1700000001000'),
      _h(2, 200, '1700000009999'),
      _h(3, 300, '1700000003000'),
    ];
    final midChapterChanged = [
      _h(1, 100, '1700000001000'),
      _h(2, 205, '1700000002000'),
      _h(3, 300, '1700000003000'),
    ];

    final sigBase = YhHistoryStrip.computeHistorySignature(ItemType.manga, 20, base);
    expect(
      YhHistoryStrip.computeHistorySignature(ItemType.manga, 20, same),
      sigBase,
    );
    expect(
      YhHistoryStrip.computeHistorySignature(ItemType.manga, 20, midDateChanged),
      isNot(sigBase),
    );
    expect(
      YhHistoryStrip.computeHistorySignature(ItemType.manga, 20, midChapterChanged),
      isNot(sigBase),
    );
    expect(
      YhHistoryStrip.computeHistorySignature(ItemType.manga, 20, const []),
      '0:20:0',
    );
  });
}
