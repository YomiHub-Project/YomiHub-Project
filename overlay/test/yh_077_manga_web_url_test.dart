import 'package:flutter_test/flutter_test.dart';
import 'package:mangayomi/modules/manga/detail/manga_web_url.dart';

void main() {
  test('nối địa chỉ trang và đường dẫn bằng đúng một dấu /', () {
    for (final b in ['https://a.b', 'https://a.b/']) {
      expect(joinSiteUrl(b, '/phim/x/'), 'https://a.b/phim/x/');
      expect(joinSiteUrl(b, 'phim/x/'), 'https://a.b/phim/x/');
    }
  });

  test('a link without a page gives the home page', () {
    expect(sitePageUrl('https://a.b', 'https://a.b'), 'https://a.b/');
    expect(sitePageUrl('https://a.b//', 'https://old.c/phim/x/'), 'https://a.b/phim/x/');
    expect(sitePageUrl('https://a.b', ''), 'https://a.b/');
    expect(sitePageUrl('https://a.b', 'phim/x?t=1'), 'https://a.b/phim/x?t=1');
  });

  test('links inside a page', () {
    expect(linkInPage('https://a.b/truyen/x/', '/chuong/2'), 'https://a.b/chuong/2');
    expect(linkInPage('https://a.b/truyen/x/', 'chuong-2'), 'https://a.b/truyen/x/chuong-2');
    expect(linkInPage('https://a.b/', 'https://c.d/e'), 'https://c.d/e');
    expect(linkInPage('https://a.b/', '#note-1'), isNull);
    expect(linkInPage('/', '/chuong/2'), '/chuong/2');
  });

  test('a title saved with an address of the extension alone is looked up again', () {
    const code = 'link: this.__paged(d.url || url, d.web)';
    expect(needsPageLookup(code, '/movie/ma-phap-su'), isTrue);
    expect(needsPageLookup(code, '/tim-kiem/The+Water+Magician/#yh=x'), isTrue);
    expect(needsPageLookup(code, '/phim/mizu-zokusei-a1/#yh=x'), isFalse);
    expect(needsPageLookup('link: a.getHref', '/phim/x/'), isFalse);
    expect(needsPageLookup(null, '/phim/x/'), isFalse);
  });
}
