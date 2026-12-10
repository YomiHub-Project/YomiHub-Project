import 'package:mangayomi/yomihub/i18n/yomi_tr.dart';
import 'package:mangayomi/utils/log/logger.dart';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mangayomi/modules/more/data_and_storage/providers/auto_backup.dart';
import 'package:mangayomi/modules/more/data_and_storage/providers/backup.dart';
import 'package:mangayomi/modules/more/data_and_storage/widgets/unified_restore.dart';
import 'package:mangayomi/utils/share.dart';
import 'package:mangayomi/yomihub/cloud/cloud_backup_service.dart';
import 'package:mangayomi/yomihub/prefs/yomi_prefs.dart';
import 'package:share_plus/share_plus.dart';
import 'package:url_launcher/url_launcher.dart';

/// YomiHub: "Sao lưu đám mây" — connect cloud targets, upload, restore.
class CloudBackupScreen extends ConsumerStatefulWidget {
  const CloudBackupScreen({super.key});

  @override
  ConsumerState<CloudBackupScreen> createState() => _CloudBackupScreenState();
}

class _CloudBackupScreenState extends ConsumerState<CloudBackupScreen> {
  final svc = CloudBackupService.instance;
  bool _loading = true;
  bool _busy = false;

  @override
  void initState() {
    super.initState();
    svc.load().then((_) => mounted ? setState(() => _loading = false) : null);
  }

