import 'package:flutter_test/flutter_test.dart';
import 'package:mangayomi/modules/manga/detail/manga_web_url.dart';

void main() {
  test('nối địa chỉ trang và đường dẫn bằng đúng một dấu /', () {
    for (final b in ['https://a.b', 'https://a.b/']) {
      expect(joinSiteUrl(b, '/phim/x/'), 'https://a.b/phim/x/');
      expect(joinSiteUrl(b, 'phim/x/'), 'https://a.b/phim/x/');
    }
  });
}
