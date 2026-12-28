import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mangayomi/l10n/generated/app_localizations.dart';
import 'package:mangayomi/models/manga.dart';
import 'package:mangayomi/modules/main_view/providers/tv_mode_provider.dart';
import 'package:mangayomi/modules/more/settings/reader/providers/reader_state_provider.dart';
import 'package:mangayomi/modules/widgets/base_library_tab_screen.dart';
import 'package:mangayomi/modules/widgets/tv_pill.dart';
import 'package:mangayomi/utils/platform_utils.dart';
import 'package:mangayomi/yomihub/player/yomi_mini_player.dart';

class _FakeHideItemsState extends HideItemsState {
  @override
  List<String> build() => const [];
}

class _FakeAnimeOnlyTvMode extends AnimeOnlyTvMode {
  @override
  bool build() => true;
}

class _TestHistoryScreen extends ConsumerStatefulWidget {
  final FocusNode deleteNode;
  final VoidCallback onDeletePressed;

  const _TestHistoryScreen({
    required this.deleteNode,
    required this.onDeletePressed,
  });

  @override
  ConsumerState<_TestHistoryScreen> createState() => _TestHistoryScreenState();
}

class _TestHistoryScreenState
    extends BaseLibraryTabScreenState<_TestHistoryScreen> {
  @override
  String get title => 'History';

  @override
  Widget buildTab(ItemType type) => const Center(child: Text('history-items'));

  @override
  List<Widget> buildExtraActions(BuildContext context) => [
    IconButton(
      focusNode: widget.deleteNode,
      icon: const Icon(Icons.delete_sweep_outlined),
      onPressed: widget.onDeletePressed,
    ),
  ];
}

KeyDownEvent _down(LogicalKeyboardKey key) => KeyDownEvent(
  physicalKey: PhysicalKeyboardKey.enter,
  logicalKey: key,
  timeStamp: Duration.zero,
);

KeyRepeatEvent _repeat(LogicalKeyboardKey key) => KeyRepeatEvent(
  physicalKey: PhysicalKeyboardKey.enter,
  logicalKey: key,
  timeStamp: const Duration(milliseconds: 500),
);

KeyUpEvent _up(LogicalKeyboardKey key) => KeyUpEvent(
  physicalKey: PhysicalKeyboardKey.enter,
  logicalKey: key,
  timeStamp: const Duration(milliseconds: 600),
);

