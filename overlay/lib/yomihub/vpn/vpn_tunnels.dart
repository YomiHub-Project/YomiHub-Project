import 'package:mangayomi/utils/log/logger.dart';
import 'package:mangayomi/yomihub/prefs/yomi_hive.dart';
import 'package:mangayomi/yomihub/i18n/yomi_tr.dart';
import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:hive/hive.dart';
import 'package:http/http.dart' as http;
import 'package:mangayomi/yomihub/vpn/win/win_vpn.dart';
import 'package:yomihub_plugin_vpn/yomihub_plugin_vpn.dart';

export 'package:yomihub_plugin_vpn/yomihub_plugin_vpn.dart'
    show
        TunnelType,
        TunnelTypeName,
        VpnGateServer,
        VpnProfile,
        WarpResume,
        WgHealth,
        WgResume,
        XrayLinks,
        countryFlag,
        vpnCountries,
        warpResume,
        wgHealth,
        wgResume;

/// Profiles, VPN Gate, country choice and the active tunnel.
class YomiTunnels extends ChangeNotifier {
  YomiTunnels._();
  static final instance = YomiTunnels._();
  static final _channel = VpnChannel('yomihub/tunnels');
  static final _vpnChannel = VpnChannel('yomihub/vpn');
  Box? _box;

  List<VpnProfile> profiles = [];
  String country = '';
  String? activeId;

  /// idle / connecting / connected / error / disconnected
  String _state = 'idle';
  String get state => _state;
  set state(String v) {
    // 0.2.3: a tunnel that drops / fails is an error in the app log
    if (v == 'error' && _state != 'error') {
      yomiLogVpnError('Đường hầm VPN chuyển sang trạng thái lỗi', _error);
    }
    _state = v;
  }

  String? _error;
  String? get error => _error;
  set error(String? v) {
    if (v != null && v.isNotEmpty && v != _error) yomiLogVpnError('Đường hầm VPN', v);
    _error = v;
  }
  String traffic = '';
  List<VpnGateServer>? vpnGate;
  DateTime? vpnGateAt;

  /// Route the in-app browser / WebViews through the Xray proxy.
  bool xrayBrowser = true;
  String? _prevProxy;
  bool? _prevProxyEnabled;

  /// Set by YomiVpnService: the outside-apps scope ("VPN & DNS").
  static Future<List<String>> Function()? bypassProvider;
  static Future<String> Function(String conf)? wireguardScope;

  bool get supported => Platform.isAndroid || Platform.isWindows;
  VpnProfile? get active =>
      profiles.where((p) => p.id == activeId).firstOrNull;

  Future<void> init() async {
    if (_box != null) return;
    try {
      _box = await YomiHive.open('yomihub_vpn');
    } catch (_) {
      return;
    }
    final raw = _box!.get('profiles', defaultValue: '[]') as String;
    try {
      profiles = (jsonDecode(raw) as List)
          .map((e) => VpnProfile.fromJson(Map<String, dynamic>.from(e as Map)))
          .toList();
    } catch (_) {}
    country = _box!.get('country', defaultValue: '') as String;
    xrayBrowser = _box!.get('xrayBrowser', defaultValue: true) as bool;
    await _seedPresets();
    if (!supported) return;
    _channel.setMethodCallHandler((call) async {
      switch (call.method) {
        case 'ovpnState':
          final s = '${call.arguments}';
          state = switch (s) {
            'connected' => 'connected',
            'disconnected' || 'idle' => activeId == null ? 'idle' : 'disconnected',
            'error' || 'denied' => 'error',
            _ => 'connecting',
          };
          if (s == 'denied') error = tr('Bạn chưa cho phép YomiHub tạo VPN');
          if (state == 'disconnected' || state == 'error') {
            // The OpenVPN process stopped: show the reason from its log.
            unawaited(_explainOvpnFailure());
          }
          notifyListeners();
        case 'ovpnTraffic':
          final m = Map<String, dynamic>.from(call.arguments as Map);
          traffic = '⏱ ${_elapsed('${m['duration'] ?? ''}')} ↓ ${_bytes(m['in'])} ↑ ${_bytes(m['out'])}';
          notifyListeners();
        case 'wgState':
          // V8: "UP" only means the interface exists; "connected" waits for
          // a handshake (_awaitWgHandshake).
          if (call.arguments == true) {
            if (_wgVerified && active?.type == TunnelType.wireguard) state = 'connected';
          } else if (active?.type == TunnelType.wireguard && state != 'connecting') {
            state = 'disconnected';
          }
          notifyListeners();
      }
      return null;
    });
    if (Platform.isAndroid) unawaited(_resumeWireGuard());
  }

