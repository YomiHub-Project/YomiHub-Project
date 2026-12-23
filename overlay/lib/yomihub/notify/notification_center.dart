// YomiHub 0.7.2 – "Thông báo" (chủ dự án 13/12/2026 16:34 + sheet "YomiHub Update"):
// một nút Thông báo (quả chuông) ngay dưới nút Thư viện; MỌI thông báo trong
// ứng dụng đi vào đây và không hiện ở chỗ khác (không còn toast/SnackBar
// đè lên phim, trình đọc hay màn hình khác).
//
// Ba cửa vào, tất cả về [YhNotificationCenter.add]:
//  * `botToast()` (eval/model/m_bridge.dart) – 119 lời gọi, cả toastError;
//  * [yhToastText] / [yhShowNotification] – thay `BotToast.showText` /
//    `BotToast.showNotification` gọi thẳng;
//  * [YhScaffoldMessenger] – chặn mọi `ScaffoldMessenger.of(ctx).showSnackBar`.
// Thanh chờ (BotToast.showLoading) vẫn giữ: đó là tiến trình, không phải
// thông báo.
import 'dart:async';

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:hive/hive.dart';
import 'package:mangayomi/router/router.dart';
import 'package:mangayomi/services/crash_report.dart' show redact;
import 'package:mangayomi/yomihub/i18n/yomi_tr.dart';
import 'package:mangayomi/utils/platform_utils.dart' show isTv;
import 'package:mangayomi/yomihub/perf/perf_watchdog.dart';
import 'package:mangayomi/yomihub/prefs/yomi_hive.dart';

enum YhNoticeKind { info, success, warning, error, cloudflare }

class YhNotice {
  YhNotice({
    required this.id,
    required this.time,
    required this.text,
    this.kind = YhNoticeKind.info,
    this.place = '',
    this.count = 1,
    this.read = false,
    this.actionLabel,
    this.actionRoute,
    this.actionExtra,
    this.action,
    this.slot,
  });

  final int id;
  DateTime time;
  final String text;
  final YhNoticeKind kind;

  /// Màn hình đang mở khi thông báo phát sinh (vd. `/animePlayerView`).
  final String place;
  int count;
  bool read;

  /// Nút hành động gốc của thông báo ("Giải Cloudflare", "Chi tiết", "Xem"…).
  final String? actionLabel;
  final String? actionRoute;
  final Map<String, dynamic>? actionExtra;

  /// Hành động chỉ có trong phiên hiện tại (không lưu qua lần mở app sau).
  final VoidCallback? action;

  /// Thông báo tiến độ: mục mới cùng [slot] thay mục cũ (không lưu lại).
  final String? slot;

  bool get hasAction =>
      actionLabel != null && (action != null || actionRoute != null);

  Map<String, dynamic> toJson() => {
    'id': id,
    't': time.millisecondsSinceEpoch,
    'x': text,
    'k': kind.index,
    'p': place,
    'c': count,
    'r': read,
    if (actionRoute != null) 'al': actionLabel,
    if (actionRoute != null) 'ar': actionRoute,
    if (actionRoute != null && actionExtra != null) 'ae': actionExtra,
  };

  static YhNotice? fromJson(Object? raw) {
    if (raw is! Map) return null;
    try {
      final k = (raw['k'] as num?)?.toInt() ?? 0;
      return YhNotice(
        id: (raw['id'] as num).toInt(),
        time: DateTime.fromMillisecondsSinceEpoch((raw['t'] as num).toInt()),
        text: '${raw['x'] ?? ''}',
        kind: YhNoticeKind
            .values[k.clamp(0, YhNoticeKind.values.length - 1).toInt()],
        place: '${raw['p'] ?? ''}',
        count: (raw['c'] as num?)?.toInt() ?? 1,
        read: raw['r'] == true,
        actionLabel: raw['al'] as String?,
        actionRoute: raw['ar'] as String?,
        actionExtra: raw['ae'] is Map
            ? Map<String, dynamic>.from(raw['ae'] as Map)
            : null,
      );
    } catch (_) {
      return null;
    }
  }
}

class YhNotificationCenter {
  YhNotificationCenter._();

  static const boxName = 'yomihub_notices';
  static const maxItems = 300;
  static const keepFor = Duration(days: 7);

  /// Gộp thông báo trùng nội dung phát sinh trong khoảng này thành 1 mục (×n).
  static const mergeWindow = Duration(seconds: 30);

