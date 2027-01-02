import 'package:mangayomi/utils/log/logger.dart' as logger;
import 'package:yomihub_plugin_filters/yomihub_plugin_filters.dart';

class _AppFiltersCoreHost extends FiltersCoreHost {
  const _AppFiltersCoreHost();

  @override
  void logWarningOnce(String key, String message) {
    logger.AppLogger.logOnce(key, message, logLevel: logger.LogLevel.warning);
  }
}

/// Wires the host app implementations for `yomihub_plugin_filters`.
/// Call once during startup before `runApp`.
void configureYomiFiltersCoreHost() {
  FiltersCoreHostRegistry.configure(const _AppFiltersCoreHost());
}
