// YomiHub 0.6.0 – Updates screen without UI freezes.
//
// Log 18/11/2026 20:16 (0.5.9, Xiaomi Android 16): "Giao diện bị treo 2.7 giây
// (luồng UI bị chặn) • màn hình: /updates" and a 2826 ms frame. The screen's
// build() called `e.chapter.loadSync()` for every Update row – one synchronous
// Isar read per row on the UI thread (thousands of rows after a library
// update), repeated on every rebuild/watch event.
//
// Fix: the provider resolves the chapter links before it emits, in chunks,
// with Isar's async API (runs on Isar's own thread). build() then finds the
// links already loaded and never touches the database row by row.
import 'dart:async';

import 'package:mangayomi/main.dart' show isar;
import 'package:mangayomi/models/manga.dart';
import 'package:mangayomi/models/update.dart';
import 'package:mangayomi/utils/log/logger.dart';

const int kUpdatePreloadChunk = 150;

/// 0.7.4: how many of the newest updates a tab resolves and shows at first,
/// and how many more it adds each time the reader nears the end of the list.
const int kUpdateWindowStep = 300;

/// 0.7.4: mangas of the Updates rows, one cache per tab.
///
/// Issue #4 (0.7.1, 14/12 22:22): "Giao diện bị treo 3.4 giây" right after
/// "nạp 2531/2531 chương ở nền". Up to 0.7.3.1 all tabs shared one cache and
/// one generation counter: when Comic, Film and Novel preloaded together, only
/// the last one kept its mangas and the others read theirs again with
/// getAllSync inside build().
class UpdateTabCache {
  final Map<int, Manga> mangas = {};

  /// Rows this tab currently wants; grows while scrolling.
  int window = kUpdateWindowStep;

  /// Generation of the newest preload: a slower, older one must not overwrite
  /// [mangas] with stale data.
  int gen = 0;
}

final Map<ItemType, UpdateTabCache> _tabCaches = {};

UpdateTabCache updateTabCache(ItemType type) =>
    _tabCaches.putIfAbsent(type, UpdateTabCache.new);

/// Newest first; rows without a valid date go last. Works on a copy.
List<Update> sortUpdatesNewestFirst(List<Update> list) {
  final keyed = [for (final u in list) (int.tryParse(u.date ?? '') ?? 0, u)];
  keyed.sort((a, b) => b.$1.compareTo(a.$1));
  return [for (final k in keyed) k.$2];
}

/// Sorts [list] newest first and resolves chapter + manga of the first
/// [UpdateTabCache.window] rows, [chunk] at a time. Rows after the window stay
/// unloaded until the screen asks for more with [growUpdateWindow].
Future<List<Update>> preloadUpdateChapters(
  List<Update> list,
  ItemType type, {
  int chunk = kUpdatePreloadChunk,
}) async {
  final sorted = sortUpdatesNewestFirst(list);
  await _resolveWindow(sorted, updateTabCache(type), chunk);
  return sorted;
}

/// Resolves the next [kUpdateWindowStep] rows of [sorted].
Future<void> growUpdateWindow(List<Update> sorted, ItemType type) {
  final cache = updateTabCache(type);
  if (cache.window < sorted.length) cache.window += kUpdateWindowStep;
  return _resolveWindow(sorted, cache, kUpdatePreloadChunk);
}

Future<void> _resolveWindow(
  List<Update> sorted,
  UpdateTabCache cache,
  int chunk,
) async {
  final gen = ++cache.gen;
  final sw = Stopwatch()..start();
  final wanted = sorted.take(cache.window).toList();
  final pending = [for (final u in wanted) if (!u.chapter.isLoaded) u];
  for (var i = 0; i < pending.length; i += chunk) {
    final end = (i + chunk) > pending.length ? pending.length : i + chunk;
    await Future.wait([for (final u in pending.sublist(i, end)) _load(u)]);
    if (gen != cache.gen) return; // a newer list or window took over
  }
  try {
    final ids = <int>{
      for (final u in wanted) ?u.chapter.value?.mangaId,
    };
    // Rebuilt from THIS list only: a deleted manga, or one that left the list,
    // must not linger.
    final fresh = <int, Manga>{};
    if (ids.isNotEmpty) {
      for (final m in await isar.mangas.getAll(ids.toList())) {
        if (m?.id != null) fresh[m!.id!] = m;
      }
    }
    if (gen == cache.gen) {
      cache.mangas
        ..clear()
        ..addAll(fresh);
    }
  } catch (e) {
    AppLogger.log(
      '[Hiệu năng] Trang Cập nhật: không đọc được danh sách truyện/phim: $e',
      logLevel: LogLevel.warning,
    );
  }
  if (sw.elapsedMilliseconds > 1500) {
    AppLogger.log(
      '[Hiệu năng] Trang Cập nhật: nạp ${pending.length}/${sorted.length} chương ở nền mất ${sw.elapsedMilliseconds} ms (không chặn giao diện)',
    );
  }
}

Future<void> _load(Update u) async {
  try {
    await u.chapter.load();
  } catch (_) {
    // A deleted chapter just stays unresolved; the screen drops that row.
  }
}


/// 0.6.5: "switchMap" without async*: for every [source] event, cancels the
/// previous inner stream and forwards the one built by [map]. Used by the
/// Updates provider (log 14 Stack Overflow, see isar_providers.dart).
Stream<R> yomiSwitchMap<T, R>(Stream<T> source, Stream<R> Function(T) map) {
  StreamSubscription<T>? outer;
  StreamSubscription<R>? inner;
  var outerDone = false;
  late final StreamController<R> c;
  c = StreamController<R>(
    onListen: () {
      outer = source.listen(
        (v) {
          final old = inner;
          inner = null;
          if (old != null) unawaited(old.cancel().catchError((_) {}));
          try {
            final paused = c.isPaused;
            var innerDone = false;
            final sub = map(v).listen(
              (e) { if (!c.isClosed) c.add(e); },
              onError: (e, st) { if (!c.isClosed) c.addError(e, st); },
              onDone: () {
                innerDone = true;
                inner = null;
                if (outerDone && !c.isClosed) c.close();
              },
            );
            if (paused) sub.pause();
            if (!innerDone) inner = sub;
          } catch (e, st) {
            if (!c.isClosed) c.addError(e, st);
          }
        },
        onError: (e, st) { if (!c.isClosed) c.addError(e, st); },
        onDone: () {
          outerDone = true;
          if (inner == null && !c.isClosed) c.close();
        },
      );
    },
    onPause: () {
      outer?.pause();
      inner?.pause();
    },
    onResume: () {
      outer?.resume();
      inner?.resume();
    },
    onCancel: () async {
      try {
        await inner?.cancel();
      } finally {
        await outer?.cancel();
      }
    },
  );
  return c.stream;
}
