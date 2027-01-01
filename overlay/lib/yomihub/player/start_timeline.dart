import 'package:mangayomi/utils/log/logger.dart';

enum YhStartStep { list, pick, open, frame }

/// 0.7.7: how long each step took between touching an episode and its first
/// picture. One log line, only when the whole took more than [slowAfter].
/// Only the server's name goes into the line, never an address.
class YhStartTimeline {
  static const slowAfter = Duration(seconds: 10);

  static DateTime Function() clock = DateTime.now;
  static void Function(String line) sink = (line) =>
      AppLogger.log(line, logLevel: LogLevel.warning);

  static final _runs = <String, _Run>{};

  static void begin(String key) {
    if (_runs.length > 8) _runs.remove(_runs.keys.first);
    final now = clock();
    _runs[key] = _Run(now);
  }

  static bool active(String key) => _runs.containsKey(key);

  /// A step counts once: the time since the step before it.
  static void mark(String key, YhStartStep step) {
    final run = _runs[key];
    if (run == null || run.secs.containsKey(step)) return;
    final now = clock();
    // The list was fetched for a download, and the episode opened much later.
    if (step == YhStartStep.pick &&
        now.difference(run.last) > const Duration(minutes: 1)) {
      _runs.remove(key);
      return;
    }
    run.secs[step] = now.difference(run.last);
    run.last = now;
  }

  static void finish(String key, {String? server}) {
    final run = _runs[key];
    if (run == null) return;
    mark(key, YhStartStep.frame);
    _runs.remove(key);
    final total = clock().difference(run.start);
    if (total <= slowAfter) return;
    sink(format(run.secs, total, server));
  }

  static String _s(Map<YhStartStep, Duration> m, YhStartStep s) =>
      '${m[s]?.inSeconds ?? 0}';

  static String format(
    Map<YhStartStep, Duration> secs,
    Duration total,
    String? server,
  ) {
    final name = (server ?? '')
        .replaceAll(RegExp(r'https?://\S+'), '')
        .replaceAll(RegExp(r'\s+'), ' ')
        .trim();
    return '[Trình phát] Mở tập chậm ${total.inSeconds} giây – '
        'lấy danh sách máy chủ ${_s(secs, YhStartStep.list)} s, '
        'chọn máy chủ ${_s(secs, YhStartStep.pick)} s, '
        'mở luồng ${_s(secs, YhStartStep.open)} s, '
        'khung hình đầu ${_s(secs, YhStartStep.frame)} s'
        '${name.isEmpty ? '' : ' – máy chủ "$name"'}';
  }
}

class _Run {
  _Run(this.start) : last = start;
  final DateTime start;
  DateTime last;
  final secs = <YhStartStep, Duration>{};
}