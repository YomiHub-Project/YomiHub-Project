import 'dart:convert';
import 'dart:io';

import 'package:crypto/crypto.dart';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import 'package:http/io_client.dart';
import 'package:mangayomi/services/fetch_sources_list.dart' show compareVersions;
import 'package:mangayomi/services/http/m_client.dart';
import 'package:mangayomi/utils/log/logger.dart';
import 'package:mangayomi/utils/platform_utils.dart';
import 'package:mangayomi/yomihub/net/gh_mirror.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

/// YomiHub 0.6.8 – the 7 feature plugins (YomiHub Update: "tách bộ tính năng
/// … đưa lên repo GitHub … tích hợp sẵn khả năng tải và cập nhật tính năng
/// này về ứng dụng trong mục Cài Đặt Bật/Tắt Tính Năng").
///
/// Chosen design ("Phương án A", owner 05/12/2026): Flutter cannot load new
/// Dart code at run time, so the code of each feature lives in its own
/// repository as a Flutter package and is compiled into the app; what the app
/// downloads and updates on its own is each plugin's DATA (filter rules, JS
/// presets, Booru site list, VPN/DNS presets, publisher catalogue…) described
/// by the repo's `manifest.json`:
/// `{id, name, version, minAppVersion, dataFiles: [{path, size, sha256}], changelog}`.
///
/// Update flow (audit/audit-0.6.8/antigravity/PLUGIN_UPDATE_FLOW_068.md):
/// manifest → version + minAppVersion check → download every data file into
/// `staging/` (no `..`/absolute paths, size + SHA-256 must match, `.json` must
/// parse) → `active/` moves to `backup_prev/`, `staging/` becomes `active/` →
/// `state.json`. "Khôi phục bản trước" swaps `backup_prev/` back. Nothing here
/// touches user data (Hive boxes, Isar) – disabling a feature keeps it.
class YomiPluginInfo {
  const YomiPluginInfo(this.id, this.repo, this.title);
  final String id;
  final String repo; // GitHub repo under YomiHub-Project
  final String title; // Vietnamese label (translated with tr() by the UI)

  String get manifestUrl => 'https://raw.githubusercontent.com/YomiHub-Project/$repo/main/manifest.json';
  String fileUrl(String path) => 'https://raw.githubusercontent.com/YomiHub-Project/$repo/main/$path';
}

class YomiPluginState {
  YomiPluginState({this.activeVersion, this.previousVersion, this.latestVersion, this.checkedAt, this.error});
  String? activeVersion;
  String? previousVersion;
  String? latestVersion;
  int? checkedAt;
  String? error;

  bool get updateAvailable =>
      latestVersion != null && (activeVersion == null || compareVersions(activeVersion!, latestVersion!) < 0);

  Map<String, dynamic> toJson() => {
        'activeVersion': activeVersion,
        'previousVersion': previousVersion,
        'latestVersion': latestVersion,
        'checkedAt': checkedAt,
      };

  static YomiPluginState fromJson(Map<String, dynamic> j) => YomiPluginState(
        activeVersion: j['activeVersion'] as String?,
        previousVersion: j['previousVersion'] as String?,
        latestVersion: j['latestVersion'] as String?,
        checkedAt: j['checkedAt'] as int?,
      );
}

class YomiPluginManager {
  YomiPluginManager._();

  static const plugins = [
    YomiPluginInfo('yomihub-plugin-filter', 'YomiHub-Plugin-Filter', 'Bộ lọc của tiện ích'),
    YomiPluginInfo('yomihub-plugin-comic-manga', 'YomiHub-Plugin-Comic-Manga', 'Truyện tranh (Manga/Manhwa)'),
    YomiPluginInfo('yomihub-plugin-film-anime', 'YomiHub-Plugin-Film-Anime', 'Phim & Truyền hình (Film/Anime)'),
    YomiPluginInfo('yomihub-plugin-novel-light-novel', 'YomiHub-Plugin-Novel-Light-Novel', 'Tiểu thuyết (Light Novel)'),
    YomiPluginInfo('yomihub-plugin-booru', 'YomiHub-Plugin-Booru', 'Booru App'),
    YomiPluginInfo('yomihub-plugin-paper-bookcase', 'YomiHub-Plugin-Paper-Bookcase', 'Tủ Sách Cá Nhân'),
    YomiPluginInfo('yomi-vpn', 'Yomi-VPN', 'VPN & DNS'),
  ];

