import 'package:mangayomi/yomihub/prefs/yomi_hive.dart';
import 'dart:convert';
import 'dart:typed_data';
import 'dart:isolate';

import 'package:flutter_inappwebview/flutter_inappwebview.dart';
import 'package:hive/hive.dart';
import 'package:http/http.dart' as http;

/// YomiHub ad blocker for the built-in browser.
///
/// Three layers, in the spirit of uBlock Origin / Adblock Plus:
///  1. network filter: requests to known ad / tracker / pop-under hosts are
///     cancelled (one combined regex, cheap enough to run on every request);
///  2. cosmetic filter: common ad containers are hidden with CSS;
///  3. a small script (like the Tampermonkey ad-block gist) that keeps
///     removing ad nodes added later, plus the user's own rules
///     (`example.com##.banner` to hide, `||ads.example.com^` to block).
class YomiAdBlock {
  static const _box = 'yomihub_browser';

  /// Ad, tracker and pop-under networks (incl. ones common on Vietnamese
  /// streaming / reading sites).
  static const List<String> hosts = [
    'doubleclick.net', 'googlesyndication.com', 'googleadservices.com',
    'google-analytics.com', 'googletagmanager.com', 'googletagservices.com',
    'adservice.google.com', 'pagead2.googlesyndication.com', 'imasdk.googleapis.com',
    'adnxs.com', 'adsrvr.org', 'amazon-adsystem.com', 'criteo.com', 'criteo.net',
    'taboola.com', 'outbrain.com', 'pubmatic.com', 'rubiconproject.com', 'openx.net',
    'casalemedia.com', 'smartadserver.com', 'scorecardresearch.com', 'quantserve.com',
    'moatads.com', 'adform.net', 'yieldmo.com', 'teads.tv', 'media.net', 'zedo.com',
    'popads.net', 'popcash.net', 'propellerads.com', 'propellerclick.com',
    'adsterra.com', 'adsterratools.com', 'highperformanceformat.com', 'profitablecpmrate.com',
    'exoclick.com', 'exosrv.com', 'juicyads.com', 'trafficjunky.net', 'trafficjunky.com',
    'trafficstars.com', 'tsyndicate.com', 'hilltopads.net', 'adcash.com', 'clickadu.com',
    'onclickads.net', 'onclkds.com', 'popunder.net', 'popmyads.com', 'mgid.com',
    'revcontent.com', 'yllix.com', 'a-ads.com', 'coinzilla.com', 'bidvertiser.com',
    'admicro.vn', 'adtima.vn', 'eclick.vn', 'adnet.vn', 'ambient.vn', 'vcmedia.vn/ads',
    'adx.vn', 'yomedia.vn', 'adsota.com', 'adpia.vn', 'admatic.com.tr', 'blueseed.tv',
    'ads.yahoo.com', 'advertising.com', 'adtech.de', 'serving-sys.com', 'sharethrough.com',
    'spotxchange.com', 'springserve.com', 'undertone.com', 'zergnet.com', 'adskeeper.com',
    'realsrv.com', 'magsrv.com', 'adspyglass.com', 'dtscout.com', 'vidoomy.com',
    'pushnami.com', 'onesignal.com/sdks', 'push.express', 'notix.io', 'richpush.co',
    'facebook.com/tr', 'connect.facebook.net/en_US/fbevents', 'hotjar.com', 'clarity.ms',
  ];

  static final RegExp hostRegex = RegExp(
    r'^https?://([a-z0-9-]+\.)*(' +
        hosts.map(RegExp.escape).join('|') +
        r')([/:?#]|$)',
    caseSensitive: false,
  );

  static const String cosmeticCss =
      '.adsbygoogle,ins.adsbygoogle,[id^="google_ads_"],[id^="div-gpt-ad"],'
      'iframe[src*="doubleclick"],iframe[src*="googlesyndication"],iframe[id^="google_ads"],'
      '.ad-banner,.ads-banner,.banner-ads,.adsbox,.ad-container,.ads-container,'
      '.advertisement,.advertising,[class*="ad-slot"],[id*="ad-slot"],'
      '[class^="popup-ad"],[id^="popup-ad"],.catfish,.catfish-ads,#catfish,'
      '.balloon-ads,.float-ads,.floating-ads,.sticky-ads,#sticky-ads,'
      'a[href*="//ad."][target="_blank"] > img,div[data-ad],div[data-ad-slot]';

  static Future<Box> _open() => Hive.isBoxOpen(_box)
      ? Future.value(Hive.box(_box))
      : YomiHive.open(_box);

  static bool enabled = true;
  static Set<String> allowed = {};

  /// Notices of sites that look for an ad blocker and cover the film when they
  /// find one. Hidden, not removed (the `:not()` keeps `clean()` away): the
  /// page's own code still owns the element and breaks when it is gone.
  static const Map<String, List<String>> builtInSite = {
    'fiml4k.fun': ['.unit-guard:not(video)'],
  };
  static List<String> userRules = [];

  // ───────── Tampermonkey AdBlock (gist DerFichtl/af462414…) ─────────
  /// The "mf-adblock" Tampermonkey script: per-site config of elements to
  /// hide (`remove`), to click away (`click`, cookie banners), a fake mouse
  /// move (`interaction`), delay (`timeout`), repeat (`interval`) and a
  /// page `background` for full-page ad skins. It only hides elements, so
  /// anti-adblock detectors don't trigger.
  static bool tampermonkey = true;
  static Map<String, dynamic> tmSites = Map.of(tmDefaultSites);

  /// Starter configs for sites YomiHub has extensions for.
  static const Map<String, dynamic> tmDefaultSites = {
    '*': {
      'remove': [
        '#preload-ads', '.preload-ads', '#ads-preload', '.ads-preload',
        '.banner-catfish', '#banner-catfish', '.catfish-bottom', '#catfish-bottom',
        '.float-left-ads', '.float-right-ads', '.ads-left', '.ads-right',
        'div[id^="adm-"]', 'div[class^="adm-"]', 'a[href*="bet"][target="_blank"] img',
      ],
      'click': ['#close-catfish', '.close-catfish', '.btn-close-ads', '#btn-close-ads'],
      'interval': 4000,
    },
    'animevietsub.nl': {
      'remove': ['#ads_location', '.ads_location', '#Ads', '.Ads', '#ads-player', '.ad-floater'],
      'click': ['#close-ads', '.close-ads', '#skip-ads', '.skip-ads'],
      'interval': 3000,
    },
    'rophimhd.com': {'remove': ['.ads', '#ads', '.banner-ads'], 'interval': 4000},
    'hotphim.org': {'remove': ['.ads', '#ads', '.ads-banner'], 'interval': 4000},
    'anime47.best': {'remove': ['.ads', '#ads'], 'interval': 4000},
    'animevn.net': {'remove': ['.ads', '#ads', '.banner'], 'interval': 4000},
    'ln.hako.vn': {'remove': ['.ads', '#ads'], 'interval': 5000},
    'docln.sbs': {'remove': ['.ads', '#ads'], 'interval': 5000},
  };

