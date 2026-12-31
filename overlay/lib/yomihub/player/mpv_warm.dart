import 'dart:io';
import 'dart:isolate';

DateTime? _last;

/// Reads the film library (114 MB) into Windows' file cache away from the UI.
///
/// The first film of a session makes Windows read it from the disk while the
/// window waits: 7 to 19 seconds on a busy hard disk. Called while the servers
/// are being looked up, when the viewer waits anyway.
Future<void> warmMpv() async {
  if (!Platform.isWindows) return;
  final now = DateTime.now();
  final last = _last;
  if (last != null && now.difference(last) < const Duration(minutes: 10)) {
    return;
  }
  _last = now;
  final dir = File(Platform.resolvedExecutable).parent.path;
  try {
    await Isolate.run(() => readThrough([
          for (final n in const [
            'libmpv-2.dll',
            'libGLESv2.dll',
            'libEGL.dll',
            'd3dcompiler_47.dll',
          ])
            '$dir\\$n',
        ]));
  } catch (_) {
    // only a head start: the player opens the files itself
  }
}

/// Reads every existing file to its end and returns the number of bytes.
int readThrough(List<String> paths) {
  var total = 0;
  for (final p in paths) {
    final f = File(p);
    if (!f.existsSync()) continue;
    try {
      final r = f.openSync();
      try {
        while (true) {
          final n = r.readSync(1 << 20).length;
          if (n == 0) break;
          total += n;
        }
      } finally {
        r.closeSync();
      }
    } catch (_) {
      // one locked file must not keep the others cold
    }
  }
  return total;
}