  static final List<YhNotice> _items = [];
  static final ValueNotifier<int> unread = ValueNotifier<int>(0);
  static final ValueNotifier<int> revision = ValueNotifier<int>(0);
  static int _nextId = 1;
  static Box? _box;
  static Timer? _saveTimer;
  static bool _loading = false;

  /// Mục mới nhất trước.
  static List<YhNotice> get items => List.unmodifiable(_items);

  /// Đọc lại thông báo đã lưu (gọi một lần lúc khởi động; an toàn khi gọi lại).
  static Future<void> load() async {
    if (_box != null || _loading) return;
    _loading = true;
    try {
      _box = await YomiHive.open(boxName);
      final hasPending = _items.isNotEmpty;
      final raw = _box!.get('items');
      if (raw is List) {
        final restored = raw.map(YhNotice.fromJson).nonNulls.toList();
        var maxId = 0;
        for (final r in restored) {
          if (r.id > maxId) maxId = r.id;
        }
        // Renumber pre-load startup notices above restored IDs so persisted
        // history is never dropped on ID=1..N collision across restarts.
        final pending = <YhNotice>[
          for (final p in _items)
            YhNotice(
              id: ++maxId,
              time: p.time,
              text: p.text,
              kind: p.kind,
              place: p.place,
              count: p.count,
              read: p.read,
              actionLabel: p.actionLabel,
              actionRoute: p.actionRoute,
              actionExtra: p.actionExtra,
              action: p.action,
              slot: p.slot,
            ),
        ];
        _items
          ..clear()
          ..addAll(pending)
          ..addAll(restored);
      }
      for (final n in _items) {
        if (n.id >= _nextId) _nextId = n.id + 1;
      }
      _prune();
      if (hasPending && _box != null) {
        try {
          await _box!.put('items', _items.map((n) => n.toJson()).toList());
        } catch (_) {}
      }
      _changed(save: false);
    } catch (_) {
      // thông báo chỉ là tiện ích – lỗi đọc thì bắt đầu danh sách trống
    } finally {
      _loading = false;
    }
  }

  /// Ghi một thông báo. Trả về mục đã ghi (hoặc mục cũ đã gộp).
  static YhNotice add(
    String text, {
    YhNoticeKind kind = YhNoticeKind.info,
    String? actionLabel,
    String? actionRoute,
    Map<String, dynamic>? actionExtra,
    VoidCallback? action,
    String? slot,
    DateTime? now,
  }) {
    final clean = _clean(text);
    final t = now ?? DateTime.now();
    final place = YomiPerf.route;
    // 0.7.4: a library update reports once per title; 4,377 of them filled the
    // whole list and pushed every other notice out.
    if (slot != null) _items.removeWhere((n) => n.slot == slot);
    if (slot == null && _items.isNotEmpty) {
      final last = _items.first;
      if (last.text == clean &&
          last.kind == kind &&
          t.difference(last.time).abs() <= mergeWindow) {
        last
          ..count += 1
          ..time = t
          ..read = false;
        _changed();
        return last;
      }
    }
    final n = YhNotice(
      id: _nextId++,
      time: t,
      text: clean,
      kind: kind,
      place: place,
      actionLabel: actionLabel,
      actionRoute: actionRoute,
      actionExtra: actionExtra,
      action: action,
      slot: slot,
    );
    _items.insert(0, n);
    _prune();
    _changed();
    return n;
  }

  static void markRead(int id) {
    for (final n in _items) {
      if (n.id == id && !n.read) {
        n.read = true;
        _changed();
        return;
      }
    }
  }

  static void markAllRead() {
    var any = false;
    for (final n in _items) {
      if (!n.read) {
        n.read = true;
        any = true;
      }
    }
    if (any) _changed();
  }

  static void remove(int id) {
    _items.removeWhere((n) => n.id == id);
    _changed();
  }

  static void clear() {
    _items.clear();
    _changed();
  }

  /// Chỉ dùng trong test.
  @visibleForTesting
  static void resetForTest() {
    _items.clear();
    _nextId = 1;
    _box = null;
    _loading = false;
    _saveTimer?.cancel();
    _saveTimer = null;
    _changed(save: false);
  }

  static String _clean(String text) {
    var s = text.trim();
    try {
      s = redact(s);
    } catch (_) {}
    if (s.isEmpty) s = tr('(thông báo trống)');
    // Thông báo có thể là cả một ngoại lệ kèm stack: giữ đủ để đọc.
    return s.length > 600 ? '${s.substring(0, 600)}…' : s;
  }

