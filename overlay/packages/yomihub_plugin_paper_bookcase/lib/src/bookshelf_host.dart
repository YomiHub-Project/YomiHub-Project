import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:hive/hive.dart';

/// Log levels accepted by [BookshelfHost.log] so the bookshelf plugin does not
/// import `package:mangayomi/utils/log/logger.dart`.
enum BookshelfLogLevel { debug, info, warning, error }

/// Small host interface injected by the app at startup so the bookshelf plugin
/// (`yomihub_plugin_paper_bookcase`) never imports `package:mangayomi/...`.
///
/// The app dependencies covered are:
/// 1. `tr` + `BookshelfHostRegistry.current.localeVersion` -> [translate], [localeVersion]
/// 2. `AppLogger` -> [log]
/// 3. `shareOrCopy` -> [shareFile]
/// 4. `cachedNetworkImage` -> [buildCachedNetworkImage]
/// 5. `YomiHive.open` -> [openHiveBox]
/// 6. `YhBottomAction` -> [buildBottomAction]
/// 7. `Mv2FloatingNavScope.enabledOf` -> [isFloatingNavEnabled]
///
/// The on/off switch stays in the app (`bookshelf_setting_tile.dart`).
abstract class BookshelfHost {
  const BookshelfHost();

  /// Translates Vietnamese UI text [vi] with optional `{name}` placeholders.
  String translate(String vi, [Map<String, Object?>? args]);

  /// Notifies UI widgets when the active app language changes.
  Listenable get localeVersion;

  /// Writes a diagnostic/error message to the host app logger.
  void log(String message, {BookshelfLogLevel level = BookshelfLogLevel.info});

  /// Shares a local file (or copies its path where sharing is unavailable).
  Future<void> shareFile(
    String path, {
    String? mimeType,
    String? text,
    String? fallbackName,
  });

  /// Renders a cached network image with fallback [errorWidget].
  Widget buildCachedNetworkImage({
    required String imageUrl,
    double? width,
    double? height,
    BoxFit? fit,
    required Widget errorWidget,
  });

  /// Opens (or returns the already-open) untyped Hive box [name] inside the
  /// host app's initialized Hive directory.
  Future<Box<dynamic>> openHiveBox(String name);

  /// Wraps the primary bottom action button of list screens in its own strip.
  Widget buildBottomAction({required Widget child});

  /// Returns true when the floating bottom navigation shell is active.
  bool isFloatingNavEnabled(BuildContext context);

}

class _DefaultBookshelfHost extends BookshelfHost {
  const _DefaultBookshelfHost();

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
  void log(
    String message, {
    BookshelfLogLevel level = BookshelfLogLevel.info,
  }) {}

  @override
  Future<void> shareFile(
    String path, {
    String? mimeType,
    String? text,
    String? fallbackName,
  }) async {}

  @override
  Widget buildCachedNetworkImage({
    required String imageUrl,
    double? width,
    double? height,
    BoxFit? fit,
    required Widget errorWidget,
  }) {
    return Image.network(
      imageUrl,
      width: width,
      height: height,
      fit: fit,
      errorBuilder: (_, _, _) => errorWidget,
    );
  }

  @override
  Future<Box<dynamic>> openHiveBox(String name) => Hive.openBox(name);

  @override
  Widget buildBottomAction({required Widget child}) => SafeArea(
    top: false,
    child: Padding(
      padding: const EdgeInsets.fromLTRB(16, 6, 16, 10),
      child: Align(
        alignment: AlignmentDirectional.centerEnd,
        heightFactor: 1,
        child: child,
      ),
    ),
  );

  @override
  bool isFloatingNavEnabled(BuildContext context) => false;

}

/// Global holder configured once during host app startup (`main.dart`).
class BookshelfHostRegistry {
  BookshelfHostRegistry._();

  static BookshelfHost _current = const _DefaultBookshelfHost();

  static BookshelfHost get current => _current;

  static void configure(BookshelfHost host) {
    _current = host;
  }

  @visibleForTesting
  static void reset() {
    _current = const _DefaultBookshelfHost();
  }
}

/// The app's translation of a Vietnamese text.
String tr(String vi, [Map<String, Object?>? args]) =>
    BookshelfHostRegistry.current.translate(vi, args);
