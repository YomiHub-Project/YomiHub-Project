import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:mangayomi/utils/log/logger.dart';
import 'package:mangayomi/yomihub/player/player_net.dart';

void main() {
  group('yh_071_player_data_uri_test', () {
    test('resolvePlayableSource decodes base64 HLS data URI to temp .m3u8 file', () async {
      final tmp = await Directory.systemTemp.createTemp('yh_071_data_uri_');
      try {
        const playlist = '#EXTM3U\n#EXT-X-VERSION:3\nhttps://cdn.example.com/seg1.ts\n';
        final encoded = base64Encode(utf8.encode(playlist));
        final uri = 'data:application/x-mpegURL;base64,$encoded';

        final resolved = await YomiPlayerNet.resolvePlayableSource(
          uri,
          isLocal: false,
          tempDir: tmp,
        );
        expect(resolved.isLocal, isTrue);
        expect(resolved.tempFilePath, isNotNull);
        expect(resolved.resource.endsWith('.m3u8'), isTrue);
        expect(File(resolved.resource).existsSync(), isTrue);
        expect(File(resolved.resource).readAsStringSync(), playlist);
      } finally {
        if (tmp.existsSync()) tmp.deleteSync(recursive: true);
      }
    });

    test('resolvePlayableSource passes normal http/local resources through unchanged', () async {
      const url = 'https://cdn.example.com/master.m3u8';
      final resolved = await YomiPlayerNet.resolvePlayableSource(url, isLocal: false);
      expect(resolved.resource, url);
      expect(resolved.isLocal, isFalse);
      expect(resolved.tempFilePath, isNull);
    });

    test('ffurl_read 0xffffff92/99 is classified as network warning with hint', () {
      const e92 = 'ffurl_read returned 0xffffff92';
      const e99 = 'ffurl_read returned 0xffffff99';
      expect(YomiPlayerNet.isPlayerNetworkError(e92), isTrue);
      expect(YomiPlayerNet.isPlayerNetworkError(e99), isTrue);
      expect(YomiPlayerNet.playerNetworkHint(e92), isNotNull);
      expect(
        AppLogger.classifyMessage(e92, LogLevel.warning),
        startsWith('[Lỗi Mạng]'),
      );
      expect(
        AppLogger.classifyMessage(e99, LogLevel.warning),
        startsWith('[Lỗi Mạng]'),
      );
    });
  });
}
