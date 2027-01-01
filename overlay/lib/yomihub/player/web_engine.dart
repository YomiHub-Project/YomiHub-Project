import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter/painting.dart';
import 'package:mangayomi/models/video.dart' as vid;
import 'package:mangayomi/modules/anime/widgets/player_settings_sections.dart'
    show ShadersSectionWidget;
import 'package:mangayomi/services/http/m_client.dart';
import 'package:mangayomi/utils/log/logger.dart';
import 'package:mangayomi/yomihub/player/web_subtitles.dart';
import 'package:media_kit/media_kit.dart';
import 'package:media_kit_video/media_kit_video.dart';

/// 0.7.6: the film of a web page as an engine of the app's own player.
///
/// It takes the film the way the Picture-in-Picture extensions do: not its
/// address, which many sites hide, but the `<video>` element itself. That
/// element fills the page, the page lies under the app's controls, and every
/// command of the player goes to the element. One player screen, one set of
/// buttons and settings for both kinds of servers.
///
/// The player screen speaks to `NativePlayer` in many places; what has no
/// meaning in a page is ignored here.
class YomiWebEngine extends PlatformPlayer implements NativePlayer {
  YomiWebEngine({required super.configuration}) {
    completer.complete();
    videoControllerCompleter.complete();
  }

  /// Set by the page while it is on screen.
  void Function(String command)? send;
  Future<Uint8List?> Function()? capture;
  Future<void> Function()? pictureInPicture;

  /// The server to show; the page follows it.
  final server = ValueNotifier<vid.Video?>(null);

  /// Raised to load the page again.
  final reloads = ValueNotifier<int>(0);

  /// The film runs.
  final film = ValueNotifier<bool>(false);

  /// Its picture can be shown. Until then the viewer sees the player's own
  /// spinner; opening the site stays in the background.
  final ready = ValueNotifier<bool>(false);

  /// The page takes long, failed, or waits for a person: offer to show it.
  final needsPage = ValueNotifier<bool>(false);

  /// The viewer wants to see the page itself.
  final pageAsked = ValueNotifier<bool>(false);

  final inPip = ValueNotifier<bool>(false);
  final shader = ValueNotifier<String>('');

  /// Lines of the statistics box, null while it is off.
  final stats = ValueNotifier<String?>(null);

  /// A film the app's own engine can play was found in the page.
  final found = ValueNotifier<vid.Video?>(null);

  /// A button made with Lua runs inside mpv only.
  VoidCallback? onUnsupported;

  bool get showsFilm => film.value && !pageAsked.value;

  /// A page has one sound; it can be turned off.
  static final _sound = [
    AudioTrack.auto(),
    AudioTrack.no(),
    const AudioTrack('web', 'Web', null),
  ];

  final _ended = Stopwatch(), _filmFor = Stopwatch();

  /// How long the same short clip has been running.
  final _clipFor = Stopwatch();
  double _clipTotal = 0;
  bool _closed = false, _resumes = false, _shortClip = false;

  /// The page itself is loading; `state.buffering` also covers [ready].
  bool waiting = false;
  double _speed = 1;
  double? _volume;
  bool _muted = false;
  BoxFit _fit = BoxFit.contain;
  DateTime? _soughtAt;
  Duration? _resumeTo;

  @override
  bool get disposed => _closed;

  /// [resumeAt]: the player is going to seek there, or the site goes there by
  /// itself; the picture waits for that.
  void openServer(vid.Video video, {Duration resumeAt = Duration.zero}) {
    if (_closed) return;
    _resumes = resumeAt > Duration.zero;
    waiting = false;
    final again = server.value?.url == video.url;
    film.value = false;
    ready.value = false;
    needsPage.value = false;
    pageAsked.value = false;
    _filmFor
      ..stop()
      ..reset();
    found.value = null;
    _cues = const [];
    _pageTracks = const [];
    _clipTotal = 0;
    _clipFor
      ..stop()
      ..reset();
    _ended
      ..stop()
      ..reset();
    _soughtAt = null;
    _resumeTo = _resumes ? resumeAt : null;
    _shortClip = false;
    state = state.copyWith(
      playing: false,
      completed: false,
      position: Duration.zero,
      duration: Duration.zero,
      buffering: true,
      subtitle: const [],
      tracks: Tracks(audio: _sound),
      track: Track(audio: _sound.last),
    );
    playingController.add(false);
    completedController.add(false);
    durationController.add(Duration.zero);
    bufferingController.add(true);
    subtitleController.add(const []);
    tracksController.add(state.tracks);
    trackController.add(state.track);
    if (again) {
      reloads.value++;
    } else {
      server.value = video;
    }
  }

