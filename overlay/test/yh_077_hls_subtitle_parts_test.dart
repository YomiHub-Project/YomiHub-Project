// 0.7.7: subtitles of an HLS film that are encrypted, cut by byte ranges or
// listed once for each picture quality.
import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:encrypt/encrypt.dart' as enc;
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:mangayomi/models/chapter.dart';
import 'package:mangayomi/services/download_manager/m3u8/m3u8_downloader.dart';
import 'package:mangayomi/yomihub/net/doh_fallback.dart';
import 'package:mangayomi/yomihub/video/hls_subtitles.dart';

const _host = 'http://127.0.0.2/v';
const _master =
    '#EXTM3U\n'
    '#EXT-X-MEDIA:TYPE=SUBTITLES,GROUP-ID="lo",NAME="Tiếng Việt",LANGUAGE="vi",URI="lo.m3u8"\n'
    '#EXT-X-MEDIA:TYPE=SUBTITLES,GROUP-ID="hi",NAME="Tiếng Việt",LANGUAGE="vi",URI="hi.m3u8"\n'
    '#EXT-X-STREAM-INF:BANDWIDTH=1,SUBTITLES="lo"\n1.m3u8\n'
    '#EXT-X-STREAM-INF:BANDWIDTH=9,SUBTITLES="hi"\n9.m3u8\n';
const _film = '#EXTM3U\n#EXTINF:4,\n1.ts\n#EXT-X-ENDLIST';

String _cue(int s, String text) =>
    'WEBVTT\n\n00:00:0$s.000 --> 00:00:0$s.900\n$text\n';

void main() {
  final realClient = M3u8Downloader.httpClient;
  late Directory dir;

  setUp(() {
    dir = Directory.systemTemp.createTempSync('yh_sub');
    YomiDohFallback.systemLookup = (h) async => [];
    M3u8Downloader.retryPauses = List.filled(2, Duration.zero);
  });
  tearDown(() {
    M3u8Downloader.httpClient = realClient;
    YomiDohFallback.resetForTest();
    dir.deleteSync(recursive: true);
  });

  /// The text of the only subtitle file that the film gets.
  Future<String> saved(
    String list,
    http.Response Function(http.Request) part,
  ) async {
    M3u8Downloader.httpClient = MockClient((r) async {
      http.Response text(String s) => http.Response.bytes(utf8.encode(s), 200);
      return switch (r.url.path) {
        '/v/m.m3u8' => text(_master),
        '/v/9.m3u8' => text(_film),
        '/v/hi.m3u8' => text(list),
        _ => part(r),
      };
    });
    final film = M3u8Downloader(
      m3u8Url: '$_host/m.m3u8',
      downloadDir: '${dir.path}/x',
      fileName: '${dir.path}/x.mp4',
      headers: {'range': 'bytes=0-'},
      chapter: Chapter(mangaId: 1, name: 'Tập 1'),
      subtitles: null,
    );
    await film.segmentsForTest();
    await film.saveSubtitles();
    final files = dir.listSync(recursive: true).whereType<File>().toList();
    expect(files, hasLength(1));
    return files.single.readAsStringSync();
  }

  test('only the group of the quality in use is taken', () {
    List<String> urls(String? v) => [
      for (final s in hlsSubtitles('$_host/m.m3u8', _master, variantUrl: v))
        s.url.split('/').last,
    ];
    expect(urls('$_host/9.m3u8'), ['hi.m3u8']);
    expect(urls('$_host/1.m3u8'), ['lo.m3u8']);
    expect(urls(null), ['lo.m3u8', 'hi.m3u8']);
  });

  test('AES-128 parts are decrypted', () async {
    final key = Uint8List.fromList(List.generate(16, (i) => i + 1));
    final iv = Uint8List(16)..[15] = 7;
    final locked = enc.Encrypter(enc.AES(enc.Key(key), mode: enc.AESMode.cbc))
        .encryptBytes(utf8.encode(_cue(1, 'Xin chào')), iv: enc.IV(iv))
        .bytes;
    final text = await saved(
      '#EXTM3U\n#EXT-X-KEY:METHOD=AES-128,URI="k",'
      'IV=0x00000000000000000000000000000007\n#EXTINF:4,\na.vtt\n#EXT-X-ENDLIST',
      (r) => http.Response.bytes(r.url.path == '/v/k' ? key : locked, 200),
    );
    expect(text, contains('Xin chào'));
  });

  for (final obeys in [true, false]) {
    test('byte ranges (host obeys them: $obeys)', () async {
      final a = utf8.encode(_cue(1, 'Một')), b = utf8.encode(_cue(2, 'Hai'));
      final whole = [...a, ...b];
      final asked = <String?>[];
      final text = await saved(
        '#EXTM3U\n#EXTINF:4,\n#EXT-X-BYTERANGE:${a.length}@0\nall.vtt\n'
        '#EXTINF:4,\n#EXT-X-BYTERANGE:${b.length}@${a.length}\nall.vtt\n'
        '#EXT-X-ENDLIST',
        (r) {
          final range = r.headers['Range'] ?? r.headers['range'];
          asked.add(range);
          if (!obeys) return http.Response.bytes(whole, 200);
          final m = RegExp(r'bytes=(\d+)-(\d+)').firstMatch(range!)!;
          return http.Response.bytes(
            whole.sublist(int.parse(m[1]!), int.parse(m[2]!) + 1),
            206,
          );
        },
      );
      expect(asked, [
        'bytes=0-${a.length - 1}',
        'bytes=${a.length}-${whole.length - 1}',
      ]);
      expect('Một'.allMatches(text), hasLength(1));
      expect('Hai'.allMatches(text), hasLength(1));
    });
  }

  test('the 33-bit clock may start again in the middle of the film', () {
    String part(int ticks) =>
        'WEBVTT\nX-TIMESTAMP-MAP=MPEGTS:$ticks,LOCAL:00:00:00.000\n\n'
        '00:00:01.000 --> 00:00:02.000\n$ticks\n';
    const top = 1 << 33;
    final out = joinWebVtt([part(top - 450000), part(450000)]);
    expect(out, contains('00:00:01.000 -->'));
    expect(out, contains('00:00:11.000 -->'));
  });
}
