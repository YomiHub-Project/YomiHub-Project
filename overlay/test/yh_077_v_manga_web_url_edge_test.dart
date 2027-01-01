import 'package:flutter_test/flutter_test.dart';
import 'package:mangayomi/modules/manga/detail/manga_web_url.dart';

void main() {
  test('joinSiteUrl handles absolute, protocol-relative, blank and empty base', () {
    expect(joinSiteUrl('https://a.b', 'https://c.d/x'), 'https://c.d/x');
    expect(joinSiteUrl('https://a.b', '//c.d/x'), 'https://c.d/x');
    expect(joinSiteUrl('http://a.b', '//c.d/x'), 'http://c.d/x');
    expect(joinSiteUrl('https://a.b/', '  /phim/x  '), 'https://a.b/phim/x');
    expect(joinSiteUrl('https://a.b', ''), 'https://a.b/');
    expect(joinSiteUrl('https://a.b', '?page=2'), 'https://a.b/?page=2');
    expect(joinSiteUrl('https://a.b', '#top'), 'https://a.b/#top');
    expect(joinSiteUrl('', '/phim/x'), '/phim/x');
    expect(joinSiteUrl('', 'phim/x'), '/phim/x');
    expect(joinSiteUrl('', ''), '/');
  });

  test('sitePageUrl guards //host, non-http schemes, query/fragment and empty base', () {
    expect(sitePageUrl('https://a.b', '//old.c'), 'https://a.b/');
    expect(sitePageUrl('https://a.b', '//old.c/phim/1?t=2'), 'https://a.b/phim/1?t=2');
    expect(sitePageUrl('https://a.b', 'ftp://old.c'), 'https://a.b/');
    expect(sitePageUrl('https://a.b', 'ftp://old.c/x'), 'https://a.b/');
    expect(sitePageUrl('https://a.b', 'javascript:alert(1)'), 'https://a.b/');
    expect(sitePageUrl('https://a.b', 'https://old.c?id=5'), 'https://a.b/?id=5');
    expect(sitePageUrl('https://a.b', 'https://old.c#s1'), 'https://a.b/#s1');
    expect(sitePageUrl('', 'https://old.c/phim/x'), 'https://old.c/phim/x');
    expect(sitePageUrl('https://a.b', 'https://old.c/100%'), 'https://a.b/100%25');
    expect(sitePageUrl('https://a.b', '   '), 'https://a.b/');
  });
}
