import 'package:mangayomi/modules/widgets/yh_radio_group.dart';
import 'package:mangayomi/yomihub/prefs/yomi_prefs.dart';
import 'package:mangayomi/yomihub/library/download_index.dart';
import 'package:mangayomi/yomihub/i18n/yomi_tr.dart';
import 'package:mangayomi/yomihub/backup/backup_dir_probe.dart';
import 'package:mangayomi/yomihub/backup/foreign_path.dart';
import 'dart:async';
import 'dart:io';

import 'package:archive/archive.dart';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:mangayomi/modules/more/data_and_storage/providers/auto_backup.dart';
import 'package:mangayomi/modules/more/data_and_storage/providers/backup_compression.dart';
import 'package:mangayomi/modules/more/data_and_storage/providers/backup_encryption.dart';
import 'package:mangayomi/modules/more/data_and_storage/providers/storage_usage.dart';
import 'package:mangayomi/modules/more/data_and_storage/widgets/backup_encryption_password_dialog.dart';
import 'package:mangayomi/modules/more/data_and_storage/widgets/rollback_last_change_tile.dart';
import 'package:mangayomi/modules/more/data_and_storage/widgets/source_management_tiles.dart';
import 'package:mangayomi/modules/more/data_and_storage/widgets/unified_restore.dart';
import 'package:mangayomi/modules/more/settings/downloads/providers/downloads_state_provider.dart';
import 'package:mangayomi/providers/l10n_providers.dart';
import 'package:mangayomi/services/backup_password_storage.dart';
import 'package:mangayomi/utils/extensions/build_context_extensions.dart';
import 'package:mangayomi/modules/widgets/tv_escapable_slider.dart';
import 'package:mangayomi/utils/platform_utils.dart';
import 'package:super_sliver_list/super_sliver_list.dart';
import 'package:mangayomi/yomihub/cloud/cloud_backup_service.dart';
import 'package:mangayomi/yomihub/cloud/google_logo.dart';
import 'package:mangayomi/yomihub/notify/notification_center.dart';

