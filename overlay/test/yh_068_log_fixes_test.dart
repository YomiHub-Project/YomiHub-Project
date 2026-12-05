// YomiHub 0.6.8 – fixes for log 04–05/12/2026.
import 'package:flutter_test/flutter_test.dart';
import 'package:mangayomi/yomihub/repos/lenient_json.dart';
import 'package:mangayomi/yomihub/update/multi_source_update.dart';

void main() {
  group('YomiLenientJson', () {
    test('valid JSON is decoded unchanged and repair is not needed', () {
      var repaired = false;
      final v = YomiLenientJson.decode('{"a":[1,2,{"b":"x,}"}]}', onRepaired: () => repaired = true);
      expect(v, {
        'a': [1, 2, {'b': 'x,}'}]
      });
      expect(repaired, isFalse);
    });

    test('missing comma between objects (Evamirion plugin.json case)', () {
      const broken = '{"data":[\n  {"name":"a","version":1}\n  {"name":"b","version":2}\n]}';
      var repaired = false;
      final v = YomiLenientJson.decode(broken, onRepaired: () => repaired = true) as Map;
      expect(repaired, isTrue);
      expect((v['data'] as List).map((e) => e['name']), ['a', 'b']);
    });

    test('trailing commas, comments and BOM', () {
      const broken = '﻿{\n // index\n "a": [1, 2,],\n /* x */ "b": {"c": true,},\n}';
      final v = YomiLenientJson.decode(broken) as Map;
      expect(v['a'], [1, 2]);
      expect(v['b'], {'c': true});
    });

    test('strings containing braces, commas and escaped quotes are kept', () {
      const broken = '[{"s":"a}, {b\\" ,]"} {"s":"//not a comment"}]';
      final v = YomiLenientJson.decode(broken) as List;
      expect(v[0]['s'], 'a}, {b" ,]');
      expect(v[1]['s'], '//not a comment');
    });

    test('unrepairable text still throws FormatException', () {
      expect(() => YomiLenientJson.decode('{"a": }'), throwsFormatException);
    });
  });

  group('YomiUpdateSources.isOfflineError', () {
    test('errno 101 / DNS / no route are offline', () {
      expect(
        YomiUpdateSources.isOfflineError(
          'ClientException with SocketException: Connection failed (OS Error: Network is unreachable, errno = 101)',
        ),
        isTrue,
      );
      expect(YomiUpdateSources.isOfflineError('Failed host lookup: api.github.com'), isTrue);
      expect(YomiUpdateSources.isOfflineError('No route to host'), isTrue);
    });

    test('server errors are not offline', () {
      expect(YomiUpdateSources.isOfflineError('HTTP 503'), isFalse);
      expect(YomiUpdateSources.isOfflineError('TimeoutException after 0:00:25'), isFalse);
    });
  });
}
