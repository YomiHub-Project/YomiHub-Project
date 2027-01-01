// YomiHub 0.7.7 (r10 S) – FC #19 / #32: reject malformed URLs in YomiCf.solve.
import 'package:flutter_test/flutter_test.dart';
import 'package:mangayomi/utils/log/logger.dart';
import 'package:mangayomi/yomihub/cloudflare/cf_challenge.dart';

void main() {
  setUp(() {
    AppLogger.resetForTest();
  });

  tearDown(() {
    AppLogger.resetForTest();
  });

  test('hostKeyForUrl normalizes valid hosts and rejects invalid URLs', () {
    expect(YomiCf.hostKeyForUrl('https://www.Example.COM/page?a=1'), 'example.com');
    expect(YomiCf.hostKeyForUrl('  https://sub.domain.org/  '), 'sub.domain.org');
    expect(YomiCf.hostKeyForUrl(''), isNull);
    expect(YomiCf.hostKeyForUrl('   '), isNull);
    expect(YomiCf.hostKeyForUrl('/relative/path'), isNull);
    expect(YomiCf.hostKeyForUrl('http://[::1'), isNull);
  });

  test('solve returns false and logs warning for malformed URL without throwing', () async {
    final logs = <(LogLevel, String)>[];
    AppLogger.testLogSink = (level, message) => logs.add((level, message));
    var called = false;

    final ok = await YomiCf.solve('http://[::1', () async {
      called = true;
      return true;
    });

    expect(ok, isFalse);
    expect(called, isFalse);
    expect(logs, hasLength(1));
    expect(logs.first.$1, LogLevel.warning);
    expect(logs.first.$2, contains('URL không hợp lệ'));
    expect(AppLogger.hasLoggedKey('cf-bad-url'), isTrue);
  });
}
