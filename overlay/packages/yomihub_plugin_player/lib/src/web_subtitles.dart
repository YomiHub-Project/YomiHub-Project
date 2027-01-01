/// YomiHub 0.7.6 – Nhóm U: pure-Dart parser and timeline lookup for external
/// subtitles (SRT, WebVTT, ASS/SSA).
///
/// No Flutter imports: safe to import from both runtime code and pure Dart /
/// Flutter unit tests.
library;

/// A single subtitle cue active on the half-open interval `[from, to)`.
class YhCue {
  final Duration from;
  final Duration to;
  final List<String> lines;

  const YhCue(this.from, this.to, this.lines);

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    if (other is! YhCue || other.from != from || other.to != to) return false;
    if (other.lines.length != lines.length) return false;
    for (var i = 0; i < lines.length; i++) {
      if (other.lines[i] != lines[i]) return false;
    }
    return true;
  }

  @override
  int get hashCode => Object.hash(from, to, Object.hashAll(lines));

  @override
  String toString() => 'YhCue($from -> $to, $lines)';
}

enum _SubtitleFormat { srt, vtt, ass }

final _blankLineSplit = RegExp(r'\n(?:[ \t]*\n)+');
final _srtTimingLine = RegExp(
  r'^\s*(\d{1,}):([0-5]\d):([0-5]\d)[.,](\d{1,3})\s*-->\s*(\d{1,}):([0-5]\d):([0-5]\d)[.,](\d{1,3})(?:\s.*)?$',
);
final _vttTimingLine = RegExp(
  r'^\s*(?:(\d{1,}):)?([0-5]\d):([0-5]\d)\.(\d{1,3})\s*-->\s*(?:(\d{1,}):)?([0-5]\d):([0-5]\d)\.(\d{1,3})(?:\s.*)?$',
);
final _assTimestamp = RegExp(r'^(\d{1,}):([0-5]\d):([0-5]\d)\.(\d{1,3})$');
final _assOverrideAll = RegExp(r'\{[^}]*\}');
final _assOverrideSlash = RegExp(r'\{\\[^}]*\}');
final _assLineBreakOrSpace = RegExp(r'\\([Nnh])');
final _brTag = RegExp(r'<br\s*/?>', caseSensitive: false);
final _vttTimestampTag = RegExp(r'<\d{1,2}:\d{2}(?::\d{2})?\.\d{1,3}>');
final _markupTag = RegExp(r'</?[a-zA-Z][a-zA-Z0-9._-]*(?:\s[^<>]*)?/?>');
final _htmlEntity = RegExp(
  r'&(?:amp|lt|gt|quot|apos|nbsp|#\d+|#[xX][0-9a-fA-F]+);',
);

/// Parses [text] into sorted [YhCue] entries, auto-detecting SRT, WebVTT, and
/// ASS/SSA.
///
/// Malformed blocks/lines, empty cues, and cues with `to <= from` are skipped
/// without throwing. Output is sorted by `from` ascending (then `to` ascending,
/// preserving original input order on exact ties).
List<YhCue> parseSubtitles(String text) {
  if (text.isEmpty) return <YhCue>[];

  var normalized = text;
  while (normalized.startsWith('\uFEFF')) {
    normalized = normalized.substring(1);
  }
  normalized = normalized.replaceAll('\r\n', '\n').replaceAll('\r', '\n');
  if (normalized.trim().isEmpty) return <YhCue>[];

  final format = _detectFormat(normalized);
  final rawCues = switch (format) {
    _SubtitleFormat.ass => _parseAss(normalized),
    _SubtitleFormat.vtt => _parseBlockCues(normalized, isVtt: true),
    _SubtitleFormat.srt => _parseBlockCues(normalized, isVtt: false),
  };

  if (rawCues.length <= 1) return rawCues;

  final indexed = <(int, YhCue)>[
    for (var i = 0; i < rawCues.length; i++) (i, rawCues[i]),
  ];
  indexed.sort((a, b) {
    final byFrom = a.$2.from.compareTo(b.$2.from);
    if (byFrom != 0) return byFrom;
    final byTo = a.$2.to.compareTo(b.$2.to);
    if (byTo != 0) return byTo;
    return a.$1.compareTo(b.$1);
  });
  return <YhCue>[for (final entry in indexed) entry.$2];
}

