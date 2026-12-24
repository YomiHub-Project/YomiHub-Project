import 'package:flutter_test/flutter_test.dart';
import 'package:mangayomi/yomihub/player/resume_policy.dart';

void main() {
  bool fell(int last, int at, {int total = 3236}) => YomiResumePolicy.fellBack(
    last: Duration(seconds: last),
    position: Duration(seconds: at),
    total: Duration(seconds: total),
  );

  test('a stream that starts over does not replace the place reached', () {
    expect(fell(896, 8), isTrue);
    expect(
      YomiResumePolicy.persistBlocker(
        mediaOpenStarted: true,
        live: false,
        natureResolved: true,
        targetCompleted: true,
        pendingTarget: Duration.zero,
        unmetTarget: const Duration(seconds: 896),
        position: const Duration(seconds: 8),
      ),
      'resume-failed',
    );
  });

  test('normal seeks and a replay after the end are left alone', () {
    expect(fell(896, 300), isFalse);
    expect(fell(70, 40), isFalse);
    expect(fell(3230, 0), isFalse);
  });
}
