import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mangayomi/utils/cached_network.dart';

void main() {
  setUp(() {
    resetFailedIconUrlsForTest();
  });

  test('isCosmeticIconFailure suppresses Aidoku /sources/icons 404 spam', () {
    expect(
      isCosmeticIconFailure(
        'Bad state: Failed to load https://aidoku-community.github.io/sources/icons/vi.cmanga-v8.png.',
      ),
      isTrue,
    );
    expect(
      isCosmeticIconFailure(
        'HTTP error 404 for https://example.com/repo/icons/foo.png',
      ),
      isTrue,
    );
    expect(
      isCosmeticIconFailure(
        'Bad state: Failed to load https://cdn.example.com/manga/chapter1/001.jpg',
      ),
      isFalse,
    );
  });

  testWidgets('cachedNetworkImage skips repeat fetches for failed icon URLs', (
    tester,
  ) async {
    const deadIcon = 'https://aidoku-community.github.io/sources/icons/vi.cmanga-v8.png';
    expect(isKnownFailedIconUrl(deadIcon), isFalse);
    markFailedIconUrl(deadIcon);
    expect(isKnownFailedIconUrl(deadIcon), isTrue);

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: cachedNetworkImage(
            imageUrl: deadIcon,
            width: 37,
            height: 37,
            fit: BoxFit.contain,
            useCustomNetworkImage: false,
            suppressRepeatedFailures: true,
            errorWidget: const Icon(Icons.extension_rounded, key: Key('fallback')),
          ),
        ),
      ),
    );

    expect(find.byKey(const Key('fallback')), findsOneWidget);
  });
}
