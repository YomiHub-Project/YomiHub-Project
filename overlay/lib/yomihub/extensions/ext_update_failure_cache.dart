import 'package:mangayomi/models/source.dart';
import 'package:mangayomi/yomihub/prefs/yomi_prefs.dart';

/// Tracks failed automatic extension installs/updates keyed by extension
/// identity + target version so a persistently broken extension (e.g. a JS
/// script crashing during install or returning 404) is not retried endlessly
/// in the background until its version changes.
///
/// Non-network failures are persisted in [YomiPrefs]. Transient network /
/// timeout failures are tracked in memory for the current session only so
/// auto-update resumes cleanly after connectivity returns.
class YomiExtFailureCache {
  YomiExtFailureCache._();

  static const _prefsKey = 'extUpdateFailures076';
  static const int maxEntries = 500;
  static const int defaultMaxAutoAttempts = 1;

  static final Map<String, int> _sessionAttempts = <String, int>{};

  static String _norm(String? v) => (v ?? '').trim().toLowerCase();

  /// Returns true when version [a] is strictly newer than version [b].
  static bool isNewerVersion(String a, String b) {
    final p1 = _parseVersionParts(a);
    final p2 = _parseVersionParts(b);
    final len = p1.length > p2.length ? p1.length : p2.length;
    for (var i = 0; i < len; i++) {
      final v1 = i < p1.length ? p1[i] : 0;
      final v2 = i < p2.length ? p2[i] : 0;
      if (v1 != v2) return v1 > v2;
    }
    return false;
  }

  static List<int> _parseVersionParts(String raw) {
    final clean = raw
        .trim()
        .replaceFirst(RegExp(r'^[vV]'), '')
        .split(RegExp(r'[-+]'))
        .first;
    return clean.split('.').map((p) => int.tryParse(p) ?? 0).toList();
  }

  /// Target version being installed or updated for [source].
  static String targetVersionOf(Source source) {
    final installed = (source.version ?? '').trim();
    final latest = (source.versionLast ?? '').trim();
    if (latest.isNotEmpty && (installed.isEmpty || isNewerVersion(latest, installed))) {
      return latest;
    }
    return installed.isNotEmpty ? installed : latest;
  }

  /// Stable key identifying [source] across refreshes.
  static String keyOf(Source source, {String? repo}) {
    if (source.id != null) return 'id:${source.id}';
    final repoKey = _norm(repo ?? source.repo?.jsonUrl ?? source.repo?.name);
    return 'r=$repoKey|l=${_norm(source.lang)}|n=${_norm(source.name)}';
  }

  static String _entryId(String key, String version) => '$key@${version.trim()}';

  static Map<String, int> _persisted() {
    if (!YomiPrefs.isOpen) return <String, int>{};
    final raw = YomiPrefs.get<Map>(_prefsKey, const {});
    final out = <String, int>{};
    raw.forEach((k, v) {
      if (v is int && v > 0) out['$k'] = v;
    });
    return out;
  }

  static int attemptsForKey(String key, String version) {
    final id = _entryId(key, version);
    final mem = _sessionAttempts[id] ?? 0;
    final saved = _persisted()[id] ?? 0;
    return mem > saved ? mem : saved;
  }

  static bool isKeyBlocked(
    String key,
    String version, {
    int maxAttempts = defaultMaxAutoAttempts,
  }) =>
      version.trim().isNotEmpty &&
      attemptsForKey(key, version) >= maxAttempts;

  static bool shouldSkip(
    Source source, {
    String? repo,
    int maxAttempts = defaultMaxAutoAttempts,
  }) =>
      isKeyBlocked(
        keyOf(source, repo: repo),
        targetVersionOf(source),
        maxAttempts: maxAttempts,
      );

  static Future<void> recordKeyFailure(
    String key,
    String version, {
    bool isNetwork = false,
  }) async {
    final ver = version.trim();
    if (key.isEmpty || ver.isEmpty) return;
    final id = _entryId(key, ver);
    final next = attemptsForKey(key, ver) + 1;
    _sessionAttempts[id] = next;
    if (_sessionAttempts.length > maxEntries) {
      final oldest = _sessionAttempts.keys.first;
      _sessionAttempts.remove(oldest);
    }
    if (isNetwork || !YomiPrefs.isOpen) return;
    final saved = _persisted();
    saved[id] = next;
    if (saved.length > maxEntries) {
      final drop = saved.length - maxEntries;
      for (final k in saved.keys.take(drop).toList()) {
        saved.remove(k);
      }
    }
    await YomiPrefs.set(_prefsKey, saved);
  }

  static Future<void> recordFailure(
    Source source, {
    String? repo,
    bool isNetwork = false,
  }) =>
      recordKeyFailure(
        keyOf(source, repo: repo),
        targetVersionOf(source),
        isNetwork: isNetwork,
      );

  static Future<void> clearKey(String key, {String? version}) async {
    final prefix = version == null ? '$key@' : _entryId(key, version);
    bool match(String entry) =>
        version == null ? entry.startsWith(prefix) : entry == prefix;

    _sessionAttempts.removeWhere((k, _) => match(k));
    if (!YomiPrefs.isOpen) return;
    final saved = _persisted();
    final before = saved.length;
    saved.removeWhere((k, _) => match(k));
    if (saved.length != before) {
      await YomiPrefs.set(_prefsKey, saved);
    }
  }

  static Future<void> clear(Source source, {String? repo}) =>
      clearKey(keyOf(source, repo: repo));

  static void resetSessionForTest() => _sessionAttempts.clear();
}
