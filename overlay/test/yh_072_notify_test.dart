// YomiHub 0.7.2 – nút Thông báo: bộ ghi trung tâm, chặn SnackBar, vị trí chuông.
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mangayomi/yomihub/library/library_hub.dart';
import 'package:mangayomi/yomihub/notify/notification_center.dart';

void main() {
  setUp(YhNotificationCenter.resetForTest);

  test('ghi thông báo, mới nhất trước, đếm chưa đọc', () {
    YhNotificationCenter.add('A');
    YhNotificationCenter.add('B', kind: YhNoticeKind.error);
    final items = YhNotificationCenter.items;
    expect(items.map((e) => e.text), ['B', 'A']);
    expect(items.first.kind, YhNoticeKind.error);
    expect(YhNotificationCenter.unread.value, 2);
    YhNotificationCenter.markAllRead();
    expect(YhNotificationCenter.unread.value, 0);
  });

  test('gộp thông báo trùng trong 30 giây thành ×n', () {
    final t = DateTime.now();
    YhNotificationCenter.add('Lỗi mạng', now: t);
    YhNotificationCenter.add('Lỗi mạng', now: t.add(const Duration(seconds: 10)));
    YhNotificationCenter.add('Lỗi mạng', now: t.add(const Duration(seconds: 20)));
    expect(YhNotificationCenter.items.length, 1);
    expect(YhNotificationCenter.items.first.count, 3);
    YhNotificationCenter.add('Lỗi mạng', now: t.add(const Duration(minutes: 5)));
    expect(YhNotificationCenter.items.length, 2);
  });

  test('giới hạn số mục và thông báo rỗng', () {
    for (var i = 0; i < YhNotificationCenter.maxItems + 20; i++) {
      YhNotificationCenter.add('n$i');
    }
    expect(YhNotificationCenter.items.length, YhNotificationCenter.maxItems);
    expect(YhNotificationCenter.items.first.text, 'n${YhNotificationCenter.maxItems + 19}');
    YhNotificationCenter.add('   ');
    expect(YhNotificationCenter.items.first.text, isNotEmpty);
  });

  test('toJson/fromJson giữ hành động theo route, bỏ hành động trong phiên', () {
    final n = YhNotificationCenter.add(
      'Cloudflare',
      kind: YhNoticeKind.cloudflare,
      actionLabel: 'Giải',
      actionRoute: '/mangawebview',
      actionExtra: {'url': 'https://x.test', 'title': ''},
    );
    final back = YhNotice.fromJson(n.toJson())!;
    expect(back.text, 'Cloudflare');
    expect(back.kind, YhNoticeKind.cloudflare);
    expect(back.actionRoute, '/mangawebview');
    expect(back.actionExtra!['url'], 'https://x.test');
    final m = YhNotificationCenter.add('Xem', actionLabel: 'Xem', action: () {});
    final mb = YhNotice.fromJson(m.toJson())!;
    expect(mb.hasAction, isFalse);
  });

  test('yhWidgetText trích chữ từ Row/Padding/Text', () {
    final w = Padding(
      padding: EdgeInsets.zero,
      child: Row(children: const [Icon(Icons.info), Expanded(child: Text('Xin chào')), Text('YomiHub')]),
    );
    expect(yhWidgetText(w), 'Xin chào – YomiHub');
    expect(yhWidgetText(const Text.rich(TextSpan(text: 'a', children: [TextSpan(text: 'b')]))), 'ab');
  });

  test('yhToastText và yhShowNotification ghi vào Thông báo', () {
    yhToastText(text: 'Đang kiểm tra', duration: const Duration(seconds: 2));
    yhShowNotification(title: (_) => const Text('Đã tạo bản sao lưu!'));
    expect(YhNotificationCenter.items.map((e) => e.text), ['Đã tạo bản sao lưu!', 'Đang kiểm tra']);
  });

  testWidgets('SnackBar không hiện, được ghi kèm nút hành động', (tester) async {
    var pressed = false;
    await tester.pumpWidget(
      MaterialApp(
        builder: (context, child) => YhScaffoldMessenger(child: child!),
        home: Scaffold(
          body: Builder(
            builder: (context) => TextButton(
              onPressed: () => ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: const Text('Phát hiện 2 nhóm tiện ích trùng'),
                  action: SnackBarAction(label: 'Xem', onPressed: () => pressed = true),
                ),
              ),
              child: const Text('go'),
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.text('go'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 50));
    expect(find.text('Phát hiện 2 nhóm tiện ích trùng'), findsNothing);
    final n = YhNotificationCenter.items.first;
    expect(n.text, 'Phát hiện 2 nhóm tiện ích trùng');
    expect(n.actionLabel, 'Xem');
    YhNotificationCenter.runAction(n);
    expect(pressed, isTrue);
  });

  testWidgets('chuông có huy hiệu số chưa đọc', (tester) async {
    YhNotificationCenter.add('x');
    YhNotificationCenter.add('y');
    await tester.pumpWidget(const MaterialApp(home: Scaffold(body: YhNoticeBell())));
    expect(find.text('2'), findsOneWidget);
    YhNotificationCenter.markAllRead();
    await tester.pump();
    expect(find.text('2'), findsNothing);
  });

  test('chuông Thông báo đứng ngay sau Thư viện', () {
    final dest = buildMainNav(
      order: const ['/MangaLibrary', '/AnimeLibrary', '/NovelLibrary', '/updates', '/history', '/browse', '/more'],
      hidden: const [],
      tv: false,
      modern: false,
    );
    expect(dest.indexOf(kNoticesNav), dest.indexOf(kLibraryHubNav) + 1);
    final tvDest = buildMainNav(
      order: const ['/AnimeLibrary', '/updates', '/browse', '/more'],
      hidden: const [],
      tv: true,
      modern: true,
    );
    expect(tvDest.indexOf(kNoticesNav), tvDest.indexOf(kLibraryHubNav) + 1);
  });
}
