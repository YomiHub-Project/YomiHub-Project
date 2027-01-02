import 'dart:async';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:hive/hive.dart';
import 'package:http/http.dart' as http;
import 'package:mangayomi/modules/anime/utils/playback_media.dart';
import 'package:mangayomi/modules/more/settings/browse/providers/browse_state_provider.dart';
import 'package:mangayomi/modules/more/settings/reader/providers/reader_state_provider.dart';
import 'package:mangayomi/modules/widgets/custom_extended_image_provider.dart';
import 'package:mangayomi/providers/storage_provider.dart';
import 'package:mangayomi/services/http/m_client.dart';
import 'package:mangayomi/utils/cached_network.dart';
import 'package:mangayomi/utils/log/logger.dart';
import 'package:mangayomi/yomihub/cloudflare/cf_challenge.dart';
import 'package:mangayomi/yomihub/extensions/ext_errors.dart';
import 'package:mangayomi/yomihub/i18n/yomi_tr.dart';
import 'package:mangayomi/yomihub/notify/notification_center.dart';
import 'package:mangayomi/yomihub/player/player_net.dart';
import 'package:mangayomi/yomihub/prefs/yomi_hive.dart';
import 'package:mangayomi/yomihub/ui/yh_tabs.dart';
import 'package:media_kit/media_kit.dart';
import 'package:media_kit_video/media_kit_video.dart';
import 'package:yomihub_plugin_booru/yomihub_plugin_booru.dart';

/// 0.5.7: turns Booru App on/off (shows / hides its navigation item). Used by
/// the switch in "Bật/Tắt tính năng & Nguồn mở rộng" and by the Booru settings.
void setBooruEnabled(WidgetRef ref, bool on) {
  final hidden = [...ref.read(hideItemsStateProvider)]..remove(BooruStore.route);
  if (!on) hidden.add(BooruStore.route);
  ref.read(hideItemsStateProvider.notifier).set(hidden);
}

class _AppBooruHost extends BooruHost {
  const _AppBooruHost();

  @override
  String translate(String vi, [Map<String, Object?>? args]) => tr(vi, args);

  @override
  Listenable get localeVersion => YomiTr.version;

  @override
  void log(String message, {BooruLogLevel level = BooruLogLevel.info}) {
    final mapped = switch (level) {
      BooruLogLevel.debug => LogLevel.debug,
      BooruLogLevel.info => LogLevel.info,
      BooruLogLevel.warning => LogLevel.warning,
      BooruLogLevel.error => LogLevel.error,
    };
    AppLogger.log(message, logLevel: mapped);
  }

  @override
  Future<Box<dynamic>> openHiveBox(String name) => YomiHive.open(name);

  @override
  Future<Directory?> getDownloadRoot() => StorageProvider().getDirectory();

  @override
  http.Client createHttpClient({String? siteId, String? baseUrl}) =>
      MClient.init(
        reqcopyWith: {
          'useDartHttpClient': true,
          if (siteId != null) 'booruSiteId': siteId,
          if (baseUrl != null) 'baseUrl': baseUrl,
        },
      );

  @override
  Widget buildCachedNetworkImage({
    required String imageUrl,
    Map<String, String>? headers,
    double? width,
    double? height,
    BoxFit? fit,
    required Widget errorWidget,
  }) {
    return cachedNetworkImage(
      imageUrl: imageUrl,
      headers: headers,
      width: width,
      height: height,
      fit: fit,
      errorWidget: errorWidget,
    );
  }

  @override
  ImageProvider<Object> buildNetworkImageProvider(
    String url, {
    Map<String, String>? headers,
  }) {
    return CustomExtendedNetworkImageProvider(url, headers: headers);
  }

  @override
  Future<bool> solveCloudflare(String url) =>
      YomiCf.solve(url, () async => false);

  @override
  bool isNetworkError(Object error) => YomiExtErrors.isNetworkError(error);

  @override
  String? errorHint(Object error) => YomiExtErrors.hint(error);

  @override
  String shortError(Object error) => YomiExtErrors.short(error);

  @override
  void toast(String text) {
    yhToastText(text: text);
  }

