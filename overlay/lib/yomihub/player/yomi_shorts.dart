import 'dart:async';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:media_kit/media_kit.dart';
import 'package:media_kit_video/media_kit_video.dart';
import 'package:mangayomi/eval/model/filter.dart';
import 'package:mangayomi/eval/model/m_manga.dart';
import 'package:mangayomi/eval/model/m_pages.dart';
import 'package:mangayomi/models/source.dart';
import 'package:mangayomi/models/manga.dart' show ItemType;
import 'package:mangayomi/models/video.dart' as vid;
import 'package:mangayomi/modules/more/settings/browse/providers/browse_state_provider.dart';
import 'package:mangayomi/modules/widgets/manga_image_card_widget.dart';
import 'package:mangayomi/modules/widgets/tv_pill.dart';
import 'package:mangayomi/utils/platform_utils.dart';
import 'package:mangayomi/services/get_filter_list.dart';
import 'package:mangayomi/services/isolate_service.dart';
import 'package:mangayomi/utils/log/logger.dart';
import 'package:mangayomi/yomihub/extensions/ext_errors.dart';
import 'package:mangayomi/yomihub/i18n/yomi_tr.dart';
import 'package:mangayomi/yomihub/player/sponsorblock.dart';
import 'package:mangayomi/modules/anime/utils/playback_media.dart';
import 'package:mangayomi/yomihub/player/player_net.dart';
import 'package:mangayomi/yomihub/player/yomi_mini_player.dart';
import 'package:mangayomi/yomihub/player/shorts_store.dart';
import 'package:mangayomi/yomihub/player/shorts_detect.dart';
import 'package:mangayomi/modules/manga/download/providers/download_provider.dart';
import 'package:mangayomi/yomihub/share/share_link.dart';
import 'package:mangayomi/yomihub/extensions/builtin_extensions.dart';
import 'package:mangayomi/yomihub/notify/notification_center.dart';

/// YomiHub 0.1.8: "Short Video" – full-screen vertical feed (swipe up for
/// the next clip) for the YouTube and FikFap extensions.
///
/// Rewritten from the Video Short Scroll projects of the sheet (ShortStream,
/// VideoShorts, Video-Scrolling, Auto-Youtube-Shorts-Scroller): one clip per
/// page, it starts when it is in view and loops, the next clip is
/// pre-loaded in a second player so swiping is instant, tap = pause,
/// double tap = open the details, optional auto-scroll to the next clip at
/// the end. Only two players exist at any time, so long sessions stay light.
class YomiShorts {
  static const youtubeId = 920260006;
  static const fikfapId = 920260008;

  // YomiHub 0.2.0: every bundled extension flagged `shorts` (Pornhub
  // Shorties, Tik.Porn, Kwiky, xFree, FapReel…), plus YouTube / FikFap
  // copies from repositories.
  static int shortsOption(SelectFilter filter) => ShortsDetect.selectOption(filter);

  static Iterable<SelectFilter> selectFilters(List<dynamic> filters) sync* {
    for (final filter in filters) {
      if (filter is SelectFilter) yield filter;
      if (filter is GroupFilter) yield* selectFilters(filter.state);
    }
  }

  /// 0.5.7 (U9 / FC26): every external extension that offers short-form
  /// video – see [ShortsDetect] – plus the per-extension override
  /// "Ép chế độ Short".
  static String? supportReason(Source s, {List<dynamic> filters = const []}) =>
      ShortsDetect.reason(
        isVideoSource: s.itemType == ItemType.anime,
        forced: ShortsStore.isForced(s),
        builtin: BuiltinExtensions.shortsIds.contains(s.id),
        name: s.name,
        baseUrl: s.baseUrl,
        additionalParams: s.additionalParams,
        notes: s.notes,
        filters: filters,
        allSources: ShortsStore.allSources,
      );

  static bool supports(Source s, {List<dynamic> filters = const []}) =>
      supportReason(s, filters: filters) != null;

  static bool isYouTube(Source s) => s.id == youtubeId || (s.name ?? '').toLowerCase().startsWith('youtube');
}

class YomiShortsScreen extends ConsumerStatefulWidget {
  final Source source;
  final String query;
  const YomiShortsScreen({super.key, required this.source, this.query = ''});

  @override
  ConsumerState<YomiShortsScreen> createState() => _YomiShortsScreenState();
}

