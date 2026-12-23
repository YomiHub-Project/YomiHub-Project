import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:mangayomi/yomihub/player/player_net.dart';

void main() {
  group('yh_074_data_uri_normalize_test (Issue #3 item 4)', () {
    test('resolvePlayableSource decodes unpadded and base64url HLS data URIs', () async {
      final tmp = await Directory.systemTemp.createTemp('yh_074_data_uri_');
      try {
        const playlist = '#EXTM3U\n#EXT-X-VERSION:3\nhttps://cdn.example.com/seg_01.ts?a=1&b=2\n';
        final unpadded = base64Encode(utf8.encode(playlist)).replaceAll('=', '');
        final urlSafe = base64UrlEncode(utf8.encode(playlist)).replaceAll('=', '');

        final r1 = await YomiPlayerNet.resolvePlayableSource(
          'data:application/x-mpegURL;base64,$unpadded',
          isLocal: false,
          tempDir: tmp,
        );
        expect(r1.isLocal, isTrue);
        expect(r1.resource.endsWith('.m3u8'), isTrue);
        expect(File(r1.resource).readAsStringSync(), playlist);

        final r2 = await YomiPlayerNet.resolvePlayableSource(
          'data:application/vnd.apple.mpegurl;base64,$urlSafe',
          isLocal: false,
          tempDir: tmp,
        );
        expect(r2.isLocal, isTrue);
        expect(r2.resource.endsWith('.m3u8'), isTrue);
        expect(File(r2.resource).readAsStringSync(), playlist);

        // Whitespace / newline-wrapped base64 payload
        final wrapped = '${unpadded.substring(0, 12)}\n  ${unpadded.substring(12)}';
        final r3 = await YomiPlayerNet.resolvePlayableSource(
          'data:application/x-mpegURL;base64,$wrapped',
          isLocal: false,
          tempDir: tmp,
        );
        expect(r3.isLocal, isTrue);
        expect(File(r3.resource).readAsStringSync(), playlist);
      } finally {
        if (tmp.existsSync()) tmp.deleteSync(recursive: true);
      }
    });
  });
}