  /// An advert in a page is short; the film is a minute or longer. A shorter
  /// clip is taken once it has outlasted any advert.
  static bool isFilm({
    required double total,
    required bool paused,
    required Duration waited,
  }) => !paused && (total >= 60 || waited > const Duration(seconds: 45));

  /// The page needs a moment to give the film the whole view and to go to the
  /// saved place. A film that keeps loading is shown after eight seconds.
  static bool canShow({required Duration running, required bool moving}) =>
      moving && running >= const Duration(milliseconds: 900) ||
      running >= const Duration(seconds: 8);

  /// What the page reports, about four times a second.
  void report({
    required double at,
    required double total,
    required bool paused,
    bool ended = false,
    bool waiting = false,
    double loaded = 0,
    bool sure = false,
  }) {
    if (_closed || total <= 0) return;
    this.waiting = waiting;
    if (total >= 60) _shortClip = false;
    if (!film.value) {
      final short = _shortFilm(total, paused: paused, ended: ended);
      if (!short &&
          !(sure && !paused) &&
          !isFilm(total: total, paused: paused, waited: _clipFor.elapsed)) {
        return;
      }
      final fallbackShort = !sure && total < 60;
      if (fallbackShort) _shortClip = true;
      needsPage.value = false;
      film.value = true;
      _filmFor.start();
      _sendAll();
      if (short || (fallbackShort && !_resumes)) {
        // It has run out of sight (or nearly ended while waiting): start over.
        unawaited(seek(Duration.zero));
        if (short) unawaited(play());
      }
    }
    final position = _span(at), duration = _span(total), buffer = _span(loaded);
    final resumeTo = _resumeTo;
    if (_resumes &&
        resumeTo != null &&
        position >= resumeTo - const Duration(seconds: 5) &&
        position <= resumeTo + const Duration(seconds: 60)) {
      _resumes = false;
      _resumeTo = null;
    }
    final sought = _soughtAt;
    // The page still tells the old place for a moment after a seek.
    final old =
        sought != null &&
        DateTime.now().difference(sought) < const Duration(milliseconds: 1500) &&
        (position - state.position).abs() > const Duration(seconds: 4);
    // An advert ends as well, but then the film takes its place at once: a
    // clip of up to five minutes counts when nothing else follows.
    final endedNow = ended && !old;
    if (!endedNow) {
      _ended
        ..stop()
        ..reset();
    } else {
      _ended.start();
    }
    // A fallback short clip (< 60s) may still be a pre-roll advert: do not
    // mark the whole episode complete or advance automatically from it.
    final done =
        endedNow &&
        !(_shortClip && total < 60) &&
        (total > 300 || _ended.elapsed > const Duration(seconds: 3));
    final shown =
        ready.value ||
        canShow(
          running: _filmFor.elapsed,
          moving:
              !waiting &&
              !old &&
              !_resumes &&
              (paused || position != state.position),
        );
    final busy = waiting || !shown;
    final before = state;
    state = state.copyWith(
      position: old ? null : position,
      duration: duration,
      buffer: buffer,
      playing: !paused && !endedNow,
      buffering: busy,
      completed: done,
    );
    if (before.duration != duration) durationController.add(duration);
    if (!old && before.position != position) positionController.add(position);
    if (before.buffer != buffer) bufferController.add(buffer);
    if (before.playing != state.playing) playingController.add(state.playing);
    if (before.buffering != busy) bufferingController.add(busy);
    if (before.completed != done) completedController.add(done);
    if (!ready.value && shown) {
      ready.value = true;
      // Opened for a check or a sign-in: that is done now. Sooner, the page
      // would go black under the viewer's hand.
      if (pageAsked.value) askPage(false);
    }
    if (_cues.isNotEmpty) {
      _show(cuesAt(_cues, state.position, delay: _delay, speed: _subSpeed));
    }
  }