  /// User scripts (Tampermonkey style): {name, match: [patterns], code, enabled}.
  static List<Map<String, dynamic>> userScripts = [];

  /// Filter-list subscriptions (uBlock Origin / Adblock Plus syntax). Only
  /// whole-domain network rules (`||host^`) and hosts-file lines are used,
  /// so tens of thousands of domains stay a cheap Set lookup.
  static const lists = <String, String>{
    'EasyList': 'https://easylist.to/easylist/easylist.txt',
    'EasyPrivacy': 'https://easylist.to/easylist/easyprivacy.txt',
    'ABPVN (Việt Nam)': 'https://abpvn.com/filter/abpvn-IPl6HE.txt',
    'uBlock – Badware risks': 'https://raw.githubusercontent.com/uBlockOrigin/uAssets/master/filters/badware.txt',
    'uBlock – Quick fixes': 'https://raw.githubusercontent.com/uBlockOrigin/uAssets/master/filters/quick-fixes.txt',
    // 0.1.7: uBlock's own list + AdGuard (AdguardTeam/FiltersRegistry)
    'uBlock filters': 'https://raw.githubusercontent.com/uBlockOrigin/uAssets/master/filters/filters.txt',
    'AdGuard Base': 'https://filters.adtidy.org/extension/ublock/filters/2.txt',
    'AdGuard Mobile Ads': 'https://filters.adtidy.org/extension/ublock/filters/11.txt',
    'AdGuard Tracking Protection': 'https://filters.adtidy.org/extension/ublock/filters/3.txt',
    "Peter Lowe's list": 'https://pgl.yoyo.org/adservers/serverlist.php?hostformat=hosts&showintro=0&mimetype=plaintext',
    // 0.1.8: AdGuard's DNS filter (host rules) and Annoyances (pop-ups,
    // cookie walls, "please disable AdBlock" banners), as in AdGuard apps
    'AdGuard DNS filter': 'https://adguardteam.github.io/AdGuardSDNSFilter/Filters/filter.txt',
    'AdGuard Annoyances': 'https://filters.adtidy.org/extension/ublock/filters/14.txt',
  };
  static Set<String> listHosts = {};
  static Set<String> listAllow = {};
  static Map<String, List<YomiAllowRule>> listAllowRules = {};

  /// 0.1.8: element hiding from the lists (AdGuard / EasyList / ABPVN
  /// `##selector` rules): generic ones and per-site ones.
  static List<String> listGeneric = [];
  static Map<String, List<String>> listSite = {};
  static int listUpdated = 0;

  static final _netRule = RegExp(r'^\|\|([a-z0-9.-]+\.[a-z]{2,})\^(?:\$(.*))?$');
  static final _hostsLine = RegExp(r'^(?:0\.0\.0\.0|127\.0\.0\.1)\s+([a-z0-9.-]+\.[a-z]{2,})\s*$');

  static const Map<String, String> _typeAliases = {
    'script': 'script',
    'xmlhttprequest': 'xmlhttprequest',
    'xhr': 'xmlhttprequest',
    'media': 'media',
    'subdocument': 'subdocument',
    'frame': 'subdocument',
    'document': 'document',
    'doc': 'document',
    'image': 'image',
    'img': 'image',
    'stylesheet': 'stylesheet',
    'css': 'stylesheet',
    'font': 'font',
    'object': 'object',
    'websocket': 'websocket',
    'ws': 'websocket',
    'other': 'other',
    'popup': 'popup',
    'ping': 'ping',
    'beacon': 'beacon',
  };

  static const Set<String> _unsupportedAllowOpts = {
    'badfilter',
    'elemhide',
    'generichide',
    'specifichide',
    'ehide',
    'ghide',
    'shide',
    'inline-script',
    'inline-font',
    'csp',
    'redirect',
    'redirect-rule',
    'removeparam',
    'header',
    'replace',
    'urltransform',
    'important',
    'match-case',
    'all',
  };

  static const Set<String> _twoPartTlds = {
    'com.vn', 'net.vn', 'org.vn', 'edu.vn', 'gov.vn', 'info.vn', 'ac.vn',
    'co.uk', 'org.uk', 'gov.uk', 'ac.uk', 'co.jp', 'ne.jp', 'or.jp',
    'co.kr', 'com.au', 'net.au', 'org.au', 'com.br', 'com.tw', 'com.sg',
    'com.hk', 'co.id', 'co.th', 'com.my', 'com.ph', 'co.in', 'com.cn',
  };

  static const Set<String> _videoExts = {
    '.m3u8', '.m3u', '.mpd', '.mp4', '.m4s', '.m4v',
    '.ts', '.webm', '.mkv', '.mov', '.flv', '.avi',
  };

  static final _adMediaPath = RegExp(
    r'(?:^|/)(?:ads?|adserver|advert|advertising|adsystem|pagead|gampad|vast|vpaid|pre-?roll|mid-?roll|post-?roll|quangcao|qc|promo|track(?:ing|er)?|telemetry|pixel)(?:[/_\-.?]|$)',
    caseSensitive: false,
  );

  /// Downloads the subscribed lists. Returns the number of blocked domains.
  /// 0.1.7: lists download in parallel and are parsed off the UI isolate
  /// (≈10 lists, a few hundred thousand lines – parsing on the UI thread
  /// froze the browser for seconds).
  static Future<int> updateLists() async {
    final bodies = await Future.wait([
      for (final url in lists.values)
        http
            .get(Uri.parse(url))
            .timeout(const Duration(seconds: 40))
            .then((r) => r.statusCode == 200 ? utf8.decode(r.bodyBytes, allowMalformed: true) : '')
            .catchError((_) => ''),
    ]);
    final parsed = await Isolate.run(() {
      final p = parseLists(bodies);
      final encoded = encodeListsForStorage(p.$3, p.$5);
      return (p.$1, p.$2, p.$3, p.$4, p.$5, encoded.$1, encoded.$2);
    });
    final out = parsed.$1;
    if (out.isEmpty) return listHosts.length;
    listHosts = out;
    listGeneric = parsed.$2;
    listSite = parsed.$3;
    listAllow = parsed.$4;
    listAllowRules = parsed.$5;
    listUpdated = DateTime.now().millisecondsSinceEpoch;
    try {
      final b = await _open();
      await b.put('adblock_list_hosts', out.toList());
      await b.put('adblock_list_generic', listGeneric);
      await b.put('adblock_list_site', parsed.$6);
      await b.put('adblock_list_allow', listAllow.toList());
      await b.put('adblock_list_allow_rules', parsed.$7);
      await b.put('adblock_list_updated', listUpdated);
      // Every refresh left the old lists behind in the file.
      await b.compact();
    } catch (_) {}
    return out.length;
  }