class DataAndStorage extends ConsumerWidget {
  /// 0.5.3 (sheet "YomiHub Update" mục 4): true = the "Sao Lưu & Đồng Bộ"
  /// screen (create / restore, frequency, compression, location, encryption,
  /// cloud backup, sync, Booru App backup) – opened from Settings and More.
  /// false = "Dữ liệu và bộ nhớ" without the backup settings.
  final bool backupSync;
  const DataAndStorage({super.key, this.backupSync = false});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final backupFrequency = ref.watch(backupFrequencyStateProvider);
    final autoBackupLocation = ref.watch(autoBackupLocationStateProvider);
    // 0.7.6: /backupSync never renders download location or cache settings -
    // avoid triggering unnecessary provider reads/async directory lookups.
    final downloadLocationState =
        backupSync ? const ('', '') : ref.watch(downloadLocationStateProvider);
    // 0.6.5: /backupSync never shows the cache size - watching it there
    // started a full scan of the image/chapter cache on every open.
    final totalChapterCacheSize =
        backupSync ? '' : ref.watch(totalChapterCacheSizeStateProvider);
    final clearChapterCacheOnAppLaunch = backupSync
        ? false
        : ref.watch(clearChapterCacheOnAppLaunchStateProvider);
    final l10n = l10nLocalizations(context)!;
    final compression = ref.watch(backupCompressionLevelProvider);
    final backupEncryptionEnabled = ref.watch(backupEncryptionEnabledProvider);
    final missingLocation = !backupSync &&
        downloadLocationState.$2.isNotEmpty &&
        !yhSafeDirExists(downloadLocationState.$2);
    final movedLocation = missingLocation ? yhMovedDrive(downloadLocationState.$2) : null;
    return Scaffold(
      appBar: AppBar(
        title: Text(backupSync ? tr('Sao Lưu & Đồng Bộ') : l10n.data_and_storage),
      ),
      body: backupSync
          ? _buildBackupSyncList(
              context,
              ref,
              backupFrequency: backupFrequency,
              autoBackupLocation: autoBackupLocation,
              compression: compression,
              backupEncryptionEnabled: backupEncryptionEnabled,
            )
          : SingleChildScrollView(
              child: Column(
                children: [
            if (!backupSync) ...[
            // YomiHub 0.1.8: download index (on by default, only the user
            // can turn it off)
            ValueListenableBuilder<int>(
              valueListenable: YomiPrefs.changes,
              builder: (context, _, child) => Column(
                children: [
                  SwitchListTile(
                    secondary: const Icon(Icons.manage_search),
                    title: Text(tr('Lập chỉ mục tải xuống')),
                    subtitle: Text(tr('Đối chiếu thư mục tải xuống với thư viện khi mở ứng dụng (6 giờ/lần) và quét các thư mục cục bộ: chương/tập có sẵn trên máy hiện là đã tải, tệp bị xoá ngoài ứng dụng được gỡ khỏi danh sách tải xuống.')),
                    value: YomiPrefs.downloadIndexing,
                    onChanged: (value) => YomiPrefs.set('downloadIndexing', value),
                  ),
                  ValueListenableBuilder<bool>(
                    valueListenable: YomiDownloadIndex.running,
                    builder: (context, running, _) => ListTile(
                    leading: const Icon(Icons.refresh),
                    trailing: running
                        ? const SizedBox.square(
                            dimension: 20,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          )
                        : null,
                    title: Text(tr('Lập chỉ mục ngay')),
                    subtitle: Text(
                      YomiDownloadIndex.lastRun == 0
                          ? tr('Chưa lập chỉ mục')
                          : tr('Lần cuối: {t} • {n} mục trên máy', {
                              't': DateTime.fromMillisecondsSinceEpoch(YomiDownloadIndex.lastRun).toString().substring(0, 16),
                              'n': YomiDownloadIndex.lastFiles,
                            }),
                    ),
                    onTap: () async {
                      yhToastText(text: tr('Đang lập chỉ mục tải xuống…'));
                      final r = await YomiDownloadIndex.run();
                      yhToastText(
                        text: r == null
                            ? tr('Không lập chỉ mục được (xem Nhật ký ứng dụng)')
                            : r.files == 0 && missingLocation
                            ? '${downloadLocationState.$2}\n${tr('Thư mục này không còn tồn tại (thẻ nhớ đã tháo hoặc đổi?) – chọn lại vị trí tải xuống.')}'
                            : r.preserved && YomiDownloadIndex.lastFiles > 0
                            ? tr('Không đọc được thư mục tải xuống – giữ nguyên {n} mục đã lưu', {'n': YomiDownloadIndex.lastFiles})
                            : r.files == 0
                            ? tr('Chưa thấy mục tải xuống nào trong {p0}', {'p0': r.folder})
                            : tr('Xong: {n} mục trên máy, thêm {a}, gỡ {r} ({s} giây)', {
                                'n': r.files,
                                'a': r.added,
                                'r': r.removed,
                                's': (r.took.inMilliseconds / 1000).toStringAsFixed(1),
                              }),
                      );
                    },
                  ),
                  ),
                ],
              ),
            ),
            ListTile(
              onTap: () {
                showDialog(
                  context: context,
                  builder: (context) {
                    return AlertDialog(
                      title: Text(l10n.download_location),
                      content: SizedBox(
                        width: context.width(0.8),
                        child: YhRadioGroup(
                          groupValue: downloadLocationState.$2.isEmpty
                              ? downloadLocationState.$1
                              : downloadLocationState.$2,
                          onChanged: (value) async {
                            if (value == downloadLocationState.$1) {
                              ref
                                  .read(downloadLocationStateProvider.notifier)
                                  .set("");
                              Navigator.pop(context);
                            } else {
                              String? result =
                                  await FilePicker.getDirectoryPath(
                                    linuxOptions: const LinuxOptions(
                                      lockParentWindow: true,
                                    ),
                                  );

                              if (result != null) {
                                ref
                                    .read(
                                      downloadLocationStateProvider.notifier,
                                    )
                                    .set(result);
                              } else {}
                              if (!context.mounted) return;
                              Navigator.pop(context);
                            }
                          },
                          child: SuperListView(
                            shrinkWrap: true,
                            children: [
                              RadioListTile(
                                dense: true,
                                contentPadding: const EdgeInsets.all(0),
                                value: downloadLocationState.$1,
                                title: Text(downloadLocationState.$1),
                              ),
                              RadioListTile(
                                dense: true,
                                contentPadding: const EdgeInsets.all(0),
                                value: downloadLocationState.$2,
                                title: Text(l10n.custom_location),
                              ),
                            ],
                          ),
                        ),
                      ),
                      actions: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.end,
                          children: [
                            TextButton(
                              onPressed: () async {
                                Navigator.pop(context);
                              },
                              child: Text(
                                l10n.cancel,
                                style: TextStyle(color: context.primaryColor),
                              ),
                            ),
                          ],
                        ),
                      ],
                    );
                  },
                );
              },
              title: Text(l10n.download_location),
              subtitle: Builder(
                builder: (context) {
                  final loc = downloadLocationState.$2.isEmpty
                      ? downloadLocationState.$1
                      : downloadLocationState.$2;
                  // 0.5.2: a custom folder on a removed/replaced SD card
                  // (Note 9: /storage/7563-670C gone, card now 0000-0000)
                  // silently broke downloads - say so under the path.
                  return Text(
                    missingLocation
                        ? '$loc\n${tr('Thư mục này không còn tồn tại (thẻ nhớ đã tháo hoặc đổi?) – chọn lại vị trí tải xuống.')}'
                        : loc,
                    style: TextStyle(
                      fontSize: 11,
                      color: missingLocation ? Colors.red : context.secondaryColor,
                    ),
                  );
                },
              ),
            ),
            // 0.7.5: the same folder is there under another drive letter.
            if (movedLocation != null)
              Align(
                alignment: AlignmentDirectional.centerStart,
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 12),
                  child: OutlinedButton.icon(
                    icon: const Icon(Icons.drive_file_move_outline),
                    label: Text(movedLocation),
                    onPressed: () => ref
                        .read(downloadLocationStateProvider.notifier)
                        .set(movedLocation),
                  ),
                ),
              ),
            // 0.5.2: icon and note on one line (the icon alone looked like a
            // row whose title was missing, e.g. on a DeX/tablet screen).
            ListTile(
              dense: true,
              leading: Icon(
                Icons.info_outline_rounded,
                color: context.secondaryColor,
              ),
              title: Text(
                l10n.download_location_info,
                style: TextStyle(fontSize: 11, color: context.secondaryColor),
              ),
            ),
            // 0.5.3: library tools stay here; backup settings moved
            const MissingSourceCheckTile(),
            const DeleteSourceTile(),
            // 0.5.7 (Feature Check 38): the three merge tools moved into
            // "Hợp Nhất Tiện Ích"; one shortcut stays here
            ListTile(
              leading: const Icon(Icons.hub_rounded),
              title: Text(tr('Hợp Nhất Tiện Ích')),
              subtitle: Text(tr('Hợp nhất bộ trùng, tự chọn bộ, hợp nhất tiện ích theo lựa chọn')),
              trailing: const Icon(Icons.chevron_right),
              onTap: () => context.push('/mergeExtensions'),
            ),
            ListTile(
              leading: const Icon(Icons.settings_backup_restore),
              title: Text(tr('Sao Lưu & Đồng Bộ')),
              subtitle: Text(tr('Tạo / khôi phục sao lưu, tần suất, mức nén, vị trí, sao lưu đám mây, đồng bộ, Booru App')),
              trailing: const Icon(Icons.chevron_right),
              onTap: () => context.push('/backupSync'),
            ),
            ],
            if (!backupSync) ...[
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 20),
              child: Row(
                children: [
                  Text(
                    l10n.storage,
                    style: TextStyle(fontSize: 13, color: context.primaryColor),
                  ),
                ],
              ),
            ),
            ListTile(
              title: Text(l10n.clear_chapter_and_episode_cache),
              onTap: () => ref
                  .read(totalChapterCacheSizeStateProvider.notifier)
                  .clearCache(),
              subtitle: Text(
                totalChapterCacheSize,
                style: TextStyle(fontSize: 11, color: context.secondaryColor),
              ),
            ),
            SwitchListTile(
              value: clearChapterCacheOnAppLaunch,
              title: Text(
                context.l10n.clear_chapter_or_episode_cache_on_app_launch,
              ),
              onChanged: (value) {
                ref
                    .read(clearChapterCacheOnAppLaunchStateProvider.notifier)
                    .set(value);
              },
            ),
            ],
          ],
        ),
      ),
    );
  }
  Widget _buildBackupSyncList(
    BuildContext context,
    WidgetRef ref, {
    required int backupFrequency,
    required (String, String) autoBackupLocation,
    required int compression,
    required bool backupEncryptionEnabled,
  }) {
    final l10n = l10nLocalizations(context)!;
    final items = <WidgetBuilder>[
      (context) =>
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 20),
              child: Row(
                children: [
                  Text(
                    l10n.backup_and_restore,
                    style: TextStyle(fontSize: 13, color: context.primaryColor),
                  ),
                ],
              ),
            ),
      (context) =>
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 15),
              child: Row(
                children: [
                  Expanded(
                    child: SegmentedButton(
                      emptySelectionAllowed: true,
                      showSelectedIcon: false,
                      style: TextButton.styleFrom(
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(50),
                        ),
                      ),
                      segments: [
                        ButtonSegment(
                          value: 'create',
                          label: Padding(
                            padding: const EdgeInsets.all(12),
                            child: Text(l10n.create_backup),
                          ),
                        ),
                        ButtonSegment(
                          value: 'restore',
                          label: Padding(
                            padding: const EdgeInsets.all(12),
                            child: Text(l10n.restore_backup),
                          ),
                        ),
                      ],
                      selected: {},
                      onSelectionChanged: (newSelection) {
                        if (newSelection.contains('create')) {
                          context.push('/createBackup');
                        } else if (newSelection.contains('restore')) {
                          performRestore(context, ref);
                        }
                      },
                    ),
                  ),
                ],
              ),
            ),
      (context) =>
            const RollbackLastChangeTile(),
      (context) =>
            ListTile(
              onTap: () {
                showDialog(
                  context: context,
                  builder: (context) {
                    final list = _getBackupFrequencyList(context);
                    return AlertDialog(
                      title: Text(l10n.backup_frequency),
                      content: SizedBox(
                        width: context.width(0.8),
                        child: YhRadioGroup(
                          groupValue: backupFrequency,
                          onChanged: (value) {
                            ref
                                .read(backupFrequencyStateProvider.notifier)
                                .set(value!);
                            Navigator.pop(context);
                          },
                          child: SuperListView.builder(
                            shrinkWrap: true,
                            itemCount: list.length,
                            itemBuilder: (context, index) {
                              return RadioListTile(
                                dense: true,
                                contentPadding: const EdgeInsets.all(0),
                                value: index,
                                title: Row(children: [Text(list[index])]),
                              );
                            },
                          ),
                        ),
                      ),
                      actions: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.end,
                          children: [
                            TextButton(
                              onPressed: () async {
                                Navigator.pop(context);
                              },
                              child: Text(
                                l10n.cancel,
                                style: TextStyle(color: context.primaryColor),
                              ),
                            ),
                          ],
                        ),
                      ],
                    );
                  },
                );
              },
              title: Text(l10n.backup_frequency),
              subtitle: Text(
                _getBackupFrequencyList(context)[backupFrequency],
                style: TextStyle(fontSize: 11, color: context.secondaryColor),
              ),
            ),
      (context) =>
            ValueListenableBuilder<int>(
              valueListenable: YomiPrefs.changes,
              builder: (context, _, _) {
                final maxCount = YomiPrefs.get<int>('backupMaxCount', 0);
                return ListTile(
                  title: Text(tr('Số lượng bản sao lưu')),
                  subtitle: Text(
                    maxCount <= 0
                        ? tr('Không giới hạn')
                        : tr('{p0} bản gần nhất (tự động dọn dẹp các bản cũ hơn)', {'p0': '$maxCount'}),
                    style: TextStyle(fontSize: 11, color: context.secondaryColor),
                  ),
                  onTap: () {
                    showDialog(
                      context: context,
                      builder: (context) {
                        const options = [1, 2, 3, 5, 10, 20, 0];
                        return AlertDialog(
                          title: Text(tr('Số lượng bản sao lưu')),
                          content: SizedBox(
                            width: context.width(0.8),
                            child: YhRadioGroup<int>(
                              groupValue: maxCount,
                              onChanged: (value) async {
                                if (value != null) {
                                  final locations = ref.read(autoBackupLocationStateProvider);
                                  final dir = await automaticBackupDirectoryAsync(
                                    locations.$2.isEmpty ? locations.$1 : locations.$2,
                                  );
                                  await YomiPrefs.set('backupMaxCount', value);
                                  if (dir != null) await pruneOldBackups(dir.path, maxRetentionCount: value);
                                  unawaited(CloudBackupService.instance.pruneAllConnected());
                                }
                                if (context.mounted) Navigator.pop(context);
                              },
                              child: SuperListView.builder(
                                shrinkWrap: true,
                                itemCount: options.length,
                                itemBuilder: (context, index) {
                                  final val = options[index];
                                  final label = val <= 0
                                      ? tr('Không giới hạn')
                                      : tr('{p0} bản gần nhất', {'p0': '$val'});
                                  return RadioListTile<int>(
                                    dense: true,
                                    contentPadding: const EdgeInsets.all(0),
                                    value: val,
                                    title: Text(label),
                                  );
                                },
                              ),
                            ),
                          ),
                          actions: [
                            TextButton(
                              onPressed: () => Navigator.pop(context),
                              child: Text(l10n.cancel, style: TextStyle(color: context.primaryColor)),
                            ),
                          ],
                        );
                      },
                    );
                  },
                );
              },
            ),
      (context) =>
            SwitchListTile(
              title: Text(l10n.encrypt_backups),
              subtitle: Text(
                l10n.encrypt_backups_info,
                style: TextStyle(fontSize: 11),
              ),
              value: backupEncryptionEnabled,
              onChanged: (value) async {
                if (!value) {
                  await ref
                      .read(backupEncryptionEnabledProvider.notifier)
                      .set(false);
                  await BackupPasswordStorage.clear();
                  return;
                }
                final saved = await showBackupEncryptionPasswordDialog(context);
                if (saved == true) {
                  await ref
                      .read(backupEncryptionEnabledProvider.notifier)
                      .set(true);
                }
              },
            ),
      (context) =>
            ListTile(
              title: Text(l10n.compression_level),
              subtitle: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    l10n.compression_info(DeflateLevel.defaultCompression),
                    style: TextStyle(
                      fontSize: 11,
                      color: context.secondaryColor,
                    ),
                  ),
                  TvEscapableSlider(
                    enabled: isTv,
                    onDecrease: () => ref
                        .read(backupCompressionLevelProvider.notifier)
                        .set((compression - 1).clamp(0, 9)),
                    onIncrease: () => ref
                        .read(backupCompressionLevelProvider.notifier)
                        .set((compression + 1).clamp(0, 9)),
                    child: Slider(
                      min: 0,
                      max: 9,
                      divisions: 9,
                      value: compression.toDouble(),
                      label: compression.toString(),
                      onChanged: (value) {
                        ref
                            .read(backupCompressionLevelProvider.notifier)
                            .update(value.round());
                      },
                      onChangeEnd: (value) {
                        ref
                            .read(backupCompressionLevelProvider.notifier)
                            .set(value.round());
                      },
                    ),
                  ),
                ],
              ),
            ),
            if (!Platform.isIOS)
        (context) =>
              ListTile(
                onTap: () async {
                  String? result = await FilePicker.getDirectoryPath(
                    linuxOptions: const LinuxOptions(lockParentWindow: true),
                  );

                  if (result != null) {
                    YhAsyncDirStatusCache.shared.invalidate(result);
                    if (autoBackupLocation.$2.isNotEmpty) {
                      YhAsyncDirStatusCache.shared.invalidate(autoBackupLocation.$2);
                    }
                    ref
                        .read(autoBackupLocationStateProvider.notifier)
                        .set(result);
                  }
                },
                title: Text(l10n.backup_location),
                // 0.5.3 (Note 9 test): the backup folder on the removed SD
                // card was shown as if it still worked; auto-backup now falls
                // back to the default folder and the path is shown in red.
                subtitle: _BackupLocationSubtitle(
                  defaultPath: autoBackupLocation.$1,
                  customPath: autoBackupLocation.$2,
                ),
              ),
      (context) =>
            ListTile(
              title: Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: Row(
                  children: [
                    Icon(
                      Icons.info_outline_rounded,
                      color: context.secondaryColor,
                    ),
                  ],
                ),
              ),
              subtitle: Text(
                l10n.backup_and_restore_warning_info,
                style: TextStyle(fontSize: 11, color: context.secondaryColor),
              ),
            ),
      (context) =>
            ListTile(
              leading: const GoogleLogo(size: 24),
              title: Text(tr('Sao Lưu Lên Google Drive')),
              subtitle: Text(tr('Đăng nhập bằng tài khoản Google rồi sao lưu, khôi phục qua Google Drive')),
              onTap: () => context.push('/cloudBackup'),
            ),
      (context) =>
            ListTile(
              leading: const Icon(Icons.cloud_upload_outlined),
              title: Text(tr('Sao lưu đám mây')),
              subtitle: Text(
                tr('Google Drive, OneDrive, Dropbox, TeraBox, WebDAV, Rclone, MediaFire, Telegram, gửi sang ứng dụng khác'),
              ),
              onTap: () => context.push('/cloudBackup'),
            ),
      (context) =>
            ListTile(
              leading: const Icon(Icons.cloud_sync_outlined),
              title: Text(l10n.syncing),
              subtitle: Text(tr('Đồng bộ thư viện, tiến độ đọc/xem giữa các thiết bị qua máy chủ đồng bộ')),
              onTap: () => context.push('/sync'),
            ),
            if (!(isTv || kIsTvBuild))
        (context) =>
              ValueListenableBuilder<int>(
                valueListenable: YomiPrefs.changes,
                builder: (context, _, _) => SwitchListTile(
                  secondary: const Icon(Icons.photo_library_outlined),
                  title: Text(tr('Sao lưu dữ liệu Booru App')),
                  subtitle: Text(tr('Yêu thích, lịch sử tìm kiếm, trang và cài đặt Booru App đi kèm bản sao lưu và sao lưu đám mây')),
                  value: YomiPrefs.get<bool>('backupBooru', true),
                  onChanged: (v) => YomiPrefs.set('backupBooru', v),
                ),
              ),
            if (!(isTv || kIsTvBuild))
        (context) =>
              ValueListenableBuilder<int>(
                valueListenable: YomiPrefs.changes,
                builder: (context, _, _) => SwitchListTile(
                  secondary: const Icon(Icons.shelves),
                  title: Text(tr('Sao lưu dữ liệu Tủ Sách Cá Nhân')),
                  subtitle: Text(tr('Bộ truyện, tập đã mua, bản Limited, danh sách cần mua và lịch sử quét đi kèm bản sao lưu và sao lưu đám mây')),
                  value: YomiPrefs.get<bool>('backupBookshelf', true),
                  onChanged: (v) => YomiPrefs.set('backupBookshelf', v),
                ),
              ),
      (context) =>
            ValueListenableBuilder<int>(
              valueListenable: YomiPrefs.changes,
              builder: (context, _, _) => SwitchListTile(
                secondary: const Icon(Icons.backup_outlined),
                title: Text(tr('Nút Sao Lưu trong Thư Viện')),
                subtitle: Text(tr('Bấm một lần để sao lưu theo các mục đã chọn ở đây, lưu vào thư mục tự sao lưu và tải lên các dịch vụ đám mây đang bật tự động')),
                value: YomiPrefs.get<bool>('libraryBackupButton', true),
                onChanged: (v) => YomiPrefs.set('libraryBackupButton', v),
              ),
            ),
      (context) =>
            ValueListenableBuilder<int>(
              valueListenable: YomiPrefs.changes,
              builder: (context, _, _) => SwitchListTile(
                secondary: const Icon(Icons.help_outline),
                title: Text(tr('Hỏi trước khi sao lưu bằng nút Sao Lưu')),
                value: YomiPrefs.get<bool>('libraryBackupConfirm', false),
                onChanged: YomiPrefs.get<bool>('libraryBackupButton', true)
                    ? (v) => YomiPrefs.set('libraryBackupConfirm', v)
                    : null,
              ),
            ),
      (context) =>
            ValueListenableBuilder<int>(
              valueListenable: YomiPrefs.changes,
              builder: (context, _, _) => SwitchListTile(
                secondary: const Icon(Icons.source_outlined),
                title: Text(tr('Sao lưu kho tiện ích')),
                value: YomiPrefs.get<bool>('backupExtensionRepos', true),
                onChanged: (v) => YomiPrefs.set('backupExtensionRepos', v),
              ),
            ),
      (context) =>
            ValueListenableBuilder<int>(
              valueListenable: YomiPrefs.changes,
              builder: (context, _, _) => SwitchListTile(
                secondary: const Icon(Icons.merge_outlined),
                title: Text(tr('Sao lưu nhóm tiện ích đã hợp nhất')),
                value: YomiPrefs.get<bool>('backupMergeGroups', true),
                onChanged: (v) => YomiPrefs.set('backupMergeGroups', v),
              ),
            ),
      (context) =>
            ValueListenableBuilder<int>(
              valueListenable: YomiPrefs.changes,
              builder: (context, _, _) => SwitchListTile(
                secondary: const Icon(Icons.travel_explore),
                title: Text(tr('Sao lưu lịch sử trình duyệt')),
                subtitle: Text(tr('Các trang đã mở trong trình duyệt của YomiHub đi kèm bản sao lưu và sao lưu đám mây')),
                value: YomiPrefs.get<bool>('backupBrowserHistory', true),
                onChanged: (v) => YomiPrefs.set('backupBrowserHistory', v),
              ),
            ),
      (context) =>
            ValueListenableBuilder<int>(
              valueListenable: YomiPrefs.changes,
              builder: (context, _, _) => SwitchListTile(
                secondary: const Icon(Icons.vpn_lock_outlined),
                title: Text(tr('Sao lưu cài đặt VPN')),
                subtitle: Text(tr('Chế độ VPN, cầu nối Tor, DNS, danh sách trang đi qua VPN (không gồm mật khẩu proxy và tài khoản WARP)')),
                value: YomiPrefs.get<bool>('backupVpn', true),
                onChanged: (v) => YomiPrefs.set('backupVpn', v),
              ),
            ),
    ];
    return ListView.builder(
      padding: EdgeInsets.zero,
      itemCount: items.length,
      itemBuilder: (context, index) => items[index](context),
    );
  }
}

