// YomiHub 0.7.1 – dự phòng DNS-over-HTTPS cho luồng phim.
//
// Kiểm thử Note 9 13/12/2026 13:05: "[Vietsub] Tập 1179" (Đảo Hải Tặc) không
// phát: `tcp: Failed to resolve hostname a.kvp726.com`. Trên máy dựng:
// `nslookup a.kvp726.com` qua router (DNS nhà mạng) → Non-existent domain,
// còn DoH Cloudflare/Google trả CNAME → vn3.abfedgecanme.com → 85.149.x.x.
// Nhà mạng chặn tên miền phim bằng DNS; mpv/ffmpeg chỉ dùng DNS hệ thống.
// Proxy HLS nội bộ (127.0.0.1/yh_hls, /yh_seg) dùng lớp này: thử DNS hệ thống
// trước, hỏng thì phân giải qua DoH (DoHResolver – IP bootstrap, không vòng
// DNS) rồi nối thẳng bằng IP, TLS vẫn dùng đúng tên miền (SNI + chứng chỉ).
import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:mangayomi/services/http/doh/doh_providers.dart';
import 'package:mangayomi/services/http/doh/doh_resolver.dart';
import 'package:mangayomi/utils/log/logger.dart';
import 'package:mangayomi/yomihub/vpn/vpn_state.dart';

class YomiDohFallback {
  YomiDohFallback._();

  static final Map<String, List<String>> _blocked = {};
  static final Map<String, DateTime> _okUntil = {};
  static final Map<String, Future<List<String>?>> _inflight = {};
  static int _rr = 0;

  /// Thay cho kiểm thử: (host) → danh sách IP của DNS hệ thống (ném khi lỗi).
  static Future<List<InternetAddress>> Function(String host) systemLookup =
      (h) => InternetAddress.lookup(h).timeout(const Duration(seconds: 6));

  /// Thay cho kiểm thử: (host) → IP qua DoH (mặc định hỏi cả A và AAAA).
  static Future<List<String>> Function(String host) dohLookup =
      _defaultDohLookup;

  /// Thay cho kiểm thử: truy vấn một loại bản ghi DNS qua DoH (`'A'`/`'AAAA'`).
  static Future<List<String>> Function(String host, String recordType)
  dohRecordLookup = _queryDoHRecord;

  /// Thay cho kiểm thử: nâng socket TCP thành socket TLS.
  static Future<Socket> Function(Socket socket, String host) secureSocket =
      (s, host) => SecureSocket.secure(s, host: host);

  static final HttpClient _dohClient = HttpClient()
    ..connectionTimeout = const Duration(seconds: 5)
    ..idleTimeout = const Duration(seconds: 30);

  static void _destroyQuietly(Socket? s) {
    if (s == null) return;
    try {
      s.destroy();
    } catch (_) {}
  }

  static Future<List<String>> _defaultDohLookup(String h) async {
    final results = await Future.wait<List<String>>([
      DoHResolver.resolve(h).catchError((_) => const <String>[]),
      dohRecordLookup(h, 'AAAA').catchError((_) => const <String>[]),
    ]);
    return [...results[0], ...results[1]];
  }

  static Future<List<String>> _queryDoHRecord(
    String host,
    String recordType,
  ) async {
    final wantV6 = recordType == 'AAAA';
    for (final provider in const [
      DoHProviders.cloudflare,
      DoHProviders.google,
    ]) {
      HttpClientRequest? req;
      final timer = Timer(const Duration(seconds: 5), () {
        try {
          req?.abort();
        } catch (_) {}
      });
      try {
        final base = Uri.parse(provider.url);
        final uri = base.replace(
          queryParameters: {'name': host, 'type': recordType},
        );
        final r = await _dohClient
            .getUrl(uri)
            .timeout(const Duration(seconds: 5));
        req = r;
        r.headers.set('Accept', 'application/dns-json');
        r.headers.set('User-Agent', 'YomiHub/1.0');
        final res = await r.close().timeout(const Duration(seconds: 5));
        if (res.statusCode != 200) {
          await res.drain<void>().timeout(const Duration(seconds: 5));
          continue;
        }
        final body = await utf8
            .decodeStream(res)
            .timeout(const Duration(seconds: 5));
        final json = jsonDecode(body);
        if (json is! Map) return const [];
        final answers = json['Answer'];
        if (answers is! List) return const [];
        final out = <String>[];
        for (final answer in answers) {
          if (answer is! Map) continue;
          final data = answer['data'];
          if (data is! String) continue;
          final parsed = InternetAddress.tryParse(data);
          if (parsed == null) continue;
          if (wantV6
              ? parsed.type == InternetAddressType.IPv6
              : parsed.type == InternetAddressType.IPv4) {
            out.add(data);
          }
        }
        return out;
      } catch (_) {
        try {
          req?.abort();
        } catch (_) {}
      } finally {
        timer.cancel();
      }
    }
    return const [];
  }