void main() {
  tearDown(() {
    debugIsTvOverride = null;
    YomiMiniPlayer.resetSuppressionForTest();
  });

  group('0.7.5 B1 – YomiMiniPlayer suppression while Shorts is active', () {
    test('ref-counts suppression and safely ignores extra releases', () {
      YomiMiniPlayer.resetSuppressionForTest();
      expect(YomiMiniPlayer.isSuppressed, isFalse);
      expect(YomiMiniPlayer.suppressed.value, isFalse);
      expect(YomiMiniPlayer.isVisible, isFalse);

      YomiMiniPlayer.acquireSuppression();
      expect(YomiMiniPlayer.isSuppressed, isTrue);
      expect(YomiMiniPlayer.suppressed.value, isTrue);
      expect(YomiMiniPlayer.isVisible, isFalse);

      // Stacked screen (e.g. pushReplacement overlap) keeps it hidden.
      YomiMiniPlayer.acquireSuppression();
      expect(YomiMiniPlayer.isSuppressed, isTrue);

      YomiMiniPlayer.releaseSuppression();
      expect(YomiMiniPlayer.isSuppressed, isTrue);

      YomiMiniPlayer.releaseSuppression();
      expect(YomiMiniPlayer.isSuppressed, isFalse);
      expect(YomiMiniPlayer.suppressed.value, isFalse);

      // Guard against unbalanced release.
      YomiMiniPlayer.releaseSuppression();
      expect(YomiMiniPlayer.isSuppressed, isFalse);
    });
  });

  group('0.7.5 B2 – closing History search keeps focus off Clear all', () {
    Future<FocusNode> pumpHistory(
      WidgetTester tester, {
      required VoidCallback onDeletePressed,
    }) async {
      debugIsTvOverride = true;
      final deleteNode = FocusNode(debugLabel: 'deleteAll');
      addTearDown(deleteNode.dispose);
      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            hideItemsStateProvider.overrideWith(_FakeHideItemsState.new),
            animeOnlyTvModeProvider.overrideWith(_FakeAnimeOnlyTvMode.new),
          ],
          child: MaterialApp(
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            home: _TestHistoryScreen(
              deleteNode: deleteNode,
              onDeletePressed: onDeletePressed,
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      return deleteNode;
    }

    testWidgets('closing search via back arrow focuses search icon, not delete',
        (tester) async {
      var deletes = 0;
      final deleteNode = await pumpHistory(
        tester,
        onDeletePressed: () => deletes++,
      );

      await tester.tap(find.byIcon(Icons.search));
      await tester.pumpAndSettle();
      expect(find.byType(TextFormField), findsOneWidget);

      await tester.tap(find.byIcon(Icons.arrow_back));
      await tester.pumpAndSettle();

      expect(find.byType(TextFormField), findsNothing);
      expect(deleteNode.hasFocus, isFalse);
      expect(FocusManager.instance.primaryFocus?.debugLabel, 'tabSearchButton');
      expect(deletes, 0);
    });

    testWidgets('closing search via Back route focuses search icon, not delete',
        (tester) async {
      var deletes = 0;
      final deleteNode = await pumpHistory(
        tester,
        onDeletePressed: () => deletes++,
      );

      await tester.tap(find.byIcon(Icons.search));
      await tester.pumpAndSettle();
      await tester.enterText(find.byType(TextFormField), 'one piece');
      await tester.pump();

      await tester.binding.handlePopRoute();
      await tester.pumpAndSettle();

      expect(find.byType(TextFormField), findsNothing);
      expect(deleteNode.hasFocus, isFalse);
      expect(FocusManager.instance.primaryFocus?.debugLabel, 'tabSearchButton');
      expect(deletes, 0);
    });
  });

  group('0.7.5 B3 – TvSelectKey tap vs held-OK quick add', () {
    test('quick OK press triggers onTap only', () {
      final key = TvSelectKey();
      var taps = 0;
      var holds = 0;

      expect(
        key.handle(
          _down(LogicalKeyboardKey.select),
          onTap: () => taps++,
          onLongPress: () => holds++,
        ),
        KeyEventResult.handled,
      );
      expect(taps, 0);
      expect(holds, 0);

      expect(
        key.handle(
          _up(LogicalKeyboardKey.select),
          onTap: () => taps++,
          onLongPress: () => holds++,
        ),
        KeyEventResult.handled,
      );
      expect(taps, 1);
      expect(holds, 0);
    });

    test('held OK (KeyRepeatEvent) triggers onLongPress only', () {
      final key = TvSelectKey();
      var taps = 0;
      var holds = 0;

      for (final selectKey in [
        LogicalKeyboardKey.select,
        LogicalKeyboardKey.enter,
        LogicalKeyboardKey.numpadEnter,
        LogicalKeyboardKey.gameButtonA,
        LogicalKeyboardKey.space,
      ]) {
        final before = holds;
        key.handle(
          _down(selectKey),
          onTap: () => taps++,
          onLongPress: () => holds++,
        );
        key.handle(
          _repeat(selectKey),
          onTap: () => taps++,
          onLongPress: () => holds++,
        );
        expect(taps, 0);
        expect(holds, before); // chưa nhả phím thì chưa gọi
        key.handle(
          _up(selectKey),
          onTap: () => taps++,
          onLongPress: () => holds++,
        );
      }
      expect(taps, 0);
      expect(holds, 5);
    });

    test('held OK falls back to onTap when onLongPress is null', () {
      final key = TvSelectKey();
      var taps = 0;

      key.handle(_down(LogicalKeyboardKey.enter), onTap: () => taps++);
      key.handle(_repeat(LogicalKeyboardKey.enter), onTap: () => taps++);
      key.handle(_up(LogicalKeyboardKey.enter), onTap: () => taps++);
      expect(taps, 1);
    });

    test('stray KeyUpEvent without KeyDownEvent is ignored', () {
      final key = TvSelectKey();
      var taps = 0;
      var holds = 0;

      expect(
        key.handle(
          _up(LogicalKeyboardKey.select),
          onTap: () => taps++,
          onLongPress: () => holds++,
        ),
        KeyEventResult.ignored,
      );
      expect(taps, 0);
      expect(holds, 0);
    });

    test('reset cancels an in-progress hold when focus leaves', () {
      final key = TvSelectKey();
      var taps = 0;
      var holds = 0;

      key.handle(
        _down(LogicalKeyboardKey.select),
        onTap: () => taps++,
        onLongPress: () => holds++,
      );
      key.handle(
        _repeat(LogicalKeyboardKey.select),
        onTap: () => taps++,
        onLongPress: () => holds++,
      );
      key.reset();

      expect(
        key.handle(
          _up(LogicalKeyboardKey.select),
          onTap: () => taps++,
          onLongPress: () => holds++,
        ),
        KeyEventResult.ignored,
      );
      expect(taps, 0);
      expect(holds, 0);
    });

    test('ignores non-select keys', () {
      final key = TvSelectKey();
      var taps = 0;
      expect(
        key.handle(_down(LogicalKeyboardKey.arrowRight), onTap: () => taps++),
        KeyEventResult.ignored,
      );
      expect(taps, 0);
    });
  });
}
