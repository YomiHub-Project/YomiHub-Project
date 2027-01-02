// YomiHub 0.7.6: what the film downloader reads out of an HLS playlist.
//
// It used to take every line without "#" as a whole MPEG-TS file and the first
// key as the key of the film. Playlists of fragmented MP4 (`EXT-X-MAP`), of
// byte ranges, with changing keys or with the sound in a list of its own played
// in the app but were saved as a file nothing could open.
import 'dart:typed_data';

import 'package:mangayomi/services/download_manager/m3u8/m3u8_downloader.dart'
    show resolveM3u8Reference;
import 'package:mangayomi/yomihub/player/film_language.dart';

class HlsPart {
  final String url;
  final int? rangeStart;
  final int? rangeEnd;
  final String? keyUrl;
  final Uint8List? iv;

  /// The header (`EXT-X-MAP`) that fragmented MP4 needs in front.
  final bool isMap;
  const HlsPart(
    this.url, {
    this.rangeStart,
    this.rangeEnd,
    this.keyUrl,
    this.iv,
    this.isMap = false,
  });
}

/// The film is sold with copy protection (Widevine, FairPlay…). It is neither
/// saved nor decrypted.
class ProtectedFilmException implements Exception {
  const ProtectedFilmException();
  @override
  String toString() => 'Phim có khoá bản quyền (DRM), không tải được';
}

/// `KEY=value,KEY="value, with comma"` of a playlist tag.
Map<String, String> hlsAttributes(String line) {
  final colon = line.indexOf(':');
  return {
    for (final m in RegExp(
      r'([A-Z0-9-]+)=("[^"]*"|[^",]*)',
    ).allMatches(colon < 0 ? line : line.substring(colon + 1)))
      m.group(1)!: m.group(2)!.replaceAll('"', ''),
  };
}

Uint8List? _hexBytes(String? text) {
  if (text == null) return null;
  var hex = text.trim();
  if (hex.toLowerCase().startsWith('0x')) hex = hex.substring(2);
  hex = hex.padLeft(32, '0');
  if (hex.length != 32) return null;
  final out = Uint8List(16);
  for (var i = 0; i < 16; i++) {
    final b = int.tryParse(hex.substring(i * 2, i * 2 + 2), radix: 16);
    if (b == null) return null;
    out[i] = b;
  }
  return out;
}

/// The IV of a part whose key names none.
Uint8List sequenceIv(int sequence) {
  final iv = Uint8List(16);
  ByteData.view(iv.buffer).setUint64(8, sequence);
  return iv;
}

