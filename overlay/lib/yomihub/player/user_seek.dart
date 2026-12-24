import 'package:media_kit/media_kit.dart';

/// 0.7.4: tells a seek of the viewer from a stream that jumps by itself.
///
/// The player keeps the old place when a video falls back to its first minute.
/// Every control that seeks for the viewer uses [userSeek], so that a drag to
/// the start is not taken for such a fall.
class YhUserSeek {
  static final _listeners = Expando<void Function(Duration)>();

  static void listen(Player player, void Function(Duration to) onSeek) =>
      _listeners[player] = onSeek;
}

extension YhUserSeekPlayer on Player {
  Future<void> userSeek(Duration to) {
    YhUserSeek._listeners[this]?.call(to);
    return seek(to);
  }
}
