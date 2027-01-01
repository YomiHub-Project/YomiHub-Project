import 'package:mangayomi/utils/log/logger.dart' as logger;
import 'package:mangayomi/yomihub/i18n/yomi_tr.dart' as i18n;
import 'package:mangayomi/yomihub/prefs/yomi_prefs.dart' as prefs;
import 'package:yomihub_plugin_vpn/yomihub_plugin_vpn.dart';

class _AppVpnCoreHost extends VpnCoreHost {
  const _AppVpnCoreHost();

  @override
  String translate(String vi, [Map<String, Object?>? args]) =>
      i18n.tr(vi, args);

  @override
  bool readAutoTorEnabled(String prefKey, {bool defaultValue = true}) =>
      !prefs.YomiPrefs.isOpen ||
      prefs.YomiPrefs.get<bool>(prefKey, defaultValue);

  @override
  void logInfo(String message) {
    logger.AppLogger.log(message, logLevel: logger.LogLevel.info);
  }
}

/// Wires the host app implementations for `yomihub_plugin_vpn`.
/// Call once during startup before `runApp` (and before `YomiVpnService.init`).
void configureYomiVpnCoreHost() {
  VpnCoreHostRegistry.configure(const _AppVpnCoreHost());
}