/// Whether [error] says the post itself has no film, as opposed to a failure
/// that may go away.
bool shortHasNoStream(String error) =>
    error.contains(tr('Không có luồng phát')) ||
    RegExp(
      r'không (có|tìm thấy) (luồng|video)|no (video|stream)s? (found|available)',
      caseSensitive: false,
    ).hasMatch(error);

class _Clip {
  /// The source answered, but the post has no film (advert, photos).
  bool noStream = false;

  final MManga item;
  vid.Video? video;
  String? error;
  _Clip(this.item);
}

class _YomiShortsScreenState extends ConsumerState<YomiShortsScreen> {
  final _pages = PageController();
  final List<_Clip> _clips = [];
  // YomiHub 0.1.9: random feed - starts on a random page of the source
  int _page = ShortsStore.randomStartPage();
  bool _retriedFirst = false;
  final Set<String> _favs = {};
  bool _hasNext = true;
  bool _loading = false;
  int _index = 0;
  bool _muted = false;
  bool _autoNext = true;
  String? _error;

  // two players: [0] plays the current clip, [1] pre-loads the next one
  final List<Player> _players = [];
  final List<VideoController> _controllers = [];
  final List<int> _loaded = [-1, -1];
  int _preloadRun = 0;
  // 0.5.3: media opened through a proxy (retried directly on error)
  final Map<Player, Media> _proxiedMedia = {};
  final Map<Player, String> _tempMediaFiles = {};
  StreamSubscription<bool>? _completed;
  final List<StreamSubscription<String>> _errorSubs = [];
  String _cachedProxy = '';

  String get _proxy {
    if (mounted) {
      _cachedProxy = ref.read(androidProxyServerStateProvider);
    }
    return _cachedProxy;
  }

  @override
  void initState() {
    super.initState();
    YomiMiniPlayer.acquireSuppression();
    _cachedProxy = ref.read(androidProxyServerStateProvider);
    SystemChrome.setEnabledSystemUIMode(SystemUiMode.immersiveSticky);
    for (var i = 0; i < 2; i++) {
      final p = Player(configuration: const PlayerConfiguration(bufferSize: 16 * 1024 * 1024));
      p.setPlaylistMode(PlaylistMode.single);
      // 0.4.5: playback errors of a short (HLS 403/410, timeout) are logged
      _errorSubs.add(p.stream.error.listen((e) async {
        if (e.trim().isEmpty || !mounted || _players.isEmpty) return;
        // 0.5.3: a clip opened through the source's proxy is retried once
        // over a direct connection before the error is logged
        final retry = _proxiedMedia.remove(p);
        if (retry != null) {
          await YomiPlayerNet.clear(p);
          if (!mounted || _players.isEmpty) return;
          await p.open(retry, play: identical(p, _players.first));
          return;
        }
        AppLogger.logOnce('shorts-err:${widget.source.id}:$e', 'Shorts ${widget.source.name}: lỗi phát video: $e',
            logLevel: LogLevel.warning);
      }));
      _players.add(p);
      _controllers.add(VideoController(p));
    }
    _more().then((_) {
      if (mounted) _show(0);
    });
  }

  // 0.7.4: remote control. Up/Down change the clip, OK pauses, Right goes to
  // the side buttons, Left to the top bar (and back from the side buttons).
  final _clipFocus = FocusNode(debugLabel: 'shortsClip');
  final _sideFocus = FocusNode(debugLabel: 'shortsSide');
  final _topFocus = FocusNode(debugLabel: 'shortsTop');

  KeyEventResult _onClipKey(FocusNode node, KeyEvent e) {
    if (e is KeyUpEvent) return KeyEventResult.ignored;
    final k = e.logicalKey;
    if (!node.hasPrimaryFocus) {
      if (k != LogicalKeyboardKey.arrowLeft) return KeyEventResult.ignored;
      node.requestFocus();
      return KeyEventResult.handled;
    }
    if (k == LogicalKeyboardKey.arrowDown || k == LogicalKeyboardKey.arrowUp) {
      final to = _index + (k == LogicalKeyboardKey.arrowDown ? 1 : -1);
      if (to >= 0 && to < _clips.length) {
        _pages.animateToPage(
          to,
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeOut,
        );
      }
    } else if (k == LogicalKeyboardKey.arrowRight) {
      _sideFocus.requestFocus();
    } else if (k == LogicalKeyboardKey.arrowLeft) {
      _topFocus.requestFocus();
    } else if (tvIsSelectKey(k) || k == LogicalKeyboardKey.mediaPlayPause) {
      if (e is KeyDownEvent) _togglePlay();
    } else {
      return KeyEventResult.ignored;
    }
    return KeyEventResult.handled;
  }

