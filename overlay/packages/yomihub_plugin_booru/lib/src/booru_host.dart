import 'dart:io';

import 'package:flutter/widgets.dart';
import 'package:hive/hive.dart';
import 'package:http/http.dart' as http;

/// Log levels accepted by [BooruHost.log] so the Booru plugin does not import
/// the host app logger directly.
enum BooruLogLevel { debug, info, warning, error }

/// Host interface injected by the app at startup so `yomihub_plugin_booru`
/// never imports the host app package directly.
abstract class BooruHost {
  const BooruHost();

  /// Translates Vietnamese UI text [vi] with optional `{name}` placeholders.
  String translate(String vi, [Map<String, Object?>? args]);

  /// Notifies UI widgets when the active app language changes.
  Listenable get localeVersion;

  /// Writes a diagnostic/error message to the host app logger.
  void log(String message, {BooruLogLevel level = BooruLogLevel.info});

  /// Opens (or returns the already-open) untyped Hive box [name] inside the
  /// host app's initialized Hive directory.
  Future<Box<dynamic>> openHiveBox(String name);

  /// Returns the host app's download root directory, or null if unavailable.
  Future<Directory?> getDownloadRoot();

  /// Creates an HTTP client wired to the host app's VPN/DNS/proxy/DoH stack.
  http.Client createHttpClient({String? siteId, String? baseUrl});

  /// Renders a cached network image with fallback [errorWidget].
  Widget buildCachedNetworkImage({
    required String imageUrl,
    Map<String, String>? headers,
    double? width,
    double? height,
    BoxFit? fit,
    required Widget errorWidget,
  });

  /// Returns a full-resolution cached network [ImageProvider] for the viewer.
  ImageProvider<Object> buildNetworkImageProvider(
    String url, {
    Map<String, String>? headers,
  });

  /// Runs the host app's interactive/headless Cloudflare challenge solver.
  Future<bool> solveCloudflare(String url);

  /// Classifies whether [error] is a transient network/DNS/proxy error.
  bool isNetworkError(Object error);

  /// Returns a localized troubleshooting hint for [error], if available.
  String? errorHint(Object error);

  /// Formats [error] into a concise single-line message (without stack dumps).
  String shortError(Object error);

  /// Displays a notification message via the host app notification center.
  void toast(String text);

  /// Returns true when [count] tabs need a horizontally scrollable tab bar.
  bool shouldScrollTabs(BuildContext context, int count);

  /// Builds a video player widget for video posts (handles playable source
  /// resolution and platform media playback in the host app).
  Widget buildVideoPlayer({
    Key? key,
    required String url,
    required Map<String, String> headers,
    required bool active,
    required bool autoplay,
    void Function(Object error)? onError,
  });

  /// Reads the current NSFW display setting without subscribing.
  bool readShowNsfw(BuildContext context);

  /// Builds a subtree that rebuilds whenever the host NSFW setting changes.
  Widget buildWithShowNsfw(
    BuildContext context,
    Widget Function(BuildContext context, bool showNsfw) builder,
  );

  /// Builds a subtree that rebuilds whenever Booru enabled state changes.
  Widget buildWithEnabled(
    BuildContext context,
    Widget Function(
      BuildContext context,
      bool enabled,
      ValueChanged<bool> setEnabled,
    ) builder,
  );

  /// Opens the Booru App settings screen via the host app router.
  Future<void> openSettings(BuildContext context);
}

class _DefaultBooruHost extends BooruHost {
  const _DefaultBooruHost();

  static final ValueNotifier<int> _defaultLocaleVersion = ValueNotifier<int>(0);

  @override
  String translate(String vi, [Map<String, Object?>? args]) {
    var s = vi;
    if (args != null) {
      args.forEach((k, v) => s = s.replaceAll('{$k}', '$v'));
    }
    return s;
  }

  @override
  Listenable get localeVersion => _defaultLocaleVersion;

  @override
  void log(String message, {BooruLogLevel level = BooruLogLevel.info}) {}

  @override
  Future<Box<dynamic>> openHiveBox(String name) => Hive.openBox(name);

  @override
  Future<Directory?> getDownloadRoot() async => null;

  @override
  http.Client createHttpClient({String? siteId, String? baseUrl}) =>
      http.Client();

  @override
  Widget buildCachedNetworkImage({
    required String imageUrl,
    Map<String, String>? headers,
    double? width,
    double? height,
    BoxFit? fit,
    required Widget errorWidget,
  }) {
    return Image.network(
      imageUrl,
      headers: headers,
      width: width,
      height: height,
      fit: fit,
      errorBuilder: (_, _, _) => errorWidget,
    );
  }

  @override
  ImageProvider<Object> buildNetworkImageProvider(
    String url, {
    Map<String, String>? headers,
  }) {
    return NetworkImage(url, headers: headers);
  }

  @override
  Future<bool> solveCloudflare(String url) async => false;

  @override
  bool isNetworkError(Object error) => false;

  @override
  String? errorHint(Object error) => null;

  @override
  String shortError(Object error) => '$error';

  @override
  void toast(String text) {}

  @override
  bool shouldScrollTabs(BuildContext context, int count) =>
      count > 1 &&
      MediaQuery.sizeOf(context).width / count <
          MediaQuery.textScalerOf(context).scale(150);

  @override
  Widget buildVideoPlayer({
    Key? key,
    required String url,
    required Map<String, String> headers,
    required bool active,
    required bool autoplay,
    void Function(Object error)? onError,
  }) {
    return SizedBox.shrink(key: key);
  }

  @override
  bool readShowNsfw(BuildContext context) => false;

  @override
  Widget buildWithShowNsfw(
    BuildContext context,
    Widget Function(BuildContext context, bool showNsfw) builder,
  ) {
    return builder(context, false);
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
    return builder(context, true, (_) {});
  }

  @override
  Future<void> openSettings(BuildContext context) async {}
}

/// Global holder configured once during host app startup (`main.dart`).
class BooruHostRegistry {
  BooruHostRegistry._();

  static BooruHost _current = const _DefaultBooruHost();

  static BooruHost get current => _current;

  static void configure(BooruHost host) {
    _current = host;
  }

  @visibleForTesting
  static void reset() {
    _current = const _DefaultBooruHost();
  }
}

/// The app's translation of a Vietnamese text.
String tr(String vi, [Map<String, Object?>? args]) =>
    BooruHostRegistry.current.translate(vi, args);
