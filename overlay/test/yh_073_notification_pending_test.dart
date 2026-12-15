import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mangayomi/yomihub/notify/notification_center.dart';
import 'package:mangayomi/yomihub/prefs/yomi_hive.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late Directory tmp;

  setUpAll(() async {
    tmp = await Directory.systemTemp.createTemp('yh_073_notify_pending_');
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(
          const MethodChannel('plugins.flutter.io/path_provider'),
          (_) async => tmp.path,
        );
    await YomiHive.ensure();
  });

  tearDownAll(() async {
    if (tmp.existsSync()) {
      try {
        await tmp.delete(recursive: true);
      } on FileSystemException catch (_) {}
    }
  });

  setUp(() async {
    YhNotificationCenter.resetForTest();
    final box = await YomiHive.open(YhNotificationCenter.boxName);
    await box.delete('items');
  });

  tearDown(YhNotificationCenter.resetForTest);

  test('startup notices queued before load() are persisted and survive restart', () async {
    YhNotificationCenter.add('Startup alert before Hive');
    await YhNotificationCenter.load();

    // Simulate process restart: clear memory state and reload from Hive box.
    YhNotificationCenter.resetForTest();
    await YhNotificationCenter.load();

    expect(
      YhNotificationCenter.items.map((n) => n.text),
      contains('Startup alert before Hive'),
    );

    // Queue another pre-load notice on next boot when box already has items.
    YhNotificationCenter.resetForTest();
    YhNotificationCenter.add('Second boot alert');
    await YhNotificationCenter.load();

    YhNotificationCenter.resetForTest();
    await YhNotificationCenter.load();
    expect(
      YhNotificationCenter.items.map((n) => n.text),
      ['Second boot alert', 'Startup alert before Hive'],
    );
  });
}
