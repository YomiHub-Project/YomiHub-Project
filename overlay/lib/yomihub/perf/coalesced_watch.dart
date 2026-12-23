// YomiHub 0.7.4 – library streams that stay calm during a library update.
//
// Isar's watch() reads the whole result again after every write. A library
// update writes once per title, so each open Library tab re-read and rebuilt
// the entire library for every single title (Note 9: 384–468 ms stalls while
// scrolling during an update).
import 'dart:async';

/// Set while a library update writes title after title.
bool yhBulkLibraryWrite = false;

/// How often the library is read again while [yhBulkLibraryWrite] is set.
const Duration yhBulkRefreshInterval = Duration(seconds: 3);

/// Emits [query] once at the start and again after each event of [changes].
///
/// Events that arrive while a query is running, or within [interval] of the
/// previous query, are merged into one later query, so the newest state is
/// always delivered. An [interval] of zero answers every change at once.
Stream<T> yhCoalescedWatch<T>(
  Stream<void> changes,
  Future<T> Function() query, {
  Duration Function() interval = yhLibraryInterval,
}) {
  late final StreamController<T> out;
  StreamSubscription<void>? sub;
  Timer? timer;
  final sinceQuery = Stopwatch();
  var running = false;
  var dirty = false;
  var cancelled = false;

  Future<void> run() async {
    timer = null;
    running = true;
    dirty = false;
    sinceQuery
      ..reset()
      ..start();
    try {
      final value = await query();
      if (!cancelled) out.add(value);
    } catch (e, st) {
      if (!cancelled) out.addError(e, st);
    }
    running = false;
    if (dirty && !cancelled) timer = _after(run, interval(), sinceQuery);
  }

  out = StreamController<T>(
    onListen: () {
      sub = changes.listen(
        (_) {
          if (running) {
            dirty = true;
          } else {
            timer ??= _after(run, interval(), sinceQuery);
          }
        },
        onError: (Object e, StackTrace st) {
          if (!cancelled) out.addError(e, st);
        },
      );
      unawaited(run());
    },
    onCancel: () {
      // Not closed here: close() waits for this callback to finish.
      cancelled = true;
      timer?.cancel();
      return sub?.cancel();
    },
  );
  return out.stream;
}

Duration yhLibraryInterval() =>
    yhBulkLibraryWrite ? yhBulkRefreshInterval : Duration.zero;

Timer _after(
  Future<void> Function() run,
  Duration interval,
  Stopwatch sinceQuery,
) {
  final wait = interval - sinceQuery.elapsed;
  return Timer(wait.isNegative ? Duration.zero : wait, () => unawaited(run()));
}
