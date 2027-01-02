/// Host interface injected by the app at startup so `yomihub_plugin_vpn`
/// never imports the host app package directly.
abstract class VpnCoreHost {
  const VpnCoreHost();

  /// Translates Vietnamese text [vi] with optional `{name}` placeholders.
  String translate(String vi, [Map<String, Object?>? args]);

  /// Reads the `autoTorOnBlock` preference (returns [defaultValue] when
  /// preferences are not open, e.g. in worker isolates or unit tests).
  bool readAutoTorEnabled(String prefKey, {bool defaultValue = true});

  /// Writes an informational message to the host app logger.
  void logInfo(String message);
}

class _DefaultVpnCoreHost extends VpnCoreHost {
  const _DefaultVpnCoreHost();

  @override
  String translate(String vi, [Map<String, Object?>? args]) {
    var s = vi;
    if (args != null) {
      args.forEach((k, v) => s = s.replaceAll('{$k}', '$v'));
    }
    return s;
  }

  @override
  bool readAutoTorEnabled(String prefKey, {bool defaultValue = true}) =>
      defaultValue;

  @override
  void logInfo(String message) {}
}

/// Global holder configured once during host app startup (`main.dart`).
class VpnCoreHostRegistry {
  VpnCoreHostRegistry._();

  static VpnCoreHost _current = const _DefaultVpnCoreHost();

  static VpnCoreHost get current => _current;

  static void configure(VpnCoreHost host) {
    _current = host;
  }

  /// Restores the default no-op host (intended for unit tests).
  static void reset() {
    _current = const _DefaultVpnCoreHost();
  }
}

/// The app's translation of a Vietnamese text.
String tr(String vi, [Map<String, Object?>? args]) =>
    VpnCoreHostRegistry.current.translate(vi, args);
