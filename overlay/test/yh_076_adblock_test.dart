// YomiHub 0.7.6 – Nhóm E: AdBlock `@@` exception rules, player video safety,
// and filter-list parse-time sanity check.
import 'dart:math' show min;
import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:mangayomi/yomihub/browser/adblock.dart';

void _resetAdBlock() {
  YomiAdBlock.enabled = true;
  YomiAdBlock.allowed = {};
  YomiAdBlock.userRules = [];
  YomiAdBlock.listHosts = {};
  YomiAdBlock.listAllow = {};
  YomiAdBlock.listAllowRules = {};
  YomiAdBlock.listGeneric = [];
  YomiAdBlock.listSite = {};
  YomiAdBlock.blockedCount = 0;
}

void _applyParsed(List<String> bodies) {
  final p = YomiAdBlock.parseLists(bodies);
  YomiAdBlock.listHosts = p.$1;
  YomiAdBlock.listGeneric = p.$2;
  YomiAdBlock.listSite = p.$3;
  YomiAdBlock.listAllow = p.$4;
  YomiAdBlock.listAllowRules = p.$5;
}

void main() {
  setUp(_resetAdBlock);
  tearDown(_resetAdBlock);

  group('rules the web player needs', () {
    test('a site keeps its rules when its address ends differently', () {
      expect(YomiAdBlock.siteName('www.site.zone'), 'site');
      expect(YomiAdBlock.siteName('a.site.co.uk'), 'site');
      _applyParsed([
        'filmsite.*##.banner\nfilmsite.zone##.catfish\nbad*.zone##.x',
      ]);
      expect(YomiAdBlock.selectorsFor('filmsite.zone'), ['.catfish', '.banner']);
      expect(YomiAdBlock.selectorsFor('filmsite.cam'), ['.banner']);
      expect(YomiAdBlock.selectorsFor('othersite.cam'), isEmpty);
    });

    test('the ad blocker notice of Film4K is hidden, never removed', () {
      const rule = '.unit-guard:not(video)';
      expect(YomiAdBlock.selectorsFor('fiml4k.fun'), [rule]);
      expect(YomiAdBlock.selectorsFor('othersite.cam'), isEmpty);
      final s = YomiAdBlock.pageScript('fiml4k.fun');
      expect(s, contains('$rule{display:none!important}'));
      final removed = RegExp(r'var SEL = (.*);').firstMatch(s)!.group(1)!;
      expect(removed, isNot(contains('unit-guard')));
    });

    test('a source brings its own rules, which can only hide', () {
      String at(String rules) => 'https://a.example/watch/x?e=s01e02#yhhide=${Uri.encodeComponent(rules)}';
      expect(YomiAdBlock.sourceRules(at('.guard\n.ad > a:hover')), ['.guard:not(video)']);
      expect(YomiAdBlock.sourceRules(at('.guard\ndiv.pop:empty')), ['.guard:not(video)', 'div.pop:empty']);
      expect(YomiAdBlock.sourceRules(at('.x{} body{background:url(//a)}')), isEmpty);
      expect(YomiAdBlock.sourceRules('https://a.example/#yhhide=%E0%A4%A'), isEmpty);
      expect(YomiAdBlock.sourceRules('https://a.example/?yhhide=.x'), isEmpty);
      final s = YomiAdBlock.pageScript('a.example', page: at('.guard'));
      expect(s, contains('.guard:not(video){display:none!important}'));
      expect(RegExp(r'var SEL = (.*);').firstMatch(s)!.group(1)!, isNot(contains('.guard')));
    });

    test('picture rules for some sites become selectors', () {
      final r = YomiAdBlock.pictureRule(r'||cdn.example.com/*banner$image,domain=site.a.vn|~not.vn')!;
      expect(r.$2, ['site.a.vn']);
      expect(r.$1, 'img[src*="cdn.example.com/"][src*="banner"],iframe[src*="cdn.example.com/"][src*="banner"]');
      expect(YomiAdBlock.pictureRule(r'||cdn.example.com^$script,domain=site.vn'), isNull);
      expect(YomiAdBlock.pictureRule(r'||cdn.example.com^$image'), isNull);
      expect(YomiAdBlock.pictureRule(r'||cdn.example.com^$image,domain=~site.vn'), isNull);
      expect(YomiAdBlock.pictureRule('||cdn.example.com^'), isNull);
    });

    test('the page script asks for the rules of an embedded player', () {
      final s = YomiAdBlock.pageScript('filmsite.zone');
      expect(s, contains("callHandler('yhAdRules'"));
      expect(s, contains(r"join('\n')"));
      expect(s, isNot(contains('=>')));
      expect(s, contains(r'close ad|skip ad)\s*$/i'));
      File('build/yh_adblock_page.js').writeAsStringSync(s);
    });
  });

  group('@@ global exception rules & subdomain boundary', () {
    test('@@||cdn.example.com^ allows host and subdomains without prefix leaks', () {
      _applyParsed([
        [
          '! Block parent domain and siblings',
          '||example.com^',
          '||evil-cdn.example.com^',
          '||notcdn.example.com^',
          '@@||cdn.example.com^',
          '@@||stats.britishbaseball.org.uk^',
          '@@||h8ww9.clksz.com^',
          '||stats.britishbaseball.org.uk^',
          '||h8ww9.clksz.com^',
        ].join('\n'),
      ]);

      expect(YomiAdBlock.isAd('https://cdn.example.com/app.js'), isFalse);
      expect(YomiAdBlock.isAd('https://sub.cdn.example.com/app.js'), isFalse);
      expect(YomiAdBlock.isAd('https://evil-cdn.example.com/app.js'), isTrue);
      expect(YomiAdBlock.isAd('https://notcdn.example.com/app.js'), isTrue);
      expect(YomiAdBlock.isAd('https://ads.example.com/app.js'), isTrue);
      expect(YomiAdBlock.isAd('https://stats.britishbaseball.org.uk/s.js'), isFalse);
      expect(YomiAdBlock.isAd('https://h8ww9.clksz.com/check'), isFalse);
    });

    test('@@||www.example.com^ does not broaden to sibling subdomains', () {
      _applyParsed([
        [
          '||example.com^',
          '@@||www.example.com^',
        ].join('\n'),
      ]);

      expect(YomiAdBlock.isAd('https://www.example.com/ok.js'), isFalse);
      expect(YomiAdBlock.isAd('https://ads.example.com/ad.js'), isTrue);
    });

    test('path exception rules do not become whole-host allow rules', () {
      _applyParsed([
        [
          '||bbc.co.uk^',
          '||example.org^',
          '@@||bbc.co.uk^*/adverts.js',
          '@@||example.org/safe.js',
        ].join('\n'),
      ]);

      expect(YomiAdBlock.listAllow, isEmpty);
      expect(YomiAdBlock.listAllowRules, isEmpty);
      expect(YomiAdBlock.isAd('https://bbc.co.uk/ads/banner.js'), isTrue);
      expect(YomiAdBlock.isAd('https://example.org/tracker.js'), isTrue);
    });
  });

  group('Real EasyList, ABPVN, EasyPrivacy & uBlock Origin rules', () {
    test('ABPVN imasdk & googlesyndication domain-scoped exceptions', () {
      _applyParsed([
        [
          '! ABPVN real rules',
          '||imasdk.googleapis.com^',
          '||pagead2.googlesyndication.com^',
          r'@@||imasdk.googleapis.com^$script,xmlhttprequest,domain=vieon.vn|fptplay.vn|24h.com.vn|game24h.vn|sctvonline.vn|danet.vn|vtvgo.vn|toku.strp2p.com',
          r'@@||pagead2.googlesyndication.com^$script,xmlhttprequest,image,domain=www.gvnvh18z.com|streamc.xyz|truyenqq.com.vn|film4k.net',
          r'@@||ads.gatacivi.com^$stylesheet,script,~third-party',
          '||ads.gatacivi.com^',
        ].join('\n'),
      ]);

      // ABPVN imasdk (also in built-in hostRegex)
      expect(
        YomiAdBlock.isAd(
          'https://imasdk.googleapis.com/js/sdkloader/ima3.js',
          pageUrl: 'https://vieon.vn/xem-phim',
        ),
        isFalse,
      );
      expect(
        YomiAdBlock.isAd(
          'https://imasdk.googleapis.com/js/sdkloader/ima3.js',
          pageUrl: 'https://www.fptplay.vn/xem',
          resourceType: 'script',
        ),
        isFalse,
      );
      expect(
        YomiAdBlock.isAd(
          'https://imasdk.googleapis.com/js/sdkloader/ima3.js',
          pageUrl: 'https://sub.vtvgo.vn/',
          resourceType: 'xhr',
        ),
        isFalse,
      );
      expect(
        YomiAdBlock.isAd(
          'https://imasdk.googleapis.com/js/sdkloader/ima3.js',
          pageUrl: 'https://vieon.vn/xem-phim',
          resourceType: 'image',
        ),
        isTrue,
      );
      expect(
        YomiAdBlock.isAd(
          'https://imasdk.googleapis.com/js/sdkloader/ima3.js',
          pageUrl: 'https://notvieon.vn/',
        ),
        isTrue,
      );
      expect(
        YomiAdBlock.isAd('https://imasdk.googleapis.com/js/sdkloader/ima3.js'),
        isTrue,
      );

      // www. normalization in domain= list
      expect(
        YomiAdBlock.isAd(
          'https://pagead2.googlesyndication.com/pagead/js/adsbygoogle.js',
          pageUrl: 'https://www.gvnvh18z.com/post',
        ),
        isFalse,
      );
      expect(
        YomiAdBlock.isAd(
          'https://pagead2.googlesyndication.com/pagead/js/adsbygoogle.js',
          pageUrl: 'https://gvnvh18z.com/post',
        ),
        isFalse,
      );
      expect(
        YomiAdBlock.isAd(
          'https://pagead2.googlesyndication.com/pagead/js/adsbygoogle.js',
          pageUrl: 'https://other.example/',
        ),
        isTrue,
      );

      // ~third-party (first-party only)
      expect(
        YomiAdBlock.isAd(
          'https://ads.gatacivi.com/app.js',
          pageUrl: 'https://gatacivi.com/home',
          resourceType: 'script',
        ),
        isFalse,
      );
      expect(
        YomiAdBlock.isAd(
          'https://ads.gatacivi.com/app.js',
          pageUrl: 'https://other.example/',
          resourceType: 'script',
        ),
        isTrue,
      );
      expect(
        YomiAdBlock.isAd('https://ads.gatacivi.com/app.js'),
        isTrue,
      );
    });

    test('EasyList, EasyPrivacy & uBlock options (negated domains, badfilter, elemhide, doc, media, subdocument)', () {
      _applyParsed([
        [
          '||cdn-neg.example.com^',
          r'@@||cdn-neg.example.com^$domain=~excluded.com',
          '||cdn-mix.example.com^',
          r'@@||cdn-mix.example.com^$domain=site.com|~sub.site.com',
          '||ad.yieldlab.net^',
          r'@@||ad.yieldlab.net^$script,domain=spiegel.de,badfilter',
          '||eh.example.com^',
          r'@@||eh.example.com^$elemhide',
          r'@@||eh.example.com^$generichide',
          r'@@||eh.example.com^$specifichide',
          '||optout.networkadvertising.org^',
          r'@@||optout.networkadvertising.org^$document',
          '||fp.antiadblockcore.com^',
          r'@@||fp.antiadblockcore.com^$~doc,~popup,domain=intercelestial.com|pahe.plus',
          '||wild.example.com^',
          r'@@||wild.example.com^$script,domain=bg-gledai.*|gledaitv.*|bg-gledai.video',
          '||wildonly.example.com^',
          r'@@||wildonly.example.com^$script,domain=bg-gledai.*|gledaitv.*',
          '||static.vrv.co^',
          r'@@||static.vrv.co^$media,domain=crunchyroll.com',
          '||ads.rogersmedia.com^',
          r'@@||ads.rogersmedia.com^$subdocument,domain=cbc.ca',
          '||api.perfops.net^',
          r'@@||api.perfops.net^$script,xmlhttprequest,domain=cdnperf.com|dnsperf.com',
        ].join('\n'),
      ]);

      // Negated domain (~excluded.com)
      expect(
        YomiAdBlock.isAd(
          'https://cdn-neg.example.com/a.js',
          pageUrl: 'https://good.com/',
        ),
        isFalse,
      );
      expect(
        YomiAdBlock.isAd(
          'https://cdn-neg.example.com/a.js',
          pageUrl: 'https://notexcluded.com/',
        ),
        isFalse,
      );
      expect(
        YomiAdBlock.isAd(
          'https://cdn-neg.example.com/a.js',
          pageUrl: 'https://excluded.com/',
        ),
        isTrue,
      );
      expect(
        YomiAdBlock.isAd(
          'https://cdn-neg.example.com/a.js',
          pageUrl: 'https://sub.excluded.com/',
        ),
        isTrue,
      );
      expect(YomiAdBlock.isAd('https://cdn-neg.example.com/a.js'), isTrue);

      // Mixed positive + negated domain
      expect(
        YomiAdBlock.isAd(
          'https://cdn-mix.example.com/a.js',
          pageUrl: 'https://site.com/',
        ),
        isFalse,
      );
      expect(
        YomiAdBlock.isAd(
          'https://cdn-mix.example.com/a.js',
          pageUrl: 'https://ok.site.com/',
        ),
        isFalse,
      );
      expect(
        YomiAdBlock.isAd(
          'https://cdn-mix.example.com/a.js',
          pageUrl: 'https://sub.site.com/',
        ),
        isTrue,
      );

      // badfilter and cosmetic exception rules must NOT allow network requests
      expect(
        YomiAdBlock.isAd(
          'https://ad.yieldlab.net/a.js',
          pageUrl: 'https://spiegel.de/',
          resourceType: 'script',
        ),
        isTrue,
      );
      expect(YomiAdBlock.isAd('https://eh.example.com/a.js'), isTrue);

      // $document only matches document requests
      expect(
        YomiAdBlock.isAd(
          'https://optout.networkadvertising.org/choices',
          resourceType: 'document',
        ),
        isFalse,
      );
      expect(
        YomiAdBlock.isAd(
          'https://optout.networkadvertising.org/pixel.js',
          resourceType: 'script',
        ),
        isTrue,
      );
      expect(
        YomiAdBlock.isAd('https://optout.networkadvertising.org/pixel.js'),
        isTrue,
      );

      // $~doc,~popup allows sub-resources, denies document & popup
      expect(
        YomiAdBlock.isAd(
          'https://fp.antiadblockcore.com/a.js',
          pageUrl: 'https://pahe.plus/',
        ),
        isFalse,
      );
      expect(
        YomiAdBlock.isAd(
          'https://fp.antiadblockcore.com/p',
          pageUrl: 'https://pahe.plus/',
          resourceType: 'document',
        ),
        isTrue,
      );
      expect(
        YomiAdBlock.isAd(
          'https://fp.antiadblockcore.com/p',
          pageUrl: 'https://pahe.plus/',
          resourceType: 'popup',
        ),
        isTrue,
      );

      // Wildcard domain tokens skipped safely; wildcard-only rule dropped
      expect(
        YomiAdBlock.isAd(
          'https://wild.example.com/a.js',
          pageUrl: 'https://bg-gledai.video/',
        ),
        isFalse,
      );
      expect(
        YomiAdBlock.isAd(
          'https://wild.example.com/a.js',
          pageUrl: 'https://other.com/',
        ),
        isTrue,
      );
      expect(
        YomiAdBlock.isAd(
          'https://wildonly.example.com/a.js',
          pageUrl: 'https://anything.com/',
        ),
        isTrue,
      );

      // $media and $subdocument
      expect(
        YomiAdBlock.isAd(
          'https://static.vrv.co/assets/player',
          pageUrl: 'https://crunchyroll.com/',
          resourceType: 'media',
        ),
        isFalse,
      );
      expect(
        YomiAdBlock.isAd(
          'https://static.vrv.co/assets/player',
          pageUrl: 'https://crunchyroll.com/',
          resourceType: 'script',
        ),
        isTrue,
      );
      expect(
        YomiAdBlock.isAd(
          'https://ads.rogersmedia.com/frame',
          pageUrl: 'https://cbc.ca/',
          resourceType: 'subdocument',
        ),
        isFalse,
      );
      expect(
        YomiAdBlock.isAd(
          'https://ads.rogersmedia.com/frame',
          pageUrl: 'https://cbc.ca/',
          resourceType: 'script',
        ),
        isTrue,
      );

      // EasyPrivacy
      expect(
        YomiAdBlock.isAd(
          'https://api.perfops.net/rum',
          pageUrl: 'https://cdnperf.com/',
          resourceType: 'xmlhttprequest',
        ),
        isFalse,
      );
    });

    test('intercept passes pageUrl for domain exceptions and keeps tear-off compatible', () {
      _applyParsed([
        [
          '||imasdk.googleapis.com^',
          r'@@||imasdk.googleapis.com^$script,xmlhttprequest,domain=vieon.vn|fptplay.vn',
        ].join('\n'),
      ]);

      expect(
        YomiAdBlock.intercept(
          'https://vieon.vn/xem',
          'https://imasdk.googleapis.com/js/sdkloader/ima3.js',
        ),
        isNull,
      );
      expect(YomiAdBlock.blockedCount, 0);

      final blocked = YomiAdBlock.intercept(
        'https://other.example/xem',
        'https://imasdk.googleapis.com/js/sdkloader/ima3.js',
      );
      expect(blocked?.statusCode, 204);
      expect(YomiAdBlock.blockedCount, 1);

      // Verify existing 1-arg tear-off compatibility (used by web_scanner.dart).
      final urls = [
        'https://doubleclick.net/ad.js',
        'https://example.org/ok.js',
      ];
      expect(urls.where(YomiAdBlock.isAd).toList(), ['https://doubleclick.net/ad.js']);
    });

    test('userRules @@ exception overrides user and list blocks', () {
      _applyParsed(['||tracker.example.com^']);
      YomiAdBlock.userRules = [
        '||blocked.example.com^',
        r'@@||blocked.example.com^$domain=trusted.example',
        '@@||tracker.example.com^',
      ];

      expect(YomiAdBlock.isAd('https://tracker.example.com/a.js'), isFalse);
      expect(
        YomiAdBlock.isAd(
          'https://blocked.example.com/a.js',
          pageUrl: 'https://trusted.example/',
        ),
        isFalse,
      );
      expect(
        YomiAdBlock.isAd(
          'https://blocked.example.com/a.js',
          pageUrl: 'https://other.example/',
        ),
        isTrue,
      );
    });

    test('YomiAllowRule JSON round-trip preserves all fields', () {
      const rule = YomiAllowRule(
        posDomains: {'vieon.vn', 'fptplay.vn'},
        negDomains: {'ads.vieon.vn'},
        allowTypes: {'script', 'xmlhttprequest'},
        denyTypes: {'popup'},
        thirdParty: 1,
      );
      final back = YomiAllowRule.fromJson(rule.toJson());
      expect(back.posDomains, rule.posDomains);
      expect(back.negDomains, rule.negDomains);
      expect(back.allowTypes, rule.allowTypes);
      expect(back.denyTypes, rule.denyTypes);
      expect(back.thirdParty, 1);
    });
  });

  group('Player video requests are not blocked improperly', () {
    test('video stream extensions and media hint bypass false-positive listHosts', () {
      _applyParsed(['||cdn-false-pos.example.com^']);

      for (final u in [
        'https://cdn-false-pos.example.com/hls/master.m3u8?token=abc',
        'https://cdn-false-pos.example.com/hls/seg_0001.ts',
        'https://cdn-false-pos.example.com/dash/manifest.mpd',
        'https://cdn-false-pos.example.com/dash/init.m4s',
        'https://cdn-false-pos.example.com/video/720p.mp4',
        'https://cdn-false-pos.example.com/video/clip.webm',
        'https://cdn-false-pos.example.com/movie/ep1.mkv',
        'https://cdn-false-pos.example.com/adventure/ep1.mp4',
      ]) {
        expect(YomiAdBlock.isVideoStreamUrl(u), isTrue, reason: u);
        expect(YomiAdBlock.isAd(u), isFalse, reason: u);
        expect(YomiAdBlock.intercept('https://phim.example.com/', u), isNull, reason: u);
      }

      // Extension-less player stream with explicit media hint
      expect(
        YomiAdBlock.isAd(
          'https://cdn-false-pos.example.com/stream/chunk?id=42',
          isMedia: true,
        ),
        isFalse,
      );
      expect(
        YomiAdBlock.isAd(
          'https://cdn-false-pos.example.com/stream/chunk?id=42',
          resourceType: 'media',
        ),
        isFalse,
      );

      // Non-media tracker on same listHosts host stays blocked
      expect(YomiAdBlock.isAd('https://cdn-false-pos.example.com/tracker.js'), isTrue);
    });

    test('obvious ad-tracking video endpoints and built-in ad hosts stay blocked', () {
      _applyParsed(['||cdn-false-pos.example.com^']);

      for (final u in [
        'https://cdn-false-pos.example.com/ads/preroll.mp4',
        'https://cdn-false-pos.example.com/ad/spot.m3u8',
        'https://cdn-false-pos.example.com/vast/video.mp4',
        'https://cdn-false-pos.example.com/vpaid/creative.mp4',
        'https://cdn-false-pos.example.com/quangcao/intro.m3u8',
        'https://cdn-false-pos.example.com/qc_01.ts',
        'https://cdn-false-pos.example.com/tracking/pixel.mp4',
        'https://doubleclick.net/gampad/ads.mp4',
      ]) {
        expect(YomiAdBlock.isAd(u), isTrue, reason: u);
      }

      expect(
        YomiAdBlock.isAd('https://doubleclick.net/gampad/ads', isMedia: true),
        isTrue,
      );
      expect(
        YomiAdBlock.isAd('https://cdn-false-pos.example.com/ads/video', isMedia: true),
        isTrue,
      );
    });
  });

  group('Parse-time benchmark sanity check', () {
    test('parseLists handles 50k realistic lines quickly with <=20% overhead vs legacy loop', () {
      final sb = StringBuffer();
      for (var i = 0; i < 35000; i++) {
        sb.writeln('||ads$i.example.com^');
      }
      for (var i = 0; i < 10000; i++) {
        sb.writeln('0.0.0.0 track$i.example.net');
      }
      for (var i = 0; i < 4500; i++) {
        sb.writeln('##.ad-box-$i');
      }
      for (var i = 0; i < 500; i++) {
        sb.writeln(
          '@@||cdn$i.example.org^\$script,xmlhttprequest,domain=site$i.vn|other$i.com',
        );
      }
      final body = sb.toString();

      // Baseline approximating the pre-0.7.6 parser that skipped all @@ lines.
      final netRule = RegExp(r'^\|\|([a-z0-9.-]+\.[a-z]{2,})\^(?:\$(.*))?$');
      final hostsLine = RegExp(r'^(?:0\.0\.0\.0|127\.0\.0\.1)\s+([a-z0-9.-]+\.[a-z]{2,})\s*$');
      final simpleSel = RegExp(r'^[#.]?[a-z0-9_\-]+(?:\[[a-z\-]+(?:[*^$]?="[^"]*")?\])?(?:[#.][a-z0-9_\-]+)*$', caseSensitive: false);

      int baselineParse() {
        final out = <String>{};
        final generic = <String>{};
        for (var raw in const LineSplitter().convert(body)) {
          raw = raw.trim();
          if (raw.isEmpty || raw.startsWith('!') || raw.startsWith('[')) continue;
          final hide = raw.indexOf('##');
          if (hide >= 0 && !raw.contains('#@#') && !raw.contains('#?#') && !raw.contains('#\$#') && !raw.contains('#%#')) {
            final sel = raw.substring(hide + 2).trim();
            if (sel.isNotEmpty && sel.length <= 160 && simpleSel.hasMatch(sel)) generic.add(sel);
            continue;
          }
          final line = raw.toLowerCase();
          if (line.startsWith('#') || line.startsWith('@@')) continue;
          final m = netRule.firstMatch(line);
          if (m != null) {
            final opts = m.group(2) ?? '';
            if (opts.contains('domain=') || opts.contains('redirect') || opts.contains('removeparam') ||
                opts.contains('csp') || opts.contains('~third-party') || opts.contains('important,')) {
              continue;
            }
            out.add(m.group(1)!);
            continue;
          }
          final h = hostsLine.firstMatch(line);
          if (h != null) out.add(h.group(1)!);
        }
        return out.length + generic.length;
      }

      // Warm up JIT.
      baselineParse();
      YomiAdBlock.parseLists([body]);

      // The best of five: other programs on the computer disturb a single run.
      var base = 1 << 40, fresh = 1 << 40;
      var baseCount = 0;
      var parsed = YomiAdBlock.parseLists([body]);
      for (var i = 0; i < 5; i++) {
        final sw = Stopwatch()..start();
        baseCount = baselineParse();
        base = min(base, sw.elapsedMicroseconds);
        sw.reset();
        parsed = YomiAdBlock.parseLists([body]);
        fresh = min(fresh, sw.elapsedMicroseconds);
      }

      expect(baseCount, 49500);
      expect(parsed.$1.length, 45000);
      expect(parsed.$5.length, 500);
      expect(
        fresh,
        lessThan((base * 1.2).ceil() + 5000),
        reason: 'new=${fresh}us vs baseline=${base}us',
      );
    });
  });
}