  static void _prune() {
    final cutoff = DateTime.now().subtract(keepFor);
    _items.removeWhere((n) => n.time.isBefore(cutoff));
    if (_items.length > maxItems) {
      _items.removeRange(maxItems, _items.length);
    }
  }

  static void _changed({bool save = true}) {
    unread.value = _items.where((n) => !n.read).length;
    revision.value++;
    if (save) _scheduleSave();
  }

  static void _scheduleSave() {
    if (_box == null) return; // chưa mở kho lưu (test / trước khởi động): không hẹn giờ
    _saveTimer?.cancel();
    _saveTimer = Timer(const Duration(seconds: 2), () {
      final box = _box;
      if (box == null) return;
      unawaited(
        box
            .put('items', _items.map((n) => n.toJson()).toList())
            .catchError((_) {}),
      );
    });
  }

  /// Mở hành động gốc của [n].
  static void runAction(YhNotice n) {
    if (n.action != null) {
      n.action!();
      return;
    }
    final route = n.actionRoute;
    final ctx = navigatorKey.currentContext;
    if (route == null || ctx == null) return;
    ctx.push(route, extra: n.actionExtra);
  }
}

// ---------------------------------------------------------------------------
// Trích chữ từ widget (nội dung SnackBar / toast dựng bằng widget)
// ---------------------------------------------------------------------------

String yhWidgetText(Widget? w) {
  final parts = <String>[];
  void walk(Widget? x, int depth) {
    if (x == null || depth > 12) return;
    if (x is Text) {
      final s = x.data ?? x.textSpan?.toPlainText() ?? '';
      if (s.trim().isNotEmpty) parts.add(s.trim());
    } else if (x is RichText) {
      final s = x.text.toPlainText();
      if (s.trim().isNotEmpty) parts.add(s.trim());
    } else if (x is SelectableText) {
      final s = x.data ?? x.textSpan?.toPlainText() ?? '';
      if (s.trim().isNotEmpty) parts.add(s.trim());
    } else if (x is Flex) {
      for (final c in x.children) {
        walk(c, depth + 1);
      }
    } else if (x is Wrap) {
      for (final c in x.children) {
        walk(c, depth + 1);
      }
    } else if (x is Stack) {
      for (final c in x.children) {
        walk(c, depth + 1);
      }
    } else if (x is ListTile) {
      walk(x.title, depth + 1);
      walk(x.subtitle, depth + 1);
    } else if (x is SingleChildRenderObjectWidget) {
      walk(x.child, depth + 1);
    } else if (x is ProxyWidget) {
      walk(x.child, depth + 1);
    } else if (x is Container) {
      walk(x.child, depth + 1);
    } else if (x is DefaultTextStyle) {
      walk(x.child, depth + 1);
    }
  }

  walk(w, 0);
  return parts.join(' – ');
}

// ---------------------------------------------------------------------------
// Hàm bọc thay BotToast.showText / BotToast.showNotification
// ---------------------------------------------------------------------------

/// Thay `BotToast.showText(...)`: ghi vào Thông báo, không hiện đè.
/// Nhận các tham số cũ để không phải sửa nơi gọi; chỉ dùng [text].
void Function() yhToastText({
  required String text,
  Duration? duration,
  Alignment? align,
  bool? onlyOne,
  bool? crossPage,
  bool? clickClose,
  Color? contentColor,
  Color? backgroundColor,
  TextStyle? textStyle,
  BorderRadiusGeometry? borderRadius,
  EdgeInsetsGeometry? contentPadding,
  VoidCallback? onClose,
  YhNoticeKind kind = YhNoticeKind.info,
}) {
  YhNotificationCenter.add(text, kind: kind);
  return () {};
}

typedef YhToastBuilder = Widget Function(void Function() cancelFunc);

/// Thay `BotToast.showNotification(...)` gọi thẳng (sao lưu, khôi phục).
void Function() yhShowNotification({
  YhToastBuilder? title,
  YhToastBuilder? subtitle,
  YhToastBuilder? leading,
  YhToastBuilder? trailing,
  Duration? duration,
  Duration? animationDuration,
  Duration? animationReverseDuration,
  Object? backButtonBehavior,
  Alignment? align,
  bool? enableSlideOff,
  bool? onlyOne,
  bool? crossPage,
  Object? dismissDirections,
  YhNoticeKind kind = YhNoticeKind.info,
}) {
  void noop() {}
  final text = [
    if (title != null) yhWidgetText(title(noop)),
    if (subtitle != null) yhWidgetText(subtitle(noop)),
  ].where((s) => s.isNotEmpty).join(' – ');
  YhNotificationCenter.add(text, kind: kind);
  return noop;
}

