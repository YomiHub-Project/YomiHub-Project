// YomiHub 0.7.0 – Shorts unmounted ref / setState guards (log 10/12/2026 00:14:26).
import 'dart:async';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

final _testProxyProvider = Provider<String>((ref) => 'http://127.0.0.1:8888');
final _testDownloadProvider = Provider.family<String, int>((ref, id) => 'dl-$id');

class _GuardedShortsHarness extends ConsumerStatefulWidget {
  final Completer<List<String>> pendingFetch;
  final Completer<int> pendingEpisode;
  final void Function(Object error)? onError;

  const _GuardedShortsHarness({
    required this.pendingFetch,
    required this.pendingEpisode,
    this.onError,
  });

  @override
  ConsumerState<_GuardedShortsHarness> createState() =>
      _GuardedShortsHarnessState();
}

class _GuardedShortsHarnessState extends ConsumerState<_GuardedShortsHarness> {
  String _cachedProxy = '';
  bool _retried = false;
  int _page = 2;
  final List<String> _clips = [];

  String get _proxy {
    if (mounted) {
      _cachedProxy = ref.read(_testProxyProvider);
    }
    return _cachedProxy;
  }

  @override
  void initState() {
    super.initState();
    _cachedProxy = ref.read(_testProxyProvider);
    _more().then((_) {
      if (mounted) setState(() {});
    });
  }

  Future<void> _more() async {
    if (!mounted) return;
    try {
      final proxy = _proxy;
      expect(proxy, 'http://127.0.0.1:8888');
      final res = await widget.pendingFetch.future;
      if (!mounted) return;
      if (res.isEmpty && _page > 1 && _clips.isEmpty && !_retried) {
        _retried = true;
        _page = 1;
        await _more();
        return;
      }
      setState(() => _clips.addAll(res));
    } catch (e) {
      widget.onError?.call(e);
    }
  }

  Future<void> triggerDownload() async {
    try {
      final id = await widget.pendingEpisode.future;
      if (!mounted) return;
      ref.invalidate(_testDownloadProvider(id));
      ref.read(_testDownloadProvider(id));
    } catch (e) {
      widget.onError?.call(e);
    }
  }

  @override
  Widget build(BuildContext context) => const SizedBox.shrink();
}

void main() {
  group('0.7.0 Shorts unmounted ref / setState guards', () {
    testWidgets('unmounting during pending _more() retry does not touch ref', (
      tester,
    ) async {
      final fetch = Completer<List<String>>();
      final episode = Completer<int>();
      final errors = <Object>[];

      await tester.pumpWidget(
        ProviderScope(
          child: MaterialApp(
            home: _GuardedShortsHarness(
              pendingFetch: fetch,
              pendingEpisode: episode,
              onError: errors.add,
            ),
          ),
        ),
      );

      // Pop the screen while the first page fetch is still in flight.
      await tester.pumpWidget(const MaterialApp(home: SizedBox.shrink()));
      // Simulate page 2 returning empty (which previously triggered recursive _more() -> _proxy -> ref.read).
      fetch.complete(const <String>[]);
      await tester.pump();

      expect(errors, isEmpty);
      expect(tester.takeException(), isNull);
    });

    testWidgets('unmounting during pending _download() does not call ref.invalidate/read', (
      tester,
    ) async {
      final fetch = Completer<List<String>>()..complete(const ['clip-1']);
      final episode = Completer<int>();
      final errors = <Object>[];

      await tester.pumpWidget(
        ProviderScope(
          child: MaterialApp(
            home: _GuardedShortsHarness(
              pendingFetch: fetch,
              pendingEpisode: episode,
              onError: errors.add,
            ),
          ),
        ),
      );
      await tester.pump();

      final state = tester.state<_GuardedShortsHarnessState>(
        find.byType(_GuardedShortsHarness),
      );
      final dlFuture = state.triggerDownload();

      // Unmount before ShortsStore.episodeFor completes.
      await tester.pumpWidget(const MaterialApp(home: SizedBox.shrink()));
      episode.complete(42);
      await dlFuture;
      await tester.pump();

      expect(errors, isEmpty);
      expect(tester.takeException(), isNull);
    });

    test('yomi_shorts.dart guards every async ref/setState/player use with mounted', () {
      final src = File('lib/yomihub/player/yomi_shorts.dart').readAsStringSync().replaceAll('\r\n', '\n'); // CRLF on Windows checkouts

      // Cached proxy + mounted guard around ref.read
      expect(src, contains("String _cachedProxy = '';"));
      expect(src, contains('if (mounted) {\n      _cachedProxy = ref.read(androidProxyServerStateProvider);'));

      // initState .then -> _show(0) guarded
      expect(src, contains('if (mounted) _show(0);'));

      // _more() guards entry, post-await, and catch retry
      expect(src, contains('if (!mounted || _loading || !_hasNext) return;'));
      final moreBody = src.substring(
        src.indexOf('Future<void> _more()'),
        src.indexOf('/// Picks the stream for a short'),
      );
      expect(
        RegExp(r'if \(!mounted\) return;').allMatches(moreBody).length,
        greaterThanOrEqualTo(4),
      );

      // _resolve, _load, _prepareClip, _show guard mounted
      expect(src, contains('Future<vid.Video?> _resolve(_Clip c) async {\n    if (!mounted) return null;'));
      expect(src, contains('if (!mounted || index < 0 || index >= _clips.length) return Future.value();'));
      expect(src, contains('if (!mounted || _clips.isEmpty) return;'));
      expect(src, contains('if (mounted) _players[0].play();'));

      // _toggleFav & _download guard mounted after await before setState / ref.*
      final favBody = src.substring(
        src.indexOf('Future<void> _toggleFav'),
        src.indexOf('Future<void> _addLibrary'),
      );
      expect(favBody.indexOf('if (!mounted) return;') < favBody.indexOf('setState('), isTrue);

      final dlBody = src.substring(
        src.indexOf('Future<void> _download'),
        src.indexOf('Widget _side('),
      );
      expect(dlBody.indexOf('if (!mounted) return;') < dlBody.indexOf('ref.invalidate('), isTrue);
      expect(dlBody.indexOf('if (!mounted) return;') < dlBody.indexOf('ref.read('), isTrue);

      // Error stream subscriptions cancelled on dispose
      expect(src, contains('_errorSubs'));
    });
  });
}
