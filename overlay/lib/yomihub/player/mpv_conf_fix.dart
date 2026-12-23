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

/// "Clear GLSL shaders" in the script shipped until 0.7.3.1 set the list to
/// "", which mpv keeps as one empty entry: the picture stayed black. `clr`
/// really empties it. Returns null when there is nothing to change.
String? withRealShaderClear(String script) {
  const old = 'mp.set_property("glsl-shaders", "")';
  if (!script.contains(old)) return null;
  return script.replaceAll(
    old,
    'mp.commandv("change-list", "glsl-shaders", "clr", "")',
  );
}

/// mpv's message when the GPU could not run the selected shader (Mali-G72 on
/// the Note 9): the video is black from then on.
bool isShaderFailureLog(String text) => text.contains('OUT_OF_MEMORY');

/// Repairs the mpv files already on the device. Best effort: the folder is in
/// shared storage and may not be writable.
Future<void> repairMpvConf(Directory mpvDirectory) async {
  await _rewrite(
    File(p.join(mpvDirectory.path, 'mpv.conf')),
    withoutEmptyShaderList,
  );
  await _rewrite(
    File(p.join(mpvDirectory.path, 'scripts', 'init_shader_functions.lua')),
    withRealShaderClear,
  );
}

Future<void> _rewrite(File file, String? Function(String) fix) async {
  try {
    if (!await file.exists()) return;
    final fixed = fix(await file.readAsString());
    if (fixed != null) await file.writeAsString(fixed, flush: true);
  } catch (_) {}
}
