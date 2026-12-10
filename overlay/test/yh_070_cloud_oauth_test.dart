// 0.7.0 (10/12/2026): Google Drive sign-in on Windows.
// Chủ dự án báo trên máy Windows khác (Setup 0.6.9): "Bản dựng này chưa có cấu
// hình đăng nhập Google…", và trên máy dựng bấm "Tiếp tục" thì không thấy gì
// (luồng loopback chờ 5 phút, hộp thoại không có nút).
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:mangayomi/yomihub/cloud/cloud_backup_service.dart';
import 'package:mangayomi/yomihub/cloud/google_oauth_config.dart';

File _findCloudFile(String name) {
  for (final prefix in const ['lib/yomihub/cloud', 'overlay/lib/yomihub/cloud']) {
    final f = File('$prefix/$name');
    if (f.existsSync()) return f;
  }
  throw StateError('Missing $name from working directory ${Directory.current.path}');
}

void main() {
  group('0.7.0 Google Drive OAuth (Windows)', () {
    test('CloudAuthPrompt.browserOpened defaults to false', () {
      final p = CloudAuthPrompt(message: 'x');
      expect(p.browserOpened, isFalse);
      expect(CloudAuthPrompt(url: 'https://a', message: 'x', browserOpened: true).browserOpened, isTrue);
    });

    test('cancelAuth is safe when nothing is waiting', () async {
      final pr = GoogleDriveProvider()..config = {};
      await pr.cancelAuth();
      await pr.cancelAuth();
      final other = WebDavProvider()..config = {};
      await other.cancelAuth(); // base no-op
    });

    test('build without built-in clients reports a user-facing CloudInputError', () async {
      // Unit tests run without --dart-define, so both built-in clients are empty.
      expect(YomiGoogleOAuth.hasDesktopClient, isFalse);
      expect(YomiGoogleOAuth.hasDeviceClient, isFalse);
      final pr = GoogleDriveProvider()..config = {};
      await expectLater(pr.beginAuth(), throwsA(isA<CloudInputError>()));
    });

    test('Windows loopback also replaces a built-in client left by older versions', () {
      final src = _findCloudFile('cloud_backup_service.dart').readAsStringSync();
      expect(src, contains("(config['builtin_client'] ?? '').isNotEmpty"));
      expect(src, contains('browserOpened: opened'));
      expect(src, contains("on StateError"));
      expect(src, contains("[Google Drive] Đăng nhập: luồng="));
    });

    test('waiting dialog has Mở lại trình duyệt / Chép liên kết / Hủy', () {
      final src = _findCloudFile('cloud_backup_screen.dart').readAsStringSync();
      expect(src, contains("tr('Mở lại trình duyệt')"));
      expect(src, contains("tr('Chép liên kết')"));
      expect(src, contains('provider.cancelAuth()'));
      expect(src, contains('!prompt.browserOpened'));
    });
  });

  test('0.7.0: refresh token invalid_grant clears the session and asks to reconnect', () {
    final src = File('lib/yomihub/cloud/cloud_backup_service.dart')
        .readAsStringSync()
        .replaceAll('\r\n', '\n');
    final i = src.indexOf('Future<String> accessToken()');
    expect(i, greaterThan(0));
    final body = src.substring(i, src.indexOf('void _storeTokens', i));
    expect(body, contains("invalid_grant"));
    expect(body, contains("..remove('refresh_token')"));
    expect(body, contains('throw CloudInputError'));
    expect(body.indexOf('invalid_grant'), lessThan(body.indexOf('_storeTokens(')));
  });}
