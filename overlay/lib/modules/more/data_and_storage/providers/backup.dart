import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:isolate';
import 'dart:math';

import 'package:archive/archive_io.dart';
import 'package:bot_toast/bot_toast.dart';
import 'package:flutter/material.dart';
import 'package:mangayomi/models/settings.dart';
import 'package:mangayomi/modules/more/data_and_storage/providers/backup_compression.dart';
import 'package:mangayomi/providers/l10n_providers.dart';
import 'package:mangayomi/repositories/category_repository.dart';
import 'package:mangayomi/yomihub/backup/yomi_backup_extras.dart';
import 'package:mangayomi/repositories/chapter_repository.dart';
import 'package:mangayomi/repositories/custom_button_repository.dart';
import 'package:mangayomi/repositories/download_repository.dart';
import 'package:mangayomi/repositories/history_repository.dart';
import 'package:mangayomi/repositories/manga_repository.dart';
import 'package:mangayomi/repositories/settings_repository.dart';
import 'package:mangayomi/repositories/source_preference_repository.dart';
import 'package:mangayomi/repositories/source_repository.dart';
import 'package:mangayomi/repositories/track_repository.dart';
import 'package:mangayomi/repositories/update_repository.dart';
import 'package:mangayomi/services/backup_password_storage.dart';
import 'package:mangayomi/utils/constant.dart';
import 'package:mangayomi/utils/platform_utils.dart';
import 'package:mangayomi/utils/share.dart';
import 'package:mangayomi/utils/log/logger.dart';
import 'package:mangayomi/yomihub/i18n/yomi_tr.dart';
import 'package:mangayomi/yomihub/cloud/cloud_backup_service.dart';
import 'package:mangayomi/yomihub/browser/browser_screen.dart' show BrowserHistory;
import 'package:mangayomi/yomihub/prefs/yomi_prefs.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:share_plus/share_plus.dart';
import 'package:path/path.dart' as p;
import 'package:mangayomi/yomihub/notify/notification_center.dart';
part 'backup.g.dart';

@riverpod
Future<void> doBackUp(
  Ref ref, {
  required List<int> list,
  required String path,
  required BuildContext? context,
}) async {
  final compression = ref.read(backupCompressionLevelProvider);
  final compressionLevel = compression.clamp(0, 9).toInt();
  // 0.5.2: a 23 MB backup takes ~8 s on the Note 9 with the "Tạo" screen
  // unchanged - show that it is working (manual backups only).
  final closeLoading = context != null ? BotToast.showLoading() : null;
  try {
    final String zipPath;
    try {
      zipPath = await writeMangayomiBackupZip(
        list: list,
        directory: path,
        compressionLevel: compressionLevel,
      );
    } finally {
      closeLoading?.call();
    }
    // 0.5.2: every backup is written to the app log (Feature Check 34).
    final zipBytes = await File(zipPath).length();
    AppLogger.log(
      '[Sao lưu] Đã tạo bản sao lưu ${p.basename(zipPath)} '
      '(${(zipBytes / 1048576).toStringAsFixed(1)} MB) trong ${p.dirname(zipPath)}',
      logLevel: LogLevel.info, always: true,
    );
    // YomiHub: push the new backup to every connected cloud target.
    // 0.7.3: giữ đúng lựa chọn của người dùng – mục 8 (dữ liệu nhạy cảm) đã
    // được người dùng chọn thì bản trên mây cũng có (đám mây là tài khoản riêng
    // của họ); bản vá Antigravity B/01 tự bỏ mục 8 khi tải lên đã bị Claude bỏ.
    unawaited(CloudBackupService.instance.uploadInBackground(zipPath));
    if (context != null && context.mounted) {
      Navigator.pop(context);
      yhShowNotification(
        animationDuration: const Duration(milliseconds: 200),
        animationReverseDuration: const Duration(milliseconds: 200),
        duration: const Duration(seconds: 5),
        backButtonBehavior: BackButtonBehavior.none,
        leading: (_) =>
            Image.asset(appIconAssets[Random().nextInt(2)], height: 25),
        title: (_) => Text(
          tr("Đã tạo bản sao lưu!"),
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),
        // The button used to be hidden on Linux, where share_plus throws on a
        // file. shareOrCopy answers there with the backup's path on the
        // clipboard, which is the thing a Linux user wanted from it anyway.
        trailing: (_) => UnconstrainedBox(
          alignment: Alignment.topLeft,
          child: ElevatedButton(
            onPressed: () {
              final RenderBox? box = context.findRenderObject() as RenderBox?;
              shareOrCopy(
                ShareParams(
                  files: [XFile(zipPath)],
                  subject: p.basename(zipPath),
                  title: tr("Chia sẻ tệp sao lưu YomiHub"),
                  sharePositionOrigin: box == null
                      ? null
                      : box.localToGlobal(Offset.zero) & box.size,
                ),
              );
            },
            child: Text(context.l10n.share),
          ),
        ),
        enableSlideOff: true,
        onlyOne: true,
        crossPage: true,
      );
    }
  } catch (e, stack) {
    AppLogger.log('[Sao lưu] Tạo bản sao lưu thất bại ($path): $e\n$stack', logLevel: LogLevel.error);
    if (context == null) rethrow;
    if (context.mounted) {
      yhShowNotification(
        animationDuration: const Duration(milliseconds: 200),
        animationReverseDuration: const Duration(milliseconds: 200),
        duration: const Duration(seconds: 7),
        backButtonBehavior: BackButtonBehavior.none,
        leading: (_) => const Icon(Icons.error, color: Colors.red),
        title: (_) => Text(
          tr("Tạo bản sao lưu thất bại: {e}", {'e': e}),
          style: const TextStyle(
            fontWeight: FontWeight.bold,
            color: Colors.red,
          ),
          maxLines: 3,
          overflow: TextOverflow.ellipsis,
        ),
        enableSlideOff: true,
        onlyOne: true,
        crossPage: true,
      );
    }
  }
}

