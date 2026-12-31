import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:mangayomi/models/video.dart' as vid;
import 'package:mangayomi/yomihub/player/web_engine.dart';
import 'package:media_kit/media_kit.dart';

void main() {
  group('YomiWebEngine surgical fixes (0.7.6 r5)', () {
    late YomiWebEngine engine;
    late Player player;
    late List<String> sent;

    setUp(() {
      sent = [];
      engine = YomiWebEngine(configuration: const PlayerConfiguration())
        ..send = sent.add;
      player = Player(platformPlayer: engine);
      engine.openServer(vid.Video('yhweb:https://a.b/ep1', 'DU', 'https://a.b/ep1'));
    });

    tearDown(() => player.dispose());

    test('Y-04: openServer resets pageAsked so new server returns to film mode', () {
      engine.report(at: 10, total: 1400, paused: false);
      engine.askPage(true);
      expect(engine.showsFilm, isFalse);

      engine.openServer(vid.Video('yhweb:https://a.b/ep2', 'HD', 'https://a.b/ep2'));
      expect(engine.pageAsked.value, isFalse);
      engine.report(at: 10, total: 1400, paused: false);
      expect(engine.showsFilm, isTrue);
    });

    test('Y-07: unknown script-message does not enable sharpening', () async {
      engine.report(at: 10, total: 1400, paused: false);
      sent.clear();

      await engine.command(['script-message', 'unknown_msg']);
      expect(engine.shader.value, isEmpty);
      expect(sent, isEmpty);

      await engine.command(['script-message', 'set_anime_a']);
      expect(engine.shader.value, isNotEmpty);
      expect(sent.last, 'sharp:0.16');

      await engine.command(['script-message', 'clear_anime']);
      expect(engine.shader.value, isEmpty);
      expect(sent.last, 'sharp:0');
    });
  });

  group('Source-contract checks for shared player fixes (0.7.6 r5)', () {
    test('Y-02: web_player.dart uses -1 sentinel for pendingSeek and guards short clip first', () {
      final page = File('lib/yomihub/player/web_player.dart').readAsStringSync();
      expect(page, contains('var pendingSeek = -1;'));
      expect(page, contains('if (pendingSeek >= 0 && v.readyState >= 1)'));
      expect(page, contains("document.addEventListener('loadedmetadata', function () { if (pendingSeek >= 0) pos(); }, true);"));
      expect(page, contains('if (isFinite(seekAt) && seekAt >= 0)'));
      final shortClipIdx = page.indexOf('if (filmFrame && v.duration < 60)');
      final applySeekIdx = page.indexOf('if (pendingSeek >= 0 && v.readyState >= 1)');
      expect(shortClipIdx, greaterThan(0));
      expect(applySeekIdx, greaterThan(shortClipIdx));
    });

    test('Y-06: _onPagePip guards a.length > 1 and mounted check, no blind pipClick', () {
      final page = File('lib/yomihub/player/web_player.dart').readAsStringSync();
      expect(page, contains("final msg = a.length > 1 ? '\${a[1]}' : '';"));
      expect(page, contains('if (!mounted || _c != c) return;'));
      expect(page, isNot(contains('else pipClick = Date.now();')));
    });

    test('Y-01/Y-07/Y-08/Y-11: anime_player_view.dart guards and listeners', () {
      final view = File('lib/modules/anime/anime_player_view.dart')
          .readAsStringSync()
          .replaceAll('\r\n', '\n');
      expect(view, contains('if (!useLibass || widget.web) return;'));
      expect(view, contains('if (Platform.isAndroid && useLibass && !widget.web)'));
      expect(view, contains('if (useLibass && !widget.web)'));
      expect(view, contains('..shader.addListener(_yhOnShader)'));
      expect(view, contains('..pageAsked.addListener(_yhOnWebMode)'));
      expect(view, contains('void _yhOnWebMode()'));
      expect(view, contains('void _yhOnShader()'));
      expect(view, contains('on StateError {'));
      expect(view, contains('if (!mounted || customButtons.isEmpty) return;'));
      expect(view, contains('if (!mounted) return;\n          setFullScreen(value: globalFullscreen);'));
    });
  });

  test('an embedded film keeps asking for its sound until it has it', () {
    final page = File('lib/yomihub/player/web_player.dart').readAsStringSync();
    expect(page.contains('soundAsked'), isFalse);
    expect(page, contains('askSound(v, rounds - 1, clicks);'));
    expect(page, contains('first(sized) !== v'));
  });
}
