import 'dart:async';

import 'package:mangayomi/utils/log/log_rate_limiter.dart';

/// YomiHub 0.5.7 (QA3): upper bound for one page/cover image request (connect
/// + headers, and then each gap between body chunks). Before this a page
/// whose host never answered (DNS blackholed, half-open socket) spun forever
/// in the reader: no error, no log, and "Thử lại" joined the same hung
/// in-flight request.
const Duration kImageLoadTimeout = Duration(seconds: 30);

/// YomiHub 0.7.5: shorter budget for cover/thumbnail grids so unreachable
/// hosts fail fast instead of stalling every card for the full reader timeout.
const Duration kCoverImageLoadTimeout = Duration(seconds: 12);

/// Shorter connect timeout so unreachable image CDNs fail fast instead of
/// stalling covers/pages for the full 30 s budget before tripping the breaker.
const Duration kImageConnectTimeout = Duration(seconds: 10);
const Duration kImageDegradedConnectTimeout = Duration(seconds: 6);
const Duration kCoverImageConnectTimeout = Duration(seconds: 6);
const Duration kCoverImageDegradedConnectTimeout = Duration(seconds: 4);

/// Extra slack the reader widgets wait on top of [kImageLoadTimeout] before
/// they give up on the image stream themselves (backstop only: the provider
/// normally reports the timeout first).
const Duration kImageLoadBackstop = Duration(seconds: 45);

/// 0.5.7 (P8F): once the page file is on disk, how long the reader waits for
/// it to be decoded and drawn before it shows "Không tải được ảnh này".
const Duration kImageDecodeBackstop = Duration(seconds: 30);

/// 0.6.2 (log 19/11/2026 20:58, SayHentai Kotatsu): ảnh qua cổng nội bộ
/// Kotatsu (`127.0.0.1/kotatsu/image`) có thể phải chờ giải Cloudflare cho CDN
/// (WebView, tới ~60–150 s) trước khi trả ảnh – hạn 30 s cắt ngang lúc đang giải
/// → "không phản hồi (qua cổng nội bộ)" rồi HTTP 403. Cổng nội bộ được chờ lâu hơn.
const Duration kImageLocalBridgeTimeout = Duration(seconds: 120);

/// True when [host] points at a local loopback bridge/proxy.
bool isLoopbackImageHost(String host) {
  final h = host.toLowerCase();
  return h.isEmpty || h == '127.0.0.1' || h == 'localhost' || h == '::1';
}

/// True when [host] is a synthetic extension-only fake local host (e.g.
/// `damconuong-cache.local`, `*-cache.local`, `*.cache.local`,
/// `*.extension.local`, `*.invalid`) that cannot be resolved via public DNS.
/// Ordinary mDNS LAN names like `nas.local` are intentionally not matched.
bool isFakeLocalImageHost(String host) {
  var h = host.trim().toLowerCase();
  while (h.endsWith('.')) {
    h = h.substring(0, h.length - 1);
  }
  if (h.isEmpty || isLoopbackImageHost(h)) return false;
  return h.endsWith('-cache.local') ||
      h.endsWith('.cache.local') ||
      h.endsWith('.extension.local') ||
      h.endsWith('.invalid');
}

/// True when [u] uses a synthetic host that only an extension runtime/bridge
/// can supply bytes for.
bool isExtensionOnlyImageUri(Uri u) => isFakeLocalImageHost(u.host);

/// Whether an expired on-disk image should be served immediately instead of
/// attempting a network fetch first.
bool shouldPreferStaleCache({
  required bool isHostBlocked,
  required bool isOffline,
  required bool isFakeLocalHost,
}) => isHostBlocked || isOffline || isFakeLocalHost;

/// Whether an expired cache file with valid decoded bytes should be retained on
/// disk until fresh bytes successfully replace it.
bool shouldKeepExpiredCacheFile({
  required bool isCover,
  required bool hasValidBytes,
}) => isCover && hasValidBytes;

