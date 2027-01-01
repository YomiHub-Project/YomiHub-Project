// YomiHub 0.7.6: turns fragmented MP4 (HLS `EXT-X-MAP`, DASH, what a web player
// hands to the browser) into one ordinary .mp4, picture and sound together.
//
// The media_kit engine on Android is built without any muxer, so libmpv cannot
// do it there. Nothing is encoded again: the samples are copied as they are and
// only the tables that say where they lie are written anew.
import 'dart:convert';
import 'dart:io';
import 'dart:math' as math;
import 'dart:typed_data';

import 'package:flutter/foundation.dart' show listEquals;
import 'package:mangayomi/yomihub/video/hls_media.dart'
    show ProtectedFilmException;

class _Box {
  final String type;
  final int start; // of the header
  final int body;
  final int end;
  const _Box(this.type, this.start, this.body, this.end);
}

String _type(Uint8List b, int at) => latin1.decode(b.sublist(at, at + 4));

List<_Box> _boxes(Uint8List b, int from, int to) {
  final v = ByteData.sublistView(b);
  final out = <_Box>[];
  var at = from;
  while (at + 8 <= to) {
    var size = v.getUint32(at);
    var head = 8;
    if (size == 1 && at + 16 <= to) {
      size = v.getUint64(at + 8);
      head = 16;
    } else if (size == 0) {
      size = to - at;
    }
    if (size < head || size > to - at) break;
    out.add(_Box(_type(b, at + 4), at, at + head, at + size));
    at += size;
  }
  return out;
}

_Box? _find(Uint8List b, _Box parent, String type) =>
    _boxes(b, parent.body, parent.end).where((x) => x.type == type).firstOrNull;

class _Chunk {
  final int description;
  final int input;
  final int from;
  final int size;
  final int samples;
  final double at;
  int to = 0;
  _Chunk(
    this.description,
    this.input,
    this.from,
    this.size,
    this.samples,
    this.at,
  );
}

class _Track {
  final int input;
  final int id;
  final Uint8List moov;
  final _Box trak;
  final int scale;
  final bool isVideo;
  final chunks = <_Chunk>[];
  final sizes = <int>[];
  final dts = <int>[];
  final cts = <int>[];
  final sync = <int>[];

  /// Sample descriptions; a second header (advert, new period) adds its own.
  final descriptions = <Uint8List>[];
  int next = 0; // where the following sample belongs
  int shift = 0;
  _Track(this.input, this.id, this.moov, this.trak, this.scale, this.isVideo);
}

/// A track as one header describes it.
/// A place where the clock of a stream jumps, in seconds.
typedef _Break = ({double place, double jump, bool restarted});

class _Source {
  final _Track track;
  final int description;
  final int scale;
  int defDuration = 0, defSize = 0, defFlags = 0;
  _Source(this.track, this.description, this.scale);

  int time(int t) {
    if (scale == track.scale) return t;
    final n = t * track.scale;
    final half = scale ~/ 2;
    return n >= 0 ? (n + half) ~/ scale : (n - half) ~/ scale;
  }
}

Uint8List _box(String type, List<List<int>> parts) {
  final size = parts.fold<int>(8, (n, p) => n + p.length);
  final out = BytesBuilder(copy: false)
    ..add((ByteData(4)..setUint32(0, size)).buffer.asUint8List())
    ..add(latin1.encode(type));
  for (final p in parts) {
    out.add(p);
  }
  return out.takeBytes();
}

Uint8List _u32(List<int> values) {
  final d = ByteData(values.length * 4);
  for (final (i, v) in values.indexed) {
    d.setUint32(i * 4, v & 0xFFFFFFFF);
  }
  return d.buffer.asUint8List();
}

/// True when [head] is the start of a fragmented or an ordinary MP4.
bool looksLikeMp4(List<int> head) =>
    head.length >= 8 &&
    const {
      'ftyp',
      'styp',
      'moov',
      'moof',
      'sidx',
    }.contains(latin1.decode(head.sublist(4, 8)));

