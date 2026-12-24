import 'package:flutter/services.dart';
import 'package:media_kit/media_kit.dart';

/// Property writes that never wait for mpv.
///
/// `NativePlayer.setProperty` calls libmpv synchronously, on the thread that
/// also runs the platform UI. When a video decoder hangs, mpv stops answering
/// and that call never returns, so Android closes the app ("not responding").
/// Commands go through mpv's asynchronous queue instead.
extension MpvAsync on NativePlayer {
  Future<void> setAsync(
    String property,
    String value, {
    bool waitForInitialization = true,
  }) => command([
    'set',
    property,
    value,
  ], waitForInitialization: waitForInitialization);
}

/// Whether this Android device is an emulator.
///
/// media_kit turns hardware decoding off there, but only when no decoder is
/// asked for, and YomiHub always asks. The emulator's H.264 decoder can hang.
class YhEmulator {
  YhEmulator._();
  static bool value = false;

  static Future<void> detect() async {
    try {
      value =
          await const MethodChannel(
            'com.alexmercerind/media_kit_video',
          ).invokeMethod<bool>('Utils.IsEmulator') ??
          false;
    } catch (_) {
      value = false;
    }
  }
}