/// Unwraps the target remote host from local proxy image URLs (`/kotatsu/image`,
/// `/yh_h2`, `/yh_hls`, `/yh_seg`, etc.), returning empty string if the inner
/// parameter was a relative path.
String effectiveImageHost(Uri u) {
  if (isLoopbackImageHost(u.host)) {
    for (final k in const ['page', 'u', 'url', 'src', 'target', 'img', 'image']) {
      final inner = u.queryParameters[k];
      if (inner == null || inner.isEmpty) continue;
      final ih = Uri.tryParse(inner)?.host ?? '';
      if (ih.isNotEmpty) return ih;
    }
    return '';
  }
  return u.host;
}

/// Connect timeout for an image request (null for loopback bridges or fake
/// extension-only hosts; shorter for covers and degraded hosts).
Duration? imageConnectTimeoutFor(
  Uri u, {
  int priorHostFailures = 0,
  bool isCover = false,
}) {
  if (isLoopbackImageHost(u.host) || isFakeLocalImageHost(u.host)) return null;
  if (isCover) {
    return priorHostFailures > 0
        ? kCoverImageDegradedConnectTimeout
        : kCoverImageConnectTimeout;
  }
  return priorHostFailures > 0
      ? kImageDegradedConnectTimeout
      : kImageConnectTimeout;
}

/// Hạn chờ cho một URL ảnh (cổng nội bộ Kotatsu được chờ lâu hơn; ảnh bìa
/// dùng hạn ngắn hơn ảnh trang đọc).
Duration imageTimeoutFor(Uri u, {bool isCover = false}) {
  final h = u.host.toLowerCase();
  final local = h == '127.0.0.1' || h == 'localhost' || h == '::1';
  if (local && u.path.startsWith('/kotatsu/')) return kImageLocalBridgeTimeout;
  return isCover ? kCoverImageLoadTimeout : kImageLoadTimeout;
}

/// Thrown when an image request exceeded [timeout].
class ImageLoadTimeoutException implements TimeoutException {
  ImageLoadTimeoutException(this.host, this.timeout, {this.phase = 'connect'});

  final String host;
  final String phase;
  final Duration timeout;

  @override
  Duration? get duration => timeout;

  @override
  String? get message => toString();

  @override
  String toString() =>
      'ImageLoadTimeout: $host không phản hồi sau ${timeout.inSeconds}s ($phase)';
}

/// Runs [f] with a deadline; throws [ImageLoadTimeoutException] on expiry.
/// (The underlying request is not cancellable, it is just no longer awaited.)
Future<T> withImageTimeout<T>(
  Future<T> f, {
  required String host,
  String phase = 'connect',
  Duration timeout = kImageLoadTimeout,
}) {
  return f.timeout(
    timeout,
    onTimeout: () => throw ImageLoadTimeoutException(host, timeout, phase: phase),
  );
}

/// Whether [e] is a timeout of any kind (ours, dart:async's, or its text).
bool isImageLoadTimeout(Object? e) {
  if (e == null) return false;
  if (e is TimeoutException) return true;
  final s = e.toString();
  return s.contains('ImageLoadTimeout') || s.contains('TimeoutException');
}

enum ImageLoadFailure { timeout, dns, tls, http, other }

/// Classifies an image-load error from its (possibly wrapped) text.
ImageLoadFailure classifyImageLoadError(Object? e) {
  if (e == null) return ImageLoadFailure.other;
  if (isImageLoadTimeout(e)) return ImageLoadFailure.timeout;
  final s = e.toString();
  if (RegExp(r'Failed host lookup|nodename nor servname|No address associated|unknown host|errno = 7\b', caseSensitive: false).hasMatch(s)) {
    return ImageLoadFailure.dns;
  }
  if (RegExp(r'HandshakeException|CERTIFICATE_VERIFY|TlsException', caseSensitive: false).hasMatch(s)) {
    return ImageLoadFailure.tls;
  }
  if (RegExp(r'HTTP \d{3}').hasMatch(s)) return ImageLoadFailure.http;
  return ImageLoadFailure.other;
}

/// First `host` found in [text] ('' when none).
String imageHostOf(String text) {
  final m = RegExp(r'(?:https?:)?//([^/\s:"\x27)]+)').firstMatch(text);
  if (m != null) return m.group(1)!;
  final h = RegExp(r"host(?:name)? '?([A-Za-z0-9.-]+\.[A-Za-z]{2,})").firstMatch(text);
  return h?.group(1) ?? '';
}