  bool _wgVerified = false;
  static const _wgLimit = Duration(seconds: 15);

  /// V7: adopt / remove the WireGuard tunnel that is already running.
  Future<void> _resumeWireGuard() async {
    Map st;
    try {
      st = Map<String, dynamic>.from(await _channel.invokeMethod('wgStatus') as Map);
    } catch (_) {
      return;
    }
    final saved = _box?.get('activeWireGuard') as String?;
    switch (wgResume(
      nativeUp: st['up'] == true,
      savedId: saved,
      wireguardIds: profiles.where((p) => p.type == TunnelType.wireguard).map((p) => p.id),
    )) {
      case WgResume.adopt:
        activeId = saved;
        state = 'connecting';
        notifyListeners();
        if (await _awaitWgHandshake()) {
          _wgVerified = true;
          state = 'connected';
          AppLogger.log('[VPN] Mở lại YomiHub: WireGuard "${active?.name}" vẫn đang chạy – đã đồng bộ trạng thái',
              logLevel: LogLevel.info, always: true);
          notifyListeners();
        } else {
          await _failWireGuard(active?.name ?? '');
        }
      case WgResume.orphan:
        try {
          await _channel.invokeMethod('wgDown');
        } catch (_) {}
        await _box?.delete('activeWireGuard');
        AppLogger.log('[VPN] Đã gỡ đường hầm WireGuard mồ côi (không rõ hồ sơ) còn chạy từ phiên trước',
            logLevel: LogLevel.warning);
      case WgResume.clearSaved:
        await _box?.delete('activeWireGuard');
      case WgResume.none:
        break;
    }
  }

  /// V8: wait up to [_wgLimit] for a WireGuard handshake, nudging traffic
  /// through the tunnel so the first handshake is sent.
  Future<bool> _awaitWgHandshake() async {
    final sw = Stopwatch()..start();
    unawaited(_pokeTunnel());
    var tick = 0;
    while (true) {
      await Future<void>.delayed(const Duration(seconds: 1));
      Map st;
      try {
        st = Map<String, dynamic>.from(await _channel.invokeMethod('wgStatus') as Map);
      } catch (_) {
        return true; // native side without wgStatus: do not block
      }
      if (st['up'] != true) return false;
      final h = wgHealth(
        handshakeMillis: (st['handshake'] as num?)?.toInt() ?? 0,
        rxBytes: (st['rx'] as num?)?.toInt() ?? 0,
        waited: sw.elapsed,
        limit: _wgLimit,
      );
      if (h == WgHealth.ok) return true;
      if (h == WgHealth.failed) return false;
      if (++tick % 4 == 0) unawaited(_pokeTunnel());
    }
  }

  Future<void> _pokeTunnel() async {
    final c = HttpClient()..connectionTimeout = const Duration(seconds: 4);
    try {
      final rq = await c.getUrl(Uri.parse('http://www.gstatic.com/generate_204'));
      final rs = await rq.close().timeout(const Duration(seconds: 4));
      await rs.drain<void>();
    } catch (_) {
    } finally {
      c.close(force: true);
    }
  }

