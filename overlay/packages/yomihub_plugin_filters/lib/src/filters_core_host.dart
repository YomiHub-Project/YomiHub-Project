/// Host interface injected by the app at startup so `yomihub_plugin_filters`
/// never imports the host app package directly.
abstract class FiltersCoreHost {
  const FiltersCoreHost();

  /// Logs a deduplicated warning message to the host app logger.
  void logWarningOnce(String key, String message);
}

class _DefaultFiltersCoreHost extends FiltersCoreHost {
  const _DefaultFiltersCoreHost();

  @override
  void logWarningOnce(String key, String message) {}
}

/// Global holder configured once during host app startup (`main.dart`).
class FiltersCoreHostRegistry {
  FiltersCoreHostRegistry._();

  static FiltersCoreHost _current = const _DefaultFiltersCoreHost();

  static FiltersCoreHost get current => _current;

  static void configure(FiltersCoreHost host) {
    _current = host;
  }

  /// Restores the default no-op host (intended for unit tests).
  static void reset() {
    _current = const _DefaultFiltersCoreHost();
  }
}
