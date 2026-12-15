import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mangayomi/utils/platform_utils.dart';
import 'package:mangayomi/yomihub/library/library_template.dart';
import 'package:mangayomi/yomihub/notify/notification_center.dart';
import 'package:mangayomi/yomihub/prefs/yomi_prefs.dart';

void main() {
  tearDown(() {
    debugIsTvOverride = null;
    YhNotificationCenter.resetForTest();
  });

  test('YhTemplateLayout.enabled setter synchronously notifies YomiPrefs.changes', () {
    final before = YomiPrefs.changes.value;
    YhTemplateLayout.enabled = false;
    expect(YomiPrefs.changes.value, greaterThan(before));
  });

  testWidgets('YhNotificationsScreen sets autofocus on All FilterChip on TV', (tester) async {
    debugIsTvOverride = true;
    await tester.pumpWidget(const MaterialApp(home: YhNotificationsScreen()));
    await tester.pump();

    final allChip = tester.widget<FilterChip>(find.byType(FilterChip).first);
    final errorChip = tester.widget<FilterChip>(find.byType(FilterChip).at(1));
    expect(allChip.autofocus, isTrue);
    expect(errorChip.autofocus, isFalse);
  });
}
