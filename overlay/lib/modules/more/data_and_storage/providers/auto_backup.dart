import 'dart:async';
import 'dart:io';

import 'package:flutter/foundation.dart' show visibleForTesting;
import 'package:mangayomi/modules/more/data_and_storage/providers/backup.dart';
import 'package:mangayomi/services/crash_report.dart';
import 'package:mangayomi/providers/storage_provider.dart';
import 'package:mangayomi/repositories/settings_repository.dart';
import 'package:mangayomi/utils/log/logger.dart';
import 'package:mangayomi/yomihub/backup/backup_dir_probe.dart';
import 'package:mangayomi/yomihub/library/download_index.dart';
import 'package:mangayomi/yomihub/prefs/yomi_prefs.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
part 'auto_backup.g.dart';

@riverpod
class BackupFrequencyState extends _$BackupFrequencyState {
  @override
  int build() {
    return settingsRepository.current.backupFrequency ?? 0;
  }

  void set(int value) {
    state = value;
    _setBackupFrequency(value);
  }
}

@riverpod
class BackupFrequencyOptionsState extends _$BackupFrequencyOptionsState {
  @override
  List<int> build() {
    return settingsRepository.current.backupListOptions ??
        [0, 1, 2, 3, 4, 5, 6, 7, 10];
  }

  void set(List<int> values) {
    state = values;
    settingsRepository.update((s) => s.backupListOptions = values);
  }
}

@riverpod
class AutoBackupLocationState extends _$AutoBackupLocationState {
  @override
  (String, String) build() {
    ref.keepAlive();
    _refresh();
    return ("", settingsRepository.current.autoBackupLocation ?? "");
  }

  void set(String location) {
    state = (p.join(_storageProvider!.path, "backup"), location);
    settingsRepository.update((s) => s.autoBackupLocation = location);
  }

  Directory? _storageProvider;

  Future _refresh() async {
    _storageProvider = Platform.isIOS
        ? await StorageProvider().getIosBackupDirectory()
        : await StorageProvider().getDefaultDirectory();
    state = (
      Platform.isIOS
          ? _storageProvider!.path
          : p.join(_storageProvider!.path, "backup"),
      settingsRepository.current.autoBackupLocation ?? "",
    );
  }
}

/// True when the user is actively watching video or reading so background
/// auto-backup defers until the player/reader closes.
@visibleForTesting
bool isActiveMediaRoute(String? screen) {
  if (screen == null || screen.isEmpty) return false;
  return screen.startsWith('/animePlayerView') ||
      screen == '/manga-reader' ||
      screen.startsWith('/mangaReaderView') ||
      screen.startsWith('/novelReaderView');
}

/// 0.7.4: chờ bao lâu rồi thử lại khi một lần tự sao lưu không xong.
const kAutoBackupRetryDelay = Duration(minutes: 30);

/// Called every 5 minutes by the main screen.
///
/// 0.7.4: the keep-alive link is closed when a check ends. It used to stay
/// open, so the finished provider was cached and every later `ref.read` got
/// the old result: one check per app launch, and a backup skipped because a
/// film was playing was not tried again until the app was restarted. While a
/// check runs the link is held, so two ticks never start two backups.
@riverpod
Future<void> checkAndBackup(Ref ref) async {
  final link = ref.keepAlive();
  try {
    await _checkAndBackup(ref);
  } catch (e) {
    // doBackUp đã ghi chi tiết; lịch đã được dời sang lần thử lại gần.
    AppLogger.log(
      '[Sao lưu] Tự sao lưu chưa xong, thử lại sau ${kAutoBackupRetryDelay.inMinutes} phút: $e',
      logLevel: LogLevel.warning,
    );
  } finally {
    link.close();
  }
}