/// 0.6.0 (log 19/11/2026 00:44–00:45): images served through a local bridge
/// (Kotatsu `127.0.0.1:<port>/kotatsu/image?page=…`, HLS/chunk proxy `?u=…`)
/// were logged as "Không tải được ảnh từ 127.0.0.1". For the log, name the
/// real image server carried in the query instead.
String logImageHost(String url) {
  final u = Uri.tryParse(url);
  if (u == null) return imageHostOf(url);
  if (isLoopbackImageHost(u.host)) {
    final remote = effectiveImageHost(u);
    if (remote.isNotEmpty) return '$remote (qua cổng nội bộ)';
    final src = (u.queryParameters['source'] ?? '').trim();
    if (src.isNotEmpty) return 'nguồn $src (qua cổng nội bộ)';
    final path = u.path.isNotEmpty ? u.path : 'cổng nội bộ';
    return 'cổng nội bộ ($path)';
  }
  return u.host.isNotEmpty ? u.host : imageHostOf(url);
}

/// Short Vietnamese reason shown under "Không tải được ảnh này". [translate]
/// is `tr` in the app (identity in tests).
String describeImageLoadError(
  Object? e, {
  String host = '',
  Duration? timeout,
  String Function(String vi, Map<String, Object?>? args)? translate,
}) {
  String t(String vi, [Map<String, Object?>? a]) {
    if (translate != null) return translate(vi, a);
    var s = vi;
    a?.forEach((k, v) => s = s.replaceAll('{$k}', '$v'));
    return s;
  }

  final h = host.isNotEmpty ? host : imageHostOf(e?.toString() ?? '');
  final effectiveTimeout = timeout ??
      (e is ImageLoadTimeoutException ? e.timeout : kImageLoadTimeout);
  final args = {'host': h.isEmpty ? '?' : h, 'sec': effectiveTimeout.inSeconds};
  switch (classifyImageLoadError(e)) {
    case ImageLoadFailure.timeout:
      return t('Hết thời gian chờ ({sec} giây): máy chủ {host} không phản hồi', args);
    case ImageLoadFailure.dns:
      return t('Không phân giải được tên miền {host} (kiểm tra mạng/DNS)', args);
    case ImageLoadFailure.tls:
      return t('Lỗi chứng chỉ bảo mật khi kết nối {host}', args);
    case ImageLoadFailure.http:
      // 0.7.7: the code tells a dead server (522) from a refusal (403).
      final code = RegExp(r'HTTP (\d{3})').firstMatch('$e')?.group(1);
      return "${t('Máy chủ {host} từ chối hoặc trả lỗi', args)} (HTTP $code)";
    case ImageLoadFailure.other:
      return t('Lỗi mạng khi tải ảnh từ {host}', args);
  }
}

/// WARNING-to-log decision: at most one line per host per [window]; the rest
/// are counted into one summary line (built on [LogBurstAggregator]).
class ImageFailWarnLog {
  ImageFailWarnLog({
    required this.emit,
    this.window = const Duration(minutes: 1),
    this.useTimer = true,
  });

  final void Function(String line) emit;
  final Duration window;
  final bool useTimer;
  final Map<String, LogBurstAggregator> _perHost = {};

  void record(String host, Object? error, {DateTime? now}) {
    final h = host.isEmpty ? '?' : host;
    final agg = _perHost.putIfAbsent(
      h,
      () => LogBurstAggregator(
        emit: emit,
        window: window,
        useTimer: useTimer,
        summary: (n, hostCount, hosts) =>
            'Tải ảnh từ $h vẫn lỗi: thêm $n lần trong 1 phút qua',
      ),
    );
    if (_perHost.length > 100) _perHost.remove(_perHost.keys.first);
    agg.record(
      h,
      'Không tải được ảnh từ $h: ${describeImageLoadError(error, host: h)}',
      now: now,
    );
  }
}

