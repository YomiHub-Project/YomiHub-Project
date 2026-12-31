/// YomiHub 0.7.6 (Nhóm I): Per-host / per-source Cloudflare & HTTP 403 backoff
/// and consolidated logging for background requests.
///
/// Pure Dart (no Flutter / Hive / WebView imports) so both app code and unit
/// tests can use it with an injectable clock.
///
/// This module NEVER solves or bypasses CAPTCHA/Cloudflare challenges. It only
/// rests background retries during an active cooldown window, clears state on
/// solve or explicit manual retry, and rolls repeated identical errors into a
/// single consolidated log line with the repeat count.
class CfBlockDecision {
  const CfBlockDecision({
    required this.cooldown,
    required this.level,
    required this.isNewTrip,
    required this.shouldLog,
    required this.suppressedCount,
    required this.totalCount,
    this.logMessage,
  });

  /// Remaining cooldown duration (zero when not blocked).
  final Duration cooldown;

  /// Current backoff level (1-based after a block, 0 when healthy).
  final int level;

  /// True when this call started a new cooldown window (not suppressed).
  final bool isNewTrip;

  /// True when the caller should emit [logMessage].
  final bool shouldLog;

  /// Number of suppressed repeats pending since the last emitted log line.
  final int suppressedCount;

  /// Total Cloudflare/403 hits recorded since the last solve/clear.
  final int totalCount;

  /// Consolidated message to log when [shouldLog] is true.
  final String? logMessage;
}

class _CfBackoffEntry {
  int level = 0;
  DateTime? blockedUntil;
  Duration lastCooldown = Duration.zero;
  DateTime? firstLogAt;
  DateTime? lastLogAt;
  bool loggedFirst = false;
  int suppressedCount = 0;
  int totalCount = 0;
  String label = '';
  String baseMessage = '';
}

class CfBackoff {
  CfBackoff({
    List<Duration>? ladder,
    this.logWindow = const Duration(minutes: 1),
    this.maxEntries = 500,
    DateTime Function()? clock,
  }) : ladder = (ladder == null || ladder.isEmpty)
           ? defaultLadder
           : List<Duration>.unmodifiable(ladder),
       _now = clock ?? DateTime.now;

  /// Default exponential backoff steps: 1m → 2m → 5m → 10m → 30m (cap).
  static const List<Duration> defaultLadder = <Duration>[
    Duration(minutes: 1),
    Duration(minutes: 2),
    Duration(minutes: 5),
    Duration(minutes: 10),
    Duration(minutes: 30),
  ];

  /// Shared process-wide tracker used by YomiCf, MClient, Mihon bridge,
  /// LibraryUpdater, and silent cover fetches.
  static final CfBackoff instance = CfBackoff();

  /// For what the user is looking at. Kept apart: a cover refused in the
  /// background must not lock the user out of the check for half an hour.
  static final CfBackoff foreground = CfBackoff(
    ladder: const [Duration(minutes: 1)],
  );

  /// The site let us in, or the user asks again.
  static void clearBoth(String key) {
    instance.clear(key);
    foreground.clear(key);
  }

  /// Only a real challenge. A plain 403 can belong to a single title.
  static bool isChallengeError(Object? error) =>
      error != null && _cfMarkerRegex.hasMatch(error.toString());

  final List<Duration> ladder;
  final Duration logWindow;
  final int maxEntries;
  final DateTime Function() _now;
  final Map<String, _CfBackoffEntry> _entries = <String, _CfBackoffEntry>{};

  static final RegExp _cloudApiRegex = RegExp(
    r'(googleapis\.com|google drive|graph\.microsoft\.com|onedrive|dropboxapi\.com|đồng bộ đám mây)',
    caseSensitive: false,
  );

  static final RegExp _cfMarkerRegex = RegExp(
    r'(cloudflare|turnstile|cf_clearance|cf-mitigated|failed to bypass)',
    caseSensitive: false,
  );

  static final RegExp _http403Regex = RegExp(
    r'\b(http\s*(?:status|error)?\s*[:=]?\s*403|status(?:code)?\s*[:=]?\s*403|code\s*[:=]?\s*403|403\s+forbidden)\b',
    caseSensitive: false,
  );

  /// Normalizes a hostname or URL to a canonical host key (lowercased, without
  /// port, trailing dot, or leading `www.`).
  static String hostKey(String hostOrUrl) {
    final raw = hostOrUrl.trim();
    if (raw.isEmpty) return '';
    String host = raw;
    if (raw.contains('://')) {
      host = Uri.tryParse(raw)?.host ?? raw;
    } else if (raw.contains('/')) {
      host = Uri.tryParse('https://$raw')?.host ?? raw.split('/').first;
    } else if (raw.contains(':') && !raw.startsWith('[')) {
      host = raw.split(':').first;
    }
    host = host.trim().toLowerCase();
    while (host.endsWith('.')) {
      host = host.substring(0, host.length - 1);
    }
    if (host.startsWith('www.') && host.length > 4) {
      host = host.substring(4);
    }
    return host;
  }

