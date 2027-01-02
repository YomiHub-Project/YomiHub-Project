import 'package:mangayomi/yomihub/extensions/builtin_extensions.dart';
import 'package:mangayomi/yomihub/prefs/yomi_hive.dart';

import 'dart:convert';

import 'package:hive/hive.dart';
import 'package:mangayomi/yomihub/prefs/yomi_prefs.dart';
import 'package:mangayomi/models/settings.dart';
import 'package:mangayomi/repositories/settings_repository.dart';
import 'package:mangayomi/repositories/source_repository.dart';
import 'package:mangayomi/repositories/source_preference_repository.dart';
import 'package:yomihub_plugin_booru/yomihub_plugin_booru.dart';
import 'package:yomihub_plugin_paper_bookcase/yomihub_plugin_paper_bookcase.dart';
import 'package:mangayomi/yomihub/browser/browser_screen.dart' show BrowserHistory;
import 'package:mangayomi/yomihub/library/category_display_store.dart';

/// YomiHub data that rides along in every backup, whatever options were
/// ticked: the Extensions Repo lists (all three item types), the installed
/// extensions and their settings, and YomiHub's own settings boxes (VPN,
/// AdBlock, filters, player, trackers…).
class YomiBackupExtras {
  YomiBackupExtras._();

  static const boxes = [
    'yomihub_prefs',
    'yomihub_vpn',
    'yomihub_browser',
    'yomihub_filters',
    'yomihub_mes',
    'yomihub_pip',
    'yomihub_reader',
    'yomihub_trackers',
    'yomihub_cloudscraper',
    'yomihub_userscripts',
    'yomihub_booru', // 0.4.4: Booru App (favourites, history, settings)
    'yomihub_bookshelf', // 0.6.3: Tủ Sách Cá Nhân (series, volumes, wishlist…)
    'yomihub_browser_history', // 0.6.5: lịch sử trình duyệt web (YomiHub Update mục 14)
  ];

  static const _sensitiveKeys = {
    'warpAccount',
    'proxyPassword',
    'proxyUrl',
    'creds',
    'saucenaoApiKey', // 0.6.5: SauceNAO API key
    'frankYomikToken', // 0.7.3: Frank Yomik bearer token
    'ilovepdfPublicKey', // 0.7.3: iLovePDF API key
    'profiles', // 0.7.3: VPN profiles (OpenVPN/SOCKS passwords, WireGuard keys, Xray URIs)
  };

  static Set<String> get sensitiveKeys => _sensitiveKeys;

  static const _vpnPrefKeys = {
    'autoTor',
    'adguardSocksHost',
    'adguardSocksPort',
    'urbanCountry',
    'autoTorIdentity',
    'autoSoftEtherServer',
    'torIdentityMinutes',
    'softEtherMinutes',
    'proxyOwner',
  };

  // 0.6.5: runtime state of the Tor crash guard must not travel in a backup
  // (restoring torStartPending=true would count a crash that never happened).
  static const _runtimeKeys = {'torStartPending', 'torCrashStrikes'};

  /// 0.7.4: danh sách kho tiện ích đi kèm bản sao lưu (mặc định bật).
  static bool get includeRepos => YomiPrefs.get<bool>('backupExtensionRepos', true);

  /// 0.7.4: các nhóm tiện ích đã hợp nhất đi kèm bản sao lưu (mặc định bật).
  static bool get includeMergeGroups => YomiPrefs.get<bool>('backupMergeGroups', true);

  static const _repoSettingsKeys = [
    'mangaExtensionsRepo',
    'animeExtensionsRepo',
    'novelExtensionsRepo',
  ];

  /// Bảng Cài đặt cũng chứa danh sách kho – bỏ khỏi bản sao lưu khi tắt.
  static void stripReposFromSettings(Map<String, dynamic> settings) {
    if (includeRepos) return;
    for (final k in _repoSettingsKeys) {
      settings[k] = null;
    }
  }

  static dynamic _safe(dynamic v) {
    if (v == null || v is num || v is bool || v is String) return v;
    if (v is List) return v.map(_safe).toList();
    if (v is Map) {
      return {for (final e in v.entries) '${e.key}': _safe(e.value)};
    }
    try {
      return jsonDecode(jsonEncode(v));
    } catch (_) {
      return '$v';
    }
  }

