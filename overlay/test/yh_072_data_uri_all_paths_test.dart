import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:mangayomi/services/download_manager/m3u8/m3u8_downloader.dart';
import 'package:mangayomi/yomihub/player/yomi_mini_player.dart';

void main() {
  group('yh_072_data_uri_all_paths_test', () {
    test('M3u8Downloader detects and decodes base64 HLS data URIs', () {
      const playlist = '#EXTM3U\n#EXT-X-VERSION:3\nhttps://cdn.example.com/seg1.ts\n';
      final b64 = base64Encode(utf8.encode(playlist));
      final dataUri = 'data:application/x-mpegURL;base64,$b64';
      final unpadded = 'data:application/vnd.apple.mpegurl;base64,${b64.replaceAll('=', '')}';

      expect(M3u8Downloader.isM3u8Source(dataUri), isTrue);
      expect(M3u8Downloader.isM3u8Source(unpadded), isTrue);
      expect(M3u8Downloader.decodeDataM3u8Uri(dataUri), playlist);
      expect(M3u8Downloader.decodeDataM3u8Uri(unpadded), playlist);

      expect(M3u8Downloader.isM3u8Source('https://cdn.example.com/video.mp4'), isFalse);
      expect(
        M3u8Downloader.isM3u8Source('data:text/plain;base64,${base64Encode(utf8.encode('hello'))}'),
        isFalse,
      );
    });

    test('YomiMiniPlayer.close deletes handed-off temp playlist files', () async {
      final dir = await Directory.systemTemp.createTemp('yh_072_mini_');
      try {
        final f = File('${dir.path}${Platform.pathSeparator}stream.m3u8');
        await f.writeAsString('#EXTM3U\n');
        expect(f.existsSync(), isTrue);

        YomiMiniPlayer.trackTempFilesForTest([f.path]);
        await YomiMiniPlayer.close();
        expect(f.existsSync(), isFalse);

        final playerSrc = File('lib/modules/anime/anime_player_view.dart')
            .readAsStringSync()
            .replaceAll('\r\n', '\n');
        expect(playerSrc, contains('tempFiles: List<String>.of(_yhTempMediaFiles)'));
      } finally {
        if (dir.existsSync()) dir.deleteSync(recursive: true);
      }
    });

    test('Shorts, Booru video, and Download provider wire data URI resolution', () {
      final shortsSrc = File('lib/yomihub/player/yomi_shorts.dart').readAsStringSync();
      final booruSrc = File('lib/yomihub/booru/booru_host_wiring.dart').readAsStringSync();
      final dlSrc = File('lib/modules/manga/download/providers/download_provider.dart').readAsStringSync();

      expect(shortsSrc, contains('YomiPlayerNet.resolvePlayableSource'));
      expect(shortsSrc, contains('playbackMedia('));
      expect(booruSrc, contains('YomiPlayerNet.resolvePlayableSource'));
      expect(booruSrc, contains('playbackMedia('));
      expect(dlSrc, contains('M3u8Downloader.isM3u8Source'));
    });
  });
}
