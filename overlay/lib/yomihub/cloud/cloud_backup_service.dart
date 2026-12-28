import 'package:mangayomi/yomihub/i18n/yomi_tr.dart';
import 'package:mangayomi/utils/log/logger.dart';
import 'package:mangayomi/yomihub/cloud/google_oauth_config.dart';
import 'package:mangayomi/yomihub/prefs/yomi_prefs.dart';
import 'package:mangayomi/services/http/m_client.dart';
import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:math';

import 'package:crypto/crypto.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:http/http.dart' as http;
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

/// A backup file stored on a cloud target.
class CloudFile {
  final String id;
  final String name;
  final int size;
  final DateTime? modified;
  CloudFile(this.id, this.name, this.size, this.modified);
}

/// What a provider needs from the user to connect.
enum CloudAuthKind { deviceCode, pasteCode, credentials }

/// One step of an interactive sign-in, shown by the settings screen.
class CloudAuthPrompt {
  /// Where the user must go (device-code / paste-code flows).
  final String? url;

  /// Code to type on that page (device-code flow).
  final String? userCode;
  final String message;

  /// 0.7.0: true when the app already opened [url] in the system browser
  /// (Windows loopback sign-in) – the screen then only shows the waiting
  /// dialog (with "Mở lại trình duyệt" / "Hủy") instead of opening it again.
  final bool browserOpened;
  CloudAuthPrompt({this.url, this.userCode, required this.message, this.browserOpened = false});
}

typedef CloudConfig = Map<String, String>;

/// Common interface for every backup target.
abstract class CloudProvider {
  String get id;
  String get displayName;
  String get optionLabel => displayName;
  CloudAuthKind get authKind;

  /// Fields the user fills in before signing in (client id, server url, ...).
  List<CloudField> get fields;

  /// Short help text: how to obtain the credentials.
  String get help;

  /// Whether files can be listed and downloaded back (restore).
  bool get canRestore => true;

  /// Whether built-in OAuth credentials for this provider are present in this
  /// build (always `true` for user-supplied Client ID / credential providers).
  bool get isBuiltInConfigured => true;

  /// Optional hint shown in the connection sheet when [isBuiltInConfigured]
  /// is false so the user knows upfront why one-tap sign-in is unavailable.
  String? get unconfiguredHint => null;

  /// 0.6.5 (YomiHub Update mục 11–13): the providers of one service (sign-in
  /// with an account / own Client ID) are shown under one entry.
  String get family => id;

  /// 0.6.5: providers that can delete old backups (cloud retention).
  bool get canDelete => false;
  Future<void> delete(CloudFile f) async =>
      throw UnsupportedError('$displayName: delete');

  late CloudConfig config;

  bool get isConnected;

  /// Starts sign-in. For device-code flows this returns the code to show and
  /// [completeAuth] then polls; for paste-code flows [completeAuth] receives
  /// the pasted code; for credential providers it simply verifies them.
  Future<CloudAuthPrompt?> beginAuth();
  Future<void> completeAuth({String? pastedCode});

  /// 0.7.0: stops a sign-in that is waiting (browser loopback / device code)
  /// when the user taps "Hủy" in the waiting dialog. Default: nothing to stop.
  Future<void> cancelAuth() async {}

  Future<void> upload(File file);
  Future<List<CloudFile>> list();
  Future<File> download(CloudFile file, Directory into);
}

/// 0.6.1: lỗi do người dùng chưa nhập đủ thông tin (không phải lỗi ứng dụng):
/// màn hình hiện câu thông báo, nhật ký ghi WARNING thay vì ERROR (log Note 9
/// 19/11 19:12 – "[Đồng bộ đám mây] Exception: Hãy nhập Client ID…" mức ERROR).
class CloudInputError implements Exception {
  final String message;
  const CloudInputError(this.message);
  @override
  String toString() => message;
}

class CloudField {
  final String key;
  final String label;
  final bool secret;
  final String? hint;
  const CloudField(this.key, this.label, {this.secret = false, this.hint});
}

const _folderName = 'YomiHub';

/// 0.7.4: upper bound of the paged listings (200 files a page).
const _maxListPages = 25;

/// 0.6.5 (YomiHub Update mục 18): the number of backups kept in the cloud is
/// the "Số bản sao lưu giữ lại" of Sao Lưu & Đồng Bộ (0 = keep all).
int yomiCloudKeep() => YomiPrefs.get<int>('backupMaxCount', 0);

/// Newest-first backup files of YomiHub that are beyond [keep].
List<CloudFile> yomiCloudFilesToPrune(List<CloudFile> files, int keep) {
  if (keep <= 0) return const [];
  final backups = files
      .where((f) => f.name.toLowerCase().endsWith('.backup') && f.name.toLowerCase().contains('yomihub'))
      .toList()
    ..sort((a, b) {
      final cmp = (b.modified ?? DateTime(0)).compareTo(a.modified ?? DateTime(0));
      return cmp != 0 ? cmp : b.name.compareTo(a.name);
    });
  return backups.length <= keep ? const [] : backups.sublist(keep);
}
/// 0.6.6: every request gets a timeout (until the response headers arrive),
/// so a stalled service cannot hang the sequential background upload.
class _TimeoutClient extends http.BaseClient {
  _TimeoutClient(this._inner);
  final http.Client _inner;
  static const timeout = Duration(minutes: 3);

  @override
  Future<http.StreamedResponse> send(http.BaseRequest request) =>
      (yhCloudTestClient ?? _inner).send(request).timeout(timeout);
}

/// Test hook: replaces the network for every provider that uses [_client].
@visibleForTesting
http.Client? yhCloudTestClient;

final http.Client _client = _TimeoutClient(http.Client());

/// Server-supplied file names must stay inside the target folder.
String _safeName(String name) {
  final base = p.basename(name.replaceAll('\\', '/'));
  return base.isEmpty || base == '.' || base == '..' ? 'yomihub_download.backup' : base;
}

String _q(Map<String, String> m) =>
    m.entries.map((e) => '${Uri.encodeQueryComponent(e.key)}=${Uri.encodeQueryComponent(e.value)}').join('&');

Future<bool> _openExternalBrowser(String url) async {
  try {
    if (Platform.isWindows) {
      final r = await Process.run('rundll32', ['url.dll,FileProtocolHandler', url]);
      return r.exitCode == 0;
    }
    if (Platform.isLinux) {
      final r = await Process.run('xdg-open', [url]);
      return r.exitCode == 0;
    }
    if (Platform.isMacOS) {
      final r = await Process.run('open', [url]);
      return r.exitCode == 0;
    }
    return false;
  } catch (_) {
    return false;
  }
}

/// Shared OAuth2 Authorization Code + PKCE loopback session for desktop flows.
class _PkceLoopbackSession {
  _PkceLoopbackSession._(this.server, this.redirectUri, this.verifier, this.challenge, this.state);

  final HttpServer server;
  final String redirectUri;
  final String verifier;
  final String challenge;
  final String state;

  static Future<_PkceLoopbackSession> start({String host = '127.0.0.1', String path = ''}) async {
    final server = await HttpServer.bind(InternetAddress.loopbackIPv4, 0);
    final rnd = Random.secure();
    final verifier = base64UrlEncode(List<int>.generate(48, (_) => rnd.nextInt(256))).replaceAll('=', '');
    final state = base64UrlEncode(List<int>.generate(16, (_) => rnd.nextInt(256))).replaceAll('=', '');
    final challenge = base64UrlEncode(sha256.convert(utf8.encode(verifier)).bytes).replaceAll('=', '');
    final redirectUri = 'http://$host:${server.port}$path';
    return _PkceLoopbackSession._(server, redirectUri, verifier, challenge, state);
  }

  Future<String> waitForCode({
    required String serviceName,
    required String timeoutMessage,
    String okHeading = 'YomiHub: đăng nhập thành công',
    String failHeading = 'YomiHub: đăng nhập không thành công',
  }) async {
    try {
      final req = await server.first.timeout(const Duration(minutes: 5));
      final q = req.uri.queryParameters;
      final ok = q['code'] != null && q['state'] == state;
      req.response
        ..statusCode = 200
        ..headers.contentType = ContentType.html
        ..write('<html><body style="font-family:sans-serif;text-align:center;padding-top:15vh">'
            '<h2>${ok ? okHeading : failHeading}</h2>'
            '<p>${ok ? 'Bạn có thể đóng tab này và quay lại ứng dụng.' : 'Hãy thử lại trong ứng dụng.'}</p></body></html>');
      await req.response.close();
      if (!ok) throw Exception('$serviceName: ${q['error_description'] ?? q['error'] ?? 'state mismatch'}');
      return q['code']!;
    } on TimeoutException {
      throw Exception(timeoutMessage);
    } finally {
      await server.close(force: true);
    }
  }

  Future<void> abort() => server.close(force: true);
}

Map<String, dynamic> _json(http.Response r, String what) {
  // 0.6.1: Client ID riêng chưa bật Google Drive API → câu hướng dẫn rõ ràng
  if (r.statusCode == 403 &&
      (r.body.contains('accessNotConfigured') || r.body.contains('has not been used in project'))) {
    throw Exception('$what: HTTP 403 – ${tr('Google Drive API chưa được bật cho dự án Google Cloud của Client ID này. Mở Google Cloud Console › APIs & Services › Library › bật "Google Drive API" rồi thử lại.')}');
  }
  if (r.statusCode < 200 || r.statusCode >= 300) {
    throw Exception('$what: HTTP ${r.statusCode} ${r.body.length > 300 ? r.body.substring(0, 300) : r.body}');
  }
  return r.body.isEmpty ? {} : jsonDecode(r.body) as Map<String, dynamic>;
}

/// OAuth token bookkeeping shared by Google Drive / OneDrive / Dropbox.
mixin _OAuth on CloudProvider {
  String get tokenUrl;

  @override
  bool get isConnected => (config['refresh_token'] ?? '').isNotEmpty;

  Map<String, String> get refreshExtra => {};

  Future<String> accessToken() async {
    final exp = int.tryParse(config['expires_at'] ?? '') ?? 0;
    if ((config['access_token'] ?? '').isNotEmpty &&
        DateTime.now().millisecondsSinceEpoch < exp - 60000) {
      return config['access_token']!;
    }
    final r = await _client.post(
      Uri.parse(tokenUrl),
      headers: {'Content-Type': 'application/x-www-form-urlencoded'},
      body: _q({
        'grant_type': 'refresh_token',
        'refresh_token': config['refresh_token'] ?? '',
        'client_id': config['client_id'] ?? '',
        if ((config['client_secret'] ?? '').isNotEmpty)
          'client_secret': config['client_secret']!,
        ...refreshExtra,
      }),
    );
    // 0.7.0: refresh token hết hạn/bị thu hồi (Google "invalid_grant" – ví dụ ứng dụng OAuth
    // ở chế độ Testing hết hạn sau 7 ngày, hoặc người dùng gỡ quyền) → xoá phiên để màn hình
    // hiện "Chưa kết nối" và báo rõ cần kết nối lại, thay vì lỗi HTTP 400 khó hiểu mỗi lần sao lưu.
    if ((r.statusCode == 400 || r.statusCode == 401) &&
        (r.body.contains('invalid_grant') || r.body.contains('invalid_token'))) {
      config
        ..remove('access_token')
        ..remove('refresh_token')
        ..remove('expires_at');
      await CloudBackupService.instance.save(this);
      throw CloudInputError(tr(
          'Phiên đăng nhập {p0} đã hết hạn hoặc bị thu hồi – hãy kết nối lại trong Sao lưu đám mây.',
          {'p0': displayName}));
    }
    _storeTokens(_json(r, '$displayName token refresh'));
    await CloudBackupService.instance.save(this);
    return config['access_token']!;
  }

  void _storeTokens(Map<String, dynamic> t) {
    config['access_token'] = '${t['access_token']}';
    if (t['refresh_token'] != null) config['refresh_token'] = '${t['refresh_token']}';
    final secs = (t['expires_in'] as num?)?.toInt() ?? 3600;
    config['expires_at'] = '${DateTime.now().millisecondsSinceEpoch + secs * 1000}';
  }

  /// RFC 8628 device authorization grant.
  Future<CloudAuthPrompt> _deviceStart(String url, Map<String, String> body) async {
    final r = await _client.post(
      Uri.parse(url),
      headers: {'Content-Type': 'application/x-www-form-urlencoded'},
      body: _q(body),
    );
    final d = _json(r, '$displayName sign-in');
    config['_device_code'] = '${d['device_code']}';
    config['_interval'] = '${d['interval'] ?? 5}';
    config['_device_expires'] =
        '${DateTime.now().millisecondsSinceEpoch + ((d['expires_in'] as num?)?.toInt() ?? 900) * 1000}';
    final verify = '${d['verification_uri'] ?? d['verification_url']}';
    return CloudAuthPrompt(
      url: verify,
      userCode: '${d['user_code']}',
      message: tr('Mở {p0} và nhập mã bên dưới, rồi quay lại app.', {'p0': verify}),
    );
  }

  Future<void> _devicePoll(Map<String, String> extra) async {
    var interval = int.tryParse(config['_interval'] ?? '5') ?? 5;
    final deadline = int.tryParse(config['_device_expires'] ?? '') ?? 0;
    while (DateTime.now().millisecondsSinceEpoch < deadline) {
      await Future.delayed(Duration(seconds: interval));
      final r = await _client.post(
        Uri.parse(tokenUrl),
        headers: {'Content-Type': 'application/x-www-form-urlencoded'},
        body: _q({
          'grant_type': 'urn:ietf:params:oauth:grant-type:device_code',
          'device_code': config['_device_code'] ?? '',
          'client_id': config['client_id'] ?? '',
          ...extra,
        }),
      );
      final d = r.body.isEmpty ? <String, dynamic>{} : jsonDecode(r.body) as Map<String, dynamic>;
      if (r.statusCode == 200 && d['access_token'] != null) {
        _storeTokens(d);
        config.remove('_device_code');
        return;
      }
      final err = '${d['error']}';
      if (err == 'authorization_pending') continue;
      if (err == 'slow_down') {
        interval += 5;
        continue;
      }
      throw Exception('$displayName: $err ${d['error_description'] ?? ''}');
    }
    throw Exception(tr('{p0}: hết thời gian chờ đăng nhập', {'p0': displayName}));
  }
}

