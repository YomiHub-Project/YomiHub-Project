import 'package:flutter_test/flutter_test.dart';
import 'package:mangayomi/services/download_manager/m3u8/m3u8_downloader.dart';

void main() {
  test('takes the best quality wherever BANDWIDTH stands in the line', () {
    const body = '#EXTM3U\n'
        '#EXT-X-STREAM-INF:BANDWIDTH=493000,RESOLUTION=224x100\nlow.m3u8\n'
        '#EXT-X-STREAM-INF:AVERAGE-BANDWIDTH=9,BANDWIDTH=2468000\nbest.m3u8\n'
        '#EXT-X-STREAM-INF:RESOLUTION=448x200, BANDWIDTH=932000\nmid.m3u8\n'
        '#EXT-X-STREAM-INF:BANDWIDTH=68000,CODECS="mp4a.40.2"\nsound.m3u8\n';
    expect(
      selectM3u8VariantUrl('https://a.b/c/m.m3u8', body),
      'https://a.b/c/best.m3u8',
    );
  });
}