// ---------------------------------------------------------------------------
// Chặn SnackBar
// ---------------------------------------------------------------------------

/// Đặt trong `MaterialApp.builder` (gần màn hình hơn ScaffoldMessenger của
/// MaterialApp) nên mọi `ScaffoldMessenger.of(context).showSnackBar(...)`
/// đi qua đây: nội dung + nút hành động được ghi vào Thông báo, còn SnackBar
/// hiển thị là một khung trong suốt đóng ngay (người gọi vẫn nhận controller
/// hợp lệ để `.closed` hoạt động như cũ).
class YhScaffoldMessenger extends ScaffoldMessenger {
  const YhScaffoldMessenger({super.key, required super.child});

  @override
  ScaffoldMessengerState createState() => _YhScaffoldMessengerState();
}

class _YhScaffoldMessengerState extends ScaffoldMessengerState {
  @override
  ScaffoldFeatureController<SnackBar, SnackBarClosedReason> showSnackBar(
    SnackBar snackBar, {
    AnimationStyle? snackBarAnimationStyle,
  }) {
    final act = snackBar.action;
    final color = snackBar.backgroundColor;
    final isError =
        color != null &&
        color.r > 0.6 &&
        color.g < 0.45 &&
        color.b < 0.45; // nền đỏ = lỗi
    YhNotificationCenter.add(
      yhWidgetText(snackBar.content),
      kind: isError ? YhNoticeKind.error : YhNoticeKind.info,
      actionLabel: act?.label,
      action: act?.onPressed,
    );
    final c = super.showSnackBar(
      const SnackBar(
        content: SizedBox.shrink(),
        duration: Duration(milliseconds: 1),
        backgroundColor: Colors.transparent,
        elevation: 0,
        behavior: SnackBarBehavior.floating,
        padding: EdgeInsets.zero,
        width: 1,
        dismissDirection: DismissDirection.none,
      ),
      snackBarAnimationStyle: AnimationStyle.noAnimation,
    );
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) removeCurrentSnackBar(reason: SnackBarClosedReason.remove);
    });
    return c;
  }
}

// ---------------------------------------------------------------------------
// Nút chuông + màn hình Thông báo
// ---------------------------------------------------------------------------

/// Biểu tượng chuông có huy hiệu số thông báo chưa đọc.
class YhNoticeBell extends StatelessWidget {
  const YhNoticeBell({super.key, this.selected = false});
  final bool selected;

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<int>(
      valueListenable: YhNotificationCenter.unread,
      builder: (context, n, _) {
        final icon = Icon(
          n > 0
              ? (selected
                    ? Icons.notifications_active
                    : Icons.notifications_active_outlined)
              : (selected ? Icons.notifications : Icons.notifications_none),
        );
        if (n <= 0) return icon;
        return Badge(label: Text(n > 99 ? '99+' : '$n'), child: icon);
      },
    );
  }
}

class YhNotificationsScreen extends StatefulWidget {
  const YhNotificationsScreen({super.key});

  @override
  State<YhNotificationsScreen> createState() => _YhNotificationsScreenState();
}

class _YhNotificationsScreenState extends State<YhNotificationsScreen> {
  YhNoticeKind? _filter;

  @override
  void initState() {
    super.initState();
    unawaited(YhNotificationCenter.load());
  }

  static IconData _icon(YhNoticeKind k) => switch (k) {
    YhNoticeKind.info => Icons.info_outline,
    YhNoticeKind.success => Icons.check_circle_outline,
    YhNoticeKind.warning => Icons.warning_amber_rounded,
    YhNoticeKind.error => Icons.error_outline,
    YhNoticeKind.cloudflare => Icons.shield_outlined,
  };

  static Color _color(BuildContext c, YhNoticeKind k) => switch (k) {
    YhNoticeKind.error => Theme.of(c).colorScheme.error,
    YhNoticeKind.warning || YhNoticeKind.cloudflare => Colors.orange,
    YhNoticeKind.success => Colors.green,
    YhNoticeKind.info => Theme.of(c).colorScheme.primary,
  };

