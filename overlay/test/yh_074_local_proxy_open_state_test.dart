import 'package:flutter_test/flutter_test.dart';
import 'package:mangayomi/yomihub/player/player_open_state.dart';

void main() {
  group('0.7.4 YhPlayerOpenState.isLocalProxyOpenFailure', () {
    test('matches transient loopback proxy open failures on Windows', () {
      const positives = [
        'Failed to open http://127.0.0.1:47321/yh_hls?u=https%3A%2F%2Fexample.com%2Fa.m3u8',
        'Error opening http://localhost:47321/yh_seg?u=x',
        'Cannot open http://[::1]:47321/yh_h2?u=x',
        'HTTP error 502 Bad Gateway http://127.0.0.1:47321/yh_hls?u=x',
        'HTTP error 503 Service Unavailable http://127.0.0.1:47321/yh_chunk?u=x',
        'HTTP error 504 Gateway Timeout http://127.0.0.1:47321/yh_h2?u=x',
        'tcp: Connection reset by peer 10054 http://127.0.0.1:47321/yh_hls?u=x',
        'Error 10061 opening http://127.0.0.1:47321/yh_hls?u=x',
        'ffurl_open failed for http://127.0.0.1:47321/yh_seg?u=x',
        'ffurl_connect timed out http://127.0.0.1:47321/yh_hls?u=x',
      ];
      for (final msg in positives) {
        expect(YhPlayerOpenState.isLocalProxyOpenFailure(msg), isTrue, reason: msg);
      }
    });

    test('rejects non-loopback or non-transient errors', () {
      const negatives = [
        '',
        'Failed to open https://cdn.example.com/video.m3u8',
        'HTTP error 403 Forbidden http://127.0.0.1:47321/yh_hls?u=x',
        'HTTP error 404 Not Found http://127.0.0.1:47321/yh_hls?u=x',
        'Subtitle font missing at http://127.0.0.1:47321/yh_hls?u=x',
        'Connection refused http://127.0.0.1:9999/other',
      ];
      for (final msg in negatives) {
        expect(YhPlayerOpenState.isLocalProxyOpenFailure(msg), isFalse, reason: msg);
      }
    });
  });
}
