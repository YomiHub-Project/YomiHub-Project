import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

void main() {
  group('0.7.3 r2 Code review regression fixes', () {
    test('router.dart checks (kIsTvBuild || isTv) consistently for all non-film TV routes', () {
      final routerSrc = File('lib/router/router.dart').readAsStringSync();
      // Every _TvRemovedScreen guard should cover runtime isTv in addition to kIsTvBuild.
      expect(
        RegExp(r'kIsTvBuild\s*\?\s*const\s+_TvRemovedScreen\(\)').hasMatch(routerSrc),
        isFalse,
      );
      expect(
        RegExp(r'\(kIsTvBuild\s*\|\|\s*isTv\)\s*\?\s*const\s+_TvRemovedScreen\(\)').allMatches(routerSrc).length,
        greaterThanOrEqualTo(10),
      );
    });

    test('Telegram download closes IOSink once and cleans up partial file on size mismatch', () {
      final cloudSrc = File('lib/yomihub/cloud/cloud_backup_service.dart').readAsStringSync();
      expect(cloudSrc, contains('closeSinkOnce'));
      expect(cloudSrc, contains('got != file.size'));
      final idx = cloudSrc.indexOf('if (got != file.size)');
      expect(idx, isNonNegative);
      final snippet = cloudSrc.substring(idx, idx + 260);
      expect(snippet, contains('dest.delete()'));
    });
  });
}
