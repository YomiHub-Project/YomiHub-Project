import 'package:flutter_test/flutter_test.dart';
import 'package:mangayomi/yomihub/player/player_open_state.dart';

void main() {
  tearDown(YhPlayerOpenState.reset);

  bool shown(int fromMs, int toMs, int runningMs) {
    YhPlayerOpenState.failed.value = true;
    YhPlayerOpenState.clearWhilePlaying(
      from: Duration(milliseconds: fromMs),
      to: Duration(milliseconds: toMs),
      running: Duration(milliseconds: runningMs),
    );
    return YhPlayerOpenState.failed.value;
  }

  test('the failure panel goes once the film really plays', () {
    expect(shown(9000, 9250, 1200), isFalse);
  });

  test('a first frame, a reset to 0 and a jump keep it', () {
    expect(shown(0, 200, 200), isTrue);
    expect(shown(50000, 0, 9000), isTrue);
    expect(shown(0, 634000, 9000), isTrue);
  });
}