/// Returns all lines from cues active at video [position] within sorted [cues].
///
/// Uses mpv's documented `sub-delay` and `sub-speed` convention from
/// `https://mpv.io/manual/stable/#subtitles` (section "Subtitles"):
/// - `--sub-speed=<0.1-10.0>`: "Multiply the subtitle event timestamps with the
///   given value."
/// - `--sub-delay=<sec>`: "Delays primary subtitles by `<sec>` seconds. Can be
///   negative."
///
/// So a subtitle event timestamp `t_cue` is displayed at playback time:
/// `t_display = t_cue * speed + delay`, and at video [position] the active cue
/// timeline position is:
/// `t_cue = (position - delay) / speed`.
///
/// Invalid [speed] values (`NaN`, infinite, or `<= 0`) fall back to `1.0`.
/// Boundary rule: cue is active when `from <= t_cue < to`.
///
/// Uses binary search for the upper bound of `from <= t_cue`, then walks
/// backward so earlier long cues overlapping [position] are all returned in
/// ascending `from` order. Worst-case complexity is `O(N)` when many earlier
/// cues overlap or span long ranges; typical short-cue lookup is fast.
List<String> cuesAt(
  List<YhCue> cues,
  Duration position, {
  Duration delay = Duration.zero,
  double speed = 1.0,
}) {
  if (cues.isEmpty) return const <String>[];
  final effectiveSpeed =
      (speed.isNaN || speed.isInfinite || speed <= 0) ? 1.0 : speed;
  final effectiveUs =
      (position.inMicroseconds - delay.inMicroseconds) / effectiveSpeed;
  if (effectiveUs < 0) return const <String>[];

  // Binary search for the first index where `cues[i].from > effectiveUs`.
  var lo = 0;
  var hi = cues.length;
  while (lo < hi) {
    final mid = lo + ((hi - lo) >> 1);
    if (cues[mid].from.inMicroseconds <= effectiveUs) {
      lo = mid + 1;
    } else {
      hi = mid;
    }
  }

  final matched = <YhCue>[];
  for (var i = lo - 1; i >= 0; i--) {
    final cue = cues[i];
    if (cue.from.inMicroseconds <= effectiveUs &&
        effectiveUs < cue.to.inMicroseconds) {
      matched.add(cue);
    }
  }
  if (matched.isEmpty) return const <String>[];

  final lines = <String>[];
  for (var i = matched.length - 1; i >= 0; i--) {
    lines.addAll(matched[i].lines);
  }
  return lines;
}

_SubtitleFormat _detectFormat(String normalized) {
  final lines = normalized.split('\n');
  String? firstNonEmpty;
  var hasAssSection = false;
  var hasEventsSection = false;
  var hasAssEventLine = false;

  for (final line in lines) {
    final trimmed = line.trim();
    if (trimmed.isEmpty) continue;
    firstNonEmpty ??= trimmed;
    final lower = trimmed.toLowerCase();
    if (lower == '[events]') {
      hasEventsSection = true;
    } else if (lower == '[script info]' ||
        lower == '[v4+ styles]' ||
        lower == '[v4 styles]') {
      hasAssSection = true;
    } else if (hasEventsSection &&
        (lower.startsWith('format:') ||
            lower.startsWith('dialogue:') ||
            lower.startsWith('comment:'))) {
      hasAssEventLine = true;
    }
  }

  if (hasEventsSection && (hasAssSection || hasAssEventLine)) {
    return _SubtitleFormat.ass;
  }
  final firstLower = firstNonEmpty?.toLowerCase();
  if (firstLower == '[script info]' ||
      firstLower == '[v4+ styles]' ||
      firstLower == '[v4 styles]') {
    return _SubtitleFormat.ass;
  }
  if (firstNonEmpty != null &&
      (firstNonEmpty == 'WEBVTT' ||
          firstNonEmpty.startsWith('WEBVTT ') ||
          firstNonEmpty.startsWith('WEBVTT\t'))) {
    return _SubtitleFormat.vtt;
  }
  return _SubtitleFormat.srt;
}

