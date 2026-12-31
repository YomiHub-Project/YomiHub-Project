// YomiHub 0.7.6 – Nhóm I: Per-host / per-source Cloudflare & 403 backoff
// and consolidated logging (Log 10: CBHentai ×15, b-cdn.net; Log 11: AVSub).
import 'package:flutter_test/flutter_test.dart';
import 'package:mangayomi/yomihub/cloudflare/cf_backoff.dart';

void main() {
  group('CfBackoff – Nhóm I', () {
    test('normalizes host keys and source keys consistently', () {
      expect(CfBackoff.hostKey('https://www.2tencb.pro/read/foo?bar=1'), '2tencb.pro');
      expect(CfBackoff.hostKey('WWW.VZ-5D293DAC-178.B-CDN.NET:443'), 'vz-5d293dac-178.b-cdn.net');
      expect(CfBackoff.hostKey('2tencb.pro.'), '2tencb.pro');
      expect(CfBackoff.hostKey(''), '');

      expect(
        CfBackoff.sourceKey(id: 298878918, name: 'CBHentai', lang: 'vi'),
        'src:id:298878918',
      );
      expect(
        CfBackoff.sourceKey(name: ' AVSub ', lang: 'VI'),
        'src:avsub|vi',
      );
      expect(CfBackoff.sourceKey(), '');
    });

    test('detects Cloudflare/403 errors while excluding cloud backup APIs', () {
      expect(
        CfBackoff.isCloudflareError(
          'Error: CLOUDFLARE: AnimeVietsub chỉ cho trình duyệt vào.',
        ),
        isTrue,
      );
      expect(
        CfBackoff.isCloudflareError('Failed to bypass Cloudflare (https://2tencb.pro).'),
        isTrue,
      );
      expect(CfBackoff.isCloudflareError('HTTP 403 Forbidden'), isTrue);
      expect(CfBackoff.isCloudflareError('statusCode: 403'), isTrue);
      expect(
        CfBackoff.isCloudflareError(
          'Drive list: HTTP 403 Google Drive API has not been used in project',
        ),
        isFalse,
      );
      expect(CfBackoff.isCloudflareError('HTTP 404 Not Found'), isFalse);
      expect(CfBackoff.isCloudflareError(null), isFalse);
    });

    test('exponential backoff escalates along ladder and caps at max', () {
      var now = DateTime(2026, 12, 31, 8, 0, 0);
      final backoff = CfBackoff(
        ladder: const [
          Duration(minutes: 1),
          Duration(minutes: 2),
          Duration(minutes: 5),
        ],
        clock: () => now,
      );

      // Trip 1 -> 1m
      final d1 = backoff.recordBlock('https://2tencb.pro', label: 'CBHentai');
      expect(d1.isNewTrip, isTrue);
      expect(d1.level, 1);
      expect(d1.cooldown, const Duration(minutes: 1));
      expect(backoff.remainingCooldown('2tencb.pro'), const Duration(minutes: 1));
      expect(backoff.shouldSkipBackground('www.2tencb.pro'), isTrue);

      // Advance past 1m -> Trip 2 -> 2m
      now = now.add(const Duration(minutes: 1, seconds: 1));
      expect(backoff.remainingCooldown('2tencb.pro'), isNull);
      final d2 = backoff.recordBlock('2tencb.pro');
      expect(d2.isNewTrip, isTrue);
      expect(d2.level, 2);
      expect(d2.cooldown, const Duration(minutes: 2));

      // Advance past 2m -> Trip 3 -> 5m (cap)
      now = now.add(const Duration(minutes: 2, seconds: 1));
      final d3 = backoff.recordBlock('2tencb.pro');
      expect(d3.level, 3);
      expect(d3.cooldown, const Duration(minutes: 5));

      // Advance past 5m -> Trip 4 stays capped at 5m
      now = now.add(const Duration(minutes: 5, seconds: 1));
      final d4 = backoff.recordBlock('2tencb.pro');
      expect(d4.level, 4);
      expect(d4.cooldown, const Duration(minutes: 5));
      expect(backoff.lastCooldownFor('2tencb.pro'), const Duration(minutes: 5));
    });

    test('default ladder matches 1m -> 2m -> 5m -> 10m -> 30m cap', () {
      var now = DateTime(2026, 12, 31, 9, 0, 0);
      final backoff = CfBackoff(clock: () => now);
      final expected = const [
        Duration(minutes: 1),
        Duration(minutes: 2),
        Duration(minutes: 5),
        Duration(minutes: 10),
        Duration(minutes: 30),
        Duration(minutes: 30),
      ];
      for (final exp in expected) {
        final d = backoff.recordBlock('avsub.example');
        expect(d.cooldown, exp);
        now = now.add(exp + const Duration(seconds: 1));
      }
    });

    test('background requests skip during cooldown; manual retry clears immediately', () {
      var now = DateTime(2026, 12, 31, 10, 0, 0);
      final backoff = CfBackoff(clock: () => now);

      backoff.recordBlock('2tencb.pro', label: 'CBHentai');
      expect(backoff.allowAttempt('2tencb.pro'), isFalse);
      expect(backoff.shouldSkipBackground('2tencb.pro'), isTrue);
      // Other hosts are unaffected.
      expect(backoff.allowAttempt('other.example'), isTrue);

      // Late/repeated block during active cooldown does NOT extend blockedUntil.
      now = now.add(const Duration(seconds: 20));
      final sup = backoff.recordBlock('2tencb.pro');
      expect(sup.isNewTrip, isFalse);
      expect(backoff.remainingCooldown('2tencb.pro'), const Duration(seconds: 40));

      // User explicitly taps retry -> clears cooldown & resets level immediately.
      expect(backoff.allowAttempt('2tencb.pro', manual: true), isTrue);
      expect(backoff.isBlocked('2tencb.pro'), isFalse);
      expect(backoff.levelOf('2tencb.pro'), 0);
      expect(backoff.suppressedCountOf('2tencb.pro'), 0);
      expect(backoff.totalCountOf('2tencb.pro'), 0);
    });

    test('markSolved clears cooldown, resets backoff level and repeat counter', () {
      var now = DateTime(2026, 12, 31, 11, 0, 0);
      final backoff = CfBackoff(clock: () => now);

      backoff.recordBlock('2tencb.pro', message: 'CBHentai CF');
      now = now.add(const Duration(minutes: 1, seconds: 1));
      backoff.recordBlock('2tencb.pro', message: 'CBHentai CF');
      backoff.recordSuppressed('2tencb.pro');
      expect(backoff.levelOf('2tencb.pro'), 2);
      expect(backoff.isBlocked('2tencb.pro'), isTrue);

      // Cloudflare solved / clearance cookie obtained.
      backoff.markSolved('www.2tencb.pro');
      expect(backoff.isBlocked('2tencb.pro'), isFalse);
      expect(backoff.levelOf('2tencb.pro'), 0);
      expect(backoff.suppressedCountOf('2tencb.pro'), 0);
      expect(backoff.totalCountOf('2tencb.pro'), 0);

      // A later block starts back at level 1 (1 minute).
      final next = backoff.recordBlock('2tencb.pro', message: 'CBHentai CF');
      expect(next.level, 1);
      expect(next.cooldown, const Duration(minutes: 1));
    });

    test('minLevel keeps escalating when a post-solve probe immediately fails', () {
      var now = DateTime(2026, 12, 31, 11, 30, 0);
      final backoff = CfBackoff(clock: () => now);

      backoff.recordBlock('2tencb.pro');
      final prevLevel = backoff.levelOf('2tencb.pro');
      expect(prevLevel, 1);

      // Simulate saveFromWebView clearing cooldown before the retry probe fails.
      backoff.markSolved('2tencb.pro');
      final postFail = backoff.recordBlock('2tencb.pro', minLevel: prevLevel + 1);
      expect(postFail.level, 2);
      expect(postFail.cooldown, const Duration(minutes: 2));
    });

    test('aggregates 15 CBHentai hits in 51s into 1 initial log + 1 summary with repeat count', () {
      var now = DateTime(2026, 12, 29, 1, 12, 9);
      final backoff = CfBackoff(
        logWindow: const Duration(minutes: 1),
        clock: () => now,
      );
      final emitted = <String>[];

      for (var i = 0; i < 15; i++) {
        final d = backoff.recordBlock(
          '2tencb.pro',
          label: 'CBHentai',
          message: '[Cloudflare] Tiện ích "CBHentai" (vi): vẫn không tải được trang (2tencb.pro)',
        );
        if (d.shouldLog && d.logMessage != null) {
          emitted.add(d.logMessage!);
        }
        now = now.add(const Duration(seconds: 3));
      }

      // During the burst only 1 line is emitted instead of 15 identical errors.
      expect(emitted.length, 1);
      expect(emitted.single, contains('CBHentai'));
      expect(emitted.single, contains('tạm nghỉ 1 phút'));
      expect(backoff.suppressedCountOf('2tencb.pro'), 14);
      expect(backoff.totalCountOf('2tencb.pro'), 15);

      // Flushing emits 1 consolidated summary line with the exact repeat count.
      final summary = backoff.flushSummary('2tencb.pro');
      expect(summary, isNotNull);
      expect(summary, contains('CBHentai'));
      expect(summary, contains('đã lặp 14 lần'));
      expect(backoff.suppressedCountOf('2tencb.pro'), 0);
      expect(backoff.flushSummary('2tencb.pro'), isNull);
    });

    test('flushAllSummaries consolidates per host independently', () {
      var now = DateTime(2026, 12, 31, 12, 0, 0);
      final backoff = CfBackoff(clock: () => now);

      backoff.recordBlock('2tencb.pro', label: 'CBHentai', message: 'CBHentai blocked');
      backoff.recordBlock('2tencb.pro');
      backoff.recordBlock('2tencb.pro');
      backoff.recordBlock('src:avsub|vi', label: 'AVSub', message: 'AVSub blocked');
      backoff.recordBlock('src:avsub|vi');

      final lines = backoff.flushAllSummaries();
      expect(lines.length, 2);
      expect(lines.any((l) => l.contains('CBHentai blocked') && l.contains('đã lặp 2 lần')), isTrue);
      expect(lines.any((l) => l.contains('AVSub blocked') && l.contains('đã lặp 1 lần')), isTrue);
      expect(backoff.flushAllSummaries(), isEmpty);
    });

    test('periodic logWindow flush emits consolidated summary automatically on next hit', () {
      var now = DateTime(2026, 12, 31, 13, 0, 0);
      final backoff = CfBackoff(
        ladder: const [Duration(minutes: 5)],
        logWindow: const Duration(minutes: 1),
        clock: () => now,
      );

      final first = backoff.recordBlock('vz-5d293dac-178.b-cdn.net', message: 'b-cdn 403');
      expect(first.shouldLog, isTrue);

      now = now.add(const Duration(seconds: 10));
      expect(backoff.recordSuppressed('vz-5d293dac-178.b-cdn.net').shouldLog, isFalse);
      now = now.add(const Duration(seconds: 10));
      expect(backoff.recordSuppressed('vz-5d293dac-178.b-cdn.net').shouldLog, isFalse);

      now = now.add(const Duration(seconds: 45)); // > 1m logWindow, still in 5m cooldown
      final periodic = backoff.recordSuppressed('vz-5d293dac-178.b-cdn.net');
      expect(periodic.shouldLog, isTrue);
      expect(periodic.logMessage, contains('đã lặp 3 lần'));
      expect(periodic.suppressedCount, 0);
    });
  });
}
