// YomiHub 0.7.5 – Nhóm C: kiểm tra i18n cho CSV Tủ Sách, HTML chia sẻ LAN,
// tên Booru, và đồng bộ khoá / biến {p0} của các gói dịch i18n_075_*.json.
import 'package:flutter_test/flutter_test.dart';
import 'package:mangayomi/yomihub/booru/booru_models.dart';
import 'package:mangayomi/yomihub/booru/booru_screen.dart';
import 'package:yomihub_plugin_paper_bookcase/yomihub_plugin_paper_bookcase.dart';
import 'package:mangayomi/yomihub/i18n/yomi_tr.dart';
import 'package:mangayomi/yomihub/share/lan_share.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  tearDown(() {
    YomiTr.lang = 'vi';
    YomiLanShare.currentMedia = null;
    YomiLanShare.instance.deviceName = 'YomiHub';
  });

  group('Bookshelf CSV header compatibility', () {
    test('csvHeader constant keeps legacy Vietnamese headers', () {
      expect(BookshelfStore.csvHeader.first, 'Tên bộ');
      expect(BookshelfStore.csvHeader[1], 'Tập');
      expect(BookshelfStore.csvHeader, hasLength(14));
      expect(BookshelfStore.localizedCsvHeader, hasLength(14));
      expect(BookshelfStore.localizedCsvHeader.first, 'Tên bộ');
    });

    test('isCsvHeaderRow accepts legacy Vietnamese and English headers', () {
      expect(BookshelfStore.isCsvHeaderRow(['Tên bộ', 'Tập']), isTrue);
      expect(BookshelfStore.isCsvHeaderRow(['Ten bo', 'Tap']), isTrue);
      expect(BookshelfStore.isCsvHeaderRow(['Series title', 'Volume']), isTrue);
      expect(BookshelfStore.isCsvHeaderRow(['Series', 'Volume']), isTrue);
    });

    test('isCsvHeaderRow does not skip real book rows with volume numbers', () {
      expect(BookshelfStore.isCsvHeaderRow(['One Piece', '105']), isFalse);
      expect(BookshelfStore.isCsvHeaderRow(['Series title', '1-5']), isFalse);
      expect(BookshelfStore.isCsvHeaderRow(['Series', '2']), isFalse);
      expect(BookshelfStore.isCsvHeaderRow([]), isFalse);
      expect(BookshelfStore.isCsvHeaderRow(['', 'Tập']), isFalse);
    });
  });

  group('LAN share HTML escaping', () {
    test('escapes deviceName and currentMedia fields against HTML injection', () {
      final share = YomiLanShare.instance;
      share.deviceName = 'Phone <script>alert(1)</script> & "test"';
      YomiLanShare.setCurrentMedia(
        title: '<b>Bad</b> & \'Title\'',
        link: 'https://example.com/?a=1&b=2"><img src=x>',
        type: 'video/mp4',
      );
      final html = share.buildPageHtml();
      expect(html, contains('<html lang="vi">'));
      expect(html, isNot(contains('<script>alert(1)</script>')));
      expect(html, contains('&lt;script&gt;alert(1)&lt;'));
      expect(html, isNot(contains('<b>Bad</b>')));
      expect(html, contains('const yhSending='));
      expect(html, contains('const yhDone='));
      expect(html, contains('const yhErr='));
      expect(html, contains("replace('{p0}',()=>file.name)"));
    });
  });

  group('Booru display name', () {
    test('booruSiteName preserves custom site names and konachan_net in vi', () {
      final k = BooruSite.builtIn.firstWhere((s) => s.id == 'konachan_net');
      expect(booruSiteName(k), 'Konachan (an toàn)');
      const custom = BooruSite(
        id: 'custom_1',
        name: 'My Board',
        type: BooruType.danbooru,
        baseUrl: 'https://example.com',
      );
      expect(booruSiteName(custom), 'My Board');
    });
  });
}
