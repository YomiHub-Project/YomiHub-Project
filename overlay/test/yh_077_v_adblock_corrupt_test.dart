import 'package:flutter_test/flutter_test.dart';
import 'package:mangayomi/yomihub/browser/adblock.dart';

void main() {
  test('corrupt JSON in one field never wipes hosts, allowlist, or valid maps', () {
    final decoded = YomiAdBlock.decodePersistedPayload(
      rawHosts: ['ads.example.com', 'pop.example.net'],
      rawAllow: ['ok.example.com'],
      rawSiteJson: '{"site.example":[".ad"]}',
      rawAllowRulesJson: '{not-valid-json',
      rawTmSitesJson: '{"*":{"remove":[".x"]}',
      rawUserScriptsJson: 'bad-userscripts',
    );

    expect(decoded.listHosts, {'ads.example.com', 'pop.example.net'});
    expect(decoded.listAllow, {'ok.example.com'});
    expect(decoded.listSite, {'site.example': ['.ad']});
    expect(decoded.listAllowRules, isEmpty);
    expect(decoded.tmSites, isNull);
    expect(decoded.userScripts, isNull);
  });

  test('corrupt site JSON still preserves hosts and valid allow rules', () {
    final decoded = YomiAdBlock.decodePersistedPayload(
      rawHosts: ['ads.example.com'],
      rawAllow: ['ok.example.com'],
      rawSiteJson: 'broken',
      rawAllowRulesJson: '{"cdn.example":[{"t":1}]}',
      rawTmSitesJson: null,
      rawUserScriptsJson: null,
    );

    expect(decoded.listHosts, {'ads.example.com'});
    expect(decoded.listAllow, {'ok.example.com'});
    expect(decoded.listSite, isEmpty);
    expect(decoded.listAllowRules['cdn.example']!.single.thirdParty, 1);
  });
}
