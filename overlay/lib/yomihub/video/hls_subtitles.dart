// YomiHub 0.7.7: subtitles that an HLS master playlist lists itself. The
// player showed them, a downloaded film came without.
import 'package:mangayomi/services/download_manager/m3u8/m3u8_downloader.dart'
    show resolveM3u8Reference;
import 'package:mangayomi/yomihub/player/film_language.dart';
import 'package:mangayomi/yomihub/video/hls_media.dart' show hlsAttributes;

/// Name and address of each subtitle list. "Forced" ones only translate signs.
/// [variantUrl]: the picture quality in use; only its group is taken, each
/// quality may list the same languages again.
List<({String label, String url})> hlsSubtitles(
  String masterUrl,
  String body, {
  String? variantUrl,
}) {
  final out = <({String label, String url})>[];
  String? group;
  Map<String, String>? pending;
  for (final raw in body.split('\n')) {
    final line = raw.trim();
    if (line.startsWith('#EXT-X-STREAM-INF:')) {
      pending = hlsAttributes(line);
    } else if (pending != null && line.isNotEmpty && !line.startsWith('#')) {
      if (resolveM3u8Reference(masterUrl, line) == variantUrl) {
        group ??= pending['SUBTITLES'];
      }
      pending = null;
    }
  }
  final seen = <String>{};
  for (final raw in body.split('\n')) {
    final line = raw.trim();
    if (!line.startsWith('#EXT-X-MEDIA:')) continue;
    final a = hlsAttributes(line);
    final uri = a['URI'] ?? '';
    if (a['TYPE'] != 'SUBTITLES' || uri.isEmpty || a['FORCED'] == 'YES') {
      continue;
    }
    if (group != null && a['GROUP-ID'] != group) continue;
    final url = resolveM3u8Reference(masterUrl, uri);
    if (!seen.add(url)) continue;
    final name = (a['NAME'] ?? '').trim(), code = (a['LANGUAGE'] ?? '').trim();
    out.add((
      label: name.isEmpty
          ? code
          : code.isEmpty || languageInLabel(name) != null
          ? name
          : '$name ($code)',
      url: url,
    ));
  }
  return out;
}

const _wrap = 1 << 33;
final _map = RegExp(r'X-TIMESTAMP-MAP=(.*)');
final _time = RegExp(r'(?:(\d+):)?(\d{2}):(\d{2})[.,](\d{3})');

int _ms(Match m) =>
    (int.parse(m[1] ?? '0') * 3600 + int.parse(m[2]!) * 60 + int.parse(m[3]!)) *
        1000 +
    int.parse(m[4]!);

String _clock(int ms) {
  String two(int n) => '$n'.padLeft(2, '0');
  final s = ms ~/ 1000;
  return '${two(s ~/ 3600)}:${two(s ~/ 60 % 60)}:${two(s % 60)}.'
      '${'${ms % 1000}'.padLeft(3, '0')}';
}

/// One WebVTT file out of the parts of a list. Each part may count its time
/// from its own start; a line that runs across two parts is in both.
String joinWebVtt(Iterable<String> parts) {
  final out = StringBuffer('WEBVTT\n\n');
  final seen = <String>{};
  int? first;
  var shift = 0;
  for (final part in parts) {
    final text = part.replaceAll('\r\n', '\n').replaceAll('\r', '\n');
    final map = _map.firstMatch(text)?[1];
    // A part that does not say where it starts goes on like the one before.
    if (map != null) {
      final ticks = RegExp(r'MPEGTS:(\d+)').firstMatch(map);
      final local = RegExp(r'LOCAL:(\S+)').firstMatch(map);
      final at = local == null ? null : _time.firstMatch(local[1]!);
      final from =
          int.parse(ticks?[1] ?? '0') - (at == null ? 0 : _ms(at)) * 90;
      // The counter has 33 bits: after about 26.5 hours it starts again at 0.
      var ahead = (from - (first ??= from)) % _wrap;
      if (ahead > _wrap ~/ 2) ahead -= _wrap;
      shift = ahead ~/ 90;
    }
    for (final block in text.split(RegExp(r'\n{2,}'))) {
      final lines = block.trim().split('\n');
      final i = lines.indexWhere((l) => l.contains('-->'));
      if (i < 0) {
        if (lines.first.startsWith('STYLE') && seen.add(block.trim())) {
          out.write('${block.trim()}\n\n');
        }
        continue;
      }
      final cue = [
        lines[i].replaceAllMapped(_time, (m) {
          final ms = _ms(m) + shift;
          return _clock(ms < 0 ? 0 : ms);
        }),
        ...lines.skip(i + 1),
      ].join('\n');
      if (seen.add(cue)) out.write('$cue\n\n');
    }
  }
  return out.toString();
}
