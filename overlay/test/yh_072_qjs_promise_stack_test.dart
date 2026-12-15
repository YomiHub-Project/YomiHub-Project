import 'dart:async';

import 'package:flutter_qjs/flutter_qjs.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mangayomi/eval/javascript/qjs_promise_safe.dart';

class _FakeJsRuntime extends FlutterJsPlatformEmpty {
  int jobTicks = 0;
  bool throwOnExecute = false;
  void Function(int tick)? onExecute;

  @override
  int executePendingJob() {
    jobTicks++;
    onExecute?.call(jobTicks);
    if (throwOnExecute) {
      throw StateError('disposed runtime');
    }
    return 0;
  }
}

void main() {
  group('0.7.2 yomiHandleJsPromise (RoPhim/QuickJS Stack Overflow fix)', () {
    test('survives >3500 poll ticks without unwinding Stack Overflow', () async {
      final rt = _FakeJsRuntime();
      final completer = Completer<String>();
      var pollCallbacks = 0;

      rt.onExecute = (tick) {
        if (tick >= 3500 && !completer.isCompleted) {
          completer.complete('[{"url":"https://cdn.example/video.m3u8"}]');
        }
      };

      final res = await yomiHandleJsPromise(
        rt,
        JsEvalResult("Instance of 'Future<dynamic>'", completer.future),
        pollInterval: Duration.zero,
        onPollTick: () => pollCallbacks++,
      );

      final ticksAtReturn = pollCallbacks;
      await Future<void>.delayed(const Duration(milliseconds: 20));
      expect(res.stringResult, '[{"url":"https://cdn.example/video.m3u8"}]');
      expect(rt.jobTicks, greaterThanOrEqualTo(3500));
      expect(pollCallbacks, ticksAtReturn);
    });

    test('cancels periodic pump timer when JS future fails', () async {
      final rt = _FakeJsRuntime();
      final completer = Completer<String>();
      var pollCallbacks = 0;

      rt.onExecute = (tick) {
        if (tick >= 5 && !completer.isCompleted) {
          completer.completeError(StateError('promise rejected'));
        }
      };

      await expectLater(
        () => yomiHandleJsPromise(
          rt,
          JsEvalResult("Instance of 'Future<dynamic>'", completer.future),
          pollInterval: const Duration(milliseconds: 1),
          onPollTick: () => pollCallbacks++,
        ),
        throwsA(isA<StateError>()),
      );

      final ticksAtError = pollCallbacks;
      await Future<void>.delayed(const Duration(milliseconds: 25));
      expect(pollCallbacks, ticksAtError);
    });

    test('cancels periodic pump timer on timeout', () async {
      final rt = _FakeJsRuntime();
      final completer = Completer<String>();
      var pollCallbacks = 0;

      await expectLater(
        () => yomiHandleJsPromise(
          rt,
          JsEvalResult("Instance of 'Future<dynamic>'", completer.future),
          timeout: const Duration(milliseconds: 20),
          pollInterval: const Duration(milliseconds: 1),
          onPollTick: () => pollCallbacks++,
        ),
        throwsA(isA<TimeoutException>()),
      );

      final ticksAtTimeout = pollCallbacks;
      await Future<void>.delayed(const Duration(milliseconds: 25));
      expect(pollCallbacks, ticksAtTimeout);
    });

    test('swallows executePendingJob exceptions and handles sync fallback', () async {
      final rt = _FakeJsRuntime()..throwOnExecute = true;
      final completer = Completer<String>();
      rt.onExecute = (tick) {
        if (tick >= 3 && !completer.isCompleted) {
          completer.complete('ok');
        }
      };

      final asyncRes = await yomiHandleJsPromise(
        rt,
        JsEvalResult("Instance of 'Future<dynamic>'", completer.future),
        pollInterval: const Duration(milliseconds: 1),
      );
      expect(asyncRes.stringResult, 'ok');

      final syncInput = JsEvalResult('{"done":true}', '{"done":true}');
      final syncRes = await yomiHandleJsPromise(rt, syncInput);
      expect(identical(syncRes, syncInput), isTrue);
      expect(syncRes.stringResult, '{"done":true}');
    });
  });
}
