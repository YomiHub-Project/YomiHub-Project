import 'package:flutter/foundation.dart';

/// 0.7.4: notices a picture that stands still although the player says it is
/// playing. After a long seek mpv reports "not waiting for the cache" while it
/// is still fetching, so media_kit showed neither a spinner nor a pause for up
/// to 25 seconds (RoPhim on Windows, 24/12).
class YhStallWatch {
  static const showAfter = Duration(milliseconds: 1500);
  static const logAfter = Duration(seconds: 5);

  /// True while the picture stands still.
  final ValueNotifier<bool> stalled = ValueNotifier(false);

  Duration? _position;
  DateTime? _since;

  /// Feeds the state read at [now]. Returns how long the picture stood still
  /// when it has just moved again after more than [logAfter].
  Duration? update({
    required Duration position,
    required bool playing,
    required DateTime now,
  }) {
    if (!playing) {
      _since = null;
      _position = null;
      stalled.value = false;
      return null;
    }
    final since = _since;
    if (since == null || position != _position) {
      final jumped =
          _position != null &&
          (position - _position!).abs() > const Duration(seconds: 3);
      final stood = since == null ? Duration.zero : now.difference(since);
      _position = position;
      // A seek moves the position at once, the picture only follows later.
      if (jumped && stalled.value) return null;
      _since = now;
      stalled.value = false;
      return stood >= logAfter ? stood : null;
    }
    stalled.value = now.difference(since) >= showAfter;
    return null;
  }

  void dispose() => stalled.dispose();
}