  void _toast(String m) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(m)));
  }

  Future<T?> _guard<T>(Future<T> Function() f) async {
    setState(() => _busy = true);
    try {
      return await f();
    } catch (e) {
      // 0.6.1: bỏ tiền tố "Exception: " trong thông báo; lỗi nhập liệu → WARNING
      final msg = '$e'.replaceFirst(RegExp(r'^Exception:\s*'), '');
      _toast(e is CloudInputError ? msg : tr('Lỗi: {p0}', {'p0': msg}));
      // 0.4.4: connect / upload / list / restore errors → application log
      AppLogger.log('[Đồng bộ đám mây] $msg',
          logLevel: e is CloudInputError ? LogLevel.warning : LogLevel.error);
      return null;
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  /// Backup into a temp folder, using the sections the user chose in
  /// Sao lưu. YomiHub 0.6.5: never include section 8 (sensitive settings:
  /// tracker tokens, WARP account, proxy password) when the file leaves the
  /// device (cloud upload or share to another app).
  Future<String> _makeBackup() async {
    final dir = await svc.tempDir();
    return writeMangayomiBackupZip(
      list: ref
          .read(backupFrequencyOptionsStateProvider)
          .where((i) => i != 8)
          .toList(),
      directory: dir.path,
    );
  }

  Future<void> _connect(CloudProvider pr) async {
    final ctrls = {
      for (final f in pr.fields) f.key: TextEditingController(text: pr.config[f.key] ?? ''),
    };
    try {
      final ok = await showDialog<bool>(
        context: context,
        builder: (ctx) => AlertDialog(
          title: Text(tr('Kết nối {p0}', {'p0': pr.displayName})),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(pr.help, style: Theme.of(ctx).textTheme.bodySmall),
                const SizedBox(height: 12),
                for (final f in pr.fields)
                  TextField(
                    controller: ctrls[f.key],
                    obscureText: f.secret,
                    decoration: InputDecoration(labelText: f.label, hintText: f.hint),
                  ),
              ],
            ),
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(ctx, false), child: Text(tr('Hủy'))),
            FilledButton(onPressed: () => Navigator.pop(ctx, true), child: Text(tr('Tiếp tục'))),
          ],
        ),
      );
      if (ok != true) return;
      for (final e in ctrls.entries) {
        pr.config[e.key] = e.value.text.trim();
      }
    } finally {
      for (final c in ctrls.values) {
        c.dispose();
      }
    }
    await _guard(() async {
      final prompt = await pr.beginAuth();
      if (prompt == null) {
        await pr.completeAuth();
      } else if (pr.authKind == CloudAuthKind.deviceCode) {
        // 0.7.0: Windows Google sign-in already opened the browser itself.
        if (prompt.url != null && !prompt.browserOpened) {
          launchUrl(Uri.parse(prompt.url!), mode: LaunchMode.externalApplication);
        }
        if (prompt.userCode != null) {
          Clipboard.setData(ClipboardData(text: prompt.userCode!));
        }
        BuildContext? dialogCtx;
        if (mounted) {
          _showDeviceCode(prompt, provider: pr, onBuilt: (ctx) => dialogCtx = ctx);
        }
        try {
          await pr.completeAuth();
        } finally {
          if (dialogCtx != null && dialogCtx!.mounted) {
            Navigator.of(dialogCtx!).pop();
          }
        }
      } else {
        if (prompt.url != null) {
          await launchUrl(Uri.parse(prompt.url!), mode: LaunchMode.externalApplication);
        }
        if (!mounted) return;
        final code = await _askCode(prompt.message);
        if (code == null || code.isEmpty) return;
        await pr.completeAuth(pastedCode: code);
      }
      await svc.save(pr);
      _toast(tr('Đã kết nối {p0}', {'p0': pr.displayName}));
    });
    if (mounted) setState(() {});
  }

  void _showDeviceCode(
    CloudAuthPrompt prompt, {
    required CloudProvider provider,
    required void Function(BuildContext ctx) onBuilt,
  }) {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (ctx) {
        onBuilt(ctx);
        final hasCode = (prompt.userCode ?? '').isNotEmpty;
        return AlertDialog(
          title: Text(tr('Đăng nhập')),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(prompt.message),
                const SizedBox(height: 16),
                if (hasCode) ...[
                  SelectableText(prompt.userCode!,
                      style: const TextStyle(fontSize: 28, fontWeight: FontWeight.bold, letterSpacing: 3)),
                  const SizedBox(height: 8),
                  Text(tr('(Mã đã được chép vào bộ nhớ tạm)'), style: const TextStyle(fontSize: 12)),
                ] else if (prompt.url != null)
                  // 0.7.0: browser sign-in (Windows) – show the link so it can be
                  // copied into any browser when the default one did not open.
                  SelectableText(prompt.url!, maxLines: 3, style: const TextStyle(fontSize: 11)),
                const SizedBox(height: 16),
                const LinearProgressIndicator(),
              ],
            ),
          ),
          // 0.7.0: the dialog used to have no buttons, so a sign-in that never
          // came back kept the screen blocked for up to 5 minutes.
          actions: [
            if (prompt.url != null)
              TextButton(
                onPressed: () => launchUrl(Uri.parse(prompt.url!), mode: LaunchMode.externalApplication),
                child: Text(tr('Mở lại trình duyệt')),
              ),
            if (prompt.url != null && !hasCode)
              TextButton(
                onPressed: () => Clipboard.setData(ClipboardData(text: prompt.url!)),
                child: Text(tr('Chép liên kết')),
              ),
            TextButton(
              onPressed: () async {
                await provider.cancelAuth();
                // Providers without a cancellable wait (device-code polling)
                // still close the dialog; completeAuth's own pop wins otherwise.
                await Future<void>.delayed(const Duration(milliseconds: 300));
                if (ctx.mounted) Navigator.of(ctx).pop();
              },
              child: Text(tr('Hủy')),
            ),
          ],
        );
      },
    );
  }

  Future<String?> _askCode(String message) {
    final c = TextEditingController();
    return showDialog<String>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(tr('Dán mã xác nhận')),
        content: Column(mainAxisSize: MainAxisSize.min, children: [
          Text(message),
          TextField(controller: c, autofocus: true),
        ]),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: Text(tr('Hủy'))),
          FilledButton(onPressed: () => Navigator.pop(ctx, c.text.trim()), child: const Text('OK')),
        ],
      ),
    );
  }

  Future<void> _uploadNow() async {
    await _guard(() async {
      final path = await _makeBackup();
      try {
        final res = await svc.uploadInBackground(path, onlyAuto: false);
        if (res.isEmpty) {
          _toast(tr('Chưa kết nối dịch vụ nào.'));
        } else {
          _toast(res.map((r) => '${r.provider}: ${r.error == null ? 'OK' : 'lỗi'}').join(' • '));
        }
      } finally {
        try {
          await File(path).delete();
        } catch (_) {}
      }
    });
  }

  Future<void> _shareToApps() async {
    final path = await _guard(_makeBackup);
    if (path == null) return;
    await shareOrCopy(ShareParams(
      files: [XFile(path)],
      subject: 'YomiHub backup',
      title: tr('Gửi bản sao lưu YomiHub'),
    ));
  }

  Future<void> _restore(CloudProvider pr) async {
    final files = await _guard(pr.list);
    if (files == null || !mounted) return;
    if (files.isEmpty) {
      _toast(tr('Không có bản sao lưu nào trên {p0}.', {'p0': pr.displayName}));
      return;
    }
    final pick = await showModalBottomSheet<CloudFile>(
      context: context,
      builder: (ctx) => SafeArea(
        child: ListView(
          shrinkWrap: true,
          children: [
            ListTile(title: Text(tr('Chọn bản sao lưu ({p0})', {'p0': pr.displayName}))),
            for (final f in files)
              ListTile(
                leading: const Icon(Icons.backup_outlined),
                title: Text(f.name, maxLines: 1, overflow: TextOverflow.ellipsis),
                subtitle: Text('${(f.size / 1024).toStringAsFixed(0)} KB'
                    '${f.modified == null ? '' : ' • ${f.modified!.toLocal().toString().substring(0, 16)}'}'),
                onTap: () => Navigator.pop(ctx, f),
              ),
          ],
        ),
      ),
    );
    if (pick == null) return;
    final file = await _guard(() async => pr.download(pick, await svc.tempDir()));
    if (file == null || !mounted) return;
    await performRestore(context, ref, presetPath: file.path);
    try {
      await file.delete();
    } catch (_) {}
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(tr('Sao lưu đám mây'))),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : AbsorbPointer(
              absorbing: _busy,
              child: ListView(
                children: [
                  if (_busy) const LinearProgressIndicator(),
                  Padding(
                    padding: const EdgeInsets.all(16),
                    child: Text(
                      tr('Mỗi khi tạo bản sao lưu (thủ công hoặc tự động), YomiHub sẽ tải nó lên các dịch vụ đã kết nối. Bản sao lưu gồm thư viện, lịch sử đọc/xem, lịch sử trình duyệt, cài đặt và tiện ích.'),
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
                  ),
                  ValueListenableBuilder<int>(
                    valueListenable: YomiPrefs.changes,
                    builder: (_, _, _) {
                      final keep = yomiCloudKeep();
                      return ListTile(
                        dense: true,
                        leading: const Icon(Icons.layers_outlined),
                        title: Text(keep <= 0
                            ? tr('Số bản lưu trên đám mây: Không giới hạn (theo Sao Lưu & Đồng Bộ)')
                            : tr('Số bản lưu trên đám mây: giữ {p0} bản gần nhất (theo Sao Lưu & Đồng Bộ)', {'p0': '$keep'})),
                      );
                    },
                  ),
                  // 0.6.8: Google Drive, OneDrive, Dropbox, TeraBox each show 1 main
                  // entry; tapping opens a sheet to pick Account sign-in or Client ID.
                  for (final fam in _families()) fam.length == 1 ? _tile(fam.single) : _familyTile(fam),
                  const Divider(),
                  ListTile(
                    leading: const Icon(Icons.cloud_upload_outlined),
                    title: Text(tr('Sao lưu và tải lên ngay')),
                    subtitle: Text(tr('Tạo bản sao lưu đầy đủ và gửi lên mọi dịch vụ đã kết nối')),
                    onTap: _uploadNow,
                  ),
                  ListTile(
                    leading: const Icon(Icons.share_outlined),
                    title: Text(tr('Gửi sang ứng dụng khác')),
                    subtitle: Text(
                        // 0.6.9: Windows/desktop không có 'bảng chia sẻ của Android'
                        Platform.isAndroid
                            ? tr('Telegram, Zalo, TeraBox, Fshare, MediaFire, Gmail… (qua bảng chia sẻ của Android)')
                            : tr('Telegram, Zalo, TeraBox, Fshare, MediaFire, Gmail…')),
                    onTap: _shareToApps,
                  ),
                  ValueListenableBuilder(
                    valueListenable: svc.lastResults,
                    builder: (_, res, _) => res.isEmpty
                        ? const SizedBox.shrink()
                        : ListTile(
                            dense: true,
                            leading: const Icon(Icons.history),
                            title: Text(tr('Lần tải lên gần nhất')),
                            subtitle: Text(res
                                .map((r) => '${r.provider}: ${r.error == null ? 'thành công' : 'lỗi – ${r.error}'}')
                                .join('\n')),
                          ),
                  ),
                ],
              ),
            ),
    );
  }

  /// 0.6.5: service name + icon (images from sheet "YomiHub Update").
  static const _familyInfo = <String, (String, String)>{
    'gdrive': ('Google Drive', 'assets/cloud_icons/google.png'),
    'onedrive': ('Microsoft OneDrive', 'assets/cloud_icons/microsoft.png'),
    'dropbox': ('Dropbox', 'assets/cloud_icons/dropbox.png'),
    'terabox': ('TeraBox', 'assets/cloud_icons/terabox.png'),
    'mediafire': ('MediaFire', 'assets/cloud_icons/mediafire.png'),
    'telegram': ('Telegram Bot', 'assets/cloud_icons/telegram.png'),
  };

  List<List<CloudProvider>> _families() {
    final order = <String>[];
    final map = <String, List<CloudProvider>>{};
    for (final pr in svc.providers) {
      if (!map.containsKey(pr.family)) order.add(pr.family);
      map.putIfAbsent(pr.family, () => []).add(pr);
    }
    return [for (final f in order) map[f]!];
  }

  Widget _logo(String family, bool connected) {
    final asset = _familyInfo[family]?.$2;
    if (asset == null) {
      return Icon(connected ? Icons.cloud_done : Icons.cloud_off_outlined,
          color: connected ? Colors.green : null);
    }
    return Badge(
      isLabelVisible: connected,
      backgroundColor: Colors.green,
      smallSize: 9,
      child: Image.asset(asset, width: 28, height: 28, filterQuality: FilterQuality.medium),
    );
  }

  Future<void> _uploadSingle(CloudProvider pr) => _guard(() async {
        final path = await _makeBackup();
        try {
          await pr.upload(File(path));
          svc.recordUploadResult(pr, null);
          await svc.prune(pr);
          _toast(tr('Đã tải lên {p0}', {'p0': pr.displayName}));
        } catch (e) {
          svc.recordUploadResult(pr, e, log: false);
          rethrow;
        } finally {
          try {
            await File(path).delete();
          } catch (_) {}
        }
      });

  Widget _familyTile(List<CloudProvider> fam) {
    final family = fam.first.family;
    final connected = fam.any((e) => e.isConnected);
    final name = _familyInfo[family]?.$1 ?? fam.first.displayName;
    final activeLabels = fam.where((e) => e.isConnected).map((e) => e.optionLabel).join(', ');
    return ListTile(
      key: PageStorageKey('cloud_family_$family'),
      leading: _logo(family, connected),
      title: Text(name),
      subtitle: Text(connected
          ? tr('Đã kết nối: {p0}', {'p0': activeLabels})
          : tr('{p0} cách kết nối – bấm để chọn', {'p0': '${fam.length}'})),
      trailing: const Icon(Icons.chevron_right),
      onTap: () => _openFamilySheet(fam, name),
    );
  }

  Future<void> _openFamilySheet(List<CloudProvider> fam, String serviceName) async {
    final family = fam.first.family;
    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setSheet) => SafeArea(
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                ListTile(
                  leading: _logo(family, fam.any((e) => e.isConnected)),
                  title: Text(tr('Chọn cách kết nối {p0}', {'p0': serviceName})),
                  subtitle: Text(tr('Một chạm bằng tài khoản hoặc dùng Client ID riêng của bạn')),
                ),
                const Divider(height: 1),
                for (final pr in fam) ...[
                  if (!pr.isConnected)
                    ListTile(
                      leading: const Icon(Icons.link),
                      title: Text(pr.optionLabel),
                      subtitle: Text(
                        pr.isBuiltInConfigured
                            ? tr('Chưa kết nối – bấm Kết nối để thiết lập')
                            : (pr.unconfiguredHint ?? tr('Chưa kết nối – bấm Kết nối để thiết lập')),
                      ),
                      trailing: const Icon(Icons.chevron_right),
                      onTap: () {
                        Navigator.pop(ctx);
                        _connect(pr);
                      },
                    )
                  else ...[
                    ListTile(
                      leading: const Icon(Icons.check_circle, color: Colors.green),
                      title: Text(pr.optionLabel),
                      subtitle: Text(pr is GoogleDriveProvider && (pr.accountEmail ?? '').isNotEmpty
                          ? pr.accountEmail!
                          : tr('Đã kết nối')),
                    ),
                    SwitchListTile(
                      secondary: const Icon(Icons.autorenew),
                      title: Text(tr('Tự động tải lên khi sao lưu')),
                      value: svc.autoUpload(pr),
                      onChanged: (v) async {
                        await svc.setAutoUpload(pr, v);
                        setSheet(() {});
                        if (mounted) setState(() {});
                      },
                    ),
                    ListTile(
                      leading: const Icon(Icons.upload_file),
                      title: Text(tr('Tải bản sao lưu mới lên')),
                      onTap: () {
                        Navigator.pop(ctx);
                        _uploadSingle(pr);
                      },
                    ),
                    if (pr.canRestore)
                      ListTile(
                        leading: const Icon(Icons.settings_backup_restore),
                        title: Text(tr('Khôi phục từ đám mây')),
                        onTap: () {
                          Navigator.pop(ctx);
                          _restore(pr);
                        },
                      ),
                    ListTile(
                      leading: const Icon(Icons.link_off),
                      title: Text(tr('Ngắt kết nối')),
                      onTap: () async {
                        await svc.disconnect(pr);
                        setSheet(() {});
                        if (mounted) setState(() {});
                      },
                    ),
                  ],
                  if (pr != fam.last) const Divider(height: 1),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _tile(CloudProvider pr) {
    final connected = pr.isConnected;
    return ExpansionTile(
      // 0.6.0: Google Drive shows the Google logo (sheet YomiHub Update)
      // 0.6.5: every service with an icon in the sheet shows it
      leading: _logo(pr.family, connected),
      title: Text(pr.displayName),
      subtitle: Text(connected ? tr('Đã kết nối') : tr('Chưa kết nối')),
      children: [
        if (!connected)
          ListTile(
            leading: const Icon(Icons.link),
            title: Text(tr('Kết nối')),
            onTap: () => _connect(pr),
          ),
        if (connected) ...[
          SwitchListTile(
            secondary: const Icon(Icons.autorenew),
            title: Text(tr('Tự động tải lên khi sao lưu')),
            value: svc.autoUpload(pr),
            onChanged: (v) async {
              await svc.setAutoUpload(pr, v);
              setState(() {});
            },
          ),
          ListTile(
            leading: const Icon(Icons.upload_file),
            title: Text(tr('Tải bản sao lưu mới lên')),
            onTap: () => _uploadSingle(pr),
          ),
          if (pr.canRestore)
            ListTile(
              leading: const Icon(Icons.settings_backup_restore),
              title: Text(tr('Khôi phục từ đám mây')),
              onTap: () => _restore(pr),
            ),
          ListTile(
            leading: const Icon(Icons.link_off),
            title: Text(tr('Ngắt kết nối')),
            onTap: () async {
              await svc.disconnect(pr);
              setState(() {});
            },
          ),
        ],
      ],
    );
  }
}
