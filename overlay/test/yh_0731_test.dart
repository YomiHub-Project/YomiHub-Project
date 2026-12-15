// YomiHub 0.7.3.1 (chủ dự án 15/12/2026 15:13–15:17):
//  * Thông báo gộp vào "Hoạt động" (bố cục Mới, không phải TV);
//  * "Mẫu Extension" có lại nút Cài đặt tiện ích, Mở trong trình duyệt và nút Short;
//  * logo dựng từ đúng YomiHub.png / YomiHub_result.ico, giữ tấm trắng.
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:mangayomi/yomihub/library/library_hub.dart';

const _order = <String>[
  '/MangaLibrary',
  '/AnimeLibrary',
  '/NovelLibrary',
  '/booru',
  '/updates',
  '/history',
  '/browse',
  '/more',
];

void main() {
  group('0.7.3.1 – Thông báo trong Hoạt động', () {
    test('bố cục Mới: một mục Hoạt động ngay sau Thư viện, tab đầu là Thông báo', () {
      final nav = buildMainNav(order: _order, hidden: const [], tv: false, modern: true);
      expect(nav, [kLibraryHubNav, kActivityNav, '/booru', '/browse', '/more']);
      expect(nav.where((d) => d == kNoticesNav), isEmpty);
      expect(
        activityTabs(order: _order, hidden: const [], tv: false, modern: true).first,
        kNoticesNav,
      );
      expect(navKeyForLocation(kNoticesNav, nav), kActivityNav);
    });

    test('thứ tự lưu cũ có sẵn /notifications vẫn chỉ ra một mục Hoạt động', () {
      final nav = buildMainNav(
        order: const ['/AnimeLibrary', '/notifications', '/updates', '/history', '/more'],
        hidden: const [],
        tv: false,
        modern: true,
      );
      expect(nav, [kLibraryHubNav, kActivityNav, '/more']);
    });

    test('bố cục Cũ và TV giữ nút Thông báo riêng ngay sau Thư viện', () {
      for (final tv in [false, true]) {
        final nav = buildMainNav(order: _order, hidden: const [], tv: tv, modern: tv);
        expect(nav.indexOf(kNoticesNav), nav.indexOf(kLibraryHubNav) + 1);
        expect(nav.contains(kActivityNav), isFalse);
      }
    });

    test('chuông đã bị ẩn (cài đặt khôi phục) thì không chèn lại', () {
      final nav = buildMainNav(order: _order, hidden: const ['/notifications'], tv: false, modern: false);
      expect(nav.contains(kNoticesNav), isFalse);
      // bố cục Mới: Thông báo ẩn → nhóm chỉ còn Cập nhật + Lịch sử
      expect(
        activityTabs(order: _order, hidden: const ['/notifications'], tv: false, modern: true),
        ['/updates', '/history'],
      );
    });

    test('mở Hoạt động lần đầu vào Thông báo, sau đó nhớ tab dùng gần nhất', () {
      YomiLibraryHub.activity = activityTabs(order: _order, hidden: const [], tv: false, modern: true);
      YomiLibraryHub.lastActivity = null;
      expect(YomiLibraryHub.resolve(kActivityNav), kNoticesNav);
      YomiLibraryHub.visit('/updates');
      expect(YomiLibraryHub.resolve(kActivityNav), '/updates');
      expect(YomiLibraryHub.stripFor(kNoticesNav), [kNoticesNav, '/updates', '/history']);
      YomiLibraryHub.activity = const [];
      YomiLibraryHub.lastActivity = null;
    });
  });

  group('0.7.3.1 – Mẫu Extension', () {
    test('trang tổng quan tiện ích có nút Cài đặt và Mở trong trình duyệt', () {
      final src = File('lib/yomihub/browse/source_overview.dart').readAsStringSync();
      expect(src, contains("ValueKey('yh_source_overview_settings')"));
      expect(src, contains("'/extension_detail'"));
      expect(src, contains("ValueKey('yh_source_overview_webview')"));
      expect(src, contains("'/mangawebview'"));
      // nút Short cho tiện ích có Short Video (chủ dự án 15:26)
      expect(src, contains("ValueKey('yh_source_overview_short')"));
      expect(src, contains('YomiShorts.supports(source'));
      expect(src, contains('YomiShortsScreen(source: source)'));
    });
  });

  group('0.7.3.1 – logo gốc', () {
    test('icon Android có tấm trắng (nền adaptive trắng) và .ico đủ 10 cỡ', () {
      final xml = File(
        'android/app/src/main/res/mipmap-anydpi-v26/ic_launcher.xml',
      ).readAsStringSync();
      expect(xml, contains('@mipmap/launcher_background'));
      final bg = File('android/app/src/main/res/mipmap-mdpi/launcher_background.png');
      expect(bg.existsSync(), isTrue);
      final ico = File('windows/runner/resources/app_icon.ico').readAsBytesSync();
      expect(ico[2] | (ico[3] << 8), 1); // kiểu ICO
      expect(ico[4] | (ico[5] << 8), 10);
    });
  });
  group('0.7.3.1 – huy hiệu trên TV (Copilot r2 C3)', () {
    test('TV/anime-only: huy hiệu Cập nhật không đếm Truyện/Tiểu thuyết bị ẩn', () {
      final src = File('lib/modules/main_view/main_screen.dart').readAsStringSync();
      expect(src, contains('final tvOnly = isTv || kIsTvBuild || ref.watch(animeOnlyTvModeProvider);'));
      expect(src, contains('hideManga: tvOnly || _isNavHidden("/MangaLibrary", hideItems)'));
      expect(src, contains('hideNovel: tvOnly || _isNavHidden("/NovelLibrary", hideItems)'));
    });
  });
  group('0.7.3.1 – logo trong ứng dụng là ảnh gốc', () {
    test('không còn glyph tô màu thay logo; dùng yomiLogoAsset (YomiHub.png)', () {
      expect(File('lib/utils/constant.dart').readAsStringSync(),
          contains("const yomiLogoAsset = 'assets/app_icons/icon.png';"));
      for (final p in [
        'lib/modules/main_view/main_screen.dart',
        'lib/modules/more/about/about_screen.dart',
        'lib/modules/more/more_screen.dart',
        'lib/modules/onboarding/onboarding_screen.dart',
        'lib/modules/widgets/loading_icon.dart',
        'lib/yomihub/ui/mangayomi_v2/mv2_adaptive.dart',
        'lib/yomihub/ui/mangayomi_v2/mv2_nav_shell.dart',
      ]) {
        final src = File(p).readAsStringSync();
        expect(src, isNot(contains('appIconAssets[2]')), reason: p);
        expect(src, contains('yomiLogoAsset'), reason: p);
      }
      expect(File('assets/app_icons/icon.png').existsSync(), isTrue);
      // màn chờ: logo gốc hiện trọn, chỉ bo tròn – không phóng to cắt mép
      final splash = File('lib/yomihub/splash/yomi_splash.dart').readAsStringSync();
      final logo = splash.substring(splash.indexOf('Widget _logo(double t)'),
          splash.indexOf('static const _icons'));
      expect(logo, isNot(contains('Transform.scale(')));
      expect(logo, contains('fit: BoxFit.contain'));
      expect(logo, contains('BorderRadius.circular(r)'));
    });
  });
}