/// YomiHub 0.6.7 (log 17 dòng 948: `cdn.donmai.us` lỗi 239 lần/phút, 0.6.5):
/// khi một máy chủ ảnh trả lỗi liên tục (403 Cloudflare, 503, hết giờ), lưới
/// bìa/thu nhỏ vẫn gửi hàng trăm yêu cầu mỗi phút – tốn pin, mạng và làm tràn
/// nhật ký. Sau [threshold] lần lỗi liên tiếp trong [window] mà không có lần
/// nào thành công, host bị "ngắt" [cooldown]: yêu cầu mới trả lỗi ngay. Một
/// lần tải thành công gỡ ngắt. Chỉ áp cho máy chủ mạng (không cổng nội bộ).
class ImageHostBreaker {
  ImageHostBreaker({
    this.threshold = 8,
    this.window = const Duration(seconds: 60),
    Duration? cooldown,
    List<Duration>? cooldownLadder,
    this.persistenceTtl = const Duration(hours: 6),
    this.maxPersistedCooldown = const Duration(minutes: 30),
    this.globalFailureHostThreshold = 3,
    this.globalFailureWindow = const Duration(seconds: 20),
    this.globalOutageGrace = const Duration(seconds: 30),
    bool Function()? isOnline,
    void Function(Map<String, dynamic> snapshot)? onChanged,
    DateTime Function()? clock,
  }) : cooldown = cooldown ?? const Duration(seconds: 30),
       cooldownLadder = cooldownLadder ??
           (cooldown != null
               ? <Duration>[cooldown]
               : const <Duration>[
                   Duration(seconds: 30),
                   Duration(minutes: 2),
                   Duration(minutes: 5),
                 ]),
       _isOnline = isOnline,
       _onChanged = onChanged,
       _now = clock ?? DateTime.now;

  final int threshold;
  final Duration window;
  final Duration cooldown;
  final List<Duration> cooldownLadder;
  final Duration persistenceTtl;
  final Duration maxPersistedCooldown;
  final int globalFailureHostThreshold;
  final Duration globalFailureWindow;
  final Duration globalOutageGrace;
  final bool Function()? _isOnline;
  final void Function(Map<String, dynamic> snapshot)? _onChanged;
  final DateTime Function() _now;
  final Map<
    String,
    ({int fails, DateTime first, DateTime? openUntil, int level, DateTime updatedAt})
  >
  _s = {};
  final Map<String, DateTime> _recentNetFailures = {};
  DateTime? _globalOutageUntil;

  static bool _exempt(String host) {
    final h = host.toLowerCase();
    return h.isEmpty ||
        h == '127.0.0.1' ||
        h == 'localhost' ||
        h == '::1' ||
        isFakeLocalImageHost(h);
  }

  /// True while connectivity reports offline or multiple distinct hosts failed
  /// with network errors (no HTTP response) in a short burst.
  bool get isOfflineOrOutage {
    if (_isOnline != null && !_isOnline()) return true;
    final until = _globalOutageUntil;
    if (until == null) return false;
    if (_now().isBefore(until)) return true;
    _globalOutageUntil = null;
    return false;
  }

  /// Confirms the network can reach remote HTTP servers, clearing any global
  /// outage suspicion (even for 4xx/5xx responses like 503 or 522).
  void noteHttpResponse(int? statusCode) {
    if (statusCode == null) return;
    _recentNetFailures.clear();
    _globalOutageUntil = null;
  }

  /// Còn bao lâu nữa host mới được thử lại (null = được gọi ngay).
  Duration? blockedFor(String host) {
    if (_exempt(host)) return null;
    final k = host.toLowerCase();
    final st = _s[k];
    final until = st?.openUntil;
    if (until == null) return null;
    final now = _now();
    final left = until.difference(now);
    if (left <= Duration.zero) {
      // hết thời gian ngắt: giữ bậc [level] để nếu thử lại vẫn lỗi thì tăng
      // thời gian ngắt lũy tiến (30s -> 2m -> 5m...).
      _s[k] = (
        fails: threshold - 1,
        first: now,
        openUntil: null,
        level: st?.level ?? 0,
        updatedAt: now,
      );
      return null;
    }
    return left;
  }

