import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:mangayomi/models/source.dart';
import 'package:mangayomi/router/router.dart';
import 'package:mangayomi/utils/log/logger.dart';
import 'package:mangayomi/yomihub/prefs/yomi_prefs.dart';
import 'package:mangayomi/yomihub/ui/ui_style.dart';

/// 0.7.4 (Issue #3 mục 2): mở lại trang nguồn khi dữ liệu trang đã mất phải
/// hiện trang "quay lại" VÀ ghi một dòng cảnh báo, kể cả ở giao diện Mới
/// (pageBuilder của Shiori từng nuốt TypeError mà không ghi gì).
void main() {
  final logs = <String>[];
  setUpAll(() async {
    TestWidgetsFlutterBinding.ensureInitialized();
    final temp = await Directory.systemTemp.createTemp('yh074-route-');
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger.setMockMethodCallHandler(
      const MethodChannel('plugins.flutter.io/path_provider'),
      (_) async => temp.path,
    );
    await YomiPrefs.open();
    await YomiUi.setStyle(YomiUiStyle.values.firstWhere((s) => s != YomiUiStyle.classic));
  });
  setUp(() {
    AppLogger.resetForTest();
    logs.clear();
    AppLogger.testLogSink = (level, m) {
      if (level == LogLevel.warning) logs.add(m);
    };
  });
  tearDown(AppLogger.resetForTest);

  testWidgets('giao diện Mới: nguồn null → trang quay lại và đúng 1 dòng log', (tester) async {
    final notifier = RouterNotifier();
    expect(notifier.shioriTransitions, isTrue, reason: 'test phải đi qua nhánh Shiori');
    final router = GoRouter(
      routes: [
        GoRoute(path: '/', builder: (_, _) => const Text('home')),
        notifier.genericRouteForTest<(Source?, bool)>(
          name: 'mangaHome',
          builder: (id) => Text(id.$1!.name ?? ''),
        ),
      ],
    );
    addTearDown(router.dispose);
    await tester.pumpWidget(MaterialApp.router(routerConfig: router));
    router.push('/mangaHome', extra: (null, false));
    await tester.pumpAndSettle();

    expect(tester.takeException(), isNull);
    expect(find.byIcon(Icons.history_toggle_off), findsOneWidget);
    expect(logs.where((m) => m.contains('[Điều hướng] /mangaHome')), hasLength(1));
  });
}
