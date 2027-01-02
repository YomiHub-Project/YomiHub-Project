// YomiHub 0.7.1 – dự phòng DNS-over-HTTPS cho luồng phim (Note 9 13/12:
// "Failed to resolve hostname a.kvp726.com", DNS nhà mạng trả NXDOMAIN).
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:mangayomi/services/http/m_client.dart';
import 'package:mangayomi/yomihub/net/chunk_proxy.dart';
import 'package:mangayomi/yomihub/net/doh_fallback.dart';

void main() {
  tearDown(YomiDohFallback.resetForTest);

  group('YomiDohFallback.ipsIfBlocked', () {
    test('DNS hệ thống tốt → null, không hỏi DoH', () async {
      var doh = 0;
      YomiDohFallback.systemLookup =
          (h) async => [InternetAddress('1.2.3.4')];
      YomiDohFallback.dohLookup = (h) async {
        doh++;
        return ['5.6.7.8'];
      };
      expect(await YomiDohFallback.ipsIfBlocked('ok.example'), isNull);
      expect(doh, 0);
      expect(YomiDohFallback.isBlocked('ok.example'), isFalse);
    });

    test('DNS hệ thống hỏng, DoH được → IP DoH (ưu tiên IPv4), nhớ kết quả', () async {
      var sys = 0;
      YomiDohFallback.systemLookup = (h) async {
        sys++;
        throw const SocketException('Failed host lookup');
      };
      YomiDohFallback.dohLookup =
          (h) async => ['2606:4700::1', '85.149.233.58', '85.149.232.106'];
      final ips = await YomiDohFallback.ipsIfBlocked('A.KVP726.com');
      // 0.7.6: IPv6 is kept, after the IPv4 addresses.
      expect(ips, ['85.149.233.58', '85.149.232.106', '2606:4700::1']);
      expect(YomiDohFallback.isBlocked('a.kvp726.com'), isTrue);
      await YomiDohFallback.ipsIfBlocked('a.kvp726.com');
      expect(sys, 1);
    });

    test('cả hai hỏng → null; IP và localhost → null', () async {
      YomiDohFallback.systemLookup =
          (h) async => throw const SocketException('x');
      YomiDohFallback.dohLookup = (h) async => const [];
      expect(await YomiDohFallback.ipsIfBlocked('dead.example'), isNull);
      expect(await YomiDohFallback.ipsIfBlocked('127.0.0.1'), isNull);
      expect(await YomiDohFallback.ipsIfBlocked('localhost'), isNull);
    });
  });

  group('YomiHlsAdFilter.proxifyBlockedSegments', () {
    test('chỉ đoạn/khoá trên tên miền bị chặn đi qua /yh_seg', () async {
      cfPort = 45299;
      YomiDohFallback.markBlockedForTest('a.kvp726.com', ['85.149.233.58']);
      YomiDohFallback.systemLookup =
          (h) async => [InternetAddress('1.1.1.1')];
      const playlist = '#EXTM3U\n'
          '#EXT-X-KEY:METHOD=AES-128,URI="https://a.kvp726.com/k.key"\n'
          '#EXTINF:10,\n'
          'https://a.kvp726.com/seg1.ts\n'
          '#EXTINF:10,\n'
          'https://ok.example/seg2.ts\n'
          '#EXT-X-ENDLIST';
      final out =
          await YomiHlsAdFilter.proxifyBlockedSegments(playlist, 'ENC');
      final lines = out.split('\n');
      expect(
        lines[3],
        'http://127.0.0.1:45299/yh_seg?u=${Uri.encodeComponent('https://a.kvp726.com/seg1.ts')}&h=ENC',
      );
      expect(lines[5], 'https://ok.example/seg2.ts');
      expect(lines[1], contains('/yh_seg?u='));
      expect(lines[1], startsWith('#EXT-X-KEY:METHOD=AES-128,URI="http://127.0.0.1:45299/'));
      expect(lines.last, '#EXT-X-ENDLIST');
    });

    test('không có tên miền bị chặn → giữ nguyên playlist', () async {
      cfPort = 45299;
      YomiDohFallback.systemLookup =
          (h) async => [InternetAddress('1.1.1.1')];
      const playlist = '#EXTM3U\n#EXTINF:10,\nhttps://ok.example/a.ts';
      expect(
        await YomiHlsAdFilter.proxifyBlockedSegments(playlist, ''),
        playlist,
      );
    });
  });

  test('tắt lọc quảng cáo vẫn giữ đủ khối (dropAds: false)', () {
    const body = '#EXTM3U\n#EXTINF:10,\nhttps://cdn.film/v/1.ts\n'
        '#EXT-X-DISCONTINUITY\n#EXTINF:5,\nhttps://ads.other/ad/1.ts\n'
        '#EXT-X-DISCONTINUITY\n#EXTINF:600,\nhttps://cdn.film/v/2.ts';
    final kept = YomiHlsAdFilter.filterPlaylist(
      body,
      Uri.parse('https://cdn.film/v/index.m3u8'),
      dropAds: false,
    );
    expect(kept, contains('ads.other'));
    final dropped = YomiHlsAdFilter.filterPlaylist(
      body,
      Uri.parse('https://cdn.film/v/index.m3u8'),
    );
    expect(dropped, isNot(contains('ads.other')));
  });

  test('thư mục con của phim (convertv9/) là phim, không phải quảng cáo', () {
    const body = '#EXTM3U\n#EXTINF:600,\n1.ts\n#EXT-X-DISCONTINUITY\n'
        '#EXTINF:5,\nconvertv9/a.ts\n#EXT-X-DISCONTINUITY\n#EXTINF:600,\n2.ts\n'
        '#EXT-X-DISCONTINUITY\n#EXTINF:6,\n/v9/d3b5/segment_0001.ts\n'
        '#EXT-X-DISCONTINUITY\n#EXTINF:600,\n3.ts\n#EXT-X-ENDLIST';
    final out = YomiHlsAdFilter.filterPlaylist(
      body,
      Uri.parse('https://cdn.film/2026/a/hls/index.m3u8'),
    );
    expect(out, contains('hls/convertv9/a.ts'));
    expect(out, isNot(contains('segment_0001')));
  });

  // Ca mạng thật – chỉ chạy khi YH_NET_TEST=1 (máy dựng có DNS nhà mạng chặn
  // a.kvp726.com). Tải playlist qua IP DoH với TLS theo tên miền thật.
  test(
    'mạng thật: tải playlist a.kvp726.com qua DoH',
    () async {
      final ips = await YomiDohFallback.ipsIfBlocked('a.kvp726.com');
      // DNS hệ thống tốt (mạng khác) thì vẫn kiểm được qua client thường.
      final uri = Uri.parse(
        'https://a.kvp726.com/20260921/zUqmxl2X/index.m3u8',
      );
      final client = ips != null ? YomiDohFallback.client : HttpClient();
      final req = await client.getUrl(uri);
      req.headers.set('User-Agent', 'Mozilla/5.0');
      final res = await req.close();
      final body = await res
          .transform(const SystemEncoding().decoder)
          .join();
      expect(res.statusCode, lessThan(500));
      if (res.statusCode == 200) expect(body, startsWith('#EXTM3U'));
      // ignore: avoid_print
      print('DoH ips=$ips status=${res.statusCode} len=${body.length}');
    },
    skip: Platform.environment['YH_NET_TEST'] == '1'
        ? false
        : 'chỉ chạy khi YH_NET_TEST=1',
    timeout: const Timeout(Duration(seconds: 60)),
  );
}