// ───────────────────────────── Google Drive ─────────────────────────────

class GoogleDriveProvider extends CloudProvider with _OAuth {
  @override
  String get id => 'gdrive';
  /// 0.6.1 (sheet YomiHub Update): "Đăng nhập bằng tài khoản Google" và
  /// "Google Drive bằng Client ID" là HAI tùy chọn riêng. Lớp này là tùy chọn
  /// đăng nhập Google (cấu hình OAuth sẵn của YomiHub); Client ID riêng ở
  /// [GoogleDriveClientIdProvider].
  @override
  String get displayName => tr('Google Drive – Đăng nhập bằng tài khoản Google');
  @override
  String get optionLabel => tr('Đăng nhập bằng tài khoản');
  @override
  String get family => 'gdrive';
  @override
  bool get canDelete => true;
  @override
  CloudAuthKind get authKind => CloudAuthKind.deviceCode;
  @override
  String get tokenUrl => 'https://oauth2.googleapis.com/token';
  @override
  Map<String, String> get refreshExtra => {};
  @override
  List<CloudField> get fields => [
        CloudField('folder_name', tr('Tên thư mục sao lưu (mặc định YomiHub)'), hint: 'YomiHub'),
      ];
  @override
  String get help =>
      tr('Bấm Kết nối để đăng nhập bằng tài khoản Google (Windows: mở trình duyệt rồi tự quay lại app; Android/TV: mở trang google.com/device và nhập mã hiển thị). Ứng dụng chỉ dùng quyền drive.file với đúng thư mục sao lưu do YomiHub tạo (mặc định: YomiHub), không đọc tệp khác. Muốn dùng Client ID riêng: chọn mục "Google Drive – Client ID".');

  /// Email of the signed-in Google account (0.5.9), shown in the UI.
  String? get accountEmail => config['account_email'];

  @override
  bool get isBuiltInConfigured =>
      (Platform.isWindows && YomiGoogleOAuth.hasDesktopClient) ||
      YomiGoogleOAuth.hasDeviceClient;

  @override
  String? get unconfiguredHint => isBuiltInConfigured
      ? null
      : tr('Bản dựng này chưa có cấu hình đăng nhập Google – hãy nhập Client ID và Client secret riêng');

  // 0.5.9: loopback (PKCE) state for the Windows "Sign in with Google" flow.
  _PkceLoopbackSession? _pkce;

  /// 0.7.0: session currently waiting for Google's redirect (so [cancelAuth]
  /// can stop it – completeAuth() clears [_pkce] before waiting).
  _PkceLoopbackSession? _waiting;

  /// 0.7.0: Windows always signs in through the browser with the built-in
  /// desktop client, also when an older version left a built-in client
  /// (`builtin_client` = tv/desktop) in the saved config. A Client ID the
  /// user typed himself (no `builtin_client`) keeps the device-code flow.
  bool get _useLoopback =>
      Platform.isWindows &&
      YomiGoogleOAuth.hasDesktopClient &&
      ((config['client_id'] ?? '').isEmpty || (config['builtin_client'] ?? '').isNotEmpty);

  /// 0.7.0: one log line per sign-in attempt so a report like "Bản dựng này
  /// chưa có cấu hình đăng nhập Google" can be traced (no secret values).
  void _logAuthDiag(String route) {
    AppLogger.log(
      '[Google Drive] Đăng nhập: luồng=$route, windows=${Platform.isWindows}, '
      'desktopClient=${YomiGoogleOAuth.hasDesktopClient}, deviceClient=${YomiGoogleOAuth.hasDeviceClient}, '
      'clientIdĐãLưu=${(config['client_id'] ?? '').isNotEmpty}, builtin=${config['builtin_client'] ?? '-'}',
      always: true,
    );
  }

  @override
  Future<void> cancelAuth() async {
    final s = _waiting ?? _pkce;
    _waiting = null;
    _pkce = null;
    await s?.abort();
  }

  void _applyBuiltInDeviceClient() {
    if ((config['client_id'] ?? '').isEmpty && YomiGoogleOAuth.hasDeviceClient) {
      config['client_id'] = YomiGoogleOAuth.tvClientId;
      config['client_secret'] = YomiGoogleOAuth.tvClientSecret;
      config['builtin_client'] = 'tv';
    }
  }

  @override
  void _storeTokens(Map<String, dynamic> t) {
    super._storeTokens(t);
    final email = YomiGoogleOAuth.emailFromIdToken(t['id_token']?.toString());
    if (email != null) config['account_email'] = email;
  }

  @override
  Future<CloudAuthPrompt?> beginAuth() async {
    if (_useLoopback) {
      _logAuthDiag('loopback');
      await cancelAuth();
      // 0.7.0: drop a built-in client left by an older version so the
      // browser sign-in starts clean (completeAuth stores the desktop client).
      if ((config['builtin_client'] ?? '').isNotEmpty) {
        config.remove('client_id');
        config.remove('client_secret');
        config.remove('builtin_client');
      }
      final pkce = await _PkceLoopbackSession.start(host: '127.0.0.1');
      _pkce = pkce;
      final url = Uri.https('accounts.google.com', '/o/oauth2/v2/auth', {
        'client_id': YomiGoogleOAuth.desktopClientId,
        'redirect_uri': pkce.redirectUri,
        'response_type': 'code',
        'scope': YomiGoogleOAuth.scopes,
        'code_challenge': pkce.challenge,
        'code_challenge_method': 'S256',
        'state': pkce.state,
        'access_type': 'offline',
        'prompt': 'consent',
      });
      AppLogger.log('[Google Drive] Mở trình duyệt để đăng nhập Google (loopback ${pkce.server.port})', always: true);
      // 0.7.0: return a prompt (was null) so the screen shows a waiting dialog
      // with the link, "Mở lại trình duyệt" and "Hủy" – before, "Tiếp tục"
      // looked dead for up to 5 minutes while completeAuth() waited. When the
      // shell could not open the browser the screen retries with url_launcher.
      final opened = await _openExternalBrowser(url.toString());
      if (!opened) {
        AppLogger.log('[Google Drive] rundll32 không mở được trình duyệt – thử url_launcher', logLevel: LogLevel.warning);
      }
      return CloudAuthPrompt(
        url: url.toString(),
        message: tr('Đăng nhập Google trong trình duyệt vừa mở rồi quay lại YomiHub. Nếu trình duyệt chưa mở, bấm "Mở lại trình duyệt" hoặc chép liên kết dưới đây.'),
        browserOpened: opened,
      );
    }
    _logAuthDiag('device');
    _applyBuiltInDeviceClient();
    if ((config['client_id'] ?? '').isEmpty) {
      throw CloudInputError(Platform.isWindows
          ? tr('Bản cài YomiHub này thiếu cấu hình đăng nhập Google cho Windows – hãy cài lại bản mới nhất, hoặc dùng mục "Google Drive – Client ID"')
          : tr('Bản dựng này chưa có cấu hình đăng nhập Google – hãy nhập Client ID và Client secret riêng'));
    }
    return _deviceStart(
      'https://oauth2.googleapis.com/device/code',
      {'client_id': config['client_id'] ?? '', 'scope': YomiGoogleOAuth.scopes},
    );
  }

  @override
  Future<void> completeAuth({String? pastedCode}) async {
    final pkce = _pkce;
    if (pkce == null) {
      return _devicePoll({'client_secret': config['client_secret'] ?? ''});
    }
    _pkce = null;
    _waiting = pkce;
    final String code;
    try {
      code = await pkce.waitForCode(
        serviceName: 'Google',
        timeoutMessage: tr('Google Drive: hết thời gian chờ đăng nhập'),
        okHeading: 'YomiHub: đã đăng nhập Google',
      );
    } on StateError {
      // 0.7.0: the server was closed by cancelAuth() ("Hủy" in the dialog).
      throw CloudInputError(tr('Đã hủy đăng nhập Google'));
    } finally {
      if (identical(_waiting, pkce)) _waiting = null;
    }
    final r = await _client.post(
      Uri.parse(tokenUrl),
      headers: {'Content-Type': 'application/x-www-form-urlencoded'},
      body: _q({
        'grant_type': 'authorization_code',
        'code': code,
        'client_id': YomiGoogleOAuth.desktopClientId,
        'client_secret': YomiGoogleOAuth.desktopClientSecret,
        'redirect_uri': pkce.redirectUri,
        'code_verifier': pkce.verifier,
      }),
    );
    final t = _json(r, 'Google sign-in');
    // refresh uses the same client as the sign-in
    config['client_id'] = YomiGoogleOAuth.desktopClientId;
    config['client_secret'] = YomiGoogleOAuth.desktopClientSecret;
    config['builtin_client'] = 'desktop';
    _storeTokens(t);
    AppLogger.log('[Google Drive] Đã đăng nhập ${config['account_email'] ?? 'Google'}', always: true);
  }

  Future<Map<String, String>> _h() async => {'Authorization': 'Bearer ${await accessToken()}'};

  Future<String> _folderId() async {
    final folderName = (config['folder_name'] ?? '').trim().isNotEmpty
        ? config['folder_name']!.trim()
        : _folderName;
    if ((config['folder_id'] ?? '').isNotEmpty && config['_bound_folder'] == folderName) {
      final cached = config['folder_id']!;
      if (_checkedFolder == cached || await _folderUsable(cached)) {
        _checkedFolder = cached;
        return cached;
      }
      AppLogger.log('[Google Drive] Thư mục sao lưu đã lưu không còn trên Drive – tìm hoặc tạo lại "$folderName"', always: true);
    }
    // 0.7.4: dấu nháy đơn và dấu gạch chéo ngược trong tên thư mục phải được thoát trong truy vấn Drive.
    final escaped = folderName.replaceAll(r'\', r'\\').replaceAll("'", r"\'");
    final q = "name='$escaped' and mimeType='application/vnd.google-apps.folder' and trashed=false";
    final r = await _client.get(
      Uri.parse('https://www.googleapis.com/drive/v3/files?q=${Uri.encodeQueryComponent(q)}&fields=files(id)'),
      headers: await _h(),
    );
    final files = (_json(r, 'Drive list')['files'] as List?) ?? [];
    String id;
    if (files.isNotEmpty) {
      id = files.first['id'];
    } else {
      final c = await _client.post(
        Uri.parse('https://www.googleapis.com/drive/v3/files?fields=id'),
        headers: {...await _h(), 'Content-Type': 'application/json'},
        body: jsonEncode({'name': folderName, 'mimeType': 'application/vnd.google-apps.folder'}),
      );
      id = _json(c, 'Drive mkdir')['id'];
    }
    config['folder_id'] = id;
    config['_bound_folder'] = folderName;
    _checkedFolder = id;
    await CloudBackupService.instance.save(this);
    return id;
  }

  /// Folder id verified since the app started (one extra request per run).
  String? _checkedFolder;

  /// 0.7.4: the folder id was trusted forever. Once the user deleted the
  /// folder on Drive every upload failed (404), and while it sat in the bin
  /// uploads went into the bin.
  Future<bool> _folderUsable(String id) async {
    final r = await _client.get(
      Uri.parse('https://www.googleapis.com/drive/v3/files/${Uri.encodeComponent(id)}?fields=id,trashed'),
      headers: await _h(),
    );
    if (r.statusCode == 404) return false;
    return _json(r, 'Drive folder')['trashed'] != true;
  }

  /// 0.1.8 (vBook / FBReader style): resumable upload in 8 MB chunks.
  /// The old single multipart request is limited to 5 MB by Google, so a
  /// backup with covers or a long history failed to upload. Each chunk is
  /// retried, and an interrupted upload resumes where it stopped.
  @override
  Future<void> upload(File file) async {
    final folder = await _folderId();
    final total = await file.length();
    final meta = jsonEncode({
      'name': p.basename(file.path),
      'parents': [folder],
      'appProperties': {'app': 'yomihub', 'device': Platform.localHostname},
    });
    final start = await _client.post(
      Uri.parse('https://www.googleapis.com/upload/drive/v3/files?uploadType=resumable'),
      headers: {
        ...await _h(),
        'Content-Type': 'application/json; charset=UTF-8',
        'X-Upload-Content-Type': 'application/octet-stream',
        'X-Upload-Content-Length': '$total',
      },
      body: meta,
    );
    if (start.statusCode != 200 || start.headers['location'] == null) {
      _json(start, 'Drive upload');
      throw Exception('Drive upload: HTTP ${start.statusCode}');
    }
    final session = Uri.parse(start.headers['location']!);
    const chunk = 8 * 1024 * 1024;
    final raf = await file.open();
    try {
      var pos = 0;
      var stalls = 0;
      while (pos < total) {
        final end = min(pos + chunk, total);
        await raf.setPosition(pos);
        final bytes = await raf.read(end - pos);
        http.Response? r;
        for (var attempt = 0; attempt < 4; attempt++) {
          try {
            r = await _client.put(
              session,
              headers: {
                ...await _h(),
                'Content-Length': '${bytes.length}',
                'Content-Range': 'bytes $pos-${end - 1}/$total',
              },
              body: bytes,
            );
            if (r.statusCode < 500) break;
          } catch (_) {
            if (attempt == 3) rethrow;
          }
          await Future.delayed(Duration(seconds: 2 << attempt));
        }
        if (r == null) throw Exception('Drive upload: no response');
        if (r.statusCode == 308) {
          // resume from what Google has; no Range header = nothing received yet
          final range = r.headers['range'];
          final next = range == null ? 0 : int.parse(range.split('-').last) + 1;
          stalls = next <= pos ? stalls + 1 : 0;
          if (stalls >= 3) throw Exception('Drive upload: ${tr('không tiến triển sau nhiều lần thử lại')}');
          pos = next;
          continue;
        }
        if (r.statusCode == 200 || r.statusCode == 201) {
          pos = total;
          break;
        }
        _json(r, 'Drive upload');
        throw Exception('Drive upload: HTTP ${r.statusCode}');
      }
    } finally {
      await raf.close();
    }
  }

  @override
  Future<void> delete(CloudFile f) async {
    final r = await _client.delete(
      Uri.parse('https://www.googleapis.com/drive/v3/files/${f.id}'),
      headers: await _h(),
    );
    if (r.statusCode >= 400 && r.statusCode != 404) {
      throw Exception('Drive delete: HTTP ${r.statusCode}');
    }
  }

  @override
  Future<List<CloudFile>> list() async {
    final folder = await _folderId();
    final q = "'$folder' in parents and trashed=false";
    final r = await _client.get(
      Uri.parse('https://www.googleapis.com/drive/v3/files?q=${Uri.encodeQueryComponent(q)}'
          '&orderBy=modifiedTime desc&fields=files(id,name,size,modifiedTime)&pageSize=100'),
      headers: await _h(),
    );
    return ((_json(r, 'Drive list')['files'] as List?) ?? [])
        .map((f) => CloudFile(f['id'], f['name'], int.tryParse('${f['size']}') ?? 0,
            DateTime.tryParse('${f['modifiedTime']}')))
        .toList();
  }

  @override
  Future<File> download(CloudFile f, Directory into) async {
    // streamed to disk: big backups no longer sit in memory
    final req = http.Request('GET', Uri.parse('https://www.googleapis.com/drive/v3/files/${f.id}?alt=media'))
      ..headers.addAll(await _h());
    final r = await _client.send(req);
    if (r.statusCode != 200) throw Exception('Drive download: HTTP ${r.statusCode}');
    final out = File(p.join(into.path, _safeName(f.name)));
    final sink = out.openWrite();
    await r.stream.pipe(sink);
    return out;
  }
}


/// 0.6.1: tùy chọn sao lưu Google Drive bằng Client ID / Client secret riêng
/// (OAuth client loại "TVs and Limited Input devices"), tách khỏi đăng nhập
/// Google. Dữ liệu cấu hình riêng (id `gdrive_cid`).
class GoogleDriveClientIdProvider extends GoogleDriveProvider {
  @override
  String get id => 'gdrive_cid';
  @override
  String get displayName => tr('Google Drive – Client ID');
  @override
  String get optionLabel => tr('Client ID');
  @override
  List<CloudField> get fields => [
        CloudField('client_id', 'Client ID'),
        CloudField('client_secret', 'Client secret', secret: true),
        CloudField('folder_name', tr('Tên thư mục sao lưu (mặc định YomiHub)'), hint: 'YomiHub'),
      ];
  @override
  String get help => tr('Nhập Client ID và Client secret của OAuth client riêng (Google Cloud Console › Credentials › loại "TVs and Limited Input devices", bật Google Drive API) rồi bấm Kết nối và nhập mã hiển thị ở google.com/device. Dùng quyền drive.file với thư mục sao lưu (mặc định YomiHub).');

