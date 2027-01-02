import 'package:flutter_test/flutter_test.dart';
import 'package:mangayomi/models/video.dart';
import 'package:mangayomi/yomihub/player/watched_server.dart';
import 'package:mangayomi/yomihub/player/web_stream.dart';

// 0.7.7: "Download" in the player keeps the server on the screen.
void main() {
  Video v(String url, String name) => Video(url, name, url);
  final direct = v('https://a.test/f.mp4?t=1', 'BiliBili 360p (tải về)');
  final page = v(
    '${YomiWebStream.prefix}https://b.test/tap-07.html',
    'AVSub #1',
  );
  final page2 = v(
    '${YomiWebStream.prefix}https://b.test/tap-07.html?sv=2',
    'AVSub #2',
  );
  final all = [direct, page, page2];

  setUp(YomiWebStream.resetForTest);

  test('the page that was watched, although a file is easier', () {
    YhWatchedServer.note(1, page2.url, page2.quality);
    expect(YhWatchedServer.among(1, all), page2);
  });

  test('a film found inside a page stands for that page', () {
    YomiWebStream.remember(
      YomiWebStream.pageOf(page),
      v('https://cdn.test/sora/123', 'AVSub #1'),
    );
    YhWatchedServer.note(2, 'https://cdn.test/sora/123', '');
    expect(YhWatchedServer.among(2, all), page);
  });

  test('a new token: the name decides, when only one has it', () {
    YhWatchedServer.note(3, 'https://a.test/f.mp4?t=0', direct.quality);
    expect(YhWatchedServer.among(3, all), direct);
    final twin = v('https://c.test/f.mp4', direct.quality);
    expect(YhWatchedServer.among(3, [...all, twin]), isNull);
  });

  test('never watched: nothing is preferred', () {
    expect(YhWatchedServer.among(99, all), isNull);
    expect(YhWatchedServer.among(null, all), isNull);
  });
}
