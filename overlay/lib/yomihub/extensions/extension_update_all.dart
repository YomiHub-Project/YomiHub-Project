import 'package:mangayomi/yomihub/i18n/yomi_tr.dart';
import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:mangayomi/models/settings.dart';
import 'package:mangayomi/models/source.dart';
import 'package:mangayomi/services/fetch_sources_list.dart';
import 'package:mangayomi/yomihub/extensions/repo_log_format.dart';
import 'package:mangayomi/services/http/rhttp/rhttp.dart'
    show RhttpTimeoutException;
import 'package:mangayomi/utils/log/logger.dart';

class UpdateAllResult {
  final int succeeded;
  final int failed;
  final int retriedCount;
  final List<String> failedNames;

  const UpdateAllResult({
    required this.succeeded,
    required this.failed,
    required this.retriedCount,
    this.failedNames = const [],
  });
}

/// 0.7.2 (Issue #3 #8): Resilient "Update all" runner for extensions.
///
/// Retries timed-out extensions up to [defaultMaxRetries] times with exponential
/// backoff, never aborts remaining extensions when one fails, and reports
/// final succeeded/failed counts.
class YomiExtensionUpdateAll {
  YomiExtensionUpdateAll._();

  static const int defaultMaxRetries = 2;

  /// 0.7.5: trạng thái chung, không gắn với một màn hình, để quay lại màn Tiện
  /// ích vẫn thấy đang cập nhật và không bấm chạy lần hai.
  static final ValueNotifier<bool> running = ValueNotifier<bool>(false);

  /// Như [runAll], nhưng trả null khi đã có một lượt đang chạy.
  static Future<UpdateAllResult?> runAllExclusive(
    List<Source> sources,
    Future<void> Function(Source) updateOne,
  ) async {
    if (running.value) return null;
    running.value = true;
    try {
      return await runAll(sources, updateOne);
    } finally {
      running.value = false;
    }
  }

  static Duration backoffForAttempt(int retryNumber) =>
      Duration(seconds: 2 * retryNumber);

  static bool isTimeoutError(Object error) {
    if (error is TimeoutException || error is RhttpTimeoutException) {
      return true;
    }
    if (error is YomiLoggedError) {
      return isTimeoutError(error.inner);
    }
    final msg = error.toString().toLowerCase();
    return msg.contains('timeoutexception') ||
        msg.contains('timed out') ||
        msg.contains('hết thời gian');
  }

  static Future<({bool ok, int retriesUsed, Object? lastError})> updateWithRetry(
    Source source,
    Future<void> Function(Source) updateOne, {
    int maxRetries = defaultMaxRetries,
    Duration Function(int retryNumber)? backoffForRetry,
    Future<void> Function(Duration)? wait,
  }) async {
    final delayFn = backoffForRetry ?? backoffForAttempt;
    final sleeper = wait ?? Future<void>.delayed;
    var retriesUsed = 0;

    while (true) {
      try {
        await updateOne(source);
        return (ok: true, retriesUsed: retriesUsed, lastError: null);
      } catch (e) {
        if (!isTimeoutError(e) || retriesUsed >= maxRetries) {
          return (ok: false, retriesUsed: retriesUsed, lastError: e);
        }
        retriesUsed++;
        await sleeper(delayFn(retriesUsed));
      }
    }
  }

  /// Updates a single extension without swallowing errors from repo refresh.
  ///
  /// When [targetRepo] has a valid URL, fetches only that repository so
  /// [TimeoutException] / [YomiLoggedError] propagate directly to
  /// [updateWithRetry]. When [targetRepo] is missing, falls back to
  /// [refreshAll] and throws when every repository attempt fails.
  static Future<void> runSingleSourceUpdate({
    required Repo? targetRepo,
    required Iterable<Repo> repos,
    required Future<void> Function(Repo repo) fetchOne,
    required Future<({int ok, List<RepoRefreshFailure> failures})> Function(
      Iterable<Repo> repos,
      Future<void> Function(Repo repo) fetchOne,
    )
    refreshAll,
  }) async {
    if (targetRepo != null && (targetRepo.jsonUrl ?? '').trim().isNotEmpty) {
      await fetchOne(targetRepo);
      return;
    }
    final result = await refreshAll(repos, fetchOne);
    if (result.ok == 0 && result.failures.isNotEmpty) {
      RepoRefreshFailure? timeout;
      for (final f in result.failures) {
        if (f.kind == RepoFailureKind.timeout) {
          timeout = f;
          break;
        }
      }
      if (timeout != null) {
        throw TimeoutException('${timeout.repoLabel}: ${timeout.shortReason}');
      }
      final first = result.failures.first;
      throw Exception('${first.repoLabel}: ${first.shortReason}');
    }
  }

  static Future<UpdateAllResult> runAll(
    List<Source> sources,
    Future<void> Function(Source) updateOne, {
    int maxRetries = defaultMaxRetries,
    Duration Function(int retryNumber)? backoffForRetry,
    Future<void> Function(Duration)? wait,
  }) async {
    var succeeded = 0;
    var failed = 0;
    var totalRetries = 0;
    final failedNames = <String>[];

    for (final source in sources) {
      final outcome = await updateWithRetry(
        source,
        updateOne,
        maxRetries: maxRetries,
        backoffForRetry: backoffForRetry,
        wait: wait,
      );
      totalRetries += outcome.retriesUsed;
      if (outcome.ok) {
        succeeded++;
      } else {
        failed++;
        final label = (source.name ?? '').trim().isNotEmpty
            ? source.name!.trim()
            : 'id:${source.id ?? '?'}';
        failedNames.add(label);
        AppLogger.logOnce(
          'ext-update-all-fail:${source.id ?? label}',
          '[Cập nhật tất cả] Bỏ qua "$label" sau ${outcome.retriesUsed} lần thử lại: ${outcome.lastError}',
          logLevel: LogLevel.warning,
        );
      }
    }

    if (failed > 0 || totalRetries > 0) {
      AppLogger.log(
        '[Cập nhật tất cả] Hoàn tất: $succeeded thành công, $failed thất bại (thử lại $totalRetries lần).',
        logLevel: failed > 0 ? LogLevel.warning : LogLevel.info,
      );
    }

    return UpdateAllResult(
      succeeded: succeeded,
      failed: failed,
      retriedCount: totalRetries,
      failedNames: List.unmodifiable(failedNames),
    );
  }

  static String summaryMessage(UpdateAllResult result) {
    if (result.failed == 0) {
      return tr('Đã cập nhật {p0} tiện ích.', {'p0': result.succeeded});
    }
    final preview = result.failedNames.take(3).join(', ');
    final extra = result.failedNames.length - 3;
    final suffix = extra > 0 ? '$preview, +$extra' : preview;
    return tr('Cập nhật xong: {p0} thành công, {p1} thất bại ({p2}).', {
      'p0': result.succeeded,
      'p1': result.failed,
      'p2': suffix,
    });
  }
}