  /// Canonical per-source key (prefers numeric extension id when available).
  static String sourceKey({int? id, String? name, String? lang}) {
    if (id != null) return 'src:id:$id';
    final n = (name ?? '').trim().toLowerCase();
    final l = (lang ?? '').trim().toLowerCase();
    if (n.isEmpty && l.isEmpty) return '';
    return 'src:$n|$l';
  }

  /// Returns true when [error] looks like a Cloudflare challenge or non-cloud-API
  /// HTTP 403 block.
  static bool isCloudflareError(Object? error) {
    if (error == null) return false;
    final text = error.toString();
    if (text.isEmpty) return false;
    if (_cfMarkerRegex.hasMatch(text)) return true;
    return _http403Regex.hasMatch(text) && !_cloudApiRegex.hasMatch(text);
  }

  /// Formats a cooldown duration in concise Vietnamese for logs.
  static String formatDurationVi(Duration d) {
    if (d.inMinutes >= 1) {
      return '${d.inMinutes} phút';
    }
    final secs = d.inSeconds < 1 ? 1 : d.inSeconds;
    return '$secs giây';
  }

  String _normKey(String key) {
    final trimmed = key.trim();
    if (trimmed.isEmpty) return '';
    if (trimmed.startsWith('src:')) return trimmed.toLowerCase();
    return hostKey(trimmed);
  }

  _CfBackoffEntry _getOrCreate(String normKey) {
    final existing = _entries[normKey];
    if (existing != null) return existing;
    while (_entries.length >= maxEntries && _entries.isNotEmpty) {
      _entries.remove(_entries.keys.first);
    }
    final created = _CfBackoffEntry();
    _entries[normKey] = created;
    return created;
  }

  String _baseMsgOf(String normKey, _CfBackoffEntry entry) {
    if (entry.baseMessage.isNotEmpty) return entry.baseMessage;
    final who = entry.label.isNotEmpty ? entry.label : normKey;
    return '[Cloudflare] $who đang bị chặn';
  }

  /// Remaining cooldown for [key], or null when not actively resting.
  ///
  /// When a cooldown expires, the entry's [levelOf] is preserved so an
  /// immediate repeat block escalates to the next exponential step.
  Duration? remainingCooldown(String key) {
    final k = _normKey(key);
    if (k.isEmpty) return null;
    final entry = _entries[k];
    final until = entry?.blockedUntil;
    if (entry == null || until == null) return null;
    final left = until.difference(_now());
    if (left <= Duration.zero) {
      entry.blockedUntil = null;
      return null;
    }
    return left;
  }

  bool isBlocked(String key) => remainingCooldown(key) != null;

  /// True when a background request (library update, silent cover fetch, etc.)
  /// should rest instead of hitting [key].
  bool shouldSkipBackground(String key) => isBlocked(key);

  /// Current backoff level (0 when healthy/cleared, 1..N after blocks).
  int levelOf(String key) {
    final k = _normKey(key);
    if (k.isEmpty) return 0;
    return _entries[k]?.level ?? 0;
  }

  /// Number of suppressed repeats not yet flushed into a summary line.
  int suppressedCountOf(String key) {
    final k = _normKey(key);
    if (k.isEmpty) return 0;
    return _entries[k]?.suppressedCount ?? 0;
  }

  /// Total blocks/suppressions counted since the last solve/clear.
  int totalCountOf(String key) {
    final k = _normKey(key);
    if (k.isEmpty) return 0;
    return _entries[k]?.totalCount ?? 0;
  }

  /// Duration applied on the most recent trip for [key].
  Duration lastCooldownFor(String key) {
    final k = _normKey(key);
    if (k.isEmpty) return Duration.zero;
    return _entries[k]?.lastCooldown ?? Duration.zero;
  }

  /// Checks whether a request for [key] may proceed.
  ///
  /// When [manual] is true (user explicitly tapped Retry / opened WebView),
  /// cooldown and backoff state for [key] are cleared immediately and `true`
  /// is returned.
  bool allowAttempt(String key, {bool manual = false}) {
    final k = _normKey(key);
    if (k.isEmpty) return true;
    if (manual) {
      clear(k);
      return true;
    }
    return !isBlocked(k);
  }

