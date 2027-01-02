// YomiHub 0.7.0 – Filter bottom sheet adapts to screen size & keyboard without .clamp(200.0, ...).
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mangayomi/eval/model/filter.dart';
import 'package:mangayomi/models/source.dart';
import 'package:mangayomi/modules/manga/home/widget/filter_widget.dart';
import 'package:mangayomi/yomihub/filters/filter_sheet.dart';
import 'package:mangayomi/yomihub/filters/filter_v2_sheet.dart';
import 'package:mangayomi/yomihub/prefs/yomi_prefs.dart';

void main() {
  late Directory temp;

  setUpAll(() async {
    TestWidgetsFlutterBinding.ensureInitialized();
    temp = await Directory.systemTemp.createTemp('yomihub-070-filter-layout-');
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(
          const MethodChannel('plugins.flutter.io/path_provider'),
          (_) async => temp.path,
        );
    await YomiPrefs.open();
    await YomiFilterStore.open();
  });

  Widget buildHarness({
    required Source source,
    required List<dynamic> filters,
    Widget? customSheet,
  }) {
    return ProviderScope(
      child: MaterialApp(
        home: Scaffold(
          body: Builder(
            builder: (context) => Center(
              child: ElevatedButton(
                onPressed: () {
                  showModalBottomSheet<String>(
                    context: context,
                    isScrollControlled: true,
                    builder: (ctx) {
                      final kb = MediaQuery.viewInsetsOf(ctx).bottom;
                      final avail = MediaQuery.sizeOf(ctx).height - kb;
                      return Padding(
                        padding: EdgeInsets.only(bottom: kb),
                        child: SafeArea(
                          top: false,
                          child: SizedBox(
                            height: avail > 0 ? avail * 0.85 : 0.0,
                            child: customSheet ??
                                YomiFilterSheet(
                                  source: source,
                                  filters: filters,
                                  fallbackBuilder: (list, onChanged, {key}) =>
                                      FilterWidget(
                                        key: key,
                                        filterList: list,
                                        onChanged: (_) => onChanged(),
                                      ),
                                  resetLabel: 'Reset',
                                  filterLabel: 'Filter',
                                  onLoadFilter: () async {},
                                  onReset: () {},
                                  onChanged: (_) {},
                                  onFilter: () => Navigator.pop(ctx, 'filter'),
                                ),
                          ),
                        ),
                      );
                    },
                  );
                },
                child: const Text('Open'),
              ),
            ),
          ),
        ),
      ),
    );
  }

  group('0.7.0 Filter sheet responsive height (A2)', () {
    test('manga_home_screen.dart no longer clamps filter sheet to 200px minimum', () {
      final src = File('lib/modules/manga/home/manga_home_screen.dart')
          .readAsStringSync()
          .replaceAll('\r\n', '\n');
      expect(src, isNot(contains('.clamp(200.0')));
      expect(src, contains('avail > 0 ? avail * 0.85 : 0.0'));
    });

    testWidgets('portrait 360x640 fits Reset and Filter buttons cleanly', (tester) async {
      await tester.runAsync(() => YomiPrefs.set('useNewFilter', false));
      tester.view.physicalSize = const Size(360, 640);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.reset);

      final source = Source(id: 101, name: 'TestSource', lang: 'en');
      final filters = [CheckBoxFilter(null, 'Completed', 'completed', null)];

      await tester.pumpWidget(buildHarness(source: source, filters: filters));
      await tester.tap(find.text('Open'));
      await tester.pumpAndSettle();

      expect(tester.takeException(), isNull);
      final resetRect = tester.getRect(find.text('Reset'));
      final filterRect = tester.getRect(find.text('Filter'));
      expect(resetRect.top, greaterThanOrEqualTo(0));
      expect(resetRect.left, greaterThanOrEqualTo(0));
      expect(filterRect.right, lessThanOrEqualTo(360));
      expect(filterRect.bottom, lessThanOrEqualTo(640));
    });

    testWidgets('landscape 640x360 with keyboard viewInsets.bottom=180 keeps Reset & Filter visible', (tester) async {
      await tester.runAsync(() => YomiPrefs.set('useNewFilter', false));
      tester.view.physicalSize = const Size(640, 360);
      tester.view.devicePixelRatio = 1.0;
      tester.view.viewInsets = const FakeViewPadding(bottom: 180);
      addTearDown(tester.view.reset);

      final source = Source(id: 102, name: 'TestSource', lang: 'en');
      final filters = [CheckBoxFilter(null, 'Completed', 'completed', null)];

      await tester.pumpWidget(buildHarness(source: source, filters: filters));
      await tester.tap(find.text('Open'));
      await tester.pumpAndSettle();

      expect(tester.takeException(), isNull);
      final sheetSize = tester.getSize(find.byType(YomiFilterSheet));
      expect(sheetSize.height, closeTo((360 - 180) * 0.85, 0.5));

      final resetRect = tester.getRect(find.text('Reset'));
      final filterRect = tester.getRect(find.text('Filter'));
      expect(resetRect.top, greaterThanOrEqualTo(0));
      expect(filterRect.top, greaterThanOrEqualTo(0));
      expect(resetRect.bottom, lessThanOrEqualTo(180));
      expect(filterRect.bottom, lessThanOrEqualTo(180));
    });

    testWidgets('FilterV2Sheet also fits 640x360 landscape with keyboard viewInsets.bottom=180', (tester) async {
      tester.view.physicalSize = const Size(640, 360);
      tester.view.devicePixelRatio = 1.0;
      tester.view.viewInsets = const FakeViewPadding(bottom: 180);
      addTearDown(tester.view.reset);

      final source = Source(id: 103, name: 'TestSource', lang: 'en');
      final filters = [CheckBoxFilter(null, 'Completed', 'completed', null)];

      await tester.pumpWidget(
        buildHarness(
          source: source,
          filters: filters,
          customSheet: FilterV2Sheet(
            filters: filters,
            onChanged: (_) {},
            onReset: () {},
            onApply: () {},
          ),
        ),
      );
      await tester.tap(find.text('Open'));
      await tester.pumpAndSettle();

      expect(tester.takeException(), isNull);
      final resetRect = tester.getRect(find.text('Đặt Lại'));
      final filterRect = tester.getRect(find.text('Bộ Lọc'));
      expect(resetRect.top, greaterThanOrEqualTo(0));
      expect(filterRect.top, greaterThanOrEqualTo(0));
      expect(resetRect.bottom, lessThanOrEqualTo(180));
      expect(filterRect.bottom, lessThanOrEqualTo(180));
    });
  });
}
