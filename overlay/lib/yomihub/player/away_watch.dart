import 'dart:async';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';

/// Notices when the app leaves the screen while a film is being fetched.
///
/// Android and iOS do not start a film inside a page that is not on screen, and
/// what a source finds meanwhile may be incomplete (Note 9, 02/01/2027: a
/// download started just before leaving failed, the same one started again
/// with the app open worked). Such a download is done over, once, when the
/// user is back.
class AwayWatch {
  AwayWatch({bool? enabled})
    : enabled = enabled ?? (Platform.isAndroid || Platform.isIOS) {
    if (!this.enabled) return;
    _note(WidgetsBinding.instance.lifecycleState);
    _listener = AppLifecycleListener(onStateChange: _note);
  }

  final bool enabled;
  AppLifecycleListener? _listener;
  bool _left = false;
  bool _gone = false;
  bool _asked = false;

  /// The app is not on screen now.
  bool get isAway => _gone;

  /// Another try is still to be had, should this one fail.
  bool get canAskAgain => enabled && _left && !_asked;

  void _note(AppLifecycleState? state) {
    _gone =
        state == AppLifecycleState.hidden || state == AppLifecycleState.paused;
    if (_gone) _left = true;
  }

  @visibleForTesting
  void noteForTest(AppLifecycleState state) => _note(state);

  /// True once, when the app was away during the try that just failed.
  bool askAgain() {
    if (!canAskAgain) return false;
    _asked = true;
    return true;
  }

  /// Waits for the user to come back. False when [cancelled] meanwhile.
  Future<bool> untilBack(
    bool Function() cancelled, {
    Duration step = const Duration(seconds: 1),
  }) async {
    while (true) {
      if (cancelled()) return false;
      if (!_gone) return true;
      await Future<void>.delayed(step);
    }
  }

  void dispose() => _listener?.dispose();
}