  @override
  bool get isBuiltInConfigured => true;

  @override
  String? get unconfiguredHint => null;

  @override
  bool get _useLoopback => false;

  @override
  void _applyBuiltInDeviceClient() {}

  @override
  Future<CloudAuthPrompt?> beginAuth() async {
    if ((config['client_id'] ?? '').trim().isEmpty) {
      throw CloudInputError(tr('Hãy nhập Client ID (và Client secret) trước khi kết nối'));
    }
    return super.beginAuth();
  }
}

// ───────────────────────────── OneDrive ─────────────────────────────

class OneDriveProvider extends CloudProvider with _OAuth {
  @override
  String get id => 'onedrive';
  @override
  String get displayName => tr('OneDrive – Client ID riêng');
  @override
  String get optionLabel => tr('Client ID');
  @override
  String get family => 'onedrive';
  @override
  bool get canDelete => true;
  @override
  CloudAuthKind get authKind => CloudAuthKind.deviceCode;
  @override
  String get tokenUrl => 'https://login.microsoftonline.com/common/oauth2/v2.0/token';
  static const _scope = 'Files.ReadWrite.AppFolder offline_access';
  @override
  Map<String, String> get refreshExtra => {'scope': _scope};
  @override
  List<CloudField> get fields => [
        const CloudField('client_id', 'Application (client) ID'),
        CloudField('folder_name', tr('Tên thư mục sao lưu (mặc định YomiHub)'), hint: 'YomiHub'),
      ];
  @override
  String get help =>
      tr('portal.azure.com → App registrations → New registration (chọn "Personal Microsoft accounts and organizational accounts", Redirect URI loại Mobile & desktop: http://localhost) → Authentication → bật "Allow public client flows" (cho TV/Android). API permissions: Files.ReadWrite.AppFolder. Dán Application (client) ID vào đây. Bản sao lưu nằm trong thư mục Apps/YomiHub trên OneDrive.');

  _PkceLoopbackSession? _pkce;

  bool get _usePkceLoopback => Platform.isWindows || Platform.isLinux || Platform.isMacOS;

  String get _customSubfolder {
    final f = (config['folder_name'] ?? '').trim();
    if (f.isEmpty || f.toLowerCase() == _folderName.toLowerCase()) return '';
    return f.replaceAll(RegExp(r'^/+|/+$'), '');
  }

  String _itemEndpoint(String fileName) {
    final encFile = Uri.encodeComponent(fileName);
    final sub = _customSubfolder;
    if (sub.isEmpty) return '$_root:/$encFile';
    return '$_root:/${Uri.encodeComponent(sub)}/$encFile';
  }

  String _childrenEndpoint() {
    final sub = _customSubfolder;
    if (sub.isEmpty) return '$_root/children';
    return '$_root:/${Uri.encodeComponent(sub)}:/children';
  }

  @override
  Future<CloudAuthPrompt?> beginAuth() async {
    final clientId = (config['client_id'] ?? '').trim();
    if (clientId.isEmpty) {
      throw CloudInputError(tr('Hãy nhập Application (client) ID trước khi kết nối'));
    }
    config['client_id'] = clientId;
    if (_usePkceLoopback) {
      await _pkce?.abort();
      final pkce = await _PkceLoopbackSession.start(host: 'localhost');
      _pkce = pkce;
      final url = Uri.https('login.microsoftonline.com', '/common/oauth2/v2.0/authorize', {
        'client_id': clientId,
        'response_type': 'code',
        'redirect_uri': pkce.redirectUri,
        'response_mode': 'query',
        'scope': _scope,
        'state': pkce.state,
        'code_challenge': pkce.challenge,
        'code_challenge_method': 'S256',
        'prompt': 'select_account',
      });
      AppLogger.log('[OneDrive] Mở trình duyệt để đăng nhập Microsoft (PKCE loopback ${pkce.server.port})');
      if (!await _openExternalBrowser(url.toString())) {
        await pkce.abort();
        _pkce = null;
        throw Exception(tr('Không mở được trình duyệt để đăng nhập Microsoft'));
      }
      return null;
    }
    return _deviceStart(
      'https://login.microsoftonline.com/common/oauth2/v2.0/devicecode',
      {'client_id': clientId, 'scope': _scope},
    );
  }

  @override
  Future<void> completeAuth({String? pastedCode}) async {
    final pkce = _pkce;
    if (pkce == null) {
      return _devicePoll({});
    }
    _pkce = null;
    final code = await pkce.waitForCode(
      serviceName: 'OneDrive',
      timeoutMessage: tr('OneDrive: hết thời gian chờ đăng nhập'),
      okHeading: 'YomiHub: đã đăng nhập Microsoft',
    );
    // Public client + PKCE: never send client_secret.
    final r = await _client.post(
      Uri.parse(tokenUrl),
      headers: {'Content-Type': 'application/x-www-form-urlencoded'},
      body: _q({
        'grant_type': 'authorization_code',
        'client_id': config['client_id'] ?? '',
        'code': code,
        'redirect_uri': pkce.redirectUri,
        'code_verifier': pkce.verifier,
        'scope': _scope,
      }),
    );
    _storeTokens(_json(r, 'OneDrive sign-in'));
  }

  Future<Map<String, String>> _h() async => {'Authorization': 'Bearer ${await accessToken()}'};
  static const _root = 'https://graph.microsoft.com/v1.0/me/drive/special/approot';

  @override
  Future<void> upload(File file) async {
    final name = p.basename(file.path);
    final total = await file.length();
    final itemBase = _itemEndpoint(name);
    if (total <= 4 * 1024 * 1024) {
      final r = await _client.put(
        Uri.parse('$itemBase:/content'),
        headers: {...await _h(), 'Content-Type': 'application/octet-stream'},
        body: await file.readAsBytes(),
      );
      _json(r, 'OneDrive upload');
      return;
    }
    // Files > 4 MB require a Microsoft Graph upload session (chunk multiple of 320 KiB).
    final start = await _client.post(
      Uri.parse('$itemBase:/createUploadSession'),
      headers: {...await _h(), 'Content-Type': 'application/json'},
      body: jsonEncode({
        'item': {'@microsoft.graph.conflictBehavior': 'replace'},
      }),
    );
    final uploadUrl = '${_json(start, 'OneDrive upload session')['uploadUrl'] ?? ''}';
    if (uploadUrl.isEmpty) throw Exception(tr('OneDrive: tải lên thất bại'));
    final sessionUri = Uri.parse(uploadUrl);
    const chunk = 8 * 1024 * 1024; // 25 * 320 KiB
    final raf = await file.open();
    try {
      var pos = 0;
      while (pos < total) {
        final end = min(pos + chunk, total);
        await raf.setPosition(pos);
        final bytes = await raf.read(end - pos);
        http.Response? r;
        for (var attempt = 0; attempt < 4; attempt++) {
          try {
            r = await _client.put(
              sessionUri,
              headers: {
                'Content-Length': '${bytes.length}',
                'Content-Range': 'bytes $pos-${end - 1}/$total',
              },
              body: bytes,
            );
            if (r.statusCode < 500) break;
          } catch (_) {
            if (attempt == 3) rethrow;
          }
          await Future.delayed(Duration(seconds: 2 << attempt));
        }
        if (r == null) throw Exception(tr('OneDrive: tải lên thất bại'));
        if (r.statusCode == 200 || r.statusCode == 201 || r.statusCode == 202) {
          pos = end;
          continue;
        }
        _json(r, 'OneDrive upload');
      }
    } finally {
      await raf.close();
    }
  }

  @override
  Future<List<CloudFile>> list() async {
    // 0.7.4: đọc đủ các trang. Graph xếp theo tên nên trang đầu (200 tệp) là
    // các bản CŨ nhất: quá 200 bản thì không thấy bản mới để khôi phục.
    final items = <CloudFile>[];
    String? next = '${_childrenEndpoint()}?\$top=200&\$select=id,name,size,lastModifiedDateTime';
    for (var page = 0; next != null && page < _maxListPages; page++) {
      final r = await _client.get(Uri.parse(next), headers: await _h());
      if (page == 0 && r.statusCode == 404 && _customSubfolder.isNotEmpty) return const [];
      final d = _json(r, 'OneDrive list');
      items.addAll(((d['value'] as List?) ?? []).map((f) => CloudFile(
          f['id'], f['name'], (f['size'] as num?)?.toInt() ?? 0,
          DateTime.tryParse('${f['lastModifiedDateTime']}'))));
      final link = d['@odata.nextLink']?.toString();
      // Chỉ gửi token tới đúng máy chủ Graph.
      next = link != null && Uri.tryParse(link)?.host == 'graph.microsoft.com' ? link : null;
    }
    items.sort((a, b) => (b.modified ?? DateTime(0)).compareTo(a.modified ?? DateTime(0)));
    return items;
  }

  @override
  Future<void> delete(CloudFile f) async {
    final r = await _client.delete(
      Uri.parse('https://graph.microsoft.com/v1.0/me/drive/items/${f.id}'),
      headers: await _h(),
    );
    if (r.statusCode >= 400 && r.statusCode != 404) {
      throw Exception('OneDrive delete: HTTP ${r.statusCode}');
    }
  }

  @override
  Future<File> download(CloudFile f, Directory into) async {
    final r = await _client.get(
      Uri.parse('https://graph.microsoft.com/v1.0/me/drive/items/${f.id}/content'),
      headers: await _h(),
    );
    if (r.statusCode != 200) throw Exception('OneDrive download: HTTP ${r.statusCode}');
    return File(p.join(into.path, _safeName(f.name))).writeAsBytes(r.bodyBytes);
  }
}

// ───────────────────────────── Dropbox ─────────────────────────────

class DropboxProvider extends CloudProvider with _OAuth {
  @override
  String get id => 'dropbox';
  @override
  String get displayName => tr('Dropbox – App key riêng');
  @override
  String get optionLabel => tr('Client ID');
  @override
  String get family => 'dropbox';
  @override
  bool get canDelete => true;
  @override
  CloudAuthKind get authKind => CloudAuthKind.pasteCode;
  @override
  String get tokenUrl => 'https://api.dropboxapi.com/oauth2/token';
  @override
  List<CloudField> get fields => [
        const CloudField('client_id', 'App key'),
        CloudField('folder_name', tr('Tên thư mục sao lưu (mặc định YomiHub)'), hint: 'YomiHub'),
      ];
  @override
  String get help =>
      tr('dropbox.com/developers/apps → Create app → "Scoped access", "App folder". Tab Permissions: bật files.content.write và files.content.read. Dán App key vào đây. Bấm Kết nối, cho phép trên trình duyệt rồi dán mã Dropbox hiển thị vào app.');

  String get _customSubfolder {
    final f = (config['folder_name'] ?? '').trim();
    if (f.isEmpty || f.toLowerCase() == _folderName.toLowerCase()) return '';
    return f.replaceAll(RegExp(r'^/+|/+$'), '');
  }

  String _remotePath(String fileName) {
    final sub = _customSubfolder;
    return sub.isEmpty ? '/$fileName' : '/$sub/$fileName';
  }

  String _listPath() {
    final sub = _customSubfolder;
    return sub.isEmpty ? '' : '/$sub';
  }