  /// V8: no handshake – take the tunnel down so the device keeps Internet.
  Future<void> _failWireGuard(String name) async {
    try {
      await _channel.invokeMethod('wgDown');
    } catch (_) {}
    await _box?.delete('activeWireGuard');
    _wgVerified = false;
    activeId = null;
    traffic = '';
    error = tr('Không bắt tay được với máy chủ WireGuard "{p0}" sau 15 giây – YomiHub đã gỡ đường hầm để máy không mất mạng. Hồ sơ có thể đã hết hạn (khoá hoặc endpoint cũ) hoặc mạng đang chặn UDP. Với Cloudflare hãy dùng mục Cloudflare WARP.',
        {'p0': name});
    state = 'error';
    notifyListeners();
  }

  /// YomiHub 0.2.0: Cloudflare WARP and WARP+ WireGuard profiles ship with
  /// the app (assets/yomihub_vpn). Delegated to [YomiTunnelCore.presets].
  static const presets = YomiTunnelCore.presets;

  /// 0.5.6.1 (V8, AVD 13/11/2026): the bundled WARP / WARP+ WireGuard
  /// profiles share one old Cloudflare account key; Cloudflare no longer
  /// answers it ("Handshake did not complete" forever, device offline while
  /// the UI said "Đã kết nối"). The Cloudflare WARP section registers the
  /// user's own account and works, so the presets are no longer added and
  /// copies added by older versions are removed once.
  Future<void> _seedPresets() async {
    try {
      if (_box!.get('presetsRetired', defaultValue: false) == true) return;
      final before = profiles.length;
      profiles.removeWhere((p) => presets.containsKey(p.id));
      final seen = ((_box!.get('presetsSeen', defaultValue: <String>[]) as List)).cast<String>().toSet()
        ..addAll(presets.keys);
      await _box!.put('presetsSeen', seen.toList());
      await _box!.put('presetsRetired', true);
      if (profiles.length != before) {
        await _box!.put('profiles', jsonEncode(profiles.map((p) => p.toJson()).toList()));
        AppLogger.log('[VPN] Đã bỏ hồ sơ WireGuard dựng sẵn "Cloudflare WARP/WARP+ • YomiHub" (khoá cũ không còn bắt tay) – dùng mục Cloudflare WARP thay thế',
            logLevel: LogLevel.info, always: true);
      }
    } catch (_) {}
  }

  static bool isPreset(String id) => YomiTunnelCore.isPreset(id);

  /// Xray starts even when the server is wrong: probe through the local
  /// proxy so the user sees whether the profile actually works.
  Future<void> _checkXray() async {
    await Future.delayed(const Duration(seconds: 2));
    final c = HttpClient()
      ..findProxy = ((_) => 'PROXY 127.0.0.1:${XrayLinks.httpPort}')
      ..connectionTimeout = const Duration(seconds: 10);
    try {
      final req = await c.getUrl(Uri.parse('http://www.gstatic.com/generate_204'));
      final res = await req.close().timeout(const Duration(seconds: 12));
      await res.drain<void>();
      if (res.statusCode != 204 && res.statusCode != 200) throw 'HTTP ${res.statusCode}';
    } catch (e) {
      if (active?.type == TunnelType.xray) {
        error = tr('Mihon Proxy đang chạy nhưng không vào được Internet qua máy chủ này ({p0}). Kiểm tra lại link.', {'p0': e});
        notifyListeners();
      }
    } finally {
      c.close(force: true);
    }
  }

  // The OpenVPN helper reports "connected since" as a date; show elapsed time.
  static String _elapsed(String v) {
    final t = DateTime.tryParse(v.replaceFirst(' ', 'T'));
    if (t == null) return v;
    final d = DateTime.now().difference(t);
    if (d.isNegative) return '00:00:00';
    String two(int n) => n.toString().padLeft(2, '0');
    return '${two(d.inHours)}:${two(d.inMinutes % 60)}:${two(d.inSeconds % 60)}';
  }

  static String _bytes(Object? v) {
    final n = int.tryParse('${v ?? ''}');
    if (n == null) return '${v ?? ''}';
    if (n < 1024) return '$n B';
    if (n < 1024 * 1024) return '${(n / 1024).toStringAsFixed(1)} KB';
    if (n < 1024 * 1024 * 1024) return '${(n / 1048576).toStringAsFixed(1)} MB';
    return '${(n / 1073741824).toStringAsFixed(2)} GB';
  }