/// The parts of a media playlist in the order they are joined.
List<HlsPart> parseHlsParts(String playlistUrl, String body) {
  final out = <HlsPart>[];
  var sequence = 0;
  String? keyUrl;
  Uint8List? keyIv;
  (int, int?)? range;
  String? lastUrl;
  var lastEnd = -1;
  HlsPart? map;
  HlsPart? writtenMap;

  (int, int?) parseRange(String text) {
    final at = text.trim().split('@');
    final length = int.tryParse(at[0].trim()) ?? 0;
    final from = at.length > 1 ? int.tryParse(at[1].trim()) : null;
    if (length <= 0 || (from ?? 0) < 0) {
      throw const FormatException('Danh sách phát sai khoảng byte');
    }
    return (length, from);
  }

  for (final raw in body.split('\n')) {
    final line = raw.trim();
    if (line.isEmpty) continue;
    if (line.startsWith('#EXT-X-MEDIA-SEQUENCE:')) {
      sequence = int.tryParse(line.split(':').last.trim()) ?? 0;
    } else if (line.startsWith('#EXT-X-KEY:')) {
      final a = hlsAttributes(line);
      final method = (a['METHOD'] ?? 'NONE').toUpperCase();
      if (method == 'NONE') {
        keyUrl = null;
        keyIv = null;
      } else if (method == 'AES-128' &&
          (a['KEYFORMAT'] ?? 'identity') == 'identity') {
        final uri = a['URI'];
        if (uri == null || uri.isEmpty) {
          throw const FormatException('Danh sách phát thiếu địa chỉ khoá');
        }
        keyUrl = uri.startsWith('data:')
            ? uri
            : resolveM3u8Reference(playlistUrl, uri);
        keyIv = _hexBytes(a['IV']);
      } else {
        throw const ProtectedFilmException();
      }
    } else if (line.startsWith('#EXT-X-MAP:')) {
      final a = hlsAttributes(line);
      final uri = a['URI'];
      if (uri == null) continue;
      final r = a['BYTERANGE'] == null ? null : parseRange(a['BYTERANGE']!);
      final start = r == null ? null : (r.$2 ?? 0);
      map = HlsPart(
        resolveM3u8Reference(playlistUrl, uri),
        rangeStart: start,
        rangeEnd: r == null ? null : start! + r.$1 - 1,
        keyUrl: keyUrl,
        iv: keyIv,
        isMap: true,
      );
    } else if (line.startsWith('#EXT-X-BYTERANGE:')) {
      range = parseRange(line.substring(17));
    } else if (!line.startsWith('#')) {
      final url = resolveM3u8Reference(playlistUrl, line);
      final m = map;
      if (m != null &&
          (writtenMap == null ||
              writtenMap.url != m.url ||
              writtenMap.rangeStart != m.rangeStart)) {
        out.add(
          m.keyUrl != null && m.iv == null
              ? HlsPart(
                  m.url,
                  rangeStart: m.rangeStart,
                  rangeEnd: m.rangeEnd,
                  keyUrl: m.keyUrl,
                  iv: sequenceIv(sequence),
                  isMap: true,
                )
              : m,
        );
        writtenMap = m;
      }
      int? start, end;
      if (range != null) {
        // Without "@" it goes on where the last part of the same file ended.
        start = range.$2 ?? (url == lastUrl ? lastEnd + 1 : 0);
        end = start + range.$1 - 1;
        lastEnd = end;
        lastUrl = url;
        range = null;
      }
      Uint8List? iv = keyIv;
      if (keyUrl != null && iv == null) iv = sequenceIv(sequence);
      out.add(
        HlsPart(
          url,
          rangeStart: start,
          rangeEnd: end,
          keyUrl: keyUrl,
          iv: keyUrl == null ? null : iv,
        ),
      );
      sequence++;
    }
  }
  return out;
}

/// The playlist with the sound of [variantUrl], when the master playlist keeps
/// it apart. Null when the sound is inside the picture's own parts.
/// [preferred]: the languages of the player's settings, best first.
String? selectHlsAudioUrl(
  String masterUrl,
  String body,
  String variantUrl, {
  String preferred = '',
}) {
  String? group;
  Map<String, String>? pending;
  final audio = <Map<String, String>>[];
  for (final raw in body.split('\n')) {
    final line = raw.trim();
    if (line.startsWith('#EXT-X-STREAM-INF:')) {
      pending = hlsAttributes(line);
    } else if (line.startsWith('#EXT-X-MEDIA:')) {
      final a = hlsAttributes(line);
      if (a['TYPE'] == 'AUDIO') audio.add(a);
    } else if (line.isNotEmpty && !line.startsWith('#') && pending != null) {
      if (resolveM3u8Reference(masterUrl, line) == variantUrl) {
        group = pending['AUDIO'];
      }
      pending = null;
    }
  }
  if (group == null) return null;
  final own = audio.where((a) => a['GROUP-ID'] == group).toList();
  if (own.isEmpty) return null;
  final pick =
      preferredLanguage(own, preferred, (a) => [a['LANGUAGE'], a['NAME']]) ??
      own.firstWhere((a) => a['DEFAULT'] == 'YES', orElse: () => own.first);
  final uri = pick['URI'];
  return uri == null || uri.isEmpty
      ? null
      : resolveM3u8Reference(masterUrl, uri);
}
