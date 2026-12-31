import 'dart:io';

/// Why a local-source listing currently has no items (or needs attention).
enum LocalSourceEmptyReason {
  /// Items are present; no empty-state view should be shown.
  none,

  /// Android storage / all-files permission has not been granted yet.
  permissionDenied,

  /// Storage permission may be granted, but one or more configured folders
  /// returned a filesystem access-denied error when probed/listed.
  folderDenied,

  /// Access is available and no folder was denied; the folder simply has no
  /// imported items yet.
  empty,
}

/// Snapshot of local-source access state used by the UI to distinguish missing
/// file permission from a genuinely empty folder.
class LocalSourceAccessState {
  final bool isAndroid;
  final bool storagePermissionGranted;
  final List<String> deniedFolders;
  final bool isPermanentlyDenied;

  const LocalSourceAccessState({
    required this.isAndroid,
    required this.storagePermissionGranted,
    this.deniedFolders = const [],
    this.isPermanentlyDenied = false,
  });

  bool get hasDeniedFolders => deniedFolders.isNotEmpty;

  /// True whenever the user should be offered a permission / folder-access
  /// action (either as a full empty state or as a banner above existing items).
  bool get needsPermission =>
      isStoragePermissionStateDenied(
        isAndroid: isAndroid,
        isGranted: storagePermissionGranted,
      ) ||
      hasDeniedFolders;

  LocalSourceEmptyReason emptyReason({required bool hasItems}) {
    if (hasItems) return LocalSourceEmptyReason.none;
    if (isStoragePermissionStateDenied(
      isAndroid: isAndroid,
      isGranted: storagePermissionGranted,
    )) {
      return LocalSourceEmptyReason.permissionDenied;
    }
    if (hasDeniedFolders) {
      return LocalSourceEmptyReason.folderDenied;
    }
    return LocalSourceEmptyReason.empty;
  }
}

/// YomiPrefs key storing whether the user dismissed the local-storage
/// permission reminder banner (e.g., on Android TV where the system
/// "All files access" page cannot be left or should not keep nagging).
const String kLocalPermissionBannerDismissedKey =
    'localPermissionBannerDismissed';

/// Whether the local-storage permission reminder banner should be displayed.
bool shouldShowLocalPermissionBanner({
  required LocalSourceAccessState access,
  required bool dismissed,
}) => access.needsPermission && !dismissed;

/// Returns true on Android when storage/all-files permission is not granted.
bool isStoragePermissionStateDenied({
  required bool isAndroid,
  required bool isGranted,
}) => isAndroid && !isGranted;

/// Detects filesystem permission errors from `exists()`, `stat()`, or `list()`
/// across Android/Linux/macOS (EACCES=13, EPERM=1) and Windows ("Access is denied").
bool isPermissionDeniedError(Object? error) {
  if (error == null) return false;
  if (error is PathAccessException) return true;
  if (error is FileSystemException) {
    final code = error.osError?.errorCode;
    if (code == 13 || code == 1 || code == 5) return true;
    final msg = '${error.message} ${error.osError?.message ?? ''}'.toLowerCase();
    return msg.contains('permission denied') ||
        msg.contains('operation not permitted') ||
        msg.contains('access is denied');
  }
  return false;
}

/// Serializes and debounces local-source refresh triggers (pull-to-refresh,
/// app resume, route pop-back, permission grant) so rapid events never pile up
/// overlapping scans, while a forced refresh queued during an active run still
/// executes once right after it completes.
class LocalSourceRefreshGate {
  bool _inFlight = false;
  bool _pending = false;
  DateTime? _lastCompletedAt;
  int _completedRuns = 0;

  bool get inFlight => _inFlight;
  bool get hasPending => _pending;
  DateTime? get lastCompletedAt => _lastCompletedAt;
  int get completedRuns => _completedRuns;

  bool shouldRefresh({
    required DateTime now,
    bool force = false,
    Duration minInterval = const Duration(seconds: 1),
  }) {
    if (force) return true;
    final last = _lastCompletedAt;
    if (last == null) return true;
    return now.difference(last) >= minInterval;
  }

  /// Runs [action] if idle and past [minInterval] (or if [force] is true).
  /// Returns `true` if at least one execution ran in this call.
  Future<bool> run(
    Future<void> Function() action, {
    bool force = false,
    Duration minInterval = const Duration(seconds: 1),
    DateTime Function()? clock,
  }) async {
    final nowFn = clock ?? DateTime.now;
    if (_inFlight) {
      if (force) _pending = true;
      return false;
    }
    if (!shouldRefresh(now: nowFn(), force: force, minInterval: minInterval)) {
      return false;
    }
    _inFlight = true;
    try {
      do {
        _pending = false;
        await action();
        _lastCompletedAt = nowFn();
        _completedRuns++;
      } while (_pending);
      return true;
    } finally {
      _inFlight = false;
    }
  }
}