  /// Encodes per-site cosmetic rules and conditional allow rules for Hive
  /// storage. Pure helper so `updateLists()` can run it inside the worker
  /// isolate instead of blocking the UI isolate with large `jsonEncode` calls.
  static (String, String) encodeListsForStorage(
    Map<String, List<String>> site,
    Map<String, List<YomiAllowRule>> allowRules,
  ) => (
    jsonEncode(site),
    jsonEncode({
      for (final e in allowRules.entries)
        e.key: [for (final r in e.value) r.toJson()],
    }),
  );

  /// Decodes Hive-persisted AdBlock sets and JSON payloads. Pure helper so
  /// `load()` can run large payloads inside `Isolate.run` off the UI thread.
  static ({
    Set<String> listHosts,
    Set<String> listAllow,
    Map<String, List<String>> listSite,
    Map<String, List<YomiAllowRule>> listAllowRules,
    Map<String, dynamic>? tmSites,
    List<Map<String, dynamic>>? userScripts,
  }) decodePersistedPayload({
    required List<String> rawHosts,
    required List<String> rawAllow,
    required String? rawSiteJson,
    required String? rawAllowRulesJson,
    required String? rawTmSitesJson,
    required String? rawUserScriptsJson,
  }) {
    final decodedHosts = Set<String>.from(rawHosts);
    final decodedAllow = Set<String>.from(rawAllow);
    final decodedSite = <String, List<String>>{};
    if (rawSiteJson != null && rawSiteJson.isNotEmpty) {
      try {
        for (final e in (jsonDecode(rawSiteJson) as Map).entries) {
          decodedSite['${e.key}'] = (e.value as List).cast<String>();
        }
      } catch (_) {}
    }
    final decodedAllowRules = <String, List<YomiAllowRule>>{};
    if (rawAllowRulesJson != null && rawAllowRulesJson.isNotEmpty) {
      try {
        for (final e in (jsonDecode(rawAllowRulesJson) as Map).entries) {
          decodedAllowRules['${e.key}'] = [
            for (final item in (e.value as List))
              YomiAllowRule.fromJson(Map<String, dynamic>.from(item as Map)),
          ];
        }
      } catch (_) {}
    }
    Map<String, dynamic>? decodedTmSites;
    if (rawTmSitesJson != null && rawTmSitesJson.isNotEmpty) {
      try {
        decodedTmSites = Map<String, dynamic>.from(
          jsonDecode(rawTmSitesJson) as Map,
        );
      } catch (_) {}
    }
    List<Map<String, dynamic>>? decodedUserScripts;
    if (rawUserScriptsJson != null && rawUserScriptsJson.isNotEmpty) {
      try {
        decodedUserScripts = (jsonDecode(rawUserScriptsJson) as List)
            .map((e) => Map<String, dynamic>.from(e as Map))
            .toList();
      } catch (_) {}
    }
    return (
      listHosts: decodedHosts,
      listAllow: decodedAllow,
      listSite: decodedSite,
      listAllowRules: decodedAllowRules,
      tmSites: decodedTmSites,
      userScripts: decodedUserScripts,
    );
  }

  static final _simpleSel = RegExp(r'^[#.]?[a-z0-9_\-]+(?:\[[a-z\-]+(?:[*^$]?="[^"]*")?\])?(?:[#.][a-z0-9_\-]+)*$', caseSensitive: false);

  /// Parses filter lists: blocked hosts, generic and per-site element hiding,
  /// and `@@||host^` exception rules (plain and option/domain-scoped).
  static (
    Set<String>,
    List<String>,
    Map<String, List<String>>,
    Set<String>,
    Map<String, List<YomiAllowRule>>,
  ) parseLists(List<String> bodies) {
    final out = <String>{};
    final generic = <String>{};
    final site = <String, Set<String>>{};
    final allow = <String>{};
    final allowRules = <String, List<YomiAllowRule>>{};
    for (final body in bodies) {
      for (var raw in const LineSplitter().convert(body)) {
        raw = raw.trim();
        if (raw.isEmpty || raw.startsWith('!') || raw.startsWith('[')) continue;
        final hide = raw.indexOf('##');
        if (hide >= 0 && !raw.contains('#@#') && !raw.contains('#?#') && !raw.contains('#\$#') && !raw.contains('#%#')) {
          final sel = raw.substring(hide + 2).trim();
          // only plain CSS selectors (no :has-text, :-abp-, :style… extensions)
          if (sel.isEmpty || sel.length > 160 || sel.contains(':-abp') || sel.contains(':has-text') ||
              sel.contains(':matches') || sel.contains(':xpath') || sel.contains(':style') ||
              sel.contains(':upward') || sel.contains(':remove') || sel.contains('+js(')) {
            continue;
          }
          final doms = raw.substring(0, hide).trim();
          if (doms.isEmpty) {
            if (_simpleSel.hasMatch(sel)) generic.add(sel);
          } else {
            for (final d in doms.split(',')) {
              final dd = d.trim().toLowerCase();
              // `site.*##.ad`: the site under any ending
              final entity = dd.endsWith('.*') && dd.indexOf('*') == dd.length - 1;
              if (dd.isEmpty || dd.startsWith('~') || (dd.contains('*') && !entity)) continue;
              site.putIfAbsent(dd, () => <String>{}).add(sel);
            }
          }
          continue;
        }
        final line = raw.toLowerCase();
        if (line.startsWith('#')) continue;
        if (line.startsWith('@@')) {
          if (line.startsWith('@@||')) _addAllowRule(line, allow, allowRules);
          continue;
        }
        final picture = pictureRule(raw);
        if (picture != null) {
          for (final d in picture.$2) {
            site.putIfAbsent(d, () => <String>{}).add(picture.$1);
          }
          continue;
        }
        final m = _netRule.firstMatch(line);
        if (m != null) {
          final opts = m.group(2) ?? '';
          // skip rules restricted to some sites or to non-blocking types
          if (opts.contains('domain=') || opts.contains('redirect') || opts.contains('removeparam') ||
              opts.contains('csp') || opts.contains('~third-party') || opts.contains('important,')) {
            continue;
          }
          out.add(m.group(1)!);
          continue;
        }
        final h = _hostsLine.firstMatch(line);
        if (h != null) out.add(h.group(1)!);
      }
    }
    // keep the generic stylesheet small: it goes into every page
    final g = generic.toList()..sort((a, b) => a.length.compareTo(b.length));
    return (
      out,
      g.take(4000).toList(),
      {for (final e in site.entries) e.key: e.value.take(200).toList()},
      allow,
      allowRules,
    );
  }

