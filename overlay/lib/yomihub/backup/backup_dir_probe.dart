// Pure-Dart asynchronous directory existence probe with TTL cache and
// in-flight deduplication so /backupSync never blocks the UI isolate with
// Directory.existsSync() on slow/unmounted SD cards or Windows drives.
import 'dart:async';
import 'dart:io';

/// Checks whether [path] exists as a directory asynchronously without ever
/// throwing [FileSystemException] or other probe errors.
///
/// When [normalizePath] returns a different path (for example Windows `\\?\`
/// extended-length normalization) and that probe fails, falls back to [path]
/// once before returning `false`.
Future<bool> yhSafeDirExistsAsync(
  String path, {
  Future<bool> Function(String)? exists,
  String Function(String)? normalizePath,
}) async {
  if (path.isEmpty) return false;
  final check = exists ?? (String d) => Directory(d).exists();
  final candidate = normalizePath != null ? normalizePath(path) : path;
  try {
    return await check(candidate);
  } catch (_) {
    if (candidate != path) {
      try {
        return await check(path);
      } catch (_) {
        return false;
      }
    }
    return false;
  }
}

/// Caches async directory existence results per path with TTL expiration,
/// in-flight request deduplication, and generation-safe invalidation.
class YhAsyncDirStatusCache {
  YhAsyncDirStatusCache({
    this.ttl = const Duration(seconds: 60),
    DateTime Function()? now,
  }) : _now = now ?? DateTime.now;

  static final YhAsyncDirStatusCache shared = YhAsyncDirStatusCache();

  final Duration ttl;
  final DateTime Function() _now;

  final Map<String, ({bool exists, DateTime at})> _entries = {};
  final Map<String, Future<bool>> _inFlight = {};
  final Map<String, int> _generations = {};

  /// Number of currently running async probes (useful for tests/diagnostics).
  int get inFlightCount => _inFlight.length;

  /// Returns the cached existence value for [path], or `null` when missing
  /// or expired. Never performs I/O.
  bool? cached(String path) {
    final entry = _entries[path];
    if (entry == null) return null;
    if (_now().difference(entry.at) >= ttl) {
      _entries.remove(path);
      return null;
    }
    return entry.exists;
  }

  /// Resolves whether [path] exists, returning a cached result if fresh,
  /// joining any in-flight probe for the same [path], or starting a new
  /// async probe via [yhSafeDirExistsAsync].
  Future<bool> check(
    String path, {
    Future<bool> Function(String)? exists,
    String Function(String)? normalizePath,
  }) {
    if (path.isEmpty) return Future<bool>.value(false);
    final hit = cached(path);
    if (hit != null) return Future<bool>.value(hit);
    final running = _inFlight[path];
    if (running != null) return running;

    final gen = _generations[path] ?? 0;
    final future = yhSafeDirExistsAsync(
      path,
      exists: exists,
      normalizePath: normalizePath,
    ).then((value) {
      if ((_generations[path] ?? 0) == gen) {
        _entries[path] = (exists: value, at: _now());
      }
      return value;
    }).whenComplete(() {
      if ((_generations[path] ?? 0) == gen) {
        _inFlight.remove(path);
      }
    });
    _inFlight[path] = future;
    return future;
  }

  /// Invalidates [path] (or the whole cache when [path] is omitted).
  /// Any in-flight probe started before invalidation will not overwrite
  /// the cache when it completes.
  void invalidate([String? path]) {
    if (path == null) {
      final keys = {..._entries.keys, ..._inFlight.keys};
      for (final k in keys) {
        _generations[k] = (_generations[k] ?? 0) + 1;
      }
      _entries.clear();
      _inFlight.clear();
      return;
    }
    _generations[path] = (_generations[path] ?? 0) + 1;
    _entries.remove(path);
    _inFlight.remove(path);
  }
}
