// YomiHub 0.7.7: puts what a web page handed to the browser (MediaSource) back
// into the order of the film.
//
// The page's player fetches a part twice, goes back, changes the quality, or
// breaks a part off when it jumps. joinFragmentedMp4 expects one clean stream.
import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

/// One `appendBuffer` call: its bytes start at [at] of the track's file.
class CapturePiece {
  final int at;

  /// `SourceBuffer.timestampOffset`, in seconds.
  final double offset;

  /// The parser was reset before it: an unfinished box in front is lost.
  final bool fresh;
  const CapturePiece(this.at, {this.offset = 0, this.fresh = false});
}

class _Fragment {
  final int from, size, moof, header;
  final double start, end, offset;
  const _Fragment(
    this.from,
    this.size,
    this.moof,
    this.header,
    this.start,
    this.end,
    this.offset,
  );
}

typedef _Box = ({String type, int start, int body, int end});

Iterable<_Box> _boxes(Uint8List b, int from, int to) sync* {
  final v = ByteData.sublistView(b);
  var at = from;
  while (at + 8 <= to) {
    var size = v.getUint32(at);
    var head = 8;
    if (size == 1 && at + 16 <= to) {
      size = v.getUint64(at + 8);
      head = 16;
    }
    if (size < head || size > to - at) return;
    yield (
      type: latin1.decode(b.sublist(at + 4, at + 8)),
      start: at,
      body: at + head,
      end: at + size,
    );
    at += size;
  }
}

_Box? _find(Uint8List b, _Box parent, String type) =>
    _boxes(b, parent.body, parent.end).where((x) => x.type == type).firstOrNull;

/// What a header says about its tracks: clock and default sample length.
class _Header {
  final Uint8List bytes;
  final scales = <int, int>{};
  final durations = <int, int>{};
  _Header(this.bytes, _Box moov) {
    final v = ByteData.sublistView(bytes);
    for (final x in _boxes(bytes, moov.body, moov.end)) {
      if (x.type == 'trak') {
        final tkhd = _find(bytes, x, 'tkhd');
        final mdia = _find(bytes, x, 'mdia');
        final mdhd = mdia == null ? null : _find(bytes, mdia, 'mdhd');
        if (tkhd == null || mdhd == null) continue;
        final id = v.getUint32(tkhd.body + (bytes[tkhd.body] == 1 ? 20 : 12));
        scales[id] = v.getUint32(mdhd.body + (bytes[mdhd.body] == 1 ? 20 : 12));
      } else if (x.type == 'mvex') {
        for (final t in _boxes(bytes, x.body, x.end)) {
          if (t.type == 'trex') {
            durations[v.getUint32(t.body + 4)] = v.getUint32(t.body + 12);
          }
        }
      }
    }
  }
}

/// Start and length in seconds of the first track of a `moof`.
(double, double)? _timeOf(Uint8List b, _Box moof, _Header header) {
  final v = ByteData.sublistView(b);
  final traf = _find(b, moof, 'traf');
  final tfhd = traf == null ? null : _find(b, traf, 'tfhd');
  final tfdt = traf == null ? null : _find(b, traf, 'tfdt');
  if (traf == null || tfhd == null || tfdt == null) return null;
  final id = v.getUint32(tfhd.body + 4);
  final scale = header.scales[id] ?? 0;
  if (scale == 0) return null;
  final start = b[tfdt.body] == 1
      ? v.getUint64(tfdt.body + 4)
      : v.getUint32(tfdt.body + 4);
  final flags = v.getUint32(tfhd.body) & 0xFFFFFF;
  var usual = header.durations[id] ?? 0;
  if (flags & 0x8 != 0) {
    usual = v.getUint32(
      tfhd.body + 8 + (flags & 0x1 != 0 ? 8 : 0) + (flags & 0x2 != 0 ? 4 : 0),
    );
  }
  var length = 0;
  for (final trun in _boxes(b, traf.body, traf.end)) {
    if (trun.type != 'trun') continue;
    final rf = v.getUint32(trun.body) & 0xFFFFFF;
    final count = v.getUint32(trun.body + 4);
    if (rf & 0x100 == 0) {
      length += count * usual;
      continue;
    }
    var q = trun.body + 8 + (rf & 0x1 != 0 ? 4 : 0) + (rf & 0x4 != 0 ? 4 : 0);
    final step = [0x100, 0x200, 0x400, 0x800]
        .where((f) => rf & f != 0)
        .length * 4;
    for (var i = 0; i < count && q + 4 <= trun.end; i++, q += step) {
      length += v.getUint32(q);
    }
  }
  return (start / scale, length / scale);
}

