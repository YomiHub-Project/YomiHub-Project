import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mangayomi/models/source.dart';
import 'package:mangayomi/yomihub/share/share_link.dart';
import 'package:mangayomi/modules/widgets/yh_radio_group.dart';
import 'package:mangayomi/utils/platform_utils.dart';
import 'package:mangayomi/yomihub/player/resume_policy.dart';
import 'package:mangayomi/yomihub/player/youtube_link.dart';

void main() {
  tearDown(() => debugIsTvOverride = null);

  test('a stream cut in the middle is not the end of the episode', () {
    bool early(Duration at, Duration total) =>
        YomiResumePolicy.endedEarly(lastPlayed: at, total: total);
    const ten = Duration(minutes: 9, seconds: 56);
    expect(early(const Duration(seconds: 50), ten), isTrue);
    expect(early(const Duration(minutes: 9, seconds: 40), ten), isFalse);
    expect(early(const Duration(seconds: 20), const Duration(seconds: 45)), isFalse);
    // A film whose stated length is a little too long still counts as over.
    expect(early(const Duration(minutes: 118), const Duration(minutes: 120)), isFalse);
    expect(early(Duration.zero, ten), isFalse);
  });

  test('0.7.6: an episode that ran to its end without playing is not watched', () {
    bool jumped(int run, {int start = 0, int total = 1520, bool seek = false}) =>
        YomiResumePolicy.jumpedToEnd(
          longestRun: Duration(seconds: run),
          start: Duration(seconds: start),
          total: Duration(seconds: total),
          userSeeked: seek,
        );
    expect(jumped(0), isTrue);
    expect(jumped(2), isTrue);
    expect(jumped(20), isFalse);
    // the viewer moved to the end; or came back to its last minute; a short clip
    expect(jumped(0, seek: true), isFalse);
    expect(jumped(0, start: 1490), isFalse);
    expect(jumped(0, total: 40), isFalse);
  });

  test('0.7.6: the end a broken server reports is not a place anyone reached', () {
    bool never(int at, int open, {int start = 0, int total = 1520, bool seek = false}) =>
        YomiResumePolicy.neverReached(
          position: Duration(seconds: at),
          start: Duration(seconds: start),
          total: Duration(seconds: total),
          sinceOpen: Duration(seconds: open),
          userSeeked: seek,
        );
    expect(never(1520, 11), isTrue);
    expect(never(1490, 60), isTrue);
    // watched, also at triple speed; moved there; came back to the last minutes
    expect(never(1515, 1530), isFalse);
    expect(never(1515, 510), isFalse);
    expect(never(1520, 11, seek: true), isFalse);
    expect(never(1470, 6, start: 1440), isFalse);
    // the middle of the episode, and a clip
    expect(never(700, 5), isFalse);
    expect(never(50, 5, total: 55), isFalse);
    // length not known yet
    expect(never(0, 1, total: 0), isFalse);
  });

  test('YouTube page at the place reached', () {
    const at = Duration(seconds: 50);
    const page = 'https://www.youtube.com/watch?v=aqz-KE-bpKQ&t=50s';
    for (final u in [
      'https://www.youtube.com/watch?v=aqz-KE-bpKQ',
      'https://www.youtube.com/shorts/aqz-KE-bpKQ',
      'https://youtu.be/aqz-KE-bpKQ',
    ]) {
      expect(youtubeWatchUrl(u, at), page);
    }
    // 0.7.6: the playlist is kept.
    final inList = Uri.parse(
      youtubeWatchUrl('https://www.youtube.com/watch?list=x&v=aqz-KE-bpKQ', at)!,
    ).queryParameters;
    expect(inList, {'v': 'aqz-KE-bpKQ', 'list': 'x', 't': '50s'});
    expect(youtubeWatchUrl('https://example.com/watch?v=aqz-KE-bpKQ', at), isNull);
    expect(youtubeWatchUrl(null, at), isNull);
  });

  test('an episode saved as a bare video id opens only for a YouTube source', () {
    const at = Duration(seconds: 50);
    String? open(String base) => youtubeWatchUrl(
      YomiShareLink.webUrl(Source(baseUrl: base), 'aqz-KE-bpKQ'),
      at,
    );
    expect(open('https://www.youtube.com'), 'https://www.youtube.com/watch?v=aqz-KE-bpKQ&t=50s');
    expect(open('https://rophim.mobile'), isNull);
    expect(open('https://notyoutube.com'), isNull);
  });

  test('the place to go on from after a cut-off', () {
    Duration at(int pending, int last, int total) =>
        YomiResumePolicy.cutOffPosition(
          pendingTarget: Duration(seconds: pending),
          lastPlayed: Duration(seconds: last),
          total: Duration(seconds: total),
          stored: const Duration(seconds: 33),
        );
    expect(at(0, 52, 634), const Duration(seconds: 52));
    expect(at(51, 0, 634), const Duration(seconds: 51));
    expect(at(0, 634, 634), const Duration(seconds: 33));
    expect(at(0, 0, 634), const Duration(seconds: 33));
    expect(at(0, 52, 0), const Duration(seconds: 52));
  });

  test('the web player takes over inside the player route', () {
    // go_router keeps a route that Navigator replaced: the navigation bar
    // stayed hidden and the old player was built again (Windows, 24/12).
    final src = File('lib/modules/anime/anime_player_view.dart').readAsStringSync();
    expect(src, contains('widget.onWebPlayer(servers, at, chosen)'));
    expect(RegExp(r'YomiWebSurface\(').allMatches(src).length, 1);
    expect(src, isNot(contains('MaterialPageRoute(\n        builder: (_) =>\n            YomiWebPlayer')));
  });

  testWidgets('on a TV the arrows move through a radio group and OK selects', (t) async {
    debugIsTvOverride = true;
    final picked = <String?>[];
    await t.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: YhRadioGroup<String>(
            groupValue: 'a',
            onChanged: picked.add,
            child: Column(
              children: [
                for (final v in ['a', 'b', 'c'])
                  RadioListTile<String>(
                    value: v,
                    title: Text(v),
                    autofocus: v == 'a',
                  ),
              ],
            ),
          ),
        ),
      ),
    );
    await t.pump();
    await t.sendKeyEvent(LogicalKeyboardKey.arrowDown);
    await t.pump();
    await t.sendKeyEvent(LogicalKeyboardKey.arrowDown);
    await t.pump();
    expect(picked, isEmpty);
    await t.sendKeyEvent(LogicalKeyboardKey.enter);
    await t.pump();
    expect(picked, ['c']);
  });
}