  /// Trả true khi lần lỗi này vừa làm host bị ngắt.
  bool fail(String host, {int? statusCode}) {
    if (_exempt(host)) return false;
    if (_isOnline != null && !_isOnline()) return false;
    final k = host.toLowerCase();
    final now = _now();
    if (statusCode != null) {
      noteHttpResponse(statusCode);
    } else {
      _recentNetFailures.removeWhere(
        (_, at) => now.difference(at) > globalFailureWindow,
      );
      final untilOutage = _globalOutageUntil;
      if (untilOutage != null && now.isBefore(untilOutage)) return false;
      _recentNetFailures[k] = now;
      if (globalFailureHostThreshold > 0 &&
          _recentNetFailures.length >= globalFailureHostThreshold) {
        _globalOutageUntil = now.add(globalOutageGrace);
        return false;
      }
    }
    final st = _s[k];
    // 0.6.7 (Codex REVIEW_CODE_067 – Cao): một yêu cầu đang bay từ trước khi
    // ngắt báo lỗi muộn không được đóng lại khoảng ngắt đang mở.
    final openUntil = st?.openUntil;
    if (openUntil != null && now.isBefore(openUntil)) return false;
    var fails = 1;
    var first = now;
    var level = st?.level ?? 0;
    if (st != null && st.openUntil == null && now.difference(st.first) <= window) {
      fails = st.fails + 1;
      first = st.first;
    } else if (st != null && st.openUntil == null && now.difference(st.first) > window) {
      level = 0;
    }
    if (fails >= threshold) {
      final idx = level < cooldownLadder.length ? level : cooldownLadder.length - 1;
      final dur = cooldownLadder[idx < 0 ? 0 : idx];
      final nextLevel = idx + 1;
      _s[k] = (
        fails: fails,
        first: first,
        openUntil: now.add(dur),
        level: nextLevel,
        updatedAt: now,
      );
      _onChanged?.call(exportState(now: now));
      return true;
    }
    _s[k] = (
      fails: fails,
      first: first,
      openUntil: null,
      level: level,
      updatedAt: now,
    );
    if (_s.length > 200) _s.remove(_s.keys.first);
    return false;
  }

  /// Recent failure count tracked for [host] (0 when healthy/expired).
  int failCountFor(String host) {
    if (_exempt(host)) return 0;
    final st = _s[host.toLowerCase()];
    if (st == null) return 0;
    if (_now().difference(st.first) > window) return 0;
    return st.fails;
  }

  /// Current backoff level (0 = healthy/never tripped, 1 = first trip, ...).
  int tripLevel(String host) => _s[host.toLowerCase()]?.level ?? 0;

  /// Backoff duration applied on the most recent trip for [host].
  Duration lastCooldownFor(String host) {
    final lvl = tripLevel(host);
    if (lvl <= 0 || cooldownLadder.isEmpty) return cooldown;
    final idx = (lvl - 1) < cooldownLadder.length
        ? (lvl - 1)
        : cooldownLadder.length - 1;
    return cooldownLadder[idx];
  }

  void success(String host) {
    _recentNetFailures.clear();
    _globalOutageUntil = null;
    final k = host.toLowerCase();
    final until = _s[k]?.openUntil;
    // một yêu cầu cũ thành công muộn không mở khoá host đang bị ngắt
    if (until != null && _now().isBefore(until)) return;
    final removed = _s.remove(k);
    if (removed != null && (removed.level > 0 || removed.openUntil != null)) {
      _onChanged?.call(exportState(now: _now()));
    }
  }

  /// Serializes degraded/tripped host states into a Hive/JSON-safe map:
  /// `host: [fails, firstMs, openUntilMsOr0, level, updatedAtMs]`.
  Map<String, dynamic> exportState({DateTime? now}) {
    final ref = now ?? _now();
    final out = <String, dynamic>{};
    for (final entry in _s.entries) {
      final st = entry.value;
      if (st.level <= 0 && st.openUntil == null) continue;
      if (ref.difference(st.updatedAt) >= persistenceTtl) continue;
      out[entry.key] = <int>[
        st.fails,
        st.first.millisecondsSinceEpoch,
        st.openUntil?.millisecondsSinceEpoch ?? 0,
        st.level,
        st.updatedAt.millisecondsSinceEpoch,
      ];
    }
    return out;
  }