Future<void> _checkAndBackup(Ref ref) async {
  final settings = settingsRepository.current;
  final backupFrequency = _duration(settings.backupFrequency);
  if (backupFrequency == null || settings.startDatebackup == null) return;

  final startDatebackup = DateTime.fromMillisecondsSinceEpoch(
    settings.startDatebackup!,
  );
  if (!DateTime.now().isAfter(startDatebackup)) return;
  if (isActiveMediaRoute(CrashReports.screen)) return;
  // 0.7.4: hẹn lần thử lại trước, chỉ hẹn đủ chu kỳ khi sao lưu xong. Trước
  // đây lịch dời cả chu kỳ (tới 7 ngày) ngay cả khi lần sao lưu thất bại.
  settingsRepository.update((s) => s.startDatebackup =
      DateTime.now().add(kAutoBackupRetryDelay).millisecondsSinceEpoch);
  final storageProvider = StorageProvider();
  final backupLocation = ref.read(autoBackupLocationStateProvider).$2;
  Directory? backupDirectory;
  if (Platform.isIOS) {
    backupDirectory = await (storageProvider.getIosBackupDirectory());
  } else {
    final defaultDirectory = await storageProvider.getDefaultDirectory();
    // 0.5.3 (open item of 0.5.2): settings restored from an Android backup
    // carried "/storage/3730-6132/Backup & Sync/..." to Windows, where the
    // auto-backup then created a "\storage\..." folder on the current drive.
    // A location that does not belong to this platform falls back to the
    // default folder (and is logged once) instead of being created.
    final usable = backupLocation.isNotEmpty &&
        await _isUsableBackupLocationAsync(backupLocation);
    if (backupLocation.isNotEmpty && !usable) {
      AppLogger.logOnce(
        'autobackup-foreign-path:$backupLocation',
        '[Sao lưu] Vị trí tự sao lưu "$backupLocation" không dùng được trên '
        'thiết bị này (đường dẫn của nền tảng khác hoặc thẻ nhớ đã tháo) – '
        'dùng thư mục mặc định.',
        logLevel: LogLevel.warning,
      );
    }
    backupDirectory = Directory(
      usable ? backupLocation : p.join(defaultDirectory!.path, "backup"),
    );
  }
  final wanted = await automaticBackupDirectoryAsync(backupDirectory!.path);
  if (wanted == null) return;
  final dir = await writableBackupDirectory(wanted);
  await sweepStaleBackupTemps(dir.path);
  await ref.read(doBackUpProvider(
    list: ref.read(backupFrequencyOptionsStateProvider),
    path: dir.path,
    context: null,
  ).future);
  // Người dùng có thể đã đổi hoặc tắt chu kỳ trong lúc đang sao lưu.
  _setBackupFrequency(settingsRepository.current.backupFrequency ?? 0);
  await pruneOldBackups(dir.path);
}

/// Returns [dir] when the app can write there, else (Android only) the app's
/// own external folder, which needs no permission.
///
/// 0.6.8 (TC068_TV_07 r5): Android 11+ TVs rarely grant "All files access".
/// 0.7.4: shared with the automatic backup, which used to fail there on every
/// run while the "Sao Lưu" button already fell back.
Future<Directory> writableBackupDirectory(Directory dir) async {
  try {
    await StorageProvider().createDirectorySafely(dir.path);
    final probe = File(p.join(dir.path, '.yh_write_test'));
    await probe.writeAsString('ok', flush: true);
    await probe.delete();
    return dir;
  } catch (_) {
    if (!Platform.isAndroid) rethrow;
    final ext = await getExternalStorageDirectory();
    if (ext == null) rethrow;
    final fb = Directory(p.join(ext.path, 'backup', 'autobackup'));
    await fb.create(recursive: true);
    AppLogger.logOnce(
      'backup-dir-fallback',
      '[Sao lưu] Không ghi được vào ${dir.path} (chưa cấp quyền truy cập mọi tệp?) – dùng thư mục của ứng dụng ${fb.path}',
      logLevel: LogLevel.warning,
    );
    return fb;
  }
}

// Tệp tạm của writeMangayomiBackupZip: JSON chưa nén (.backup.db) và zip dở.
final _staleBackupTemp = RegExp(
  r'^yomihub_\d{4}-\d{2}-\d{2}_\d{2}_\d{2}_\d{2}\.(?:\d{3}|\d{6})\.backup\.(?:db|partial)$',
);

/// 0.7.4: a backup cut short by the system killing the app leaves its
/// unencrypted JSON behind. Removes such files once they are a day old.
Future<void> sweepStaleBackupTemps(
  String backupDirPath, {
  Duration maxAge = const Duration(days: 1),
}) async {
  if (!p.isAbsolute(backupDirPath) ||
      p.basename(p.normalize(backupDirPath)) != 'autobackup') {
    return;
  }
  try {
    final limit = DateTime.now().subtract(maxAge);
    await for (final e in Directory(backupDirPath).list(followLinks: false)) {
      if (e is! File || !_staleBackupTemp.hasMatch(p.basename(e.path))) continue;
      try {
        if ((await e.lastModified()).isBefore(limit)) await e.delete();
      } catch (_) {}
    }
  } catch (_) {}
}