  @override
  Future<CloudAuthPrompt?> beginAuth() async {
    final appKey = (config['client_id'] ?? '').trim();
    if (appKey.isEmpty) {
      throw CloudInputError(tr('Hãy nhập App key trước khi kết nối'));
    }
    config['client_id'] = appKey;
    final rnd = Random.secure();
    final verifier = base64UrlEncode(List.generate(48, (_) => rnd.nextInt(256))).replaceAll('=', '');
    config['_verifier'] = verifier;
    final challenge = base64UrlEncode(sha256.convert(ascii.encode(verifier)).bytes).replaceAll('=', '');
    final url = 'https://www.dropbox.com/oauth2/authorize?${_q({
      'client_id': appKey,
      'response_type': 'code',
      'code_challenge': challenge,
      'code_challenge_method': 'S256',
      'token_access_type': 'offline',
    })}';
    return CloudAuthPrompt(url: url, message: tr('Cho phép YomiHub trên trang Dropbox rồi dán mã vào đây.'));
  }

  @override
  Future<void> completeAuth({String? pastedCode}) async {
    // Public PKCE flow: never send client_secret.
    final r = await _client.post(
      Uri.parse(tokenUrl),
      headers: {'Content-Type': 'application/x-www-form-urlencoded'},
      body: _q({
        'grant_type': 'authorization_code',
        'code': (pastedCode ?? '').trim(),
        'client_id': config['client_id'] ?? '',
        'code_verifier': config['_verifier'] ?? '',
      }),
    );
    _storeTokens(_json(r, 'Dropbox sign-in'));
    config.remove('_verifier');
  }

  Future<Map<String, String>> _h() async => {'Authorization': 'Bearer ${await accessToken()}'};

  @override
  Future<void> upload(File file) async {
    final targetPath = _remotePath(p.basename(file.path));
    final total = await file.length();
    if (total <= 150 * 1024 * 1024) {
      final r = await _client.post(
        Uri.parse('https://content.dropboxapi.com/2/files/upload'),
        headers: {
          ...await _h(),
          'Content-Type': 'application/octet-stream',
          'Dropbox-API-Arg': jsonEncode({'path': targetPath, 'mode': 'overwrite', 'mute': true}),
        },
        body: await file.readAsBytes(),
      );
      _json(r, 'Dropbox upload');
      return;
    }
    const chunk = 8 * 1024 * 1024;
    final raf = await file.open();
    try {
      await raf.setPosition(0);
      final first = await raf.read(min(chunk, total));
      final startRes = await _client.post(
        Uri.parse('https://content.dropboxapi.com/2/files/upload_session/start'),
        headers: {
          ...await _h(),
          'Content-Type': 'application/octet-stream',
          'Dropbox-API-Arg': jsonEncode({'close': false}),
        },
        body: first,
      );
      final sessionId = '${_json(startRes, 'Dropbox session start')['session_id'] ?? ''}';
      var offset = first.length;
      while (offset < total) {
        final nextLen = min(chunk, total - offset);
        await raf.setPosition(offset);
        final bytes = await raf.read(nextLen);
        final isLast = offset + bytes.length >= total;
        if (!isLast) {
          final appRes = await _client.post(
            Uri.parse('https://content.dropboxapi.com/2/files/upload_session/append_v2'),
            headers: {
              ...await _h(),
              'Content-Type': 'application/octet-stream',
              'Dropbox-API-Arg': jsonEncode({
                'cursor': {'session_id': sessionId, 'offset': offset},
                'close': false,
              }),
            },
            body: bytes,
          );
          _json(appRes, 'Dropbox session append');
        } else {
          final finRes = await _client.post(
            Uri.parse('https://content.dropboxapi.com/2/files/upload_session/finish'),
            headers: {
              ...await _h(),
              'Content-Type': 'application/octet-stream',
              'Dropbox-API-Arg': jsonEncode({
                'cursor': {'session_id': sessionId, 'offset': offset},
                'commit': {'path': targetPath, 'mode': 'overwrite', 'mute': true},
              }),
            },
            body: bytes,
          );
          _json(finRes, 'Dropbox session finish');
        }
        offset += bytes.length;
      }
    } finally {
      await raf.close();
    }
  }

  @override
  Future<List<CloudFile>> list() async {
    final items = <CloudFile>[];
    String? cursor;
    for (var page = 0; page < _maxListPages; page++) {
      final r = await _client.post(
        Uri.parse('https://api.dropboxapi.com/2/files/list_folder${cursor == null ? '' : '/continue'}'),
        headers: {...await _h(), 'Content-Type': 'application/json'},
        body: jsonEncode(cursor == null ? {'path': _listPath(), 'limit': 200} : {'cursor': cursor}),
      );
      if (page == 0 && r.statusCode == 409 && _customSubfolder.isNotEmpty) return const [];
      final d = _json(r, 'Dropbox list');
      items.addAll(((d['entries'] as List?) ?? []).where((e) => e['.tag'] == 'file').map((f) => CloudFile(
          f['path_lower'], f['name'], (f['size'] as num?)?.toInt() ?? 0,
          DateTime.tryParse('${f['server_modified']}'))));
      cursor = d['cursor']?.toString();
      if (d['has_more'] != true || cursor == null) break;
    }
    items.sort((a, b) => (b.modified ?? DateTime(0)).compareTo(a.modified ?? DateTime(0)));
    return items;
  }

  @override
  Future<void> delete(CloudFile f) async {
    final r = await _client.post(
      Uri.parse('https://api.dropboxapi.com/2/files/delete_v2'),
      headers: {...await _h(), 'Content-Type': 'application/json'},
      body: jsonEncode({'path': f.id}),
    );
    if (r.statusCode >= 400 && r.statusCode != 409) {
      throw Exception('Dropbox delete: HTTP ${r.statusCode}');
    }
  }

  @override
  Future<File> download(CloudFile f, Directory into) async {
    final r = await _client.post(
      Uri.parse('https://content.dropboxapi.com/2/files/download'),
      headers: {...await _h(), 'Dropbox-API-Arg': jsonEncode({'path': f.id})},
    );
    if (r.statusCode != 200) throw Exception('Dropbox download: HTTP ${r.statusCode}');
    return File(p.join(into.path, _safeName(f.name))).writeAsBytes(r.bodyBytes);
  }
}

// ─────────────── 0.6.5: sign in with a Microsoft / Dropbox account ───────────────
// YomiHub Update mục 12–13: besides "own Client ID / App key", the user can
// simply sign in. The public client id of YomiHub's own registration comes
// from --dart-define (scripts/lib/yh_defines.ps1 ← secrets/); no secret is
// shipped (public client + device code / PKCE).

class YomiCloudBuiltIn {
  static const _yhMsClientId = String.fromEnvironment('YH_MS_CLIENT_ID');
  static const _msClientId = String.fromEnvironment('MS_CLIENT_ID');
  static String get microsoftClientId => _yhMsClientId.isNotEmpty ? _yhMsClientId : _msClientId;

  static const _yhDropboxAppKey = String.fromEnvironment('YH_DROPBOX_APP_KEY');
  static const _dropboxAppKey = String.fromEnvironment('DROPBOX_APP_KEY');
  static String get dropboxAppKey => _yhDropboxAppKey.isNotEmpty ? _yhDropboxAppKey : _dropboxAppKey;

  static const _yhTbClientId = String.fromEnvironment('YH_TERABOX_CLIENT_ID');
  static const _tbClientId = String.fromEnvironment('TERABOX_CLIENT_ID');
  static String get teraboxClientId => _yhTbClientId.isNotEmpty ? _yhTbClientId : _tbClientId;

  static const _yhTbClientSecret = String.fromEnvironment('YH_TERABOX_CLIENT_SECRET');
  static const _tbClientSecret = String.fromEnvironment('TERABOX_CLIENT_SECRET');
  static String get teraboxClientSecret => _yhTbClientSecret.isNotEmpty ? _yhTbClientSecret : _tbClientSecret;

  static const _yhTbPrivateSecret = String.fromEnvironment('YH_TERABOX_PRIVATE_SECRET');
  static const _tbPrivateSecret = String.fromEnvironment('TERABOX_PRIVATE_SECRET');
  static String get teraboxPrivateSecret => _yhTbPrivateSecret.isNotEmpty ? _yhTbPrivateSecret : _tbPrivateSecret;

  static const _yhTbRedirectUri = String.fromEnvironment('YH_TERABOX_REDIRECT_URI');
  static const _tbRedirectUri = String.fromEnvironment('TERABOX_REDIRECT_URI');
  static String get teraboxRedirectUri => _yhTbRedirectUri.isNotEmpty ? _yhTbRedirectUri : _tbRedirectUri;
}

class OneDriveAccountProvider extends OneDriveProvider {
  @override
  String get id => 'onedrive_acc';
  @override
  String get displayName => tr('OneDrive – Đăng nhập bằng tài khoản Microsoft');
  @override
  String get optionLabel => tr('Đăng nhập bằng tài khoản');
  @override
  List<CloudField> get fields => [
        CloudField('folder_name', tr('Tên thư mục sao lưu (mặc định YomiHub)'), hint: 'YomiHub'),
      ];
  @override
  String get help =>
      tr('Bấm Kết nối để đăng nhập tài khoản Microsoft (trên máy tính: mở trình duyệt rồi tự quay lại app; trên Android/TV: mở microsoft.com/devicelogin và nhập mã hiển thị). Bản sao lưu nằm trong thư mục Ứng dụng › YomiHub trên OneDrive.');
  @override
  bool get isBuiltInConfigured => YomiCloudBuiltIn.microsoftClientId.isNotEmpty;
  @override
  String? get unconfiguredHint => isBuiltInConfigured
      ? null
      : tr('Bản cài này chưa có cấu hình đăng nhập Microsoft – hãy dùng tùy chọn "Client ID riêng".');
  @override
  Future<CloudAuthPrompt?> beginAuth() {
    if (YomiCloudBuiltIn.microsoftClientId.isEmpty) {
      throw CloudInputError(tr('Bản cài này chưa có cấu hình đăng nhập Microsoft – hãy dùng tùy chọn "Client ID riêng".'));
    }
    config['client_id'] = YomiCloudBuiltIn.microsoftClientId;
    return super.beginAuth();
  }
}

class DropboxAccountProvider extends DropboxProvider {
  @override
  String get id => 'dropbox_acc';
  @override
  String get displayName => tr('Dropbox – Đăng nhập bằng tài khoản Dropbox');
  @override
  String get optionLabel => tr('Đăng nhập bằng tài khoản');
  @override
  List<CloudField> get fields => [
        CloudField('folder_name', tr('Tên thư mục sao lưu (mặc định YomiHub)'), hint: 'YomiHub'),
      ];
  @override
  String get help => tr('Bấm Kết nối, đăng nhập Dropbox trên trình duyệt, cho phép YomiHub rồi dán mã Dropbox hiển thị vào app. Bản sao lưu nằm trong thư mục Ứng dụng › YomiHub trên Dropbox.');
  @override
  bool get isBuiltInConfigured => YomiCloudBuiltIn.dropboxAppKey.isNotEmpty;
  @override
  String? get unconfiguredHint => isBuiltInConfigured
      ? null
      : tr('Bản cài này chưa có cấu hình đăng nhập Dropbox – hãy dùng tùy chọn "App key riêng".');
  @override
  Future<CloudAuthPrompt?> beginAuth() {
    if (YomiCloudBuiltIn.dropboxAppKey.isEmpty) {
      throw CloudInputError(tr('Bản cài này chưa có cấu hình đăng nhập Dropbox – hãy dùng tùy chọn "App key riêng".'));
    }
    config['client_id'] = YomiCloudBuiltIn.dropboxAppKey;
    return super.beginAuth();
  }
}

// ───────────────────────────── TeraBox Open Platform ─────────────────────────────

class TeraBoxProvider extends CloudProvider {
  @override
  String get id => 'terabox';
  @override
  String get displayName => tr('TeraBox – Client ID riêng');
  @override
  String get optionLabel => tr('Client ID');
  @override
  String get family => 'terabox';
  @override
  bool get canDelete => true;
  @override
  CloudAuthKind get authKind => CloudAuthKind.pasteCode;
  @override
  List<CloudField> get fields => [
        const CloudField('client_id', 'Client ID (AppKey)'),
        const CloudField('client_secret', 'Client Secret (SecretKey)', secret: true),
        const CloudField('private_secret', 'Private Secret', secret: true),
        CloudField('redirect_uri', tr('Redirect URI (nếu dùng web OAuth)'), hint: 'https://...'),
        CloudField('folder_name', tr('Tên thư mục sao lưu (mặc định YomiHub)'), hint: 'YomiHub'),
      ];
  @override
  String get help =>
      tr('TeraBox Open Platform (terabox.com/open-platform) → tạo ứng dụng để lấy Client ID (AppKey), Client Secret và Private Secret. Bấm Kết nối, đăng nhập và dán mã code. Bản sao lưu lưu trong thư mục YomiHub (mặc định /YomiHub).');

  @override
  bool get isConnected => (config['refresh_token'] ?? '').isNotEmpty;

  String get _clientId => (config['client_id'] ?? '').trim();
  String get _clientSecret => (config['client_secret'] ?? '').trim();
  String get _privateSecret => (config['private_secret'] ?? '').trim();
  String get _apiDomain {
    final d = (config['api_domain'] ?? '').trim();
    return d.isNotEmpty ? d.replaceAll(RegExp(r'/+$'), '') : 'https://www.terabox.com';
  }

  String get _uploadDomain {
    final d = (config['upload_domain'] ?? '').trim();
    return d.isNotEmpty ? d.replaceAll(RegExp(r'/+$'), '') : 'https://d.terabox.com';
  }

  String get _dir {
    final raw = (config['folder_name'] ?? '').trim();
    final name = raw.isEmpty ? _folderName : raw;
    final norm = name.replaceAll(RegExp(r'/+$'), '');
    return norm.startsWith('/') ? norm : '/$norm';
  }

  String _sign(int ts) => md5.convert(utf8.encode('${_clientId}_${ts}_${_clientSecret}_$_privateSecret')).toString();

  Map<String, dynamic> _tbJson(http.Response r, String what, {Set<int> allowErrno = const {}}) {
    final d = _json(r, 'TeraBox $what');
    final errno = (d['errno'] as num?)?.toInt() ?? 0;
    if (errno != 0 && !allowErrno.contains(errno)) {
      throw Exception('TeraBox $what: errno $errno ${d['errmsg'] ?? d['error_msg'] ?? ''}');
    }
    return d;
  }

  void _storeTokens(Map<String, dynamic> t) {
    final acc = t['access_token']?.toString() ?? '';
    if (acc.isEmpty) throw Exception('TeraBox: missing access_token');
    config['access_token'] = acc;
    if (t['refresh_token'] != null) config['refresh_token'] = '${t['refresh_token']}';
    final secs = (t['expires_in'] as num?)?.toInt() ?? 172800;
    config['expires_at'] = '${DateTime.now().millisecondsSinceEpoch + secs * 1000}';
  }

