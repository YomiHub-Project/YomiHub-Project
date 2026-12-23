import 'dart:async';
import 'dart:io';

import 'package:flutter_qjs/flutter_qjs.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mangayomi/eval/javascript/qjs_promise_safe.dart';

class _FakeJsRuntime extends FlutterJsPlatformEmpty {
  @override
  int executePendingJob() => 0;
}

void main() {
  group('0.7.4 yomiHandleJsPromise result preservation & timeout guard', () {
    test('preserves JsEvalResult when future resolves with one', () async {
      final rt = _FakeJsRuntime();
      final errResult = JsEvalResult('boom', 'boom', isError: true);
      final res = await yomiHandleJsPromise(
        rt,
        JsEvalResult('pending', Future<dynamic>.value(errResult)),
        pollInterval: const Duration(milliseconds: 1),
      );
      expect(identical(res, errResult), isTrue);
      expect(res.isError, isTrue);
      expect(res.stringResult, 'boom');
    });

    test('stops polling timer when a stalled JS promise times out', () async {
      final rt = _FakeJsRuntime();
      final never = Completer<String>();
      var ticks = 0;

      await expectLater(
        () => yomiHandleJsPromise(
          rt,
          JsEvalResult('pending', never.future),
          timeout: const Duration(milliseconds: 25),
          pollInterval: const Duration(milliseconds: 2),
          onPollTick: () => ticks++,
        ),
        throwsA(isA<TimeoutException>()),
      );

      final stoppedAt = ticks;
      await Future<void>.delayed(const Duration(milliseconds: 30));
      expect(ticks, stoppedAt);
    });

    test('JsExtensionService passes jsPromiseTimeout to all yomiHandleJsPromise calls', () {
      final src = File('lib/eval/javascript/service.dart').readAsStringSync();
      expect(src, contains('static const Duration jsPromiseTimeout = Duration(seconds: 120);'));
      expect('yomiHandleJsPromise('.allMatches(src).length, 3);
      expect('timeout: jsPromiseTimeout'.allMatches(src).length, 3);
    });
  });
}
