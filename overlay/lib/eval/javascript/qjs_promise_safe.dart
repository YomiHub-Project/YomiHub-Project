import 'dart:async';

import 'package:flutter_qjs/flutter_qjs.dart';

/// Non-recursive replacement for `flutter_qjs`'s `HandlePromises.handlePromise`
/// when `value.rawResult` is a Dart `Future` (e.g. QuickJS `Promise` bridged by
/// `QuickJsRuntime2.evaluateAsync`).
///
/// Upstream `handlePromise` (`handle_promises.dart`) polls `executePendingJob()`
/// via `fnEvaluatePromise`, which calls `await Future.delayed(20ms, () =>
/// fnEvaluatePromise!.call())` recursively. Each 20ms poll tick chains a new
/// suspended `async` frame; once the promise resolves (~46s+ after slow
/// DNS/Tor/Cloudflare retries), the entire chain unwinds synchronously on the
/// call stack and overflows Windows' 1 MB main-thread stack.
///
/// Using an iterative `Timer.periodic` cancelled in `finally` keeps stack
/// depth O(1) regardless of wait duration and stops polling immediately on
/// completion, error, or timeout.
Future<JsEvalResult> yomiHandleJsPromise(
  JavascriptRuntime runtime,
  JsEvalResult value, {
  Duration? timeout,
  Duration pollInterval = const Duration(milliseconds: 20),
  void Function()? onPollTick,
}) async {
  final raw = value.rawResult;
  if (raw is! Future<dynamic>) {
    return runtime.handlePromise(value, timeout: timeout);
  }

  final pump = Timer.periodic(pollInterval, (_) {
    onPollTick?.call();
    try {
      runtime.executePendingJob();
    } catch (_) {
      // Ignore errors if the runtime is disposed while a promise winds down.
    }
  });

  try {
    final future = raw.then<JsEvalResult>(
      (dynamic res) => res is JsEvalResult ? res : JsEvalResult('$res', raw),
    );
    return await (timeout != null ? future.timeout(timeout) : future);
  } finally {
    pump.cancel();
  }
}
