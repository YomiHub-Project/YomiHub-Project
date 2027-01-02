// YomiHub 0.7.6: the parts of a DASH film (.mpd). The player opened these, the
// downloader saved the XML list as the film.
import 'package:mangayomi/yomihub/player/film_language.dart';
import 'package:mangayomi/yomihub/video/hls_media.dart';
import 'package:xml/xml.dart';

class DashFilm {
  final List<HlsPart> video;
  final List<HlsPart> audio;
  const DashFilm(this.video, this.audio);
}

double _seconds(String? iso) {
  final m = RegExp(
    r'^P(?:(\d+)D)?(?:T(?:(\d+)H)?(?:(\d+)M)?(?:([\d.]+)S)?)?$',
  ).firstMatch(iso ?? '');
  if (m == null) return 0;
  double n(int i) => double.tryParse(m.group(i) ?? '') ?? 0;
  return n(1) * 86400 + n(2) * 3600 + n(3) * 60 + n(4);
}

XmlElement? _child(XmlElement e, String name) =>
    e.childElements.where((c) => c.name.local == name).firstOrNull;

Iterable<XmlElement> _children(XmlElement e, String name) =>
    e.childElements.where((c) => c.name.local == name);

/// Reads [body] of [url]. Only finished films, one after the other when the
/// list has several periods. Throws [ProtectedFilmException] for DRM.
DashFilm parseDashFilm(String url, String body, {String preferred = ''}) {
  final mpd = XmlDocument.parse(body).rootElement;
  if (mpd.getAttribute('type') == 'dynamic') {
    throw const FormatException('Phát trực tiếp, chưa có phim để tải');
  }
  Uri base(Uri from, XmlElement e) {
    final b = _child(e, 'BaseURL')?.innerText.trim();
    return b == null || b.isEmpty ? from : from.resolve(b);
  }

  final root = base(Uri.parse(url), mpd);
  final video = <HlsPart>[], audio = <HlsPart>[];
  final periods = _children(mpd, 'Period').toList();
  for (final period in periods) {
    final periodBase = base(root, period);
    var length = _seconds(period.getAttribute('duration'));
    if (length == 0) {
      length = _seconds(mpd.getAttribute('mediaPresentationDuration'));
    }
    (int, XmlElement, XmlElement)? bestVideo, bestAudio;
    XmlElement? audioSet;
    final sets = _children(period, 'AdaptationSet').toList();
    bool isSound(XmlElement set) =>
        '${set.getAttribute('mimeType')} ${set.getAttribute('contentType')} '
                '${_child(set, 'Representation')?.getAttribute('mimeType')}'
            .contains('audio');
    final wanted = preferredLanguage(
      sets.where(isSound),
      preferred,
      (set) => [set.getAttribute('lang')],
    );
    for (final set in sets) {
      if (wanted != null && set != wanted && isSound(set)) continue;
      for (final rep in _children(set, 'Representation')) {
        final mime =
            '${rep.getAttribute('mimeType') ?? set.getAttribute('mimeType') ?? ''} '
            '${set.getAttribute('contentType') ?? ''}';
        // mp4 parts can be put into one file with the sound, webm cannot.
        final score =
            (int.tryParse(rep.getAttribute('bandwidth') ?? '') ?? 0) +
            (mime.contains('mp4') ? 1 << 40 : 0);
        if (mime.contains('video')) {
          if (bestVideo == null || score > bestVideo.$1) {
            bestVideo = (score, set, rep);
          }
        } else if (mime.contains('audio')) {
          // The first language listed is the film's own; a dubbed one with
          // more bits must not win. Only the kind of file may overrule it.
          if (bestAudio == null ||
              (audioSet == set
                  ? score > bestAudio.$1
                  : score >> 40 > bestAudio.$1 >> 40)) {
            bestAudio = (score, set, rep);
            audioSet = set;
          }
        }
      }
    }
    if (bestVideo != null) {
      video.addAll(_parts(periodBase, bestVideo.$2, bestVideo.$3, length));
    }
    if (bestAudio != null) {
      audio.addAll(_parts(periodBase, bestAudio.$2, bestAudio.$3, length));
    }
  }
  if (!video.any((p) => !p.isMap)) throw const FormatException('Danh sách DASH không có hình');
  return DashFilm(video, audio);
}