  Future<void> _fetchDomains(String tok) async {
    final r = await _client.get(
      Uri.parse('https://www.terabox.com/oauth/tokeninfo?${_q({'access_token': tok})}'),
    );
    if (r.statusCode == 200 && r.body.isNotEmpty) {
      final d = jsonDecode(r.body) as Map<String, dynamic>;
      final api = d['api_domain']?.toString() ?? '';
      final up = d['upload_domain']?.toString() ?? '';
      if (api.isNotEmpty) config['api_domain'] = api.startsWith('http') ? api : 'https://$api';
      if (up.isNotEmpty) config['upload_domain'] = up.startsWith('http') ? up : 'https://$up';
    }
  }

  Future<String> accessToken() async {
    final exp = int.tryParse(config['expires_at'] ?? '') ?? 0;
    if ((config['access_token'] ?? '').isNotEmpty &&
        DateTime.now().millisecondsSinceEpoch < exp - 60000) {
      return config['access_token']!;
    }
    final ts = DateTime.now().millisecondsSinceEpoch ~/ 1000;
    final r = await _client.post(
      Uri.parse('https://www.terabox.com/oauth/refreshtoken'),
      headers: {'Content-Type': 'application/x-www-form-urlencoded'},
      body: _q({
        'client_id': _clientId,
        'client_secret': _clientSecret,
        'refresh_token': config['refresh_token'] ?? '',
        'timestamp': '$ts',
        'sign': _sign(ts),
      }),
    );
    _storeTokens(_tbJson(r, 'token refresh'));
    await _fetchDomains(config['access_token']!);
    await CloudBackupService.instance.save(this);
    return config['access_token']!;
  }

  @override
  Future<CloudAuthPrompt?> beginAuth() async {
    if (_clientId.isEmpty || _clientSecret.isEmpty || _privateSecret.isEmpty) {
      throw CloudInputError(tr('Hãy nhập Client ID, Client Secret và Private Secret trước khi kết nối'));
    }
    final redir = (config['redirect_uri'] ?? '').trim();
    final url = redir.isEmpty
        ? 'https://www.terabox.com/wap/outside/login?${_q({'clientId': _clientId})}'
        : 'https://www.terabox.com/oauth/authorize?${_q({
            'client_id': _clientId,
            'response_type': 'code',
            'redirect_uri': redir,
          })}';
    return CloudAuthPrompt(
      url: url,
      message: tr('Đăng nhập TeraBox trên trình duyệt, cấp quyền cho YomiHub rồi dán mã code (hoặc URL chứa code=) vào đây.'),
    );
  }

  @override
  Future<void> completeAuth({String? pastedCode}) async {
    final raw = (pastedCode ?? '').trim();
    final code = Uri.tryParse(raw)?.queryParameters['code'] ?? raw;
    if (code.isEmpty) {
      throw CloudInputError(tr('Hãy dán mã xác nhận (hoặc URL chuyển hướng chứa code=)'));
    }
    final ts = DateTime.now().millisecondsSinceEpoch ~/ 1000;
    final r = await _client.post(
      Uri.parse('https://www.terabox.com/oauth/gettoken'),
      headers: {'Content-Type': 'application/x-www-form-urlencoded'},
      body: _q({
        'client_id': _clientId,
        'client_secret': _clientSecret,
        'grant_type': 'authorization_code',
        'code': code,
        'timestamp': '$ts',
        'sign': _sign(ts),
        if ((config['redirect_uri'] ?? '').trim().isNotEmpty) 'redirect_uri': config['redirect_uri']!.trim(),
      }),
    );
    _storeTokens(_tbJson(r, 'sign-in'));
    await _fetchDomains(config['access_token']!);
  }

  Future<void> _ensureDir(String tok) async {
    final check = await _client.get(
      Uri.parse('$_apiDomain/openapi/api/list?${_q({'access_tokens': tok, 'dir': _dir, 'path': '1', 'num': '1'})}'),
    );
    final d = _tbJson(check, 'mkdir check', allowErrno: {-9});
    if ((d['errno'] as num?)?.toInt() == -9) {
      final mk = await _client.post(
        Uri.parse('$_apiDomain/openapi/api/create?${_q({'access_tokens': tok})}'),
        headers: {'Content-Type': 'application/x-www-form-urlencoded'},
        body: _q({'path': _dir, 'isdir': '1', 'rtype': '0'}),
      );
      _tbJson(mk, 'mkdir', allowErrno: {-8});
    }
  }

  @override
  Future<void> upload(File file) async {
    final tok = await accessToken();
    await _ensureDir(tok);
    final remotePath = '$_dir/${p.basename(file.path)}';
    final total = await file.length();
    const blockSize = 4 * 1024 * 1024;
    final blockList = <String>[];
    final raf = await file.open();
    try {
      var pos = 0;
      while (pos < total || (total == 0 && blockList.isEmpty)) {
        final end = min(pos + blockSize, total);
        await raf.setPosition(pos);
        final chunk = await raf.read(end - pos);
        blockList.add(md5.convert(chunk).toString());
        pos = end;
        if (total == 0) break;
      }
      final preRes = await _client.post(
        Uri.parse('$_apiDomain/openapi/api/precreate?${_q({'access_tokens': tok})}'),
        headers: {'Content-Type': 'application/x-www-form-urlencoded'},
        body: _q({
          'path': remotePath,
          'size': '$total',
          'isdir': '0',
          'autoinit': '1',
          'rtype': '3',
          'block_list': jsonEncode(blockList),
        }),
      );
      final pre = _tbJson(preRes, 'precreate');
      if ((pre['return_type'] as num?)?.toInt() == 2) return;
      final uploadId = '${pre['uploadid'] ?? ''}';
      for (var i = 0; i < blockList.length; i++) {
        final start = i * blockSize;
        final len = min(blockSize, total - start);
        await raf.setPosition(start);
        final chunk = await raf.read(len);
        final req = http.MultipartRequest(
          'POST',
          Uri.parse('$_uploadDomain/rest/2.0/pcs/superfile2?${_q({
            'method': 'upload',
            'access_tokens': tok,
            'type': 'tmpfile',
            'path': remotePath,
            'uploadid': uploadId,
            'partseq': '$i',
          })}'),
        )..files.add(http.MultipartFile.fromBytes('file', chunk, filename: p.basename(file.path)));
        final upRes = await http.Response.fromStream(await _client.send(req));
        _tbJson(upRes, 'chunk $i');
      }
      final createRes = await _client.post(
        Uri.parse('$_apiDomain/openapi/api/create?${_q({'access_tokens': tok})}'),
        headers: {'Content-Type': 'application/x-www-form-urlencoded'},
        body: _q({
          'path': remotePath,
          'size': '$total',
          'isdir': '0',
          'uploadid': uploadId,
          'rtype': '3',
          'block_list': jsonEncode(blockList),
        }),
      );
      _tbJson(createRes, 'create');
    } finally {
      await raf.close();
    }
  }

  @override
  Future<List<CloudFile>> list() async {
    final tok = await accessToken();
    final items = <CloudFile>[];
    const pageSize = 200;
    final seen = <String>{};
    for (var page = 1; page <= _maxListPages; page++) {
      final r = await _client.get(
        Uri.parse('$_apiDomain/openapi/api/list?${_q({'access_tokens': tok, 'dir': _dir, 'path': '$page', 'num': '$pageSize'})}'),
      );
      final d = _tbJson(r, 'list page $page', allowErrno: {-9});
      if ((d['errno'] as num?)?.toInt() == -9) break;
      final pageItems = (d['list'] as List?) ?? const [];
      // Máy chủ bỏ qua số trang thì trang sau lặp lại trang trước: dừng, không nhân đôi.
      final fresh = pageItems.whereType<Map>().where((f) => seen.add('${f['path'] ?? f['fs_id'] ?? ''}')).toList();
      if (fresh.isEmpty) break;
      for (final f in fresh) {
        if ((f['isdir'] as num?)?.toInt() == 1) continue;
        final mtime = (f['server_mtime'] as num?)?.toInt();
        items.add(CloudFile(
          '${f['path'] ?? ''}',
          '${f['server_filename'] ?? ''}',
          (f['size'] as num?)?.toInt() ?? 0,
          mtime != null ? DateTime.fromMillisecondsSinceEpoch(mtime * 1000) : null,
        ));
      }
      if (pageItems.length < pageSize) break;
    }
    items.sort((a, b) => (b.modified ?? DateTime(0)).compareTo(a.modified ?? DateTime(0)));
    return items;
  }

  @override
  Future<void> delete(CloudFile f) async {
    final tok = await accessToken();
    final r = await _client.post(
      Uri.parse('$_apiDomain/openapi/api/filemanager?${_q({'access_tokens': tok, 'opera': 'delete'})}'),
      headers: {'Content-Type': 'application/x-www-form-urlencoded'},
      body: _q({'filelist': jsonEncode([f.id])}),
    );
    _tbJson(r, 'delete');
  }

  @override
  Future<File> download(CloudFile f, Directory into) async {
    final tok = await accessToken();
    final metaRes = await _client.get(
      Uri.parse('$_apiDomain/openapi/api/filemetas?${_q({
        'access_tokens': tok,
        'target': jsonEncode([f.id]),
        'dlink': '1',
      })}'),
    );
    final meta = _tbJson(metaRes, 'filemetas');
    final list = (meta['list'] as List?) ?? (meta['info'] as List?) ?? const [];
    final dlink = list.isNotEmpty && list.first is Map ? '${(list.first as Map)['dlink'] ?? ''}' : '';
    if (dlink.isEmpty) throw Exception('TeraBox download: missing dlink');
    final dlUri = Uri.parse(dlink);
    final req = http.Request('GET', dlUri);
    final r = await _client.send(req);
    if (r.statusCode != 200) throw Exception('TeraBox download: HTTP ${r.statusCode}');
    final out = File(p.join(into.path, _safeName(f.name)));
    await r.stream.pipe(out.openWrite());
    return out;
  }
}

class TeraBoxAccountProvider extends TeraBoxProvider {
  @override
  String get id => 'terabox_acc';
  @override
  String get displayName => tr('TeraBox – Đăng nhập bằng tài khoản TeraBox');
  @override
  String get optionLabel => tr('Đăng nhập bằng tài khoản');
  @override
  List<CloudField> get fields => [
        CloudField('folder_name', tr('Tên thư mục sao lưu (mặc định YomiHub)'), hint: 'YomiHub'),
      ];
  @override
  String get help =>
      tr('Bấm Kết nối để đăng nhập tài khoản TeraBox trên trình duyệt và dán mã xác nhận. Bản sao lưu nằm trong thư mục YomiHub.');
  @override
  bool get isBuiltInConfigured =>
      YomiCloudBuiltIn.teraboxClientId.isNotEmpty &&
      YomiCloudBuiltIn.teraboxClientSecret.isNotEmpty &&
      YomiCloudBuiltIn.teraboxPrivateSecret.isNotEmpty;
  @override
  String? get unconfiguredHint => isBuiltInConfigured
      ? null
      : tr('Bản cài này chưa có cấu hình đăng nhập TeraBox – hãy dùng tùy chọn "Client ID riêng".');
  @override
  Future<CloudAuthPrompt?> beginAuth() {
    if (YomiCloudBuiltIn.teraboxClientId.isEmpty ||
        YomiCloudBuiltIn.teraboxClientSecret.isEmpty ||
        YomiCloudBuiltIn.teraboxPrivateSecret.isEmpty) {
      throw CloudInputError(
          tr('Bản cài này chưa có cấu hình đăng nhập TeraBox – hãy dùng tùy chọn "Client ID riêng".'));
    }
    config['client_id'] = YomiCloudBuiltIn.teraboxClientId;
    config['client_secret'] = YomiCloudBuiltIn.teraboxClientSecret;
    config['private_secret'] = YomiCloudBuiltIn.teraboxPrivateSecret;
    if (YomiCloudBuiltIn.teraboxRedirectUri.isNotEmpty) {
      config['redirect_uri'] = YomiCloudBuiltIn.teraboxRedirectUri;
    }
    return super.beginAuth();
  }
}

// ───────────────────────────── WebDAV ─────────────────────────────

class WebDavProvider extends CloudProvider {
  @override
  String get id => 'webdav';
  @override
  String get displayName => 'WebDAV (Nextcloud, pCloud, Koofr, …)';
  @override
  CloudAuthKind get authKind => CloudAuthKind.credentials;
  @override
  List<CloudField> get fields => [
        CloudField('url', tr('Địa chỉ WebDAV'), hint: 'https://cloud.example.com/remote.php/dav/files/ten/'),
        CloudField('user', tr('Tài khoản')),
        CloudField('password', tr('Mật khẩu / app password'), secret: true),
      ];
  @override
  bool get canDelete => true;
  @override
  String get help => tr('Dùng cho mọi dịch vụ hỗ trợ WebDAV. Bản sao lưu được lưu trong thư mục YomiHub.');
  @override
  bool get isConnected => (config['url'] ?? '').isNotEmpty && config['ok'] == '1';

  String get _base {
    var u = config['url'] ?? '';
    if (!u.endsWith('/')) u += '/';
    return '$u$_folderName/';
  }

  Map<String, String> get _h => {
        'Authorization': 'Basic ${base64Encode(utf8.encode('${config['user'] ?? ''}:${config['password'] ?? ''}'))}',
      };

  Future<http.StreamedResponse> _send(String method, String url, {Map<String, String>? headers, List<int>? body}) {
    final req = http.Request(method, Uri.parse(url))..headers.addAll({..._h, ...?headers});
    if (body != null) req.bodyBytes = body;
    return _client.send(req);
  }

  @override
  Future<CloudAuthPrompt?> beginAuth() async => null;

  @override
  Future<void> completeAuth({String? pastedCode}) async {
    final r = await _send('MKCOL', _base);
    // 201 created, 405 already exists
    if (r.statusCode != 201 && r.statusCode != 405 && r.statusCode != 301) {
      throw Exception('WebDAV: HTTP ${r.statusCode}');
    }
    config['ok'] = '1';
  }

