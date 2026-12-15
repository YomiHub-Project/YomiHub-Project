import 'dart:async';
import 'dart:ui';

import 'package:flutter/foundation.dart' show visibleForTesting;
import 'package:flutter/painting.dart';
import 'package:flutter/scheduler.dart';
import 'package:flutter/widgets.dart';
import 'dart:io';

import 'package:flutter/services.dart';
import 'package:mangayomi/eval/lib.dart';
import 'package:mangayomi/services/download_manager/download_isolate_pool.dart';
import 'package:mangayomi/services/isolate_service.dart';
import 'package:mangayomi/services/crash_report.dart';
import 'package:mangayomi/utils/log/logger.dart';

/// YomiHub 0.2.2 – "Ứng dụng rất hay bị treo, lag, bị văng".
///
///  * Freeze detector: a 500 ms heartbeat on the UI isolate; when it fires
///    seconds late the UI thread was blocked – logged with its length, so a
///    freeze can be told apart from a slow network.
///  * Jank detector: frames slower than 700 ms are logged (build / raster
///    split). When raster time stays high (GPU-bound: blur of Liquid Glass on
///    weak GPUs), [reduceEffects] turns on and the glass blur is lowered for
///    the rest of the session.
///  * Memory pressure (Android onTrimMemory / low memory): the decoded image
///    cache is emptied instead of letting the system kill the app.
class YomiPerf with WidgetsBindingObserver {
  YomiPerf._();
  static final YomiPerf instance = YomiPerf._();

  /// Read by the Liquid Glass widgets.
  static bool reduceEffects = false;
  static final ValueNotifier<bool> reduceEffectsNotifier = ValueNotifier(false);

  bool _started = false;
  Timer? _beat;
  DateTime _last = DateTime.now();
  DateTime _lastFreezeLog = DateTime.fromMillisecondsSinceEpoch(0);
  DateTime _lastJankLog = DateTime.fromMillisecondsSinceEpoch(0);
  final List<int> _slowRaster = [];
  bool _foreground = true;
  final Stopwatch _mono = Stopwatch();
  int _lastMonoMs = 0;

  /// 0.5.2: monotonic time of the last foreground/background switch. A frame
  /// or timer gap that spans one is the OS pausing the app (APK installer,
  /// share sheet, permission page), not YomiHub blocking its UI: logs 2
  /// 04/11 09:01:05 "dựng 4855ms • màn hình: /about" was the update
  /// installer opening over the About screen.
  int _lifecycleMonoMs = -100000;
  bool get _nearLifecycleChange => _mono.elapsedMilliseconds - _lifecycleMonoMs < 2000;

  /// 0.4.3: short label of the work running in the background (library
  /// update, repository refresh…) so a freeze in the log says what caused it.
  static String _lastActivity = '';

  /// 0.4.5: current screen (set by MainScreen) – written with every slow
  /// frame so a slow screen can be found from the log alone (Xiaomi 15T:
  /// "dựng 855–1195ms" right after leaving a pushed page).
  static String route = '';
  /// 0.5.7 (S1): screen for the freeze message. The navigator observer
  /// ([CrashReports.screen], first path segment only) also sees pushed pages
  /// (reader, detail…), which [route] (set by MainScreen) does not.
  static String get currentScreen {
    final s = CrashReports.screen;
    return (s != null && s.isNotEmpty) ? s : route;
  }

  static void activity(String label) => _lastActivity = label;
  static void activityDone(String label) {
    if (_lastActivity == label) _lastActivity = '';
  }

  void start() {
    if (_started) return;
    _started = true;
    WidgetsBinding.instance.addObserver(this);
    _last = DateTime.now();
    _mono
      ..reset()
      ..start();
    // 0.4.3: the gap is measured with a monotonic Stopwatch. Wall-clock time
    // keeps running while the phone sleeps (screen off, Doze, PC suspend), so
    // the old DateTime-based check reported fake "freezes" of minutes (log:
    // "Giao diện bị treo 111.2 giây"). A Stopwatch pauses with the CPU, so a
    // large gap now really means the UI isolate was blocked.
    _beat = Timer.periodic(const Duration(milliseconds: 500), (_) {
      final now = DateTime.now();
      final monoMs = _mono.elapsedMilliseconds;
      final gap = monoMs - _lastMonoMs - 500;
      final wallGap = now.difference(_last).inMilliseconds - 500;
      _lastMonoMs = monoMs;
      _last = now;
      if (!_foreground) return; // timers are paused in background
      if (monoMs - _lifecycleMonoMs < gap + 2000) return;
      // A wall-clock jump much larger than the monotonic one = device slept.
      if (wallGap - gap > 5000) return;
      if (gap >= 2500 && gap < 600000 &&
          now.difference(_lastFreezeLog).inSeconds > 30) {
        _lastFreezeLog = now;
        AppLogger.log(
          '[Hiệu năng] Giao diện bị treo ${(gap / 1000).toStringAsFixed(1)} giây (luồng UI bị chặn)'
          '${currentScreen.isEmpty ? '' : ' • màn hình: $currentScreen'}${_lastActivity.isEmpty ? '' : ' • đang chạy: $_lastActivity'}',
          logLevel: LogLevel.warning,
        );
      }
    });
    SchedulerBinding.instance.addTimingsCallback(_onTimings);
    _memoryChannel.setMethodCallHandler((call) async {
      if (call.method == 'trimLevel' && call.arguments is int) {
        _lastAndroidTrimLevel = call.arguments as int;
        _lastAndroidTrimMonoMs = _mono.elapsedMilliseconds;
      }
      return null;
    });
    probeMemory();
  }

