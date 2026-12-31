import 'dart:async';
import 'dart:io';

import 'package:hive/hive.dart';
import 'package:mangayomi/utils/log/logger.dart';
import 'package:mangayomi/yomihub/player/resume_policy.dart';
import 'package:mangayomi/yomihub/prefs/yomi_hive.dart';

/// Whether [error] is a transient file-access lock (e.g. Windows errno 5
/// "Access is denied" while OneDrive or antivirus scans the Hive file, or
/// sharing/lock violation errno 32/33). POSIX errno 13 (permission denied)
/// fails fast.
bool yhIsTransientAccessError(Object error) {
  if (error is PathAccessException) {
    final code = error.osError?.errorCode;
    return code == null ||
        code == OSError.noErrorCode ||
        code == 5 ||
        code == 32 ||
        code == 33;
  }
  if (error is FileSystemException) {
    final code = error.osError?.errorCode;
    if (code == 5 || code == 32 || code == 33) return true;
    final msg = (error.osError?.message ?? error.message).toLowerCase();
    return msg.contains('access is denied') ||
        msg.contains('sharing violation') ||
        msg.contains('used by another process');
  }
  return false;
}

/// Runs [action] with short exponential backoff when it throws a transient
/// [PathAccessException] / [FileSystemException] (default: 4 attempts with
/// delays 50 ms, 100 ms, 200 ms).
Future<T> yhRetryOnAccessDenied<T>(
  Future<T> Function() action, {
  int maxAttempts = 4,
  Duration initialDelay = const Duration(milliseconds: 50),
  Future<void> Function(Duration)? wait,
}) async {
  final sleep = wait ?? (Duration d) => Future<void>.delayed(d);
  var attempt = 0;
  var delay = initialDelay;
  while (true) {
    attempt++;
    try {
      return await action();
    } catch (e) {
      if (attempt >= maxAttempts || !yhIsTransientAccessError(e)) {
        rethrow;
      }
      await sleep(delay);
      delay = Duration(milliseconds: delay.inMilliseconds * 2);
    }
  }
}

/// YomiHub 0.5.7 (U7 / FC39): the last watched position of every episode,
/// kept in memory and in a small Hive box next to the Isar row.
///
/// Why: the Isar write goes through the serialized database write queue. When
/// a long job holds that queue (library update, backup, extension sync) the
/// position written on exit is still waiting when the episode is reopened, so
/// the player read the previous value and "did not resume from where I left".
/// The mark is written synchronously (memory) and without the queue (Hive),
/// so reopening – even after the app was killed – sees the real last position.
class YomiResumeStore {
  YomiResumeStore._();
  static const boxName = 'yomihub_resume';
  static const maxEntries = 300;

  static final Map<int, ResumeMark> _mem = {};
  static final Map<String, List<int>?> _pendingWrites = {};
  static bool _flushing = false;
  static Box? _box;
  static Future<void>? _opening;

  /// Unit tests switch the Hive part off (memory only).
  static bool persistent = true;

  /// Loads the persisted marks once. Never throws, never waits more than 2 s.
  static Future<void> ensureOpen() => !persistent
      ? Future<void>.value()
      : _opening ??= _load()
      .timeout(const Duration(seconds: 2))
      .catchError((Object e) {
        AppLogger.logOnce(
          'resume-store-open',
          '[Trình phát] Không mở được bộ nhớ vị trí xem (vẫn dùng cơ sở dữ liệu): $e',
          logLevel: LogLevel.warning,
        );
      });

  static Future<void> _load() async {
    final box = await YomiHive.open(boxName);
    _box = box;
    final stale = <dynamic>[];
    final all = <(dynamic, ResumeMark)>[];
    for (final k in box.keys) {
      final id = int.tryParse('$k');
      final mark = ResumeMark.fromList(box.get(k));
      if (id == null || mark == null) {
        stale.add(k);
        continue;
      }
      all.add((k, mark));
      // A newer in-memory mark (taken before the box finished opening) wins.
      final cur = _mem[id];
      if (cur == null || cur.atMs < mark.atMs) _mem[id] = mark;
    }
    if (all.length > maxEntries) {
      all.sort((a, b) => a.$2.atMs.compareTo(b.$2.atMs));
      for (final e in all.take(all.length - maxEntries)) {
        stale.add(e.$1);
        _mem.remove(int.tryParse('${e.$1}'));
      }
    }
    if (stale.isNotEmpty) {
      unawaited(
        yhRetryOnAccessDenied(() => box.deleteAll(stale)).catchError((_) {}),
      );
    }
  }

  static ResumeMark? peek(int? episodeId) =>
      episodeId == null ? null : _mem[episodeId];

  static void remember(
    int? episodeId,
    Duration position,
    Duration? total, {
    int? nowMs,
  }) {
    if (episodeId == null) return;
    final mark = ResumeMark(
      position.inMilliseconds,
      total?.inMilliseconds ?? 0,
      nowMs ?? DateTime.now().millisecondsSinceEpoch,
    );
    _mem[episodeId] = mark;
    if (!persistent) return;
    final box = _box;
    if (box == null) {
      unawaited(ensureOpen());
      return;
    }
    _enqueueWrite('$episodeId', mark.toList());
  }

  static void forget(int? episodeId) {
    if (episodeId == null) return;
    _mem.remove(episodeId);
    if (_box == null) return;
    _enqueueWrite('$episodeId', null);
  }

  static void _enqueueWrite(String key, List<int>? value) {
    _pendingWrites[key] = value;
    if (_flushing) return;
    _flushing = true;
    unawaited(_drainWrites());
  }

  static Future<void> _drainWrites() async {
    try {
      while (_pendingWrites.isNotEmpty) {
        final box = _box;
        if (box == null) {
          _pendingWrites.clear();
          return;
        }
        final entry = _pendingWrites.entries.first;
        _pendingWrites.remove(entry.key);
        final value = entry.value;
        try {
          if (value == null) {
            await yhRetryOnAccessDenied(() => box.delete(entry.key));
          } else {
            await yhRetryOnAccessDenied(() => box.put(entry.key, value));
          }
        } catch (e) {
          if (value != null) {
            AppLogger.logOnce(
              'resume-store-put',
              '[Trình phát] Trình phát video không lưu đúng vị trí đã xem (bộ nhớ phụ): $e',
              logLevel: LogLevel.warning,
            );
          }
        }
      }
    } finally {
      _flushing = false;
    }
  }

  /// Test hook.
  static void resetForTest() {
    _mem.clear();
    _pendingWrites.clear();
    _flushing = false;
    _box = null;
    _opening = null;
  }
}
