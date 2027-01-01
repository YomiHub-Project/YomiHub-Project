import 'package:mangayomi/yomihub/i18n/yomi_tr.dart';
import 'dart:async';

import 'package:flutter/foundation.dart' show visibleForTesting;
import 'package:mangayomi/utils/log/logger.dart';
import 'package:mangayomi/yomihub/prefs/yomi_prefs.dart';

/// YomiHub 0.6.8 – remembers extension repositories that keep answering
/// 404/410/451 so they are not re-downloaded (and re-warned) at every start.
///
/// Log 04–05/12/2026: the four `m2k3a/mangayomi-extensions` indexes (repo
/// deleted upstream) were fetched and warned about in every session – 6
/// sessions × 4 warnings. After [skipAfter] consecutive "gone" answers a repo
/// is skipped for [recheckEvery]; then it is tried once more (it may have
/// come back), and any successful load clears it.
class YomiDeadRepos {
  YomiDeadRepos._();

  static const _key = 'deadRepos068';
  static const skipAfter = 2;
  static const recheckEvery = Duration(days: 3);
  static const autoDisableAfter = Duration(days: 7);
  static const invalidFormatCode = -1;
  static const _lastDeadLogKey = '__lastDeadLogAt__';
  static const _autoDisablePromptedKey = '__autoDisabledPrompted__';
  static Future<void> _writeLock = Future.value();

  static Future<T> _serialized<T>(Future<T> Function() fn) {
    final next = _writeLock.then((_) => fn());
    _writeLock = next.then((_) {}, onError: (_) {});
    return next;
  }

  static Map<String, dynamic> _all() {
    final v = YomiPrefs.get<Map>(_key, const {});
    return v.map((k, val) => MapEntry('$k', val));
  }

  /// Number of consecutive failures recorded for [url].
  static int strikes(String url) {
    final e = _all()[url];
    return e is List && e.isNotEmpty && e[0] is int ? e[0] as int : 0;
  }

  /// Recorded status code (HTTP 404/410/451 or [invalidFormatCode]) for [url].
  static int? codeOf(String url) {
    final e = _all()[url];
    return e is List && e.length >= 3 && e[2] is int ? e[2] as int : null;
  }

  /// True when [url] has failed [skipAfter]+ times in a row and was last
  /// checked less than [recheckEvery] ago.
  static bool shouldSkip(String url, {DateTime? now}) {
    final e = _all()[url];
    if (e is! List || e.length < 2) return false;
    final n = e[0] is int ? e[0] as int : 0;
    final at = e[1] is int ? DateTime.fromMillisecondsSinceEpoch(e[1] as int) : null;
    if (n < skipAfter || at == null) return false;
    return (now ?? DateTime.now()).difference(at) < recheckEvery;
  }

  static Future<void> markGone(String url, int code, {DateTime? now}) =>
      _serialized(() async {
        final ts = (now ?? DateTime.now()).millisecondsSinceEpoch;
        final all = _all();
        final prev = all[url];
        final prevN = prev is List && prev.isNotEmpty && prev[0] is int ? prev[0] as int : 0;
        final prevAt = prev is List && prev.length >= 2 && prev[1] is int ? prev[1] as int : null;
        final firstSeen = prev is List && prev.length >= 4 && prev[3] is int
            ? prev[3] as int
            : (prevAt ?? ts);
        all[url] = [prevN + 1, ts, code, firstSeen];
        await YomiPrefs.set(_key, all);
      });

  /// Records a repeated invalid/unsupported repository index format so it is
  /// temporarily skipped alongside gone (404/410/451) repositories.
  static Future<void> markInvalid(String url, {DateTime? now}) =>
      markGone(url, invalidFormatCode, now: now);

  static Future<void> markAlive(String url) => _serialized(() async {
        final clean = url.trim();
        _loggedThisSession.remove(clean);
        _skippedInvalidThisSession.remove(clean);
        final all = _all();
        var changed = all.remove(url) != null;
        final prompted = all[_autoDisablePromptedKey];
        if (prompted is List && prompted.contains(clean)) {
          all[_autoDisablePromptedKey] = prompted.where((u) => '$u' != clean).toList();
          changed = true;
        }
        if (changed) await YomiPrefs.set(_key, all);
      });

  static final Set<String> _loggedThisSession = {};
  static final Set<String> _removalSuggestedThisSession = {};
  static final Set<String> _skippedInvalidThisSession = {};
  static bool _invalidSkipSummaryLogged = false;

