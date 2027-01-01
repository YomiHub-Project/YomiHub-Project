import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:mangayomi/yomihub/browser/adblock.dart';

void main() {
  setUp(() {
    YomiAdBlock.enabled = true;
    YomiAdBlock.allowed = {};
    YomiAdBlock.userRules = [];
    YomiAdBlock.listHosts = {};
    YomiAdBlock.listAllow = {};
    YomiAdBlock.listAllowRules = {};
    YomiAdBlock.listGeneric = [];
    YomiAdBlock.listSite = {};
    YomiAdBlock.tmSites = Map.of(YomiAdBlock.tmDefaultSites);
    YomiAdBlock.userScripts = [];
  });

  group('YomiAdBlock off-isolate encode/decode helpers', () {
    test('round-trips site rules, allow rules, tmSites and userScripts', () {
      final site = <String, List<String>>{
        'example.com': ['.ad-top', 'div[data-ad="1"]'],
        'filmsite.*': ['.catfish'],
      };
      final allowRules = <String, List<YomiAllowRule>>{
        'cdn.example.com': [
          const YomiAllowRule(
            posDomains: {'filmsite.zone'},
            negDomains: {'bad.zone'},
            allowTypes: {'script', 'xmlhttprequest'},
            denyTypes: {'popup'},
            thirdParty: 1,
          ),
        ],
      };
      final encoded = YomiAdBlock.encodeListsForStorage(site, allowRules);
      final tmJson = jsonEncode({
        '*': {'remove': ['.banner'], 'interval': 3000},
      });
      final usJson = jsonEncode([
        {'name': 'Demo', 'match': ['*'], 'code': 'void 0;', 'enabled': true},
      ]);

      final decoded = YomiAdBlock.decodePersistedPayload(
        rawHosts: ['ads.example.com', 'track.example.net'],
        rawAllow: ['ok.example.com'],
        rawSiteJson: encoded.$1,
        rawAllowRulesJson: encoded.$2,
        rawTmSitesJson: tmJson,
        rawUserScriptsJson: usJson,
      );

      expect(decoded.listHosts, {'ads.example.com', 'track.example.net'});
      expect(decoded.listAllow, {'ok.example.com'});
      expect(decoded.listSite, site);
      expect(decoded.listAllowRules.keys, ['cdn.example.com']);
      final rule = decoded.listAllowRules['cdn.example.com']!.single;
      expect(rule.posDomains, {'filmsite.zone'});
      expect(rule.negDomains, {'bad.zone'});
      expect(rule.allowTypes, {'script', 'xmlhttprequest'});
      expect(rule.denyTypes, {'popup'});
      expect(rule.thirdParty, 1);
      expect(decoded.tmSites!['*']['interval'], 3000);
      expect(decoded.userScripts!.single['name'], 'Demo');
    });

    test('handles null/empty JSON payloads cleanly', () {
      final decoded = YomiAdBlock.decodePersistedPayload(
        rawHosts: const [],
        rawAllow: const [],
        rawSiteJson: null,
        rawAllowRulesJson: '',
        rawTmSitesJson: null,
        rawUserScriptsJson: '',
      );
      expect(decoded.listHosts, isEmpty);
      expect(decoded.listAllow, isEmpty);
      expect(decoded.listSite, isEmpty);
      expect(decoded.listAllowRules, isEmpty);
      expect(decoded.tmSites, isNull);
      expect(decoded.userScripts, isNull);
    });
  });

  group('YomiAdBlock pageScript generic CSS cache', () {
    String expectedCssLine(List<String> siteSel, List<String> generic) {
      final css = jsonEncode([
        for (final x in [...siteSel, ...generic]) '$x{display:none!important}',
      ].join('\n'));
      return 'st.textContent = $css;';
    }

    test('matches exact JSON output for empty, site-only, generic-only and combined rules', () {
      expect(
        YomiAdBlock.pageScript('a.example'),
        contains(expectedCssLine(const [], const [])),
      );

      YomiAdBlock.listGeneric = ['.gen-a', 'div[data-x="q\\r"]'];
      expect(
        YomiAdBlock.pageScript('a.example'),
        contains(expectedCssLine(const [], YomiAdBlock.listGeneric)),
      );
      // second call hits cache and must stay identical
      expect(
        YomiAdBlock.pageScript('a.example'),
        contains(expectedCssLine(const [], YomiAdBlock.listGeneric)),
      );

      YomiAdBlock.listSite = {
        'a.example': ['.site-1', '.site-2'],
      };
      expect(
        YomiAdBlock.pageScript('a.example'),
        contains(expectedCssLine(['.site-1', '.site-2'], YomiAdBlock.listGeneric)),
      );

      // Replacing listGeneric invalidates the cache immediately
      YomiAdBlock.listGeneric = ['.gen-new'];
      expect(
        YomiAdBlock.pageScript('a.example'),
        contains(expectedCssLine(['.site-1', '.site-2'], ['.gen-new'])),
      );

      // Emptying listGeneric invalidates the cache back to site-only
      YomiAdBlock.listGeneric = [];
      expect(
        YomiAdBlock.pageScript('a.example'),
        contains(expectedCssLine(['.site-1', '.site-2'], const [])),
      );
    });

    test('keeps pop-under host list identical to first 60 built-in hosts', () {
      final expectedPop = jsonEncode(YomiAdBlock.hosts.take(60).toList());
      expect(
        YomiAdBlock.pageScript('a.example'),
        contains('var POP = $expectedPop;'),
      );
    });
  });
}