  /// 0.6.8 (TC068_TV_02): the Android TV build has no Comic, Novel, Booru or
  /// Bookshelf features, so only the Filter, Film/Anime and VPN plugins apply.
  static const tvPluginIds = {'yomihub-plugin-filter', 'yomihub-plugin-film-anime', 'yomi-vpn'};

  /// Plugins shown on this device.
  static List<YomiPluginInfo> get visiblePlugins => (isTv || kIsTvBuild)
      ? [for (final p in plugins) if (tvPluginIds.contains(p.id)) p]
      : plugins;

  static final changes = ValueNotifier<int>(0);

  static Future<Directory> _root() async {
    final base = await getApplicationSupportDirectory();
    return Directory(p.join(base.path, 'yomihub_plugins'));
  }

  static Future<Directory> dirOf(String id) async => Directory(p.join((await _root()).path, id));

  static Future<YomiPluginState> state(String id) async {
    try {
      final f = File(p.join((await dirOf(id)).path, 'state.json'));
      if (await f.exists()) {
        return YomiPluginState.fromJson(jsonDecode(await f.readAsString()) as Map<String, dynamic>);
      }
    } catch (_) {}
    return YomiPluginState();
  }

  static Future<void> _saveState(String id, YomiPluginState s) async {
    final d = await dirOf(id);
    await d.create(recursive: true);
    await File(p.join(d.path, 'state.json')).writeAsString(jsonEncode(s.toJson()));
    changes.value++;
  }

  /// A data file path from a manifest must stay inside the plugin folder.
  @visibleForTesting
  static bool safePath(String path) {
    if (path.isEmpty || path.startsWith('/') || path.startsWith('\\') || path.contains(':')) return false;
    final parts = path.replaceAll('\\', '/').split('/');
    return !parts.any((s) => s == '..' || s.isEmpty);
  }

  /// Validates a manifest map; returns an error message or null.
  @visibleForTesting
  static String? validateManifest(Map<String, dynamic> m, String expectedId, String appVersion) {
    if (m['id'] != expectedId) return 'id "${m['id']}" ≠ "$expectedId"';
    final v = m['version'];
    if (v is! String || v.isEmpty) return 'thiếu version';
    final min = m['minAppVersion'];
    if (min is String && min.isNotEmpty && compareVersions(appVersion, min) < 0) {
      return 'cần YomiHub $min trở lên';
    }
    final files = m['dataFiles'];
    if (files is! List) return 'thiếu dataFiles';
    for (final f in files) {
      if (f is! Map || f['path'] is! String || f['sha256'] is! String || f['size'] is! int) {
        return 'mục dataFiles không hợp lệ';
      }
      if (!safePath(f['path'] as String)) return 'đường dẫn không an toàn: ${f['path']}';
    }
    return null;
  }

  static http.Client _client() => IOClient(yomiDartHttpClient());

  static Future<Map<String, dynamic>> _manifest(http.Client c, YomiPluginInfo info) async {
    final r = await GhMirror.get(c, Uri.parse(info.manifestUrl));
    if (r.statusCode != 200) throw HttpException('manifest HTTP ${r.statusCode}');
    final j = jsonDecode(utf8.decode(r.bodyBytes));
    if (j is! Map<String, dynamic>) throw const FormatException('manifest không phải đối tượng JSON');
    return j;
  }

  /// Reads the latest manifest version of [info] (no download).
  static Future<YomiPluginState> check(YomiPluginInfo info) async {
    final s = await state(info.id);
    final c = _client();
    try {
      final m = await _manifest(c, info);
      final appVersion = (await PackageInfo.fromPlatform()).version;
      final err = validateManifest(m, info.id, appVersion);
      s.latestVersion = m['version'] as String?;
      s.error = err;
      s.checkedAt = DateTime.now().millisecondsSinceEpoch;
      await _saveState(info.id, s);
    } catch (e) {
      s.error = '$e';
      AppLogger.logOnce('plugin-check:${info.id}', '[Plugin] Không kiểm tra được ${info.repo}: $e',
          logLevel: LogLevel.warning);
    } finally {
      c.close();
    }
    return s;
  }

