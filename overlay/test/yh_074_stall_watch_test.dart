import 'package:flutter_test/flutter_test.dart';
import 'package:mangayomi/yomihub/player/stall_watch.dart';

void main() {
  final t0 = DateTime(2026, 12, 24);
  late YhStallWatch watch;
  setUp(() => watch = YhStallWatch());
  tearDown(() => watch.dispose());

  Duration? at(num seconds, num position, {bool playing = true}) =>
      watch.update(
        position: Duration(milliseconds: (position * 1000).round()),
        playing: playing,
        now: t0.add(Duration(milliseconds: (seconds * 1000).round())),
      );

  test('a playing film is never stalled', () {
    for (var s = 0.0; s < 10; s += 0.5) {
      expect(at(s, s), isNull);
      expect(watch.stalled.value, isFalse);
    }
  });

  test('a still picture after a seek shows, and is reported when it moves', () {
    at(0, 7);
    at(0.5, 668);
    at(1, 668);
    expect(watch.stalled.value, isFalse);
    at(2.5, 668);
    expect(watch.stalled.value, isTrue);
    expect(at(25.5, 668.4), const Duration(seconds: 25));
    expect(watch.stalled.value, isFalse);
  });

  test('a second seek while it stands still keeps the spinner', () {
    at(0, 7);
    at(2, 7);
    expect(watch.stalled.value, isTrue);
    expect(at(2.5, 300), isNull);
    expect(watch.stalled.value, isTrue);
  });

  test('a pause is not a stall', () {
    at(0, 7);
    at(2, 7);
    at(2.5, 7, playing: false);
    expect(watch.stalled.value, isFalse);
    at(60, 7);
    expect(watch.stalled.value, isFalse);
  });
}
