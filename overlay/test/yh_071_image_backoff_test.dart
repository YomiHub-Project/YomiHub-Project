import 'package:flutter_test/flutter_test.dart';
import 'package:mangayomi/utils/image_load_timeout.dart';

void main() {
  group('yh_071_image_backoff_test', () {
    test('ImageHostBreaker backs off 30s -> 2m -> 5m on consecutive failures and resets on success', () {
      var now = DateTime(2026, 12, 13, 10, 0, 0);
      final breaker = ImageHostBreaker(
        threshold: 3,
        window: const Duration(seconds: 60),
        clock: () => now,
      );

      // Trip 1 -> 30s
      expect(breaker.fail('i.hinhgg.com'), isFalse);
      expect(breaker.fail('i.hinhgg.com'), isFalse);
      expect(breaker.fail('i.hinhgg.com'), isTrue);
      expect(breaker.lastCooldownFor('i.hinhgg.com'), const Duration(seconds: 30));
      expect(breaker.blockedFor('i.hinhgg.com'), const Duration(seconds: 30));

      // Advance past 30s -> probe allowed; immediate failure -> Trip 2 (2m)
      now = now.add(const Duration(seconds: 31));
      expect(breaker.blockedFor('i.hinhgg.com'), isNull);
      expect(breaker.fail('i.hinhgg.com'), isTrue);
      expect(breaker.lastCooldownFor('i.hinhgg.com'), const Duration(minutes: 2));
      expect(breaker.blockedFor('i.hinhgg.com'), const Duration(minutes: 2));

      // Advance past 2m -> probe fails -> Trip 3 (5m) and stays capped at 5m
      now = now.add(const Duration(minutes: 2, seconds: 1));
      expect(breaker.blockedFor('i.hinhgg.com'), isNull);
      expect(breaker.fail('i.hinhgg.com'), isTrue);
      expect(breaker.lastCooldownFor('i.hinhgg.com'), const Duration(minutes: 5));

      now = now.add(const Duration(minutes: 5, seconds: 1));
      expect(breaker.blockedFor('i.hinhgg.com'), isNull);
      expect(breaker.fail('i.hinhgg.com'), isTrue);
      expect(breaker.lastCooldownFor('i.hinhgg.com'), const Duration(minutes: 5));

      // After cooldown expires and host succeeds, level resets back to 0 (30s next)
      now = now.add(const Duration(minutes: 5, seconds: 1));
      expect(breaker.blockedFor('i.hinhgg.com'), isNull);
      breaker.success('i.hinhgg.com');
      expect(breaker.tripLevel('i.hinhgg.com'), 0);
      expect(breaker.fail('i.hinhgg.com'), isFalse);
      expect(breaker.fail('i.hinhgg.com'), isFalse);
      expect(breaker.fail('i.hinhgg.com'), isTrue);
      expect(breaker.lastCooldownFor('i.hinhgg.com'), const Duration(seconds: 30));
    });
  });
}