  /// `||cdn.example/*banner$image,domain=site.a|site.b` as a selector for the
  /// pictures and frames on those sites. The network layer only knows whole
  /// hosts, and adverts often come from a host that also serves real pictures.
  static (String, List<String>)? pictureRule(String raw) {
    if (!raw.startsWith('||')) return null;
    final cut = raw.lastIndexOf(r'$');
    if (cut < 0) return null;
    final domains = <String>[];
    var picture = false, typed = false;
    for (final o in raw.substring(cut + 1).toLowerCase().split(',')) {
      if (o.startsWith('domain=')) {
        for (final d in o.substring(7).split('|')) {
          if (RegExp(r'^[a-z0-9.-]+\.[a-z]{2,}$').hasMatch(d)) domains.add(d.replaceFirst(RegExp(r'^www\.'), ''));
        }
      } else if (o == 'image' || o == 'subdocument') {
        picture = typed = true;
      } else if (const {'script', 'media', 'stylesheet', 'font', 'xmlhttprequest', 'websocket', 'popup'}.contains(o)) {
        typed = true;
      } else if (!const {'third-party', '3p', '~third-party', '1p'}.contains(o)) {
        return null;
      }
    }
    if (domains.isEmpty || (typed && !picture)) return null;
    final parts = raw.substring(2, cut).split(RegExp(r'[*^]')).where((x) => x.isNotEmpty).toList();
    if (parts.isEmpty || !parts.first.contains('.') || parts.any((x) => x.contains(RegExp(r'''["'\\\]|]''')))) return null;
    final src = [for (final x in parts) '[src*="$x"]'].join();
    return ('img$src,iframe$src', domains);
  }

  static void _addAllowRule(
    String line,
    Set<String> allow,
    Map<String, List<YomiAllowRule>> allowRules,
  ) {
    final parsed = _parseAllowLine(line);
    if (parsed == null) return;
    final host = parsed.$1;
    final rule = parsed.$2;
    if (rule == null) {
      allow.add(host);
    } else {
      allowRules.putIfAbsent(host, () => <YomiAllowRule>[]).add(rule);
    }
  }

  static (String, YomiAllowRule?)? _parseAllowLine(String line) {
    final caret = line.indexOf('^', 4);
    if (caret < 0) return null;
    if (caret + 1 < line.length && line.codeUnitAt(caret + 1) != 0x24) {
      return null; // path/wildcard after ^ (e.g. @@||host^*/ad.js)
    }
    final host = line.substring(4, caret);
    if (!_isValidRuleHost(host)) return null;
    if (caret + 1 == line.length) return (host, null);
    final opts = line.substring(caret + 2);
    if (opts.isEmpty) return (host, null);
    final rule = _parseAllowOptions(opts);
    if (rule == null) return null;
    if (rule.posDomains.isEmpty &&
        rule.negDomains.isEmpty &&
        rule.allowTypes.isEmpty &&
        rule.denyTypes.isEmpty &&
        rule.thirdParty == 0) {
      return (host, null);
    }
    return (host, rule);
  }

  static bool _isValidRuleHost(String host) {
    final len = host.length;
    if (len < 4) return false; // shortest: a.bc
    final first = host.codeUnitAt(0);
    final last = host.codeUnitAt(len - 1);
    if (first == 0x2E || first == 0x2D || last == 0x2E || last == 0x2D) {
      return false;
    }
    var lastDot = -1;
    var prevDot = false;
    for (var i = 0; i < len; i++) {
      final c = host.codeUnitAt(i);
      if (c == 0x2E) {
        if (prevDot) return false;
        prevDot = true;
        lastDot = i;
      } else if ((c >= 0x61 && c <= 0x7A) ||
          (c >= 0x30 && c <= 0x39) ||
          c == 0x2D) {
        prevDot = false;
      } else {
        return false;
      }
    }
    if (lastDot <= 0 || len - lastDot - 1 < 2) return false;
    for (var i = lastDot + 1; i < len; i++) {
      final c = host.codeUnitAt(i);
      if (c < 0x61 || c > 0x7A) return false;
    }
    return true;
  }

  static YomiAllowRule? _parseAllowOptions(String opts) {
    Set<String>? posDomains;
    Set<String>? negDomains;
    Set<String>? allowTypes;
    Set<String>? denyTypes;
    var thirdParty = 0;
    for (final part in opts.split(',')) {
      final tok = part.trim();
      if (tok.isEmpty) continue;
      if (tok.startsWith('domain=') || tok.startsWith('from=')) {
        final eq = tok.indexOf('=');
        final list = tok.substring(eq + 1);
        var sawPositive = false;
        var addedPositive = false;
        for (final rawDom in list.split('|')) {
          var d = rawDom.trim();
          if (d.isEmpty) continue;
          final neg = d.startsWith('~');
          if (neg) d = d.substring(1).trim();
          if (d.startsWith('www.')) d = d.substring(4);
          if (d.isEmpty) continue;
          if (d.contains('*') || d.contains('/')) {
            if (neg) return null; // never drop a negated domain
            sawPositive = true;
            continue;
          }
          if (neg) {
            (negDomains ??= <String>{}).add(d);
          } else {
            sawPositive = true;
            addedPositive = true;
            (posDomains ??= <String>{}).add(d);
          }
        }
        if (sawPositive && !addedPositive) return null;
        continue;
      }
      if (tok.contains('=')) return null;
      if (_unsupportedAllowOpts.contains(tok)) return null;
      final neg = tok.startsWith('~');
      final name = neg ? tok.substring(1) : tok;
      if (name == 'third-party' || name == '3p') {
        final wanted = neg ? -1 : 1;
        if (thirdParty != 0 && thirdParty != wanted) return null;
        thirdParty = wanted;
        continue;
      }
      if (name == 'first-party' || name == '1p') {
        final wanted = neg ? 1 : -1;
        if (thirdParty != 0 && thirdParty != wanted) return null;
        thirdParty = wanted;
        continue;
      }
      final mapped = _typeAliases[name];
      if (mapped == null) return null;
      if (neg) {
        (denyTypes ??= <String>{}).add(mapped);
      } else {
        (allowTypes ??= <String>{}).add(mapped);
      }
    }
    return YomiAllowRule(
      posDomains: posDomains ?? const {},
      negDomains: negDomains ?? const {},
      allowTypes: allowTypes ?? const {},
      denyTypes: denyTypes ?? const {},
      thirdParty: thirdParty,
    );
  }