/// Joins the tracks of [inputs] into [output]. Returns false, and writes
/// nothing, when an input is not fragmented MP4.
Future<bool> joinFragmentedMp4(List<String> inputs, String output) async {
  final files = <RandomAccessFile>[];
  RandomAccessFile? out;
  try {
    final tracks = <_Track>[];
    final breaks = <_Break>[];
    for (final (i, name) in inputs.indexed) {
      final f = await File(name).open();
      files.add(f);
      try {
        if (!await _read(f, i, tracks, breaks)) return false;
      } on ProtectedFilmException {
        rethrow;
      } catch (_) {
        return false; // damaged: the caller keeps the parts as they are
      }
    }
    final used = tracks.where((t) => t.sizes.isNotEmpty).toList();
    // Nor when one of them gave nothing: a film without its sound.
    if ({for (final t in used) t.input}.length < inputs.length) return false;

    out = await File(output).open(mode: FileMode.write);
    final ftyp = _box('ftyp', [
      latin1.encode('isom'),
      _u32([512]),
      latin1.encode('isomiso2mp41'),
    ]);
    await out.writeFrom(ftyp);
    final mdat = ftyp.length;
    await out.writeFrom(Uint8List(16));
    var at = mdat + 16;
    final chunks = [for (final t in used) ...t.chunks]
      ..sort((a, b) => a.at.compareTo(b.at));
    for (final c in chunks) {
      c.to = at;
      await files[c.input].setPosition(c.from);
      var left = c.size;
      while (left > 0) {
        final part = await files[c.input].read(math.min(left, 1 << 20));
        if (part.isEmpty) throw StateError('Đoạn phim bị cụt');
        await out.writeFrom(part);
        left -= part.length;
      }
      at += c.size;
    }
    await out.setPosition(mdat);
    await out.writeFrom(
      (ByteData(16)
            ..setUint32(0, 1)
            ..setUint32(4, 0x6D646174)
            ..setUint64(8, at - mdat))
          .buffer
          .asUint8List(),
    );
    await out.setPosition(at);
    await out.writeFrom(_moov(used));
    await out.flush();
    return true;
  } finally {
    await out?.close();
    for (final f in files) {
      await f.close();
    }
  }
}

/// Where the samples of the fragment before [at] lie: inside the next `mdat`.
Future<(int, int)> _samplesAfter(RandomAccessFile f, int at, int length) async {
  while (at + 8 <= length) {
    await f.setPosition(at);
    final head = await f.read(16);
    if (head.length < 8) break;
    final v = ByteData.sublistView(head);
    final type = _type(head, 4);
    var size = v.getUint32(0);
    var skip = 8;
    if (size == 1 && head.length == 16) {
      size = v.getUint64(8);
      skip = 16;
    }
    if (size == 0) size = length - at;
    if (size < skip || type == 'moof') break;
    if (type == 'mdat') return (at + skip, at + size);
    at += size;
  }
  return (at, at);
}

Future<bool> _read(
  RandomAccessFile f,
  int input,
  List<_Track> all,
  List<_Break> breaks,
) async {
  final length = await f.length();
  final tracks = <_Track>[];
  final sources = <int, _Source>{};
  var fragments = false;
  var at = 0;
  while (at + 8 <= length) {
    await f.setPosition(at);
    final head = await f.read(16);
    if (head.length < 8) break;
    final v = ByteData.sublistView(head);
    var size = v.getUint32(0);
    final long = size == 1 && head.length == 16;
    if (long) size = v.getUint64(8);
    if (size == 0) size = length - at;
    if (size < (long ? 16 : 8)) return false;
    final type = _type(head, 4);
    if (at == 0 && !looksLikeMp4(head)) return false;
    if (size > length - at) {
      // The last part was cut off; what came before is still good.
      if (tracks.isEmpty) return false;
      break;
    }
    if (type == 'moov' || type == 'moof') {
      await f.setPosition(at);
      final box = await f.read(size);
      final root = _Box(type, 0, long ? 16 : 8, size);
      if (type == 'moov') {
        _readHeader(box, root, input, tracks, sources);
      } else {
        if (tracks.isEmpty) return false;
        fragments = true;
        _readFragment(
          box,
          root,
          at,
          await _samplesAfter(f, at + size, length),
          length,
          sources,
          breaks,
        );
      }
    }
    at += size;
  }
  all.addAll(tracks);
  return fragments;
}

