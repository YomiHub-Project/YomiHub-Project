import 'package:flutter_test/flutter_test.dart';
import 'package:mangayomi/yomihub/net/http2_proxy.dart';
import 'package:mangayomi/yomihub/player/player_open_state.dart';

void main() {
  test('segments, keys and maps on another host stay on the HTTP/2 bridge', () {
    final out = YomiHttp2Proxy.rewritePlaylist(
      '#EXTM3U\n'
      '#EXT-X-KEY:METHOD=AES-128,URI="https://key.example/k"\n'
      '#EXTINF:4,\n'
      'https://cdn15.example/a.ts?t=1\n'
      '#EXTINF:4,\n'
      'b.ts\n'
      '#EXTINF:4,\n'
      'http://127.0.0.1:9/yh_seg?u=x\n',
      Uri.parse('https://embed.example/p/index.m3u8'),
      'HDR',
      port: 4000,
    ).split('\n');
    const bridge = 'http://127.0.0.1:4000/yh_h2?u=';
    expect(out[1], contains('URI="$bridge${Uri.encodeComponent('https://key.example/k')}&h=HDR"'));
    expect(out[3], '$bridge${Uri.encodeComponent('https://cdn15.example/a.ts?t=1')}&h=HDR');
    expect(out[5], '$bridge${Uri.encodeComponent('https://embed.example/p/b.ts')}&h=HDR');
    expect(out[7], 'http://127.0.0.1:9/yh_seg?u=x');
  });

  test('failures of different segments on one host are the same kind', () {
    String kind(String url) => YhPlayerOpenState.errorKind('Failed to open $url.');
    expect(kind('https://cdn.example/1.ts?t=a'), kind('https://cdn.example/2.ts?t=b'));
    expect(kind('https://cdn.example/1.ts'), isNot(kind('https://other.example/1.ts')));
    expect(
      YhPlayerOpenState.errorKind('Failed to recognize file format.'),
      isNot(kind('https://cdn.example/1.ts')),
    );
  });
}