  @override
  Future<void> upload(File file) async {
    final r = await _send('PUT', '$_base${Uri.encodeComponent(p.basename(file.path))}',
        headers: {'Content-Type': 'application/octet-stream'}, body: await file.readAsBytes());
    if (r.statusCode >= 300) throw Exception('WebDAV upload: HTTP ${r.statusCode}');
  }

  @override
  Future<List<CloudFile>> list() async {
    final r = await _send('PROPFIND', _base, headers: {'Depth': '1', 'Content-Type': 'application/xml'});
    final xml = await r.stream.bytesToString();
    if (r.statusCode >= 300) throw Exception('WebDAV list: HTTP ${r.statusCode}');
    final out = <CloudFile>[];
    for (final m in RegExp(r'<(?:\w+:)?response>(.*?)</(?:\w+:)?response>', dotAll: true).allMatches(xml)) {
      final block = m.group(1)!;
      final href = RegExp(r'<(?:\w+:)?href>([^<]+)<').firstMatch(block)?.group(1);
      if (href == null || href.endsWith('/')) continue;
      final name = Uri.decodeComponent(href.split('/').last);
      final size = int.tryParse(RegExp(r'<(?:\w+:)?getcontentlength>(\d+)<').firstMatch(block)?.group(1) ?? '') ?? 0;
      final mod = RegExp(r'<(?:\w+:)?getlastmodified>([^<]+)<').firstMatch(block)?.group(1);
      DateTime? dt;
      try {
        dt = mod == null ? null : HttpDate.parse(mod);
      } catch (_) {}
      out.add(CloudFile('$_base${Uri.encodeComponent(name)}', name, size, dt));
    }
    out.sort((a, b) => (b.modified ?? DateTime(0)).compareTo(a.modified ?? DateTime(0)));
    return out;
  }

  @override
  Future<void> delete(CloudFile f) async {
    final r = await _send('DELETE', f.id);
    if (r.statusCode >= 400 && r.statusCode != 404) {
      throw Exception('WebDAV delete: HTTP ${r.statusCode}');
    }
  }

  @override
  Future<File> download(CloudFile f, Directory into) async {
    final r = await _send('GET', f.id);
    if (r.statusCode != 200) throw Exception('WebDAV download: HTTP ${r.statusCode}');
    final file = File(p.join(into.path, _safeName(f.name)));
    await r.stream.pipe(file.openWrite());
    return file;
  }
}

// ───────────────────── Rclone (YomiHub 0.4.4) ─────────────────────

/// Any of rclone's 70+ storage backends (Google Drive, OneDrive, Dropbox,
/// Google Photos, S3, Mega, pCloud, Box, SFTP…) through rclone's remote
/// control API (`rclone rcd`), as in the Rclone / Cyberduck / FreeFileSync
/// projects of the sheet. One rclone instance on a PC or NAS serves every
/// device; nothing has to be registered with each provider.
class RcloneProvider extends CloudProvider {
  @override
  String get id => 'rclone';
  @override
  String get displayName => 'Rclone (Google Drive, OneDrive, Dropbox, Mega, S3… qua rclone rcd)';
  @override
  CloudAuthKind get authKind => CloudAuthKind.credentials;
  @override
  List<CloudField> get fields => [
        CloudField('url', tr('Địa chỉ rclone rcd'), hint: 'http://192.168.1.10:5572'),
        CloudField('remote', tr('Remote và thư mục'), hint: 'gdrive:  hoặc  onedrive:Backups'),
        CloudField('user', tr('Tài khoản (--rc-user)')),
        CloudField('password', tr('Mật khẩu (--rc-pass)'), secret: true),
      ];
  @override
  bool get canDelete => true;
  @override
  String get help => tr('Chạy trên máy tính/NAS: rclone rcd --rc-addr :5572 --rc-user TEN --rc-pass MATKHAU --rc-serve. '
      'Remote được tạo bằng "rclone config" (Google Drive, OneDrive, Dropbox, Mega…). Bản sao lưu nằm trong thư mục YomiHub của remote.');
  @override
  bool get isConnected => (config['url'] ?? '').isNotEmpty && config['ok'] == '1';

  String get _url {
    var u = (config['url'] ?? '').trim();
    while (u.endsWith('/')) {
      u = u.substring(0, u.length - 1);
    }
    return u;
  }

  /// "gdrive:Backups" → fs "gdrive:", path "Backups/YomiHub".
  (String, String) get _fsPath {
    final r = (config['remote'] ?? '').trim();
    final i = r.indexOf(':');
    final fs = i < 0 ? '$r:' : r.substring(0, i + 1);
    var base = i < 0 ? '' : r.substring(i + 1);
    while (base.endsWith('/')) {
      base = base.substring(0, base.length - 1);
    }
    return (fs, base.isEmpty ? _folderName : '$base/$_folderName');
  }

  Map<String, String> get _h => {
        if ((config['user'] ?? '').isNotEmpty)
          'Authorization': 'Basic ${base64Encode(utf8.encode('${config['user']}:${config['password'] ?? ''}'))}',
      };

  Future<Map<String, dynamic>> _rc(String cmd, Map<String, dynamic> body) async {
    final r = await _client.post(Uri.parse('$_url/$cmd'),
        headers: {..._h, 'Content-Type': 'application/json'}, body: jsonEncode(body));
    return _json(r, 'rclone $cmd');
  }

  @override
  Future<CloudAuthPrompt?> beginAuth() async => null;

  @override
  Future<void> completeAuth({String? pastedCode}) async {
    if ((config['remote'] ?? '').trim().isEmpty) throw Exception(tr('Chưa nhập remote (ví dụ gdrive:)'));
    await _rc('rc/noop', {});
    final (fs, path) = _fsPath;
    await _rc('operations/mkdir', {'fs': fs, 'remote': path});
    config['ok'] = '1';
  }

  @override
  Future<void> upload(File file) async {
    final (fs, path) = _fsPath;
    final req = http.MultipartRequest('POST',
        Uri.parse('$_url/operations/uploadfile').replace(queryParameters: {'fs': fs, 'remote': path}))
      ..headers.addAll(_h)
      ..files.add(await http.MultipartFile.fromPath('file0', file.path, filename: p.basename(file.path)));
    final r = await http.Response.fromStream(await _client.send(req));
    _json(r, 'rclone upload');
  }

  @override
  Future<List<CloudFile>> list() async {
    final (fs, path) = _fsPath;
    final j = await _rc('operations/list', {'fs': fs, 'remote': path});
    final out = <CloudFile>[];
    for (final e in (j['list'] as List? ?? const [])) {
      if (e is! Map || e['IsDir'] == true) continue;
      out.add(CloudFile('${e['Path']}', '${e['Name']}', (e['Size'] as num?)?.toInt() ?? 0,
          DateTime.tryParse('${e['ModTime'] ?? ''}')));
    }
    out.sort((a, b) => (b.modified ?? DateTime(0)).compareTo(a.modified ?? DateTime(0)));
    return out;
  }

  @override
  Future<void> delete(CloudFile f) async {
    final (fs, _) = _fsPath;
    await _rc('operations/deletefile', {'fs': fs, 'remote': f.id});
  }

  @override
  Future<File> download(CloudFile f, Directory into) async {
    final (fs, _) = _fsPath;
    // needs `rclone rcd --rc-serve`: GET /[remote:]/path
    final r = await _client.get(Uri.parse('$_url/[$fs]/${f.id.split('/').map(Uri.encodeComponent).join('/')}'), headers: _h);
    if (r.statusCode != 200) throw Exception('rclone download: HTTP ${r.statusCode} (${tr('cần chạy rclone rcd với --rc-serve')})');
    final file = File(p.join(into.path, _safeName(f.name)));
    await file.writeAsBytes(r.bodyBytes, flush: true);
    return file;
  }
}

// ───────────────────── MediaFire (YomiHub 0.4.4) ─────────────────────

/// MediaFire (Mediafire Project of the sheet: mediafire_bulk_downloader),
/// via the public REST API 1.5 with an email + password session (token v1,
/// renewed for every operation so no per-call signature is needed).
class MediaFireProvider extends CloudProvider {
  @override
  String get id => 'mediafire';
  @override
  String get displayName => 'MediaFire';
  @override
  CloudAuthKind get authKind => CloudAuthKind.credentials;
  @override
  List<CloudField> get fields => [
        CloudField('email', 'Email'),
        CloudField('password', tr('Mật khẩu'), secret: true),
        CloudField('app_id', 'Application ID', hint: '42511'),
      ];
  @override
  bool get canDelete => true;
  @override
  String get help => tr('Đăng nhập bằng email và mật khẩu MediaFire. Bản sao lưu được tải lên thư mục YomiHub trong tài khoản. '
      'Application ID để trống sẽ dùng mã mặc định của SDK MediaFire (42511).');
  @override
  bool get isConnected => (config['folder_key'] ?? '').isNotEmpty;

  static const _api = 'https://www.mediafire.com/api/1.5';

  Map<String, dynamic> _mf(http.Response r, String what) {
    final j = _json(r, 'MediaFire $what');
    final resp = j['response'] as Map<String, dynamic>? ?? const {};
    if ('${resp['result']}' != 'Success') {
      throw Exception('MediaFire $what: ${resp['message'] ?? resp['error'] ?? 'lỗi'}');
    }
    return resp;
  }

  Future<String> _token() async {
    final email = (config['email'] ?? '').trim();
    final pass = config['password'] ?? '';
    final app = (config['app_id'] ?? '').trim().isEmpty ? '42511' : config['app_id']!.trim();
    final sig = sha1.convert(utf8.encode('$email$pass$app')).toString();
    final r = await _client.post(Uri.parse('$_api/user/get_session_token.php'),
        headers: {'Content-Type': 'application/x-www-form-urlencoded'},
        body: _q({'email': email, 'password': pass, 'application_id': app, 'signature': sig, 'response_format': 'json'}));
    return '${_mf(r, 'đăng nhập')['session_token']}';
  }

  Future<Map<String, dynamic>> _call(String path, String token, Map<String, String> q) async {
    final r = await _client.post(Uri.parse('$_api/$path'),
        headers: {'Content-Type': 'application/x-www-form-urlencoded'},
        body: _q({...q, 'session_token': token, 'response_format': 'json'}));
    return _mf(r, path);
  }

  @override
  Future<CloudAuthPrompt?> beginAuth() async => null;

  @override
  Future<void> completeAuth({String? pastedCode}) async {
    final t = await _token();
    final c = await _call('folder/get_content.php', t, {'content_type': 'folders', 'chunk_size': '1000'});
    final folders = ((c['folder_content'] as Map?)?['folders'] as List?) ?? const [];
    final hit = folders.whereType<Map>().where((f) => f['name'] == _folderName).firstOrNull;
    if (hit != null) {
      config['folder_key'] = '${hit['folderkey']}';
    } else {
      final n = await _call('folder/create.php', t, {'foldername': _folderName});
      config['folder_key'] = '${n['folder_key'] ?? n['folderkey']}';
    }
  }

  @override
  Future<void> upload(File file) async {
    final t = await _token();
    final bytes = await file.readAsBytes();
    final r = await _client.post(
      Uri.parse('$_api/upload/simple.php').replace(queryParameters: {
        'session_token': t,
        'folder_key': config['folder_key'] ?? '',
        'action_on_duplicate': 'replace',
        'response_format': 'json',
      }),
      headers: {
        'Content-Type': 'application/octet-stream',
        'x-filename': p.basename(file.path),
        'x-filesize': '${bytes.length}',
      },
      body: bytes,
    );
    final up = _mf(r, 'upload');
    final key = '${(up['doupload'] as Map?)?['key'] ?? ''}';
    if (key.isEmpty) return;
    // wait until MediaFire has stored the file (status 99 = done)
    for (var i = 0; i < 30; i++) {
      await Future<void>.delayed(const Duration(seconds: 2));
      final pr = await _client.post(Uri.parse('$_api/upload/poll_upload.php'),
          headers: {'Content-Type': 'application/x-www-form-urlencoded'},
          body: _q({'key': key, 'session_token': t, 'response_format': 'json'}));
      final d = (_mf(pr, 'poll')['doupload'] as Map?) ?? const {};
      if ('${d['status']}' == '99') {
        final err = '${d['fileerror'] ?? ''}';
        if (err.isNotEmpty && err != '0') throw Exception('MediaFire upload: lỗi tệp $err');
        return;
      }
    }
  }

  @override
  Future<List<CloudFile>> list() async {
    final t = await _token();
    final c = await _call('folder/get_content.php', t,
        {'folder_key': config['folder_key'] ?? '', 'content_type': 'files', 'chunk_size': '1000'});
    final files = ((c['folder_content'] as Map?)?['files'] as List?) ?? const [];
    final out = <CloudFile>[
      for (final f in files.whereType<Map>())
        CloudFile('${f['quickkey']}', '${f['filename']}', int.tryParse('${f['size']}') ?? 0,
            DateTime.tryParse('${f['created'] ?? ''}'.replaceFirst(' ', 'T'))),
    ];
    out.sort((a, b) => (b.modified ?? DateTime(0)).compareTo(a.modified ?? DateTime(0)));
    return out;
  }

  @override
  Future<void> delete(CloudFile f) async {
    final t = await _token();
    await _call('file/delete.php', t, {'quick_key': f.id});
  }

  @override
  Future<File> download(CloudFile f, Directory into) async {
    final t = await _token();
    final l = await _call('file/get_links.php', t, {'quick_key': f.id, 'link_type': 'direct_download'});
    final links = (l['links'] as List?) ?? const [];
    final url = links.isEmpty ? '' : '${(links.first as Map)['direct_download'] ?? ''}';
    if (url.isEmpty) throw Exception('MediaFire: không lấy được liên kết tải');
    final r = await _client.get(Uri.parse(url));
    if (r.statusCode != 200) throw Exception('MediaFire download: HTTP ${r.statusCode}');
    final file = File(p.join(into.path, _safeName(f.name)));
    await file.writeAsBytes(r.bodyBytes, flush: true);
    return file;
  }
}

// ───────────────────────────── Telegram ─────────────────────────────