  /// Restores persisted host states produced by [exportState], purging stale
  /// entries older than [persistenceTtl] and clamping future cooldowns against
  /// clock skew.
  int importState(Map<dynamic, dynamic> raw, {DateTime? now}) {
    final ref = now ?? _now();
    var loaded = 0;
    for (final entry in raw.entries) {
      final host = '${entry.key}'.trim().toLowerCase();
      if (_exempt(host)) continue;
      final v = entry.value;
      if (v is! List || v.length < 5) continue;
      final fails = v[0] is int ? v[0] as int : null;
      final firstMs = v[1] is int ? v[1] as int : null;
      final openMs = v[2] is int ? v[2] as int : null;
      final level = v[3] is int ? v[3] as int : null;
      final updatedMs = v[4] is int ? v[4] as int : null;
      if (fails == null ||
          firstMs == null ||
          openMs == null ||
          level == null ||
          updatedMs == null) {
        continue;
      }
      final updatedAt = DateTime.fromMillisecondsSinceEpoch(updatedMs);
      if (ref.difference(updatedAt) >= persistenceTtl) continue;
      if (updatedAt.isAfter(ref.add(const Duration(minutes: 5)))) continue;
      final rawOpenUntil =
          openMs > 0 ? DateTime.fromMillisecondsSinceEpoch(openMs) : null;
      if (rawOpenUntil != null && rawOpenUntil.isAfter(ref)) {
        final maxUntil = ref.add(maxPersistedCooldown);
        final clampedUntil =
            rawOpenUntil.isAfter(maxUntil) ? maxUntil : rawOpenUntil;
        final rawFirst = DateTime.fromMillisecondsSinceEpoch(firstMs);
        _s[host] = (
          fails: fails < threshold ? threshold : fails,
          first: rawFirst.isAfter(ref) ? ref : rawFirst,
          openUntil: clampedUntil,
          level: level < 1 ? 1 : level,
          updatedAt: updatedAt,
        );
        loaded++;
      } else if (level > 0) {
        // Cooldown expired while closed: allow one automatic retry probe,
        // keeping elevated level so an immediate failure re-trips right away.
        _s[host] = (
          fails: threshold > 1 ? threshold - 1 : 0,
          first: ref,
          openUntil: null,
          level: level,
          updatedAt: updatedAt,
        );
        loaded++;
      }
    }
    while (_s.length > 200) {
      _s.remove(_s.keys.first);
    }
    return loaded;
  }

  /// 0.6.7: chỉ lỗi phía máy chủ/kết nối mới tính cho bộ ngắt; 404/410/400 là
  /// lỗi của riêng ảnh đó.
  static bool countsAsHostFailure(int? status) =>
      status == null || status == 403 || status == 429 || (status >= 500 && status < 600);
}

final Set<String> _yomiFailedIconUrls = <String>{};

/// True if [url] has already failed to load as an extension/source icon in this
/// session so subsequent rebuilds render the fallback icon immediately.
bool isKnownFailedIconUrl(String url) {
  final clean = url.trim();
  return clean.isEmpty || _yomiFailedIconUrls.contains(clean);
}

/// Remembers a failed extension/source icon URL for the current session.
void markFailedIconUrl(String url) {
  final clean = url.trim();
  if (clean.isEmpty) return;
  if (_yomiFailedIconUrls.length > 2000) _yomiFailedIconUrls.clear();
  _yomiFailedIconUrls.add(clean);
}

void resetFailedIconUrlsForTest() => _yomiFailedIconUrls.clear();

/// True when an image URL or error message is a cosmetic icon/favicon/logo
/// failure (including Aidoku `/sources/icons/...` & `/icons/...` 404s).
bool isCosmeticIconFailure(String message) {
  final m = message.toLowerCase();
  return m.contains('/s2/favicons') ||
      m.contains('apple-touch-icon') ||
      m.contains('/icon.png') ||
      m.contains('/icon.webp') ||
      m.contains('/icon.svg') ||
      m.contains('/sources/icons/') ||
      m.contains('/icons/') ||
      m.contains('favicon.ico') ||
      m.contains('/favicon.png') ||
      m.contains('/favicon-') ||
      m.contains('ic_launcher.png') ||
      m.contains('/logo.png') ||
      m.contains('/logo.webp') ||
      m.contains('/logo.svg');
}