  bool _viewerPaused = false;

  void _togglePlay() {
    final p = _players[0];
    _viewerPaused = p.state.playing;
    _viewerPaused ? p.pause() : p.play();
    setState(() {});
  }

  @override
  void dispose() {
    _clipFocus.dispose();
    _sideFocus.dispose();
    _topFocus.dispose();
    _completed?.cancel();
    for (final s in _errorSubs) {
      s.cancel();
    }
    for (final p in _players) {
      p.dispose();
    }
    YomiMiniPlayer.releaseSuppression();
    for (final path in _tempMediaFiles.values) {
      _deleteTempFile(path);
    }
    _tempMediaFiles.clear();
    _pages.dispose();
    SystemChrome.setEnabledSystemUIMode(SystemUiMode.edgeToEdge);
    super.dispose();
  }

  List<dynamic> _shortsFilters() {
    List<dynamic> f = const [];
    try {
      f = FilterList.fromJson(FilterList(getFilterList(source: widget.source)).toJson()).filters;
    } catch (_) {}
    // 0.2.0: any select filter offering a "shorts" option (YouTube cat,
    // Pornhub/Tik.Porn/xFree… "feed") switches the source to its vertical feed
    // 0.5.7: also check boxes, tri-states and sort entries, at any depth
    final picked = ShortsDetect.scanFilters(f, apply: true).isNotEmpty;
    if (!picked && !YomiShorts.isYouTube(widget.source)) {
      for (final x in f) {
        if (x is SelectFilter && x.type == 'sort') {
          final i = x.values.indexWhere((o) => o is SelectFilterOption && o.value == 'trending');
          if (i >= 0) x.state = i;
        }
      }
    }
    return f;
  }

  Future<void> _more() async {
    if (!mounted || _loading || !_hasNext) return;
    _loading = true;
    try {
      final MPages? r = await getIsolateService.get<MPages?>(
        query: widget.query,
        filterList: _shortsFilters(),
        source: widget.source,
        page: _page,
        serviceType: 'search',
        proxyServer: _proxy,
      );
      if (!mounted) return;
      final list = r?.list ?? const <MManga>[];
      if (list.isEmpty && _page > 1 && _clips.isEmpty && !_retriedFirst) {
        // the random start page was past the end of the source
        _retriedFirst = true;
        _page = 1;
        _loading = false;
        await _more();
        return;
      }
      final inFeed = _clips.map((c) => c.item.link).toSet();
      // YomiHub 0.1.9: random order, a clip already watched comes back 5 %
      // of the time
      var fresh = await ShortsStore.shuffleFresh(
        widget.source,
        list.where((m) => m.link != null && !inFeed.contains(m.link)).toList(),
      );
      if (!mounted) return;
      if (fresh.isEmpty && list.isNotEmpty && _clips.length < 3) {
        // everything here was watched: show it anyway rather than nothing
        fresh = list.where((m) => m.link != null && !inFeed.contains(m.link)).toList()..shuffle();
      }
      for (final m in fresh) {
        final isFav = await ShortsStore.isFavourite(widget.source, m.link);
        if (!mounted) return;
        if (isFav && m.link != null) _favs.add(m.link!);
      }
      if (!mounted) return;
      setState(() {
        _clips.addAll(fresh.map(_Clip.new));
        _hasNext = (r?.hasNextPage ?? false) && list.isNotEmpty;
        _page++;
        _error = null;
      });
      if (fresh.isEmpty && _hasNext) {
        _loading = false;
        await _more();
        return;
      }
    } catch (e) {
      if (!mounted) return;
      // 0.4.5: the feed opens on a random page 1–3; a source whose later pages
      // depend on a session (Pornhub Shorties token) can fail there – start
      // over from page 1 once before showing an error.
      if (_clips.isEmpty && _page > 1 && !_retriedFirst) {
        _retriedFirst = true;
        _page = 1;
        _loading = false;
        await _more();
        return;
      }
      // 0.4.4: network / proxy failures are a warning without the stack dump
      final net = YomiExtErrors.isNetworkError(e);
      final h = net ? YomiExtErrors.hint(e) : null;
      AppLogger.log('Shorts ${widget.source.name}: ${YomiExtErrors.short(e)}${h == null ? '' : ' – $h'}',
          logLevel: net ? LogLevel.warning : LogLevel.error);
      if (mounted) setState(() => _error = '$e');
    } finally {
      _loading = false;
    }
  }

