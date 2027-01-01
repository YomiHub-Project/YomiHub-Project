import 'dart:convert';
import 'dart:io';

import 'vpn_core_host.dart';

/// Kinds of tunnels YomiHub 0.1.4 can bring up.
enum TunnelType { openvpn, wireguard, softether, xray }

/// 0.5.6.1 (V8): health of a WireGuard tunnel from GoBackend statistics.
enum WgHealth { ok, waiting, failed }

/// A WireGuard tunnel is only "connected" once a peer answered: a handshake
/// time or bytes received. Without either after [limit] it has failed.
WgHealth wgHealth({
  required int handshakeMillis,
  required int rxBytes,
  required Duration waited,
  Duration limit = const Duration(seconds: 15),
}) {
  if (handshakeMillis > 0 || rxBytes > 0) return WgHealth.ok;
  return waited >= limit ? WgHealth.failed : WgHealth.waiting;
}

/// 0.5.6.1 (V7): what to do with the native WireGuard tunnel found running
/// when the Dart side starts (e.g. after the app was swiped from recents and
/// opened again while the process – and the tunnel – lived on).
enum WgResume { none, adopt, orphan, clearSaved }

/// 0.5.6.1 (V7): WARP at start-up. The switch is saved; the tunnel may still
/// run (app re-opened, same process), be gone (process restarted), or run
/// with the switch off (orphan).
enum WarpResume { none, adopt, reconnect, orphan }

WarpResume warpResume({required bool enabled, required bool nativeUp}) {
  if (enabled) return nativeUp ? WarpResume.adopt : WarpResume.reconnect;
  return nativeUp ? WarpResume.orphan : WarpResume.none;
}

WgResume wgResume({required bool nativeUp, String? savedId, required Iterable<String> wireguardIds}) {
  final known = savedId != null && wireguardIds.contains(savedId);
  if (nativeUp) return known ? WgResume.adopt : WgResume.orphan;
  return savedId != null ? WgResume.clearSaved : WgResume.none;
}

extension TunnelTypeName on TunnelType {
  String get label => switch (this) {
    TunnelType.openvpn => 'OpenVPN',
    TunnelType.wireguard => 'WireGuard',
    TunnelType.softether => 'SoftEther VPN',
    TunnelType.xray => 'Mihon Proxy (Xray)',
  };
}

/// One saved VPN profile.
class VpnProfile {
  String id;
  String name;
  TunnelType type;
  String config;
  String username;
  String password;

  /// ISO 3166 alpha-2 country of the server ('' = unknown).
  String country;

  VpnProfile({
    required this.id,
    required this.name,
    required this.type,
    required this.config,
    this.username = '',
    this.password = '',
    this.country = '',
  });

  Map<String, dynamic> toJson() => {
    'id': id,
    'name': name,
    'type': type.name,
    'config': config,
    'username': username,
    'password': password,
    'country': country,
  };

  factory VpnProfile.fromJson(Map<String, dynamic> j) => VpnProfile(
    id: '${j['id']}',
    name: '${j['name'] ?? ''}',
    type: TunnelType.values.firstWhere(
      (t) => t.name == j['type'],
      orElse: () => TunnelType.openvpn,
    ),
    config: '${j['config'] ?? ''}',
    username: '${j['username'] ?? ''}',
    password: '${j['password'] ?? ''}',
    country: '${j['country'] ?? ''}',
  );
}

/// A public SoftEther "VPN Gate" relay (academic project of the University
/// of Tsukuba). They accept OpenVPN connections with user/pass vpn/vpn.
class VpnGateServer {
  final String host, ip, country, countryCode;
  final int score, ping, speed, sessions;
  final String ovpnBase64;
  VpnGateServer({
    required this.host,
    required this.ip,
    required this.country,
    required this.countryCode,
    required this.score,
    required this.ping,
    required this.speed,
    required this.sessions,
    required this.ovpnBase64,
  });

  String get ovpn {
    try {
      return utf8.decode(base64.decode(ovpnBase64.trim()));
    } catch (_) {
      return '';
    }
  }

  bool get hasTcp => ovpn.contains('proto tcp');
}

