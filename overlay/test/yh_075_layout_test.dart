import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mangayomi/l10n/generated/app_localizations.dart';
import 'package:mangayomi/models/manga.dart';
import 'package:mangayomi/models/source.dart';
import 'package:mangayomi/services/fetch_subtitles.dart';
import 'package:mangayomi/yomihub/extensions/extension_update_all.dart';
import 'package:mangayomi/yomihub/library/library_template.dart';

Widget _app(Widget child, {double textScale = 1}) => ProviderScope(
  child: MaterialApp(
    localizationsDelegates: AppLocalizations.localizationsDelegates,
    supportedLocales: AppLocalizations.supportedLocales,
    home: Builder(
      builder: (context) => MediaQuery(
        data: MediaQuery.of(
          context,
        ).copyWith(textScaler: TextScaler.linear(textScale)),
        child: Scaffold(body: child),
      ),
    ),
  ),
);

void _expectOnScreen(WidgetTester tester, Finder finder, double width) {
  final rect = tester.getRect(finder);
  expect(rect.left, greaterThanOrEqualTo(0));
  expect(rect.right, lessThanOrEqualTo(width));
}

void main() {
  group('0.7.5 – Mẫu Thư Viện / Mẫu Extension: không nút nào bị che', () {
    for (final (width, scale) in [(320.0, 1.0), (360.0, 1.5), (1280.0, 1.0)]) {
      testWidgets('hàng Danh mục ở ${width.toInt()} px, chữ x$scale', (
        tester,
      ) async {
        tester.view.physicalSize = Size(width, 700);
        tester.view.devicePixelRatio = 1;
        addTearDown(tester.view.reset);
        var toggled = 0;
        await tester.pumpWidget(
          _app(
            textScale: scale,
            YhCategoryRow(
              itemType: ItemType.manga,
              expanded: false,
              onToggle: () => toggled++,
              chips: SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Row(
                  children: [
                    for (var i = 0; i < 30; i++) Text('Danh mục $i  '),
                  ],
                ),
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull);
        final more = find.byKey(const ValueKey('yh_library_more'));
        final grid = find.byKey(const ValueKey('yh_library_grid_size'));
        _expectOnScreen(tester, more, width);
        _expectOnScreen(tester, grid, width);
        await tester.tap(more);
        expect(toggled, 1);
      });

      testWidgets('thanh Bộ lọc / Short / Cài Đặt ở ${width.toInt()} px, chữ x$scale', (
        tester,
      ) async {
        tester.view.physicalSize = Size(width, 700);
        tester.view.devicePixelRatio = 1;
        addTearDown(tester.view.reset);
        final taps = <String>[];
        Widget button(String name) => FilledButton.tonalIcon(
          key: ValueKey(name),
          onPressed: () => taps.add(name),
          icon: const Icon(Icons.settings_outlined),
          label: Text(name),
        );
        await tester.pumpWidget(
          _app(
            textScale: scale,
            YhFilterBar(
              onFilter: () => taps.add('filter'),
              extra: [button('Short')],
              trailing: button('Settings'),
            ),
          ),
        );
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull);
        final filter = find.byIcon(Icons.filter_list);
        final short = find.byKey(const ValueKey('Short'));
        final settings = find.byKey(const ValueKey('Settings'));
        for (final f in [filter, short, settings]) {
          _expectOnScreen(tester, f, width);
          await tester.tap(f);
        }
        expect(taps, ['filter', 'Short', 'Settings']);
        // "Cài Đặt" ở mép phải, không đè lên nút khác.
        expect(tester.getRect(settings).right, closeTo(width - 10, 1));
        expect(
          tester.getRect(settings).overlaps(tester.getRect(short)),
          isFalse,
        );
      });
    }

    test('thẻ hàng ngang theo Kích thước lưới', () {
      expect(yhRowCardWidth(360, 0, fallback: yhDefaultCardWidth(360)), 112);
      expect(yhRowCardWidth(1280, null, fallback: yhDefaultCardWidth(1280)), 140);
      expect(yhRowCardWidth(360, 3, fallback: 112), closeTo(105.3, 0.1));
      expect(
        yhRowCardWidth(360, 2, fallback: 112),
        greaterThan(yhRowCardWidth(360, 4, fallback: 112)),
      );
    });
  });

  group('0.7.5 – Cập nhật tất cả chạy tiếp khi rời màn Tiện ích', () {
    test('không gọi ref bên trong từng lượt cập nhật', () {
      final src = File(
        'lib/modules/browse/extension/extension_screen.dart',
      ).readAsStringSync();
      final start = src.indexOf('static Future<void> _updateSource(');
      expect(start, greaterThan(0));
      final body = src.substring(start, src.indexOf('@override', start));
      expect(body, isNot(contains('ref.')));
    });

    test('mỗi lúc chỉ một lượt; xong thì chạy lại được', () async {
      Source s(int id) => Source(id: id, name: 's$id', lang: 'vi');
      final first = YomiExtensionUpdateAll.runAllExclusive(
        [s(1), s(2)],
        (_) => Future<void>.delayed(const Duration(milliseconds: 20)),
      );
      expect(YomiExtensionUpdateAll.running.value, isTrue);
      expect(
        await YomiExtensionUpdateAll.runAllExclusive([s(3)], (_) async {}),
        isNull,
      );
      expect((await first)!.failed, 0);
      expect(YomiExtensionUpdateAll.running.value, isFalse);
    });
  });

  group('0.7.5 – TheSubtitleDB /v1 (GitHub issue 8)', () {
    Map<String, dynamic> item(int id, String lang, String? rel) => {
      'id': id,
      'language': lang,
      'format': 'srt',
      'encoding': 'utf-8',
      'release_name': rel,
      'hearing_impaired': id.isEven,
      'download_url': 'https://api.thesubtitledb.org/get/$id',
    };

    test('phim: đọc subtitles.items, bỏ trùng và bỏ mục thiếu liên kết', () {
      final list = parseTheSubtitleDb({
        'title': {'name': 'Parasite'},
        'subtitles': {
          'total': 4,
          'items': [
            item(1, 'vi', 'Parasite.2019\r\n1080p'),
            item(1, 'vi', 'Parasite.2019'),
            item(2, 'en', null),
            {'id': 3, 'language': 'fr'},
          ],
        },
      });
      expect(list.map((e) => e.id), ['tsdb_1', 'tsdb_2']);
      expect(list.first.name, 'Parasite.2019 1080p');
      expect(list.last.name, 'Parasite');
      expect(list.last.isHearingImpaired, isTrue);
    });

    test('phim bộ: đọc theo mùa/tập và ghi nhãn tập', () {
      final list = parseTheSubtitleDb({
        'title': {'name': 'Show'},
        'seasons': [
          {
            'season': 1,
            'episodes': [
              {
                'season': 1,
                'episode': 2,
                'subtitles': {
                  'items': [item(5, 'vi', 'Show.WEB'), item(6, 'vi', 'Show.S01E02.HDTV')],
                },
              },
            ],
          },
        ],
      });
      expect(list.map((e) => e.name), ['Show.WEB · S01E02', 'Show.S01E02.HDTV']);
    });

    test('dữ liệu lạ không làm hỏng danh sách; không còn gọi /app/', () {
      expect(parseTheSubtitleDb(null), isEmpty);
      expect(parseTheSubtitleDb({'subtitles': []}), isEmpty);
      final src = File('lib/services/fetch_subtitles.dart').readAsStringSync();
      expect(src, isNot(contains('thesubtitledb.org/app/')));
      expect(src, contains('thesubtitledb.org/v1/by-imdb/'));
    });
  });
}
