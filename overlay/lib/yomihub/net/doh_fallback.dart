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
import 'dart:io';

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

  /// Thay cho kiểm thử: (host) → IP qua DoH.
  static Future<List<String>> Function(String host) dohLookup =
      (h) => DoHResolver.resolve(h);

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
    final v4 = [
      for (final ip in ips)
        if (InternetAddress.tryParse(ip)?.type == InternetAddressType.IPv4) ip,
    ];
    final use = v4.isNotEmpty ? v4 : ips;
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
    final ips = _blocked[uri.host.toLowerCase()];
    final target = (ips == null || ips.isEmpty)
        ? uri.host
        : ips[(_rr++) % ips.length];
    final port = uri.hasPort ? uri.port : (uri.scheme == 'https' ? 443 : 80);
    if (uri.scheme == 'https') {
      // Không proxy + https: HttpClient cần socket đã TLS.
      final task = await Socket.startConnect(target, port);
      final secured = task.socket.then<Socket>(
        (s) => SecureSocket.secure(s, host: uri.host),
      );
      return ConnectionTask.fromSocket(secured, task.cancel);
    }
    return Socket.startConnect(target, port);
  }

  /// Chỉ cho kiểm thử.
  static void resetForTest() {
    _blocked.clear();
    _okUntil.clear();
    _inflight.clear();
    systemLookup = (h) =>
        InternetAddress.lookup(h).timeout(const Duration(seconds: 6));
    dohLookup = (h) => DoHResolver.resolve(h);
  }

  /// Chỉ cho kiểm thử.
  static void markBlockedForTest(String host, List<String> ips) =>
      _blocked[host.toLowerCase()] = ips;
}
