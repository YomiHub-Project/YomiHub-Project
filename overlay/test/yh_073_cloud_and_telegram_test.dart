import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:mangayomi/yomihub/cloud/cloud_backup_service.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late Directory tmp;

  setUpAll(() async {
    tmp = await Directory.systemTemp.createTemp('yh_073_cloud_tg_');
    CloudBackupService.instance.testSaveOverride = (_) async {};
  });

  tearDownAll(() async {
    CloudBackupService.instance.testSaveOverride = null;
    if (tmp.existsSync()) {
      try {
        await tmp.delete(recursive: true);
      } on FileSystemException catch (_) {}
    }
  });

  group('0.7.3 Cloud defaults, retention & Telegram Bot fixes', () {
    test('all 12 cloud providers support retention deletion and default YomiHub folder', () {
      final svc = CloudBackupService.instance;
      for (final pr in svc.providers) {
        expect(pr.canDelete, isTrue, reason: '${pr.id} should support retention delete');
        if (pr.id != 'telegram' && pr.id != 'webdav' && pr.id != 'rclone' && pr.id != 'mediafire') {
          final folderField = pr.fields.where((f) => f.key == 'folder_name').firstOrNull;
          expect(folderField, isNotNull, reason: '${pr.id} missing folder_name field');
          expect(folderField!.hint, 'YomiHub');
        }
      }
    });

    test('CloudBackupService.redactError masks TeraBox access_tokens and Telegram bot tokens', () {
      const msg =
          'ClientException: GET https://www.terabox.com/openapi/api/list?access_tokens=TB_SECRET&client_secret=CS1 '
          'and https://api.telegram.org/bot123456:AAHdqTcvCH1vGWJxfSeofSAs/sendDocument';
      final redacted = CloudBackupService.redactError(msg);
      expect(redacted, isNot(contains('TB_SECRET')));
      expect(redacted, isNot(contains('CS1')));
      expect(redacted, isNot(contains('AAHdqTcvCH1vGWJxfSeofSAs')));
      expect(redacted, contains('access_tokens=***'));
      expect(redacted, contains('client_secret=***'));
      expect(redacted, contains('bot<token>'));
    });

    test('TelegramProvider.maskToken masks both raw and URL-encoded tokens', () {
      const tok = '123456:AAHdqTcvCH1vGWJxfSeofSAs0K5PALD';
      final enc = Uri.encodeComponent(tok);
      final out = TelegramProvider.maskToken('err $tok and $enc', tok);
      expect(out, isNot(contains(tok)));
      expect(out, isNot(contains(enc)));
    });

    test('TelegramProvider.list discovers lowercase yomihub_*.backup files from getUpdates', () async {
      final provider = TelegramProvider(
        client: MockClient((request) async {
          expect(request.url.pathSegments.last, 'getUpdates');
          return http.Response(
            jsonEncode({
              'ok': true,
              'result': [
                {
                  'update_id': 10,
                  'message': {
                    'date': 1765700000,
                    'document': {
                      'file_id': 'fid_single',
                      'file_name': 'yomihub_2026-12-15_10_00_00.backup',
                      'file_size': 1234,
                    },
                  },
                },
                {
                  'update_id': 11,
                  'message': {
                    'date': 1765700100,
                    'document': {
                      'file_id': 'fid_p1',
                      'file_name': 'yomihub_2026-12-15_11_00_00.backup.part01of02',
                      'file_size': 1000,
                    },
                  },
                },
                {
                  'update_id': 12,
                  'message': {
                    'date': 1765700101,
                    'document': {
                      'file_id': 'fid_p2',
                      'file_name': 'yomihub_2026-12-15_11_00_00.backup.part02of02',
                      'file_size': 500,
                    },
                  },
                },
              ],
            }),
            200,
          );
        }),
      )..config = {'ok': '1', 'token': '1:tok', 'chat_id': '42'};

      final files = await provider.list();
      expect(files.map((f) => f.name).toSet(), {
        'yomihub_2026-12-15_10_00_00.backup',
        'yomihub_2026-12-15_11_00_00.backup',
      });
      final multi = files.firstWhere((f) => f.name == 'yomihub_2026-12-15_11_00_00.backup');
      expect(multi.id, 'parts:fid_p1,fid_p2');
      expect(multi.size, 1500);
    });

    test('TelegramProvider.upload records message_id and delete calls deleteMessage and prunes history', () async {
      final calls = <String>[];
      final provider = TelegramProvider(
        client: MockClient((request) async {
          final method = request.url.pathSegments.last;
          calls.add('$method:${request.url.query}');
          if (method == 'sendDocument') {
            return http.Response(
              jsonEncode({
                'ok': true,
                'result': {
                  'message_id': 777,
                  'document': {'file_id': 'fid_up'},
                },
              }),
              200,
            );
          }
          if (method == 'deleteMessage') {
            return http.Response('{"ok":true,"result":true}', 200);
          }
          return http.Response('{"ok":true,"result":[]}', 200);
        }),
      )..config = {'ok': '1', 'token': '1:tok', 'chat_id': '42'};

      final sample = File('${tmp.path}/yomihub_2026-12-15_12_00_00.backup')
        ..writeAsBytesSync([1, 2, 3, 4]);
      await provider.upload(sample);

      final listed = await provider.list();
      expect(listed, hasLength(1));
      expect(listed.single.id, 'fid_up');

      await provider.delete(listed.single);
      expect(calls.any((c) => c.startsWith('deleteMessage')), isTrue);
      final after = await provider.list();
      expect(after, isEmpty);
    });

    test('TelegramProvider.completeAuth advances update offset before long-poll', () async {
      final offsets = <String?>[];
      final provider = TelegramProvider(
        client: MockClient((request) async {
          final method = request.url.pathSegments.last;
          if (method == 'getMe') return http.Response('{"ok":true}', 200);
          if (method == 'getUpdates') {
            offsets.add(request.url.queryParameters['offset']);
            if (offsets.length == 1) {
              // Non-message update (no chat) on poll(0)
              return http.Response(
                jsonEncode({
                  'ok': true,
                  'result': [
                    {'update_id': 99, 'inline_query': {'id': '1'}},
                  ],
                }),
                200,
              );
            }
            return http.Response(
              jsonEncode({
                'ok': true,
                'result': [
                  {
                    'update_id': 100,
                    'message': {'chat': {'id': 555}},
                  },
                ],
              }),
              200,
            );
          }
          if (method == 'getChat') return http.Response('{"ok":true}', 200);
          return http.Response('{"ok":false}', 400);
        }),
      )..config = {'token': '1:tok', 'chat_id': ''};

      await provider.completeAuth();
      expect(offsets, [null, '100']);
      expect(provider.config['chat_id'], '555');
      expect(provider.isConnected, isTrue);
    });
  });
}
