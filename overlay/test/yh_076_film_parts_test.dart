import 'package:flutter_test/flutter_test.dart';
import 'package:mangayomi/yomihub/video/dash_media.dart';
import 'package:mangayomi/yomihub/video/fmp4_join.dart';
import 'package:mangayomi/yomihub/video/hls_media.dart';

void main() {
  test('HLS: header part, byte ranges and a key for each stretch', () {
    final parts = parseHlsParts('https://a.test/v/list.m3u8', '''
#EXTM3U
#EXT-X-MEDIA-SEQUENCE:5
#EXT-X-MAP:URI="film.mp4",BYTERANGE="100@0"
#EXTINF:4,
#EXT-X-BYTERANGE:50@100
film.mp4
#EXTINF:4,
#EXT-X-BYTERANGE:60
film.mp4
#EXT-X-KEY:METHOD=AES-128,URI="k1"
#EXTINF:4,
c.m4s
#EXT-X-KEY:METHOD=NONE
#EXTINF:4,
d.m4s
#EXT-X-ENDLIST
''');
    expect(parts.map((p) => p.url), [
      'https://a.test/v/film.mp4',
      'https://a.test/v/film.mp4',
      'https://a.test/v/film.mp4',
      'https://a.test/v/c.m4s',
      'https://a.test/v/d.m4s',
    ]);
    expect(
      parts.take(3).map((p) => (p.rangeStart, p.rangeEnd)),
      [(0, 99), (100, 149), (150, 209)],
    );
    expect(parts.map((p) => p.keyUrl), [null, null, null, 'https://a.test/v/k1', null]);
    expect(parts[3].iv!.last, 7);
  });

  test('HLS: protected film is refused', () {
    expect(
      () => parseHlsParts(
        'https://a.test/l.m3u8',
        '#EXTM3U\n#EXT-X-KEY:METHOD=SAMPLE-AES,URI="skd://x"\n#EXTINF:4,\na.ts\n',
      ),
      throwsA(isA<ProtectedFilmException>()),
    );
  });

  test('HLS: the sound of the chosen picture', () {
    const master = '''
#EXTM3U
#EXT-X-MEDIA:TYPE=AUDIO,GROUP-ID="a",NAME="x",DEFAULT=YES,URI="x.m3u8"
#EXT-X-MEDIA:TYPE=AUDIO,GROUP-ID="b",NAME="y",DEFAULT=YES,URI="y.m3u8"
#EXT-X-STREAM-INF:BANDWIDTH=1,AUDIO="a"
low.m3u8
#EXT-X-STREAM-INF:BANDWIDTH=9,AUDIO="b"
high.m3u8
''';
    expect(
      selectHlsAudioUrl('https://a.test/m.m3u8', master, 'https://a.test/high.m3u8'),
      'https://a.test/y.m3u8',
    );
  });

  test('DASH: template, best picture, and DRM refused', () {
    String mpd(String extra) => '''
<MPD xmlns="urn:mpeg:dash:schema:mpd:2011" type="static" mediaPresentationDuration="PT8S"><Period>
<AdaptationSet mimeType="video/mp4">$extra
<SegmentTemplate timescale="1" duration="4" startNumber="1" initialization="\$RepresentationID\$/i.mp4" media="\$RepresentationID\$/\$Number%03d\$.m4s"/>
<Representation id="lo" bandwidth="1" width="10" height="10"/><Representation id="hi" bandwidth="9" width="20" height="20"/>
</AdaptationSet></Period></MPD>''';
    final film = parseDashFilm('https://a.test/d/x.mpd', mpd(''));
    expect(film.video.map((p) => p.url), [
      'https://a.test/d/hi/i.mp4',
      'https://a.test/d/hi/001.m4s',
      'https://a.test/d/hi/002.m4s',
    ]);
    expect(film.audio, isEmpty);
    expect(
      () => parseDashFilm(
        'https://a.test/d/x.mpd',
        mpd('<ContentProtection schemeIdUri="urn:uuid:x"/>'),
      ),
      throwsA(isA<ProtectedFilmException>()),
    );
  });

  test('MP4 is told by its first box', () {
    expect(looksLikeMp4([0, 0, 0, 24, ...'ftypisom'.codeUnits, 0, 0, 0, 0]), isTrue);
    expect(looksLikeMp4(List.filled(16, 0x47)), isFalse);
  });
}