  /// Picks the stream for a short: muxed (audio + video) up to 720p first,
  /// HLS next; adaptive video gets its audio track attached.
  vid.Video? _pick(List<vid.Video> v) {
    if (v.isEmpty) return null;
    int q(vid.Video x) => int.tryParse(RegExp(r'(\d{3,4})p').firstMatch(x.quality)?.group(1) ?? '') ?? 0;
    final muxed = v.where((x) => x.quality.contains('có tiếng') || x.url.contains('.m3u8') || x.url.contains('yh_hls')).toList();
    if (muxed.isNotEmpty) {
      // 0.4.5 (Pornhub Shorties, kiểm thử máy ảo 30/10): sources list their
      // HLS variants best-first, so a short always opened at 1080p and stalled
      // on a slow CDN. Short clips use the best variant ≤ 720p.
      final ok = muxed.where((x) => q(x) > 0 && q(x) <= 720).toList()..sort((a, b) => q(b).compareTo(q(a)));
      if (ok.isNotEmpty) return ok.first;
      final known = muxed.where((x) => q(x) > 0).toList()..sort((a, b) => q(a).compareTo(q(b)));
      return known.isNotEmpty ? known.first : muxed.first;
    }
    final fit = v.where((x) => q(x) > 0 && q(x) <= 720).toList()..sort((a, b) => q(b).compareTo(q(a)));
    return fit.isNotEmpty ? fit.first : v.first;
  }

  Future<vid.Video?> _resolve(_Clip c) async {
    if (!mounted) return null;
    if (c.video != null || c.error != null) return c.video;
    try {
      final link = c.item.link!;
      final list = await getIsolateService.get<List<vid.Video>>(
        url: link,
        source: widget.source,
        serviceType: 'getVideoList',
        proxyServer: _proxy,
      );
      if (!mounted) return null;
      c.video = _pick(list);
      if (c.video == null) c.error = tr('Không có luồng phát');
    } catch (e) {
      if (!mounted) return null;
      c.error = '$e';
    }
    // 0.4.5 (Feature Check 34): a clip that cannot be played goes to the log
    if (c.error != null) {
      final net = YomiExtErrors.isNetworkError(c.error!);
      c.noStream = !net && shortHasNoStream(c.error!);
      AppLogger.log('Shorts ${widget.source.name}: không phát được "${c.item.name}": ${YomiExtErrors.short(c.error!)}',
          logLevel: net || c.noStream ? LogLevel.warning : LogLevel.error);
    }
    return c.video;
  }

  final _pendingLoads = <Player, Future<void>>{};

  Future<void> _load(int slot, int index) {
    if (!mounted || index < 0 || index >= _clips.length) return Future.value();
    final player = _players[slot];
    if (_loaded[slot] == index) return _pendingLoads[player] ?? Future.value();
    _loaded[slot] = index;
    return _pendingLoads[player] = _prepareClip(player, index);
  }

  void _deleteTempFile(String? path) {
    if (path == null) return;
    try {
      final f = File(path);
      if (f.existsSync()) f.deleteSync();
    } catch (_) {}
  }

