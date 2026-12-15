import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mangayomi/utils/cached_network.dart';
import 'package:mangayomi/utils/image_load_timeout.dart';

void main() {
  setUp(() {
    resetFailedIconUrlsForTest();
  });

  group('0.7.3 L6 Image local proxy host unwrap, connect timeout & icon 404', () {
    test('logImageHost and effectiveImageHost never blame bare 127.0.0.1', () {
      const kotatsuAbs =
          'http://127.0.0.1:47350/kotatsu/image?source=sayhentai&page=https%3A%2F%2Fcdn.example.net%2F01.jpg';
      expect(effectiveImageHost(Uri.parse(kotatsuAbs)), 'cdn.example.net');
      expect(logImageHost(kotatsuAbs), 'cdn.example.net (qua cổng nội bộ)');

      const kotatsuRel =
          'http://127.0.0.1:47350/kotatsu/image?source=truyenqq&page=%2Fimg%2F01.jpg';
      expect(effectiveImageHost(Uri.parse(kotatsuRel)), isEmpty);
      expect(logImageHost(kotatsuRel), 'nguồn truyenqq (qua cổng nội bộ)');

      const h2Proxy =
          'http://127.0.0.1:47340/yh_h2?u=https%3A%2F%2Fimg.cdn.org%2Fpage.webp';
      expect(effectiveImageHost(Uri.parse(h2Proxy)), 'img.cdn.org');
      expect(logImageHost(h2Proxy), 'img.cdn.org (qua cổng nội bộ)');
    });

    test('imageConnectTimeoutFor shortens connect timeout on degraded hosts', () {
      final remote = Uri.parse('https://hentaicb.help/wp-content/uploads/1.webp');
      expect(
        imageConnectTimeoutFor(remote, priorHostFailures: 0),
        kImageConnectTimeout,
      );
      expect(
        imageConnectTimeoutFor(remote, priorHostFailures: 1),
        kImageDegradedConnectTimeout,
      );
      expect(
        kImageDegradedConnectTimeout < kImageConnectTimeout &&
            kImageConnectTimeout < kImageLoadTimeout,
        isTrue,
      );

      final loopback = Uri.parse('http://127.0.0.1:47350/kotatsu/image?source=x');
      expect(imageConnectTimeoutFor(loopback), isNull);
    });

    test('ImageHostBreaker exposes failCountFor and exempts 127.0.0.1', () {
      final b = ImageHostBreaker(threshold: 3);
      expect(b.fail('127.0.0.1'), isFalse);
      expect(b.failCountFor('127.0.0.1'), 0);

      expect(b.fail('cdn.down.example'), isFalse);
      expect(b.failCountFor('cdn.down.example'), 1);
      b.success('cdn.down.example');
      expect(b.failCountFor('cdn.down.example'), 0);
    });

    testWidgets('cachedCompressedNetworkImage suppresses known failed Aidoku icons', (
      tester,
    ) async {
      const deadIcon =
          'https://aidoku-community.github.io/sources/icons/vi.cmanga-v8.png';
      expect(isCosmeticIconFailure(deadIcon), isTrue);
      markFailedIconUrl(deadIcon);

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: cachedCompressedNetworkImage(
              imageUrl: deadIcon,
              width: 37,
              height: 37,
              fit: BoxFit.contain,
              useCustomNetworkImage: false,
              errorWidget: const Icon(Icons.extension_rounded, key: Key('fallback2')),
            ),
          ),
        ),
      );

      expect(find.byKey(const Key('fallback2')), findsOneWidget);
    });
  });
}
