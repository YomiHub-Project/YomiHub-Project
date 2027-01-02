import 'package:flutter/widgets.dart';

/// Abstraction over the embedded WebView controller so
/// `yomihub_plugin_play_books` never depends on `flutter_inappwebview`
/// (a git dependency in the host app) directly.
abstract class PlayBooksWebViewController {
  /// Loads [url] in the embedded WebView.
  Future<void> loadUrl(String url);

  /// Reloads the current page.
  Future<void> reload();

  /// Checks whether the WebView can navigate back without throwing when closed.
  Future<bool> safeCanGoBack();

  /// Navigates back safely, ignoring errors if the WebView is already disposed.
  Future<void> safeGoBack();

  /// Returns the currently loaded URL, if any.
  Future<Uri?> getUrl();

  /// Switches between desktop and recommended mobile content mode.
  Future<void> setDesktopMode({
    required bool desktop,
    required String userAgent,
  });
}

/// Host interface injected by the app at startup so `yomihub_plugin_play_books`
/// never imports the host app package directly.
abstract class PlayBooksHost {
  const PlayBooksHost();

  /// Translates Vietnamese UI text [vi] with optional `{name}` placeholders.
  String translate(String vi, [Map<String, Object?>? args]);

  /// True on the Android TV build or a detected TV device (`kIsTvBuild || isTv`).
  bool get isTv;

  /// Reads a value from `yomihub_prefs` under [key], falling back to [def].
  T getPref<T>(String key, T def);

  /// Writes [value] to `yomihub_prefs` under [key] (deletes when null).
  Future<void> setPref(String key, Object? value);

  /// Builds a subtree that rebuilds whenever Play Books enabled state changes.
  Widget buildWithEnabled(
    BuildContext context,
    Widget Function(
      BuildContext context,
      bool enabled,
      ValueChanged<bool> setEnabled,
    ) builder,
  );

  /// Opens the Google Play Books settings screen via the host app router.
  Future<void> openSettings(BuildContext context);

  /// Builds the embedded WebView used by `PlayBooksScreen`.
  Widget buildWebView({
    required String initialUrl,
    required bool desktopMode,
    required String desktopUserAgent,
    required void Function(PlayBooksWebViewController controller) onCreated,
    required void Function(double progress) onProgressChanged,
    required Future<bool> Function(Uri uri) allowNavigation,
    required Future<void> Function(Uri? uri) onLoadStop,
  });
}

class _DefaultPlayBooksHost extends PlayBooksHost {
  const _DefaultPlayBooksHost();

  @override
  String translate(String vi, [Map<String, Object?>? args]) {
    var s = vi;
    if (args != null) {
      args.forEach((k, v) => s = s.replaceAll('{$k}', '$v'));
    }
    return s;
  }

  @override
  bool get isTv => false;

  @override
  T getPref<T>(String key, T def) => def;

  @override
  Future<void> setPref(String key, Object? value) async {}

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

  @override
  Widget buildWebView({
    required String initialUrl,
    required bool desktopMode,
    required String desktopUserAgent,
    required void Function(PlayBooksWebViewController controller) onCreated,
    required void Function(double progress) onProgressChanged,
    required Future<bool> Function(Uri uri) allowNavigation,
    required Future<void> Function(Uri? uri) onLoadStop,
  }) {
    return const SizedBox.shrink();
  }
}

/// Global holder configured once during host app startup (`main.dart`).
class PlayBooksHostRegistry {
  PlayBooksHostRegistry._();

  static PlayBooksHost _current = const _DefaultPlayBooksHost();

  static PlayBooksHost get current => _current;

  static void configure(PlayBooksHost host) {
    _current = host;
  }

  @visibleForTesting
  static void reset() {
    _current = const _DefaultPlayBooksHost();
  }
}

/// The app's translation of a Vietnamese text.
String tr(String vi, [Map<String, Object?>? args]) =>
    PlayBooksHostRegistry.current.translate(vi, args);