  static Future<Map<String, dynamic>> collect({
    required bool hasExtensions,
    required bool hasExtensionPrefs,
    bool includeSensitive = false,
  }) async {
    Settings? s;
    try {
      s = await settingsRepository.currentAsync;
    } catch (_) {
      // Isar chưa mở (test / khôi phục sớm) – giống currentOrNull của 0.7.1.
    }
    s ??= settingsRepository.currentOrNull;
    final out = <String, dynamic>{
      'version': 1,
      // 0.7.4: công tắc "Sao lưu kho tiện ích". Tắt → KHÔNG có khoá 'repos',
      // restore hiểu là giữ nguyên kho đang có trên máy.
      if (includeRepos)
        'repos': {
          'manga': (s?.mangaExtensionsRepo ?? []).map((e) => e.toJson()).toList(),
          'anime': (s?.animeExtensionsRepo ?? []).map((e) => e.toJson()).toList(),
          'novel': (s?.novelExtensionsRepo ?? []).map((e) => e.toJson()).toList(),
        },
    };
    if (!hasExtensions) {
      try {
        final sources = await sourceRepository.getAllAsync();
        out['extensions'] = sources
            .where((e) => e.isAdded ?? false)
            .map((e) => e.toJson())
            .toList();
      } catch (_) {
        out['extensions'] = [];
      }
    }
    if (!hasExtensionPrefs) {
      try {
        final prefs = await sourcePreferenceRepository.getAllAsync();
        out['extensions_preferences'] = prefs.map((e) => e.toJson()).toList();
      } catch (_) {
        out['extensions_preferences'] = [];
      }
    }
    final backupVpn = YomiPrefs.get<bool>('backupVpn', true);
    final mergeGroups = includeMergeGroups;
    final data = <String, dynamic>{};
    for (final name in boxes) {
      // 0.5.3: "Sao lưu dữ liệu Booru App" switch in Sao Lưu & Đồng Bộ
      if (name == 'yomihub_booru' && !YomiPrefs.get<bool>('backupBooru', true)) continue;
      // 0.6.3: "Tủ Sách Cá Nhân" can be left out too (YomiHub Update mục 10: chọn mục sao lưu)
      if (name == 'yomihub_bookshelf' && !YomiPrefs.get<bool>('backupBookshelf', true)) continue;
      // 0.6.5 (YomiHub Update mục 14): browser history and VPN settings have
      // their own switches in Sao Lưu & Khôi Phục.
      if (name == 'yomihub_browser_history' && !YomiPrefs.get<bool>('backupBrowserHistory', true)) continue;
      if (name == 'yomihub_vpn' && !backupVpn) continue;
      try {
        // 0.7.3: hộp lịch sử trình duyệt là Box<String> (BrowserHistory._box);
        // mở nó ở kiểu dynamic ở đây làm Hive.box<String>() sau đó ném lỗi →
        // lịch sử web không ghi/đọc được tới khi mở lại app (test r1/B phát hiện).
        final box = Hive.isBoxOpen(name)
            ? Hive.box(name)
            : name == BrowserHistory.boxName
                ? await YomiHive.open<String>(name)
                : await YomiHive.open(name);
        // Login tokens / private keys only when the user ticked
        // "include sensitive settings" (same switch as tracker tokens).
        if (!includeSensitive && name == 'yomihub_trackers') continue;
        data[name] = {
          for (final k in box.keys)
            if (!_runtimeKeys.contains('$k') &&
                (mergeGroups || name != 'yomihub_prefs' || '$k' != 'mergeGroups') &&
                (backupVpn || name != 'yomihub_prefs' || !_vpnPrefKeys.contains('$k')) &&
                (includeSensitive || !_sensitiveKeys.contains('$k')))
              '$k': _safe(box.get(k)),
        };
      } catch (_) {}
    }
    out['boxes'] = data;
    // 0.6.6: Tủ Sách photos / local covers are files, not box values
    final shelf = data['yomihub_bookshelf'];
    if (shelf is Map && YomiPrefs.get<bool>('backupBookshelfPhotos', true)) {
      try {
        final files = await BookshelfStore.instance.photoFilesForBackup();
        if (files.isNotEmpty) shelf['photoFiles'] = files;
      } catch (_) {}
    }
    return out;
  }

  static String _norm(String? u) {
    var v = (u ?? '').trim().toLowerCase();
    while (v.endsWith('/')) {
      v = v.substring(0, v.length - 1);
    }
    return v;
  }

  /// Merges extension merge groups during a merge restore: existing device
  /// groups win and non-overlapping backup groups are added (with source IDs
  /// remapped through [sourceIdMap]).
  static Map<String, dynamic> mergeExtensionGroups(
    Map current,
    Map incoming, {
    Map<int, int>? sourceIdMap,
  }) {
    final out = <String, dynamic>{};
    final usedIds = <int>{};
    for (final e in current.entries) {
      if (e.value is! Map) continue;
      final g = Map<String, dynamic>.from(e.value as Map);
      out['${e.key}'] = g;
      if (g['primary'] is int) usedIds.add(g['primary'] as int);
      for (final m in (g['members'] as List? ?? const [])) {
        if (m is int) usedIds.add(m);
      }
    }
    for (final e in incoming.entries) {
      final k = '${e.key}';
      if (out.containsKey(k) || e.value is! Map) continue;
      final v = e.value as Map;
      final members = <int>[];
      final seen = <int>{};
      for (final raw in (v['members'] as List? ?? const [])) {
        if (raw is int) {
          final id = sourceIdMap?[raw] ?? raw;
          if (seen.add(id)) members.add(id);
        }
      }
      if (members.length < 2 || members.any(usedIds.contains)) continue;
      final rawPrimary = v['primary'];
      final mappedPrimary =
          rawPrimary is int ? (sourceIdMap?[rawPrimary] ?? rawPrimary) : null;
      final primary =
          mappedPrimary != null && members.contains(mappedPrimary)
              ? mappedPrimary
              : members.first;
      final rawActive = v['active'];
      final mappedActive =
          rawActive is int ? (sourceIdMap?[rawActive] ?? rawActive) : null;
      out[k] = {
        'primary': primary,
        'members': members,
        if (mappedActive != null && members.contains(mappedActive))
          'active': mappedActive,
      };
      usedIds.addAll(members);
    }
    return out;
  }

