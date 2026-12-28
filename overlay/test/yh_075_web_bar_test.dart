import 'package:flutter_test/flutter_test.dart';
import 'package:mangayomi/yomihub/player/web_player.dart';

void main() {
  test('web player bar stays until the video runs, 45 s at most', () {
    bool keep(bool playing, int s) =>
        yhKeepWebBar(playing: playing, waited: Duration(seconds: s));
    expect(keep(false, 4), isTrue);
    expect(keep(false, 44), isTrue);
    expect(keep(false, 45), isFalse);
    expect(keep(true, 4), isFalse);
  });
}
