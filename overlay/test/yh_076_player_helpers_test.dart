import 'dart:io';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:mangayomi/models/chapter.dart';
import 'package:mangayomi/models/video.dart';
import 'package:mangayomi/services/get_video_list.dart';
import 'package:mangayomi/services/download_manager/m3u8/m3u8_downloader.dart';
import 'package:mangayomi/yomihub/player/mpv_conf_fix.dart';
import 'package:mangayomi/yomihub/player/web_stream.dart';
import 'package:mangayomi/yomihub/video/fmp4_join.dart';

void main() {
  test('a decoder that gives way to another is no error', () {
    expect(isDecoderFallbackNotice('Could not open codec.'), isTrue);
    expect(isDecoderFallbackNotice(' could not open codec'), isTrue);
    expect(isDecoderFallbackNotice('Failed to open https://a.test/x'), isFalse);
  });

  test('subtitle names fit every system and never meet', () {
    final used = <String>{};
    expect(subtitleFileName('Tiếng Việt', used), 'Tiếng Việt');
    expect(subtitleFileName('tiếng việt', used), 'tiếng việt 2');
    expect(subtitleFileName(r'..\..\a/b:c?', used), 'a b c');
    expect(subtitleFileName('Tab\tand\nline', used), 'Tab and line');
    expect(subtitleFileName(null, used), 'Sub');
    expect(subtitleFileName('', used), 'Sub 2');
    expect(subtitleFileName('x' * 300, used).length, 80);
    // Letters the pattern itself is written with stay in the name.
    expect(subtitleFileName('six0s', used), 'six0s');
  });

  test('a page may not send the app into the home network', () {
    for (final u in [
      'http://localhost/a.m3u8',
      'http://127.0.0.1:8080/a.m3u8',
      'http://192.168.1.1/a.mp4',
      'http://10.0.0.2/a.mp4',
      'http://172.20.0.1/a.mp4',
      'http://169.254.1.1/a.mp4',
      'http://[::1]/a.mp4',
      'http://[fe80::1]/a.mp4',
      'http://[fd00::1]/a.mp4',
      'http://tv.local/a.mp4',
      'http://[::]:8080/a.m3u8',
      'http://[::ffff:127.0.0.1]/a.m3u8',
      'http://[::ffff:c0a8:101]/a.m3u8',
      'http://2130706433/a.m3u8',
      'http://0x7f000001/a.m3u8',
    ]) {
      expect(YomiWebStreamFinder.isInside(u), isTrue, reason: u);
    }
    for (final u in [
      'https://10.example.com/a.m3u8',
      'https://cdn.test/a.m3u8',
      'http://172.32.0.1/a.mp4',
      'http://11.0.0.1/a.mp4',
      'https://fd-cdn.test/a.mp4',
      'https://[2606:4700::1111]/a.mp4',
    ]) {
      expect(YomiWebStreamFinder.isInside(u), isFalse, reason: u);
    }
  });

  test('servers asked for ahead are given out once and only while fresh', () async {
    final a = Chapter(mangaId: 1, name: 'a', url: '/a');
    final b = Chapter(mangaId: 1, name: 'b', url: '/b');
    var asked = 0;
    Future<List<Video>> load() async {
      asked++;
      return [Video('https://a.test/1.mp4', 'q', 'https://a.test/1.mp4')];
    }

    final t = DateTime(2026);
    NextEpisodeServers.ask(null, a, load, now: t);
    NextEpisodeServers.ask(null, a, load, now: t);
    expect(asked, 1);
    expect(await NextEpisodeServers.take(null, b, now: t), isNull);
    expect(await NextEpisodeServers.take(null, a, now: t), hasLength(1));
    expect(await NextEpisodeServers.take(null, a, now: t), isNull);

    NextEpisodeServers.ask(null, a, load, now: t);
    final late = t.add(const Duration(minutes: 5));
    expect(await NextEpisodeServers.take(null, a, now: late), isNull);

    // Too old to be used: asked again.
    NextEpisodeServers.ask(null, a, load, now: t);
    await pumpEventQueue();
    NextEpisodeServers.ask(null, a, load, now: late);
    expect(await NextEpisodeServers.take(null, a, now: late), hasLength(1));

    NextEpisodeServers.ask(null, a, () async => throw 'down', now: t);
    expect(await NextEpisodeServers.take(null, a, now: t), isNull);
  });

  test('a damaged fragmented film is not joined, its data is kept', () async {
    final dir = await Directory.systemTemp.createTemp('yh_join');
    addTearDown(() => dir.delete(recursive: true));
    final part = File('${dir.path}/TS_1.ts');
    final bytes = Uint8List.fromList([
      0, 0, 0, 16, ...'ftypiso5'.codeUnits, 0, 0, 0, 0,
      0, 0, 0xff, 0xff, ...'moov'.codeUnits, 1, 2, 3,
    ]);
    await part.writeAsBytes(bytes);
    expect(
      await joinFragmentedMp4([part.path], '${dir.path}/x.mp4'),
      isFalse,
    );
    final out = '${dir.path}/film.mp4';
    await joinFilmParts(out, dir.path, 1, 0);
    expect(await File(out).readAsBytes(), bytes);
    expect(File('$out.part').existsSync(), isFalse);
  });
}
