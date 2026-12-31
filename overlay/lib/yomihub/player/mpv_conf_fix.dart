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

final _shaderString = RegExp(
  r'mp\.set_property\("glsl-shaders", "([^"]*\.glsl[^"]*)"\)',
);

/// The script shipped until 0.7.3.1 joined the files with ";", which only
/// Windows splits: elsewhere mpv looked for one file with that whole name and
/// no multi-file shader (Anime4K, Luma) ever loaded. A native list works on
/// every system. Returns null when there is nothing to change.
String? withNativeShaderLists(String script) {
  if (!_shaderString.hasMatch(script)) return null;
  return script.replaceAllMapped(_shaderString, (m) {
    final files = m[1]!.split(';').where((f) => f.isNotEmpty);
    return 'mp.set_property_native("glsl-shaders", '
        '{${files.map((f) => '"$f"').join(', ')}})';
  });
}

/// Both script repairs in one pass.
String? repairedShaderScript(String script) {
  final cleared = withRealShaderClear(script);
  return withNativeShaderLists(cleared ?? script) ?? cleared;
}

/// 0.7.6 (log Xiaomi, 6 times): mpv says this when the hardware decoder will
/// not open and then goes on with the software one by itself: the film plays.
/// It was logged as a film that failed and could change the server for nothing.
/// When no decoder is left mpv says "Failed to initialize a decoder" instead.
bool isDecoderFallbackNotice(String message) =>
    message.trim().toLowerCase().startsWith('could not open codec');

/// True for an mpv error about a shader file, not about the video.
bool isShaderFileError(String message) =>
    message.toLowerCase().contains('.glsl');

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