  static String _ago(DateTime t) {
    final d = DateTime.now().difference(t);
    if (d.inSeconds < 60) return tr('vừa xong');
    if (d.inMinutes < 60) return tr('{p0} phút trước', {'p0': d.inMinutes});
    if (d.inHours < 24) return tr('{p0} giờ trước', {'p0': d.inHours});
    return '${t.day.toString().padLeft(2, '0')}/${t.month.toString().padLeft(2, '0')} '
        '${t.hour.toString().padLeft(2, '0')}:${t.minute.toString().padLeft(2, '0')}';
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(tr('Thông báo')),
        actions: [
          IconButton(
            tooltip: tr('Đánh dấu tất cả đã đọc'),
            icon: const Icon(Icons.done_all),
            onPressed: YhNotificationCenter.markAllRead,
          ),
          IconButton(
            tooltip: tr('Báo cáo lỗi'),
            icon: const Icon(Icons.bug_report_outlined),
            onPressed: () => context.push('/errorReports'),
          ),
          IconButton(
            tooltip: tr('Xoá tất cả thông báo'),
            icon: const Icon(Icons.delete_sweep_outlined),
            onPressed: () async {
              final ok = await showDialog<bool>(
                context: context,
                builder: (c) => AlertDialog(
                  title: Text(tr('Xoá tất cả thông báo')),
                  content: Text(tr('Xoá toàn bộ danh sách thông báo?')),
                  actions: [
                    TextButton(
                      onPressed: () => Navigator.pop(c, false),
                      child: Text(tr('Huỷ')),
                    ),
                    FilledButton(
                      onPressed: () => Navigator.pop(c, true),
                      child: Text(tr('Xoá')),
                    ),
                  ],
                ),
              );
              if (ok == true) YhNotificationCenter.clear();
            },
          ),
        ],
      ),
      body: ValueListenableBuilder<int>(
        valueListenable: YhNotificationCenter.revision,
        builder: (context, _, _) {
          final all = YhNotificationCenter.items;
          final list = _filter == null
              ? all
              : all.where((n) => n.kind == _filter).toList();
          return Column(
            children: [
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                child: Row(
                  children: [
                    for (final f in <YhNoticeKind?>[
                      null,
                      YhNoticeKind.error,
                      YhNoticeKind.warning,
                      YhNoticeKind.info,
                    ])
                      Padding(
                        padding: const EdgeInsets.only(right: 6),
                        child: FilterChip(
                          autofocus: isTv && f == null,
                          label: Text(switch (f) {
                            null => tr('Tất cả ({p0})', {'p0': all.length}),
                            YhNoticeKind.error => tr('Lỗi'),
                            YhNoticeKind.warning => tr('Cảnh báo'),
                            _ => tr('Thông tin'),
                          }),
                          selected: _filter == f,
                          onSelected: (_) => setState(() => _filter = f),
                        ),
                      ),
                  ],
                ),
              ),
              Expanded(
                child: list.isEmpty
                    ? Center(
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const Icon(Icons.notifications_none, size: 56),
                            const SizedBox(height: 8),
                            Text(tr('Chưa có thông báo nào')),
                          ],
                        ),
                      )
                    : ListView.separated(
                        itemCount: list.length,
                        separatorBuilder: (_, _) => const Divider(height: 1),
                        itemBuilder: (context, i) {
                          final n = list[i];
                          final color = _color(context, n.kind);
                          return Dismissible(
                            key: ValueKey('yhn${n.id}'),
                            onDismissed: (_) =>
                                YhNotificationCenter.remove(n.id),
                            child: ListTile(
                              leading: Icon(_icon(n.kind), color: color),
                              title: Text(
                                n.count > 1 ? '${n.text}  ×${n.count}' : n.text,
                                style: TextStyle(
                                  fontWeight: n.read
                                      ? FontWeight.normal
                                      : FontWeight.w600,
                                ),
                              ),
                              subtitle: Text(
                                [
                                  _ago(n.time),
                                  if (n.place.isNotEmpty) n.place,
                                ].join(' · '),
                              ),
                              trailing: n.hasAction
                                  ? TextButton(
                                      onPressed: () {
                                        YhNotificationCenter.markRead(n.id);
                                        YhNotificationCenter.runAction(n);
                                      },
                                      child: Text(n.actionLabel!),
                                    )
                                  : null,
                              onTap: () {
                                YhNotificationCenter.markRead(n.id);
                              },
                            ),
                          );
                        },
                      ),
              ),
            ],
          );
        },
      ),
    );
  }

  @override
  void dispose() {
    // rời màn hình = đã xem hết
    YhNotificationCenter.markAllRead();
    super.dispose();
  }
}
