import 'dart:io';

import 'package:path/path.dart' as p;
import 'package:yomihub_plugin_player/yomihub_plugin_player.dart';

export 'package:yomihub_plugin_player/yomihub_plugin_player.dart'
    show
        isDecoderFallbackNotice,
        isShaderFailureLog,
        isShaderFileError,
        repairedShaderScript,
        withNativeShaderLists,
        withRealShaderClear,
        withoutEmptyShaderList;

/// Repairs the mpv files already on the device. Best effort: the folder is in
/// shared storage and may not be writable.
Future<void> repairMpvConf(Directory mpvDirectory) async {
  await _rewrite(
    File(p.join(mpvDirectory.path, 'mpv.conf')),
    withoutEmptyShaderList,
  );
  await _rewrite(
    File(p.join(mpvDirectory.path, 'scripts', 'init_shader_functions.lua')),
    repairedShaderScript,
  );
}

Future<void> _rewrite(File file, String? Function(String) fix) async {
  try {
    if (!await file.exists()) return;
    final fixed = fix(await file.readAsString());
    if (fixed != null) await file.writeAsString(fixed, flush: true);
  } catch (_) {}
}
