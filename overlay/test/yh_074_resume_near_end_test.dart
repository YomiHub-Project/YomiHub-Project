import 'package:flutter_test/flutter_test.dart';
import 'package:mangayomi/yomihub/player/resume_policy.dart';

void main() {
  Duration at(int pos, int total) => YomiResumePolicy.storedPosition(
    dbPositionMs: pos * 1000,
    dbTotalMs: total * 1000,
  );

  test('dừng trong 30 giây cuối thì lần sau xem lại từ đầu', () {
    expect(at(24 * 60 + 24, 24 * 60 + 40), Duration.zero); // Conan 1221, Note 9
    expect(at(24 * 60, 24 * 60 + 40), const Duration(minutes: 24));
  });

  test('video ngắn hoặc chưa biết độ dài thì giữ nguyên vị trí', () {
    expect(at(40, 60), const Duration(seconds: 40));
    expect(at(1000, 0), const Duration(seconds: 1000));
  });

  test('vị trí trong bộ nhớ tạm cũng theo luật này', () {
    expect(
      YomiResumePolicy.storedPosition(
        dbPositionMs: 0,
        dbTotalMs: 0,
        mark: const ResumeMark(1464000, 1480000, 1),
      ),
      Duration.zero,
    );
  });
}