class TelegramProvider extends CloudProvider {
  TelegramProvider({http.Client? client}) : _clientOverride = client;
  final http.Client? _clientOverride;
  // 0.4.5 (sheet "YomiHub Update": "Kiểm tra lỗi của tính năng sao lưu bằng
  // Telegram"). Faults found in the 0.4.4 code:
  //  1. Bot API limits: sendDocument accepts ≤ 50 MB and getFile only serves
  //     files ≤ 20 MB, so any backup > 20 MB uploaded but could never be
  //     restored ("file is too big"), > 50 MB failed outright (HTTP 413).
  //     -> backups are sent in parts of 19 MB and joined again on restore.
  //  2. api.telegram.org is blocked by Vietnamese ISPs: a plain http.Client
  //     ignored "VPN & DNS" (Tor / proxy / DoH). -> MClient (same routing as
  //     the extensions); network errors explain that a VPN is needed.
  //  3. Error texts contained the request URL, i.e. the bot token, and were
  //     written to the application log. -> token is masked everywhere.
  //  4. Token / chat id were not trimmed (pasted with spaces/newlines) and the
  //     chat id was never checked: "chat not found" only showed up at the
  //     first backup. -> completeAuth checks getMe + getChat.
  //  5. No timeouts: a stalled upload hung the backup forever.
  static const partSize = 19 * 1024 * 1024;

  @override
  String get id => 'telegram';
  @override
  String get displayName => 'Telegram (bot)';
  @override
  CloudAuthKind get authKind => CloudAuthKind.credentials;
  @override
  bool get canRestore => true;
  @override
  bool get canDelete => true;
  @override
  List<CloudField> get fields => [
        CloudField('token', 'Bot token', secret: true, hint: '123456:ABC-DEF…'),
        CloudField('chat_id', 'Chat ID', hint: tr('Để trống để tự lấy sau khi nhắn /start cho bot')),
      ];
  @override
  String get help =>
      tr('Tạo bot bằng @BotFather để lấy token. Nhắn /start cho bot; Chat ID có thể để trống – YomiHub tự lấy từ tin nhắn gần nhất của bot. Hỗ trợ tự động sao lưu và khôi phục trực tiếp qua Telegram.');
  // 0.4.5 (thử tải lên thật trên Xiaomi 15T, 30/10 14:25): màn hình ghi
  // "Đã kết nối" nhưng cấu hình đã lưu chỉ còn cờ `ok` – không có Bot token /
  // Chat ID. Mọi lần tự sao lưu đều thất bại ("Nhập đủ Bot token và Chat
  // ID") trong khi người dùng tưởng đang sao lưu. Chỉ coi là đã kết nối khi
  // có đủ cả hai; nếu thiếu, màn hình hiện "Chưa kết nối" và nút Kết nối.
  @override
  bool get isConnected => config['ok'] == '1' && _token.isNotEmpty && _chat.isNotEmpty;

  String get _token => (config['token'] ?? '').trim();
  String get _chat => (config['chat_id'] ?? '').trim();
  String _api(String method) => 'https://api.telegram.org/bot$_token/$method';

  http.Client get _tg => _clientOverride ?? MClient.init(reqcopyWith: {'useDartHttpClient': true});

  /// Removes the bot token from any text that may reach the UI or the log.
  String _mask(Object e) => maskToken('$e', _token);

  static String maskToken(String t, String token) {
    if (token.isNotEmpty) {
      t = t.replaceAll(token, '<token>');
      final enc = Uri.encodeComponent(token);
      if (enc != token) t = t.replaceAll(enc, '<token>');
    }
    return t.replaceAll(RegExp(r'bot\d+:[A-Za-z0-9_-]{20,}'), 'bot<token>');
  }

  /// `backup.yomihub.part02of05` – parts sort by name and carry their count.
  static String partName(String file, int index, int count) =>
      '$file.part${(index + 1).toString().padLeft(2, '0')}of${count.toString().padLeft(2, '0')}';

  Never _fail(String what, Object e) {
    final msg = _mask(e);
    final l = msg.toLowerCase();
    final net = e is SocketException ||
        e is TimeoutException ||
        e is http.ClientException ||
        l.contains('connection') ||
        l.contains('handshake') ||
        l.contains('failed host lookup');
    throw Exception(net
        ? '$what: $msg – ${tr('Không kết nối được api.telegram.org (thường bị nhà mạng chặn): bật Cloudflare WARP / Tor / Proxy trong "VPN & DNS" rồi thử lại.')}'
        : '$what: $msg');
  }

  Map<String, dynamic> _tgJson(http.Response r, String what) {
    Map<String, dynamic>? d;
    try {
      d = jsonDecode(utf8.decode(r.bodyBytes)) as Map<String, dynamic>;
    } catch (_) {}
    if (r.statusCode == 200 && d?['ok'] == true) return d!;
    final desc = d?['description']?.toString() ?? 'HTTP ${r.statusCode}';
    var hint = '';
    final l = desc.toLowerCase();
    if (r.statusCode == 401 || l.contains('unauthorized')) {
      hint = tr('Bot token sai hoặc đã bị thu hồi – lấy lại token từ @BotFather.');
    } else if (l.contains('chat not found')) {
      hint = tr('Không tìm thấy Chat ID – nhắn /start cho bot (hoặc thêm bot vào nhóm/kênh) và kiểm tra lại Chat ID.');
      hint += '\n${tr('Để trống để tự lấy sau khi nhắn /start cho bot')}';
    } else if (l.contains('chat_id is empty') || l.contains('chat_id is required')) {
      hint = tr('Chat ID đang để trống – vui lòng nhập Chat ID cá nhân hoặc nhóm/kênh trong Cài đặt Sao lưu.');
    } else if (l.contains('bot was blocked') || l.contains('forbidden')) {
      hint = tr('Bot không được phép gửi vào cuộc trò chuyện này – bỏ chặn bot / cấp quyền đăng bài cho bot trong kênh.');
    } else if (r.statusCode == 413 || l.contains('too big') || l.contains('too large')) {
      hint = tr('Tệp vượt giới hạn của Telegram Bot API.');
    } else if (r.statusCode == 429) {
      hint = tr('Telegram giới hạn tần suất – thử lại sau ít phút.');
    }
    throw Exception('$what: ${_mask(desc)}${hint.isEmpty ? '' : ' – $hint'}');
  }

  @override
  Future<CloudAuthPrompt?> beginAuth() async => null;

  @override
  Future<void> completeAuth({String? pastedCode}) async {
    config['token'] = _token;
    config['chat_id'] = _chat;
    if (_token.isEmpty) {
      throw Exception(tr('Nhập Bot token (lấy từ @BotFather).'));
    }
    try {
      _tgJson(await _tg.get(Uri.parse(_api('getMe'))).timeout(const Duration(seconds: 30)), 'Telegram getMe');
      // 0.4.9 (logs_6: "chat_id is empty", "chat not found"): like Kotatsu,
      // the Chat ID can be left empty – it is read from the newest message
      // the user sent to the bot (/start) or posted in a channel/group with it.
      if (_chat.isEmpty) {
        final found = await _detectChatId(wait: true);
        if (found == null) {
          throw Exception(tr('Chưa tìm thấy Chat ID: mở Telegram, nhắn /start cho bot (hoặc thêm bot vào nhóm/kênh và gửi 1 tin), rồi bấm Kết nối lại.'));
          // (0.5.2: the connect button now waits ~55 s for that message)
        }
        config['chat_id'] = found;
      }
      _tgJson(
          await _tg
              .get(Uri.parse('${_api('getChat')}?chat_id=${Uri.encodeQueryComponent(_chat)}'))
              .timeout(const Duration(seconds: 30)),
          'Telegram getChat');
    } catch (e) {
      config['ok'] = '0';
      AppLogger.log('[Đồng bộ đám mây] Telegram: kết nối thất bại: ${_mask(e)}', logLevel: LogLevel.warning);
      if (e is Exception && '$e'.contains('Telegram get')) rethrow;
      _fail('Telegram', e);
    }
    config['ok'] = '1';
  }

  /// Newest chat that talked to the bot (private /start, group or channel).
  ///
  /// 0.5.2 (logs 2, 03/11 12:26: "Chưa tìm thấy Chat ID" twice in 7 s):
  /// getUpdates only keeps ~24 h of messages and answers 409 while the bot
  /// has a webhook. The webhook is now removed when that happens, and with
  /// [wait] the app long-polls up to ~55 s so a /start sent right after
  /// pressing "Kết nối" is found instead of failing at once.
  Future<String?> _detectChatId({bool wait = false}) async {
    const allowed = 'allowed_updates=%5B%22message%22,%22channel_post%22,%22my_chat_member%22%5D';
    String? pick(Map<String, dynamic> d) {
      final updates = (d['result'] as List? ?? const []).reversed;
      for (final u in updates) {
        final m = (u as Map)['message'] ?? u['channel_post'] ?? u['my_chat_member'];
        final id = (m is Map ? m['chat'] : null) is Map ? m['chat']['id'] : null;
        if (id != null) return '$id';
      }
      return null;
    }

    int? nextOffset(Map<String, dynamic> d) {
      int? maxId;
      for (final u in (d['result'] as List? ?? const [])) {
        final id = (u is Map ? u['update_id'] : null) as num?;
        if (id != null && (maxId == null || id.toInt() > maxId)) {
          maxId = id.toInt();
        }
      }
      return maxId == null ? null : maxId + 1;
    }

    Future<Map<String, dynamic>> poll(int timeoutS, {int? offset}) async {
      final off = offset != null ? '&offset=$offset' : '';
      final r = await _tg
          .get(Uri.parse('${_api('getUpdates')}?limit=50&timeout=$timeoutS$off&$allowed'))
          .timeout(Duration(seconds: timeoutS + 20));
      if (r.statusCode == 409) {
        // a webhook (or another getUpdates client) owns the updates
        await _tg.get(Uri.parse('${_api('deleteWebhook')}?drop_pending_updates=false'))
            .timeout(const Duration(seconds: 20));
        AppLogger.log('[Đồng bộ đám mây] Telegram: bot đang dùng webhook – đã gỡ webhook để đọc tin nhắn /start.',
            logLevel: LogLevel.warning);
        return _tgJson(
            await _tg.get(Uri.parse('${_api('getUpdates')}?limit=50&timeout=$timeoutS$off&$allowed'))
                .timeout(Duration(seconds: timeoutS + 20)),
            'Telegram getUpdates');
      }
      return _tgJson(r, 'Telegram getUpdates');
    }

    try {
      final batch = await poll(0);
      final first = pick(batch);
      if (first != null || !wait) return first;
      var pollOffset = nextOffset(batch);
      if ((batch['result'] as List? ?? const []).length >= 50) {
        final latest = await poll(0, offset: -1);
        final latestHit = pick(latest);
        if (latestHit != null) return latestHit;
        pollOffset = nextOffset(latest) ?? pollOffset;
      }
      AppLogger.log('[Đồng bộ đám mây] Telegram: chưa có tin nhắn nào gửi cho bot – đang chờ /start (tối đa 55 giây).',
          logLevel: LogLevel.info);
      return pick(await poll(55, offset: pollOffset));
    } catch (e) {
      AppLogger.log('[Đồng bộ đám mây] Telegram: không tự lấy được Chat ID: ${_mask(e)}', logLevel: LogLevel.warning);
    }
    return null;
  }

  List<Map<String, dynamic>> _getHistory() {
    try {
      final raw = config['_history'];
      if (raw != null && raw.isNotEmpty) {
        return List<Map<String, dynamic>>.from(jsonDecode(raw));
      }
    } catch (e) {
      AppLogger.log('[Đồng bộ đám mây] Telegram: lịch sử sao lưu đã lưu bị hỏng, bỏ qua: ${_mask(e)}', logLevel: LogLevel.warning);
    }
    return [];
  }

  Future<void> _addHistory(
    String fileId,
    String fileName,
    int size,
    DateTime date, {
    List<int> messageIds = const [],
  }) async {
    final list = _getHistory();
    list.removeWhere((e) => e['name'] == fileName);
    list.insert(0, {
      'id': fileId,
      'name': fileName,
      'size': size,
      'date': date.toIso8601String(),
      if (messageIds.isNotEmpty) 'msg_ids': messageIds,
    });
    final cap = max(50, yomiCloudKeep());
    if (list.length > cap) list.removeRange(cap, list.length);
    config['_history'] = jsonEncode(list);
    await CloudBackupService.instance.save(this);
  }

  Future<Map<String, dynamic>> _sendDocument(String name, List<int> bytes, String caption) async {
    if (_chat.isEmpty) {
      throw Exception(tr('Telegram upload: Chat ID đang để trống – vui lòng nhập Chat ID trong Cài đặt Sao lưu.'));
    }
    http.MultipartRequest req() => http.MultipartRequest('POST', Uri.parse(_api('sendDocument')))
      ..fields['chat_id'] = _chat
      ..fields['caption'] = caption
      ..fields['disable_notification'] = 'true'
      ..files.add(http.MultipartFile.fromBytes('document', bytes, filename: name));
    for (var attempt = 1;; attempt++) {
      try {
        final r = await http.Response.fromStream(
            await _tg.send(req()).timeout(const Duration(minutes: 5)));
        if (r.statusCode == 429 && attempt < 3) {
          var waitSec = 5;
          try {
            final body = jsonDecode(utf8.decode(r.bodyBytes)) as Map<String, dynamic>;
            final ra = (body['parameters'] as Map?)?['retry_after'] as num?;
            if (ra != null) waitSec = ra.toInt().clamp(1, 60);
          } catch (_) {}
          await Future.delayed(Duration(seconds: waitSec));
          continue;
        }
        return _tgJson(r, 'Telegram upload');
      } catch (e) {
        if ('$e'.contains('Telegram upload')) rethrow;
        if (attempt >= 3) _fail('Telegram upload', e);
        await Future.delayed(Duration(seconds: 3 * attempt));
      }
    }
  }

