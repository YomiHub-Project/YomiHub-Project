import 'package:flutter_test/flutter_test.dart';
import 'package:mangayomi/yomihub/player/youtube_link.dart';

void main() {
  test('an embedded YouTube page becomes the normal page, others stay', () {
    const watch = 'https://www.youtube.com/watch?v=UaVTIH8mujA';
    expect(webPlayerPage('https://www.youtube.com/embed/UaVTIH8mujA?autoplay=1'), watch);
    expect(webPlayerPage('https://www.youtube-nocookie.com/embed/UaVTIH8mujA?start=30'), '$watch&t=30s');
    expect(webPlayerPage('$watch&t=95s'), '$watch&t=95s');
    const list = 'https://www.youtube.com/embed/videoseries?list=PL1';
    expect(webPlayerPage(list), list);
    expect(webPlayerPage('https://example.com/embed/abc'), 'https://example.com/embed/abc');
  });
}
