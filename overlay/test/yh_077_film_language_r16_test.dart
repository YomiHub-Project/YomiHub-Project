import 'package:flutter_test/flutter_test.dart';
import 'package:mangayomi/yomihub/player/film_language.dart';
import 'package:mangayomi/yomihub/video/hls_subtitles.dart';

void main() {
  test('tên phim có chữ "Thái", "Viết" không thành ngôn ngữ', () {
    expect(languageInLabel('Tập 1: Thái tử - Engsub'), 'English');
    expect(languageInLabel('Viết cho em - Engsub'), 'English');
    expect(languageInLabel('Thái'), 'Thai');
  });

  test('mã ngôn ngữ ở ngoặc thứ hai', () {
    expect(languageInLabel('Audio (HD) [vi]'), 'Vietnamese');
    expect(languageInLabel('Sub (CC) [en]'), 'English');
  });

  test('tên viết tắt của loại tiếng', () {
    expect(filmVoice('TM #1')?.kind, VoiceKind.narrated);
    expect(filmVoice('LT #1')?.kind, VoiceKind.dubbed);
    expect(filmVoice('VSub')?.kind, VoiceKind.subtitled);
    expect(filmVoice('Server VIP'), isNull);
  });

  test('đoạn phụ đề không ghi giờ gốc đi theo đoạn trước', () {
    String part(String map, String at) =>
        'WEBVTT\n$map\n\n$at --> 00:00:03.000\n$at\n';
    final out = joinWebVtt([
      part('X-TIMESTAMP-MAP=MPEGTS:0,LOCAL:00:00:00.000', '00:00:01.000'),
      part('X-TIMESTAMP-MAP=MPEGTS:900000,LOCAL:00:00:00.000', '00:00:01.500'),
      part('', '00:00:02.000'),
    ]);
    expect(out, contains('00:00:11.500 -->'));
    expect(out, contains('00:00:12.000 -->'));
  });
}