  /// A clip of less than a minute that has ended with nothing after it was no
  /// advert.
  bool _shortFilm(double total, {required bool paused, required bool ended}) {
    if (total != _clipTotal) {
      _clipTotal = total;
      _clipFor
        ..stop()
        ..reset();
      _ended
        ..stop()
        ..reset();
    }
    if (paused || ended || waiting) {
      _clipFor.stop();
    } else {
      _clipFor.start();
    }
    if (!ended) {
      _ended
        ..stop()
        ..reset();
      return false;
    }
    _ended.start();
    return total >= 5 && _ended.elapsed > const Duration(seconds: 6);
  }

  void reportSize(int width, int height) {
    if (_closed || width <= 0 || height <= 0) return;
    if (state.width == width && state.height == height) return;
    state = state.copyWith(width: width, height: height);
    widthController.add(width);
    heightController.add(height);
  }

  static Duration _span(double seconds) =>
      Duration(milliseconds: (seconds * 1000).round());

  void _sendAll() {
    if (pageAsked.value) send?.call('page:1');
    send?.call(showsFilm ? 'fill' : 'unfill');
    send?.call('fit:${_fit.name}');
    if (_speed != 1) send?.call('speed:$_speed');
    final volume = _volume;
    if (volume != null) send?.call('volume:${volume / 100}');
    if (_muted) send?.call('mute:1');
    _sendShader();
    if (stats.value != null) send?.call('stats:1');
    if (_delay != Duration.zero || _subSpeed != 1) _sendSubTiming();
  }

  /// For the page's own subtitles; the external ones are timed here.
  void _sendSubTiming() {
    send?.call('delay:${_delay.inMilliseconds / 1000}');
    send?.call('pace:$_subSpeed');
  }

  void askPage(bool on) {
    pageAsked.value = on;
    send?.call('page:${on ? 1 : 0}');
    send?.call(showsFilm ? 'fill' : 'unfill');
  }

  void setFit(BoxFit fit) {
    if (_fit == fit) return;
    _fit = fit;
    send?.call('fit:${fit.name}');
  }

  // ───── subtitles ─────

  List<SubtitleTrack> _pageTracks = const [];
  List<YhCue> _cues = const [];
  Duration _delay = Duration.zero;
  double _subSpeed = 1;
  int _asked = 0;

  /// Tracks of the page's video: label, language, and whether the site uses it.
  void reportTracks(List<(String, String, bool)> tracks) {
    if (_closed) return;
    _pageTracks = [
      for (final (i, t) in tracks.indexed)
        SubtitleTrack(
          'web$i',
          t.$1.isEmpty ? null : t.$1,
          t.$2.isEmpty ? null : t.$2,
        ),
    ];
    state = state.copyWith(
      tracks: Tracks(
        audio: _sound,
        subtitle: [SubtitleTrack.auto(), SubtitleTrack.no(), ..._pageTracks],
      ),
    );
    tracksController.add(state.tracks);
    final chosen = state.track.subtitle.id;
    final kept = _pageTracks.indexWhere((t) => t.id == chosen);
    final used = tracks.indexWhere((t) => t.$3);
    final pick = kept >= 0 ? kept : used;
    if (pick >= 0 && (chosen == 'auto' || kept >= 0)) {
      unawaited(setSubtitleTrack(_pageTracks[pick]));
    }
  }

  /// The lines the page's chosen track shows now; the app draws them.
  void reportLines(List<String> lines) {
    if (!_closed && _cues.isEmpty) _show(lines);
  }

  void _show(List<String> lines) {
    if (listEquals(lines, state.subtitle)) return;
    state = state.copyWith(subtitle: lines);
    subtitleController.add(lines);
  }

  @override
  Future<void> setSubtitleTrack(
    SubtitleTrack track, {
    bool synchronized = true,
  }) async {
    if (_closed) return;
    final turn = ++_asked;
    _cues = const [];
    _show(const []);
    state = state.copyWith(track: state.track.copyWith(subtitle: track));
    trackController.add(state.track);
    if (track.id == 'auto') return;
    if (!track.uri && !track.data) {
      send?.call(
        'track:${track.id.startsWith('web') ? track.id.substring(3) : -1}',
      );
      return;
    }
    send?.call('track:-1');
    try {
      final text = track.data ? track.id : await _read(track.id);
      final cues = await compute(parseSubtitles, text);
      if (turn == _asked && !_closed) _cues = cues;
      if (cues.isEmpty) throw const FormatException('không có dòng nào');
    } catch (e) {
      AppLogger.log(
        '[Trình phát web] Không đọc được phụ đề ngoài "${track.title ?? ''}": $e',
        logLevel: LogLevel.warning,
      );
    }
  }