  /// Number of distinct invalid-format repositories skipped during this session.
  static int get skippedInvalidCountThisSession =>
      _skippedInvalidThisSession.length;

  /// Metadata about a tracked dead/invalid repository, or null if not recorded.
  static ({
    int strikes,
    DateTime? lastChecked,
    int? code,
    bool isInvalid,
    bool isGone,
  })? entryOf(String url) {
    final e = _all()[url];
    if (e is! List || e.isEmpty) return null;
    final n = e[0] is int ? e[0] as int : 0;
    final at = e.length >= 2 && e[1] is int
        ? DateTime.fromMillisecondsSinceEpoch(e[1] as int)
        : null;
    final code = e.length >= 3 && e[2] is int ? e[2] as int : null;
    final isInvalid = code == invalidFormatCode;
    return (
      strikes: n,
      lastChecked: at,
      code: code,
      isInvalid: isInvalid,
      isGone: !isInvalid && code != null,
    );
  }

  /// Short UI hint for Extensions Repo screen when [url] is persistently dead or invalid.
  static String? uiStatusHint(String url) {
    final info = entryOf(url);
    if (info == null || info.strikes < skipAfter) return null;
    if (info.isInvalid) {
      return tr('Chỉ mục kho lỗi định dạng ({p0} lần) – nên kiểm tra hoặc xoá', {'p0': info.strikes});
    }
    final codeText = info.code != null ? 'HTTP ${info.code}' : '404';
    return tr('Kho không còn tồn tại ({p0}, {p1} lần) – nên xoá', {'p0': codeText, 'p1': info.strikes});
  }

  static const _lastHintKey = '__lastHintAt__';
  static const removalHintEvery = Duration(days: 1);
  static DateTime? _lastHintMem;
  static DateTime? _lastDeadLogMem;

  /// Persistent once-per-24h gate shared by gone-repo 404 warnings and skip
  /// summaries so dead repositories never emit more than 1 log line/day.
  static bool consumeDailyDeadLog({DateTime? now}) {
    final current = now ?? DateTime.now();
    DateTime? last = _lastDeadLogMem;
    int? persistedMs;
    if (YomiPrefs.isOpen) {
      final raw = _all()[_lastDeadLogKey];
      if (raw is int) {
        persistedMs = raw;
        final persisted = DateTime.fromMillisecondsSinceEpoch(raw);
        if (last == null || persisted.isAfter(last)) last = persisted;
      }
    }
    if (last != null && current.difference(last) < removalHintEvery) {
      if (YomiPrefs.isOpen &&
          (persistedMs == null || persistedMs < last.millisecondsSinceEpoch)) {
        final all = _all();
        all[_lastDeadLogKey] = last.millisecondsSinceEpoch;
        unawaited(YomiPrefs.set(_key, all));
      }
      return false;
    }
    _lastDeadLogMem = current;
    if (YomiPrefs.isOpen) {
      // 0.7.3: ghi ngay (Hive cập nhật bộ nhớ đồng bộ trong put, chỉ phần ghi
      // đĩa là bất đồng bộ) – hàng đợi _serialized trước đây hoãn ghi nên lần
      // gọi kế tiếp (mở lại app nhanh / test r1-L) vẫn thấy chưa có mốc → 2 dòng.
      final all = _all();
      all[_lastDeadLogKey] = current.millisecondsSinceEpoch;
      unawaited(YomiPrefs.set(_key, all));
    }
    return true;
  }

  /// First failure timestamp recorded for [url], or null if unseen.
  static DateTime? firstSeenOf(String url) {
    final e = _all()[url];
    if (e is! List) return null;
    if (e.length >= 4 && e[3] is int) {
      return DateTime.fromMillisecondsSinceEpoch(e[3] as int);
    }
    if (e.length >= 2 && e[1] is int) {
      return DateTime.fromMillisecondsSinceEpoch(e[1] as int);
    }
    return null;
  }

  /// True when [url] has continuously returned gone (404/410/451) for at least
  /// [after] (default 7 days) and has not yet been prompted for auto-disable.
  static bool isEligibleForAutoDisable(
    String url, {
    DateTime? now,
    Duration after = autoDisableAfter,
  }) {
    final info = entryOf(url);
    if (info == null || !info.isGone || info.strikes < skipAfter) return false;
    final since = firstSeenOf(url);
    if (since == null) return false;
    if ((now ?? DateTime.now()).difference(since) < after) return false;
    final clean = url.trim();
    final raw = _all()[_autoDisablePromptedKey];
    if (raw is List && raw.any((u) => '$u' == clean)) return false;
    return true;
  }

