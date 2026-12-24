import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

/// Turns one press of the remote's Back into one step back.
///
/// Leaving the page on key-down moved the focus to the page below, which did
/// not handle the key-up: Android then ran its own Back on that page as well,
/// and from the Library that closes the app. The page now keeps both halves of
/// the press and leaves on key-up.
class TvBackKey {
  bool _down = false;

  static bool isBack(LogicalKeyboardKey k) =>
      k == LogicalKeyboardKey.goBack ||
      k == LogicalKeyboardKey.escape ||
      k == LogicalKeyboardKey.browserBack ||
      k == LogicalKeyboardKey.gameButtonB;

  KeyEventResult handle(KeyEvent event, VoidCallback leave) {
    if (!isBack(event.logicalKey)) return KeyEventResult.ignored;
    if (event is KeyUpEvent) {
      // The press began on another page (the player, a dialog): not ours.
      if (!_down) return KeyEventResult.ignored;
      _down = false;
      leave();
    } else if (event is KeyDownEvent) {
      _down = true;
    } else if (!_down) {
      return KeyEventResult.ignored;
    }
    return KeyEventResult.handled;
  }
}