  /// Merges the repositories into the current settings and restores the
  /// YomiHub boxes. Extensions and their preferences restore through the
  /// normal "extensions" / "extensions_preferences" keys.
  static Future<void> restore(
    Map<String, dynamic> extras, {
    bool merge = false,
    bool hasTopBrowserHistory = false,
    Map<int, int>? sourceIdMap,
  }) async {
    final repos = extras['repos'];
    if (repos is Map) {
      final s = settingsRepository.currentOrNull;
      if (s != null) {
        List<Repo> merge(List<Repo>? current, dynamic incoming) {
          final list = [...?current];
          // 0.6.5: backups made before the move to YomiHub-Project still
          // carry kiritokmn1403/... and /repo/mangayomi/<type>.json - migrate
          // them so a restore never re-adds the old repo next to the new one.
          final known = list
              .map((e) => _norm(BuiltinExtensions.migrateUrl(e.jsonUrl ?? '')))
              .toSet();
          if (incoming is List) {
            for (final j in incoming.whereType<Map>()) {
              final r = Repo.fromJson(Map<String, dynamic>.from(j));
              final nu = BuiltinExtensions.migrateUrl(r.jsonUrl ?? '');
              if (_norm(nu).isEmpty || !known.add(_norm(nu))) {
                continue;
              }
              r.jsonUrl = nu;
              if (r.website != null) {
                r.website = BuiltinExtensions.migrateUrl(r.website!);
              }
              list.add(r);
            }
          }
          return list;
        }

        s.mangaExtensionsRepo = merge(s.mangaExtensionsRepo, repos['manga']);
        s.animeExtensionsRepo = merge(s.animeExtensionsRepo, repos['anime']);
        s.novelExtensionsRepo = merge(s.novelExtensionsRepo, repos['novel']);
        await settingsRepository.save(s);
      }
    }
    final data = extras['boxes'];
    if (data is Map) {
      for (final e in data.entries) {
        final name = '${e.key}';
        if (!boxes.contains(name) || e.value is! Map) continue;
        if (name == 'yomihub_browser_history') {
          if (hasTopBrowserHistory) continue;
          final items = <Map<String, dynamic>>[];
          for (final v in (e.value as Map).values) {
            try {
              if (v is String) {
                final decoded = jsonDecode(v);
                if (decoded is Map) {
                  items.add(Map<String, dynamic>.from(decoded));
                }
              } else if (v is Map) {
                items.add(Map<String, dynamic>.from(v));
              }
            } catch (_) {}
          }
          await BrowserHistory.replaceAll(items, merge: merge);
          continue;
        }
        try {
          final box = Hive.isBoxOpen(name)
              ? Hive.box(name)
              : await YomiHive.open(name);
          for (final kv in (e.value as Map).entries) {
            final k = '${kv.key}';
            // Chapter origins & preferred read sources are restored with DB ID mapping.
            if (name == 'yomihub_prefs' &&
                (k == 'mergedChapterOrigins' || k == 'mergedReadSource')) {
              continue;
            }
            if (_runtimeKeys.contains(k)) continue;
            if (merge && name == 'yomihub_prefs' && k == CategoryDisplayStore.key) {
              final curRaw = box.get(CategoryDisplayStore.key);
              final curItems = curRaw is Map && curRaw['items'] is Map
                  ? Map<String, dynamic>.from(curRaw['items'] as Map)
                  : <String, dynamic>{};
              final incRaw = kv.value;
              final incItems = incRaw is Map && incRaw['items'] is Map
                  ? Map<String, dynamic>.from(incRaw['items'] as Map)
                  : <String, dynamic>{};
              await box.put(CategoryDisplayStore.key, {
                'v': 1,
                'items': CategoryDisplayStore.merge(curItems, incItems),
              });
              continue;
            }
            if (merge && name == 'yomihub_prefs' && k == 'mergeGroups') {
              final curRaw = box.get('mergeGroups');
              final curGroups = curRaw is Map ? curRaw : const <String, dynamic>{};
              final incGroups =
                  kv.value is Map ? kv.value as Map : const <String, dynamic>{};
              await box.put(
                'mergeGroups',
                mergeExtensionGroups(
                  curGroups,
                  incGroups,
                  sourceIdMap: sourceIdMap,
                ),
              );
              continue;
            }
            await box.put(k, kv.value);
          }
          if (name == 'yomihub_booru') {
            BooruStore.instance.onRestored();
          }
          if (name == 'yomihub_bookshelf') {
            await BookshelfStore.instance.onRestored();
          }
        } catch (_) {}
      }
    }
  }
}