class _BackupLocationSubtitle extends StatefulWidget {
  const _BackupLocationSubtitle({
    required this.defaultPath,
    required this.customPath,
  });

  final String defaultPath;
  final String customPath;

  @override
  State<_BackupLocationSubtitle> createState() =>
      _BackupLocationSubtitleState();
}

class _BackupLocationSubtitleState extends State<_BackupLocationSubtitle> {
  bool _missing = false;

  @override
  void initState() {
    super.initState();
    _syncOrProbe();
  }

  @override
  void didUpdateWidget(covariant _BackupLocationSubtitle oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.customPath != widget.customPath ||
        YhAsyncDirStatusCache.shared.cached(widget.customPath) == null) {
      _syncOrProbe();
    }
  }

  void _syncOrProbe() {
    final custom = widget.customPath;
    final foreign = isForeignPlatformPath(custom, windows: Platform.isWindows);
    if (custom.isEmpty || foreign) {
      _missing = false;
      return;
    }
    final cached = YhAsyncDirStatusCache.shared.cached(custom);
    if (cached != null) {
      _missing = !cached;
      return;
    }
    // Non-blocking initial state while the async existence probe runs.
    _missing = false;
    unawaited(
      YhAsyncDirStatusCache.shared
          .check(
            custom,
            normalizePath: (path) =>
                yhWinExtendedPath(path, windows: Platform.isWindows),
          )
          .then((exists) {
        if (!mounted || widget.customPath != custom) return;
        final nextMissing = !exists;
        if (_missing != nextMissing) {
          setState(() => _missing = nextMissing);
        }
      }),
    );
  }

  @override
  Widget build(BuildContext context) {
    // 0.6.9: vị trí nhập từ bản sao lưu của nền tảng khác (vd.
    // "/storage/emulated/0/..." trên Windows, "D:\..." trên Android)
    // – trước hiện nguyên đường dẫn lạ; nay hiện thư mục mặc định
    // đang thực sự dùng + ghi chú.
    final custom = widget.customPath;
    final foreign = isForeignPlatformPath(custom, windows: Platform.isWindows);
    final missing = !foreign && custom.isNotEmpty && _missing;
    final shown = custom.isEmpty || foreign ? widget.defaultPath : custom;
    // (dùng lại chuỗi đã dịch đủ 66 ngôn ngữ; đường dẫn lạ ghi trong ngoặc)
    return Text(
      foreign
          ? '$shown\n($custom)\n${tr('Thư mục này không còn tồn tại – bản tự sao lưu được lưu vào thư mục mặc định. Chọn lại vị trí sao lưu.')}'
          : missing
              ? '$shown\n${tr('Thư mục này không còn tồn tại – bản tự sao lưu được lưu vào thư mục mặc định. Chọn lại vị trí sao lưu.')}'
              : shown,
      style: TextStyle(
        fontSize: 11,
        color: missing ? Colors.red : context.secondaryColor,
      ),
    );
  }
}

List<String> _getBackupFrequencyList(BuildContext context) {
  final l10n = l10nLocalizations(context)!;
  return [
    l10n.off,
    l10n.every_6_hours,
    l10n.every_12_hours,
    l10n.daily,
    l10n.every_2_days,
    l10n.weekly,
  ];
}
