// 0.7.7: the right voice, sound language and subtitles, when a server is
// changed and when a film is downloaded.
import 'package:flutter_test/flutter_test.dart';
import 'package:mangayomi/yomihub/player/film_language.dart';
import 'package:mangayomi/yomihub/video/dash_media.dart';
import 'package:mangayomi/yomihub/video/hls_media.dart';
import 'package:mangayomi/yomihub/video/hls_subtitles.dart';

void main() {
  test('a language is known in the spellings of film sites', () {
    for (final (label, language) in const [
      ('Tiếng Việt', 'Vietnamese'),
      ('Tie\u0302\u0301ng Vie\u0323\u0302t', 'Vietnamese'),
      ('Vietsub #1 (NguonC)', 'Vietnamese'),
      ('vi-VN', 'Vietnamese'),
      ('Sub 2 (vi)', 'Vietnamese'),
      ('Tiếng Anh', 'English'),
      ('ENG', 'English'),
      ('日本語', 'Japanese'),
      ('Indonesia', 'Indonesian'),
      ('English - Vietnamese', 'English'),
      ('720p', null),
      ('May it be', null),
      ('', null),
    ]) {
      expect(languageInLabel(label), language, reason: label);
    }
  });

  test('servers of another voice do not stand in', () {
    const servers = [
      'Vietsub #1',
      'Thuyết minh #1',
      'HX (1080p)',
      'Lồng tiếng',
      'Engsub',
      'Viet Sub 2',
    ];
    List<String> of(String? name) =>
        serversOfVoice(servers, filmVoice(name), (s) => s);
    expect(of('Vietsub'), ['Vietsub #1', 'Viet Sub 2', 'HX (1080p)']);
    expect(of('[Thuyết minh] Tập 2'), ['Thuyết minh #1', 'HX (1080p)']);
    expect(of('[Lồng Tiếng] Tập 2'), ['Lồng tiếng', 'HX (1080p)']);
    expect(of('Tập 2'), servers);
    expect(filmVoice('Vietsub + Thuyết minh'), isNull);
  });

  const master = '''
#EXTM3U
#EXT-X-MEDIA:TYPE=AUDIO,GROUP-ID="a",NAME="日本語",LANGUAGE="ja",DEFAULT=YES,URI="ja.m3u8"
#EXT-X-MEDIA:TYPE=AUDIO,GROUP-ID="a",NAME="Lồng tiếng",LANGUAGE="vi",URI="vi.m3u8"
#EXT-X-MEDIA:TYPE=SUBTITLES,GROUP-ID="s",NAME="Tiếng Việt",LANGUAGE="vi",URI="s/vi.m3u8"
#EXT-X-MEDIA:TYPE=SUBTITLES,GROUP-ID="s",NAME="CC",LANGUAGE="en",URI="s/en.m3u8"
#EXT-X-MEDIA:TYPE=SUBTITLES,GROUP-ID="s",NAME="Signs",LANGUAGE="en",FORCED=YES,URI="s/f.m3u8"
#EXT-X-STREAM-INF:BANDWIDTH=9,AUDIO="a",SUBTITLES="s"
v.m3u8
''';

  test('HLS: sound in the language of the settings, else the film\'s own', () {
    String? sound(String preferred) => selectHlsAudioUrl(
      'https://a.test/m.m3u8',
      master,
      'https://a.test/v.m3u8',
      preferred: preferred,
    );
    expect(sound(''), 'https://a.test/ja.m3u8');
    expect(sound('ko, vi'), 'https://a.test/vi.m3u8');
    expect(sound('fr'), 'https://a.test/ja.m3u8');
  });

  test('HLS: subtitles keep their language', () {
    expect(hlsSubtitles('https://a.test/m.m3u8', master), [
      (label: 'Tiếng Việt', url: 'https://a.test/s/vi.m3u8'),
      (label: 'CC (en)', url: 'https://a.test/s/en.m3u8'),
    ]);
  });

  test('subtitle parts become one file with the time of the film', () {
    final text = joinWebVtt([
      'WEBVTT\nX-TIMESTAMP-MAP=MPEGTS:900000,LOCAL:00:00:00.000\n\n'
          '1\n00:00:01.000 --> 00:00:02.000 line:80%\nXin chào\n',
      'WEBVTT\r\nX-TIMESTAMP-MAP=LOCAL:00:00:00.000,MPEGTS:1800000\r\n\r\n'
          '00:01.500 --> 00:03.000\r\nTạm biệt\r\n',
    ]);
    expect(text, contains('00:00:01.000 --> 00:00:02.000 line:80%\nXin chào'));
    expect(text, contains('00:00:11.500 --> 00:00:13.000\nTạm biệt'));
    final same = joinWebVtt(List.filled(2, 'WEBVTT\n\n00:01.000 --> 00:02.000\nA'));
    expect('-->'.allMatches(same).length, 1);
  });

  test('DASH: sound in the language of the settings', () {
    String set(String type, String lang) =>
        '<AdaptationSet mimeType="$type/mp4" lang="$lang"><Representation id="$type-$lang" bandwidth="1">'
        '<BaseURL>$type-$lang.mp4</BaseURL></Representation></AdaptationSet>';
    final mpd =
        '<MPD type="static" mediaPresentationDuration="PT8S"><Period>'
        '${set('video', 'ja')}${set('audio', 'ja')}${set('audio', 'vi')}'
        '</Period></MPD>';
    String sound(String preferred) => parseDashFilm(
      'https://a.test/x.mpd',
      mpd,
      preferred: preferred,
    ).audio.single.url;
    expect(sound(''), 'https://a.test/audio-ja.mp4');
    expect(sound('vi'), 'https://a.test/audio-vi.mp4');
  });
}