  @override
  Future<void> upload(File file) async {
    if (_token.isEmpty) throw Exception(tr('Nhập Bot token (lấy từ @BotFather).'));
    if (_chat.isEmpty) {
      throw Exception(tr('Chat ID đang để trống – vui lòng nhập Chat ID cá nhân hoặc nhóm/kênh trong Cài đặt Sao lưu.'));
    }
    final fileName = p.basename(file.path);
    final total = await file.length();
    final stamp = DateTime.now().toLocal().toString().split('.').first;
    if (total <= partSize) {
      final d = await _sendDocument(fileName, await file.readAsBytes(), 'YomiHub backup $stamp');
      final id = d['result']?['document']?['file_id']?.toString() ?? '';
      final msgId = (d['result']?['message_id'] as num?)?.toInt();
      if (id.isNotEmpty) {
        await _addHistory(id, fileName, total, DateTime.now(), messageIds: [if (msgId != null) msgId]);
      }
      return;
    }
    final n = (total + partSize - 1) ~/ partSize;
    final ids = <String>[];
    final msgIds = <int>[];
    final raf = await file.open();
    try {
      for (var i = 0; i < n; i++) {
        await raf.setPosition(i * partSize);
        final chunk = await raf.read(min(partSize, total - i * partSize));
        final pn = partName(fileName, i, n);
        final d = await _sendDocument(pn, chunk, 'YomiHub backup $stamp – ${i + 1}/$n');
        final id = d['result']?['document']?['file_id']?.toString() ?? '';
        if (id.isEmpty) throw Exception('Telegram upload: ${tr('không nhận được file_id')} ($pn)');
        ids.add(id);
        final msgId = (d['result']?['message_id'] as num?)?.toInt();
        if (msgId != null) msgIds.add(msgId);
      }
    } finally {
      await raf.close();
    }
    await _addHistory('parts:${ids.join(',')}', fileName, total, DateTime.now(), messageIds: msgIds);
  }

  @override
  Future<void> delete(CloudFile f) async {
    final list = _getHistory();
    final idx = list.indexWhere((e) => e['id'] == f.id || e['name'] == f.name);
    if (idx < 0) return;
    final msgIds = (list[idx]['msg_ids'] as List? ?? const [])
        .whereType<num>()
        .map((e) => e.toInt())
        .toList();
    if (_chat.isNotEmpty && _token.isNotEmpty) {
      for (final mid in msgIds) {
        try {
          await _tg
              .post(
                Uri.parse(_api('deleteMessage')),
                body: {'chat_id': _chat, 'message_id': '$mid'},
              )
              .timeout(const Duration(seconds: 15));
        } catch (_) {}
      }
    }
    list.removeAt(idx);
    config['_history'] = jsonEncode(list);
    await CloudBackupService.instance.save(this);
  }

  static final partRe = RegExp(r'^(.*)\.part(\d+)of(\d+)$');

  @override
  Future<List<CloudFile>> list() async {
    final history = _getHistory();
    final items = <CloudFile>[];
    for (final h in history) {
      final id = h['id']?.toString() ?? '';
      final name = h['name']?.toString() ?? '';
      final size = (h['size'] as num?)?.toInt() ?? 0;
      final dt = DateTime.tryParse(h['date']?.toString() ?? '');
      if (id.isNotEmpty && name.isNotEmpty) {
        items.add(CloudFile(id, name, size, dt));
      }
    }
    // Files the user forwarded / sent to the bot (getUpdates keeps ~24 h;
    // a bot never receives its own messages, so history is the main source).
    try {
      final r = await _tg.get(Uri.parse('${_api('getUpdates')}?limit=100')).timeout(const Duration(seconds: 30));
      if (r.statusCode == 200) {
        final d = jsonDecode(utf8.decode(r.bodyBytes)) as Map<String, dynamic>;
        final parts = <String, Map<int, Map<String, dynamic>>>{};
        final partCount = <String, int>{};
        for (final item in (d['result'] as List?) ?? const []) {
          final msg = item['message'] ?? item['channel_post'];
          final doc = msg?['document'] as Map<String, dynamic>?;
          if (doc == null) continue;
          final fId = doc['file_id']?.toString() ?? '';
          final fName = doc['file_name']?.toString() ?? '';
          final fSize = (doc['file_size'] as num?)?.toInt() ?? 0;
          final fDate = msg?['date'] != null
              ? DateTime.fromMillisecondsSinceEpoch((msg['date'] as num).toInt() * 1000)
              : null;
          if (fId.isEmpty || !fName.toLowerCase().contains('yomihub')) continue;
          final m = partRe.firstMatch(fName);
          if (m != null) {
            parts.putIfAbsent(m[1]!, () => {})[int.parse(m[2]!)] = {'id': fId, 'size': fSize, 'date': fDate};
            partCount[m[1]!] = int.parse(m[3]!);
          } else if (!items.any((x) => x.id == fId || x.name == fName)) {
            items.add(CloudFile(fId, fName, fSize, fDate));
          }
        }
        parts.forEach((base, got) {
          final n = partCount[base] ?? 0;
          if (n == 0 || got.length != n || items.any((x) => x.name == base)) return;
          final ordered = [for (var i = 1; i <= n; i++) got[i]];
          if (ordered.any((e) => e == null)) return;
          items.add(CloudFile(
            'parts:${ordered.map((e) => e!['id']).join(',')}',
            base,
            ordered.fold<int>(0, (a, e) => a + (e!['size'] as int)),
            ordered.first!['date'] as DateTime?,
          ));
        });
      } else {
        AppLogger.log('[Đồng bộ đám mây] Telegram: getUpdates trả HTTP ${r.statusCode} – chỉ hiện lịch sử đã lưu', logLevel: LogLevel.warning);
      }
    } catch (e) {
      AppLogger.log('[Đồng bộ đám mây] Telegram: không đọc được danh sách tệp từ bot: ${_mask(e)}', logLevel: LogLevel.warning);
    }
    items.sort((a, b) => (b.modified ?? DateTime(0)).compareTo(a.modified ?? DateTime(0)));
    return items;
  }

  Future<List<int>> _getFileBytes(String fileId) async {
    try {
      final r = await _tg
          .get(Uri.parse('${_api('getFile')}?file_id=${Uri.encodeQueryComponent(fileId)}'))
          .timeout(const Duration(seconds: 30));
      final data = _tgJson(r, 'Telegram getFile');
      final filePath = data['result']?['file_path']?.toString();
      if (filePath == null || filePath.isEmpty) {
        throw Exception(tr('Không tìm thấy tệp trên Telegram'));
      }
      final dlRes = await _tg
          .get(Uri.parse('https://api.telegram.org/file/bot$_token/$filePath'))
          .timeout(const Duration(minutes: 5));
      if (dlRes.statusCode != 200) {
        throw Exception('Telegram download: HTTP ${dlRes.statusCode}');
      }
      return dlRes.bodyBytes;
    } catch (e) {
      if ('$e'.contains('Telegram ') || '$e'.contains(tr('Không tìm thấy tệp trên Telegram'))) {
        throw Exception(_mask(e));
      }
      _fail('Telegram download', e);
    }
  }

  @override
  Future<File> download(CloudFile file, Directory into) async {
    final dest = File(p.join(into.path, _safeName(file.name)));
    final ids = file.id.startsWith('parts:') ? file.id.substring(6).split(',') : [file.id];
    final sink = dest.openWrite();
    var sinkClosed = false;
    Future<void> closeSinkOnce() async {
      if (sinkClosed) return;
      sinkClosed = true;
      await sink.close();
    }

    try {
      for (final id in ids) {
        sink.add(await _getFileBytes(id));
      }
      await sink.flush();
      await closeSinkOnce();
    } catch (e) {
      try {
        await closeSinkOnce();
      } catch (_) {}
      try {
        if (await dest.exists()) await dest.delete();
      } catch (_) {}
      AppLogger.log('[Đồng bộ đám mây] Telegram: tải "${file.name}" thất bại: ${_mask(e)}', logLevel: LogLevel.error);
      rethrow;
    } finally {
      try {
        await closeSinkOnce();
      } catch (_) {}
    }
    if (file.size > 0) {
      final got = await dest.length();
      if (got != file.size) {
        try {
          if (await dest.exists()) await dest.delete();
        } catch (_) {}
        AppLogger.log('[Đồng bộ đám mây] Telegram: "${file.name}" tải về $got/${file.size} B – không đủ dung lượng', logLevel: LogLevel.error);
        throw Exception('Telegram: ${tr('tệp tải về không đủ dung lượng')} ($got/${file.size} B)');
      }
    }
    return dest;
  }
}

// ───────────────────────────── Service ─────────────────────────────

class CloudUploadResult {
  final String provider;
  final Object? error;
  CloudUploadResult(this.provider, this.error);
}

class CloudBackupService {
  CloudBackupService._();
  static final instance = CloudBackupService._();
  static const _storage = FlutterSecureStorage();

  final List<CloudProvider> providers = [
    GoogleDriveProvider(),
    GoogleDriveClientIdProvider(), // 0.6.1: tách khỏi đăng nhập Google
    OneDriveAccountProvider(), // 0.6.5: đăng nhập tài khoản Microsoft
    OneDriveProvider(),
    DropboxAccountProvider(), // 0.6.5: đăng nhập tài khoản Dropbox
    DropboxProvider(),
    TeraBoxAccountProvider(), // 0.6.8: đăng nhập tài khoản TeraBox
    TeraBoxProvider(),
    WebDavProvider(),
    RcloneProvider(), // 0.4.4
    MediaFireProvider(), // 0.4.4
    TelegramProvider(),
  ];

  /// Results of the last automatic upload, for the settings screen.
  final ValueNotifier<List<CloudUploadResult>> lastResults = ValueNotifier([]);
  bool _loaded = false;
  Future<void>? _loadFuture;

  Future<void> load() async {
    if (_loaded) return;
    return _loadFuture ??= () async {
      try {
        for (final pr in providers) {
          try {
            final raw = await _storage.read(key: 'yomihub_cloud_${pr.id}');
            pr.config = raw == null ? {} : Map<String, String>.from(jsonDecode(raw));
          } catch (_) {
            pr.config = {};
          }
        }
        _loaded = true;
      } finally {
        _loadFuture = null;
      }
    }();
  }

  @visibleForTesting
  Future<void> Function(CloudProvider pr)? testSaveOverride;

  Future<void> save(CloudProvider pr) => testSaveOverride != null
      ? testSaveOverride!(pr)
      : _storage.write(key: 'yomihub_cloud_${pr.id}', value: jsonEncode(pr.config));

  Future<void> disconnect(CloudProvider pr) async {
    pr.config = {};
    await _storage.delete(key: 'yomihub_cloud_${pr.id}');
  }

  bool autoUpload(CloudProvider pr) => pr.config['auto'] != '0';

  Future<void> setAutoUpload(CloudProvider pr, bool v) async {
    pr.config['auto'] = v ? '1' : '0';
    await save(pr);
  }

  static String redactError(Object e) {
    return '$e'
        .replaceAllMapped(
          RegExp(
            r'((?:access_tokens?|refresh_token|client_secret|private_secret|session_token|token|password|sig)=)[^&\s]+',
            caseSensitive: false,
          ),
          (m) => '${m[1]}***',
        )
        .replaceAll(RegExp(r'bot\d+:[A-Za-z0-9_-]{20,}'), 'bot<token>');
  }

  void _logUploadOutcome(CloudProvider pr, Object? error) {
    if (error == null) {
      AppLogger.log(
        '[Đồng bộ đám mây] Đã tải bản sao lưu lên ${pr.displayName}',
        always: true,
      );
    } else {
      // 0.4.4: every failed cloud upload goes to the application log
      final safe = error is CloudInputError ? error : redactError(error);
      AppLogger.log(
        '[Đồng bộ đám mây] Không tải bản sao lưu lên ${pr.displayName}: $safe',
        logLevel: error is CloudInputError ? LogLevel.warning : LogLevel.error,
      );
    }
  }

  /// Records and optionally logs a single manual upload outcome.
  void recordUploadResult(CloudProvider pr, Object? error, {bool log = true}) {
    if (log) _logUploadOutcome(pr, error);
    final safe = error == null || error is CloudInputError
        ? error
        : redactError(error);
    lastResults.value = [CloudUploadResult(pr.displayName, safe)];
  }

  /// Uploads [path] to every connected target with auto-upload on.
  Future<List<CloudUploadResult>> uploadInBackground(String path, {bool onlyAuto = true}) async {
    await load();
    final results = <CloudUploadResult>[];
    for (final pr in providers.where((e) => e.isConnected && (!onlyAuto || autoUpload(e)))) {
      try {
        await pr.upload(File(path)).timeout(const Duration(minutes: 20));
        results.add(CloudUploadResult(pr.displayName, null));
        _logUploadOutcome(pr, null);
        await _prune(pr);
      } catch (e) {
        final safe = e is CloudInputError ? e : redactError(e);
        results.add(CloudUploadResult(pr.displayName, safe));
        _logUploadOutcome(pr, e);
      }
    }
    if (results.isNotEmpty) lastResults.value = results;
    return results;
  }

  /// 0.6.5 / 0.6.8: keeps the newest [yomiCloudKeep] YomiHub backups on [pr].
  Future<void> prune(CloudProvider pr) => _prune(pr);

  /// 0.6.8: syncs existing cloud backups on all connected targets with [yomiCloudKeep].
  Future<void> pruneAllConnected() async {
    await load();
    for (final pr in providers.where((e) => e.isConnected && e.canDelete)) {
      await _prune(pr);
    }
  }

  Future<void> _prune(CloudProvider pr) async {
    final keep = yomiCloudKeep();
    if (keep <= 0 || !pr.canDelete) return;
    try {
      for (final f in yomiCloudFilesToPrune(await pr.list(), keep)) {
        await pr.delete(f);
      }
    } catch (e) {
      AppLogger.log('[Đồng bộ đám mây] Không xóa được bản sao lưu cũ trên ${pr.displayName}: ${redactError(e)}',
          logLevel: LogLevel.warning);
    }
  }

  bool _tempSwept = false;

  /// 0.6.6: temp backups (they may hold sensitive data) older than a day are
  /// removed once per run; files just shared to another app are left alone.
  Future<Directory> tempDir() async {
    final d = Directory(p.join((await getTemporaryDirectory()).path, 'yomihub_cloud'));
    await d.create(recursive: true);
    if (!_tempSwept) {
      _tempSwept = true;
      try {
        final limit = DateTime.now().subtract(const Duration(days: 1));
        await for (final e in d.list()) {
          if (e is File && (await e.lastModified()).isBefore(limit)) await e.delete();
        }
      } catch (_) {}
    }
    return d;
  }
}