  /// Records a Cloudflare/403 block for [key].
  ///
  /// * While a cooldown window is already active, increments the suppressed
  ///   repeat counter without extending the cooldown (prevents late in-flight
  ///   failures from pushing the window forward).
  /// * When no cooldown is active (first block or probe after expiry),
  ///   escalates the backoff level exponentially up to `ladder.last`.
  /// * If [minLevel] is provided, ensures the escalated level is at least
  ///   [minLevel] (useful when a post-solve retry immediately hits Cloudflare
  ///   again after a stale cookie cleared the earlier state).
  CfBlockDecision recordBlock(
    String key, {
    String? label,
    String? message,
    int? minLevel,
  }) {
    final k = _normKey(key);
    if (k.isEmpty) {
      return const CfBlockDecision(
        cooldown: Duration.zero,
        level: 0,
        isNewTrip: false,
        shouldLog: false,
        suppressedCount: 0,
        totalCount: 0,
      );
    }

    final now = _now();
    final entry = _entries[k];
    if (entry != null && entry.blockedUntil != null && now.isBefore(entry.blockedUntil!)) {
      return recordSuppressed(k, label: label, message: message);
    }

    final e = _getOrCreate(k);
    if (label != null && label.trim().isNotEmpty) e.label = label.trim();
    if (message != null && message.trim().isNotEmpty) e.baseMessage = message.trim();

    var nextLevel = e.level + 1;
    if (minLevel != null && minLevel > nextLevel) nextLevel = minLevel;
    final idx = (nextLevel - 1).clamp(0, ladder.length - 1);
    final dur = ladder[idx];

    e.level = nextLevel;
    e.lastCooldown = dur;
    e.blockedUntil = now.add(dur);
    e.totalCount++;

    final base = _baseMsgOf(k, e);
    final durLabel = formatDurationVi(dur);
    final alreadyHasRestNote = base.contains('tạm nghỉ') || base.contains('tạm ngưng');
    final restSuffix = alreadyHasRestNote ? '' : ' (tạm nghỉ $durLabel)';

    bool shouldLog = false;
    String? logMessage;

    if (!e.loggedFirst) {
      e.loggedFirst = true;
      e.firstLogAt = now;
      e.lastLogAt = now;
      shouldLog = true;
      logMessage = '$base$restSuffix';
    } else if (e.suppressedCount > 0) {
      final rep = e.suppressedCount;
      e.suppressedCount = 0;
      e.lastLogAt = now;
      shouldLog = true;
      logMessage = '$base (đã lặp $rep lần, tạm nghỉ $durLabel)';
    } else if (e.lastLogAt == null || now.difference(e.lastLogAt!) >= logWindow) {
      e.lastLogAt = now;
      shouldLog = true;
      logMessage = '$base$restSuffix';
    } else {
      e.suppressedCount++;
    }

    return CfBlockDecision(
      cooldown: dur,
      level: e.level,
      isNewTrip: true,
      shouldLog: shouldLog,
      suppressedCount: e.suppressedCount,
      totalCount: e.totalCount,
      logMessage: logMessage,
    );
  }

  /// Records a suppressed hit while [key] is resting in cooldown.
  ///
  /// Emits one consolidated summary line when [logWindow] has elapsed since the
  /// last log for [key], including `(đã lặp N lần)`.
  CfBlockDecision recordSuppressed(
    String key, {
    String? label,
    String? message,
  }) {
    final k = _normKey(key);
    if (k.isEmpty) {
      return const CfBlockDecision(
        cooldown: Duration.zero,
        level: 0,
        isNewTrip: false,
        shouldLog: false,
        suppressedCount: 0,
        totalCount: 0,
      );
    }

    final now = _now();
    final e = _getOrCreate(k);
    if (label != null && label.trim().isNotEmpty) e.label = label.trim();
    if (message != null && message.trim().isNotEmpty) e.baseMessage = message.trim();

    e.suppressedCount++;
    e.totalCount++;

    final remaining = (e.blockedUntil != null && now.isBefore(e.blockedUntil!))
        ? e.blockedUntil!.difference(now)
        : Duration.zero;
    final base = _baseMsgOf(k, e);

    bool shouldLog = false;
    String? logMessage;

    if (!e.loggedFirst) {
      e.loggedFirst = true;
      e.firstLogAt = now;
      e.lastLogAt = now;
      shouldLog = true;
      logMessage = base;
    } else if (e.lastLogAt != null && now.difference(e.lastLogAt!) >= logWindow) {
      final rep = e.suppressedCount;
      e.suppressedCount = 0;
      e.lastLogAt = now;
      shouldLog = true;
      logMessage = '$base (đã lặp $rep lần)';
    }

    return CfBlockDecision(
      cooldown: remaining,
      level: e.level,
      isNewTrip: false,
      shouldLog: shouldLog,
      suppressedCount: e.suppressedCount,
      totalCount: e.totalCount,
      logMessage: logMessage,
    );
  }

  /// Flushes pending suppressed repeats for [key] into one consolidated line.
  /// Returns null when there are no pending repeats.
  String? flushSummary(String key) {
    final k = _normKey(key);
    if (k.isEmpty) return null;
    final e = _entries[k];
    if (e == null || e.suppressedCount <= 0) return null;
    final rep = e.suppressedCount;
    e.suppressedCount = 0;
    e.lastLogAt = _now();
    return '${_baseMsgOf(k, e)} (đã lặp $rep lần)';
  }

  /// Flushes pending suppressed repeats for all tracked keys.
  List<String> flushAllSummaries() {
    final out = <String>[];
    for (final k in List<String>.from(_entries.keys)) {
      final line = flushSummary(k);
      if (line != null) out.add(line);
    }
    return out;
  }

  /// Clears cooldown, backoff level, and repeat counters immediately once
  /// Cloudflare is solved / clearance cookie is obtained for [key].
  void markSolved(String key) => clear(key);

  /// Clears all backoff and log state for [key].
  void clear(String key) {
    final k = _normKey(key);
    if (k.isEmpty) return;
    _entries.remove(k);
  }

  /// Clears all tracked hosts and sources.
  void clearAll() => _entries.clear();
}