void _readHeader(
  Uint8List b,
  _Box moov,
  int input,
  List<_Track> tracks,
  Map<int, _Source> sources,
) {
  final v = ByteData.sublistView(b);
  sources.clear();
  final taken = <_Track>{};
  {
    for (final trak in _boxes(b, moov.body, moov.end)) {
      if (trak.type != 'trak') continue;
      final tkhd = _find(b, trak, 'tkhd')!;
      final id = v.getUint32(tkhd.body + (b[tkhd.body] == 1 ? 20 : 12));
      final mdia = _find(b, trak, 'mdia')!;
      final mdhd = _find(b, mdia, 'mdhd')!;
      final scale = v.getUint32(mdhd.body + (b[mdhd.body] == 1 ? 20 : 12));
      final kind = _type(b, _find(b, mdia, 'hdlr')!.body + 8);
      if (kind != 'vide' && kind != 'soun') continue;
      final stbl = _find(b, _find(b, mdia, 'minf')!, 'stbl')!;
      final stsd = _find(b, stbl, 'stsd')!;
      final entries = _boxes(b, stsd.body + 8, stsd.end);
      for (final entry in entries) {
        if (entry.type == 'encv' || entry.type == 'enca') {
          throw const ProtectedFilmException();
        }
      }
      if (scale == 0 || entries.isEmpty) continue;
      final isVideo = kind == 'vide';
      var track = tracks
          .where((t) => t.isVideo == isVideo && !taken.contains(t))
          .firstOrNull;
      if (track == null) {
        // Only the first header decides which tracks there are.
        if (tracks.any((t) => t.sizes.isNotEmpty)) continue;
        tracks.add(track = _Track(input, id, b, trak, scale, isVideo));
      }
      taken.add(track);
      final entry = Uint8List.sublistView(
        b,
        entries.first.start,
        entries.first.end,
      );
      var at = track.descriptions.indexWhere((d) => listEquals(d, entry));
      if (at < 0) {
        track.descriptions.add(entry);
        at = track.descriptions.length - 1;
      }
      sources[id] = _Source(track, at + 1, scale);
    }
  }
  final mvex = _find(b, moov, 'mvex');
  if (mvex == null) return;
  for (final trex in _boxes(b, mvex.body, mvex.end)) {
    if (trex.type != 'trex') continue;
    final t = sources[v.getUint32(trex.body + 4)];
    t?.defDuration = v.getUint32(trex.body + 12);
    t?.defSize = v.getUint32(trex.body + 16);
    t?.defFlags = v.getUint32(trex.body + 20);
  }
}

