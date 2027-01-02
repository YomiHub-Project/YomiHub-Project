import 'package:flutter_test/flutter_test.dart';
import 'package:mangayomi/utils/platform_utils.dart';
import 'package:mangayomi/yomihub/playbooks/playbooks_host_wiring.dart';
import 'package:yomihub_plugin_play_books/yomihub_plugin_play_books.dart';

void main() {
  test('Google Play Books is off on a TV layout regardless of the preference', () {
    configureYomiPlayBooksHost();
    debugIsTvOverride = true;
    addTearDown(() {
      debugIsTvOverride = null;
      PlayBooksHostRegistry.reset();
    });
    expect(YomiPlayBooks.enabled, isFalse);
  });
}
