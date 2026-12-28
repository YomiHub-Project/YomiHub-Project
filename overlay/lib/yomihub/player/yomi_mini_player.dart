import 'package:mangayomi/yomihub/i18n/yomi_tr.dart';
import 'dart:async';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:media_kit/media_kit.dart';
import 'package:media_kit_video/media_kit_video.dart';
import 'package:mangayomi/router/router.dart' show navigatorKey;
import 'package:mangayomi/modules/anime/anime_player_view.dart';

/// YomiHub 0.1.5: floating mini player ("cửa sổ nổi") – Picture-in-Picture
/// for Android 7.x (the system PiP API only exists from Android 8.0, see the
/// Android 6.0/7.0 notes and the floating-window approach in the jianshu /
/// aliyun articles) and an optional in-app PiP on every platform.
///
/// The player screen hands its running [Player] over instead of disposing
/// it, then closes; the mini window keeps playing on top of the whole app
/// (library, browse, detail pages stay usable), can be dragged to any
/// corner, paused, expanded back to full screen or closed.
class YomiMiniPlayer {
  YomiMiniPlayer._();

  /// The floating window lives in its own layer above the router (see
  /// [YomiMiniPlayerLayer] in main.dart), so route changes never cover it.
  static final current = ValueNotifier<(VideoController, String)?>(null);
  static Player? _player;
  static int? _episodeId;
  static final List<String> _tempFiles = <String>[];

  static bool get active => current.value != null;

  /// Non-zero while a full-screen feed (such as Shorts) is mounted, so the
  /// floating mini window hides instead of covering its action buttons.
  static final suppressed = ValueNotifier<bool>(false);
  static int _suppressionCount = 0;
  static bool _pausedBySuppression = false;

  static bool get isSuppressed => suppressed.value;

  /// True when the mini player has an active video and is not suppressed.
  static bool get isVisible => active && !isSuppressed;

  /// Hides the floating mini window while a full-screen feed is open.
  /// Ref-counted so overlapping screens stay suppressed until all dispose.
  static void acquireSuppression() {
    _suppressionCount++;
    if (_suppressionCount == 1) {
      suppressed.value = true;
      final p = _player;
      if (p != null && p.state.playing) {
        _pausedBySuppression = true;
        unawaited(p.pause());
      }
    }
  }

  /// Matches [acquireSuppression] when the full-screen feed closes.
  static void releaseSuppression() {
    if (_suppressionCount <= 0) return;
    _suppressionCount--;
    if (_suppressionCount == 0) {
      suppressed.value = false;
      final p = _player;
      if (_pausedBySuppression) {
        _pausedBySuppression = false;
        if (p != null) unawaited(p.play());
      }
    }
  }

  @visibleForTesting
  static void resetSuppressionForTest() {
    _suppressionCount = 0;
    _pausedBySuppression = false;
    suppressed.value = false;
  }

  /// Position to resume at when the full player reopens [episodeId].
  static (int, Duration)? _resume;

  static Duration? takeResume(int? episodeId) {
    final r = _resume;
    if (r == null || r.$1 != episodeId) return null;
    _resume = null;
    return r.$2;
  }

  /// Takes ownership of [player]; the caller must not dispose it.
  static void show({
    required Player player,
    required VideoController controller,
    required int episodeId,
    required String title,
    List<String> tempFiles = const [],
  }) {
    final old = _player;
    final oldFiles = old != null && old != player
        ? List<String>.of(_tempFiles)
        : const <String>[];
    if (old != null && old != player) {
      _tempFiles.clear();
      unawaited(_dispose(old, oldFiles));
    }
    _tempFiles.addAll(tempFiles);
    _player = player;
    _episodeId = episodeId;
    if (isSuppressed) {
      _pausedBySuppression = player.state.playing;
      if (_pausedBySuppression) unawaited(player.pause());
    } else {
      _pausedBySuppression = false;
    }
    current.value = (controller, title);
  }