  /// OpenVPN 2.6 cipher/auth compatibility shim. Delegated to
  /// [YomiTunnelCore.ovpnCompat].
  static String ovpnCompat(String cfg, {bool withAuth = false}) =>
      YomiTunnelCore.ovpnCompat(cfg, withAuth: withAuth);

  /// Last log lines of a failed OpenVPN connection, as a short error text.
  List<String> ovpnLog = const [];
  Future<void> _explainOvpnFailure() async {
    try {
      final lines = List<String>.from(await _channel.invokeMethod<List>('ovpnLog') ?? const []);
      ovpnLog = lines;
      final bad = lines.reversed.firstWhere(
        (l) => RegExp(r'error|fail|exit|refused|timeout|unreachable|denied|TLS|AUTH', caseSensitive: false).hasMatch(l),
        orElse: () => lines.isEmpty ? '' : lines.last,
      );
      if (bad.isNotEmpty && state != 'connected') {
        final all = lines.join('\n');
        final why = all.contains('AUTH_FAILED') || all.contains('auth-failure')
            ? tr('máy chủ từ chối đăng nhập (sai tài khoản/mật khẩu)')
            : RegExp(r'Connection refused|Connection timed out|Network is unreachable|Cannot resolve').hasMatch(all)
            ? tr('không kết nối được tới máy chủ – hãy thử máy chủ khác')
            : RegExp(r'Options error|Unrecognized option').hasMatch(all)
            ? tr('cấu hình .ovpn không hợp lệ')
            : bad;
        error = 'OpenVPN: $why';
        notifyListeners();
      }
    } catch (_) {}
  }

  Future<void> _saveProfiles() async =>
      _box?.put('profiles', jsonEncode(profiles.map((e) => e.toJson()).toList()));

  Future<void> setCountry(String cc) async {
    country = cc;
    await _box?.put('country', cc);
    notifyListeners();
  }

  Future<void> setXrayBrowser(bool v) async {
    xrayBrowser = v;
    await _box?.put('xrayBrowser', v);
    notifyListeners();
  }

  // ───────────── profiles ─────────────

  /// Guesses the type from the text (an .ovpn, a WireGuard .conf, or share
  /// links for Xray) and saves a profile. Returns an error text or null.
  Future<String?> importText(
    String text, {
    String name = '',
    TunnelType? type,
    String country = '',
    String username = '',
    String password = '',
  }) async {
    text = text.trim();
    if (text.isEmpty) return tr('Nội dung trống');
    type ??= detectType(text);
    if (type == null) {
      return tr('Không nhận ra cấu hình (cần file .ovpn, .conf WireGuard hoặc link vless:// vmess:// trojan:// ss://)');
    }
    if (type == TunnelType.xray) {
      final links = text
          .split(RegExp(r'\s+'))
          .where((l) => RegExp(r'^(vless|vmess|trojan|ss)://').hasMatch(l))
          .toList();
      if (links.isEmpty) return tr('Không có link Xray hợp lệ');
      var n = 0;
      for (final l in links) {
        try {
          XrayLinks.outbound(l); // validates the link
          profiles.add(
            VpnProfile(
              id: '${DateTime.now().microsecondsSinceEpoch}_$n',
              name: name.isNotEmpty && links.length == 1
                  ? name
                  : XrayLinks.name(l),
              type: TunnelType.xray,
              config: l,
              country: country.isNotEmpty ? country : _guessCountry(XrayLinks.name(l)),
            ),
          );
          n++;
        } catch (_) {}
      }
      await _saveProfiles();
      notifyListeners();
      return n == 0 ? tr('Link không hợp lệ') : null;
    }
    final guessedName = name.isNotEmpty
        ? name
        : type == TunnelType.openvpn
        ? (RegExp(r'^remote\s+(\S+)', multiLine: true).firstMatch(text)?.group(1) ??
              'OpenVPN')
        : (RegExp(r'^Endpoint\s*=\s*(\S+)', multiLine: true).firstMatch(text)?.group(1) ??
              'WireGuard');
    profiles.add(
      VpnProfile(
        id: '${DateTime.now().microsecondsSinceEpoch}',
        name: guessedName,
        type: type,
        config: text,
        username: username,
        password: password,
        country: country.isNotEmpty ? country : _guessCountry(guessedName),
      ),
    );
    await _saveProfiles();
    notifyListeners();
    return null;
  }