void _readFragment(
  Uint8List b,
  _Box moof,
  int moofAt,
  (int, int) samples,
  int fileLength,
  Map<int, _Source> sources,
  List<_Break> breaks,
) {
  final v = ByteData.sublistView(b);
  // Without an address of its own, a track goes on behind the one before it.
  var follow = moofAt;
  for (final traf in _boxes(b, moof.body, moof.end)) {
    if (traf.type != 'traf') continue;
    final tfhd = _find(b, traf, 'tfhd')!;
    if (tfhd.end - tfhd.body < 8) {
      throw const FormatException('Đoạn phim hỏng');
    }
    final flags = v.getUint32(tfhd.body) & 0xFFFFFF;
    final from0 = sources[v.getUint32(tfhd.body + 4)];
    final t = from0?.track;
    var p = tfhd.body + 8;
    var base = flags & 0x20000 != 0 ? moofAt : follow;
    if (flags & 0x1 != 0) {
      if (p + 8 > tfhd.end) {
        throw const FormatException('Đoạn phim hỏng');
      }
      // Counted from the start of the file it came from. The parts of a
      // stream were files of their own, so only the distance is of use.
      base = moofAt;
      p += 8;
    }
    // Without a distance either, the samples begin the box behind this one.
    final plain = flags & 0x1 != 0
        ? (follow == moofAt ? samples.$1 : follow)
        : base;
    if (flags & 0x2 != 0) {
      if (p + 4 > tfhd.end) {
        throw const FormatException('Đoạn phim hỏng');
      }
      p += 4;
    }
    var duration = from0?.defDuration ?? 0;
    var size = from0?.defSize ?? 0;
    var sampleFlags = from0?.defFlags ?? 0;
    if (flags & 0x8 != 0) {
      if (p + 4 > tfhd.end) {
        throw const FormatException('Đoạn phim hỏng');
      }
      duration = v.getUint32(p);
      p += 4;
    }
    if (flags & 0x10 != 0) {
      if (p + 4 > tfhd.end) {
        throw const FormatException('Đoạn phim hỏng');
      }
      size = v.getUint32(p);
      p += 4;
    }
    if (flags & 0x20 != 0) {
      if (p + 4 > tfhd.end) {
        throw const FormatException('Đoạn phim hỏng');
      }
      sampleFlags = v.getUint32(p);
    }

    if (t != null && from0 != null) {
      final tfdt = _find(b, traf, 'tfdt');
      if (tfdt != null) {
        if (tfdt.end - tfdt.body < 8 ||
            (b[tfdt.body] == 1 && tfdt.end - tfdt.body < 12)) {
          throw const FormatException('Đoạn phim hỏng');
        }
        final time = from0.time(
          b[tfdt.body] == 1
              ? v.getUint64(tfdt.body + 4)
              : v.getUint32(tfdt.body + 4),
        );
        // The clock starts again after an advert or a new period.
        final jump = (time + t.shift - t.next) / t.scale;
        if (t.sizes.isNotEmpty && jump.abs() > 0.5) {
          // Sound and picture never jump by quite the same: the track that
          // comes to a place first decides for the other.
          final place = t.next / t.scale;
          final ownRestart = jump < -1 || jump > 10;
          var known = breaks.where(
            (d) =>
                (d.place - place).abs() < 2 &&
                (d.jump - jump).abs() < 1 &&
                (d.restarted || !ownRestart),
          );
          if (known.isEmpty) {
            breaks.add((place: place, jump: jump, restarted: ownRestart));
            known = [breaks.last];
          }
          if (known.first.restarted) t.shift = t.next - time;
        }
        final want = time + t.shift;
        if (t.sizes.isEmpty || want >= t.next) t.next = want;
      }
    }
    var data = plain;
    final trafStart = t?.next ?? 0;
    var trafRaw = 0;
    for (final trun in _boxes(b, traf.body, traf.end)) {
      if (trun.type != 'trun') continue;
      if (trun.end - trun.body < 8) {
        throw const FormatException('Đoạn phim hỏng');
      }
      final rf = v.getUint32(trun.body) & 0xFFFFFF;
      final signed = b[trun.body] == 1;
      final count = v.getUint32(trun.body + 4);
      var q = trun.body + 8;
      if (rf & 0x1 != 0) {
        if (q + 4 > trun.end) {
          throw const FormatException('Đoạn phim hỏng');
        }
        final before = data;
        data = base + v.getInt32(q);
        // Counted from an address that only its own file knew.
        if (flags & 0x1 != 0 && (data < samples.$1 || data >= samples.$2)) {
          data = before;
        }
        q += 4;
      }
      int? first;
      if (rf & 0x4 != 0) {
        if (q + 4 > trun.end) {
          throw const FormatException('Đoạn phim hỏng');
        }
        first = v.getUint32(q);
        q += 4;
      }
      final perSample =
          (rf & 0x100 != 0 ? 4 : 0) +
          (rf & 0x200 != 0 ? 4 : 0) +
          (rf & 0x400 != 0 ? 4 : 0) +
          (rf & 0x800 != 0 ? 4 : 0);
      if (perSample > 0 && count > (trun.end - q) ~/ perSample) {
        throw const FormatException('Đoạn phim hỏng');
      }
      final from = data;
      final began = t?.next ?? 0;
      for (var i = 0; i < count; i++) {
        var d = duration, s = size, c = 0;
        var fl = i == 0 && first != null ? first : sampleFlags;
        if (rf & 0x100 != 0) {
          d = v.getUint32(q);
          q += 4;
        }
        if (rf & 0x200 != 0) {
          s = v.getUint32(q);
          q += 4;
        }
        if (rf & 0x400 != 0) {
          fl = v.getUint32(q);
          q += 4;
        }
        if (rf & 0x800 != 0) {
          c = signed ? v.getInt32(q) : v.getUint32(q);
          q += 4;
        }
        data += s;
        if (t == null) continue;
        t.sizes.add(s);
        t.dts.add(t.next);
        t.cts.add(from0!.time(c));
        if (fl & 0x10000 == 0) t.sync.add(t.sizes.length);
        trafRaw += d;
        t.next = trafStart + from0.time(trafRaw);
      }
      if (from < 0 || data > fileLength) {
        throw const FormatException('Đoạn phim hỏng');
      }
      if (t != null && count > 0) {
        t.chunks.add(
          _Chunk(
            from0!.description,
            t.input,
            from,
            data - from,
            count,
            began / t.scale,
          ),
        );
      }
    }
    follow = data;
  }
}

const _movieScale = 1000;

Uint8List _moov(List<_Track> tracks) {
  final start = tracks.map((t) => t.dts.first / t.scale).reduce(math.min);
  var longest = 0;
  final traks = <Uint8List>[];
  for (final (i, t) in tracks.indexed) {
    final media = t.next - t.dts.first;
    final delay = ((t.dts.first / t.scale - start) * _movieScale).round();
    final shown = (media / t.scale * _movieScale).round();
    longest = math.max(longest, delay + shown);
    traks.add(_trak(t, i + 1, media, delay, shown));
  }
  final mvhd = _box('mvhd', [
    _u32([0, 0, 0, _movieScale, longest, 0x00010000, 0x01000000, 0, 0]),
    _u32([0x00010000, 0, 0, 0, 0x00010000, 0, 0, 0, 0x40000000]),
    _u32([0, 0, 0, 0, 0, 0, tracks.length + 1]),
  ]);
  return _box('moov', [mvhd, ...traks]);
}

