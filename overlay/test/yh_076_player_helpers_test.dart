import 'dart:io';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:mangayomi/services/download_manager/m3u8/m3u8_downloader.dart';
import 'package:mangayomi/yomihub/player/mpv_conf_fix.dart';
import 'package:mangayomi/yomihub/player/web_stream.dart';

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
    ]) {
      expect(YomiWebStreamFinder.isInside(u), isTrue, reason: u);
    }
    for (final u in [
      'https://10.example.com/a.m3u8',
      'https://cdn.test/a.m3u8',
      'http://172.32.0.1/a.mp4',
      'http://11.0.0.1/a.mp4',
      'https://fd-cdn.test/a.mp4',
    ]) {
      expect(YomiWebStreamFinder.isInside(u), isFalse, reason: u);
    }
  });

  test('a damaged fragmented film is refused, not half written', () async {
    final dir = await Directory.systemTemp.createTemp('yh_join');
    addTearDown(() => dir.delete(recursive: true));
    await File('${dir.path}/TS_1.ts').writeAsBytes(
      Uint8List.fromList([
        0, 0, 0, 16, ...'ftypiso5'.codeUnits, 0, 0, 0, 0,
        0, 0, 0xff, 0xff, ...'moov'.codeUnits, 1, 2, 3,
      ]),
    );
    final out = '${dir.path}/film.mp4';
    Object? error;
    try {
      await joinFilmParts(out, dir.path, 1, 0);
    } catch (e) {
      error = e;
    }
    expect(error != null || !File(out).existsSync(), isTrue);
  });
}