  static TunnelType? detectType(String text) => YomiTunnelCore.detectType(text);

  static String _guessCountry(String name) => YomiTunnelCore.guessCountry(name);

  Future<void> deleteProfile(String id) async {
    if (activeId == id) await disconnect();
    profiles.removeWhere((p) => p.id == id);
    await _saveProfiles();
    notifyListeners();
  }

  Future<void> updateProfile(VpnProfile p) async {
    await _saveProfiles();
    notifyListeners();
  }

  // ───────────── VPN Gate (SoftEther) ─────────────

  Future<List<VpnGateServer>> loadVpnGate({bool force = false}) async {
    if (!force &&
        vpnGate != null &&
        vpnGateAt != null &&
        DateTime.now().difference(vpnGateAt!).inMinutes < 30) {
      return vpnGate!;
    }
    final res = await http
        .get(Uri.parse('https://www.vpngate.net/api/iphone/'))
        .timeout(const Duration(seconds: 40));
    final lines = const LineSplitter().convert(utf8.decode(res.bodyBytes, allowMalformed: true));
    final out = <VpnGateServer>[];
    for (final line in lines) {
      if (line.startsWith('*') || line.startsWith('#') || line.trim().isEmpty) {
        continue;
      }
      final f = line.split(',');
      if (f.length < 15) continue;
      out.add(
        VpnGateServer(
          host: f[0],
          ip: f[1],
          score: int.tryParse(f[2]) ?? 0,
          ping: int.tryParse(f[3]) ?? 0,
          speed: int.tryParse(f[4]) ?? 0,
          country: f[5],
          countryCode: f[6],
          sessions: int.tryParse(f[7]) ?? 0,
          ovpnBase64: f[14],
        ),
      );
    }
    out.sort((a, b) => b.score.compareTo(a.score));
    vpnGate = out;
    vpnGateAt = DateTime.now();
    notifyListeners();
    return out;
  }

  /// Best VPN Gate server for the chosen country (or overall).
  Future<VpnGateServer?> pickVpnGate([String? cc]) async {
    final list = await loadVpnGate();
    final want = (cc ?? country).toUpperCase();
    final pool = want.isEmpty
        ? list
        : list.where((s) => s.countryCode.toUpperCase() == want).toList();
    return pool.firstOrNull;
  }

  /// YomiHub 0.1.8: saves a generated profile (Urban VPN…) replacing the
  /// previous one with the same id prefix, then connects.
  Future<String?> connectGenerated(VpnProfile p, String prefix) async {
    profiles.removeWhere((e) => e.id.startsWith(prefix));
    profiles.insert(0, p);
    await _saveProfiles();
    return connect(p);
  }

  Future<String?> connectVpnGate(VpnGateServer s) async {
    final cfg = s.ovpn;
    if (cfg.isEmpty) return tr('Máy chủ không có cấu hình OpenVPN');
    final p = VpnProfile(
      id: 'vpngate_${s.ip}',
      name: '${s.country} • ${s.host}',
      type: TunnelType.softether,
      config: cfg,
      username: 'vpn',
      password: 'vpn',
      country: s.countryCode,
    );
    profiles.removeWhere((e) => e.id == p.id);
    profiles.insert(0, p);
    await _saveProfiles();
    return connect(p);
  }

  // ───────────── connect / disconnect ─────────────

  Future<bool> _prepare() async {
    try {
      return await _vpnChannel.invokeMethod<bool>('vpnPrepare') ?? false;
    } catch (_) {
      return false;
    }
  }

