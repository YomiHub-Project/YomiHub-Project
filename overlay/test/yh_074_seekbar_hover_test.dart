import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mangayomi/modules/anime/widgets/custom_seekbar.dart';
import 'package:mangayomi/yomihub/player/resume_policy.dart';
import 'package:media_kit/media_kit.dart';

class _Stream extends Fake implements PlayerStream {
  @override
  Stream<Duration> get position => const Stream.empty();
  @override
  Stream<Duration> get duration => const Stream.empty();
  @override
  Stream<Duration> get buffer => const Stream.empty();
}

class _Player extends Fake implements Player {
  @override
  PlayerState get state => const PlayerState(duration: Duration(minutes: 20));
  @override
  PlayerStream get stream => _Stream();
}

class _Bar extends StatefulWidget {
  const _Bar();
  @override
  State<_Bar> createState() => _BarState();
}

class _BarState extends State<_Bar> {
  bool shown = true;
  bool hovering = false;
  void show(bool value) => setState(() => shown = value);
  final marks = ValueNotifier<List<(String, int)>>([]);

  @override
  Widget build(BuildContext context) => shown
      ? CustomSeekBar(
          player: _Player(),
          chapterMarks: marks,
          onHoverChanged: (h) => setState(() => hovering = h),
        )
      : const Text('hidden');
}

void main() {
  testWidgets('hiding the bar under the cursor leaves the parent working', (
    tester,
  ) async {
    await tester.pumpWidget(
      const MaterialApp(home: Scaffold(body: Center(child: _Bar()))),
    );
    final state = tester.state<_BarState>(find.byType(_Bar));
    final mouse = await tester.createGesture(kind: PointerDeviceKind.mouse);
    await mouse.addPointer(location: Offset.zero);
    addTearDown(mouse.removePointer);
    await mouse.moveTo(tester.getCenter(find.byType(CustomSeekBar)));
    await tester.pump();
    expect(state.hovering, isTrue);

    state.show(false);
    await tester.pump();
    expect(tester.takeException(), isNull);
    expect(find.text('hidden'), findsOneWidget);

    state.show(true);
    expect(tester.binding.hasScheduledFrame, isTrue);
    await tester.pump();
    expect(find.byType(CustomSeekBar), findsOneWidget);
  });

  test('a place past the end of a shorter server starts a little earlier', () {
    const total = Duration(minutes: 23, seconds: 18);
    Duration fit(int s, [Duration t = total]) =>
        YomiResumePolicy.fitTarget(Duration(seconds: s), t);
    expect(fit(1397), total - const Duration(seconds: 35));
    expect(fit(1450), total - const Duration(seconds: 35));
    expect(fit(900), const Duration(seconds: 900));
    expect(fit(1397, Duration.zero), const Duration(seconds: 1397));
  });

  test('a seek that lands far past the place goes back once', () {
    Duration? back(int target, int position, int since) =>
        YomiResumePolicy.backOff(
          target: Duration(seconds: target),
          position: Duration(seconds: position),
          sinceSeek: Duration(seconds: since),
        );
    expect(back(1696, 1720, 2), const Duration(seconds: 1670));
    expect(back(1696, 1700, 2), isNull);
    expect(back(1696, 1706, 9), isNull, reason: 'it simply played on');
    expect(back(1696, 1400, 2), isNull);
    expect(back(1696, 2400, 2), isNull, reason: 'the viewer went there');
    expect(back(12, 30, 1), isNull);
  });
}