/// Countries offered in "Quốc gia đích đến".
Map<String, String> get vpnCountries => {for (final e in _vpnCountriesVi.entries) e.key: tr(e.value)};
const _vpnCountriesVi = <String, String>{
  '': 'Tự động (nhanh nhất)',
  'VN': 'Việt Nam',
  'JP': 'Nhật Bản',
  'KR': 'Hàn Quốc',
  'SG': 'Singapore',
  'TH': 'Thái Lan',
  'HK': 'Hồng Kông',
  'TW': 'Đài Loan',
  'CN': 'Trung Quốc',
  'ID': 'Indonesia',
  'MY': 'Malaysia',
  'PH': 'Philippines',
  'IN': 'Ấn Độ',
  'AU': 'Úc',
  'US': 'Hoa Kỳ',
  'CA': 'Canada',
  'BR': 'Brazil',
  'GB': 'Anh',
  'FR': 'Pháp',
  'DE': 'Đức',
  'NL': 'Hà Lan',
  'SE': 'Thụy Điển',
  'CH': 'Thụy Sĩ',
  'RU': 'Nga',
  'UA': 'Ukraina',
  'PL': 'Ba Lan',
  'TR': 'Thổ Nhĩ Kỳ',
};

String countryFlag(String cc) {
  if (cc.length != 2) return '🌐';
  final a = cc.toUpperCase().codeUnits;
  return String.fromCharCodes([0x1F1E6 + a[0] - 65, 0x1F1E6 + a[1] - 65]);
}

/// Pure static helpers shared by the host tunnel controller and unit tests.
class YomiTunnelCore {
  YomiTunnelCore._();

  /// YomiHub 0.2.0: Cloudflare WARP and WARP+ WireGuard profiles ship with
  /// the app (assets/yomihub_vpn). They are added once; a preset the user
  /// deleted stays deleted, and the user can still import their own .conf.
  static const presets = <String, (String, String)>{
    'preset_warp': ('Cloudflare WARP • YomiHub', 'assets/yomihub_vpn/CloudFlareWARP.conf'),
    'preset_warp_plus': ('Cloudflare WARP+ • YomiHub', 'assets/yomihub_vpn/CloudFlareWARP+.conf'),
  };

  static bool isPreset(String id) => presets.containsKey(id);

  /// OpenVPN 2.6 only negotiates ciphers listed in data-ciphers; older
  /// configs (VPN Gate / SoftEther exports) only say `cipher AES-128-CBC`.
  static String ovpnCompat(String cfg, {bool withAuth = false}) {
    var extra = '';
    final m = RegExp(r'^\s*cipher\s+(\S+)', multiLine: true).firstMatch(cfg);
    if (m != null && !RegExp(r'^\s*data-ciphers', multiLine: true).hasMatch(cfg)) {
      final c = m.group(1)!;
      extra += '\ndata-ciphers $c:AES-256-GCM:AES-128-GCM:CHACHA20-POLY1305\ndata-ciphers-fallback $c\n';
    }
    // VPN Gate / SoftEther listeners need a (dummy) user name + password, but
    // their .ovpn files leave `auth-user-pass` commented out, so the client
    // never sends it and the server answers AUTH_FAILED.
    if (withAuth && !RegExp(r'^\s*auth-user-pass', multiLine: true).hasMatch(cfg)) {
      extra += '\nauth-user-pass\n';
    }
    if (extra.isEmpty) return cfg;
    final i = cfg.indexOf('<ca>');
    return i > 0 ? cfg.substring(0, i) + extra + cfg.substring(i) : cfg + extra;
  }

  static TunnelType? detectType(String text) {
    if (RegExp(r'^(vless|vmess|trojan|ss)://', multiLine: true).hasMatch(text)) {
      return TunnelType.xray;
    }
    if (text.contains('[Interface]') && text.contains('[Peer]')) {
      return TunnelType.wireguard;
    }
    if (RegExp(r'^\s*(client|remote|dev\s+tun|<ca>)', multiLine: true).hasMatch(text)) {
      return TunnelType.openvpn;
    }
    return null;
  }

  static String guessCountry(String name) {
    final m = RegExp(r'(?:^|[^A-Za-z])([A-Z]{2})(?:[^A-Za-z]|$)').firstMatch(name);
    final cc = m?.group(1) ?? '';
    return _vpnCountriesVi.containsKey(cc) ? cc : '';
  }
}

/// Share links (v2rayN style) → Xray JSON.
class XrayLinks {
  static const socksPort = 10808;
  static const httpPort = 10809;

  static String name(String link) {
    final i = link.indexOf('#');
    if (link.startsWith('vmess://')) {
      try {
        final j = _vmessJson(link);
        return '${j['ps'] ?? j['add'] ?? 'VMess'}';
      } catch (_) {}
    }
    if (i > 0) return Uri.decodeComponent(link.substring(i + 1));
    final u = Uri.tryParse(link);
    return '${u?.scheme.toUpperCase() ?? 'Xray'} ${u?.host ?? ''}'.trim();
  }