Future<String> writeMangayomiBackupZip({
  required List<int> list,
  required String directory,
  int compressionLevel = 6,
  bool encrypt = true,
}) async {
  Map<String, dynamic> datas = {};
  datas.addAll({"version": "2"});
  // 0.7.2 (L1): every table read in auto/manual backup uses async Isar
  // queries and frame-budgeted JSON batching so a 5-minute auto-backup
  // timer firing during /animePlayerView playback never stalls the UI isolate.
  if (list.contains(0)) {
    final mangas = await mangaRepository.getFavoritesNonLocalArchiveAsync();
    datas.addAll({"manga": await _toJsonInBatches(mangas, (e) => e.toJson())});
  }
  if (list.contains(1)) {
    final cats = await categoryRepository.getAllAsync();
    datas.addAll({"categories": await _toJsonInBatches(cats, (e) => e.toJson())});
  }
  if (list.contains(2)) {
    final chapters = await chapterRepository.getAllAsync();
    datas.addAll({"chapters": await _toJsonInBatches(chapters, (e) => e.toJson())});
    final downloads = await downloadRepository.getAllAsync();
    final res_ = await _toJsonInBatches(downloads, (e) => e.toJson());
    datas.addAll({"downloads": res_});
  }
  if (list.contains(3)) {
    final tracks = await trackRepository.getAllAsync();
    datas.addAll({"tracks": await _toJsonInBatches(tracks, (e) => e.toJson())});
  }
  if (list.contains(4)) {
    final history = await historyRepository.getAllAsync();
    final res = await _toJsonInBatches(history, (e) => e.toJson());
    datas.addAll({"history": res});
    // YomiHub: in-app browser history respects its own toggle.
    if (YomiPrefs.get<bool>('backupBrowserHistory', true)) {
      datas.addAll({"yomihub_browser_history": await BrowserHistory.all()});
    }
  }
  if (list.contains(5)) {
    final updates = await updateRepository.getAllAsync();
    final res = await _toJsonInBatches(updates, (e) => e.toJson());
    datas.addAll({"updates": res});
  }
  if (list.contains(6)) {
    final settings = await settingsRepository.getAllAsync();
    final includeSensitive = list.contains(8);
    datas.addAll({
      "settings": settings.map((e) {
        final j = e.toJson();
        if (!includeSensitive) j['cookiesList'] = [];
        YomiBackupExtras.stripReposFromSettings(j);
        return j;
      }).toList(),
    });
  } else {
    final setting = Settings()..themeIsDark = isTv;
    datas.addAll({
      "settings": [setting.toJson()],
    });
  }
  if (list.contains(7)) {
    final prefs = await sourcePreferenceRepository.getAllAsync();
    datas.addAll({
      "extensions_preferences": await _toJsonInBatches(prefs, (e) => e.toJson()),
    });
  }
  if (list.contains(8)) {
    final trackPrefs = await trackRepository.getAllPreferencesWithSyncId();
    datas.addAll({
      "trackPreferences": trackPrefs.map((e) => e.toJson()).toList(),
    });
  }
  if (list.contains(9)) {
    final sources = await sourceRepository.getAllAsync();
    datas.addAll({
      "extensions": await _toJsonInBatches(sources, (e) => e.toJson()),
    });
  }
  if (list.contains(10)) {
    final buttons = await customButtonRepository.getAllAsync();
    datas.addAll({
      "customButtons": buttons.map((e) => e.toJson()).toList(),
    });
  }
  // YomiHub: Extensions Repo lists, installed extensions with their settings
  // and YomiHub's own settings always travel with the backup.
  datas.addAll({
    "yomihub": await YomiBackupExtras.collect(
      hasExtensions: list.contains(9),
      hasExtensionPrefs: list.contains(7),
      includeSensitive: list.contains(8),
    ),
  });
  String? encryptionPassword;
  if (encrypt &&
      (settingsRepository.currentOrNull?.backupEncryptionEnabled ?? false)) {
    encryptionPassword = await BackupPasswordStorage.get();
    if (encryptionPassword == null) {
      throw Exception(
        'Backup encryption is enabled but no password is set. '
        'Re-enter it in Data and Storage settings.',
      );
    }
    datas.addAll({"backupEncryptionPassword": encryptionPassword});
  }
  final regExp = RegExp(r'[^a-zA-Z0-9 .()\-\s]');
  final name =
      'yomihub_${DateTime.now().toString().replaceAll(regExp, '_').replaceAll(' ', '_')}';
  final backupFilePath = p.join(directory, "$name.backup.db");
  final zipPath = p.join(directory, "$name.backup");
  // 0.5.2/0.7.3: write the backup JSON in frame-budgeted chunks before
  // entering Isolate.run so Dart does not deep-copy a ~40 MB object graph on
  // the UI isolate when spawning the compression worker.
  final pw = encryptionPassword;
  final level = compressionLevel;
  try {
    await _writeBackupJsonInBatches(File(backupFilePath), datas);
    await Isolate.run(() async {
      final file = File(backupFilePath);
      final zipEncoder = ZipFileEncoder(password: pw);
      final pending = File('$zipPath.partial');
      zipEncoder.create(pending.path, level: level);
      await zipEncoder.addFile(file);
      await zipEncoder.close();
      await pending.rename(zipPath);
      await file.delete();
    });
  } catch (_) {
    // 0.7.4: hết chỗ trống hay lỗi nén để lại JSON chưa mã hoá trong thư mục
    // sao lưu – dọn cả hai tệp tạm rồi mới báo lỗi.
    for (final leftover in [backupFilePath, '$zipPath.partial']) {
      final f = File(leftover);
      try {
        if (await f.exists()) await f.delete();
      } catch (_) {
        // Windows không cho xoá khi bộ nén còn giữ tệp: làm rỗng nội dung,
        // sweepStaleBackupTemps xoá tệp rỗng ở lần tự sao lưu sau.
        try {
          await f.writeAsBytes(const [], flush: true);
        } catch (_) {}
      }
    }
    rethrow;
  }
  return zipPath;
}