  /// Only one Android VPN can run; WARP and the WireGuard tunnel share one
  /// engine. The caller (YomiVpnService) turns WARP off first.
  Future<String?> connect(VpnProfile p) async {
    if (!supported) return tr('Chưa hỗ trợ trên nền tảng này');
    error = null;
    await disconnect(silent: true);
    activeId = p.id;
    state = 'connecting';
    notifyListeners();
    try {
      switch (p.type) {
        case TunnelType.openvpn:
        case TunnelType.softether:
          if (!await _prepare()) throw tr('Bạn chưa cho phép YomiHub tạo VPN');
          await _channel.invokeMethod('ovpnUp', {
            'config': ovpnCompat(p.config, withAuth: p.username.isNotEmpty),
            'username': p.username,
            'password': p.password,
            'name': p.name,
            'bypass': await (bypassProvider?.call() ?? Future.value(<String>[])),
          });
        case TunnelType.wireguard:
          if (!await _prepare()) throw tr('Bạn chưa cho phép YomiHub tạo VPN');
          final conf = await (wireguardScope?.call(p.config) ?? Future.value(p.config));
          _wgVerified = false;
          await _channel.invokeMethod('wgUp', {'config': conf});
          if (Platform.isAndroid) {
            // V8: report the real state – wait for the handshake.
            await _box?.put('activeWireGuard', p.id);
            if (!await _awaitWgHandshake()) {
              await _failWireGuard(p.name);
              return error;
            }
            _wgVerified = true;
          }
          state = 'connected';
          if (Platform.isWindows) {
            // Windows: WireGuard runs in Xray as a local proxy.
            YomiVpnState.xrayHttpPort = WinVpnBackend.httpPort;
            YomiVpnState.xrayRunning = true;
            YomiVpnState.bump();
            unawaited(_checkXray());
          }
        case TunnelType.xray:
          final cfg = await XrayLinks.config(p.config);
          await _channel.invokeMethod('xrayStart', {'config': cfg});
          _prevProxy ??= YomiVpnState.proxyUrl;
          _prevProxyEnabled ??= YomiVpnState.proxyEnabled;
          YomiVpnState.xrayHttpPort = XrayLinks.httpPort;
          YomiVpnState.xrayRunning = true;
          YomiVpnState.bump();
          state = 'connected';
          unawaited(_checkXray());
      }
    } catch (e) {
      error = e is PlatformException ? (e.message ?? e.code) : '$e';
      state = 'error';
      activeId = null;
    }
    notifyListeners();
    return error;
  }

  Future<void> disconnect({bool silent = false}) async {
    final p = active;
    if (p == null) return;
    try {
      switch (p.type) {
        case TunnelType.openvpn:
        case TunnelType.softether:
          await _channel.invokeMethod('ovpnDown');
        case TunnelType.wireguard:
          _wgVerified = false;
          await _box?.delete('activeWireGuard');
          await _channel.invokeMethod('wgDown');
          if (Platform.isWindows) {
            YomiVpnState.xrayRunning = false;
            YomiVpnState.bump();
          }
        case TunnelType.xray:
          await _channel.invokeMethod('xrayStop');
          YomiVpnState.xrayRunning = false;
          YomiVpnState.bump();
          _prevProxy = null;
          _prevProxyEnabled = null;
      }
    } catch (_) {}
    activeId = null;
    state = 'idle';
    traffic = '';
    if (!silent) notifyListeners();
  }
}


/// YomiHub 0.2.3 – "Trong tính năng VPN, nếu trong quá trình sử dụng bị lỗi
/// thì phải ghi lỗi vào mục Nhật Ký Ứng Dụng". Repeats of the same message
/// within a minute are dropped.
final Map<String, DateTime> _vpnLogged = {};
void yomiLogVpnError(String where, Object? error) {
  final msg = '${error ?? ''}'.trim();
  final key = '$where|$msg';
  final now = DateTime.now();
  final last = _vpnLogged[key];
  if (last != null && now.difference(last).inSeconds < 60) return;
  _vpnLogged[key] = now;
  if (_vpnLogged.length > 200) _vpnLogged.clear();
  AppLogger.log('[VPN] $where${msg.isEmpty ? '' : ': $msg'}', logLevel: LogLevel.error);
}
