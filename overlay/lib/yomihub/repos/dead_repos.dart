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
  static const invalidFormatCode = -1;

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

  static Future<void> markGone(String url, int code, {DateTime? now}) async {
    final all = _all();
    final n = strikes(url) + 1;
    all[url] = [n, (now ?? DateTime.now()).millisecondsSinceEpoch, code];
    await YomiPrefs.set(_key, all);
  }

  /// Records a repeated invalid/unsupported repository index format so it is
  /// temporarily skipped alongside gone (404/410/451) repositories.
  static Future<void> markInvalid(String url, {DateTime? now}) =>
      markGone(url, invalidFormatCode, now: now);

  static Future<void> markAlive(String url) async {
    final all = _all();
    if (all.remove(url) != null) await YomiPrefs.set(_key, all);
  }

  /// Repos currently being skipped (for the Extension repos screen).
  static List<String> skipped({DateTime? now}) =>
      _all().keys.where((u) => shouldSkip(u, now: now)).toList();
}