Directory? automaticBackupDirectory(String location) {
  if (location.trim().isEmpty || !_isUsableBackupLocation(location)) return null;
  final base = p.normalize(location);
  return Directory(p.basename(base) == 'autobackup' ? base : p.join(base, 'autobackup'));
}

Future<Directory?> automaticBackupDirectoryAsync(String location) async {
  if (location.trim().isEmpty || !await _isUsableBackupLocationAsync(location)) {
    return null;
  }
  final base = p.normalize(location);
  return Directory(p.basename(base) == 'autobackup' ? base : p.join(base, 'autobackup'));
}

// Matches the timestamp generated by writeMangayomiBackupZip.
final _automaticBackupName = RegExp(
  r'^yomihub_\d{4}-\d{2}-\d{2}_\d{2}_\d{2}_\d{2}\.(?:\d{3}|\d{6})\.backup$',
);

Future<void> pruneOldBackups(String backupDirPath, {int? maxRetentionCount}) async {
  final limit = maxRetentionCount ?? YomiPrefs.get<int>('backupMaxCount', 0);
  if (limit <= 0 || !p.isAbsolute(backupDirPath) ||
      p.basename(p.normalize(backupDirPath)) != 'autobackup') {
    return;
  }
  final dir = Directory(backupDirPath);
  try {
    if (await FileSystemEntity.type(dir.path, followLinks: false) != FileSystemEntityType.directory) return;
    final files = await dir.list(followLinks: false).where((entry) =>
        entry is File && _automaticBackupName.hasMatch(p.basename(entry.path))).toList();
    files.sort((a, b) => b.path.compareTo(a.path));
    for (final file in files.skip(limit)) {
      final name = p.basename(file.path);
      try {
        await file.delete();
        AppLogger.log('[Sao lưu] Đã xóa bản tự động: $name', always: true);
      } catch (e) {
        AppLogger.log('[Sao lưu] Không xóa được $name: $e', logLevel: LogLevel.error);
      }
    }
  } catch (e) {
    AppLogger.log('[Sao lưu] Không thể liệt kê thư mục tự sao lưu: $e', logLevel: LogLevel.error);
  }
}

Duration? _duration(int? backupFrequency) {
  return switch (backupFrequency) {
    1 => const Duration(hours: 6),
    2 => const Duration(hours: 12),
    3 => const Duration(days: 1),
    4 => const Duration(days: 2),
    5 => const Duration(days: 7),
    _ => null,
  };
}

void _setBackupFrequency(int value) {
  final duration = _duration(value);
  final now = DateTime.now();
  final startDate = duration != null ? now.add(duration) : null;
  settingsRepository.update(
    (s) => s
      ..backupFrequency = value
      ..startDatebackup = startDate?.millisecondsSinceEpoch,
  );
}

/// 0.5.3: true when [location] is a path of the current platform.
/// Windows needs a drive (C:\) or UNC (\\server) path; Android, Linux
/// and macOS need an absolute POSIX path, and Android paths are not usable
/// on desktop systems.
bool _isUsableBackupLocation(String location) {
  if (Platform.isWindows) {
    return RegExp(r'^[a-zA-Z]:[\\/]').hasMatch(location) ||
        location.startsWith(r'\\');
  }
  if (!location.startsWith('/')) return false;
  // 0.5.3 (Note 9): a folder on an SD card that was removed or replaced
  // (/storage/7563-670C gone) is not usable either - fall back to default.
  if (Platform.isAndroid) {
    final vol = RegExp(r'^/storage/([^/]+)').firstMatch(location)?.group(1);
    if (vol != null &&
        vol != 'emulated' &&
        vol != 'self' &&
        !yhSafeDirExists('/storage/$vol')) {
      return false;
    }
  }
  if (!Platform.isAndroid &&
      (location.startsWith('/storage/') || location.startsWith('/sdcard'))) {
    return false;
  }
  return true;
}

Future<bool> _isUsableBackupLocationAsync(String location) async {
  if (Platform.isWindows) {
    return RegExp(r'^[a-zA-Z]:[\\/]').hasMatch(location) ||
        location.startsWith(r'\\');
  }
  if (!location.startsWith('/')) return false;
  if (Platform.isAndroid) {
    final vol = RegExp(r'^/storage/([^/]+)').firstMatch(location)?.group(1);
    if (vol != null &&
        vol != 'emulated' &&
        vol != 'self' &&
        !await yhSafeDirExistsAsync('/storage/$vol')) {
      return false;
    }
  }
  if (!Platform.isAndroid &&
      (location.startsWith('/storage/') || location.startsWith('/sdcard'))) {
    return false;
  }
  return true;
}