List<YhCue> _parseBlockCues(String normalized, {required bool isVtt}) {
  final cues = <YhCue>[];
  final blocks = normalized.trim().split(_blankLineSplit);
  var skippedVttHeader = false;

  for (final block in blocks) {
    if (block.trim().isEmpty) continue;
    final lines = block.split('\n');
    final firstTrimmed = lines.first.trim();

    if (isVtt) {
      if (!skippedVttHeader &&
          (firstTrimmed == 'WEBVTT' ||
              firstTrimmed.startsWith('WEBVTT ') ||
              firstTrimmed.startsWith('WEBVTT\t'))) {
        skippedVttHeader = true;
        continue;
      }
      if (firstTrimmed == 'NOTE' ||
          firstTrimmed.startsWith('NOTE ') ||
          firstTrimmed.startsWith('NOTE\t') ||
          firstTrimmed == 'STYLE' ||
          firstTrimmed == 'REGION') {
        continue;
      }
    }

    final pattern = isVtt ? _vttTimingLine : _srtTimingLine;
    var match = pattern.firstMatch(lines[0]);
    var payloadStart = 1;
    if (match == null && lines.length >= 2) {
      match = pattern.firstMatch(lines[1]);
      payloadStart = 2;
    }
    if (match == null || payloadStart >= lines.length) continue;

    final from = _durationFromMatch(match, 1, hasOptionalHours: isVtt);
    final to = _durationFromMatch(match, 5, hasOptionalHours: isVtt);
    if (from == null || to == null || to <= from) continue;

    final payload = lines.sublist(payloadStart).join('\n');
    final cueLines = _normalizeCueLines(payload, isAss: false);
    if (cueLines.isEmpty) continue;

    cues.add(YhCue(from, to, cueLines));
  }

  return cues;
}

List<YhCue> _parseAss(String normalized) {
  final cues = <YhCue>[];
  final lines = normalized.split('\n');
  var inEvents = false;
  var fieldCount = 0;
  var startIndex = -1;
  var endIndex = -1;
  var textIndex = -1;

  for (final rawLine in lines) {
    final trimmed = rawLine.trimLeft();
    if (trimmed.isEmpty) continue;
    final lower = trimmed.toLowerCase();

    if (lower.startsWith('[') && trimmed.trimRight().endsWith(']')) {
      final section = trimmed.trim().toLowerCase();
      inEvents = section == '[events]';
      if (inEvents) {
        fieldCount = 0;
        startIndex = -1;
        endIndex = -1;
        textIndex = -1;
      }
      continue;
    }

    if (!inEvents) continue;

    if (lower.startsWith('format:')) {
      final cols = trimmed
          .substring(7)
          .split(',')
          .map((c) => c.trim().toLowerCase())
          .toList();
      fieldCount = cols.length;
      startIndex = cols.indexOf('start');
      endIndex = cols.indexOf('end');
      textIndex = cols.indexOf('text');
      continue;
    }

    if (lower.startsWith('comment:')) continue;
    if (!lower.startsWith('dialogue:')) continue;
    if (fieldCount == 0 || startIndex < 0 || endIndex < 0 || textIndex < 0) {
      continue;
    }

    final fields = _splitAssFields(trimmed.substring(9), fieldCount);
    if (fields.length <= startIndex ||
        fields.length <= endIndex ||
        fields.length <= textIndex) {
      continue;
    }

    final from = _parseAssTimestamp(fields[startIndex].trim());
    final to = _parseAssTimestamp(fields[endIndex].trim());
    if (from == null || to == null || to <= from) continue;

    final cueLines = _normalizeCueLines(fields[textIndex], isAss: true);
    if (cueLines.isEmpty) continue;

    cues.add(YhCue(from, to, cueLines));
  }

  return cues;
}