  static Future<void>? _loading;

  /// 0.7.6: the lists were read only when the built-in browser was opened, so
  /// the web player ran with the short built-in list and showed the adverts
  /// every subscribed list knows. Reads them once and keeps them fresh.
  static Future<void> ensureLoaded() => _loading ??= load().then((_) => autoUpdate());

  /// Refreshes the lists in the background once a week.
  static void autoUpdate() {
    final age = DateTime.now().millisecondsSinceEpoch - listUpdated;
    if (enabled && (listHosts.isEmpty || age > const Duration(days: 7).inMilliseconds)) {
      updateLists();
    }
  }

  static bool _inLists(String host) {
    if (listHosts.isEmpty || host.isEmpty) return false;
    var h = host;
    while (true) {
      if (listHosts.contains(h)) return true;
      final i = h.indexOf('.');
      if (i < 0 || h.indexOf('.', i + 1) < 0) return false;
      h = h.substring(i + 1);
    }
  }

  static Future<void> load() async {
    try {
      final b = await _open();
      // First, before the lists are decoded elsewhere: a page opened meanwhile
      // must already follow the on/off choices.
      enabled = b.get('adblock', defaultValue: true) as bool;
      allowed = Set<String>.from((b.get('adblock_allow', defaultValue: <String>[]) as List).cast<String>());
      userRules = (b.get('adblock_rules', defaultValue: <String>[]) as List).cast<String>();
      tampermonkey = b.get('adblock_tm', defaultValue: true) as bool;
      final rawHosts = List<String>.from(
        (b.get('adblock_list_hosts', defaultValue: <String>[]) as List)
            .cast<String>(),
      );
      final rawUpdated = (b.get('adblock_list_updated', defaultValue: 0) as int);
      final rawGeneric = (b.get('adblock_list_generic', defaultValue: <String>[]) as List).cast<String>();
      final ls = b.get('adblock_list_site') as String?;
      final rawAllow = List<String>.from(
        (b.get('adblock_list_allow', defaultValue: <String>[]) as List)
            .cast<String>(),
      );
      final lar = b.get('adblock_list_allow_rules') as String?;
      final tm = b.get('adblock_tm_sites') as String?;
      final us = b.get('userscripts') as String?;
      final payloadLen = (ls?.length ?? 0) +
          (lar?.length ?? 0) +
          (tm?.length ?? 0) +
          (us?.length ?? 0);
      ({
        Set<String> listHosts,
        Set<String> listAllow,
        Map<String, List<String>> listSite,
        Map<String, List<YomiAllowRule>> listAllowRules,
        Map<String, dynamic>? tmSites,
        List<Map<String, dynamic>>? userScripts,
      }) decoded;
      if (payloadLen >= 4096 || rawHosts.length >= 1000) {
        try {
          decoded = await Isolate.run(
            () => decodePersistedPayload(
              rawHosts: rawHosts,
              rawAllow: rawAllow,
              rawSiteJson: ls,
              rawAllowRulesJson: lar,
              rawTmSitesJson: tm,
              rawUserScriptsJson: us,
            ),
          );
        } catch (_) {
          decoded = decodePersistedPayload(
            rawHosts: rawHosts,
            rawAllow: rawAllow,
            rawSiteJson: ls,
            rawAllowRulesJson: lar,
            rawTmSitesJson: tm,
            rawUserScriptsJson: us,
          );
        }
      } else {
        decoded = decodePersistedPayload(
          rawHosts: rawHosts,
          rawAllow: rawAllow,
          rawSiteJson: ls,
          rawAllowRulesJson: lar,
          rawTmSitesJson: tm,
          rawUserScriptsJson: us,
        );
      }
      listHosts = decoded.listHosts;
      listGeneric = rawGeneric;
      listUpdated = rawUpdated;
      if (ls != null && ls.isNotEmpty) {
        listSite = decoded.listSite;
      }
      listAllow = decoded.listAllow;
      listAllowRules = decoded.listAllowRules;
      // lists saved by 0.1.7 have no element-hiding part yet: refresh once
      if (listHosts.isNotEmpty && listGeneric.isEmpty) listUpdated = 0;
      if (decoded.tmSites != null) {
        tmSites = decoded.tmSites!;
      }
      if (decoded.userScripts != null) {
        userScripts = decoded.userScripts!;
      }
    } catch (_) {}
  }

  static Future<void> save() async {
    try {
      final b = await _open();
      await b.put('adblock', enabled);
      await b.put('adblock_allow', allowed.toList());
      await b.put('adblock_rules', userRules);
      await b.put('adblock_tm', tampermonkey);
      await b.put('adblock_tm_sites', jsonEncode(tmSites));
      await b.put('userscripts', jsonEncode(userScripts));
    } catch (_) {}
  }

  /// Config of the Tampermonkey AdBlock script for [host] (site entry merged
  /// over the `*` entry), or null when nothing applies.
  static Map<String, dynamic>? tmConfigFor(String host) {
    if (!tampermonkey) return null;
    Map<String, dynamic>? site;
    for (final e in tmSites.entries) {
      if (e.key == '*') continue;
      final k = e.key.toLowerCase().replaceFirst(RegExp(r'^www\.'), '');
      final name = siteName(k);
      if (host == k || host.endsWith('.$k') || (name.length >= 5 && name == siteName(host) && site == null)) {
        site = Map<String, dynamic>.from(e.value as Map);
      }
    }
    final all = tmSites['*'] is Map ? Map<String, dynamic>.from(tmSites['*'] as Map) : null;
    if (site == null && all == null) return null;
    final out = <String, dynamic>{...?all};
    site?.forEach((k, v) {
      if (v is List && out[k] is List) {
        out[k] = [...(out[k] as List), ...v];
      } else {
        out[k] = v;
      }
    });
    return out;
  }

  /// The Tampermonkey AdBlock userscript, configured for [host].
  static String tampermonkeyScript(String host) {
    final cfg = tmConfigFor(host);
    if (cfg == null) return '';
    return '''
(function() {
  'use strict';
  if (window.__yhTm) return; window.__yhTm = true;
  var site = ${jsonEncode(cfg)};
  function cleanup() {
    try {
      if (site.interaction && document.body) document.body.dispatchEvent(new MouseEvent('mousemove'));
      (site.remove || []).forEach(function(selector) {
        try {
          document.querySelectorAll(selector).forEach(function(elem) {
            elem.style.visibility = 'hidden';
            elem.style.width = '1px';
            elem.style.height = '1px';
            elem.style.overflow = 'hidden';
            elem.style.opacity = 0;
          });
        } catch (e) {}
      });
      if (site.background && document.body) {
        document.body.style.background = site.background;
        document.body.style.overflow = 'scroll';
        document.body.style.position = 'static';
      }
      (site.click || []).forEach(function(selector) {
        try { var el = document.querySelector(selector); if (el !== null) el.click(); } catch (e) {}
      });
    } catch (e) {}
  }
  window.setTimeout(cleanup, site.timeout || 0);
  if (site.interval) window.setInterval(cleanup, site.interval);
})();
''';
  }

