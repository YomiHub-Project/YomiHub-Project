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

  test('opening the site shows the spinner, not the page', () async {
    expect(engine.ready.value, isFalse);
    expect(player.state.buffering, isTrue);
    film();
    // The film has only just started: still the spinner.
    expect(engine.ready.value, isFalse);
    expect(player.state.buffering, isTrue);
    await Future<void>.delayed(const Duration(milliseconds: 950));
    film(at: 11);
    expect(engine.ready.value, isTrue);
    expect(player.state.buffering, isFalse);
    engine.openServer(engine.server.value!);
    expect(engine.ready.value, isFalse);
    expect(player.state.buffering, isTrue);
  });

  test('a film with a saved place is shown there, not at its start', () async {
    engine.openServer(engine.server.value!, resumeAt: const Duration(seconds: 750));
    film(at: 1);
    await Future<void>.delayed(const Duration(milliseconds: 950));
    film(at: 2);
    expect(engine.ready.value, isFalse);
    expect(engine.waiting, isFalse);
    await player.seek(const Duration(seconds: 750));
    film(at: 2.2);
    expect(engine.ready.value, isFalse);
    film(at: 750.5);
    expect(engine.ready.value, isTrue);
  });

  test('the saved place asked for by command is shown at once too', () async {
    engine.openServer(engine.server.value!, resumeAt: const Duration(seconds: 750));
    film(at: 1);
    await Future<void>.delayed(const Duration(milliseconds: 950));
    await engine.command(['seek', '750.000', 'absolute']);
    film(at: 2.2);
    expect(engine.ready.value, isFalse);
    film(at: 748);
    expect(engine.ready.value, isTrue);
  });

  test('a site that goes to the saved place by itself is shown at once', () async {
    engine.openServer(
      engine.server.value!,
      resumeAt: const Duration(seconds: 750),
    );
    film(at: 751);
    await Future<void>.delayed(const Duration(milliseconds: 950));
    film(at: 752);
    expect(engine.ready.value, isTrue);
  });

  test('a film that keeps loading is shown in the end', () {
    bool can(int ms, bool moving) => YomiWebEngine.canShow(
      running: Duration(milliseconds: ms),
      moving: moving,
    );
    expect(can(500, true), isFalse);
    expect(can(900, true), isTrue);
    expect(can(5000, false), isFalse);
    expect(can(8000, false), isTrue);
  });

  test('a page opened for a check gives way to the film', () async {
    engine.needsPage.value = true;
    engine.askPage(true);
    film(at: 1);
    expect(engine.needsPage.value, isFalse);
    // Not black under the viewer's hand while the film gets going.
    expect(engine.pageAsked.value, isTrue);
    await Future<void>.delayed(const Duration(milliseconds: 950));
    film(at: 2);
    expect(engine.showsFilm, isTrue);
    expect(engine.ready.value, isTrue);
    expect(sent.last, 'fill');
  });

  test('a short clip of a known site is the film at once', () {
    engine.report(at: 1, total: 30, paused: false);
    expect(engine.film.value, isFalse);
    engine.report(at: 1.2, total: 30, paused: false, sure: true);
    expect(engine.film.value, isTrue);
  });

  test('a short clip with nothing after it is shown from its start', () async {
    engine.report(at: 20, total: 20, paused: true, ended: true);
    expect(engine.film.value, isFalse);
    await Future<void>.delayed(const Duration(milliseconds: 6100));
    engine.report(at: 20, total: 20, paused: true, ended: true);
    expect(engine.film.value, isTrue);
    expect(player.state.completed, isFalse);
    expect(sent, containsAllInOrder(['seek:0.00', 'play']));
  });

  test('an advert that ends makes way for the next video', () async {
    engine.report(at: 20, total: 20, paused: true, ended: true);
    await Future<void>.delayed(const Duration(milliseconds: 3100));
    engine.report(at: 0, total: 15, paused: false);
    await Future<void>.delayed(const Duration(milliseconds: 3100));
    engine.report(at: 15, total: 15, paused: true, ended: true);
    expect(engine.film.value, isFalse);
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
