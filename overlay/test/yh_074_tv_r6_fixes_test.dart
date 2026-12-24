import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mangayomi/modules/widgets/tv_escapable_slider.dart';
import 'package:mangayomi/utils/platform_utils.dart';
import 'package:mangayomi/yomihub/player/resume_policy.dart';

void main() {
  tearDown(() => debugIsTvOverride = null);

  testWidgets('on a TV, Down leaves a slider and Right changes it', (t) async {
    debugIsTvOverride = true;
    var value = 10.0;
    final below = FocusNode();
    addTearDown(below.dispose);
    await t.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: StatefulBuilder(
            builder: (_, set) => Column(
              children: [
                TvSliderKeys(
                  child: Slider(
                    autofocus: true,
                    value: value,
                    max: 60,
                    divisions: 12,
                    onChanged: (v) => set(() => value = v),
                  ),
                ),
                TextButton(
                  focusNode: below,
                  onPressed: () {},
                  child: const Text('below'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
    await t.pump();
    await t.sendKeyEvent(LogicalKeyboardKey.arrowRight);
    await t.pump();
    expect(value, 15);
    await t.sendKeyEvent(LogicalKeyboardKey.arrowDown);
    await t.pump();
    expect(value, 15);
    expect(below.hasFocus, isTrue);
  });

  group('a resume that was given up', () {
    const target = Duration(minutes: 12);
    Duration? carry(Duration engine) => YomiResumePolicy.carryOver(
      pendingTarget: target,
      targetCompleted: true,
      unmetTarget: target,
      enginePosition: engine,
      uiPosition: engine,
    );
    String? block(Duration at) => YomiResumePolicy.persistBlocker(
      mediaOpenStarted: true,
      live: false,
      natureResolved: true,
      targetCompleted: true,
      pendingTarget: target,
      unmetTarget: target,
      position: at,
    );

    test('is tried again on the next server', () {
      expect(carry(Duration.zero), target);
      expect(carry(const Duration(seconds: 20)), target);
      expect(carry(const Duration(minutes: 3)), const Duration(minutes: 3));
    });

    test('a stream that failed at 0 goes on from where it was playing', () {
      Duration? after(Duration last) => YomiResumePolicy.carryOver(
        pendingTarget: const Duration(seconds: 46),
        targetCompleted: true,
        enginePosition: Duration.zero,
        uiPosition: Duration.zero,
        lastPlayed: last,
      );
      expect(after(const Duration(seconds: 90)), const Duration(seconds: 90));
      expect(after(Duration.zero), isNull);
    });

    test('is not overwritten by the first seconds from 0:00', () {
      expect(block(const Duration(seconds: 20)), 'resume-failed');
      expect(block(const Duration(minutes: 3)), isNull);
    });
  });
}