/// Writes the clock of the film into every track of [b], a `moof`.
void _moveClock(Uint8List b, _Header header, double seconds) {
  if (seconds == 0) return;
  final v = ByteData.sublistView(b);
  final moof = _boxes(b, 0, b.length).first;
  for (final traf in _boxes(b, moof.body, moof.end)) {
    if (traf.type != 'traf') continue;
    final tfhd = _find(b, traf, 'tfhd');
    final tfdt = _find(b, traf, 'tfdt');
    if (tfhd == null || tfdt == null) continue;
    final by = (seconds * (header.scales[v.getUint32(tfhd.body + 4)] ?? 0))
        .round();
    if (b[tfdt.body] == 1) {
      final t = v.getUint64(tfdt.body + 4) + by;
      v.setUint64(tfdt.body + 4, t < 0 ? 0 : t);
    } else {
      final t = v.getUint32(tfdt.body + 4) + by;
      v.setUint32(tfdt.body + 4, t.clamp(0, 0xFFFFFFFF));
    }
  }
}

/// Copies the fragments of [input] to [output] in the order of the film, each
/// once. Returns how many seconds they cover; 0 (and no file) when [input] is
/// not fragmented MP4.
Future<double> arrangeCapture(
  String input,
  List<CapturePiece> pieces,
  String output,
) async {
  final f = await File(input).open();
  try {
    final length = await f.length();
    final headers = <_Header>[];
    final found = <_Fragment>[];
    var current = -1;
    final runs = [
      for (final (i, p) in pieces.indexed)
        if (i == 0 || p.fresh) p.at,
    ];
    for (final (i, from) in runs.indexed) {
      final to = i + 1 < runs.length ? runs[i + 1] : length;
      var at = from;
      // A fragment that came apart: its `moof` waits for its `mdat`.
      ({int at, int size, double start, double end, double offset})? open;
      while (at + 8 <= to) {
        await f.setPosition(at);
        final head = await f.read(16);
        final v = ByteData.sublistView(head);
        var size = v.getUint32(0);
        var skip = 8;
        if (size == 1 && head.length == 16) {
          size = v.getUint64(8);
          skip = 16;
        }
        if (size < skip || size > to - at) break;
        final type = latin1.decode(head.sublist(4, 8));
        if (type == 'moov' || type == 'moof') {
          await f.setPosition(at);
          final b = await f.read(size);
          final box = (type: type, start: 0, body: skip, end: size);
          if (type == 'moov') {
            final same = headers.indexWhere((h) => _equal(h.bytes, b));
            if (same < 0) headers.add(_Header(b, box));
            current = same < 0 ? headers.length - 1 : same;
          } else if (current >= 0) {
            final time = _timeOf(b, box, headers[current]);
            final offset = _pieceAt(pieces, at).offset;
            final start = time == null
                ? (found.isEmpty ? 0.0 : found.last.end)
                : time.$1 + offset;
            open = (
              at: at,
              size: size,
              start: start,
              end: start + (time?.$2 ?? 0),
              offset: time == null ? 0 : offset,
            );
          }
        } else if (type == 'mdat' && open != null) {
          found.add(
            _Fragment(
              open.at,
              at + size - open.at,
              open.size,
              current,
              open.start,
              open.end,
              open.offset,
            ),
          );
          open = null;
        }
        at += size;
      }
    }
    if (found.isEmpty) return 0;

    final order = [for (var i = 0; i < found.length; i++) i]
      ..sort((a, b) {
        final c = found[a].start.compareTo(found[b].start);
        return c != 0 ? c : a - b;
      });
    final out = await File(output).open(mode: FileMode.write);
    try {
      var header = -1;
      double? end;
      var covered = 0.0;
      for (final i in order) {
        final x = found[i];
        // There already, or mostly: twice the same scene would push the
        // picture away from the sound.
        if (end != null && x.start < end - 0.25) continue;
        if (x.header != header) {
          header = x.header;
          await out.writeFrom(headers[header].bytes);
        }
        await f.setPosition(x.from);
        final moof = await f.read(x.moof);
        _moveClock(moof, headers[header], x.offset);
        await out.writeFrom(moof);
        var left = x.size - x.moof;
        while (left > 0) {
          final part = await f.read(left < 1 << 20 ? left : 1 << 20);
          if (part.isEmpty) throw StateError('Đoạn phim bị cụt');
          await out.writeFrom(part);
          left -= part.length;
        }
        covered += x.end - x.start;
        end = x.end;
      }
      await out.flush();
      return covered;
    } finally {
      await out.close();
    }
  } finally {
    await f.close();
  }
}

CapturePiece _pieceAt(List<CapturePiece> pieces, int at) {
  var low = 0, high = pieces.length - 1;
  while (low < high) {
    final mid = (low + high + 1) ~/ 2;
    if (pieces[mid].at <= at) {
      low = mid;
    } else {
      high = mid - 1;
    }
  }
  return pieces[low];
}

bool _equal(Uint8List a, Uint8List b) {
  if (a.length != b.length) return false;
  for (var i = 0; i < a.length; i++) {
    if (a[i] != b[i]) return false;
  }
  return true;
}
