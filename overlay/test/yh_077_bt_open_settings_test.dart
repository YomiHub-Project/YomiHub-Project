// YomiHub 0.7.7 (r10 S) – FC #24 / #32: log Bluetooth openSettings failures.
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mangayomi/utils/log/logger.dart';
import 'package:mangayomi/yomihub/share/bluetooth_share.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  const channel = MethodChannel('yomihub/bluetooth');

  setUp(() {
    AppLogger.resetForTest();
  });

  tearDown(() {
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(channel, null);
    AppLogger.resetForTest();
  });

  test('openSettings returns true without logging when channel succeeds', () async {
    final logs = <(LogLevel, String)>[];
    AppLogger.testLogSink = (level, message) => logs.add((level, message));
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(channel, (call) async {
      expect(call.method, 'settings');
      return null;
    });

    final ok = await YomiBluetoothShare.instance.openSettings();
    expect(ok, isTrue);
    expect(logs, isEmpty);
  });

  test('openSettings catches error, logs warning, and returns false', () async {
    final logs = <(LogLevel, String)>[];
    AppLogger.testLogSink = (level, message) => logs.add((level, message));
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(channel, (call) async {
      throw PlatformException(code: 'UNAVAILABLE', message: 'No Bluetooth UI');
    });

    final ok = await YomiBluetoothShare.instance.openSettings();
    expect(ok, isFalse);
    expect(logs, hasLength(1));
    expect(logs.first.$1, LogLevel.warning);
    expect(logs.first.$2, contains('Không mở được cài đặt Bluetooth'));
    expect(logs.first.$2, contains('UNAVAILABLE'));
  });
}
