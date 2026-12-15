import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mangayomi/eval/model/filter.dart';
import 'package:mangayomi/yomihub/filters/filter_v2_classifier.dart';
import 'package:mangayomi/yomihub/filters/filter_v2_sheet.dart';
import 'package:mangayomi/yomihub/prefs/yomi_prefs.dart';
import 'package:mangayomi/yomihub/ui/ui_style.dart';

void main() {
  late Directory temp;

  setUpAll(() async {
    TestWidgetsFlutterBinding.ensureInitialized();
    temp = await Directory.systemTemp.createTemp('yomihub-073-new-filter-');
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(
          const MethodChannel('plugins.flutter.io/path_provider'),
          (_) async => temp.path,
        );
    await YomiPrefs.open();
  });

  group('0.7.3 Group F – New Filter 4 buttons, 10 sections & Appearance switch', () {
    testWidgets('FilterV2Sheet shows all 4 top buttons and all 10 primary sections', (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: FilterV2Sheet(
              filters: const [],
              showEmptySections: true,
              onChanged: (_) {},
              onReset: () {},
              onLoad: () {},
              onBookmark: () {},
              onApply: () {},
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      for (final btn in ['Đặt Lại', 'Nạp Bộ Lọc', 'Đánh Dấu', 'Bộ Lọc']) {
        expect(find.text(btn), findsOneWidget);
      }
      expect(kFilterV2PrimarySections.length, 10);
      for (final sec in [
        'Sắp Xếp',
        'Tình Trạng',
        'Danh Mục',
        'Phân Loại Nội Dung',
        'Quốc Gia Phát Hành',
        'Năm Phát Hành',
        'Tìm Theo',
        'Đánh Giá',
        'Bản Dịch',
        'Thể Loại',
      ]) {
        expect(find.text(sec), findsOneWidget);
      }
    });

    testWidgets('FilterV2Sheet clears inline search query when Reset is tapped', (tester) async {
      final genres = GroupFilter(
        'GroupFilter',
        'Thể loại',
        [
          for (var i = 0; i < 16; i++)
            TriStateFilter(null, i == 0 ? 'Action' : 'Tag $i', 't$i', null),
        ],
        'GroupFilter',
      );
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: FilterV2Sheet(
              filters: [genres],
              onChanged: (_) {},
              onReset: () {},
              onApply: () {},
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      // Expand Genre section if collapsed
      if (find.byType(TextField).evaluate().isEmpty) {
        await tester.tap(find.text('Thể Loại'));
        await tester.pumpAndSettle();
      }
      expect(find.byType(TextField), findsOneWidget);
      await tester.enterText(find.byType(TextField), 'Action');
      await tester.pumpAndSettle();
      expect(find.text('Tag 5'), findsNothing);

      await tester.tap(find.text('Đặt Lại'));
      await tester.pumpAndSettle();
      expect(find.text('Tag 5'), findsOneWidget);
    });

    testWidgets('YomiFilterStyleTile switches between Bộ lọc cũ and Bộ lọc mới (10 nhóm thẻ)', (tester) async {
      await tester.runAsync(() => YomiPrefs.set(YomiPrefs.newFilterKey, true));
      await tester.pumpWidget(
        const MaterialApp(home: Scaffold(body: YomiFilterStyleTile())),
      );
      await tester.pumpAndSettle();

      expect(find.textContaining('10 nhóm thẻ'), findsOneWidget);
      await tester.tap(find.text('Bộ lọc cũ'));
      await tester.pumpAndSettle();
      // Hive ghi thật (IO) không chạy trong fakeAsync của testWidgets.
      await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 200)));
      await tester.pumpAndSettle();
      expect(YomiPrefs.useNewFilter, isFalse);

      await tester.tap(find.text('Bộ lọc mới'));
      await tester.pumpAndSettle();
      // Hive ghi thật (IO) không chạy trong fakeAsync của testWidgets.
      await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 200)));
      await tester.pumpAndSettle();
      expect(YomiPrefs.useNewFilter, isTrue);
    });
  });
}