  /// Đã biết [host] bị chặn DNS (đã có IP DoH).
  static bool isBlocked(String host) => _blocked.containsKey(host.toLowerCase());

  /// IP DoH khi DNS hệ thống KHÔNG phân giải được [host] nhưng DoH được;
  /// `null` khi DNS hệ thống vẫn tốt, host là IP, hoặc DoH cũng không được.
  /// Kết quả được nhớ (tốt: 10 phút; chặn: đến khi app tắt). Không ném.
  static Future<List<String>?> ipsIfBlocked(String host) {
    final h = host.toLowerCase().trim();
    if (h.isEmpty || InternetAddress.tryParse(h) != null || h == 'localhost') {
      return Future.value(null);
    }
    final b = _blocked[h];
    if (b != null) return Future.value(b);
    final ok = _okUntil[h];
    if (ok != null && ok.isAfter(DateTime.now())) return Future.value(null);
    // Lưu ý: callback của whenComplete KHÔNG được trả về chính Future này
    // (`() => _inflight.remove(h)` trả Future → tự chờ chính nó → treo).
    return _inflight[h] ??= _check(h).whenComplete(() {
      _inflight.remove(h);
    });
  }

  static Future<List<String>?> _check(String h) async {
    try {
      final r = await systemLookup(h);
      if (r.isNotEmpty) {
        _okUntil[h] = DateTime.now().add(const Duration(minutes: 10));
        return null;
      }
    } catch (_) {}
    List<String> ips;
    try {
      ips = await dohLookup(h);
    } catch (_) {
      ips = const [];
    }
    final v4 = <String>[];
    final v6 = <String>[];
    final seen = <String>{};
    for (final ip in ips) {
      if (!seen.add(ip)) continue;
      final type = InternetAddress.tryParse(ip)?.type;
      if (type == InternetAddressType.IPv4) {
        v4.add(ip);
      } else if (type == InternetAddressType.IPv6) {
        v6.add(ip);
      }
    }
    final use = [...v4, ...v6];
    if (use.isEmpty) return null;
    _blocked[h] = use;
    AppLogger.logOnce(
      'doh-fallback:$h',
      '[Mạng] DNS của nhà mạng không phân giải được $h (thường là chặn tên miền) – YomiHub tự dùng DNS-over-HTTPS (${use.first}) để phát',
      logLevel: LogLevel.warning,
    );
    return use;
  }

  /// HttpClient nối bằng IP DoH cho host bị chặn (TLS theo tên miền thật).
  /// Đi qua proxy VPN/Tor của app nếu đang bật (DNS khi đó do proxy lo).
  static final HttpClient client = HttpClient()
    ..connectionTimeout = const Duration(seconds: 20)
    ..idleTimeout = const Duration(seconds: 30)
    ..findProxy = (uri) {
      final active = YomiVpnState.activeProxy();
      if (active != null && active.isNotEmpty) {
        final u = Uri.tryParse(active);
        if (u != null && u.host.isNotEmpty && u.port > 0) {
          return 'PROXY ${u.host}:${u.port}';
        }
      }
      return 'DIRECT';
    }
    ..connectionFactory = connect;

  /// `connectionFactory` – công khai để kiểm thử.
  static Future<ConnectionTask<Socket>> connect(
    Uri uri,
    String? proxyHost,
    int? proxyPort,
  ) async {
    if (proxyHost != null && proxyPort != null) {
      // Có proxy: HttpClient tự CONNECT + TLS qua proxy.
      return Socket.startConnect(proxyHost, proxyPort);
    }
    final host = uri.host.toLowerCase();
    final ips = _blocked[host];
    final port = uri.hasPort ? uri.port : (uri.scheme == 'https' ? 443 : 80);
    return _open(
      uri.host,
      host,
      ips,
      port,
      tls: uri.scheme == 'https',
    );
  }

  /// The address that answered last, by host.
  static final Map<String, String> _good = {};

  /// Wait before the next address is tried beside the ones still open.
  static const _stagger = Duration(milliseconds: 300);