  static Map<String, dynamic> _vmessJson(String link) {
    var b = link.substring(8).trim();
    b = b.padRight((b.length + 3) ~/ 4 * 4, '=');
    return Map<String, dynamic>.from(
      jsonDecode(utf8.decode(base64.decode(b.replaceAll('-', '+').replaceAll('_', '/')))) as Map,
    );
  }

  static String _b64(String s) {
    var b = s.replaceAll('-', '+').replaceAll('_', '/');
    b = b.padRight((b.length + 3) ~/ 4 * 4, '=');
    return utf8.decode(base64.decode(b));
  }

  static Map<String, dynamic> _stream(Map<String, String> q, String host) {
    final net = q['type'] ?? q['net'] ?? 'tcp';
    final security = q['security'] ?? q['tls'] ?? 'none';
    final s = <String, dynamic>{'network': net == 'h2' ? 'http' : net};
    // 0.5.7 (V1): a link often carries `sni=` / `"host":""` (empty): an empty
    // serverName made Xray send the resolved IP as SNI and TLS failed.
    String? nz(String? v) => (v == null || v.trim().isEmpty) ? null : v.trim();
    final sni = nz(q['sni']) ?? nz(q['peer']) ?? nz(q['host']) ?? host;
    if (security == 'tls') {
      s['security'] = 'tls';
      s['tlsSettings'] = {
        'serverName': sni,
        if ((q['fp'] ?? '').isNotEmpty) 'fingerprint': q['fp'],
        if ((q['alpn'] ?? '').isNotEmpty) 'alpn': q['alpn']!.split(','),
        'allowInsecure': q['allowInsecure'] == '1' || q['insecure'] == '1',
      };
    } else if (security == 'reality') {
      s['security'] = 'reality';
      s['realitySettings'] = {
        'serverName': sni,
        'fingerprint': (q['fp'] ?? '').isEmpty ? 'chrome' : q['fp'],
        'publicKey': q['pbk'] ?? '',
        'shortId': q['sid'] ?? '',
        'spiderX': q['spx'] ?? '',
      };
    } else {
      s['security'] = 'none';
    }
    switch (net) {
      case 'ws':
        s['wsSettings'] = {
          'path': q['path'] ?? '/',
          // 0.5.7 (V1): config() swaps the server name for its IP, so name
          // the Host explicitly (CDN fronted ws without TLS needs it).
          'headers': {'Host': nz(q['host']) ?? host},
        };
      case 'grpc':
        s['grpcSettings'] = {
          'serviceName': q['serviceName'] ?? q['path'] ?? '',
          'multiMode': q['mode'] == 'multi',
        };
      case 'h2':
      case 'http':
        s['httpSettings'] = {
          'path': q['path'] ?? '/',
          if ((q['host'] ?? '').isNotEmpty) 'host': [q['host']],
        };
      case 'xhttp':
      case 'splithttp':
        s['xhttpSettings'] = {
          'path': q['path'] ?? '/',
          if ((q['host'] ?? '').isNotEmpty) 'host': q['host'],
          if ((q['mode'] ?? '').isNotEmpty) 'mode': q['mode'],
        };
      case 'httpupgrade':
        s['httpupgradeSettings'] = {
          'path': q['path'] ?? '/',
          if ((q['host'] ?? '').isNotEmpty) 'host': q['host'],
        };
      case 'tcp':
        if (q['headerType'] == 'http') {
          s['tcpSettings'] = {
            'header': {
              'type': 'http',
              'request': {
                'path': [q['path'] ?? '/'],
                'headers': {
                  'Host': [q['host'] ?? host],
                },
              },
            },
          };
        }
    }
    return s;
  }