Future<void> _writeBackupJsonInBatches(
  File file,
  Map<String, dynamic> datas,
) async {
  final sink = file.openWrite();
  final sw = Stopwatch()..start();
  try {
    sink.write('{');
    var firstKey = true;
    for (final entry in datas.entries) {
      if (!firstKey) sink.write(',');
      firstKey = false;
      sink.write(jsonEncode(entry.key));
      sink.write(':');
      final val = entry.value;
      if (val is List) {
        sink.write('[');
        for (var i = 0; i < val.length; i++) {
          if (i > 0) sink.write(',');
          sink.write(jsonEncode(val[i]));
          if ((i + 1) % 200 == 0 || sw.elapsedMilliseconds >= 8) {
            await Future<void>.delayed(Duration.zero);
            sw.reset();
          }
        }
        sink.write(']');
      } else {
        sink.write(jsonEncode(val));
      }
      if (sw.elapsedMilliseconds >= 8) {
        await Future<void>.delayed(Duration.zero);
        sw.reset();
      }
    }
    sink.write('}');
    await sink.flush();
  } finally {
    await sink.close();
  }
}

/// Converts [items] to JSON maps in small batches bounded by an 8 ms frame
/// budget, yielding to the event loop so player/UI frames keep running.
Future<List<Map<String, dynamic>>> _toJsonInBatches<T>(
  List<T> items,
  Map<String, dynamic> Function(T) toJson, {
  int batchSize = 200,
}) async {
  final out = <Map<String, dynamic>>[];
  final sw = Stopwatch()..start();
  for (var i = 0; i < items.length; i++) {
    out.add(toJson(items[i]));
    if ((i + 1) % batchSize == 0 || sw.elapsedMilliseconds >= 8) {
      await Future<void>.delayed(Duration.zero);
      sw.reset();
    }
  }
  return out;
}