  static List<String> candidatesForAutoDisable(
    Iterable<String> urls, {
    DateTime? now,
    Duration after = autoDisableAfter,
  }) =>
      [
        for (final u in urls)
          if (u.trim().isNotEmpty &&
              isEligibleForAutoDisable(u.trim(), now: now, after: after))
            u.trim(),
      ];

  static Future<void> markAutoDisablePrompted(Iterable<String> urls) =>
      _serialized(() async {
        final all = _all();
        final set = <String>{
          for (final u in (all[_autoDisablePromptedKey] as List? ?? const []))
            '$u',
          for (final u in urls)
            if (u.trim().isNotEmpty) u.trim(),
        };
        all[_autoDisablePromptedKey] = set.toList();
        await YomiPrefs.set(_key, all);
      });

  /// Returns true for repository URLs known to be permanently deleted upstream
  /// (e.g. m2k3a mangayomi-extensions) so default/discovery lists exclude them.
  static bool isKnownRetiredRepoUrl(String? url) {
    final s = (url ?? '').trim().toLowerCase();
    if (s.isEmpty) return false;
    return s.contains('m2k3a/mangayomi-extensions') ||
        s.contains('m2k3a.github.io/mangayomi-extensions');
  }

  static final Set<String> _loggedKeys = _loggedThisSession;

  /// Marks [url] as already logged in the current session, returning true
  /// only for the first call per [url].
  static bool markLoggedOnce(String url) {
    if (_loggedKeys.length > 2000) _loggedKeys.clear();
    return _loggedKeys.add(url.trim());
  }

  /// Returns true at most once per session and per 24h cycle when at least
  /// one URL in [urls] has not already been logged by [YomiDeadRepos] in this
  /// session (used by manual repo refresh to avoid repeating dead-repo warnings).
  static bool shouldLogDeadCheckSummary(
    Iterable<String> urls, {
    DateTime? now,
  }) {
    final hasNew = urls.any(
      (u) => u.trim().isNotEmpty && !_loggedThisSession.contains(u.trim()),
    );
    if (!hasNew) return false;
    if (!_loggedThisSession.add('__manual_dead_check__')) return false;
    return consumeDailyDeadLog(now: now);
  }

  static bool _canSuggestRemovalToday(DateTime now) {
    DateTime? last = _lastHintMem;
    if (YomiPrefs.isOpen) {
      final raw = _all()[_lastHintKey];
      if (raw is int) {
        last = DateTime.fromMillisecondsSinceEpoch(raw);
      } else {
        last = null;
      }
    }
    if (last != null && now.difference(last) < removalHintEvery) {
      return false;
    }
    _lastHintMem = now;
    if (YomiPrefs.isOpen) {
      final all = _all();
      all[_lastHintKey] = now.millisecondsSinceEpoch;
      YomiPrefs.set(_key, all);
    }
    return true;
  }

  /// Suggests deleting persistently dead/invalid repositories at most once per day.
  static void suggestRemovalOnce(String url, {bool? invalid, DateTime? now}) {
    final clean = url.trim();
    if (_removalSuggestedThisSession.length > 2000) {
      _removalSuggestedThisSession.clear();
    }
    if (!_removalSuggestedThisSession.add(clean)) return;
    // 0.7.1: tối đa 1 dòng nhật ký/kho/phiên (yh_070_log_dedup): nếu cảnh báo
    // 404/định dạng của kho này đã ghi trong phiên thì không ghi thêm dòng gợi
    // ý – cảnh báo đó đã nói "xoá kho…" và màn Kho tiện ích hiện nhãn cam.
    if (!markLoggedOnce(clean)) return;
    if (!_canSuggestRemovalToday(now ?? DateTime.now())) return;
    final isInvalid = invalid ?? (codeOf(clean) == invalidFormatCode);
    AppLogger.logOnce(
      'repo-remove-suggest:$clean',
      isInvalid
          ? '[Kho tiện ích] Gợi ý xoá kho $clean – chỉ mục không hợp lệ lặp lại nhiều lần (Duyệt › Kho tiện ích › Xoá).'
          : '[Kho tiện ích] Gợi ý xoá kho $clean – kho đã ngừng/404 (${strikes(clean)} lần, vẫn kiểm tra lại mỗi 3 ngày).',
      logLevel: LogLevel.info,
      always: true,
    );
  }

