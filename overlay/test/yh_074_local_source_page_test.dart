import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:mangayomi/models/source.dart';
import 'package:mangayomi/yomihub/browse/source_overview.dart';

void main() {
  test('the built-in local source is told apart from extensions', () {
    expect(isLocalFolderSource(Source(name: 'local', lang: '')), isTrue);
    // An extension written on the device has code: it keeps the overview.
    expect(
      isLocalFolderSource(Source(name: 'My site', lang: 'vi')..isLocal = true),
      isFalse,
    );
    expect(isLocalFolderSource(Source(name: 'local', lang: 'vi')), isFalse);
  });

  test('local folders open the full list, not the extension overview', () {
    final router = File('lib/router/router.dart').readAsStringSync();
    final route = router.substring(
      router.indexOf('name: "mangaHome",'),
      router.indexOf('name: "mangaHomeFull",'),
    );
    expect(route, contains('!isLocalFolderSource('));
  });
}
