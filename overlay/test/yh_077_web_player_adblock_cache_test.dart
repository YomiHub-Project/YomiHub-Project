import 'package:flutter_test/flutter_test.dart';
import 'package:mangayomi/yomihub/player/web_player.dart';

void main() {
  String key({
    String url = 'https://player.example/embed/1',
    int reload = 0,
    bool block = true,
    int listUpdated = 100,
    bool enabled = true,
    bool tampermonkey = true,
    int userRuleCount = 0,
    int userScriptCount = 0,
    int genericCount = 4000,
  }) => yhWebPlayerAdblockCacheKey(
    url: url,
    reload: reload,
    block: block,
    listUpdated: listUpdated,
    enabled: enabled,
    tampermonkey: tampermonkey,
    userRuleCount: userRuleCount,
    userScriptCount: userScriptCount,
    genericCount: genericCount,
  );

  test('returns identical key for unchanged web player and AdBlock state', () {
    expect(key(), key());
  });

  test('invalidates cache key when any relevant input changes', () {
    final base = key();
    expect(key(url: 'https://player.example/embed/2'), isNot(base));
    expect(key(reload: 1), isNot(base));
    expect(key(block: false), isNot(base));
    expect(key(listUpdated: 101), isNot(base));
    expect(key(enabled: false), isNot(base));
    expect(key(tampermonkey: false), isNot(base));
    expect(key(userRuleCount: 1), isNot(base));
    expect(key(userScriptCount: 2), isNot(base));
    expect(key(genericCount: 3999), isNot(base));
  });
}