  /// `@match`-style test: `*://*.example.com/*`, `https://site/*`, `*`.
  static bool _matches(String pattern, String url) {
    pattern = pattern.trim();
    if (pattern.isEmpty || pattern == '*' || pattern == '<all_urls>') return true;
    final re = RegExp(
      '^${RegExp.escape(pattern).replaceAll(r'\*', '.*')}\$',
      caseSensitive: false,
    );
    return re.hasMatch(url);
  }

  /// Enabled user scripts whose @match patterns cover [url].
  static String userScriptsFor(String url) {
    final b = StringBuffer();
    for (final sc in userScripts) {
      if (sc['enabled'] == false) continue;
      final match = (sc['match'] as List?)?.cast<String>() ?? const ['*'];
      if (match.any((m) => _matches(m, url))) {
        b.writeln('try {\n${sc['code']}\n} catch (e) { console.log("userscript ${sc['name']}: " + e); }');
      }
    }
    return b.toString();
  }

  /// Reads a Tampermonkey metadata block (`// @name`, `// @match`).
  static Map<String, dynamic> parseUserScript(String code) {
    String name = 'Userscript';
    final match = <String>[];
    for (final m in RegExp(r'^//\s*@(\w+)\s+(.+)$', multiLine: true).allMatches(code)) {
      final k = m.group(1)!, v = m.group(2)!.trim();
      if (k == 'name') name = v;
      if (k == 'match' || k == 'include') match.add(v);
    }
    return {'name': name, 'match': match.isEmpty ? ['*'] : match, 'code': code, 'enabled': true};
  }

  static String hostOf(String url) {
    try {
      return Uri.parse(url).host.toLowerCase().replaceFirst(RegExp(r'^www\.'), '');
    } catch (_) {
      return '';
    }
  }

  static bool activeFor(String pageUrl) =>
      enabled && !allowed.contains(hostOf(pageUrl));

  static Iterable<String> get _userHosts => userRules
      .map((r) => r.trim())
      .where((r) => r.startsWith('||'))
      .map((r) => r.substring(2).replaceAll(RegExp(r'[\^/*].*$'), ''))
      .where((h) => h.isNotEmpty);

  static String _stripWww(String h) => h.startsWith('www.') ? h.substring(4) : h;

  static bool _hostMatches(String host, String domain) =>
      host == domain || host.endsWith('.$domain');

  static String _baseDomain(String host) {
    final last = host.lastIndexOf('.');
    if (last <= 0) return host;
    final prev = host.lastIndexOf('.', last - 1);
    if (prev < 0) return host;
    final tail2 = host.substring(prev + 1);
    if (_twoPartTlds.contains(tail2)) {
      final prev3 = host.lastIndexOf('.', prev - 1);
      return prev3 < 0 ? host : host.substring(prev3 + 1);
    }
    return tail2;
  }

  /// "www.site.zone" and "site.co.uk" -> "site": film sites keep their name and
  /// change the ending every few months.
  static String siteName(String host) {
    final base = _baseDomain(host.toLowerCase());
    final dot = base.indexOf('.');
    return dot <= 0 ? '' : base.substring(0, dot);
  }

  static bool _sameSite(String a, String b) =>
      a == b || _baseDomain(a) == _baseDomain(b);

  static String? _normalizeType(String? resourceType, bool isMedia) {
    if (resourceType != null && resourceType.isNotEmpty) {
      final t = resourceType.trim().toLowerCase();
      if (t == 'main_frame') return 'document';
      if (t == 'sub_frame') return 'subdocument';
      if (t == 'video' || t == 'audio') return 'media';
      return _typeAliases[t] ?? t;
    }
    return isMedia ? 'media' : null;
  }

  static bool _matchesAllowRule(
    YomiAllowRule rule,
    String rawReqHost,
    String pageHost,
    String? effectiveType,
  ) {
    if (rule.posDomains.isNotEmpty || rule.negDomains.isNotEmpty) {
      if (pageHost.isEmpty) return false;
      for (final d in rule.negDomains) {
        if (_hostMatches(pageHost, d)) return false;
      }
      if (rule.posDomains.isNotEmpty) {
        var ok = false;
        for (final d in rule.posDomains) {
          if (_hostMatches(pageHost, d)) {
            ok = true;
            break;
          }
        }
        if (!ok) return false;
      }
    }
    if (rule.thirdParty != 0) {
      if (pageHost.isEmpty) return false;
      final same = _sameSite(rawReqHost, pageHost);
      if (rule.thirdParty == 1 && same) return false;
      if (rule.thirdParty == -1 && !same) return false;
    }
    if (effectiveType != null) {
      if (rule.denyTypes.contains(effectiveType)) return false;
      if (rule.allowTypes.isNotEmpty && !rule.allowTypes.contains(effectiveType)) {
        return false;
      }
    } else if (rule.allowTypes.isNotEmpty) {
      // Without a known resource type, never let $document- or $popup-only
      // rules unblock arbitrary sub-resource requests.
      var hasSubResource = false;
      for (final t in rule.allowTypes) {
        if (t != 'document' && t != 'popup') {
          hasSubResource = true;
          break;
        }
      }
      if (!hasSubResource) return false;
    }
    return true;
  }

  static bool _isAllowed(String rawHost, String pageHost, String? effectiveType) {
    if (listAllow.isNotEmpty || listAllowRules.isNotEmpty) {
      var h = rawHost;
      while (true) {
        if (listAllow.contains(h)) return true;
        final rules = listAllowRules[h];
        if (rules != null) {
          for (final r in rules) {
            if (_matchesAllowRule(r, rawHost, pageHost, effectiveType)) {
              return true;
            }
          }
        }
        final i = h.indexOf('.');
        if (i < 0 || h.indexOf('.', i + 1) < 0) break;
        h = h.substring(i + 1);
      }
    }
    if (userRules.isNotEmpty) {
      for (final raw in userRules) {
        final line = raw.trim().toLowerCase();
        if (!line.startsWith('@@||')) continue;
        final parsed = _parseAllowLine(line);
        if (parsed == null) continue;
        if (!_hostMatches(rawHost, parsed.$1)) continue;
        final rule = parsed.$2;
        if (rule == null ||
            _matchesAllowRule(rule, rawHost, pageHost, effectiveType)) {
          return true;
        }
      }
    }
    return false;
  }