  Future<String> _read(String where) async {
    final List<int> bytes;
    if (where.startsWith('http')) {
      final answer = await MClient.init(
        showCloudFlareError: false,
      ).get(Uri.parse(where), headers: server.value?.headers);
      if (answer.statusCode != 200) {
        throw HttpException('HTTP ${answer.statusCode}');
      }
      bytes = answer.bodyBytes;
    } else {
      bytes = await File(
        where.startsWith('file:') ? Uri.parse(where).toFilePath() : where,
      ).readAsBytes();
    }
    return utf8.decode(bytes, allowMalformed: true);
  }

  // ───── commands of the player ─────

  @override
  Future<void> open(
    Playable playable, {
    bool play = true,
    bool synchronized = true,
  }) async {}

  @override
  Future<void> stop({
    bool open = false,
    bool notify = true,
    bool synchronized = true,
  }) => pause();

  @override
  Future<void> play({bool synchronized = true}) async => _run(true);

  @override
  Future<void> pause({bool synchronized = true}) async => _run(false);

  @override
  Future<void> playOrPause({
    bool notify = true,
    bool synchronized = true,
  }) async => _run(!state.playing);

  void _run(bool on) {
    if (_closed) return;
    send?.call(on ? 'play' : 'pause');
    // The page confirms it a moment later.
    if (!film.value || state.playing == on) return;
    state = state.copyWith(playing: on);
    playingController.add(on);
  }

  @override
  Future<void> seek(Duration duration, {bool synchronized = true}) async {
    if (_closed || !film.value) return;
    var to = duration.isNegative ? Duration.zero : duration;
    if (state.duration > Duration.zero && to > state.duration) {
      to = state.duration;
    }
    _soughtAt = DateTime.now();
    _resumes = false;
    _resumeTo = null;
    _ended
      ..stop()
      ..reset();
    state = state.copyWith(position: to, completed: false);
    positionController.add(to);
    completedController.add(false);
    _sendSeek(to);
  }

  void _sendSeek(Duration to) =>
      send?.call('seek:${(to.inMilliseconds / 1000).toStringAsFixed(2)}');

  @override
  Future<void> setRate(double rate, {bool synchronized = true}) async {
    if (_closed || rate <= 0) return;
    _speed = rate;
    send?.call('speed:$rate');
    state = state.copyWith(rate: rate);
    rateController.add(rate);
  }

  /// A page has no way above 100 % that keeps the sound of every site.
  @override
  Future<void> setVolume(double volume, {bool synchronized = true}) async {
    if (_closed) return;
    final to = volume.clamp(0.0, 100.0);
    _volume = to;
    send?.call('volume:${to / 100}');
    state = state.copyWith(volume: to);
    volumeController.add(to);
  }

  @override
  Future<void> setAudioTrack(
    AudioTrack track, {
    bool synchronized = true,
  }) async {
    if (_closed) return;
    state = state.copyWith(track: state.track.copyWith(audio: track));
    trackController.add(state.track);
    final off = track.id == 'no';
    _muted = off;
    send?.call('mute:${off ? 1 : 0}');
  }

  @override
  Future<void> setVideoTrack(
    VideoTrack track, {
    bool synchronized = true,
  }) async {}

  // A page holds one film: there is no list to move in.
  @override
  Future<void> add(Media media, {bool synchronized = true}) async {}
  @override
  Future<void> remove(int index, {bool synchronized = true}) async {}
  @override
  Future<void> next({bool synchronized = true}) async {}
  @override
  Future<void> previous({bool synchronized = true}) async {}
  @override
  Future<void> jump(int index, {bool synchronized = true}) async {}
  @override
  Future<void> move(int from, int to, {bool synchronized = true}) async {}
  @override
  Future<void> setPlaylistMode(
    PlaylistMode playlistMode, {
    bool synchronized = true,
  }) async {}
  @override
  Future<void> setShuffle(bool shuffle, {bool synchronized = true}) async {}
  @override
  Future<void> setPitch(double pitch, {bool synchronized = true}) async {}
  @override
  Future<void> setAudioDevice(
    AudioDevice audioDevice, {
    bool synchronized = true,
  }) async {}

