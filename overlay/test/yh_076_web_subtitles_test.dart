// YomiHub 0.7.6 – Nhóm U: tests for external subtitle parser & cuesAt lookup.
import 'package:flutter_test/flutter_test.dart';
import 'package:mangayomi/yomihub/player/web_subtitles.dart';

void main() {
  group('parseSubtitles - SRT', () {
    test('parses BOM, CRLF, inline tags, entities, \\N, comma/dot ms', () {
      const srt =
          '\uFEFF1\r\n'
          '00:00:01,250 --> 00:00:04,500 X1:10 Y1:20\r\n'
          '<i>Xin chào</i> &amp; <b>&lt;bạn&gt;</b>\r\n'
          'Line&nbsp;2 &quot;ok&quot; &#39;hi&#39; &#x21;\r\n'
          '\r\n'
          '00:00:05.05 --> 00:00:07.500\r\n'
          '<font color="#ff0000">First</font>\\NSecond\\nThird\\hword\r\n'
          '\r\n'
          '3\r\n'
          '00:00:09,000 --> 00:00:08,000\r\n'
          'Invalid reversed interval\r\n'
          '\r\n'
          '4\r\n'
          '00:00:10,000 --> 00:00:12,000\r\n'
          '<i>   </i>\r\n';

      final cues = parseSubtitles(srt);
      expect(cues, [
        const YhCue(
          Duration(seconds: 1, milliseconds: 250),
          Duration(seconds: 4, milliseconds: 500),
          ['Xin chào & <bạn>', 'Line 2 "ok" \'hi\' !'],
        ),
        const YhCue(
          Duration(seconds: 5, milliseconds: 50),
          Duration(seconds: 7, milliseconds: 500),
          ['First', 'Second', 'Third word'],
        ),
      ]);
    });

    test('preserves angle brackets that are not markup and literal braces', () {
      const srt =
          '1\n'
          '00:00:01,000 --> 00:00:03,000\n'
          '{\\an8}a < b and <3 {note}\n'
          '&amp;lt;kept&amp;gt;\n';

      final cues = parseSubtitles(srt);
      expect(cues.single.lines, ['a < b and <3 {note}', '&lt;kept&gt;']);
    });

    test('sorts out-of-order cues stably by from then to', () {
      const srt =
          '1\n'
          '00:00:05,000 --> 00:00:06,000\n'
          'Later\n'
          '\n'
          '2\n'
          '00:00:01,000 --> 00:00:04,000\n'
          'First long\n'
          '\n'
          '3\n'
          '00:00:01,000 --> 00:00:02,000\n'
          'First short\n'
          '\n'
          '4\n'
          '00:00:01,000 --> 00:00:02,000\n'
          'First short B\n';

      final cues = parseSubtitles(srt);
      expect(cues.map((c) => c.lines.single).toList(), [
        'First short',
        'First short B',
        'First long',
        'Later',
      ]);
    });
  });

  group('parseSubtitles - WebVTT', () {
    test('handles headers, NOTE, STYLE, REGION, MM:SS/HH:MM:SS, tags', () {
      const vtt =
          '\uFEFFWEBVTT - Sample track\r\n'
          '\r\n'
          'NOTE\r\n'
          'This comment must be ignored.\r\n'
          '\r\n'
          'NOTE single-line comment\r\n'
          '\r\n'
          'STYLE\r\n'
          '::cue { color: yellow; }\r\n'
          '\r\n'
          'REGION\r\n'
          'id:top\r\n'
          'width:40%\r\n'
          '\r\n'
          'cue-1\r\n'
          '00:01.200 --> 00:03.400 align:start position:10% line:80%\r\n'
          '<v Alice><c.yellow>Hello</c></v> <00:01.500>world!\r\n'
          '\r\n'
          '01:02:03.050 --> 01:02:05.750 line:10%\r\n'
          '<i>Hour cue</i><br/>Second line\r\n';

      final cues = parseSubtitles(vtt);
      expect(cues, [
        const YhCue(
          Duration(seconds: 1, milliseconds: 200),
          Duration(seconds: 3, milliseconds: 400),
          ['Hello world!'],
        ),
        const YhCue(
          Duration(hours: 1, minutes: 2, seconds: 3, milliseconds: 50),
          Duration(hours: 1, minutes: 2, seconds: 5, milliseconds: 750),
          ['Hour cue', 'Second line'],
        ),
      ]);
    });
  });

  group('parseSubtitles - ASS/SSA', () {
    test('uses dynamic Format, skips Comment, strips overrides, keeps commas', () {
      const ass =
          '\uFEFF[Script Info]\r\n'
          'Title: Test\r\n'
          '\r\n'
          '[V4+ Styles]\r\n'
          'Format: Name, Fontname, Fontsize\r\n'
          'Style: Default,Arial,20\r\n'
          '\r\n'
          '[Events]\r\n'
          'Format: Layer, Start, End, Style, Text\r\n'
          'Comment: 0,0:00:01.00,0:00:02.00,Default,Should be skipped\r\n'
          'Dialogue: 0,0:00:02.05,0:00:05.50,Default,{\\an8\\pos(1,2)}Hello,\\hworld!\\NLine\\ntwo, with commas\r\n'
          'Dialogue: 0,0:00:06.00,0:00:06.00,Default,Zero duration\r\n'
          'Dialogue: malformed-line\r\n';

      final cues = parseSubtitles(ass);
      expect(cues, [
        const YhCue(
          Duration(seconds: 2, milliseconds: 50),
          Duration(seconds: 5, milliseconds: 500),
          ['Hello, world!', 'Line', 'two, with commas'],
        ),
      ]);
    });

    test('handles V4 Styles and minimal [Events] without [Script Info]', () {
      const ssa =
          '[V4 Styles]\n'
          'Format: Name, Fontname\n'
          'Style: Default,Arial\n'
          '[Events]\n'
          'Format: Start, End, Text\n'
          'Dialogue: 1:00:00.25,1:00:02.75,{comment}One, two, three\n';

      final cues = parseSubtitles(ssa);
      expect(cues, [
        const YhCue(
          Duration(hours: 1, milliseconds: 250),
          Duration(hours: 1, seconds: 2, milliseconds: 750),
          ['One, two, three'],
        ),
      ]);
    });
  });

  group('parseSubtitles - malformed inputs', () {
    test('returns empty list without throwing', () {
      expect(parseSubtitles(''), isEmpty);
      expect(parseSubtitles('\uFEFF   \r\n\t\n'), isEmpty);
      expect(parseSubtitles('not a subtitle file at all\nrandom garbage'), isEmpty);
      expect(
        parseSubtitles(
          '1\n00:99:99,000 --> 00:99:99,500\nBad min/sec\n\n'
          '2\n99999999999999:00:00,000 --> 99999999999999:00:01,000\nOverflow\n',
        ),
        isEmpty,
      );
      expect(
        parseSubtitles('[Events]\nDialogue: 0,0:00:01.00,0:00:02.00,NoFormat'),
        isEmpty,
      );
    });

    test('handles invalid numeric entities safely', () {
      const srt =
          '1\n'
          '00:00:01,000 --> 00:00:02,000\n'
          '&#0; &#xD800; &#999999999; &apos;ok&apos;\n';

      final cues = parseSubtitles(srt);
      expect(cues.single.lines, ["&#0; &#xD800; &#999999999; 'ok'"]);
    });
  });

  group('cuesAt - overlap, boundaries, mpv delay & speed', () {
    final cues = parseSubtitles(
      '1\n'
      '00:00:00,000 --> 00:00:30,000\n'
      'Sign\n'
      '\n'
      '2\n'
      '00:00:10,000 --> 00:00:14,000\n'
      'Dialogue A\n'
      'Dialogue B\n'
      '\n'
      '3\n'
      '00:00:12,000 --> 00:00:15,000\n'
      'Second voice\n',
    );

    test('returns overlapping cues in ascending from order', () {
      expect(cuesAt(cues, const Duration(seconds: 5)), ['Sign']);
      expect(
        cuesAt(cues, const Duration(seconds: 12)),
        ['Sign', 'Dialogue A', 'Dialogue B', 'Second voice'],
      );
      expect(cuesAt(cues, const Duration(seconds: 14)), ['Sign', 'Second voice']);
      expect(cuesAt(cues, const Duration(seconds: 29, milliseconds: 999)), ['Sign']);
      expect(cuesAt(cues, const Duration(seconds: 30)), isEmpty);
    });

    test('empty cues list returns empty', () {
      expect(cuesAt(const <YhCue>[], const Duration(seconds: 5)), isEmpty);
    });

    test('delay matches mpv sub-delay (positive delays, negative advances)', () {
      final single = parseSubtitles(
        '1\n00:00:10,000 --> 00:00:12,000\nLine\n',
      );
      // +2s delay => displayed at [12s, 14s)
      expect(
        cuesAt(single, const Duration(seconds: 10), delay: const Duration(seconds: 2)),
        isEmpty,
      );
      expect(
        cuesAt(single, const Duration(seconds: 12), delay: const Duration(seconds: 2)),
        ['Line'],
      );
      expect(
        cuesAt(single, const Duration(seconds: 14), delay: const Duration(seconds: 2)),
        isEmpty,
      );

      // -2s delay => displayed at [8s, 10s)
      expect(
        cuesAt(single, const Duration(seconds: 8), delay: const Duration(seconds: -2)),
        ['Line'],
      );
      expect(
        cuesAt(single, const Duration(seconds: 10), delay: const Duration(seconds: -2)),
        isEmpty,
      );
    });

    test('speed matches mpv sub-speed (t_display = t_cue * speed + delay)', () {
      final single = parseSubtitles(
        '1\n00:00:10,000 --> 00:00:12,000\nLine\n',
      );
      // speed = 2.0 => displayed at [20s, 24s)
      expect(cuesAt(single, const Duration(seconds: 19), speed: 2.0), isEmpty);
      expect(cuesAt(single, const Duration(seconds: 20), speed: 2.0), ['Line']);
      expect(cuesAt(single, const Duration(seconds: 24), speed: 2.0), isEmpty);

      // speed = 0.5 => displayed at [5s, 6s)
      expect(cuesAt(single, const Duration(seconds: 5), speed: 0.5), ['Line']);
      expect(cuesAt(single, const Duration(seconds: 6), speed: 0.5), isEmpty);

      // speed = 2.0, delay = +2s => displayed at [22s, 26s)
      expect(
        cuesAt(
          single,
          const Duration(seconds: 22),
          delay: const Duration(seconds: 2),
          speed: 2.0,
        ),
        ['Line'],
      );
      expect(
        cuesAt(
          single,
          const Duration(seconds: 26),
          delay: const Duration(seconds: 2),
          speed: 2.0,
        ),
        isEmpty,
      );
    });

    test('invalid speed values fall back to 1.0 without throwing', () {
      final single = parseSubtitles(
        '1\n00:00:10,000 --> 00:00:12,000\nLine\n',
      );
      for (final bad in [
        0.0,
        -1.0,
        double.nan,
        double.infinity,
        double.negativeInfinity,
      ]) {
        expect(cuesAt(single, const Duration(seconds: 10), speed: bad), ['Line']);
        expect(cuesAt(single, const Duration(seconds: 12), speed: bad), isEmpty);
      }
    });
  });

  group('YhCue value semantics', () {
    test('equality, hashCode, and toString work consistently', () {
      const a = YhCue(
        Duration(seconds: 1),
        Duration(seconds: 2),
        ['Hello', 'World'],
      );
      final b = YhCue(
        const Duration(seconds: 1),
        const Duration(seconds: 2),
        ['Hello', 'World'],
      );
      const c = YhCue(
        Duration(seconds: 1),
        Duration(seconds: 2),
        ['Hello'],
      );
      expect(a, equals(b));
      expect(a.hashCode, equals(b.hashCode));
      expect(a, isNot(equals(c)));
      expect(a.toString(), contains('YhCue('));
    });
  });
}