  /// True when [url] looks like a player video stream/segment (and not an
  /// obvious ad or tracking endpoint).
  static bool isVideoStreamUrl(String url) {
    final uri = Uri.tryParse(url);
    if (uri == null || (uri.scheme != 'http' && uri.scheme != 'https')) {
      return false;
    }
    final path = uri.path;
    if (path.isEmpty || _adMediaPath.hasMatch(path)) return false;
    final dot = path.lastIndexOf('.');
    return dot >= 0 && _videoExts.contains(path.substring(dot).toLowerCase());
  }

  static bool _isProtectedMedia(Uri? uri, bool isMedia, String? effectiveType) {
    if (uri == null || (uri.scheme != 'http' && uri.scheme != 'https')) {
      return false;
    }
    final path = uri.path;
    if (path.isNotEmpty && _adMediaPath.hasMatch(path)) return false;
    if (isMedia || effectiveType == 'media') return true;
    final dot = path.lastIndexOf('.');
    return dot >= 0 && _videoExts.contains(path.substring(dot).toLowerCase());
  }

  /// Should a request / navigation to [url] be dropped?
  static bool isAd(
    String url, {
    String? pageUrl,
    String? resourceType,
    bool isMedia = false,
  }) {
    final uri = Uri.tryParse(url);
    final rawHost = uri?.host.toLowerCase() ?? '';
    final h = _stripWww(rawHost);
    final pageHost = pageUrl != null && pageUrl.isNotEmpty ? hostOf(pageUrl) : '';
    final effectiveType = _normalizeType(resourceType, isMedia);
    if (rawHost.isNotEmpty && _isAllowed(rawHost, pageHost, effectiveType)) {
      return false;
    }
    if (hostRegex.hasMatch(url)) return true;
    final protectedMedia = _isProtectedMedia(uri, isMedia, effectiveType);
    if (!protectedMedia && _inLists(h)) return true;
    for (final u in _userHosts) {
      if (_hostMatches(h, u)) return true;
    }
    return false;
  }

  /// 0.1.8: blocks sub-resources (scripts, images, XHR, iframes…) of the
  /// subscribed lists (AdGuard, EasyList, ABPVN…), not only navigations.
  static WebResourceResponse? intercept(
    String pageUrl,
    String url, {
    String? resourceType,
    bool isMedia = false,
  }) {
    if (!activeFor(pageUrl) ||
        !isAd(url, pageUrl: pageUrl, resourceType: resourceType, isMedia: isMedia)) {
      return null;
    }
    blockedCount++;
    return WebResourceResponse(
      data: Uint8List(0),
      statusCode: 204,
      reasonPhrase: 'No Content',
      contentType: 'text/plain',
    );
  }

  static int blockedCount = 0;

  /// Native content blockers for the WebView settings.
  static List<ContentBlocker> contentBlockers() {
    final extra = _userHosts.map(RegExp.escape).toList();
    return [
      ContentBlocker(
        trigger: ContentBlockerTrigger(urlFilter: hostRegex.pattern),
        action: ContentBlockerAction(type: ContentBlockerActionType.BLOCK),
      ),
      if (extra.isNotEmpty)
        ContentBlocker(
          trigger: ContentBlockerTrigger(
            urlFilter: r'^https?://([a-z0-9-]+\.)*(' + extra.join('|') + r')([/:?#]|$)',
          ),
          action: ContentBlockerAction(type: ContentBlockerActionType.BLOCK),
        ),
      ContentBlocker(
        trigger: ContentBlockerTrigger(urlFilter: '.*'),
        action: ContentBlockerAction(
          type: ContentBlockerActionType.CSS_DISPLAY_NONE,
          selector: cosmeticCss,
        ),
      ),
    ];
  }

  /// Cosmetic selectors from the user's `domain##selector` rules for [host].
  static List<String> selectorsFor(String host) {
    final out = <String>[];
    // 0.1.8: per-site rules of the subscribed lists
    var h = host;
    while (h.contains('.')) {
      out.addAll(builtInSite[h] ?? const []);
      final r = listSite[h];
      if (r != null) out.addAll(r);
      h = h.substring(h.indexOf('.') + 1);
    }
    final name = siteName(host);
    if (name.isNotEmpty) out.addAll(listSite['$name.*'] ?? const []);
    for (final r in userRules) {
      final i = r.indexOf('##');
      if (i < 0) continue;
      final domains = r.substring(0, i).split(',').map((e) => e.trim()).where((e) => e.isNotEmpty);
      final sel = r.substring(i + 2).trim();
      if (sel.isEmpty) continue;
      if (domains.isEmpty || domains.any((d) => host == d || host.endsWith('.$d'))) out.add(sel);
    }
    return out;
  }

  /// Answers [pageScript] running in an embedded page of another host: the
  /// lists have rules of their own for the hosts of embedded players.
  static void attach(InAppWebViewController c) {
    c.addJavaScriptHandler(
      handlerName: 'yhAdRules',
      callback: (a) => a.isEmpty || a.first is! String || !enabled
          ? const <String>[]
          : selectorsFor(hostOf('https://${a.first}')).take(300).toList(),
    );
  }

  static final String _popHostsJson = jsonEncode(hosts.take(60).toList());
  static List<String>? _cachedGenericRef;
  static int _cachedGenericLen = -1;
  static String? _cachedGenericFirst;
  static String? _cachedGenericLast;
  static String _cachedGenericCssJsonInner = '';

  /// Inner JSON-escaped body for `listGeneric` CSS rules, cached across
  /// `pageScript` calls so up to 4,000 selectors are not rebuilt and
  /// re-encoded on every navigation or WebView build.
  static String _genericCssJsonInner() {
    final g = listGeneric;
    final len = g.length;
    final first = len > 0 ? g.first : null;
    final last = len > 0 ? g.last : null;
    if (identical(g, _cachedGenericRef) &&
        len == _cachedGenericLen &&
        first == _cachedGenericFirst &&
        last == _cachedGenericLast) {
      return _cachedGenericCssJsonInner;
    }
    _cachedGenericRef = g;
    _cachedGenericLen = len;
    _cachedGenericFirst = first;
    _cachedGenericLast = last;
    if (len == 0) {
      return _cachedGenericCssJsonInner = '';
    }
    final encoded = jsonEncode([
      for (final x in g) '$x{display:none!important}',
    ].join('\n'));
    return _cachedGenericCssJsonInner = encoded.substring(1, encoded.length - 1);
  }