List<String> _splitAssFields(String raw, int maxFields) {
  if (maxFields <= 1) return <String>[raw];
  final fields = <String>[];
  var start = 0;
  while (fields.length < maxFields - 1) {
    final comma = raw.indexOf(',', start);
    if (comma < 0) break;
    fields.add(raw.substring(start, comma));
    start = comma + 1;
  }
  fields.add(raw.substring(start));
  return fields;
}

Duration? _durationFromMatch(
  RegExpMatch match,
  int groupOffset, {
  required bool hasOptionalHours,
}) {
  final hoursStr = hasOptionalHours
      ? (match.group(groupOffset) ?? '0')
      : match.group(groupOffset);
  final minsStr = match.group(groupOffset + 1);
  final secsStr = match.group(groupOffset + 2);
  final fracStr = match.group(groupOffset + 3);
  if (hoursStr == null || minsStr == null || secsStr == null || fracStr == null) {
    return null;
  }
  return _buildDuration(hoursStr, minsStr, secsStr, fracStr);
}

Duration? _parseAssTimestamp(String raw) {
  final match = _assTimestamp.firstMatch(raw);
  if (match == null) return null;
  return _buildDuration(
    match.group(1)!,
    match.group(2)!,
    match.group(3)!,
    match.group(4)!,
  );
}

Duration? _buildDuration(
  String hoursStr,
  String minsStr,
  String secsStr,
  String fracStr,
) {
  final hours = int.tryParse(hoursStr);
  final mins = int.tryParse(minsStr);
  final secs = int.tryParse(secsStr);
  final ms = int.tryParse(fracStr.padRight(3, '0').substring(0, 3));
  if (hours == null || mins == null || secs == null || ms == null) return null;
  if (hours > 999999 || mins >= 60 || secs >= 60) return null;
  return Duration(hours: hours, minutes: mins, seconds: secs, milliseconds: ms);
}

List<String> _normalizeCueLines(String raw, {required bool isAss}) {
  var text = raw.replaceAll(isAss ? _assOverrideAll : _assOverrideSlash, '');
  text = text.replaceAllMapped(
    _assLineBreakOrSpace,
    (m) => m.group(1) == 'h' ? ' ' : '\n',
  );
  text = text.replaceAll(_brTag, '\n');
  text = text.replaceAll(_vttTimestampTag, '');
  text = text.replaceAll(_markupTag, '');
  text = text.replaceAllMapped(_htmlEntity, _decodeEntity);

  final out = <String>[];
  for (final line in text.split('\n')) {
    final trimmed = line.trim();
    if (trimmed.isNotEmpty) out.add(trimmed);
  }
  return out;
}

String _decodeEntity(Match match) {
  final token = match.group(0)!;
  switch (token) {
    case '&amp;':
      return '&';
    case '&lt;':
      return '<';
    case '&gt;':
      return '>';
    case '&quot;':
      return '"';
    case '&apos;':
      return "'";
    case '&nbsp;':
      return ' ';
  }
  if (token.startsWith('&#x') || token.startsWith('&#X')) {
    final code = int.tryParse(token.substring(3, token.length - 1), radix: 16);
    return _codePointToString(code, token);
  }
  if (token.startsWith('&#')) {
    final code = int.tryParse(token.substring(2, token.length - 1));
    return _codePointToString(code, token);
  }
  return token;
}

String _codePointToString(int? code, String fallback) {
  if (code == null || code <= 0 || code > 0x10FFFF) return fallback;
  if (code >= 0xD800 && code <= 0xDFFF) return fallback;
  return String.fromCharCode(code);
}
