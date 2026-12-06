import 'package:flutter/material.dart';
import 'package:mangayomi/yomihub/i18n/yomi_tr.dart';
import 'package:mangayomi/yomihub/plugins/plugin_manager.dart';
import 'package:url_launcher/url_launcher.dart';

/// YomiHub 0.6.8 – "Plugin tính năng": check / download / update / roll back
/// the data of the 7 feature plugins (see [YomiPluginManager]).
/// Opened from "Bật/Tắt tính năng & Nguồn mở rộng" and from VPN & DNS.
class YomiPluginManagerScreen extends StatefulWidget {
  const YomiPluginManagerScreen({super.key, this.only});

  /// Show a single plugin (e.g. 'yomihub-plugin-vpn' from VPN & DNS).
  final String? only;

  @override
  State<YomiPluginManagerScreen> createState() => _YomiPluginManagerScreenState();
}

class _YomiPluginManagerScreenState extends State<YomiPluginManagerScreen> {
  final _states = <String, YomiPluginState>{};
  final _busy = <String>{};

  List<YomiPluginInfo> get _list => [
        for (final p in YomiPluginManager.visiblePlugins)
          if (widget.only == null || widget.only == p.id) p,
      ];

  @override
  void initState() {
    super.initState();
    _loadAndCheck();
  }

  Future<void> _loadAndCheck() async {
    for (final p in _list) {
      _states[p.id] = await YomiPluginManager.state(p.id);
    }
    if (mounted) setState(() {});
    await Future.wait(_list.map((p) async {
      final s = await YomiPluginManager.check(p);
      if (mounted) setState(() => _states[p.id] = s);
    }));
  }

  Future<void> _install(YomiPluginInfo p) async {
    setState(() => _busy.add(p.id));
    final err = await YomiPluginManager.install(p);
    final s = await YomiPluginManager.state(p.id);
    if (!mounted) return;
    setState(() {
      _busy.remove(p.id);
      _states[p.id] = s..error = err;
    });
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(
      content: Text(err == null
          ? tr('Đã cập nhật {p0} lên {p1}', {'p0': tr(p.title), 'p1': s.activeVersion ?? ''})
          : tr('Không cập nhật được {p0}: {p1}', {'p0': tr(p.title), 'p1': err})),
    ));
  }

  Future<void> _rollback(YomiPluginInfo p) async {
    final ok = await YomiPluginManager.rollback(p);
    final s = await YomiPluginManager.state(p.id);
    if (!mounted) return;
    setState(() => _states[p.id] = s);
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(
      content: Text(ok ? tr('Đã khôi phục bản trước') : tr('Chưa có bản trước để khôi phục')),
    ));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(tr('Plugin tính năng')),
        actions: [
          IconButton(
            tooltip: tr('Kiểm tra cập nhật'),
            icon: const Icon(Icons.refresh),
            onPressed: _loadAndCheck,
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(12, 8, 12, 24),
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 8),
            child: Text(
              tr('Mã nguồn của từng bộ tính năng nằm trong repo riêng trên GitHub (YomiHub-Project) và được dựng sẵn trong ứng dụng. Tại đây ứng dụng tự kiểm tra, tải và cập nhật dữ liệu của từng plugin (bộ lọc, script, danh sách nguồn, cấu hình VPN…), kiểm tra SHA-256 trước khi dùng và giữ bản trước để khôi phục. Phần mã cần bản cập nhật ứng dụng.'),
              style: Theme.of(context).textTheme.bodySmall,
            ),
          ),
          for (final p in _list) _tile(context, p),
        ],
      ),
    );
  }

  Widget _tile(BuildContext context, YomiPluginInfo p) {
    final s = _states[p.id];
    final busy = _busy.contains(p.id);
    final cs = Theme.of(context).colorScheme;
    final installed = s?.activeVersion;
    final latest = s?.latestVersion;
    String status;
    if (busy) {
      status = tr('Đang tải và kiểm tra…');
    } else if (installed == null) {
      status = latest == null ? tr('Chưa cài dữ liệu') : tr('Chưa cài dữ liệu • mới nhất {p0}', {'p0': latest});
    } else if (s!.updateAvailable) {
      status = tr('Đã cài {p0} • có bản {p1}', {'p0': installed, 'p1': latest ?? ''});
    } else {
      status = tr('Đã cài {p0} • mới nhất', {'p0': installed});
    }
    return Card(
      margin: const EdgeInsets.symmetric(vertical: 4),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(12, 10, 8, 6),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(Icons.extension_rounded, color: cs.primary),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(tr(p.title), style: const TextStyle(fontWeight: FontWeight.w600)),
                      Text(p.repo, style: Theme.of(context).textTheme.bodySmall),
                    ],
                  ),
                ),
                if (busy) const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(strokeWidth: 2)),
              ],
            ),
            const SizedBox(height: 6),
            Text(status, style: Theme.of(context).textTheme.bodyMedium),
            if ((s?.error ?? '').isNotEmpty)
              Padding(
                padding: const EdgeInsets.only(top: 4),
                child: Text(s!.error!, style: TextStyle(color: cs.error, fontSize: 12)),
              ),
            Wrap(
              spacing: 4,
              children: [
                TextButton.icon(
                  onPressed: busy ? null : () => _install(p),
                  icon: const Icon(Icons.download_rounded, size: 18),
                  label: Text(installed == null ? tr('Tải về') : tr('Cập nhật')),
                ),
                if ((s?.previousVersion ?? '').isNotEmpty)
                  TextButton.icon(
                    onPressed: busy ? null : () => _rollback(p),
                    icon: const Icon(Icons.history_rounded, size: 18),
                    label: Text(tr('Khôi phục bản trước')),
                  ),
                TextButton.icon(
                  onPressed: () => launchUrl(Uri.parse('https://github.com/YomiHub-Project/${p.repo}'),
                      mode: LaunchMode.externalApplication),
                  icon: const Icon(Icons.open_in_new, size: 18),
                  label: const Text('GitHub'),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