  Future<void> _prepareClip(Player p, int index) async {
    if (!mounted) return;
    bool current() {
      final idx = _players.indexOf(p);
      return mounted && idx >= 0 && _loaded[idx] == index;
    }
    final v = await _resolve(_clips[index]);
    if (!current() || v == null) return;
    final resolved = await YomiPlayerNet.resolvePlayableSource(
      v.url,
      isLocal: false,
    );
    if (!current()) {
      _deleteTempFile(resolved.tempFilePath);
      return;
    }
    final prevTemp = _tempMediaFiles.remove(p);
    if (prevTemp != null && prevTemp != resolved.tempFilePath) {
      _deleteTempFile(prevTemp);
    }
    if (resolved.tempFilePath != null) {
      _tempMediaFiles[p] = resolved.tempFilePath!;
    }
    // 0.5.3/0.7.4: same network route (Tor / Mihon Proxy / custom proxy),
    // HTTP/2 bridge (/yh_h2) and DoH fallback (/yh_seg) for Shorts too.
    final cleanHeaders = YomiSponsorBlock.clean(v.headers);
    final playResource = resolved.isLocal
        ? resolved.resource
        : await YomiPlayerNet.resolveNetworkStreamUrl(
            resolved.resource,
            cleanHeaders,
          );
    if (!current()) return;
    final media = playbackMedia(
      playResource,
      isLocal: resolved.isLocal,
      httpHeaders: cleanHeaders,
    );
    final proxied = await YomiPlayerNet.apply(
      p,
      widget.source.id,
      url: playResource,
    );
    if (!current()) return;
    if (proxied) {
      _proxiedMedia[p] = media;
    } else {
      _proxiedMedia.remove(p);
    }
    await p.open(media, play: false);
    if (!current()) return;
    final audios = v.audios ?? const [];
    if (audios.isNotEmpty) {
      await p.setAudioTrack(AudioTrack.uri(audios.first.file!, title: audios.first.label));
    }
    if (current()) await p.setVolume(_muted ? 0 : 100);
  }

  Future<void> _show(int index) async {
    if (!mounted || _clips.isEmpty) return;
    _index = index;
    _viewerPaused = false;
    unawaited(ShortsStore.markSeen(widget.source, _clips[index].item.link));
    // the slot that already holds this clip becomes the current one
    final held = _loaded.indexOf(index);
    final cur = held >= 0 ? held : 0;
    if (cur != 0) {
      _players.insert(0, _players.removeAt(1));
      _controllers.insert(0, _controllers.removeAt(1));
      _loaded.insert(0, _loaded.removeAt(1));
    }
    await _players[1].pause();
    if (!mounted || _index != index) return;
    await _load(0, index);
    if (!mounted || _index != index || _clips[index].video == null) return;
    if (_players[0].state.position > Duration.zero) {
      await _players[0].seek(Duration.zero);
      if (!mounted || _index != index) return;
    }
    await _players[0].play();
    if (!mounted || _index != index) return;
    unawaited(_audioCheck(index));
    _completed?.cancel();
    _completed = _players[0].stream.completed.listen((done) {
      if (!mounted) return;
      if (done && _autoNext && _index + 1 < _clips.length) {
        _pages.nextPage(duration: const Duration(milliseconds: 350), curve: Curves.easeOut);
      } else if (done) {
        _players[0].seek(Duration.zero).then((_) {
          if (mounted) _players[0].play();
        });
      }
    });
    if (mounted) setState(() {});
    unawaited(_preloadNext(index));
    if (index + 4 >= _clips.length) unawaited(_more());
  }

  /// Loads the clip after [index]. 0.7.7: adverts and photo posts in a TikTok
  /// feed have no film; they leave the feed before the viewer gets to them.
  Future<void> _preloadNext(int index) async {
    final run = ++_preloadRun;
    for (var skipped = 0; skipped < 8; skipped++) {
      final next = index + 1 < _clips.length ? _clips[index + 1] : null;
      try {
        await _load(1, index + 1);
      } catch (_) {}
      if (!mounted || _index != index || run != _preloadRun) return;
      if (next == null || index + 1 >= _clips.length) return;
      if (!identical(_clips[index + 1], next) || !next.noStream) return;
      // Already being swiped to: leave it, the clip says what is wrong.
      if (_pages.hasClients && ((_pages.page ?? 0) - index).abs() > 0.01) return;
      setState(() => _clips.removeAt(index + 1));
      _loaded[1] = -1;
      if (index + 4 >= _clips.length) unawaited(_more());
    }
  }

