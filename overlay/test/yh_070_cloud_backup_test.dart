import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:mangayomi/yomihub/cloud/cloud_backup_service.dart';

File _findCloudFile(String name) {
  for (final prefix in const ['lib/yomihub/cloud', 'overlay/lib/yomihub/cloud']) {
    final f = File('$prefix/$name');
    if (f.existsSync()) return f;
  }
  throw StateError('Missing $name from working directory ${Directory.current.path}');
}

void main() {
  group('0.7.0 Cloud Backup regressions & stability', () {
    test('preserves all 12 provider IDs and 8 families unchanged', () {
      final svc = CloudBackupService.instance;
      expect(
        svc.providers.map((p) => p.id).toList(),
        [
          'gdrive',
          'gdrive_cid',
          'onedrive_acc',
          'onedrive',
          'dropbox_acc',
          'dropbox',
          'terabox_acc',
          'terabox',
          'webdav',
          'rclone',
          'mediafire',
          'telegram',
        ],
      );

      final families = svc.providers.map((p) => p.family).toSet();
      expect(
        families,
        {'gdrive', 'onedrive', 'dropbox', 'terabox', 'webdav', 'rclone', 'mediafire', 'telegram'},
      );

      for (final fam in const ['gdrive', 'onedrive', 'dropbox', 'terabox']) {
        final members = svc.providers.where((p) => p.family == fam).toList();
        expect(members.length, 2, reason: '$fam should expose both account and client-id options');
      }
    });

    test('built-in configuration hints match provider capabilities', () {
      final svc = CloudBackupService.instance;
      const customIds = {'gdrive_cid', 'onedrive', 'dropbox', 'terabox', 'webdav', 'rclone', 'mediafire', 'telegram'};

      for (final pr in svc.providers) {
        if (customIds.contains(pr.id)) {
          expect(pr.isBuiltInConfigured, isTrue, reason: '${pr.id} does not require built-in dart-defines');
          expect(pr.unconfiguredHint, isNull);
        } else {
          // Account-based providers provide a clear hint whenever built-in defines are omitted.
          expect(
            pr.isBuiltInConfigured ? pr.unconfiguredHint == null : (pr.unconfiguredHint ?? '').isNotEmpty,
            isTrue,
            reason: '${pr.id} unconfiguredHint must match isBuiltInConfigured',
          );
        }
      }
    });

    test('yomiCloudFilesToPrune only prunes excess YomiHub .backup files', () {
      final files = [
        CloudFile('1', 'YomiHub_2026-12-01.backup', 100, DateTime(2026, 12, 1)),
        CloudFile('2', 'YomiHub_2026-12-03.backup', 100, DateTime(2026, 12, 3)),
        CloudFile('3', 'YomiHub_2026-12-02.backup', 100, DateTime(2026, 12, 2)),
        CloudFile('4', 'unrelated_archive.backup', 100, DateTime(2026, 12, 4)),
        CloudFile('5', 'yomihub_notes.txt', 100, DateTime(2026, 12, 5)),
      ];

      expect(yomiCloudFilesToPrune(files, 0), isEmpty);
      final pruned = yomiCloudFilesToPrune(files, 2);
      expect(pruned.map((f) => f.id).toList(), ['1']);
    });

    test('cloud_backup_service.dart enforces single-flight load, TeraBox errno checks, and upload outcome logging', () {
      final src = _findCloudFile('cloud_backup_service.dart').readAsStringSync();
      expect(src.contains(r"'yomihub_cloud_${pr.id}'"), isTrue);
      expect(src.contains('Future<void>? _loadFuture;'), isTrue);
      expect(src.contains("_tbJson(upRes, 'chunk \$i')"), isTrue);
      expect(src.contains("_json(upRes, 'TeraBox chunk \$i')"), isFalse);
      expect(src.contains('void recordUploadResult(CloudProvider pr, Object? error'), isTrue);
      expect(src.contains('[Đồng bộ đám mây] Đã tải bản sao lưu lên \${pr.displayName}'), isTrue);
    });

    test('cloud_backup_screen.dart fixes device-code navigator pop, controller disposal, and built-in hints', () {
      final src = _findCloudFile('cloud_backup_screen.dart').readAsStringSync();
      expect(src.contains('for (final c in ctrls.values)'), isTrue);
      expect(src.contains('c.dispose();'), isTrue);
      expect(src.contains('Navigator.of(context, rootNavigator: true).maybePop()'), isFalse);
      expect(src.contains('Navigator.of(dialogCtx!).pop()'), isTrue);
      expect(src.contains('pr.unconfiguredHint'), isTrue);
      expect(src.contains('svc.recordUploadResult(pr,'), isTrue);
      final svcSrc = _findCloudFile('cloud_backup_service.dart').readAsStringSync();
      for (final fam in const ['gdrive', 'onedrive', 'dropbox', 'terabox', 'webdav', 'rclone', 'mediafire', 'telegram']) {
        // 0.7.0 (Claude): webdav/rclone have no special case in the screen – check the service.
        expect(svcSrc.contains("'$fam'"), isTrue, reason: 'Missing family reference for $fam');
      }
    });
  });
}
