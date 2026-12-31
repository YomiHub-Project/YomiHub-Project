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
import 'dart:isolate';

import 'package:flutter/foundation.dart' show setEquals, visibleForTesting;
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

LibraryChapterStats? _cachedStats;
List<int>? _cachedAllIds;
List<int?>? _cachedMangaIds;
Set<int> _cachedDownloadedKey = const <int>{};

/// Most recent background stats snapshot (null before first load).
LibraryChapterStats? get cachedLibraryChapterStats => _cachedStats;

@visibleForTesting
void resetLibraryBadgeStatsCacheForTest() {
  _cachedStats = null;
  _cachedAllIds = null;
  _cachedMangaIds = null;
  _cachedDownloadedKey = const <int>{};
}

/// 0.7.6 (log Xiaomi "object is unsendable"): a closure written inside the
/// provider takes the provider's Timer and stream along to the other isolate.
/// Here only the three lists can go.
Future<Map<int, int>> countDownloadedApart(
  List<int> allIds,
  List<int?> mangaIds,
  Set<int> downloaded,
) => Isolate.run(
  () => LibraryChapterStats.countForChapters(allIds, mangaIds, downloaded),
);

/// 0.7.6: how long to wait after a change. Watching a film saves its place
/// every few seconds, and each save counted 100 000 chapters again (3 s on the
/// phone): a slow count now rests ten times as long as it took.
Duration badgeStatsPause(int lastRunMs) => Duration(
  milliseconds: lastRunMs < 200 ? 800 : (lastRunMs * 10).clamp(2000, 30000),
);

/// Thống kê chương của cả thư viện (null khi đang đọc lần đầu).
final libraryBadgeStatsProvider = StreamProvider<LibraryChapterStats?>((ref) {
  ref.keepAlive();
  var downloaded = Set<int>.of(
    ref.read(downloadedChapterIdsProvider).asData?.value ?? const <int>{},
  );
  final ctrl = StreamController<LibraryChapterStats?>();
  var emitted = false;
  if (_cachedStats != null) {
    emitted = true;
    ctrl.add(_cachedStats);
  }
  Timer? debounce;
  var busy = false, again = false, disposed = false;
  var lastRunMs = 0;

  Future<void> run({bool onlyDownloads = false}) async {
    if (disposed) return;
    if (busy) {
      again = true;
      return;
    }
    busy = true;
    final sw = Stopwatch()..start();
    try {
      final prev = _cachedStats;
      final LibraryChapterStats st;
      if (onlyDownloads &&
          prev != null &&
          _cachedAllIds != null &&
          _cachedMangaIds != null) {
        final dlCopy = Set<int>.of(downloaded);
        final allIds = _cachedAllIds!;
        final mids = _cachedMangaIds!;
        final dl = dlCopy.isEmpty
            ? const <int, int>{}
            : await countDownloadedApart(allIds, mids, dlCopy);
        st = LibraryChapterStats(
          total: prev.total,
          read: prev.read,
          bookmarked: prev.bookmarked,
          downloaded: dl,
        );
        _cachedStats = st;
        _cachedDownloadedKey = dlCopy;
      } else {
        st = await loadLibraryChapterStatsAsync(
          isar,
          downloadedChapterIds: downloaded,
        );
        _cachedStats = st;
        _cachedDownloadedKey = Set<int>.of(downloaded);
      }
      // 0.7.3: avoid notifying downstream cards when chapter fields such as
      // lastPageRead changed without changing unread/bookmark/download counts.
      if (!disposed && (!emitted || prev == null || !st.sameCounts(prev))) {
        emitted = true;
        ctrl.add(st);
      }
      if (sw.elapsedMilliseconds > 1500) {
        AppLogger.logOnce('lib-badge-slow', '[Hiệu năng] Thống kê huy hiệu Thư viện mất ${sw.elapsedMilliseconds} ms (nền)');
      }
    } catch (e) {
      AppLogger.logOnce('lib-badge-stats', '[Thư viện] Không đọc được thống kê chương nền ($e) – dùng cách cũ',
          logLevel: LogLevel.warning);
      if (!disposed) ctrl.add(_cachedStats);
    } finally {
      busy = false;
      lastRunMs = sw.elapsedMilliseconds;
      if (again && !disposed) {
        again = false;
        debounce?.cancel();
        debounce = Timer(badgeStatsPause(lastRunMs), () => run());
      }
    }
  }

  ref.listen<AsyncValue<Set<int>>>(downloadedChapterIdsProvider, (_, next) {
    final nextSet = next.asData?.value;
    if (nextSet == null || setEquals(nextSet, downloaded)) return;
    downloaded = Set<int>.of(nextSet);
    if (!setEquals(downloaded, _cachedDownloadedKey)) {
      unawaited(run(onlyDownloads: _cachedStats != null));
    }
  });

  if (_cachedStats == null || !setEquals(downloaded, _cachedDownloadedKey)) {
    unawaited(run(onlyDownloads: _cachedStats != null));
  }
  final sub = isar.chapters.watchLazy().listen((_) {
    // Not started over at every change, or a film would put it off for ever.
    if (debounce?.isActive ?? false) return;
    debounce = Timer(badgeStatsPause(lastRunMs), () => run());
  });
  ref.onDispose(() {
    disposed = true;
    debounce?.cancel();
    sub.cancel();
    ctrl.close();
  });
  return ctrl.stream;
});

/// Như [LibraryChapterStats.load] nhưng chạy các truy vấn Isar song song
/// và tổng hợp bản đồ đếm trong [Isolate.run] (không chặn luồng UI).
Future<LibraryChapterStats> loadLibraryChapterStatsAsync(
  Isar db, {
  Set<int>? downloadedChapterIds,
}) async {
  final c = db.chapters;
  final wantDl = downloadedChapterIds != null && downloadedChapterIds.isNotEmpty;
  final midsFuture = c.where().mangaIdProperty().findAll();
  final readFuture = c.where().isReadEqualTo(true).mangaIdProperty().findAll();
  final bmFuture = c.where().isBookmarkedEqualTo(true).mangaIdProperty().findAll();
  final idsFuture = wantDl ? c.where().idProperty().findAll() : Future.value(const <int>[]);

  final results = await Future.wait<List<dynamic>>([
    midsFuture,
    readFuture,
    bmFuture,
    idsFuture,
  ]);
  final mids = results[0] as List<int?>;
  final readMids = results[1] as List<int?>;
  final bmMids = results[2] as List<int?>;
  final ids = results[3] as List<int>;

  _cachedMangaIds = mids;
  if (wantDl) _cachedAllIds = ids;

  return LibraryChapterStats.buildAsync(
    mangaIds: mids,
    readMangaIds: readMids,
    bookmarkedMangaIds: bmMids,
    allIds: ids,
    downloadedChapterIds: downloadedChapterIds ?? const <int>{},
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
  return m.unreadChaptersCount(settings);
}

/// Số chương đã tải cho huy hiệu.
int libraryDownloadedCount(Manga m, LibraryChapterStats? st, Set<int> downloadedIds, {bool statsLoading = false}) {
  final id = m.id;
  if (id != null && st != null && st.covers(id)) return st.downloaded[id] ?? 0;
  if (st == null && statsLoading) return 0;
  var n = 0;
  for (final c in m.chapters) {
    if (c.id != null && downloadedIds.contains(c.id)) n++;
  }
  return n;
}