  /// Logs a skipped dead/invalid repository at most once per session.
  ///
  /// Invalid-format repositories collapse to a single summary INFO log line per
  /// session across all skipped invalid repos so multi-repo setups (e.g.
  /// Suwayomi / broken JSON repos) do not flood the log.
  static void logSkipOnce(String url, {bool? invalid}) {
    final clean = url.trim();
    final isInvalid = invalid ?? (codeOf(clean) == invalidFormatCode);
    if (!markLoggedOnce(clean)) return;
    if (isInvalid) {
      _skippedInvalidThisSession.add(clean);
      if (_invalidSkipSummaryLogged) return;
      _invalidSkipSummaryLogged = true;
      AppLogger.logOnce(
        'repo-dead-skip-invalid-session',
        '[Kho tiện ích] Bỏ qua kho $clean – đã trả về chỉ mục không hợp lệ ${strikes(clean)} lần liên tiếp '
        '(sẽ thử lại sau 3 ngày; các kho lỗi chỉ mục khác trong phiên cũng được bỏ qua tự động). Xoá kho trong Duyệt › Kho tiện ích nếu không dùng nữa.',
        logLevel: LogLevel.info,
        always: true,
      );
      return;
    }
    AppLogger.logOnce(
      'repo-dead-skip:$clean',
      '[Kho tiện ích] Bỏ qua kho $clean – đã báo không tồn tại ${strikes(clean)} lần liên tiếp '
      '(sẽ thử lại sau 3 ngày). Xoá kho trong Duyệt › Kho tiện ích nếu không dùng nữa.',
      logLevel: LogLevel.info,
      always: true,
    );
  }

  @visibleForTesting
  static void resetSessionLogsForTest() {
    _loggedThisSession.clear();
    _removalSuggestedThisSession.clear();
    _skippedInvalidThisSession.clear();
    _invalidSkipSummaryLogged = false;
    _lastHintMem = null;
    _lastDeadLogMem = null;
  }

  /// Repos currently being skipped (for the Extension repos screen).
  static List<String> skipped({DateTime? now}) =>
      _all().keys.where((u) => shouldSkip(u, now: now)).toList();

  /// Logs at most one INFO summary line per session across all dead/skipped
  /// repositories (e.g. multiple dead m2k3a endpoints on startup).
  static void logGoneSummaryOnce(String url, {bool? invalid, DateTime? now}) {
    final clean = url.trim();
    final isInvalid = invalid ?? (codeOf(clean) == invalidFormatCode);
    // 0.7.2 (hợp nhất bản vá I/06 + L/04): vẫn đếm kho sai định dạng bị bỏ qua.
    if (isInvalid) _skippedInvalidThisSession.add(clean);
    if (!markLoggedOnce(clean)) return;
    if (!_loggedThisSession.add('__dead_skip_summary__')) return;
    final current = now ?? DateTime.now();
    if (!consumeDailyDeadLog(now: current)) return;
    final allSkipped = skipped(now: current);
    final urls = allSkipped.contains(clean)
        ? allSkipped
        : [clean, ...allSkipped];
    final msg = urls.length <= 1
        ? (isInvalid
              ? '[Kho tiện ích] Bỏ qua kho $clean – đã trả về chỉ mục không hợp lệ ${strikes(clean)} lần liên tiếp '
                    '(sẽ thử lại sau 3 ngày). Xoá kho trong Duyệt › Kho tiện ích nếu không dùng nữa.'
              : '[Kho tiện ích] Bỏ qua kho $clean – đã báo không tồn tại ${strikes(clean)} lần liên tiếp '
                    '(sẽ thử lại sau 3 ngày). Xoá kho trong Duyệt › Kho tiện ích nếu không dùng nữa.')
        : '[Kho tiện ích] Bỏ qua ${urls.length} kho không còn hoạt động${urls.any((u) => codeOf(u) == invalidFormatCode) ? ' hoặc trả về chỉ mục không hợp lệ' : ''} trong phiên này '
              '(${urls.map((u) {
                final uri = Uri.tryParse(u);
                return uri != null && uri.host.isNotEmpty ? '${uri.host}${uri.path}' : u;
              }).join(', ')}) – sẽ thử lại sau 3 ngày. Xoá kho trong Duyệt › Kho tiện ích nếu không dùng nữa.';
    AppLogger.logOnce(
      'repo-dead-skip:__summary__',
      msg,
      logLevel: LogLevel.info,
      always: true,
    );
  }
}