Uint8List _trak(_Track t, int id, int media, int delay, int shown) {
  final b = t.moov;
  Uint8List copy(_Box x) => Uint8List.sublistView(b, x.start, x.end);

  final tkhdBox = _find(b, t.trak, 'tkhd')!;
  final tkhd = Uint8List.fromList(copy(tkhdBox));
  final long = tkhd[8] == 1;
  final head = ByteData.sublistView(tkhd);
  tkhd[11] = 7; // enabled, in the film
  head.setUint32(long ? 28 : 20, id);
  if (long) {
    head.setUint64(36, delay + shown);
  } else {
    head.setUint32(28, delay + shown);
  }

  // The first picture is shown a little after it is decoded; the stream says
  // how much in its own edit list, or in its first sample.
  var mediaStart = t.isVideo ? math.max(0, t.cts.first) : 0;
  final edts = _find(b, t.trak, 'edts');
  final elst = edts == null ? null : _find(b, edts, 'elst');
  if (elst != null && elst.end - elst.body >= 8) {
    final v = ByteData.sublistView(b);
    final n = v.getUint32(elst.body + 4);
    final wide = b[elst.body] == 1;
    for (var i = 0; i < n; i++) {
      final at = elst.body + 8 + i * (wide ? 20 : 12);
      if (at + (wide ? 20 : 12) > elst.end) break;
      final time = wide ? v.getInt64(at + 8) : v.getInt32(at + 4);
      if (time >= 0) {
        mediaStart = time;
        break;
      }
    }
  }
  final edits = _box('edts', [
    _box('elst', [
      _u32([
        0,
        delay > 0 ? 2 : 1,
        if (delay > 0) ...[delay, 0xFFFFFFFF, 0x00010000],
        shown,
        mediaStart,
        0x00010000,
      ]),
    ]),
  ]);

  final mdia = _find(b, t.trak, 'mdia')!;
  final old = _find(b, mdia, 'mdhd')!;
  final language = ByteData.sublistView(b)
      .getUint16(old.body + (b[old.body] == 1 ? 32 : 20));
  final mdhd = _box('mdhd', [
    _u32([1 << 24, 0, 0, 0, 0, t.scale, media >> 32, media, language << 16]),
  ]);
  final minf = _find(b, mdia, 'minf')!;
  return _box('trak', [
    tkhd,
    edits,
    _box('mdia', [
      mdhd,
      copy(_find(b, mdia, 'hdlr')!),
      _box('minf', [
        for (final x in _boxes(b, minf.body, minf.end))
          if (x.type != 'stbl') copy(x),
        _box('stbl', [
          _box('stsd', [
            _u32([0, t.descriptions.length]),
            ...t.descriptions,
          ]),
          ..._tables(t),
        ]),
      ]),
    ]),
  ]);
}

List<Uint8List> _tables(_Track t) {
  List<int> runs(int Function(int) value) {
    final out = <int>[];
    for (var i = 0; i < t.sizes.length; i++) {
      final v = value(i);
      if (out.isNotEmpty && out.last == v) {
        out[out.length - 2]++;
      } else {
        out.addAll([1, v]);
      }
    }
    return out;
  }

  final n = t.sizes.length;
  final stts = runs((i) => (i + 1 < n ? t.dts[i + 1] : t.next) - t.dts[i]);
  final ctts = runs((i) => t.cts[i]);
  final stsc = <int>[];
  for (final (i, c) in t.chunks.indexed) {
    if (stsc.isEmpty ||
        stsc[stsc.length - 2] != c.samples ||
        stsc.last != c.description) {
      stsc.addAll([i + 1, c.samples, c.description]);
    }
  }
  final negative = t.cts.any((c) => c < 0);
  return [
    _box('stts', [
      _u32([0, stts.length ~/ 2, ...stts]),
    ]),
    if (t.cts.any((c) => c != 0))
      _box('ctts', [
        _u32([negative ? 1 << 24 : 0, ctts.length ~/ 2, ...ctts]),
      ]),
    if (t.isVideo && t.sync.isNotEmpty && t.sync.length < n)
      _box('stss', [
        _u32([0, t.sync.length, ...t.sync]),
      ]),
    _box('stsc', [
      _u32([0, stsc.length ~/ 3, ...stsc]),
    ]),
    _box('stsz', [
      _u32([0, 0, n, ...t.sizes]),
    ]),
    _box('co64', [
      _u32([
        0,
        t.chunks.length,
        for (final c in t.chunks) ...[c.to >> 32, c.to],
      ]),
    ]),
  ];
}
