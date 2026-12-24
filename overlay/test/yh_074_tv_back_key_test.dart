import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mangayomi/modules/widgets/tv_back_key.dart';

/// Android runs its own Back for a key-up that the app did not handle.
Future<void> _press(WidgetTester tester, {bool hold = false}) async {
  // The simulator has no physical key for goBack; TvBackKey treats both alike.
  const key = LogicalKeyboardKey.escape;
  await tester.sendKeyDownEvent(key, platform: 'android');
  if (hold) await tester.sendKeyRepeatEvent(key, platform: 'android');
  await tester.pumpAndSettle();
  if (!await tester.sendKeyUpEvent(key, platform: 'android')) {
    await tester.binding.handlePopRoute();
  }
  await tester.pumpAndSettle();
}

void main() {
  late int exits;
  late GlobalKey<NavigatorState> nav;

  Widget page(String name) {
    final back = TvBackKey();
    return Builder(
      builder: (context) => Focus(
        autofocus: true,
        onKeyEvent: (_, e) => back.handle(e, () => Navigator.maybePop(context)),
        child: Text(name),
      ),
    );
  }

  Future<void> start(WidgetTester tester) async {
    exits = 0;
    nav = GlobalKey<NavigatorState>();
    tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
      SystemChannels.platform,
      (call) async {
        if (call.method == 'SystemNavigator.pop') exits++;
        return null;
      },
    );
    await tester.pumpWidget(
      MaterialApp(
        navigatorKey: nav,
        home: const Focus(autofocus: true, child: Text('library')),
      ),
    );
    nav.currentState!.push(MaterialPageRoute(builder: (_) => page('detail')));
    await tester.pumpAndSettle();
    expect(find.text('detail'), findsOneWidget);
  }

  for (final hold in [false, true]) {
    testWidgets('one Back press leaves one page (held: $hold)', (tester) async {
      await start(tester);
      await _press(tester, hold: hold);
      expect(find.text('library'), findsOneWidget);
      expect(exits, 0);
    });
  }

  testWidgets('a press that began elsewhere is left to the system', (
    tester,
  ) async {
    final back = TvBackKey();
    var left = 0;
    const up = KeyUpEvent(
      physicalKey: PhysicalKeyboardKey.escape,
      logicalKey: LogicalKeyboardKey.goBack,
      timeStamp: Duration.zero,
    );
    expect(back.handle(up, () => left++), KeyEventResult.ignored);
    expect(left, 0);
  });
}
