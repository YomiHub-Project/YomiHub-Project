import 'package:flutter_test/flutter_test.dart';
import 'package:mangayomi/yomihub/player/web_player.dart';

void main() {
  String key({
    int listHostCount = 0,
    int listSiteCount = 0,
    int rulesHash = 0,
  }) => yhWebPlayerAdblockCacheKey(
    url: 'https://player.example/embed/1',
    reload: 0,
    block: true,
    listUpdated: 0,
    enabled: true,
    tampermonkey: true,
    userRuleCount: 1,
    userScriptCount: 1,
    genericCount: 0,
    listHostCount: listHostCount,
    listSiteCount: listSiteCount,
    rulesHash: rulesHash,
  );

  test('invalidates cache key when host/site counts or rule content hash change', () {
    final base = key(listHostCount: 10, listSiteCount: 2, rulesHash: 111);
    expect(key(listHostCount: 11, listSiteCount: 2, rulesHash: 111), isNot(base));
    expect(key(listHostCount: 10, listSiteCount: 3, rulesHash: 111), isNot(base));
    expect(key(listHostCount: 10, listSiteCount: 2, rulesHash: 222), isNot(base));
  });
}
