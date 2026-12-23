import 'dart:io';

import 'package:path/path.dart' as p;

final _emptyShaders = RegExp(
  '^[ \\t]*glsl-shaders?[ \\t]*=[ \\t]*(?:""|\'\')?[ \\t]*(?:#.*)?\$',
);
final _anyShaders = RegExp(r'^[ \t]*glsl-shaders?(?:-[a-z]+)?[ \t]*=');

/// 0.7.4: the mpv.conf shipped until 0.7.3.1 held only `glsl-shaders=""`. With
/// that line the video is black on a Note 9 (sound still plays), while the same
/// episode shows with the line removed.
///
/// Returns [conf] with empty `glsl-shaders` lines commented out, or null when
/// there is nothing to change. A file that also names real shaders is left
/// alone: there an empty line may be a deliberate reset.
String? withoutEmptyShaderList(String conf) {
  final lines = conf.split('\n');
  var changed = false;
  for (var i = 0; i < lines.length; i++) {
    final line = lines[i].replaceAll('\r', '');
    if (_emptyShaders.hasMatch(line)) {
      lines[i] = '# ${lines[i]}';
      changed = true;
    } else if (_anyShaders.hasMatch(line)) {
      return null;
    }
  }
  return changed ? lines.join('\n') : null;
}

/// Repairs the mpv.conf already on the device. Best effort: the folder is in
/// shared storage and may not be writable.
Future<void> repairMpvConf(Directory mpvDirectory) async {
  try {
    final file = File(p.join(mpvDirectory.path, 'mpv.conf'));
    if (!await file.exists()) return;
    final fixed = withoutEmptyShaderList(await file.readAsString());
    if (fixed != null) await file.writeAsString(fixed, flush: true);
  } catch (_) {}
}