List<HlsPart> _parts(
  Uri periodBase,
  XmlElement set,
  XmlElement rep,
  double length,
) {
  if (_child(set, 'ContentProtection') != null ||
      _child(rep, 'ContentProtection') != null) {
    throw const ProtectedFilmException();
  }
  var base = periodBase;
  for (final e in [set, rep]) {
    final b = _child(e, 'BaseURL')?.innerText.trim();
    if (b != null && b.isNotEmpty) base = base.resolve(b);
  }
  final id = rep.getAttribute('id') ?? '';
  final bandwidth = rep.getAttribute('bandwidth') ?? '';
  final own = _child(rep, 'SegmentTemplate');
  final shared = _child(set, 'SegmentTemplate');
  String? attr(String name) => own?.getAttribute(name) ?? shared?.getAttribute(name);

  if (own != null || shared != null) {
    String fill(String template, {int number = 0, int time = 0}) => template
        .replaceAllMapped(
          RegExp(
            r'\$(?:(RepresentationID|Bandwidth|Number|Time)(?:%0?(\d*)d)?)?\$',
          ),
          (m) {
            if (m.group(1) == null) return r'$'; // "$$"
            final value = switch (m.group(1)) {
              'RepresentationID' => id,
              'Bandwidth' => bandwidth,
              'Number' => '$number',
              _ => '$time',
            };
            return value.padLeft(int.tryParse(m.group(2) ?? '') ?? 0, '0');
          },
        );

    final media = attr('media');
    if (media == null) throw const FormatException('Danh sách DASH thiếu "media"');
    final init = attr('initialization');
    final scale = int.tryParse(attr('timescale') ?? '') ?? 1;
    if (scale <= 0) throw const FormatException('Danh sách DASH sai thang giờ');
    var number = int.tryParse(attr('startNumber') ?? '') ?? 1;
    final out = <HlsPart>[
      if (init != null) HlsPart(base.resolve(fill(init)).toString(), isMap: true),
    ];
    final timeline =
        (own == null ? null : _child(own, 'SegmentTimeline')) ??
        (shared == null ? null : _child(shared, 'SegmentTimeline'));
    if (timeline != null) {
      var time = 0;
      final entries = _children(timeline, 'S').toList();
      for (final (i, s) in entries.indexed) {
        time = int.tryParse(s.getAttribute('t') ?? '') ?? time;
        final d = int.tryParse(s.getAttribute('d') ?? '') ?? 0;
        if (d <= 0) throw const FormatException('Danh sách DASH sai độ dài');
        var repeat = int.tryParse(s.getAttribute('r') ?? '') ?? 0;
        if (repeat < 0) {
          final next = i + 1 < entries.length
              ? int.tryParse(entries[i + 1].getAttribute('t') ?? '')
              : null;
          final offset =
              int.tryParse(attr('presentationTimeOffset') ?? '') ?? 0;
          final end = next ?? (length * scale).round() + offset;
          repeat = ((end - time) / d).ceil() - 1;
        }
        for (var k = 0; k <= repeat; k++) {
          out.add(
            HlsPart(
              base.resolve(fill(media, number: number, time: time)).toString(),
            ),
          );
          number++;
          time += d;
        }
      }
    } else {
      final d = int.tryParse(attr('duration') ?? '') ?? 0;
      if (d <= 0 || length <= 0) {
        throw const FormatException('Danh sách DASH thiếu độ dài');
      }
      final count = (length * scale / d).ceil();
      final offset = int.tryParse(attr('presentationTimeOffset') ?? '') ?? 0;
      for (var k = 0; k < count; k++, number++) {
        out.add(
          HlsPart(
            base.resolve(fill(media, number: number, time: offset + k * d)).toString(),
          ),
        );
      }
    }
    return out;
  }

  HlsPart ranged(String? url, String? range, {bool isMap = false}) {
    final ends = range?.split('-').map((e) => int.tryParse(e.trim())).toList();
    if (ends != null && (ends.length != 2 || ends.contains(null))) {
      throw const FormatException('Danh sách DASH sai khoảng byte');
    }
    return HlsPart(
      url == null ? base.toString() : base.resolve(url).toString(),
      rangeStart: ends?[0],
      rangeEnd: ends?[1],
      isMap: isMap,
    );
  }

  final list = _child(rep, 'SegmentList') ?? _child(set, 'SegmentList');
  if (list != null) {
    final init = _child(list, 'Initialization');
    return [
      if (init != null)
        ranged(
          init.getAttribute('sourceURL'),
          init.getAttribute('range'),
          isMap: true,
        ),
      for (final s in _children(list, 'SegmentURL'))
        ranged(s.getAttribute('media'), s.getAttribute('mediaRange')),
    ];
  }
  // One file for the whole film.
  return [HlsPart(base.toString())];
}
