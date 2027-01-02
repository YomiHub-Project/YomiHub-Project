import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mangayomi/l10n/generated/app_localizations.dart';
import 'package:mangayomi/modules/manga/reader/mixins/reader_gestures.dart';
import 'package:mangayomi/modules/reader_common/key_bindings.dart';
import 'package:mangayomi/yomihub/ui/keyboard_shortcuts_dialog.dart';

KeyDownEvent _keyDown(LogicalKeyboardKey key) => KeyDownEvent(
  physicalKey: PhysicalKeyboardKey.keyA,
  logicalKey: key,
  timeStamp: Duration.zero,
);

Widget _wrap(Widget child, {Locale locale = const Locale('vi')}) {
  return MaterialApp(
    locale: locale,
    supportedLocales: AppLocalizations.supportedLocales,
    localizationsDelegates: AppLocalizations.localizationsDelegates,
    home: Scaffold(body: child),
  );
}

void main() {
  test('KeyCombo encode/decode round-trip and malformed input handling', () {
    const combo = KeyCombo(
      LogicalKeyboardKey.keyB,
      control: true,
      shift: true,
    );
    expect(KeyCombo.decode(combo.encode()), combo);
    expect(combo.label, 'Ctrl+Shift+B');
    expect(KeyCombo.decode(''), isNull);
    expect(KeyCombo.decode('c+notanumber'), isNull);
  });

  test('resolveReaderKeyBindings keeps defaults and skips bad entries', () {
    final custom = resolveReaderKeyBindings([
      'fullScreen=${const KeyCombo(LogicalKeyboardKey.keyF).encode()}',
      'invalid-entry',
      'unknownAction=97',
      'nextChapter=bad',
    ]);
    expect(
      custom[ReaderShortcut.fullScreen],
      const [KeyCombo(LogicalKeyboardKey.keyF)],
    );
    expect(
      custom[ReaderShortcut.nextChapter],
      defaultReaderKeyBindings[ReaderShortcut.nextChapter],
    );
    expect(encodeReaderKeyBindings(defaultReaderKeyBindings), isEmpty);
    expect(encodeReaderKeyBindings(custom), hasLength(1));
  });

  test('findReaderShortcutConflict detects duplicate key bindings', () {
    expect(
      findReaderShortcutConflict(
        defaultReaderKeyBindings,
        ReaderShortcut.fullScreen,
        const KeyCombo(LogicalKeyboardKey.keyN),
      ),
      ReaderShortcut.nextChapter,
    );
    expect(
      findReaderShortcutConflict(
        defaultReaderKeyBindings,
        ReaderShortcut.fullScreen,
        const KeyCombo(LogicalKeyboardKey.f11),
      ),
      isNull,
    );
  });

  test('ReaderKeyboardHandler respects custom bindings and RTL arrow swap', () {
    var full = 0;
    var next = 0;
    var prev = 0;
    final bindings = {
      ...defaultReaderKeyBindings,
      ReaderShortcut.fullScreen: const [KeyCombo(LogicalKeyboardKey.keyF)],
    };
    final handler = ReaderKeyboardHandler(
      bindings: bindings,
      onFullScreen: () => full++,
      onNextPage: () => next++,
      onPreviousPage: () => prev++,
    );

    expect(handler.handleKeyEvent(_keyDown(LogicalKeyboardKey.keyF)), isTrue);
    expect(handler.handleKeyEvent(_keyDown(LogicalKeyboardKey.f11)), isFalse);
    expect(full, 1);

    expect(
      handler.handleKeyEvent(
        _keyDown(LogicalKeyboardKey.arrowLeft),
        isReverseHorizontal: true,
      ),
      isTrue,
    );
    expect(next, 1);
    expect(prev, 0);
  });

  testWidgets('KeyboardShortcutsDialog shows custom key, conflict, and reset', (
    tester,
  ) async {
    ReaderKeyBindings latest = {
      ...defaultReaderKeyBindings,
      ReaderShortcut.fullScreen: const [KeyCombo(LogicalKeyboardKey.keyF)],
    };
    await tester.pumpWidget(
      _wrap(
        KeyboardShortcutsDialog(
          initialScope: KeyboardShortcutScope.mangaReader,
          extraKeysEnabled: false,
          bindings: latest,
          editable: true,
          onBindingsChanged: (b) => latest = b,
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('F'), findsOneWidget);
    expect(find.text('F11'), findsNothing);

    // Tap fullscreen row, press duplicate key N -> shows conflict error.
    await tester.tap(find.text('F'));
    await tester.pumpAndSettle();
    expect(find.text('Nhấn phím mới…'), findsOneWidget);

    await tester.sendKeyDownEvent(LogicalKeyboardKey.keyN);
    await tester.sendKeyUpEvent(LogicalKeyboardKey.keyN);
    await tester.pumpAndSettle();
    expect(find.textContaining('Phím này đang dùng cho'), findsOneWidget);

    // Reset all restores default F11.
    await tester.tap(find.text('Đặt lại').last);
    await tester.pumpAndSettle();
    expect(find.text('F11'), findsOneWidget);
    expect(areAllDefaultReaderBindings(latest), isTrue);
    expect(tester.takeException(), isNull);
  });
}
