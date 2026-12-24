// A film that plays must also download (RoPhim, Android emulator, 24/12).
import 'dart:io';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:mangayomi/models/chapter.dart';
import 'package:mangayomi/services/download_manager/download_isolate_pool.dart';
import 'package:mangayomi/services/download_manager/m3u8/m3u8_downloader.dart';
import 'package:mangayomi/modules/manga/download/providers/download_gate.dart';
import 'package:mangayomi/yomihub/extensions/url_override.dart';
import 'package:mangayomi/yomihub/net/doh_fallback.dart';
import 'package:mangayomi/yomihub/net/http2_proxy.dart';

const list = '#EXTM3U\n#EXTINF:4,\n1.ts\n#EXTINF:4,\n2.ts\n#EXT-X-ENDLIST';

void main() {
  final realClient = M3u8Downloader.httpClient;
  late List<String> asked;

  void answer(http.Response Function(Uri) reply) {
    asked = [];
    M3u8Downloader.httpClient = MockClient((r) async {
      asked.add('${r.url}');
      return reply(r.url);
    });
  }

  setUp(() {
    YomiDohFallback.systemLookup = (h) async => [];
    M3u8Downloader.retryPauses = List.filled(2, Duration.zero);
  });
  tearDown(() {
    M3u8Downloader.httpClient = realClient;
    YomiHttp2Proxy.resetForTest();
    YomiDohFallback.resetForTest();
  });

  Future<List<String>> segments(String url) async => [
    for (final s in await M3u8Downloader(
      m3u8Url: url,
      downloadDir: 'x',
      fileName: 'x.mp4',
      chapter: Chapter(mangaId: 1, name: 'Tập 1'),
      subtitles: null,
    ).segmentsForTest())
      s.url,
  ];

  test('a host that only speaks HTTP/2 goes through the bridge', () async {
    YomiHttp2Proxy.localPort = 4321;
    answer((_) => http.Response(list, 200));
    final got = await segments('https://a.streamc.xyz/v/i.m3u8');
    expect(asked.single, startsWith('http://127.0.0.1:4321/yh_h2?u='));
    expect(got, everyElement(startsWith('http://127.0.0.1:4321/yh_h2?u=')));
    expect(got.first, contains(Uri.encodeComponent('https://a.streamc.xyz/v/1.ts')));
  });

  test('a relative variant behind a bridge belongs to the film host', () async {
    answer(
      (u) => http.Response(
        u.path == '/yh_hls'
            ? '#EXTM3U\n#EXT-X-STREAM-INF:BANDWIDTH=1000000\n720p/i.m3u8'
            : list,
        200,
      ),
    );
    final inner = Uri.encodeComponent('http://127.0.0.2/v/master.m3u8');
    expect(await segments('http://127.0.0.1:1/yh_hls?u=$inner&h='), [
      'http://127.0.0.2/v/720p/1.ts',
      'http://127.0.0.2/v/720p/2.ts',
    ]);
  });

  test('a host that answers 404 at first still downloads', () async {
    M3u8Downloader.retryPauses = const [
      Duration(milliseconds: 60),
      Duration(milliseconds: 60),
    ];
    final began = DateTime.now();
    answer(
      (_) => DateTime.now().difference(began).inMilliseconds < 50
          ? http.Response('', 404)
          : http.Response(list, 200),
    );
    expect(await segments('http://127.0.0.2/v/i.m3u8'), hasLength(2));
    expect(asked, hasLength(2));
  });

  test('a server without a playlist leaves no folder behind', () async {
    final dir = Directory.systemTemp.createTempSync('yh_dl');
    addTearDown(() => dir.deleteSync(recursive: true));
    answer((_) => http.Response('', 404));
    await expectLater(
      M3u8Downloader(
        m3u8Url: 'http://127.0.0.2/v/i.m3u8',
        downloadDir: '${dir.path}/x',
        fileName: '${dir.path}/x.mp4',
        chapter: Chapter(mangaId: 1, name: 'Tập 1'),
        subtitles: null,
      ).download((_) {}),
      throwsA(isA<Exception>()),
    );
    expect(dir.listSync(), isEmpty);
  });

  test('a block page that mentions #EXT is not a playlist', () async {
    answer((_) => http.Response('<html>/* #EXT */ blocked</html>', 200));
    await expectLater(
      segments('http://127.0.0.2/v/i.m3u8'),
      throwsA(isA<Exception>()),
    );
  });

  test('relative segments behind a bridge belong to the film host', () async {
    answer((_) => http.Response(list, 200));
    final inner = Uri.encodeComponent('http://127.0.0.2/v/i.m3u8');
    expect(await segments('http://127.0.0.1:1/yh_hls?u=$inner&h='), [
      'http://127.0.0.2/v/1.ts',
      'http://127.0.0.2/v/2.ts',
    ]);
  });

  test('the error names the host and the status', () async {
    answer((_) => http.Response('no', 404));
    await expectLater(
      segments('http://127.0.0.2/i.m3u8'),
      throwsA(predicate((e) => '$e'.contains('127.0.0.2/i.m3u8 (HTTP 404)'))),
    );
  });

  test('a block page is not a list of segments', () async {
    answer((_) => http.Response('<html>blocked</html>', 200));
    await expectLater(
      segments('http://127.0.0.2/i.m3u8'),
      throwsA(isA<M3u8DownloaderException>()),
    );
  });

  test('a segment disguised as a picture loses its picture header', () {
    final ts = Uint8List(188 * 4);
    for (var i = 0; i < 4; i++) {
      ts[i * 188] = 0x47;
    }
    final png = [0x89, 0x50, 0x4E, 0x47, ...List.filled(66, 1)];
    expect(disguisedTsOffset(Uint8List.fromList([...png, ...ts])), 70);
    expect(disguisedTsOffset(ts), 0);
    expect(disguisedTsOffset(Uint8List.fromList(png)), 0);
  });

  test('a playlist is recognised by its content, not its address', () async {
    Future<bool> probe(http.Response Function(Uri) reply) {
      answer(reply);
      return M3u8Downloader.answersWithPlaylist('http://127.0.0.2/v/stream', {});
    }

    expect(await probe((_) => http.Response(list, 200)), isTrue);
    expect(
      await probe(
        (_) => http.Response(
          '',
          200,
          headers: {'content-type': 'application/vnd.apple.mpegurl'},
        ),
      ),
      isTrue,
    );
    expect(await probe((_) => http.Response('\x00\x00\x00 ftypisom', 200)), isFalse);
    expect(await probe((_) => http.Response('<html>', 200)), isFalse);
    expect(
      await probe((_) => throw const SocketException('refused')),
      isFalse,
    );
  });

  test('a playlist or a web page is not a film', () {
    List<int> bytes(String s) => s.codeUnits;
    for (final text in [
      '#EXTM3U\n#EXTINF:4,',
      '\u00EF\u00BB\u00BF#EXTM3U',
      '\n<!DOCTYPE html>',
      '<html lang="vi">',
    ]) {
      expect(isNotAFilm(bytes(text)), isTrue, reason: text);
    }
    expect(isNotAFilm([0, 0, 0, 0x20, ...bytes('ftypisom')]), isFalse);
    expect(isNotAFilm([0x1A, 0x45, 0xDF, 0xA3]), isFalse);
    expect(isNotAFilm([0x47, 0x40, 0x11]), isFalse);
  });

  test('a notice shows the cause, not the chain of exceptions', () {
    final e = M3u8DownloaderException(
      'Failed to get TS list',
      M3u8DownloaderException(
        'Operation failed after 3 attempts',
        M3u8DownloaderException('Failed to load m3u8 body from a.b (HTTP 404)'),
      ),
    );
    expect(shortDownloadError(e), 'Failed to load m3u8 body from a.b (HTTP 404)');
  });

  test("the app's own bridge address is sent as it is", () {
    final film = Uri.encodeComponent('https://a.kvp1202.com/x/index.m3u8');
    for (final path in ['yh_hls', 'yh_seg', 'yh_h2', 'yh_chunk']) {
      final url = 'http://127.0.0.1:4321/$path?u=$film&h=e30=';
      expect(YomiUrlOverride.sanitizeUrl(url), url);
    }
    expect(
      YomiUrlOverride.sanitizeUrl('https://a.b/$film'),
      'https://a.kvp1202.com/x/index.m3u8',
    );
  });

  test('a digit after a short ending inside a host is not a missing slash', () {
    String fix(String u) => YomiUrlOverride.sanitizeUrl(u);
    for (final u in [
      'https://s34.cc3t.net/chapters/b1/1.jpg',
      'https://s1.to1.example.com/a',
    ]) {
      expect(fix(u), u);
    }
    expect(fix('https://mimihentai.net24403'), 'https://mimihentai.net/24403');
    expect(fix('https://mimihentai.net24403/x?p=1'), 'https://mimihentai.net/24403/x?p=1');
  });
}
