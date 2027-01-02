import 'dart:async';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mangayomi/yomihub/player/away_watch.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('never away: a failure stays a failure', () {
    final w = AwayWatch(enabled: true);
    w.noteForTest(AppLifecycleState.inactive);
    expect(w.isAway, isFalse);
    expect(w.askAgain(), isFalse);
    w.dispose();
  });

  test('away during the try: done over once, not for ever', () {
    final w = AwayWatch(enabled: true);
    w.noteForTest(AppLifecycleState.paused);
    expect(w.isAway, isTrue);
    w.noteForTest(AppLifecycleState.resumed);
    expect(w.canAskAgain, isTrue);
    expect(w.askAgain(), isTrue);
    w.noteForTest(AppLifecycleState.paused);
    expect(w.askAgain(), isFalse);
    w.dispose();
  });

  test('hears about it from the system', () {
    final w = AwayWatch(enabled: true);
    final b = TestWidgetsFlutterBinding.instance;
    b.handleAppLifecycleStateChanged(AppLifecycleState.inactive);
    b.handleAppLifecycleStateChanged(AppLifecycleState.hidden);
    expect(w.isAway, isTrue);
    b.handleAppLifecycleStateChanged(AppLifecycleState.inactive);
    b.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
    expect(w.isAway, isFalse);
    expect(w.canAskAgain, isTrue);
    w.dispose();
  });

  test('not for comics, novels and computers', () {
    final w = AwayWatch(enabled: false);
    w.noteForTest(AppLifecycleState.paused);
    expect(w.askAgain(), isFalse);
    w.dispose();
  });

  test('waits for the user, or for the download to be called off', () async {
    const step = Duration(milliseconds: 5);
    final w = AwayWatch(enabled: true)..noteForTest(AppLifecycleState.paused);
    var back = false;
    final wait = w.untilBack(() => false, step: step)
      ..then((_) => back = true);
    await Future<void>.delayed(const Duration(milliseconds: 40));
    expect(back, isFalse);
    w.noteForTest(AppLifecycleState.resumed);
    expect(await wait, isTrue);
    w.noteForTest(AppLifecycleState.paused);
    expect(await w.untilBack(() => true, step: step), isFalse);
    w.dispose();
  });
}
