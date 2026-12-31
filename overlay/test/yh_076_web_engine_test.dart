import 'dart:io';

import 'package:flutter/painting.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mangayomi/models/video.dart' as vid;
import 'package:mangayomi/yomihub/player/web_engine.dart';
import 'package:media_kit/media_kit.dart';

void main() {
  late YomiWebEngine engine;
  late Player player;
  late List<String> sent;

  setUp(() {
    sent = [];
    engine = YomiWebEngine(configuration: const PlayerConfiguration())
      ..send = sent.add;
    player = Player(platformPlayer: engine);
    engine.openServer(vid.Video('yhweb:https://a.b/c', 'DU', 'https://a.b/c'));
  });
  tearDown(() => player.dispose());

  void film({double at = 10, bool paused = false}) =>
      engine.report(at: at, total: 1400, paused: paused, loaded: at + 30);

  test('an advert is not the film, the film drives the player', () async {
    engine.report(at: 3, total: 20, paused: false);
    expect(engine.showsFilm, isFalse);
    expect(player.state.duration, Duration.zero);
    film();
    expect(engine.showsFilm, isTrue);
    expect(player.state.duration, const Duration(seconds: 1400));
    expect(player.state.position, const Duration(seconds: 10));
    expect(player.state.buffer, const Duration(seconds: 40));
    expect(player.state.playing, isTrue);
    expect(sent, contains('fill'));
  });

  test('settings made before the film runs reach it', () async {
    await player.setRate(1.5);
    await player.setVolume(40);
    engine.setFit(BoxFit.cover);
    sent.clear();
    film();
    expect(sent, containsAll(['speed:1.5', 'volume:0.4', 'fit:cover']));
  });

  test('buttons of the player command the page', () async {
    film();
    sent.clear();
    await player.pause();
    expect(player.state.playing, isFalse);
    await player.playOrPause();
    await player.seek(const Duration(seconds: 90));
    expect(player.state.position, const Duration(seconds: 90));
    // The page still tells the old place.
    film(at: 11);
    expect(player.state.position, const Duration(seconds: 90));
    film(at: 91);
    expect(player.state.position, const Duration(seconds: 91));
    await engine.command(['seek', '300.000', 'absolute']);
    await player.setAudioTrack(AudioTrack.no());
    await player.setVolume(150);
    expect(player.state.volume, 100);
    expect(sent, [
      'pause',
      'play',
      'seek:90.00',
      'seek:300.00',
      'mute:1',
      'volume:1.0',
    ]);
  });

  test('the page can be looked at and left again', () {
    film();
    engine.askPage(true);
    expect(engine.showsFilm, isFalse);
    engine.askPage(false);
    expect(engine.showsFilm, isTrue);
    expect(sent.last, 'fill');
  });

  test('subtitles of the page are chosen and drawn by the app', () async {
    film();
    engine.reportTracks([('Tiếng Việt', 'vi', true), ('English', 'en', false)]);
    await pumpEventQueue();
    expect(player.state.tracks.subtitle.length, 4);
    expect(player.state.track.subtitle.title, 'Tiếng Việt');
    expect(sent.last, 'track:0');
    engine.reportLines(['Xin chào']);
    expect(player.state.subtitle, ['Xin chào']);
    await player.setSubtitleTrack(SubtitleTrack.no());
    expect(sent.last, 'track:-1');
    expect(player.state.subtitle, isEmpty);
  });

  test('an external subtitle runs with the film, with its delay', () async {
    film();
    await player.setSubtitleTrack(
      SubtitleTrack.data('1\n00:00:20,000 --> 00:00:22,000\nMột\n'),
    );
    film(at: 21);
    expect(player.state.subtitle, ['Một']);
    await engine.setProperty('sub-delay', '5');
    film(at: 21.2);
    expect(player.state.subtitle, isEmpty);
    film(at: 26);
    expect(player.state.subtitle, ['Một']);
  });

  test('shader, statistics and Lua buttons', () async {
    var told = 0;
    engine.onUnsupported = () => told++;
    film();
    await engine.command(['script-message', 'set_anime_a']);
    expect(sent.last, 'sharp:0.16');
    await engine.command(['script-message', 'clear_anime']);
    expect(sent.last, 'sharp:0');
    await engine.command(['script-message', 'call_button_3']);
    expect(told, 1);
    await engine.command(['script-binding', 'stats/display-stats-toggle']);
    expect(engine.stats.value, isNotNull);
  });

  test('both kinds of servers use the one player screen', () {
    final view = File(
      'lib/modules/anime/anime_player_view.dart',
    ).readAsStringSync();
    final page = File('lib/yomihub/player/web_player.dart').readAsStringSync();
    expect(view, contains('[...widget.videos, ...widget.otherVideos]'));
    expect(view, isNot(contains('Widget _webPlayer(')));
    expect(page, isNot(contains('Slider(')));
  });
}