  /// Downloads + verifies + activates the latest data of [info].
  /// Returns null on success, or a Vietnamese error message.
  static Future<String?> install(YomiPluginInfo info) async {
    final c = _client();
    final dir = await dirOf(info.id);
    final staging = Directory(p.join(dir.path, 'staging'));
    try {
      final m = await _manifest(c, info);
      final appVersion = (await PackageInfo.fromPlatform()).version;
      final err = validateManifest(m, info.id, appVersion);
      if (err != null) return err;
      if (await staging.exists()) await staging.delete(recursive: true);
      await staging.create(recursive: true);
      await File(p.join(staging.path, 'manifest.json')).writeAsString(jsonEncode(m));
      for (final f in (m['dataFiles'] as List).cast<Map>()) {
        final path = f['path'] as String;
        final r = await GhMirror.get(c, Uri.parse(info.fileUrl(path)), timeout: const Duration(seconds: 60));
        if (r.statusCode != 200) return '$path: HTTP ${r.statusCode}';
        final bytes = r.bodyBytes;
        if (bytes.length != f['size']) return '$path: kích thước ${bytes.length} ≠ ${f['size']}';
        final sum = sha256.convert(bytes).toString();
        if (sum != (f['sha256'] as String).toLowerCase()) return '$path: SHA-256 không khớp';
        if (path.toLowerCase().endsWith('.json')) {
          try {
            jsonDecode(utf8.decode(bytes));
          } catch (e) {
            return '$path: JSON không hợp lệ ($e)';
          }
        }
        final out = File(p.join(staging.path, path));
        await out.parent.create(recursive: true);
        await out.writeAsBytes(bytes, flush: true);
      }
      // activate: active → backup_prev, staging → active
      final active = Directory(p.join(dir.path, 'active'));
      final prev = Directory(p.join(dir.path, 'backup_prev'));
      final s = await state(info.id);
      if (await active.exists()) {
        if (await prev.exists()) await prev.delete(recursive: true);
        await active.rename(prev.path);
        s.previousVersion = s.activeVersion;
      }
      await staging.rename(active.path);
      s
        ..activeVersion = m['version'] as String
        ..latestVersion = m['version'] as String
        ..checkedAt = DateTime.now().millisecondsSinceEpoch;
      await _saveState(info.id, s);
      AppLogger.log('[Plugin] Đã cài dữ liệu ${info.repo} ${s.activeVersion} (${(m['dataFiles'] as List).length} tệp, SHA-256 khớp)');
      return null;
    } catch (e) {
      AppLogger.log('[Plugin] Tải ${info.repo} thất bại: $e', logLevel: LogLevel.warning);
      return '$e';
    } finally {
      c.close();
      try {
        if (await staging.exists()) await staging.delete(recursive: true);
      } catch (_) {}
    }
  }

  /// Puts the previous data version back (if any).
  static Future<bool> rollback(YomiPluginInfo info) async {
    final dir = await dirOf(info.id);
    final active = Directory(p.join(dir.path, 'active'));
    final prev = Directory(p.join(dir.path, 'backup_prev'));
    if (!await prev.exists()) return false;
    final s = await state(info.id);
    final tmp = Directory(p.join(dir.path, 'swap_tmp'));
    if (await tmp.exists()) await tmp.delete(recursive: true);
    if (await active.exists()) await active.rename(tmp.path);
    await prev.rename(active.path);
    if (await tmp.exists()) await tmp.rename(prev.path);
    final v = s.activeVersion;
    s
      ..activeVersion = s.previousVersion
      ..previousVersion = v;
    await _saveState(info.id, s);
    AppLogger.log('[Plugin] Đã khôi phục dữ liệu ${info.repo} về bản ${s.activeVersion}', logLevel: LogLevel.warning);
    return true;
  }

  /// JSON data file of an installed plugin, or null (callers fall back to
  /// the data built into the app).
  static Future<dynamic> readActiveJson(String id, String path) async {
    if (!safePath(path)) return null;
    try {
      final f = File(p.join((await dirOf(id)).path, 'active', path));
      if (!await f.exists()) return null;
      return jsonDecode(await f.readAsString());
    } catch (e) {
      AppLogger.logOnce('plugin-read:$id/$path', '[Plugin] Dữ liệu $id/$path hỏng – dùng dữ liệu có sẵn trong app: $e',
          logLevel: LogLevel.warning);
      return null;
    }
  }
}