  /// 0.7.5: a film host had 13 addresses and some were dead. One address was
  /// tried for 20 seconds, so the film never opened. Now the next address
  /// starts after [_stagger] and the first one that answers (and finishes TLS
  /// for HTTPS) is kept.
  static Future<ConnectionTask<Socket>> _open(
    String name,
    String host,
    List<String>? ips,
    int port, {
    bool tls = false,
  }) async {
    if (ips == null || ips.isEmpty) {
      final task = await Socket.startConnect(name, port);
      if (!tls) return task;
      Socket? rawSocket;
      var cancelled = false;
      final secured = task.socket.then<Socket>((s) async {
        if (cancelled) {
          _destroyQuietly(s);
          throw const SocketException('Connection cancelled');
        }
        rawSocket = s;
        try {
          final sec = await secureSocket(s, name);
          rawSocket = null;
          if (cancelled) {
            _destroyQuietly(sec);
            if (!identical(sec, s)) _destroyQuietly(s);
            throw const SocketException('Connection cancelled');
          }
          return sec;
        } catch (_) {
          rawSocket = null;
          _destroyQuietly(s);
          rethrow;
        }
      });
      return ConnectionTask.fromSocket(secured, () {
        cancelled = true;
        task.cancel();
        final raw = rawSocket;
        rawSocket = null;
        _destroyQuietly(raw);
      });
    }
    final start = _rr++ % ips.length;
    final good = _good[host];
    final order = <String>{
      if (good != null && ips.contains(good)) good,
      for (var i = 0; i < ips.length; i++) ips[(start + i) % ips.length],
    }.toList();
    final won = Completer<Socket>();
    final open = <ConnectionTask<Socket>>[];
    final handshaking = <Socket>{};
    Timer? timer;
    var next = 0;
    var failed = 0;
    var cancelled = false;

    void stop() {
      timer?.cancel();
      for (final t in open.toList()) {
        t.cancel();
      }
      open.clear();
      for (final s in handshaking.toList()) {
        _destroyQuietly(s);
      }
      handshaking.clear();
    }

    late void Function() tryNext;

    Future<void> one(String ip) async {
      ConnectionTask<Socket>? task;
      Socket? raw;
      try {
        task = await Socket.startConnect(ip, port);
        if (won.isCompleted || cancelled) {
          task.socket.then(_destroyQuietly, onError: (_) {});
          task.cancel();
          return;
        }
        open.add(task);
        raw = await task.socket;
        open.remove(task);
        if (won.isCompleted || cancelled) {
          _destroyQuietly(raw);
          return;
        }
        Socket ready = raw;
        if (tls) {
          handshaking.add(raw);
          try {
            ready = await secureSocket(raw, name);
          } finally {
            handshaking.remove(raw);
          }
          if (won.isCompleted || cancelled) {
            _destroyQuietly(ready);
            if (!identical(ready, raw)) _destroyQuietly(raw);
            return;
          }
        }
        if (identical(_blocked[host], ips)) {
          _good[host] = ip;
        }
        won.complete(ready);
        stop();
      } catch (e, st) {
        if (task != null) open.remove(task);
        if (raw != null) {
          handshaking.remove(raw);
          _destroyQuietly(raw);
        }
        if (won.isCompleted || cancelled) return;
        if (++failed == order.length) {
          timer?.cancel();
          // The addresses may be old: ask again at the next request.
          if (identical(_blocked[host], ips)) {
            _blocked.remove(host);
            final curGood = _good[host];
            if (curGood != null && ips.contains(curGood)) {
              _good.remove(host);
            }
          }
          won.completeError(e, st);
        } else {
          tryNext();
        }
      }
    }

    tryNext = () {
      timer?.cancel();
      if (won.isCompleted || cancelled || next >= order.length) return;
      final ip = order[next++];
      if (next < order.length) timer = Timer(_stagger, tryNext);
      unawaited(one(ip));
    };
    tryNext();
    return ConnectionTask.fromSocket(won.future, () {
      cancelled = true;
      if (!won.isCompleted) {
        won.completeError(const SocketException('Connection cancelled'));
      }
      stop();
    });
  }

  /// Chỉ cho kiểm thử.
  static void resetForTest() {
    _blocked.clear();
    _good.clear();
    _okUntil.clear();
    _inflight.clear();
    systemLookup = (h) =>
        InternetAddress.lookup(h).timeout(const Duration(seconds: 6));
    dohLookup = _defaultDohLookup;
    dohRecordLookup = _queryDoHRecord;
    secureSocket = (s, host) => SecureSocket.secure(s, host: host);
  }

  /// Chỉ cho kiểm thử.
  static void markBlockedForTest(String host, List<String> ips) =>
      _blocked[host.toLowerCase()] = ips;

  /// Chỉ cho kiểm thử.
  static String? goodForTest(String host) => _good[host.toLowerCase()];
}