  @override
  bool shouldScrollTabs(BuildContext context, int count) =>
      yhTabsScroll(context, count);

  @override
  Widget buildVideoPlayer({
    Key? key,
    required String url,
    required Map<String, String> headers,
    required bool active,
    required bool autoplay,
    void Function(Object error)? onError,
  }) {
    return _AppBooruVideo(
      key: key,
      url: url,
      headers: headers,
      active: active,
      autoplay: autoplay,
      onError: onError,
    );
  }

  @override
  bool readShowNsfw(BuildContext context) =>
      ProviderScope.containerOf(context, listen: false)
          .read(showNSFWStateProvider);

  @override
  Widget buildWithShowNsfw(
    BuildContext context,
    Widget Function(BuildContext context, bool showNsfw) builder,
  ) {
    return Consumer(
      builder: (ctx, ref, _) =>
          builder(ctx, ref.watch(showNSFWStateProvider)),
    );
  }

  @override
  Widget buildWithEnabled(
    BuildContext context,
    Widget Function(
      BuildContext context,
      bool enabled,
      ValueChanged<bool> setEnabled,
    ) builder,
  ) {
    return Consumer(
      builder: (ctx, ref, _) {
        final on = !ref.watch(hideItemsStateProvider).contains(BooruStore.route);
        return builder(ctx, on, (v) => setBooruEnabled(ref, v));
      },
    );
  }

  @override
  Future<void> openSettings(BuildContext context) =>
      context.push('/booruSettings');
}

class _AppBooruVideo extends StatefulWidget {
  const _AppBooruVideo({
    super.key,
    required this.url,
    required this.headers,
    required this.active,
    required this.autoplay,
    this.onError,
  });

  final String url;
  final Map<String, String> headers;
  final bool active;
  final bool autoplay;
  final void Function(Object error)? onError;

  @override
  State<_AppBooruVideo> createState() => _AppBooruVideoState();
}

class _AppBooruVideoState extends State<_AppBooruVideo> {
  Player? _player;
  VideoController? _ctrl;
  String? _tempMediaFile;
  StreamSubscription<String>? _errorSub;

  @override
  void initState() {
    super.initState();
    if (widget.active) unawaited(_start());
  }

  Future<void> _start() async {
    if (_player != null) return;
    final p = Player();
    _player = p;
    _ctrl = VideoController(p);
    p.setPlaylistMode(PlaylistMode.single);
    _errorSub = p.stream.error.listen((e) {
      if (mounted) widget.onError?.call(e);
    });
    setState(() {});
    try {
      await _open(p);
    } catch (e) {
      if (mounted) widget.onError?.call(e);
    }
  }

  Future<void> _open(Player p) async {
    final resolved = await YomiPlayerNet.resolvePlayableSource(
      widget.url,
      isLocal: false,
    );
    if (!mounted) {
      _deleteTempFile(resolved.tempFilePath);
      return;
    }
    _tempMediaFile = resolved.tempFilePath;
    await p.open(
      playbackMedia(
        resolved.resource,
        isLocal: resolved.isLocal,
        httpHeaders: widget.headers,
      ),
      // swiped away while the address was being resolved: stay silent
      play: widget.autoplay && widget.active,
    );
  }

  void _deleteTempFile(String? path) {
    if (path == null) return;
    try {
      final f = File(path);
      if (f.existsSync()) f.deleteSync();
    } catch (_) {}
  }

  @override
  void didUpdateWidget(covariant _AppBooruVideo old) {
    super.didUpdateWidget(old);
    if (widget.active && _player == null) unawaited(_start());
    if (!widget.active) _player?.pause();
  }

  @override
  void dispose() {
    unawaited(_errorSub?.cancel());
    _player?.dispose();
    _deleteTempFile(_tempMediaFile);
    _tempMediaFile = null;
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final c = _ctrl;
    if (c == null) return const Center(child: CircularProgressIndicator());
    return Video(controller: c, controls: MaterialVideoControls);
  }
}

/// Wires the host app implementations for `yomihub_plugin_booru`.
/// Call once during startup before `runApp`.
void configureYomiBooruHost() {
  BooruHostRegistry.configure(const _AppBooruHost());
}
