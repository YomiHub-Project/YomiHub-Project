import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:mangayomi/modules/reader_common/key_bindings.dart';
import 'package:mangayomi/yomihub/integrations/yomikiru_reader_enhancer.dart';

/// Handler for keyboard shortcuts in the reader.
class ReaderKeyboardHandler {
  final VoidCallback? onEscape;
  final VoidCallback? onFullScreen;
  final VoidCallback? onPreviousPage;
  final VoidCallback? onNextPage;
  final VoidCallback? onNextChapter;
  final VoidCallback? onPreviousChapter;

  /// YomiHub 0.5.7 (Yomikiru): phím bổ sung A/D/Space/Home/End.
  final bool extraKeys;
  final VoidCallback? onFirstPage;
  final VoidCallback? onLastPage;
  final ReaderKeyBindings bindings;

  const ReaderKeyboardHandler({
    this.onEscape,
    this.onFullScreen,
    this.onPreviousPage,
    this.onNextPage,
    this.onNextChapter,
    this.onPreviousChapter,
    this.extraKeys = false,
    this.onFirstPage,
    this.onLastPage,
    this.bindings = defaultReaderKeyBindings,
  });

  /// Handles a key event and returns true if it was handled.
  bool handleKeyEvent(KeyEvent event, {bool isReverseHorizontal = false}) {
    if (event is! KeyDownEvent) return false;
    var key = event.logicalKey;
    if (isReverseHorizontal) {
      key = switch (key) {
        LogicalKeyboardKey.arrowLeft => LogicalKeyboardKey.arrowRight,
        LogicalKeyboardKey.arrowRight => LogicalKeyboardKey.arrowLeft,
        _ => key,
      };
    }
    // Match exact modifier combo first, then bare key so single keys
    // (including Shift (R)/Shift (L) for chapter changes) still work.
    final shortcut =
        readerShortcutFor(bindings, KeyCombo.pressed(key)) ??
        readerShortcutFor(bindings, KeyCombo(key));
    if (shortcut != null) {
      switch (shortcut) {
        case ReaderShortcut.fullScreen:
          onFullScreen?.call();
        case ReaderShortcut.leave:
          onEscape?.call();
        case ReaderShortcut.previousPage:
          onPreviousPage?.call();
        case ReaderShortcut.nextPage:
          onNextPage?.call();
        case ReaderShortcut.nextChapter:
          onNextChapter?.call();
        case ReaderShortcut.previousChapter:
          onPreviousChapter?.call();
      }
      return true;
    }
    if (!extraKeys) return false;
    final act = YomikiruReaderEnhancer.extraKeyAction(event.logicalKey);
    if (act == null) return false;
    final isAD = event.logicalKey == LogicalKeyboardKey.keyA ||
        event.logicalKey == LogicalKeyboardKey.keyD;
    var forward = act == 'next';
    if (isAD && isReverseHorizontal) forward = !forward;
    switch (act) {
      case 'first':
        onFirstPage?.call();
      case 'last':
        onLastPage?.call();
      default:
        (forward ? onNextPage : onPreviousPage)?.call();
    }
    return true;
  }

  /// Creates a KeyboardListener widget with this handler.
  Widget wrapWithKeyboardListener({
    required Widget child,
    bool isReverseHorizontal = false,
    FocusNode? focusNode,
  }) {
    return KeyboardListener(
      autofocus: true,
      focusNode: focusNode ?? FocusNode(),
      onKeyEvent: (event) =>
          handleKeyEvent(event, isReverseHorizontal: isReverseHorizontal),
      child: child,
    );
  }
}
