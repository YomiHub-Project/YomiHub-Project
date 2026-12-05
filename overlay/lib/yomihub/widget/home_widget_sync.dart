import 'dart:convert';
import 'dart:io';

import 'package:flutter/services.dart';
import 'package:isar_community/isar.dart';
import 'package:mangayomi/main.dart' show isar;
import 'package:mangayomi/models/history.dart';
import 'package:mangayomi/models/manga.dart';
import 'package:mangayomi/utils/log/logger.dart';
import 'package:mangayomi/yomihub/i18n/yomi_tr.dart';

/// YomiHub 0.6.8 (YomiHub Update: "Widget Project") – keeps the Android
/// home-screen widget "Tiếp tục đọc / xem" (YomiWidget.kt) up to date with
/// the 3 most recent history entries. Pushed when the app goes to the
/// background (and once after start-up), never on the UI thread's hot path:
/// the history query is an async Isar query.
class YomiHomeWidget {
  YomiHomeWidget._();

  static const _ch = MethodChannel('com.yomihub/tools');
  static String _last = '';
  static const _tvBuild = bool.fromEnvironment('IS_TV_BUILD');

  static String _kind(ItemType t) => switch (t) {
        ItemType.manga => tr('Truyện'),
        ItemType.anime => tr('Phim'),
        ItemType.novel => tr('Tiểu thuyết'),
      };

  /// Builds the snapshot `[{title, sub}]` (newest first, max [max]).
  static Future<List<Map<String, String>>> snapshot({int max = 3}) async {
    final rows = await isar.historys.filter().idIsNotNull().sortByDateDesc().limit(max * 3).findAll();
    final out = <Map<String, String>>[];
    final seen = <int>{};
    for (final h in rows) {
      if (out.length >= max) break;
      await h.chapter.load();
      final ch = h.chapter.value;
      if (ch == null) continue;
      await ch.manga.load();
      final m = ch.manga.value;
      if (m == null || m.id == null || !seen.add(m.id!)) continue;
      out.add({
        'title': m.name ?? '',
        'sub': '${_kind(h.itemType)} • ${ch.name ?? ''}',
      });
    }
    return out;
  }

  /// Sends the snapshot to the widget when it changed. Android only; no-op
  /// on the TV build (no home-screen widgets there) and on other platforms.
  static Future<void> push() async {
    if (!Platform.isAndroid || _tvBuild) return;
    try {
      final json = jsonEncode(await snapshot());
      if (json == _last) return;
      _last = json;
      await _ch.invokeMethod('updateWidget', {'json': json});
    } catch (e) {
      AppLogger.logOnce('home-widget', '[Widget] Không cập nhật được widget Tiếp tục đọc/xem: $e',
          logLevel: LogLevel.warning);
    }
  }
}