  /// YomiHub 0.1.9: a clip with separate audio (YouTube adaptive streams)
  /// that is silent after a few seconds gets its audio track added again.
  Future<void> _audioCheck(int index) async {
    final v = _clips[index].video;
    final audios = v?.audios ?? const [];
    if (audios.isEmpty) return;
    await Future<void>.delayed(const Duration(seconds: 4));
    if (!mounted || _index != index || !_players[0].state.playing) return;
    final p = _players[0];
    final real = p.state.tracks.audio.where((t) => t.id != 'auto' && t.id != 'no');
    if (p.state.track.audio.id != 'no' && real.isNotEmpty) return;
    try {
      await p.setAudioTrack(AudioTrack.uri(audios.first.file!, title: audios.first.label));
    } catch (_) {}
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      body: Stack(
        children: [
          if (_clips.isEmpty)
            Center(
              child: _error != null
                  ? Padding(
                      padding: const EdgeInsets.all(24),
                      child: Text(_error!, style: const TextStyle(color: Colors.white70), textAlign: TextAlign.center),
                    )
                  : const CircularProgressIndicator(),
            )
          else
            Focus(
              focusNode: _clipFocus,
              canRequestFocus: isTv,
              autofocus: isTv,
              onKeyEvent: isTv ? _onClipKey : null,
              child: PageView.builder(
                controller: _pages,
                scrollDirection: Axis.vertical,
                itemCount: _clips.length,
                onPageChanged: (i) {
                  // The button that had the focus leaves with its page.
                  if (isTv) _clipFocus.requestFocus();
                  _show(i);
                },
                itemBuilder: (context, i) => _clipView(i),
              ),
            ),
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 4),
              child: CallbackShortcuts(
                bindings: {
                  if (isTv)
                    const SingleActivator(LogicalKeyboardKey.arrowDown):
                        _clipFocus.requestFocus,
                },
                child: Row(
                children: [
                  IconButton(
                    focusNode: _topFocus,
                    icon: const Icon(Icons.arrow_back, color: Colors.white),
                    onPressed: () => Navigator.pop(context),
                  ),
                  Expanded(
                    child: Text(
                      'Short Video · ${widget.source.name}',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w600),
                    ),
                  ),
                  IconButton(
                    tooltip: tr('Tự chuyển clip khi hết'),
                    icon: Icon(_autoNext ? Icons.repeat_on_outlined : Icons.repeat_one, color: Colors.white),
                    onPressed: () => setState(() => _autoNext = !_autoNext),
                  ),
                  IconButton(
                    icon: Icon(_muted ? Icons.volume_off : Icons.volume_up, color: Colors.white),
                    onPressed: () {
                      setState(() => _muted = !_muted);
                      for (final p in _players) {
                        p.setVolume(_muted ? 0 : 100);
                      }
                    },
                  ),
                ],
              ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _clipView(int i) {
    final c = _clips[i];
    final slot = _loaded.indexOf(i);
    final playing = i == _index && slot >= 0;
    return GestureDetector(
      onTap: () {
        if (i == _index) _togglePlay();
      },
      onDoubleTap: () => pushToMangaReaderDetail(
        ref: ref,
        context: context,
        getManga: c.item,
        lang: widget.source.lang!,
        itemType: widget.source.itemType,
        source: widget.source.name!,
        sourceId: widget.source.id,
        useMaterialRoute: true,
      ),
      child: Stack(
        fit: StackFit.expand,
        children: [
          if ((c.item.imageUrl ?? '').isNotEmpty)
            Opacity(
              opacity: 0.35,
              child: Image.network(c.item.imageUrl!, fit: BoxFit.cover, errorBuilder: (_, _, _) => const SizedBox()),
            ),
          if (playing)
            Video(
              controller: _controllers[slot],
              controls: NoVideoControls,
              fit: BoxFit.contain,
              fill: Colors.transparent,
            ),
          if (playing && _viewerPaused && c.error == null)
            const IgnorePointer(
              child: Center(
                child: Icon(
                  Icons.play_arrow_rounded,
                  size: 88,
                  color: Colors.white70,
                  shadows: [Shadow(blurRadius: 12)],
                ),
              ),
            ),
          if (c.error != null)
            Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Text(c.error!, style: const TextStyle(color: Colors.white70), textAlign: TextAlign.center),
              ),
            ),
          if (playing)
            Positioned(
              left: 0,
              right: 0,
              bottom: 0,
              child: StreamBuilder<Duration>(
                stream: _players[slot].stream.position,
                builder: (_, s) {
                  final d = _players[slot].state.duration.inMilliseconds;
                  final v = d == 0 ? 0.0 : (s.data?.inMilliseconds ?? 0) / d;
                  return LinearProgressIndicator(value: v.clamp(0, 1), minHeight: 2, backgroundColor: Colors.white12);
                },
              ),
            ),
          Positioned(
            left: 14,
            right: 80,
            bottom: 24 + MediaQuery.paddingOf(context).bottom,
            child: Text(
              c.item.name ?? '',
              maxLines: 3,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(color: Colors.white, fontSize: 15, shadows: [Shadow(blurRadius: 6)]),
            ),
          ),
          // 0.6.6 (UI-18): keep the 6 side buttons between the top bar and
          // the bottom edge; on short windows they scroll instead of being
          // pushed under the back/mute row.
          Positioned(
            right: 8,
            top: MediaQuery.paddingOf(context).top + 56,
            bottom: 24 + MediaQuery.paddingOf(context).bottom,
            child: Align(
              alignment: Alignment.bottomCenter,
              child: SingleChildScrollView(
              reverse: true,
              child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                _side(Icons.info_outline, tr('Chi tiết'), () => pushToMangaReaderDetail(
                      ref: ref,
                      context: context,
                      getManga: c.item,
                      lang: widget.source.lang!,
                      itemType: widget.source.itemType,
                      source: widget.source.name!,
                      sourceId: widget.source.id,
                      useMaterialRoute: true,
                    ), focusNode: i == _index ? _sideFocus : null),
                // YomiHub 0.1.9: Yêu thích (own category), Thêm vào thư viện
                // (category picker), Tải xuống (right below it)
                _side(
                  _favs.contains(c.item.link) ? Icons.favorite : Icons.favorite_border,
                  tr('Yêu thích'),
                  () => _toggleFav(c),
                  color: _favs.contains(c.item.link) ? Colors.pinkAccent : Colors.white,
                ),
                _side(Icons.library_add_outlined, tr('Thư viện'), () => _addLibrary(c)),
                // YomiHub 0.2.0: share the clip's link, right below
                // "Thêm vào thư viện"
                _side(Icons.share_outlined, tr('Chia sẻ'), () => YomiShareLink.share(
                      context,
                      YomiShareLink.webUrl(widget.source, c.item.link),
                      title: c.item.name,
                    )),
                _side(Icons.download_outlined, tr('Tải xuống'), () => _download(c)),
                _side(Icons.keyboard_arrow_down, tr('Tiếp'), () => _pages.nextPage(
                      duration: const Duration(milliseconds: 300),
                      curve: Curves.easeOut,
                    )),
              ],
            ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _toggleFav(_Clip c) async {
    try {
      final on = await ShortsStore.toggleFavourite(widget.source, c.item);
      if (!mounted) return;
      final link = c.item.link;
      if (link != null) {
        setState(() => on ? _favs.add(link) : _favs.remove(link));
      }
      yhToastText(
        text: on
            ? tr('Đã lưu vào {p0}', {'p0': ShortsStore.favouriteCategoryName})
            : tr('Đã bỏ khỏi {p0}', {'p0': ShortsStore.favouriteCategoryName}),
      );
    } catch (e) {
      if (!mounted) return;
      yhToastText(text: '$e');
    }
  }

  Future<void> _addLibrary(_Clip c) async {
    try {
      final added = await ShortsStore.addToLibrary(context, widget.source, c.item);
      if (!mounted) return;
      if (added) {
        yhToastText(text: tr('Đã thêm vào thư viện'));
      }
    } catch (e) {
      if (!mounted) return;
      yhToastText(text: '$e');
    }
  }

  Future<void> _download(_Clip c) async {
    try {
      final ch = await ShortsStore.episodeFor(widget.source, c.item);
      if (!mounted) return;
      ref.invalidate(downloadChapterProvider(chapter: ch));
      ref.read(downloadChapterProvider(chapter: ch));
      yhToastText(text: tr('Đã thêm vào hàng tải xuống'));
    } catch (e) {
      if (!mounted) return;
      yhToastText(text: '$e');
    }
  }

  Widget _side(IconData icon, String label, VoidCallback onTap, {Color color = Colors.white, FocusNode? focusNode}) => Padding(
        padding: const EdgeInsets.only(bottom: 14),
        child: InkWell(
          onTap: onTap,
          focusNode: focusNode,
          focusColor: Colors.white38,
          borderRadius: BorderRadius.circular(8),
          child: Column(
            children: [
              Icon(icon, color: color, size: 30, shadows: const [Shadow(blurRadius: 6)]),
              Text(label, style: const TextStyle(color: Colors.white, fontSize: 11)),
            ],
          ),
        ),
      );
}
