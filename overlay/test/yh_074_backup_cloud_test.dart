import 'dart:convert';
import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hive/hive.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:mangayomi/modules/more/data_and_storage/providers/auto_backup.dart';
import 'package:mangayomi/modules/more/data_and_storage/providers/backup.dart';
import 'package:mangayomi/utils/log/logger.dart';
import 'package:mangayomi/yomihub/cloud/cloud_backup_service.dart';
import 'package:mangayomi/yomihub/prefs/yomi_hive.dart';
import 'package:mangayomi/yomihub/prefs/yomi_prefs.dart';
import 'package:path/path.dart' as p;

Map<String, String> _signedIn([Map<String, String> more = const {}]) => {
      'access_token': 'at',
      'refresh_token': 'rt',
      'expires_at': '${DateTime.now().millisecondsSinceEpoch + 3600000}',
      ...more,
    };

http.Response _ok(Object body) => http.Response(jsonEncode(body), 200);

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  late Directory tmp;

  setUpAll(() async {
    tmp = await Directory.systemTemp.createTemp('yh_074_backup_');
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(
          const MethodChannel('plugins.flutter.io/path_provider'),
          (_) async => tmp.path,
        );
    await YomiHive.ensure();
    await YomiPrefs.open();
    CloudBackupService.instance.testSaveOverride = (_) async {};
  });

  tearDown(() => yhCloudTestClient = null);

  tearDownAll(() async {
    CloudBackupService.instance.testSaveOverride = null;
    try {
      await Hive.close();
    } catch (_) {}
    try {
      await tmp.delete(recursive: true);
    } on FileSystemException catch (_) {}
  });

  group('0.7.4 tự sao lưu', () {
    test('mỗi nhịp 5 phút phải kiểm lại, không dùng kết quả cũ', () async {
      final c = ProviderContainer();
      addTearDown(c.dispose);
      await c.read(checkAndBackupProvider.future);
      await c.pump();
      // Còn sống nghĩa là ref.read lần sau chỉ trả lại kết quả đã lưu.
      expect(c.exists(checkAndBackupProvider), isFalse);
    });

    test('chỉ dọn tệp tạm cũ của chính bản tự sao lưu', () async {
      final dir = await Directory(p.join(tmp.path, 'autobackup')).create();
      const stamp = 'yomihub_2026-12-01_09_00_01.123456';
      final old = DateTime.now().subtract(const Duration(days: 3));
      Future<void> put(String n, {bool isOld = true}) async {
        final f = await File(p.join(dir.path, n)).writeAsString('x');
        if (isOld) await f.setLastModified(old);
      }

      await put('$stamp.backup.db');
      await put('$stamp.backup.partial');
      await put('$stamp.backup');
      await put('cua_toi.backup.db');
      await put('yomihub_2026-12-23_09_00_01.123456.backup.db', isOld: false);
      await sweepStaleBackupTemps(dir.path);
      expect(
        dir.listSync().map((e) => p.basename(e.path)),
        unorderedEquals([
          '$stamp.backup',
          'cua_toi.backup.db',
          'yomihub_2026-12-23_09_00_01.123456.backup.db',
        ]),
      );
      // Thư mục khác "autobackup" không bao giờ bị đụng tới.
      final other = await Directory(p.join(tmp.path, 'khac')).create();
      final f = await File(p.join(other.path, '$stamp.backup.db')).writeAsString('x');
      await f.setLastModified(old);
      await sweepStaleBackupTemps(other.path);
      expect(f.existsSync(), isTrue);
    });

    test('nén lỗi không để lại JSON chưa mã hoá', () async {
      final dir = await Directory(p.join(tmp.path, 'loi_nen')).create();
      await expectLater(
        writeMangayomiBackupZip(list: const [], directory: dir.path, compressionLevel: 99, encrypt: false),
        throwsA(anything),
      );
      // Windows giữ tệp đang mở: không xoá được thì phải rỗng.
      expect(dir.listSync().whereType<File>().every((f) => f.lengthSync() == 0), isTrue);
      final ok = await writeMangayomiBackupZip(list: const [], directory: dir.path, encrypt: false);
      expect(File(ok).lengthSync(), greaterThan(0));
      expect(File('${ok.substring(0, ok.length - '.backup'.length)}.backup.db').existsSync(), isFalse);
    });
  });

  group('0.7.4 đám mây', () {
    test('OneDrive đọc đủ các trang và không theo liên kết sang máy chủ lạ', () async {
      final hosts = <String>[];
      yhCloudTestClient = MockClient((r) async {
        hosts.add(r.url.host);
        if (r.url.queryParameters['p'] == '2') {
          return _ok({
            'value': [
              {'id': 'b', 'name': 'yomihub_b.backup', 'size': 2, 'lastModifiedDateTime': '2026-12-20T00:00:00Z'},
            ],
            '@odata.nextLink': 'https://evil.example/next',
          });
        }
        return _ok({
          'value': [
            {'id': 'a', 'name': 'yomihub_a.backup', 'size': 1, 'lastModifiedDateTime': '2026-12-01T00:00:00Z'},
          ],
          '@odata.nextLink': 'https://graph.microsoft.com/v1.0/x?p=2',
        });
      });
      final files = await (OneDriveProvider()..config = _signedIn()).list();
      expect(files.map((f) => f.id), ['b', 'a']);
      expect(hosts, everyElement('graph.microsoft.com'));
    });

    test('Dropbox đọc tiếp khi has_more', () async {
      final paths = <String>[];
      yhCloudTestClient = MockClient((r) async {
        paths.add(r.url.path);
        final more = !r.url.path.endsWith('/continue');
        return _ok({
          'entries': [
            {
              '.tag': 'file',
              'path_lower': more ? '/a' : '/b',
              'name': 'yomihub.backup',
              'size': 1,
              'server_modified': more ? '2026-12-01T00:00:00Z' : '2026-12-20T00:00:00Z',
            },
          ],
          'cursor': 'c1',
          'has_more': more,
        });
      });
      final files = await (DropboxProvider()..config = _signedIn()).list();
      expect(files.map((f) => f.id), ['/b', '/a']);
      expect(paths, ['/2/files/list_folder', '/2/files/list_folder/continue']);
    });

    for (final (name, status, trashed) in [('bị xoá', 404, false), ('nằm trong thùng rác', 200, true)]) {
      test('Google Drive tạo lại thư mục sao lưu $name', () async {
        final queries = <String>[];
        yhCloudTestClient = MockClient((r) async {
          if (r.url.path.endsWith('/files/cu')) {
            return http.Response(jsonEncode({'id': 'cu', 'trashed': trashed}), status);
          }
          if (r.method == 'POST') return _ok({'id': 'moi'});
          queries.add(r.url.queryParameters['q']!);
          return _ok({'files': []});
        });
        final drive = GoogleDriveProvider()
          ..config = _signedIn({'folder_id': 'cu', 'folder_name': "Kho' A", '_bound_folder': "Kho' A"});
        await drive.list();
        expect(drive.config['folder_id'], 'moi');
        expect(queries.first, startsWith(r"name='Kho\' A' and"));
        expect(queries.last, startsWith("'moi' in parents"));
      });
    }

    test('Google Drive giữ thư mục còn dùng được, chỉ kiểm một lần', () async {
      var checks = 0;
      yhCloudTestClient = MockClient((r) async {
        if (r.url.path.endsWith('/files/cu')) {
          checks++;
          return _ok({'id': 'cu', 'trashed': false});
        }
        return _ok({'files': []});
      });
      final drive = GoogleDriveProvider()
        ..config = _signedIn({'folder_id': 'cu', '_bound_folder': 'YomiHub'});
      await drive.list();
      await drive.list();
      expect(drive.config['folder_id'], 'cu');
      expect(checks, 1);
    });
  });

  test('0.7.4 nhật ký che access_tokens và private_secret', () {
    final s = AppLogger.redactSecrets('https://x/y?access_tokens=abc123&private_secret=def456&dir=1');
    expect(s, isNot(contains('abc123')));
    expect(s, isNot(contains('def456')));
    expect(s, contains('dir=1'));
  });
}