  /// What a source asks to hide on its watch page, sent in the address as
  /// `#yhhide=<selectors, one per line, encoded>`. Such rules come with the
  /// source, so a changed page needs no new app. They can only hide.
  static List<String> sourceRules(String page) {
    final m = RegExp(r'#(?:.*&)?yhhide=([^&]+)').firstMatch(page);
    if (m == null) return const [];
    String text;
    try {
      text = Uri.decodeComponent(m.group(1)!);
    } catch (_) {
      return const [];
    }
    return [
      for (final x in text.split('\n').map((e) => e.trim()))
        if (x.isNotEmpty && x.length < 200 && !x.contains(RegExp(r'[{}<>;@\\]|/\*')))
          // `:not()`: hidden, never removed, see [builtInSite]
          x.contains(':') ? x : '$x:not(video)',
    ].take(20).toList();
  }

  /// Script run in each page: removes ads that show up late (interval), like
  /// the Tampermonkey ad-block script, and kills pop-under helpers.
  static String pageScript(String host, {String page = ''}) {
    final siteSel = [...selectorsFor(host), ...sourceRules(page)];
    // one rule per selector: an invalid one must not cancel the others
    final genericInner = _genericCssJsonInner();
    final String css;
    if (siteSel.isEmpty) {
      css = '"$genericInner"';
    } else if (genericInner.isEmpty) {
      css = jsonEncode([
        for (final x in siteSel) '$x{display:none!important}',
      ].join('\n'));
    } else {
      final siteEncoded = jsonEncode([
        for (final x in siteSel) '$x{display:none!important}',
      ].join('\n'));
      css = '${siteEncoded.substring(0, siteEncoded.length - 1)}\\n$genericInner"';
    }
    final custom = siteSel.where((x) => !x.contains(':')).take(300).join(', ');
    final sel = jsonEncode(cosmeticCss + (custom.isNotEmpty ? ', $custom' : ''));
    final popHosts = _popHostsJson;
    return '''
(function(){
  if (window.__yhAdblock) return; window.__yhAdblock = true;
  var SEL = $sel;
  var POP = $popHosts;
  try {
    if (window === window.top) {
      var st = document.createElement('style');
      st.textContent = $css;
      (document.head || document.documentElement).appendChild(st);
    }
  } catch (e) {}
  var OWN = '';
  if (window !== window.top && location.hostname) {
    var asked = 0;
    var ask = function(){
      try {
        window.flutter_inappwebview.callHandler('yhAdRules', location.hostname).then(function(r){
          if (!r || !r.length) return;
          var s = document.createElement('style');
          s.textContent = r.map(function(x){ return x + '{display:none!important}'; }).join('\\n');
          (document.head || document.documentElement).appendChild(s);
          OWN = r.filter(function(x){ return x.indexOf(':') < 0 || x.indexOf('[src') >= 0; }).join(', ');
          clean();
        }, function(){});
      } catch (e) { if (asked++ < 10) setTimeout(ask, 500); }
    };
    ask();
  }
  function clean(){
    try { if (OWN) document.querySelectorAll(OWN).forEach(function(e){ e.remove(); }); } catch (e) {}
    try {
      document.querySelectorAll(SEL).forEach(function(e){ e.remove(); });
      document.querySelectorAll('iframe').forEach(function(f){
        var s = (f.getAttribute('src')||'');
        if (/doubleclick|googlesyndication|adsterra|exoclick|popads|propeller|juicyads|trafficjunky/i.test(s)) f.remove();
      });
      // full-screen click-jacking overlays used by many streaming sites
      document.querySelectorAll('body > div, body > a').forEach(function(e){
        var st = getComputedStyle(e);
        if ((st.position==='fixed'||st.position==='absolute') && parseInt(st.zIndex||'0') > 99990 &&
            e.offsetWidth >= innerWidth*0.9 && e.offsetHeight >= innerHeight*0.9 &&
            !e.querySelector('video,iframe[src*="player"],input,form') &&
            (e.tagName==='A' || e.querySelector('a[target="_blank"]')) && (e.innerText||'').trim().length < 20) e.remove();
      });
    } catch(err) {}
  }
  // An advert laid over a paused film: its own close button puts it away.
  var CLOSE = /^\\s*(đóng quảng cáo|tắt quảng cáo|bỏ qua quảng cáo|close ad|skip ad)\\s*\$/i;
  function closeAds(){
    try {
      document.querySelectorAll(window === window.top ? 'button,[role="button"]' : 'button,[role="button"],a,span,div').forEach(function(e){
        if (e.offsetWidth && e.textContent.length < 40 && CLOSE.test(e.textContent)) e.click();
      });
    } catch (err) {}
  }
  document.addEventListener('pause', function(){ setTimeout(closeAds, 60); setTimeout(closeAds, 400); setTimeout(closeAds, 1200); }, true);
  var open = window.open;
  window.open = function(u){ try { var s = String(u||''); for (var i=0;i<POP.length;i++){ if (s.indexOf(POP[i])>=0) return null; } } catch(e){} return open.apply(window, arguments); };
  clean();
  setTimeout(clean, 1200);
  setInterval(function(){ clean(); closeAds(); }, 3500);
})();
${tampermonkeyScript(host)}
''';
  }
}

/// Conditional `@@||host^$...` exception rule parsed from filter lists or user rules.
class YomiAllowRule {
  final Set<String> posDomains;
  final Set<String> negDomains;
  final Set<String> allowTypes;
  final Set<String> denyTypes;

  /// 0 = any, 1 = third-party only, -1 = first-party (`~third-party`) only.
  final int thirdParty;

  const YomiAllowRule({
    this.posDomains = const {},
    this.negDomains = const {},
    this.allowTypes = const {},
    this.denyTypes = const {},
    this.thirdParty = 0,
  });

  Map<String, dynamic> toJson() => {
    if (posDomains.isNotEmpty) 'p': posDomains.toList(),
    if (negDomains.isNotEmpty) 'n': negDomains.toList(),
    if (allowTypes.isNotEmpty) 'a': allowTypes.toList(),
    if (denyTypes.isNotEmpty) 'd': denyTypes.toList(),
    if (thirdParty != 0) 't': thirdParty,
  };

  factory YomiAllowRule.fromJson(Map<String, dynamic> j) => YomiAllowRule(
    posDomains: Set<String>.from((j['p'] as List? ?? const []).cast<String>()),
    negDomains: Set<String>.from((j['n'] as List? ?? const []).cast<String>()),
    allowTypes: Set<String>.from((j['a'] as List? ?? const []).cast<String>()),
    denyTypes: Set<String>.from((j['d'] as List? ?? const []).cast<String>()),
    thirdParty: (j['t'] as num?)?.toInt() ?? 0,
  );
}
