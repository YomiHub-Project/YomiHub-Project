// YomiHub 0.7.1 – Lịch Sử: dựng danh sách hiển thị từ bản ghi History.
//
// Sửa các lỗi "Lịch Sử hiển thị sai, sắp xếp sai, bộ lọc lỗi" (sheet
// YomiHub Update, chủ dự án 13/12/2026):
//  * Truy vấn cũ không sắp xếp → chế độ lưới giữ thứ tự Isar (bộ vừa đọc có
//    thể nằm cuối). Nay sắp giảm dần theo thời gian (số), hoà thì id lớn trước.
//  * Thời gian so như chuỗi → sai với dữ liệu khôi phục/đồng bộ dạng giây hoặc
//    ISO. Nay chuẩn hoá về mili-giây ([yhHistoryMillis]).
//  * Ngày rỗng ('' từ đồng bộ) làm `int.parse('')` ném lỗi, cả tab báo lỗi.
//    Nay bản ghi không có thời gian hợp lệ bị bỏ qua (không ném).
//  * Tab lọc qua liên kết chương → bộ: chương bị xoá (gỡ nguồn, gộp sao lưu,
//    làm mới danh sách chương) làm mục biến mất. Nay bộ lấy theo
//    `history.mangaId` khi chương không còn, và tab xếp theo loại của BỘ
//    (bản sao lưu cũ không có itemType được đọc thành 0 = Truyện tranh).
//  * Tìm kiếm: tên bộ, tên chương/tập và tên nguồn, không phân biệt hoa/thường.
import 'package:mangayomi/models/chapter.dart';
import 'package:mangayomi/models/history.dart';
import 'package:mangayomi/models/manga.dart';

/// Một dòng Lịch Sử đã giải quyết bộ/chương.
class YhHistoryRow {
  final History history;
  final Manga manga;

  /// `null` khi chương đã bị xoá khỏi cơ sở dữ liệu.
  final Chapter? chapter;

  /// Thời gian đọc/xem, mili-giây kể từ epoch (đã chuẩn hoá).
  final int millis;

  const YhHistoryRow({
    required this.history,
    required this.manga,
    required this.chapter,
    required this.millis,
  });

  /// Chuỗi mili-giây dùng cho `dateFormat` / `dateFormatHour`.
  String get dateString => millis.toString();
}

/// Chuẩn hoá trường `History.date` về mili-giây.
///
/// Nhận: mili-giây (13 chữ số), giây (≤ 11 chữ số, từ bản sao lưu/đồng bộ
/// khác), số thực, hoặc ngày ISO-8601. Trả `null` khi rỗng/sai/≤ 0.
int? yhHistoryMillis(String? raw) {
  if (raw == null) return null;
  final s = raw.trim();
  if (s.isEmpty) return null;
  final n = num.tryParse(s);
  if (n != null) {
    if (n <= 0 || n.isNaN || n.isInfinite) return null;
    // < 1e11 ≈ trước năm 1973 nếu là mili-giây → coi là giây.
    final ms = n < 100000000000 ? (n * 1000).round() : n.round();
    return ms;
  }
  final d = DateTime.tryParse(s);
  if (d == null) return null;
  final ms = d.millisecondsSinceEpoch;
  return ms > 0 ? ms : null;
}

const _yhVnFrom =
    'àáạảãâầấậẩẫăằắặẳẵèéẹẻẽêềếệểễìíịỉĩòóọỏõôồốộổỗơờớợởỡùúụủũưừứựửữỳýỵỷỹđ';
const _yhVnTo =
    'aaaaaaaaaaaaaaaaaeeeeeeeeeeeiiiiiooooooooooooooooouuuuuuuuuuuyyyyyd';

/// Chữ thường, bỏ dấu tiếng Việt – tìm "biet nhe" ra "Tạm biệt nhé".
String yhFoldSearch(String s) {
  final lower = s.toLowerCase();
  final b = StringBuffer();
  for (final r in lower.runes) {
    final ch = String.fromCharCode(r);
    final i = _yhVnFrom.indexOf(ch);
    b.write(i >= 0 ? _yhVnTo[i] : ch);
  }
  return b.toString();
}

/// Dựng danh sách dòng cho một tab.
///
/// [mangaById], [chapterById]: bộ/chương đã nạp sẵn theo lô.
/// [sourceLabel]: tên nguồn để tìm kiếm (mặc định `manga.source`).
List<YhHistoryRow> yhBuildHistoryRows({
  required Iterable<History> entries,
  required Map<int, Manga> mangaById,
  required Map<int, Chapter> chapterById,
  required ItemType itemType,
  String search = '',
}) {
  final q = yhFoldSearch(search.trim());
  final rows = <YhHistoryRow>[];
  for (final h in entries) {
    final millis = yhHistoryMillis(h.date);
    if (millis == null) continue;
    final chapter = h.chapterId == null ? null : chapterById[h.chapterId];
    final mangaId = chapter?.mangaId ?? h.mangaId;
    if (mangaId == null) continue;
    final manga = mangaById[mangaId];
    if (manga == null) continue;
    if (manga.itemType != itemType) continue;
    if (q.isNotEmpty) {
      final hay = [
        manga.name ?? '',
        chapter?.name ?? '',
        manga.source ?? '',
      ].join('\n');
      if (!yhFoldSearch(hay).contains(q)) continue;
    }
    rows.add(
      YhHistoryRow(history: h, manga: manga, chapter: chapter, millis: millis),
    );
  }
  rows.sort((a, b) {
    final c = b.millis.compareTo(a.millis);
    if (c != 0) return c;
    return (b.history.id ?? 0).compareTo(a.history.id ?? 0);
  });
  return rows;
}

/// Mỗi bộ một dòng (dòng mới nhất), giữ thứ tự mới → cũ – dùng cho lưới.
List<YhHistoryRow> yhLatestPerManga(List<YhHistoryRow> sortedRows) {
  final seen = <int>{};
  final out = <YhHistoryRow>[];
  for (final r in sortedRows) {
    final id = r.manga.id;
    if (id == null || seen.add(id)) out.add(r);
  }
  return out;
}

/// Trả về các id bản ghi [History] thuộc tab [itemType] (dùng khi "Xoá tất cả"
/// trong Lịch Sử). Giải quyết bộ theo `chapter?.mangaId ?? history.mangaId`
/// giống [yhBuildHistoryRows] để không bỏ sót các dòng có chương đã bị xoá
/// hoặc bản sao lưu cũ mang sai `history.itemType`.
List<int> yhHistoryIdsForItemType({
  required Iterable<History> entries,
  required Map<int, Manga> mangaById,
  required Map<int, Chapter> chapterById,
  required ItemType itemType,
}) {
  final ids = <int>[];
  for (final h in entries) {
    final id = h.id;
    if (id == null) continue;
    final chapter = h.chapterId == null ? null : chapterById[h.chapterId];
    final mangaId = chapter?.mangaId ?? h.mangaId;
    if (mangaId == null) continue;
    final manga = mangaById[mangaId];
    if (manga == null || manga.itemType != itemType) continue;
    ids.add(id);
  }
  return ids;
}
