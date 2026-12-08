// 0.6.9: số chương chưa đọc / đã tải trên thẻ Thư viện mà KHÔNG nạp IsarLinks
// `manga.chapters` trên luồng UI.
//
// Log Note 9 (0.6.7–0.6.8): "Giao diện bị treo 2,5–5,6 giây • /MangaLibrary", khung
// đầu Thư viện 2.100 ms (gfxinfo). 0.5.9 đã chuyển bộ lọc/sắp xếp sang
// LibraryChapterStats, nhưng mỗi thẻ bìa (LibraryBadgeWidget, Mv2MangaCard, danh sách)
// vẫn gọi `entry.unreadChaptersCount()` / duyệt `entry.chapters` → Isar giải tuần tự
// toàn bộ chương của mọi bộ đang hiển thị, đồng bộ, trong `build`; sắp xếp "chưa đọc"
// đảo chiều (library_body.dart) còn làm việc đó cho CẢ thư viện.
// Nay: thống kê đọc bằng truy vấn thuộc tính BẤT ĐỒNG BỘ (Isar chạy ở isolate riêng),
// tính lại 800 ms sau khi bảng chương đổi; thẻ dùng số này, chỉ bộ thiếu trường
// mangaId (dữ liệu rất cũ) hoặc có bộ lọc nhóm dịch mới dùng cách cũ.
import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:isar_community/isar.dart';
import 'package:mangayomi/main.dart' show isar;
import 'package:mangayomi/models/chapter.dart';
import 'package:mangayomi/models/manga.dart';
import 'package:mangayomi/models/settings.dart';
import 'package:mangayomi/modules/library/providers/library_filter_provider.dart';
import 'package:mangayomi/utils/extensions/manga_extensions.dart';
import 'package:mangayomi/utils/log/logger.dart';
import 'package:mangayomi/yomihub/library/library_chapter_stats.dart';

/// Thống kê chương của cả thư viện (null khi đang đọc lần đầu).
final libraryBadgeStatsProvider = StreamProvider<LibraryChapterStats?>((ref) {
  final downloaded = ref.watch(downloadedChapterIdsProvider).asData?.value ?? const <int>{};
  final ctrl = StreamController<LibraryChapterStats?>();
  Timer? debounce;
  var busy = false, again = false, disposed = false;

  Future<void> run() async {
    if (disposed) return;
    if (busy) {
      again = true;
      return;
    }
    busy = true;
    final sw = Stopwatch()..start();
    try {
      final st = await loadLibraryChapterStatsAsync(isar, downloadedChapterIds: downloaded);
      if (!disposed) ctrl.add(st);
      if (sw.elapsedMilliseconds > 1500) {
        AppLogger.logOnce('lib-badge-slow', '[Hiệu năng] Thống kê huy hiệu Thư viện mất ${sw.elapsedMilliseconds} ms (nền)');
      }
    } catch (e) {
      AppLogger.logOnce('lib-badge-stats', '[Thư viện] Không đọc được thống kê chương nền ($e) – dùng cách cũ',
          logLevel: LogLevel.warning);
      if (!disposed) ctrl.add(null);
    } finally {
      busy = false;
      if (again && !disposed) {
        again = false;
        unawaited(run());
      }
    }
  }

  unawaited(run());
  final sub = isar.chapters.watchLazy().listen((_) {
    debounce?.cancel();
    debounce = Timer(const Duration(milliseconds: 800), run);
  });
  ref.onDispose(() {
    disposed = true;
    debounce?.cancel();
    sub.cancel();
    ctrl.close();
  });
  return ctrl.stream;
});

/// Như [LibraryChapterStats.load] nhưng dùng truy vấn bất đồng bộ (không chặn luồng UI).
Future<LibraryChapterStats> loadLibraryChapterStatsAsync(Isar db, {Set<int>? downloadedChapterIds}) async {
  final c = db.chapters;
  final mids = await c.where().mangaIdProperty().findAll();
  final readMids = await c.where().isReadEqualTo(true).mangaIdProperty().findAll();
  final bmMids = await c.where().isBookmarkedEqualTo(true).mangaIdProperty().findAll();
  var dl = const <int, int>{};
  if (downloadedChapterIds != null && downloadedChapterIds.isNotEmpty) {
    final ids = await c.where().idProperty().findAll();
    dl = LibraryChapterStats.countForChapters(ids, mids, downloadedChapterIds);
  }
  return LibraryChapterStats(
    total: LibraryChapterStats.countIds(mids),
    read: LibraryChapterStats.countIds(readMids),
    bookmarked: LibraryChapterStats.countIds(bmMids),
    downloaded: dl,
  );
}

bool _hasScanlatorFilter(Manga m, Settings settings) =>
    settings.filterScanlatorList?.any((e) => e.mangaId == m.id && (e.scanlators?.isNotEmpty ?? false)) ?? false;

/// Số chương chưa đọc cho huy hiệu: dùng thống kê nền; khi thống kê chưa có trả 0
/// (huy hiệu hiện sau < 1 s) thay vì nạp chương trên luồng UI.
int libraryUnreadCount(Manga m, Settings settings, LibraryChapterStats? st, {bool statsLoading = false}) {
  final id = m.id;
  if (id != null && st != null && st.covers(id) && !_hasScanlatorFilter(m, settings)) return st.unreadOf(id);
  if (st == null && statsLoading) return 0;
  if (st != null && id != null && !st.covers(id) && !_hasScanlatorFilter(m, settings)) return 0; // bộ không có chương
  return m.unreadChaptersCount(settings);
}

/// Số chương đã tải cho huy hiệu.
int libraryDownloadedCount(Manga m, LibraryChapterStats? st, Set<int> downloadedIds, {bool statsLoading = false}) {
  final id = m.id;
  if (id != null && st != null && st.covers(id)) return st.downloaded[id] ?? 0;
  if (st == null && statsLoading) return 0;
  if (st != null && id != null) return 0;
  var n = 0;
  for (final c in m.chapters) {
    if (c.id != null && downloadedIds.contains(c.id)) n++;
  }
  return n;
}