  /// The "proxy" outbound for a share link.
  static Map<String, dynamic> outbound(String link) {
    link = link.trim();
    if (link.startsWith('vmess://')) {
      final j = _vmessJson(link);
      final q = {
        for (final e in j.entries) e.key: '${e.value}',
        'type': '${j['net'] ?? 'tcp'}',
        'security': '${j['tls'] ?? ''}' == 'tls' ? 'tls' : 'none',
        'headerType': '${j['type'] ?? ''}',
      };
      return {
        'tag': 'proxy',
        'protocol': 'vmess',
        'settings': {
          'vnext': [
            {
              'address': j['add'],
              'port': int.tryParse('${j['port']}') ?? 443,
              'users': [
                {
                  'id': j['id'],
                  'alterId': int.tryParse('${j['aid'] ?? 0}') ?? 0,
                  'security': (j['scy'] ?? 'auto').toString().isEmpty ? 'auto' : j['scy'],
                },
              ],
            },
          ],
        },
        'streamSettings': _stream(q, '${j['add']}'),
      };
    }
    if (link.startsWith('ss://')) {
      var body = link.substring(5);
      final hash = body.indexOf('#');
      if (hash >= 0) body = body.substring(0, hash);
      String method, pass, host;
      int port;
      if (body.contains('@')) {
        final at = body.lastIndexOf('@');
        var userinfo = body.substring(0, at);
        final hp = body.substring(at + 1).split('?').first;
        if (!userinfo.contains(':')) userinfo = _b64(Uri.decodeComponent(userinfo));
        method = userinfo.split(':').first;
        pass = userinfo.substring(method.length + 1);
        host = hp.substring(0, hp.lastIndexOf(':'));
        port = int.parse(hp.substring(hp.lastIndexOf(':') + 1));
      } else {
        final dec = _b64(body);
        final at = dec.lastIndexOf('@');
        final up = dec.substring(0, at);
        final hp = dec.substring(at + 1);
        method = up.split(':').first;
        pass = up.substring(method.length + 1);
        host = hp.substring(0, hp.lastIndexOf(':'));
        port = int.parse(hp.substring(hp.lastIndexOf(':') + 1));
      }
      return {
        'tag': 'proxy',
        'protocol': 'shadowsocks',
        'settings': {
          'servers': [
            {'address': host, 'port': port, 'method': method, 'password': pass},
          ],
        },
      };
    }
    final u = Uri.parse(link.split('#').first);
    final q = u.queryParameters.map((k, v) => MapEntry(k, v));
    if (u.scheme == 'vless') {
      return {
        'tag': 'proxy',
        'protocol': 'vless',
        'settings': {
          'vnext': [
            {
              'address': u.host,
              'port': u.port,
              'users': [
                {
                  'id': Uri.decodeComponent(u.userInfo),
                  'encryption': q['encryption'] ?? 'none',
                  if ((q['flow'] ?? '').isNotEmpty) 'flow': q['flow'],
                },
              ],
            },
          ],
        },
        'streamSettings': _stream(q, u.host),
      };
    }
    if (u.scheme == 'trojan') {
      return {
        'tag': 'proxy',
        'protocol': 'trojan',
        'settings': {
          'servers': [
            {
              'address': u.host,
              'port': u.port,
              'password': Uri.decodeComponent(u.userInfo),
            },
          ],
        },
        'streamSettings': _stream({'security': 'tls', ...q}, u.host),
      };
    }
    throw FormatException(tr('Không hỗ trợ: {p0}', {'p0': u.scheme}));
  }

  /// Full Xray config: SOCKS 10808 + HTTP 10809 on loopback → the link.
  static Future<String> config(String link) async {
    final ob = outbound(link);
    // Resolve the server name here: Xray's Go resolver can't read Android's
    // DNS settings.
    try {
      final vnext = (ob['settings']?['vnext'] ?? ob['settings']?['servers']) as List?;
      final first = vnext?.first as Map?;
      final host = '${first?['address'] ?? ''}';
      if (host.isNotEmpty && InternetAddress.tryParse(host) == null) {
        final addrs = await InternetAddress.lookup(host)
            .timeout(const Duration(seconds: 8));
        final v4 = addrs.where((a) => a.type == InternetAddressType.IPv4).firstOrNull;
        if (v4 != null) first!['address'] = v4.address;
      }
    } catch (_) {}
    return jsonEncode({
      'log': {'loglevel': 'warning', 'access': 'none'},
      'dns': {
        'servers': ['1.1.1.1', '8.8.8.8'],
      },
      'inbounds': [
        {
          'tag': 'socks',
          'listen': '127.0.0.1',
          'port': socksPort,
          'protocol': 'socks',
          'settings': {'auth': 'noauth', 'udp': true},
        },
        {
          'tag': 'http',
          'listen': '127.0.0.1',
          'port': httpPort,
          'protocol': 'http',
          'settings': {},
        },
      ],
      'outbounds': [
        ob,
        {'tag': 'direct', 'protocol': 'freedom'},
      ],
    });
  }
}