  @visibleForTesting
  static void trackTempFilesForTest(List<String> files) {
    _tempFiles.addAll(files);
  }

  static Future<void> expand() async {
    final p = _player, id = _episodeId;
    if (p == null || id == null) return close();
    _resume = (id, p.state.position);
    // Don't wait for the native player teardown (it can take a while or
    // never complete on some devices); give it a moment, then reopen.
    unawaited(close());
    await Future<void>.delayed(const Duration(milliseconds: 350));
    final ctx = navigatorKey.currentContext;
    debugPrint('[YomiMiniPlayer] expand episode $id at ${_resume?.$2} ctx=${ctx != null}');
    if (ctx == null || !ctx.mounted) return;
    try {
      unawaited(GoRouter.of(ctx).push('/animePlayerView', extra: id));
    } catch (e) {
      debugPrint('[YomiMiniPlayer] router push failed ($e), using Navigator');
      unawaited(
        navigatorKey.currentState!.push(
          MaterialPageRoute(builder: (_) => AnimePlayerView(episodeId: id)),
        ),
      );
    }
  }

  static Future<void> close() async {
    current.value = null;
    final p = _player;
    final files = List<String>.of(_tempFiles);
    _player = null;
    _episodeId = null;
    _pausedBySuppression = false;
    _tempFiles.clear();
    if (p != null) {
      await _dispose(p, files);
    } else {
      _deleteTempFiles(files);
    }
  }

  static Future<void> _dispose(Player p, [List<String> tempFiles = const []]) async {
    try {
      await p.pause();
    } catch (_) {}
    await Future<void>.delayed(const Duration(milliseconds: 150));
    try {
      await p.dispose();
    } catch (_) {}
    _deleteTempFiles(tempFiles);
  }

  static void _deleteTempFiles(List<String> files) {
    for (final path in files) {
      try {
        final f = File(path);
        if (f.existsSync()) f.deleteSync();
      } catch (_) {}
    }
  }

  static Player? get player => _player;
}

/// Put above the app content (MaterialApp.builder): draws the mini window.
class YomiMiniPlayerLayer extends StatelessWidget {
  final Widget child;
  const YomiMiniPlayerLayer({super.key, required this.child});

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: Listenable.merge([
        YomiMiniPlayer.current,
        YomiMiniPlayer.suppressed,
      ]),
      child: child,
      builder: (context, appChild) {
        final v = YomiMiniPlayer.current.value;
        if (v == null) return appChild!;
        final hidden = YomiMiniPlayer.suppressed.value;
        return Stack(
          fit: StackFit.expand,
          children: [
            appChild!,
            if (!hidden)
              _MiniWindow(key: ValueKey(v.$1), controller: v.$1, title: v.$2),
          ],
        );
      },
    );
  }
}

class _MiniWindow extends StatefulWidget {
  final VideoController controller;
  final String title;
  const _MiniWindow({super.key, required this.controller, required this.title});

  @override
  State<_MiniWindow> createState() => _MiniWindowState();
}

class _MiniWindowState extends State<_MiniWindow> {
  Offset? _pos;
  bool _controls = true;
  Timer? _hide;
  double _w = 256;

  @override
  void initState() {
    super.initState();
    _autoHide();
  }

  void _autoHide() {
    _hide?.cancel();
    _hide = Timer(const Duration(seconds: 3), () {
      if (mounted) setState(() => _controls = false);
    });
  }

