import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:mangayomi/models/video.dart';
import 'package:mangayomi/services/get_video_list.dart';
import 'package:mangayomi/yomihub/library/library_badge_stats.dart';
import 'package:mangayomi/yomihub/player/web_stream.dart';

Map<String, Object?> url(String u, {String page = 'https://embed.test/e/1'}) =>
    {'kind': 'url', 'url': u, 'page': page, 'ua': 'UA'};

void main() {
  tearDown(YomiWebStream.resetForTest);

  YomiWebStreamFinder finder(
    void Function(Video) found, {
    Map<String, WebStreamKind> kinds = const {},
    void Function()? protected,
    List<(String, Map<String, String>)>? asked,
    bool needsCookie = false,
  }) => YomiWebStreamFinder(
    quality: 'DU',
    onFound: found,
    onProtected: protected,
    clipPatience: const Duration(milliseconds: 50),
    cookies: (_) async => 'a=1',
    probe: (u, h) async {
      asked?.add((u, Map.of(h)));
      if (needsCookie && h['Cookie'] == null) return WebStreamKind.no;
      return kinds[u] ?? WebStreamKind.no;
    },
  );
  Future<void> settle([int ms = 5]) =>
      Future<void>.delayed(Duration(milliseconds: ms));

  test('the film is handed over with the headers of its frame', () async {
    final got = <Video>[];
    final f = finder(
      got.add,
      kinds: {'https://cdn.test/a/master.m3u8': WebStreamKind.film},
    );
    f.onMessage({
      'kind': 'sub',
      'url': 'https://cdn.test/vi.vtt',
      'label': 'Vi',
    });
    f.onMessage(url('https://cdn.test/a/master.m3u8'));
    await settle();
    expect(got.single.url, 'https://cdn.test/a/master.m3u8');
    expect(got.single.quality, 'DU');
    expect(got.single.headers, {
      'Referer': 'https://embed.test/',
      'User-Agent': 'UA',
    });
    expect(got.single.subtitles!.single.label, 'Vi');
  });

  test('cookies go along only where the site asks for them', () async {
    final got = <Video>[];
    finder(
      got.add,
      kinds: {'https://cdn.test/film.m3u8': WebStreamKind.film},
      needsCookie: true,
    ).onMessage(url('https://cdn.test/film.m3u8'));
    await settle();
    expect(got.single.headers!['Cookie'], 'a=1');
  });

  test('an advert does not win over the film that follows', () async {
    final got = <Video>[];
    final f = finder(
      got.add,
      kinds: {
        'https://cdn.test/promo.mp4': WebStreamKind.clip,
        'https://cdn.test/film.m3u8': WebStreamKind.film,
      },
    );
    f.onMessage(url('https://cdn.test/promo.mp4'));
    await settle();
    f.onMessage(url('https://cdn.test/film.m3u8'));
    await settle(80);
    expect(got.map((v) => v.url), ['https://cdn.test/film.m3u8']);
  });

  test('an advert alone is never taken (HihiSex, 0.7.7)', () async {
    final got = <Video>[];
    finder(
      got.add,
      kinds: {'https://cdn.test/banner.mp4': WebStreamKind.advert},
    ).onMessage({
      'kind': 'url',
      'url': 'https://cdn.test/banner.mp4',
      'page': 'https://player.test/e/1',
      'ua': 'UA',
      'video': true,
    });
    await Future<void>.delayed(const Duration(milliseconds: 200));
    expect(got, isEmpty);
  });

  test('a short video alone is taken after a while', () async {
    final got = <Video>[];
    final f = finder(
      got.add,
      kinds: {'https://cdn.test/short.mp4': WebStreamKind.clip},
    );
    f.onMessage(url('https://cdn.test/short.mp4'));
    await settle();
    expect(got, isEmpty);
    await settle(80);
    expect(got.single.url, 'https://cdn.test/short.mp4');
  });

  test('adverts, pictures and parts are never tried', () async {
    final asked = <(String, Map<String, String>)>[];
    final f = finder((_) {}, asked: asked);
    for (final u in [
      'https://x.doubleclick.net/a.mp4',
      'https://a.test/vast/list.m3u8',
      'https://a.test/hls/seg-1.ts',
      'https://a.test/playlist.jpg',
      'https://a.test/page.html',
    ]) {
      f.onMessage(url(u));
    }
    await settle();
    expect(asked, isEmpty);
  });

  test('a refused address is tried once more with Origin', () async {
    final asked = <(String, Map<String, String>)>[];
    finder((_) {}, asked: asked).onMessage(url('https://cdn.test/film.m3u8'));
    await settle();
    expect(asked.map((a) => a.$2['Origin']), [
      null,
      'https://embed.test',
      'https://embed.test',
      null,
    ]);
    expect(asked.map((a) => a.$2['Cookie']), [null, null, 'a=1', 'a=1']);
  });

  test('a list the page put together goes on as a data address', () async {
    const text = '#EXTM3U\n#EXTINF:9,\nhttps://cdn.test/1.ts\n#EXT-X-ENDLIST';
    final data =
        'data:application/x-mpegurl;base64,${base64Encode(utf8.encode(text))}';
    final got = <Video>[];
    finder(got.add, kinds: {data: WebStreamKind.film}).onMessage({
      'kind': 'list',
      'url': '',
      'text': text,
      'page': 'https://embed.test/e/1',
      'ua': 'UA',
    });
    await settle();
    expect(got.single.url, data);
  });

  test('DRM ends the search, unless a film without a key turns up', () async {
    final patience = YomiWebStreamFinder.keyPatience;
    YomiWebStreamFinder.keyPatience = const Duration(milliseconds: 30);
    addTearDown(() => YomiWebStreamFinder.keyPatience = patience);
    var protected = 0;
    final got = <Video>[];
    YomiWebStreamFinder start() => finder(
      got.add,
      kinds: {'https://cdn.test/film.m3u8': WebStreamKind.film},
      protected: () => protected++,
    );
    final locked = start()..onMessage({'kind': 'drm'});
    await settle(80);
    locked.onMessage(url('https://cdn.test/film.m3u8'));
    await settle();
    expect(protected, 1);
    expect(got, isEmpty);

    // Only the advert before it asked for a key.
    start()
      ..onMessage({'kind': 'drm'})
      ..onMessage(url('https://cdn.test/film.m3u8'));
    await settle(80);
    expect(protected, 1);
    expect(got, hasLength(1));
  });

  test(
    'YouTube keeps its own player; a page that failed is not tried again',
    () {
      expect(
        YomiWebStream.canLookInto('https://m.youtube.com/watch?v=x'),
        isFalse,
      );
      expect(YomiWebStream.canLookInto('https://youtu.be/x'), isFalse);
      expect(YomiWebStream.canLookInto('https://notyoutube.com/x'), isTrue);
      expect(YomiWebStream.canLookInto(''), isFalse);
      YomiWebStream.remember('p', Video('u', 'q', 'u'));
      expect(YomiWebStream.cached('p')?.url, 'u');
      YomiWebStream.markWebOnly('p');
      expect(YomiWebStream.cached('p'), isNull);
      expect(YomiWebStream.isWebOnly('p'), isTrue);
    },
  );

  group('probeWebStream', () {
    late HttpServer server;
    late String base;
    final bodies = <String, List<int>>{};
    setUp(() async {
      server = await HttpServer.bind(InternetAddress.loopbackIPv4, 0);
      base = 'http://127.0.0.1:${server.port}';
      server.listen((r) async {
        var body = bodies[r.uri.path];
        r.response.statusCode = body == null ? 404 : 200;
        final range = RegExp(r'bytes=(\d+)-(\d+)')
            .firstMatch(r.headers.value('range') ?? '');
        if (body != null && range != null && r.uri.path.endsWith('.mp4')) {
          final from = int.parse(range[1]!), all = body.length;
          body = body.sublist(from, (int.parse(range[2]!) + 1).clamp(0, all));
          r.response.statusCode = 206;
          r.response.headers.set('content-range', 'bytes $from-/$all');
        }
        r.response.headers.contentType = r.uri.path == '/block.m3u8'
            ? ContentType.html
            : ContentType.binary;
        r.response.add(body ?? const []);
        await r.response.close();
      });
    });
    tearDown(() => server.close(force: true));

    String list(int parts, {bool end = true}) =>
        '#EXTM3U\n${[for (var i = 0; i < parts; i++) '#EXTINF:10.0,\ns$i.ts\n'].join()}${end ? '#EXT-X-ENDLIST' : ''}';

    test('film, clip, live and block page', () async {
      bodies
        ..clear()
        ..['/s0.ts'] = List.filled(188 * 4, 0x47)
        ..['/film.m3u8'] = utf8.encode(list(30))
        ..['/clip.m3u8'] = utf8.encode(list(9))
        ..['/advert.m3u8'] = utf8.encode(list(3))
        ..['/live.m3u8'] = utf8.encode(list(3, end: false))
        ..['/master.m3u8'] = utf8.encode(
          '#EXTM3U\n#EXT-X-STREAM-INF:BANDWIDTH=1\nfilm.m3u8\n',
        )
        ..['/dead/film.m3u8'] = utf8.encode(list(30))
        ..['/block.m3u8'] = utf8.encode(list(30));
      Future<WebStreamKind> ask(String p) =>
          probeWebStream('$base$p', const {});
      expect(await ask('/film.m3u8'), WebStreamKind.film);
      expect(await ask('/master.m3u8'), WebStreamKind.film);
      expect(await ask('/clip.m3u8'), WebStreamKind.clip);
      expect(await ask('/advert.m3u8'), WebStreamKind.advert);
      expect(await ask('/live.m3u8'), WebStreamKind.film);
      expect(await ask('/dead/film.m3u8'), WebStreamKind.no);
      expect(await ask('/block.m3u8'), WebStreamKind.no);
      expect(await ask('/none.m3u8'), WebStreamKind.no);
    });

    test('the length of an MP4 tells a banner from a clip', () async {
      List<int> u32(int n) => [
        n >> 24 & 255,
        n >> 16 & 255,
        n >> 8 & 255,
        n & 255,
      ];
      List<int> box(String t, List<int> b) => [
        ...u32(b.length + 8),
        ...t.codeUnits,
        ...b,
      ];
      List<int> moov(int s) => box(
        'moov',
        box('mvhd', [
          ...List.filled(12, 0),
          ...u32(1000),
          ...u32(s * 1000),
          ...List.filled(80, 0),
        ]),
      );
      final ftyp = box('ftyp', [...'isom'.codeUnits, 0, 0, 2, 0]);
      final mdat = box('mdat', List.filled(700 << 10, 1));
      bodies
        ..['/banner.mp4'] = [...ftyp, ...moov(10), ...mdat]
        ..['/banner-end.mp4'] = [...ftyp, ...mdat, ...moov(10)]
        ..['/clip.mp4'] = [...ftyp, ...moov(90), ...mdat]
        ..['/fragmented.mp4'] = [...ftyp, ...moov(0), ...mdat];
      Future<WebStreamKind> ask(String p) =>
          probeWebStream('$base$p', const {});
      expect(await ask('/banner.mp4'), WebStreamKind.advert);
      expect(await ask('/banner-end.mp4'), WebStreamKind.advert);
      expect(await ask('/clip.mp4'), WebStreamKind.clip);
      expect(await ask('/fragmented.mp4'), WebStreamKind.clip);
    });

    test('parts that are pictures stay with the page (HihiSex)', () async {
      const png = [0x89, 0x50, 0x4E, 0x47, 0x0D, 0x0A, 0x1A, 0x0A];
      final ts = [
        for (var i = 0; i < 8; i++) ...[0x47, ...List.filled(187, 0)],
      ];
      bodies
        ..clear()
        ..['/film.m3u8'] = utf8.encode(list(30))
        ..['/s0.ts'] = [...png, ...List.filled(9000, 0)];
      Future<WebStreamKind> ask() =>
          probeWebStream('$base/film.m3u8', const {});
      expect(await ask(), WebStreamKind.no);
      // a picture in front of the film, short and longer than the first bytes
      bodies['/s0.ts'] = [...png, ...List.filled(62, 0), ...ts];
      expect(await ask(), WebStreamKind.film);
      bodies['/s0.ts'] = [...png, ...List.filled(9000, 0), ...ts];
      expect(await ask(), WebStreamKind.film);
    });
  }, skip: Platform.environment['YH_NO_RUST'] == '1');

  test('a real picture is told apart from a disguised part', () {
    final ts = [
      for (var i = 0; i < 4; i++) ...[0x47, ...List.filled(187, 0)],
    ];
    const jpeg = [0xFF, 0xD8, 0xFF, 0xE0];
    const webp = [0x52, 0x49, 0x46, 0x46, 9, 9, 9, 9, 0x57, 0x45, 0x42, 0x50];
    expect(isOnlyPicture([...jpeg, ...List.filled(900, 1)]), isTrue);
    expect(isOnlyPicture([...webp, ...List.filled(900, 1)]), isTrue);
    const bmp = [0x42, 0x4D, 9, 9, 9, 9, 0, 0, 0, 0, 54, 0, 0, 0, 40];
    expect(isOnlyPicture([...bmp, ...List.filled(900, 1)]), isTrue);
    expect(isOnlyPicture([...bmp, ...List.filled(30, 1), ...ts]), isFalse);
    expect(isOnlyPicture([...jpeg, ...List.filled(30, 1), ...ts]), isFalse);
    expect(isOnlyPicture(ts), isFalse);
    expect(isOnlyPicture(const []), isFalse);
  });

  test('a film the system refuses to open is told apart', () async {
    Future<void> refuse(int code) => checkLocalFilmReadable(
      'x',
      open: (_) async => throw FileSystemException('x', 'x', OSError('', code)),
    );
    await expectLater(refuse(13), throwsA(isA<LocalFilmDeniedException>()));
    await refuse(2);
  });

  test('the download count runs apart while a timer is going', () async {
    final timer = Timer.periodic(const Duration(milliseconds: 1), (_) {});
    final counts = await countDownloadedApart([1, 2, 3], [7, 7, 8], {1, 3});
    timer.cancel();
    expect(counts, {7: 1, 8: 1});
  });

  test('a slow count rests longer', () {
    expect(badgeStatsPause(0), const Duration(milliseconds: 800));
    expect(badgeStatsPause(3000), const Duration(seconds: 30));
    expect(badgeStatsPause(300), const Duration(seconds: 3));
  });
}