  void _onTimings(List<FrameTiming> timings) {
    final now = DateTime.now().millisecondsSinceEpoch;
    for (final t in timings) {
      final build = t.buildDuration.inMilliseconds;
      final raster = t.rasterDuration.inMilliseconds;
      if (raster > 40) {
        _slowRaster.add(now);
      }
      if (build + raster > 700 &&
          _foreground &&
          !_nearLifecycleChange &&
          DateTime.now().difference(_lastJankLog).inSeconds > 60) {
        _lastJankLog = DateTime.now();
        AppLogger.log(
          '[Hiệu năng] Khung hình chậm: dựng ${build}ms, vẽ ${raster}ms'
          '${route.isEmpty ? '' : ' • màn hình: $route'}${_lastActivity.isEmpty ? '' : ' • đang chạy: $_lastActivity'}',
          logLevel: LogLevel.info,
        );
      }
    }
    _slowRaster.removeWhere((t) => now - t > 10000);
    if (!reduceEffects && _slowRaster.length >= 60) {
      reduceEffects = true;
      reduceEffectsNotifier.value = true;
      AppLogger.log(
        '[Hiệu năng] GPU quá tải (≥60 khung hình vẽ chậm trong 10 giây) – tự giảm hiệu ứng làm mờ Liquid Glass',
        logLevel: LogLevel.info,
      );
    }
  }

  static const _tools = MethodChannel('com.yomihub/tools');
  static const _memoryChannel = MethodChannel('com.yomihub/memory');

  static const int trimRunningModerate = 5;
  static const int trimRunningLow = 10;
  static const int trimRunningCritical = 15;
  static const int trimUiHidden = 20;
  static const int trimBackground = 40;
  static const int trimModerate = 60;
  static const int trimComplete = 80;

  /// Returns the Android ComponentCallbacks2 label when [level] represents
  /// genuine low-memory pressure (`RUNNING_LOW`, `RUNNING_CRITICAL`, `COMPLETE`).
  /// Returns null for `UI_HIDDEN`, `BACKGROUND`, `RUNNING_MODERATE`, `MODERATE`
  /// so normal app backgrounding / HyperOS idle trims are never logged as low memory.
  static String? memoryPressureLabelForTrimLevel(int? level) {
    switch (level) {
      case trimRunningLow:
        return 'RUNNING_LOW';
      case trimRunningCritical:
        return 'RUNNING_CRITICAL';
      case trimComplete:
        return 'COMPLETE';
      default:
        return null;
    }
  }

  /// Phone RAM in MB (0 = unknown); ≤ 4 GB counts as low-RAM.
  static int totalRamMb = 0;
  static bool lowRam = false;
  int? _lastAndroidTrimLevel;
  int _lastAndroidTrimMonoMs = -100000;
  DateTime _lastTrimLog = DateTime.fromMillisecondsSinceEpoch(0);
  DateTime _lastTrim = DateTime.fromMillisecondsSinceEpoch(0);

  /// YomiHub 0.2.3: read the device RAM once and size the caches to it.
  Future<void> probeMemory() async {
    if (!Platform.isAndroid) return;
    try {
      final m = await _tools.invokeMapMethod<String, dynamic>('memInfo');
      final total = (m?['total'] as num?)?.toInt() ?? 0;
      totalRamMb = total ~/ 1048576;
      lowRam = (m?['lowRamDevice'] == true) || (totalRamMb > 0 && totalRamMb <= 4200);
      if (lowRam) {
        PaintingBinding.instance.imageCache
          ..maximumSizeBytes = 40 << 20
          ..maximumSize = 300;
      }
    } catch (_) {}
  }