  @override
  Future<Uint8List?> screenshot({
    String? format = 'image/jpeg',
    bool synchronized = true,
    bool includeLibassSubtitles = false,
  }) async => capture?.call();

  @override
  Future<int> get handle async => 0;

  @override
  Future<void> setProperty(
    String property,
    String value, {
    bool waitForInitialization = true,
  }) async {
    switch (property) {
      case 'pause':
        _run(value != 'yes');
      case 'speed':
        await setRate(double.tryParse(value) ?? 1);
      case 'volume':
        await setVolume(double.tryParse(value) ?? 100);
      case 'sub-delay':
        _delay = _span(double.tryParse(value) ?? 0);
        _sendSubTiming();
      case 'sub-speed':
        _subSpeed = (double.tryParse(value) ?? 1).clamp(0.1, 10);
        _sendSubTiming();
    }
  }

  @override
  Future<String> getProperty(
    String property, {
    bool waitForInitialization = true,
  }) async => '';

  @override
  Future<void> command(
    List<String> command, {
    bool waitForInitialization = true,
  }) async {
    if (_closed || command.length < 2) return;
    final arg = command[1];
    switch (command.first) {
      case 'set':
        if (command.length > 2) await setProperty(arg, command[2]);
      case 'seek':
        // The resume waits until the page really stands there.
        final parsed = double.tryParse(arg);
        if (parsed == null || !parsed.isFinite) return;
        final absolute = command.length > 2 && command[2].contains('absolute');
        if (absolute && parsed < 0) return;
        final by = _span(parsed);
        final to = absolute ? by : state.position + by;
        final clamped = to.isNegative ? Duration.zero : to;
        if (_resumes && absolute) _resumeTo = clamped;
        _sendSeek(clamped);
      case 'script-message':
        if (arg.startsWith('call_button')) {
          onUnsupported?.call();
          return;
        }
        if (arg == 'clear_anime') {
          shader.value = '';
          _shaderArg = '';
          _sendShader();
          return;
        }
        final name = _shaderName(arg);
        if (name.isEmpty) return;
        shader.value = name;
        _shaderArg = arg;
        _sendShader();
      case 'script-binding':
        // The page has one set of numbers: Toggle always flips it, and the
        // same page choice again hides it; switching pages keeps current text.
        final toggle = arg.endsWith('toggle');
        final on = stats.value == null || (!toggle && _statsArg != arg);
        _statsArg = on ? arg : '';
        if (on) {
          stats.value ??= '…';
        } else {
          stats.value = null;
        }
        send?.call('stats:${on ? 1 : 0}');
    }
  }

  String _shaderArg = '', _statsArg = '';

  static String _shaderName(String arg) => ShadersSectionWidget.shaderModes
      .where((m) => m.$2 == arg)
      .map((m) => m.$1)
      .firstOrNull ??
      '';

  /// mpv's shaders cannot run in a page. A sharpening filter of the browser
  /// stands in for them, stronger for the ones that do more.
  void _sendShader() {
    final amount = _shaderArg.isEmpty
        ? 0
        : _shaderArg.contains('_hq') || !_shaderArg.startsWith('set_anime')
        ? 0.3
        : 0.16;
    send?.call('sharp:$amount');
  }

  @override
  Future<void> dispose({bool synchronized = true}) async {
    if (_closed) return;
    send?.call('pause');
    _closed = true;
    send = null;
    capture = null;
    pictureInPicture = null;
    await super.dispose();
  }

  // Whatever only mpv has.
  @override
  dynamic noSuchMethod(Invocation invocation) {
    if (invocation.isGetter || invocation.isSetter) return null;
    return Future<void>.value();
  }
}

/// Takes the place of the native picture: the page draws the film itself.
class YomiWebVideoController implements VideoController {
  YomiWebVideoController(this.player);

  @override
  final Player player;

  @override
  final platform = Completer<PlatformVideoController>();

  @override
  final notifier = ValueNotifier<PlatformVideoController?>(null);

  @override
  final id = ValueNotifier<int?>(null);

  @override
  final rect = ValueNotifier<Rect?>(null);

  @override
  late final PictureInPictureController pictureInPicture =
      PictureInPictureController.platform();

  @override
  Future<void> setSize({int? width, int? height}) async {}

  @override
  Future<void> get waitUntilFirstFrameRendered async {}
}
