import 'package:flutter/widgets.dart';
import 'package:hive/hive.dart';
import 'package:mangayomi/utils/cached_network.dart';
import 'package:mangayomi/utils/log/logger.dart';
import 'package:mangayomi/utils/share.dart';
import 'package:mangayomi/yomihub/i18n/yomi_tr.dart';
import 'package:mangayomi/yomihub/prefs/yomi_hive.dart';
import 'package:mangayomi/yomihub/ui/mangayomi_v2/mv2_nav_shell.dart';
import 'package:mangayomi/yomihub/ui/yh_bottom_action.dart';
import 'package:share_plus/share_plus.dart';
import 'package:yomihub_plugin_paper_bookcase/yomihub_plugin_paper_bookcase.dart';

class _AppBookshelfHost extends BookshelfHost {
  const _AppBookshelfHost();

  @override
  String translate(String vi, [Map<String, Object?>? args]) => tr(vi, args);

  @override
  Listenable get localeVersion => YomiTr.version;

  @override
  void log(String message, {BookshelfLogLevel level = BookshelfLogLevel.info}) {
    final mapped = switch (level) {
      BookshelfLogLevel.debug => LogLevel.debug,
      BookshelfLogLevel.info => LogLevel.info,
      BookshelfLogLevel.warning => LogLevel.warning,
      BookshelfLogLevel.error => LogLevel.error,
    };
    AppLogger.log(message, logLevel: mapped);
  }

  @override
  Future<void> shareFile(
    String path, {
    String? mimeType,
    String? text,
    String? fallbackName,
  }) {
    return shareOrCopy(
      ShareParams(
        files: [XFile(path, mimeType: mimeType)],
        text: text,
      ),
      fallbackName: fallbackName,
    );
  }

  @override
  Widget buildCachedNetworkImage({
    required String imageUrl,
    double? width,
    double? height,
    BoxFit? fit,
    required Widget errorWidget,
  }) {
    return cachedNetworkImage(
      imageUrl: imageUrl,
      width: width,
      height: height,
      fit: fit,
      errorWidget: errorWidget,
    );
  }

  @override
  Future<Box<dynamic>> openHiveBox(String name) => YomiHive.open(name);

  @override
  Widget buildBottomAction({required Widget child}) =>
      YhBottomAction(child: child);

  @override
  bool isFloatingNavEnabled(BuildContext context) =>
      Mv2FloatingNavScope.enabledOf(context);

}

/// Wires the host app implementations for `yomihub_plugin_paper_bookcase`.
/// Call once during startup before `runApp`.
void configureYomiBookshelfHost() {
  BookshelfHostRegistry.configure(const _AppBookshelfHost());
}
