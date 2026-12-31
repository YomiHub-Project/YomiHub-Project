import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:mangayomi/yomihub/perf/coalesced_watch.dart';

void main() {
  tearDown(() => yhBulkLibraryWrite = false);

  test('bình thường: mỗi thay đổi hiện ngay', () async {
    final changes = StreamController<void>();
    var value = 0;
    final seen = <int>[];
    final sub = yhCoalescedWatch(changes.stream, () async => value).listen(seen.add);
    await Future<void>.delayed(const Duration(milliseconds: 40));
    for (value = 1; value <= 3; value++) {
      changes.add(null);
      await Future<void>.delayed(const Duration(milliseconds: 40));
    }
    expect(seen, [0, 1, 2, 3]);
    await sub.cancel();
  });

  test('đang cập nhật thư viện: gộp lại nhưng luôn có giá trị cuối', () async {
    final changes = StreamController<void>();
    var value = 0;
    final seen = <int>[];
    final sub = yhCoalescedWatch(
      changes.stream,
      () async => value,
      interval: () => const Duration(milliseconds: 100),
    ).listen(seen.add);
    await Future<void>.delayed(const Duration(milliseconds: 5));
    for (value = 1; value < 20; value++) {
      changes.add(null);
      await Future<void>.delayed(const Duration(milliseconds: 5));
    }
    value = 20;
    changes.add(null);
    await Future<void>.delayed(const Duration(milliseconds: 250));
    expect(seen.first, 0);
    expect(seen.last, 20);
    expect(seen.length, lessThan(6));
    await sub.cancel();
  });

  test('thay đổi đến trong lúc đang đọc không bị mất; lỗi không làm đứng luồng', () async {
    final changes = StreamController<void>();
    var calls = 0;
    final gate = Completer<void>();
    final seen = <int>[];
    final errors = <Object>[];
    final sub = yhCoalescedWatch(changes.stream, () async {
      calls++;
      if (calls == 1) await gate.future;
      if (calls == 2) throw StateError('x');
      return calls;
    }, interval: () => Duration.zero).listen(seen.add, onError: errors.add);
    await Future<void>.delayed(Duration.zero);
    changes.add(null);
    await Future<void>.delayed(Duration.zero);
    gate.complete();
    await Future<void>.delayed(const Duration(milliseconds: 20));
    changes.add(null);
    await Future<void>.delayed(const Duration(milliseconds: 20));
    expect(errors, hasLength(1));
    expect(seen, [1, 3]);
    await sub.cancel();
  });
}