  @override
  void dispose() {
    _hide?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.sizeOf(context);
    final pad = MediaQuery.paddingOf(context);
    final kb = MediaQuery.viewInsetsOf(context).bottom;
    final safeW = (size.width - pad.left - pad.right).clamp(0.0, double.infinity);
    final effW = safeW > 0 ? _w.clamp(safeW < 160 ? safeW : 160.0, safeW) : _w;
    final h = effW * 9 / 16;
    final minX = pad.left;
    final maxX = (size.width - pad.right - effW).clamp(minX, double.infinity);
    final maxY = (size.height - pad.bottom - kb - h).clamp(pad.top, double.infinity);
    final pos = _pos ??
        Offset(
          (size.width - pad.right - effW - 12).clamp(minX, maxX),
          (size.height - h - pad.bottom - kb - 96).clamp(pad.top, maxY),
        );
    final player = YomiMiniPlayer.player;
    return Positioned(
      left: pos.dx.clamp(minX, maxX),
      top: pos.dy.clamp(pad.top, maxY),
      width: effW,
      height: h,
      child: GestureDetector(
        onTap: () {
          setState(() => _controls = !_controls);
          if (_controls) _autoHide();
        },
        onDoubleTap: YomiMiniPlayer.expand,
        // 0.7.4: from the latest place, not the last built one: a mouse sends
        // several moves per frame and all but one were lost.
        onPanUpdate: (d) => setState(() {
          final next = (_pos ?? pos) + d.delta;
          _pos = Offset(
            next.dx.clamp(minX, maxX),
            next.dy.clamp(pad.top, maxY),
          );
        }),
        onPanEnd: (_) {
          // snap to the nearest side
          final p = _pos ?? pos;
          setState(() => _pos = Offset(
                (p.dx + effW / 2 < size.width / 2
                        ? minX + 12
                        : size.width - pad.right - effW - 12)
                    .clamp(minX, maxX),
                p.dy.clamp(pad.top, maxY),
              ));
        },
        child: Material(
          elevation: 12,
          color: Colors.black,
          borderRadius: BorderRadius.circular(14),
          clipBehavior: Clip.antiAlias,
          child: Stack(
            fit: StackFit.expand,
            children: [
              Video(controller: widget.controller, controls: NoVideoControls),
              if (_controls && player != null)
                ColoredBox(
                  color: Colors.black45,
                  child: Stack(
                    children: [
                      Positioned(
                        left: 8,
                        right: 72,
                        top: 6,
                        child: Text(
                          widget.title,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(color: Colors.white, fontSize: 12),
                        ),
                      ),
                      Positioned(
                        right: 0,
                        top: 0,
                        child: Row(
                          children: [
                            _btn(Icons.open_in_full, tr('Mở lớn'), YomiMiniPlayer.expand),
                            _btn(Icons.close, tr('Đóng'), YomiMiniPlayer.close),
                          ],
                        ),
                      ),
                      Center(
                        child: StreamBuilder<bool>(
                          stream: player.stream.playing,
                          initialData: player.state.playing,
                          builder: (_, s) => _btn(
                            s.data == true ? Icons.pause : Icons.play_arrow,
                            s.data == true ? tr('Tạm dừng') : tr('Phát'),
                            () {
                              player.playOrPause();
                              _autoHide();
                            },
                            size: 40,
                          ),
                        ),
                      ),
                      Positioned(
                        left: 4,
                        bottom: 0,
                        child: Row(
                          children: [
                            _btn(Icons.replay_10, tr('Lùi 10 giây'), () {
                              player.seek(player.state.position - const Duration(seconds: 10));
                            }),
                            _btn(Icons.forward_10, tr('Tới 10 giây'), () {
                              player.seek(player.state.position + const Duration(seconds: 10));
                            }),
                          ],
                        ),
                      ),
                      Positioned(
                        right: 4,
                        bottom: 0,
                        child: _btn(
                          _w < 300 ? Icons.zoom_out_map : Icons.zoom_in_map,
                          tr('Đổi cỡ'),
                          () => setState(() => _w = _w < 300 ? 340 : 256),
                        ),
                      ),
                    ],
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _btn(IconData i, String tip, VoidCallback onTap, {double size = 22}) =>
      // No tooltip: this layer sits above the Navigator's Overlay.
      Semantics(
        label: tip,
        button: true,
        child: IconButton(
          iconSize: size,
          color: Colors.white,
          icon: Icon(i),
          onPressed: onTap,
        ),
      );
}