  /// Frees what can be rebuilt later: decoded images, cached JS / extension
  /// runtimes, idle extension and download isolates, native (Kotatsu) caches.
  Future<String> trim({required bool critical, String reason = ''}) async {
    final now = DateTime.now();
    if (!critical && now.difference(_lastTrim).inSeconds < 20) return '';
    _lastTrim = now;
    final parts = <String>[];
    try {
      final c = PaintingBinding.instance.imageCache;
      final mb = c.currentSizeBytes ~/ 1048576;
      c.clear();
      if (critical) c.clearLiveImages();
      if (mb > 0) parts.add('ảnh $mb MB');
    } catch (_) {}
    try {
      final n = clearExtensionServiceCache();
      if (n > 0) parts.add('$n bộ chạy tiện ích');
    } catch (_) {}
    try {
      if (await getIsolateService.stopIfIdle()) parts.add('luồng tiện ích');
    } catch (_) {}
    try {
      if (DownloadIsolatePool.instance.releaseIfIdle()) parts.add('luồng tải xuống');
    } catch (_) {}
    if (Platform.isAndroid) {
      try {
        final r = await _tools.invokeMapMethod<String, dynamic>('trimMemory');
        final k = (r?['kotatsu'] as num?)?.toInt() ?? 0;
        final f = ((r?['freed'] as num?)?.toInt() ?? 0) ~/ 1048576;
        if (k > 0 || f > 0) parts.add('Java $f MB (Kotatsu $k mục)');
      } catch (_) {}
    }
    return parts.join(', ');
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    _foreground = state == AppLifecycleState.resumed;
    _lifecycleMonoMs = _mono.elapsedMilliseconds;
    _last = DateTime.now();
    _lastMonoMs = _mono.elapsedMilliseconds;
    // 0.2.3: in the background Android kills the biggest apps first – give
    // back what is idle as soon as the app is hidden
    if (state == AppLifecycleState.paused) {
      trim(critical: false, reason: 'background');
    }
  }

  /// 0.6.0 (log 16–19/11, Xiaomi 11 GB RAM): HyperOS sends a memory-pressure
  /// signal 2–9 s after every start. Handling it as critical cleared the
  /// images on screen (clearLiveImages), so the library decoded every cover
  /// again – the 649–1548 ms slow frames at /MangaLibrary right after start.
  /// Early in the run on a phone with plenty of RAM only idle caches go.
  @visibleForTesting
  static bool criticalPressure({required int uptimeMs, required int totalRamMb}) =>
      !(uptimeMs < 30000 && totalRamMb >= 6000);

  @visibleForTesting
  void setPendingAndroidTrimLevelForTest(int? level) {
    _lastAndroidTrimLevel = level;
    _lastAndroidTrimMonoMs = _mono.elapsedMilliseconds;
    if (!_mono.isRunning) _mono.start();
  }

  @override
  void didHaveMemoryPressure() {
    final hasRecentLevel = _lastAndroidTrimLevel != null &&
        (_mono.elapsedMilliseconds - _lastAndroidTrimMonoMs).abs() < 5000;
    final level = hasRecentLevel ? _lastAndroidTrimLevel : null;
    // Consume the one-shot Android trim level so a subsequent pressure callback
    // without a fresh trimLevel IPC cannot reuse a stale severe level.
    _lastAndroidTrimLevel = null;
    _lastAndroidTrimMonoMs = -100000;
    unawaited(handleMemoryPressure(trimLevel: level));
  }

  /// Handles memory pressure, trimming caches and logging ONLY when Android
  /// reported `RUNNING_LOW`, `RUNNING_CRITICAL`, or `COMPLETE` (or on
  /// non-Android platforms where no trim level exists).
  Future<void> handleMemoryPressure({int? trimLevel}) async {
    final label = memoryPressureLabelForTrimLevel(trimLevel);
    if (trimLevel != null && label == null) {
      // TRIM_MEMORY_UI_HIDDEN / TRIM_MEMORY_BACKGROUND / MODERATE: quietly drop
      // idle caches only, never log as low memory.
      await trim(critical: false, reason: 'background');
      return;
    }
    if (Platform.isAndroid && trimLevel == null) {
      // Without a verified RUNNING_LOW / RUNNING_CRITICAL / COMPLETE signal on
      // Android, avoid false low-memory warnings on 11 GB devices.
      await trim(critical: false, reason: 'unclassified');
      return;
    }
    final isSevere =
        trimLevel == trimRunningCritical || trimLevel == trimComplete;
    final critical = isSevere &&
        criticalPressure(
          uptimeMs: _mono.elapsedMilliseconds,
          totalRamMb: totalRamMb,
        );
    final freed = await trim(critical: critical, reason: critical ? '' : 'low');
    final now = DateTime.now();
    if (now.difference(_lastTrimLog).inMinutes < 10) return;
    _lastTrimLog = now;
    final details = <String>[
      if (label != null) label,
      if (totalRamMb > 0) 'RAM máy ${(totalRamMb / 1024).toStringAsFixed(1)} GB',
    ].join(', ');
    AppLogger.log(
      '[Hiệu năng] Hệ thống báo thiếu bộ nhớ'
      '${details.isNotEmpty ? ' ($details)' : ''}'
      ' – đã giải phóng: ${freed.isEmpty ? 'đã dọn bộ nhớ Java (GC), không còn bộ đệm nào khác' : freed}',
      logLevel: LogLevel.info,
    );
  }

  void stop() {
    _beat?.cancel();
    _memoryChannel.setMethodCallHandler(null);
    WidgetsBinding.instance.removeObserver(this);
    _started = false;
  }
}
