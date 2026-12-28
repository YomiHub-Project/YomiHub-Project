import 'package:flutter_test/flutter_test.dart';
import 'package:mangayomi/utils/image_load_timeout.dart';

void main() {
  group('yh_075_image_host_test', () {
    test('detects synthetic extension-only fake local hosts accurately', () {
      expect(isFakeLocalImageHost('damconuong-cache.local'), isTrue);
      expect(isFakeLocalImageHost('DAMCONUONG-CACHE.LOCAL.'), isTrue);
      expect(isFakeLocalImageHost('source-cache.local'), isTrue);
      expect(isFakeLocalImageHost('img.cache.local'), isTrue);
      expect(isFakeLocalImageHost('assets.extension.local'), isTrue);
      expect(isFakeLocalImageHost('placeholder.invalid'), isTrue);
      expect(
        isExtensionOnlyImageUri(Uri.parse('https://damconuong-cache.local/a.jpg')),
        isTrue,
      );

      // Loopback bridges and ordinary hosts/mDNS must not be flagged as fake.
      expect(isFakeLocalImageHost('127.0.0.1'), isFalse);
      expect(isFakeLocalImageHost('localhost'), isFalse);
      expect(isFakeLocalImageHost('::1'), isFalse);
      expect(isFakeLocalImageHost('hentaivn.show'), isFalse);
      expect(isFakeLocalImageHost('upload.truyenhentaivn.store'), isFalse);
      expect(isFakeLocalImageHost('i.hinhgg.com'), isFalse);
      expect(isFakeLocalImageHost('nas.local'), isFalse);
    });

    test('uses shorter timeouts for covers than reader pages while preserving Kotatsu bridge', () {
      final cover = Uri.parse('https://hentaivn.show/covers/1.jpg');
      final kotatsu = Uri.parse('http://127.0.0.1:47350/kotatsu/image?page=https%3A%2F%2Fcdn.example%2F1.jpg');
      final fakeLocal = Uri.parse('https://damconuong-cache.local/cover.webp');

      expect(kCoverImageLoadTimeout < kImageLoadTimeout, isTrue);
      expect(kCoverImageConnectTimeout < kImageConnectTimeout, isTrue);
      expect(kCoverImageDegradedConnectTimeout < kCoverImageConnectTimeout, isTrue);

      expect(imageTimeoutFor(cover, isCover: true), kCoverImageLoadTimeout);
      expect(imageTimeoutFor(cover, isCover: false), kImageLoadTimeout);
      expect(imageTimeoutFor(kotatsu, isCover: true), kImageLocalBridgeTimeout);

      expect(
        imageConnectTimeoutFor(cover, isCover: true, priorHostFailures: 0),
        kCoverImageConnectTimeout,
      );
      expect(
        imageConnectTimeoutFor(cover, isCover: true, priorHostFailures: 2),
        kCoverImageDegradedConnectTimeout,
      );
      expect(
        imageConnectTimeoutFor(cover, isCover: false, priorHostFailures: 0),
        kImageConnectTimeout,
      );
      expect(
        imageConnectTimeoutFor(cover, isCover: false, priorHostFailures: 2),
        kImageDegradedConnectTimeout,
      );
      expect(imageConnectTimeoutFor(fakeLocal, isCover: true), isNull);
    });

    test('describeImageLoadError and ImageFailWarnLog report actual cover timeout seconds', () {
      final err = ImageLoadTimeoutException(
        'hentaivn.show',
        kCoverImageLoadTimeout,
      );
      expect(
        describeImageLoadError(err, host: 'hentaivn.show'),
        contains('${kCoverImageLoadTimeout.inSeconds} giây'),
      );
      expect(
        describeImageLoadError(
          err,
          host: 'hentaivn.show',
          timeout: kImageLoadTimeout,
        ),
        contains('${kImageLoadTimeout.inSeconds} giây'),
      );

      final emitted = <String>[];
      final warnLog = ImageFailWarnLog(
        emit: emitted.add,
        useTimer: false,
      );
      warnLog.record('hentaivn.show', err, now: DateTime(2026, 12, 28, 9, 0));
      expect(emitted.length, 1);
      expect(emitted.first, contains('${kCoverImageLoadTimeout.inSeconds} giây'));
    });

    test('persists degraded hosts across restart and retries automatically after TTL', () {
      var now = DateTime(2026, 12, 28, 9, 0, 0);
      Map<String, dynamic>? saved;

      final firstSession = ImageHostBreaker(
        threshold: 3,
        cooldownLadder: const [
          Duration(seconds: 30),
          Duration(minutes: 5),
        ],
        persistenceTtl: const Duration(hours: 6),
        maxPersistedCooldown: const Duration(minutes: 30),
        onChanged: (snap) => saved = snap,
        clock: () => now,
      );

      // Simulate HTTP 522 tripping the breaker on upload.truyenhentaivn.store
      expect(firstSession.fail('upload.truyenhentaivn.store', statusCode: 522), isFalse);
      expect(firstSession.fail('upload.truyenhentaivn.store', statusCode: 522), isFalse);
      expect(firstSession.fail('upload.truyenhentaivn.store', statusCode: 522), isTrue);
      expect(saved, isNotNull);

      // Restart 10 seconds later: host must remain blocked for remaining 20s
      now = now.add(const Duration(seconds: 10));
      final secondSession = ImageHostBreaker(
        threshold: 3,
        cooldownLadder: const [
          Duration(seconds: 30),
          Duration(minutes: 5),
        ],
        persistenceTtl: const Duration(hours: 6),
        maxPersistedCooldown: const Duration(minutes: 30),
        onChanged: (snap) => saved = snap,
        clock: () => now,
      );
      expect(secondSession.importState(saved!), 1);
      expect(
        secondSession.blockedFor('upload.truyenhentaivn.store'),
        const Duration(seconds: 20),
      );

      // After cooldown expires, allow automatic retry probe
      now = now.add(const Duration(seconds: 25));
      expect(secondSession.blockedFor('upload.truyenhentaivn.store'), isNull);

      // If probe still fails, it re-trips immediately at level 2 (5m)
      expect(secondSession.fail('upload.truyenhentaivn.store', statusCode: 503), isTrue);
      expect(
        secondSession.lastCooldownFor('upload.truyenhentaivn.store'),
        const Duration(minutes: 5),
      );

      // After 5m probe succeeds, host is cleared from persisted map
      now = now.add(const Duration(minutes: 5, seconds: 1));
      expect(secondSession.blockedFor('upload.truyenhentaivn.store'), isNull);
      secondSession.success('upload.truyenhentaivn.store');
      expect(saved, isEmpty);
    });

    test('persistenceTtl purges stale entries and clamps clock-skew openUntil', () {
      final now = DateTime(2026, 12, 28, 12, 0, 0);
      final b = ImageHostBreaker(
        threshold: 3,
        persistenceTtl: const Duration(hours: 6),
        maxPersistedCooldown: const Duration(minutes: 30),
        clock: () => now,
      );
      final expiredAt = now.subtract(const Duration(hours: 7)).millisecondsSinceEpoch;
      final recentAt = now.subtract(const Duration(minutes: 2)).millisecondsSinceEpoch;
      final farFutureOpen = now.add(const Duration(days: 30)).millisecondsSinceEpoch;

      final loaded = b.importState({
        'old.host.example': [5, expiredAt, 0, 2, expiredAt],
        'skewed.host.example': [3, recentAt, farFutureOpen, 2, recentAt],
        'corrupt.host.example': ['bad'],
      });
      expect(loaded, 1);
      expect(b.blockedFor('old.host.example'), isNull);
      expect(b.blockedFor('skewed.host.example'), const Duration(minutes: 30));
    });

    test('offline guard and global network outage guard do not mark hosts broken', () {
      var now = DateTime(2026, 12, 28, 10, 0, 0);
      var online = false;
      final b = ImageHostBreaker(
        threshold: 2,
        isOnline: () => online,
        globalFailureHostThreshold: 3,
        globalFailureWindow: const Duration(seconds: 20),
        globalOutageGrace: const Duration(seconds: 30),
        clock: () => now,
      );

      // Device reports offline -> never trip breaker
      expect(b.fail('hentaivn.show', statusCode: null), isFalse);
      expect(b.fail('hentaivn.show', statusCode: null), isFalse);
      expect(b.blockedFor('hentaivn.show'), isNull);
      expect(b.isOfflineOrOutage, isTrue);

      // Online again, but 3 distinct hosts suffer network errors (status == null)
      // within 20s -> treated as general outage, no host tripped.
      online = true;
      expect(b.fail('host-a.example', statusCode: null), isFalse);
      expect(b.fail('host-b.example', statusCode: null), isFalse);
      expect(b.fail('host-c.example', statusCode: null), isFalse);
      expect(b.isOfflineOrOutage, isTrue);
      expect(b.fail('host-c.example', statusCode: null), isFalse);
      expect(b.blockedFor('host-a.example'), isNull);
      expect(b.blockedFor('host-b.example'), isNull);
      expect(b.blockedFor('host-c.example'), isNull);

      // A real HTTP response (e.g. 522 / 503) proves internet is reachable
      expect(b.fail('upload.truyenhentaivn.store', statusCode: 522), isFalse);
      expect(b.isOfflineOrOutage, isFalse);
      expect(b.fail('upload.truyenhentaivn.store', statusCode: 522), isTrue);
      expect(b.blockedFor('upload.truyenhentaivn.store'), isNotNull);
    });

    test('fake local hosts never pollute ImageHostBreaker', () {
      final b = ImageHostBreaker(threshold: 1);
      expect(b.fail('damconuong-cache.local', statusCode: null), isFalse);
      expect(b.blockedFor('damconuong-cache.local'), isNull);
      expect(b.failCountFor('damconuong-cache.local'), 0);
    });

    test('stale cache fallback decision prefers cached cover when host blocked, offline, or fake local', () {
      expect(
        shouldPreferStaleCache(
          isHostBlocked: true,
          isOffline: false,
          isFakeLocalHost: false,
        ),
        isTrue,
      );
      expect(
        shouldPreferStaleCache(
          isHostBlocked: false,
          isOffline: true,
          isFakeLocalHost: false,
        ),
        isTrue,
      );
      expect(
        shouldPreferStaleCache(
          isHostBlocked: false,
          isOffline: false,
          isFakeLocalHost: true,
        ),
        isTrue,
      );
      expect(
        shouldPreferStaleCache(
          isHostBlocked: false,
          isOffline: false,
          isFakeLocalHost: false,
        ),
        isFalse,
      );
      expect(shouldKeepExpiredCacheFile(isCover: true, hasValidBytes: true), isTrue);
      expect(shouldKeepExpiredCacheFile(isCover: false, hasValidBytes: true), isFalse);
      expect(shouldKeepExpiredCacheFile(isCover: true, hasValidBytes: false), isFalse);
    });
  });
}
