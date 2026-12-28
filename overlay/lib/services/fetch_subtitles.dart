import 'dart:convert';
import 'dart:io';

import 'package:archive/archive.dart';
import 'package:flutter/foundation.dart';
import 'package:html/parser.dart' as html_parser;
import 'package:mangayomi/services/http/m_client.dart';
import 'package:mangayomi/utils/constant.dart';
import 'package:mangayomi/utils/log/logger.dart';
import 'package:path/path.dart' as path;
import 'package:path_provider/path_provider.dart';

const _subBrowserUa =
    'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/131.0.0.0 Safari/537.36';

enum SubtitleProviderSource {
  imdbMulti,
  subtitleCat,
  movieSubtitles,
  addic7ed,
}

class SubtitleSearchHit {
  final String title;
  final String url;
  final String subtitleText;
  final SubtitleProviderSource source;

  const SubtitleSearchHit({
    required this.title,
    required this.url,
    required this.source,
    this.subtitleText = '',
  });
}

/// Top-level function for [compute] so ZIP decoding never blocks the UI thread.
({Uint8List bytes, String ext})? _extractSubtitleFromZip(Uint8List raw) {
  try {
    final archive = ZipDecoder().decodeBytes(raw);
    for (final file in archive) {
      if (!file.isFile) continue;
      final lower = file.name.toLowerCase();
      if (lower.endsWith('.srt') ||
          lower.endsWith('.vtt') ||
          lower.endsWith('.ass') ||
          lower.endsWith('.ssa')) {
        final data = file.readBytes() ?? file.content;
        if (data.isNotEmpty) {
          final ext = lower.split('.').last;
          return (bytes: data, ext: ext);
        }
      }
    }
  } catch (_) {}
  return null;
}

Future<List<ImdbTitle>> fetchImdbTitles(String query) async {
  final http = MClient.init(reqcopyWith: {'useDartHttpClient': true});
  try {
    final url =
        "https://api.imdbapi.dev/search/titles?query=${Uri.encodeQueryComponent(query)}";
    final res = await http
        .get(
          Uri.parse(url),
          headers: {
            "Accept": "application/json",
            "User-Agent": metadataApiUserAgent,
          },
        )
        .timeout(const Duration(seconds: 12));
    final data = json.decode(res.body) as Map<String, dynamic>;
    return (data["titles"] as List?)
            ?.map((e) => ImdbTitle.fromJson(e))
            .toList() ??
        [];
  } catch (_) {
    return [];
  }
}

Future<List<ImdbEpisode>?> fetchImdbEpisodes(String imdbId) async {
  final http = MClient.init(reqcopyWith: {'useDartHttpClient': true});
  try {
    final url = "https://api.imdbapi.dev/titles/$imdbId/episodes";
    final res = await http
        .get(
          Uri.parse(url),
          headers: {
            "Accept": "application/json",
            "User-Agent": metadataApiUserAgent,
          },
        )
        .timeout(const Duration(seconds: 12));
    final data = json.decode(res.body) as Map<String, dynamic>;
    return (data["episodes"] as List?)
        ?.map((e) => ImdbEpisode.fromJson(e))
        .toList();
  } catch (_) {
    return null;
  }
}

Future<List<ImdbSubtitle>> _fetchWyzieSubtitles(String imdbId) async {
  final http = MClient.init(reqcopyWith: {'useDartHttpClient': true});
  try {
    final url = "https://wyzie.mangayomi.workers.dev/search?id=$imdbId";
    final res = await http
        .get(
          Uri.parse(url),
          headers: {
            "Accept": "application/json",
            "User-Agent": metadataApiUserAgent,
          },
        )
        .timeout(const Duration(seconds: 12));
    if (res.statusCode != 200) return const [];
    final data = json.decode(res.body) as List?;
    return data
            ?.map((e) => ImdbSubtitle.fromJson(e))
            .where((e) => e.url != null)
            .toList() ??
        const [];
  } catch (_) {
    return const [];
  }
}

/// TheSubtitleDB, developer API (`/v1/by-imdb/{id}`, no key needed).
///
/// 0.7.5: the old `/app/*` route belongs to their own site and is closed now
/// (HTTP 403, GitHub issue 8). Lookups are unlimited; downloads count towards
/// 500 per hour per IP. Vietnamese and English are asked for first, because a
/// page holds at most 100 files sorted by language code.
Future<List<ImdbSubtitle>> fetchTheSubtitleDbByImdb(String imdbId) async {
  final base =
      'https://api.thesubtitledb.org/v1/by-imdb/${Uri.encodeComponent(imdbId)}?limit=100';
  final pages = await Future.wait([
    _fetchTheSubtitleDbPage('$base&lang=vi,en', imdbId),
    _fetchTheSubtitleDbPage(base, imdbId),
  ]);
  final seen = <String>{};
  return [
    for (final s in [...pages[0], ...pages[1]])
      if (seen.add(s.url ?? '')) s,
  ];
}

Future<List<ImdbSubtitle>> _fetchTheSubtitleDbPage(
  String url,
  String imdbId,
) async {
  final http = MClient.init(reqcopyWith: {'useDartHttpClient': true});
  try {
    final res = await http
        .get(
          Uri.parse(url),
          headers: {
            "Accept": "application/json",
            "User-Agent": metadataApiUserAgent,
          },
        )
        .timeout(const Duration(seconds: 12));
    if (res.statusCode != 200) {
      // 404 = title unknown to them, nothing to report.
      if (res.statusCode != 404) {
        AppLogger.log(
          '[Subtitles] TheSubtitleDB HTTP ${res.statusCode} ($imdbId)',
          logLevel: LogLevel.warning,
        );
      }
      return const [];
    }
    return parseTheSubtitleDb(json.decode(res.body));
  } catch (e) {
    AppLogger.log('[Subtitles] TheSubtitleDB error ($imdbId): $e',
        logLevel: LogLevel.warning);
    return const [];
  }
}

/// Reads a `/v1/by-imdb` answer: `{title: {...}, subtitles: {items: [...]}}`
/// for films and episodes, `{title, seasons: [{episodes: [...]}]}` for shows.
@visibleForTesting
List<ImdbSubtitle> parseTheSubtitleDb(dynamic data) {
  if (data is! Map) return const [];
  final titleInfo = data["title"];
  final title = titleInfo is Map ? titleInfo["name"]?.toString() : null;
  final out = <ImdbSubtitle>[];
  final seen = <String>{};

  void addAll(dynamic subtitles, String epLabel) {
    final items = subtitles is Map ? subtitles["items"] : null;
    if (items is! List) return;
    for (final raw in items) {
      if (raw is! Map) continue;
      final dl = raw["download_url"]?.toString() ?? '';
      if (dl.isEmpty || !seen.add(dl)) continue;
      final lang = raw["language"]?.toString() ?? 'unknown';
      final rel = raw["release_name"]
          ?.toString()
          .replaceAll(RegExp(r'\s+'), ' ')
          .trim();
      out.add(
        ImdbSubtitle(
          id: 'tsdb_${raw["id"] ?? dl}',
          url: dl,
          format: raw["format"]?.toString() ?? 'srt',
          encoding: raw["encoding"]?.toString() ?? 'utf-8',
          displayLang: lang.toUpperCase(),
          language: lang,
          name: [
            if (rel != null && rel.isNotEmpty) rel else if (title != null) title,
            if (epLabel.isNotEmpty &&
                !(rel ?? '').toUpperCase().contains(epLabel))
              epLabel,
          ].join(' · '),
          isHearingImpaired: raw["hearing_impaired"] == true,
          source: 'TheSubtitleDB',
        ),
      );
    }
  }

  String? two(Object? n) {
    if (n == null) return null;
    final s = n.toString().trim();
    if (s.isEmpty) return null;
    return s.padLeft(2, '0');
  }
  String epTag(Object? season, Object? episode) {
    final s = two(season);
    final e = two(episode);
    if (s != null && e != null) return 'S${s}E$e';
    if (s != null) return 'S$s';
    if (e != null) return 'E$e';
    return '';
  }
  final seasons = data["seasons"];
  if (seasons is List) {
    for (final season in seasons) {
      if (season is! Map) continue;
      final episodes = season["episodes"];
      if (episodes is List) {
        for (final ep in episodes) {
          if (ep is! Map) continue;
          addAll(
            ep["subtitles"],
            epTag(ep["season"] ?? season["season"], ep["episode"]),
          );
        }
      }
      addAll(season["subtitles"], epTag(season["season"], null));
    }
  }
  addAll(data["subtitles"], '');
  return out;
}

Future<List<ImdbSubtitle>?> fetchImdbSubtitles(String imdbId) async {
  try {
    final results = await Future.wait([
      _fetchWyzieSubtitles(imdbId),
      fetchTheSubtitleDbByImdb(imdbId),
    ]);
    final merged = <ImdbSubtitle>[...results[0], ...results[1]];
    if (merged.isEmpty) return const [];
    // Put Vietnamese & English near the top for faster selection.
    merged.sort((a, b) => _langRank(a.language).compareTo(_langRank(b.language)));
    return merged;
  } catch (_) {
    return null;
  }
}

int _langRank(String? lang) {
  final l = (lang ?? '').toLowerCase();
  if (l == 'vi' || l == 'vie' || l.contains('vietnam')) return 0;
  if (l == 'en' || l == 'eng' || l.contains('english')) return 1;
  return 2;
}

/// SubtitleCat search (`/index.php?search=...`) returning matching detail pages.
Future<List<SubtitleSearchHit>> fetchSubtitleCatSearch(String query) async {
  final http = MClient.init(reqcopyWith: {'useDartHttpClient': true});
  try {
    final base = Uri.parse('https://www.subtitlecat.com/');
    final uri = Uri.parse(
      'https://www.subtitlecat.com/index.php?search=${Uri.encodeQueryComponent(query)}',
    );
    final res = await http
        .get(uri, headers: const {'User-Agent': _subBrowserUa})
        .timeout(const Duration(seconds: 12));
    if (res.statusCode != 200) return const [];
    final doc = html_parser.parse(res.body);
    final out = <SubtitleSearchHit>[];
    final seen = <String>{};
    for (final a in doc.querySelectorAll('a[href*="subs/"]')) {
      final href = a.attributes['href'] ?? '';
      if (!href.endsWith('.html')) continue;
      final abs = base.resolve(href).toString();
      if (!seen.add(abs)) continue;
      final title = a.text.replaceAll(RegExp(r'\s+'), ' ').trim();
      if (title.isEmpty) continue;
      out.add(
        SubtitleSearchHit(
          title: title,
          url: abs,
          subtitleText: 'SubtitleCat',
          source: SubtitleProviderSource.subtitleCat,
        ),
      );
      if (out.length >= 40) break;
    }
    return out;
  } catch (e) {
    AppLogger.log('[Subtitles] SubtitleCat search error: $e',
        logLevel: LogLevel.warning);
    return const [];
  }
}

/// SubtitleCat detail page -> direct `.srt` URLs (multi-language).
Future<List<ImdbSubtitle>> fetchSubtitleCatSubtitles(String pageUrl) async {
  final http = MClient.init(reqcopyWith: {'useDartHttpClient': true});
  try {
    final base = Uri.parse(pageUrl);
    final res = await http
        .get(base, headers: const {'User-Agent': _subBrowserUa})
        .timeout(const Duration(seconds: 12));
    if (res.statusCode != 200) return const [];
    final doc = html_parser.parse(res.body);
    final pageTitle =
        doc.querySelector('h1, title')?.text.replaceAll(RegExp(r'\s+'), ' ').trim() ??
            'SubtitleCat';
    final out = <ImdbSubtitle>[];
    final seen = <String>{};
    for (final a in doc.querySelectorAll('a[href\$=".srt"]')) {
      final href = a.attributes['href'] ?? '';
      if (href.isEmpty) continue;
      final abs = base.resolve(href).toString();
      if (!seen.add(abs)) continue;
      final langMatch = RegExp(r'-([a-zA-Z]{2,3}(?:-[A-Z]{2})?)\.srt$').firstMatch(abs);
      final lang = langMatch?.group(1) ?? 'en';
      final label = a.parent?.text.replaceAll(RegExp(r'\s+'), ' ').trim() ?? lang;
      out.add(
        ImdbSubtitle(
          id: 'subcat_$abs',
          url: abs,
          format: 'srt',
          encoding: 'utf-8',
          displayLang: label.isEmpty ? lang.toUpperCase() : label,
          language: lang,
          name: pageTitle,
          isHearingImpaired: false,
          source: 'SubtitleCat',
        ),
      );
    }
    out.sort((a, b) => _langRank(a.language).compareTo(_langRank(b.language)));
    return out;
  } catch (e) {
    AppLogger.log('[Subtitles] SubtitleCat detail error: $e',
        logLevel: LogLevel.warning);
    return const [];
  }
}

/// MovieSubtitles.org search (`POST /search.php` with `q=...`).
Future<List<SubtitleSearchHit>> fetchMovieSubtitlesSearch(String query) async {
  final http = MClient.init(reqcopyWith: {'useDartHttpClient': true});
  try {
    final base = Uri.parse('https://www.moviesubtitles.org/');
    final res = await http
        .post(
          Uri.parse('https://www.moviesubtitles.org/search.php'),
          headers: const {
            'User-Agent': _subBrowserUa,
            'Content-Type': 'application/x-www-form-urlencoded',
          },
          body: 'q=${Uri.encodeQueryComponent(query)}',
        )
        .timeout(const Duration(seconds: 12));
    if (res.statusCode != 200) return const [];
    final doc = html_parser.parse(res.body);
    final out = <SubtitleSearchHit>[];
    final seen = <String>{};
    for (final a in doc.querySelectorAll('a[href*="/movie-"]')) {
      final href = a.attributes['href'] ?? '';
      if (!RegExp(r'/movie-\d+\.html').hasMatch(href)) continue;
      final abs = base.resolve(href).toString();
      if (!seen.add(abs)) continue;
      final title = a.text.replaceAll(RegExp(r'\s+'), ' ').trim();
      if (title.isEmpty) continue;
      out.add(
        SubtitleSearchHit(
          title: title,
          url: abs,
          subtitleText: 'MovieSubtitles.org (.zip)',
          source: SubtitleProviderSource.movieSubtitles,
        ),
      );
      if (out.length >= 40) break;
    }
    return out;
  } catch (e) {
    AppLogger.log('[Subtitles] MovieSubtitles search error: $e',
        logLevel: LogLevel.warning);
    return const [];
  }
}

/// MovieSubtitles.org movie page -> `.zip` subtitle download links (`/download-{id}.html`).
Future<List<ImdbSubtitle>> fetchMovieSubtitlesSubtitles(String movieUrl) async {
  final http = MClient.init(reqcopyWith: {'useDartHttpClient': true});
  try {
    final base = Uri.parse(movieUrl);
    final res = await http
        .get(base, headers: const {'User-Agent': _subBrowserUa})
        .timeout(const Duration(seconds: 12));
    if (res.statusCode != 200) return const [];
    final doc = html_parser.parse(res.body);
    final out = <ImdbSubtitle>[];
    final seen = <String>{};
    for (final a in doc.querySelectorAll('a[href*="/subtitle-"]')) {
      final href = a.attributes['href'] ?? '';
      final m = RegExp(r'/subtitle-(\d+)\.html').firstMatch(href);
      if (m == null) continue;
      final id = m.group(1)!;
      final dlUrl = 'https://www.moviesubtitles.org/download-$id.html';
      if (!seen.add(dlUrl)) continue;
      final title = a.text.replaceAll(RegExp(r'\s+'), ' ').trim();
      final rowText = a.parent?.parent?.text ?? '';
      final langHint = rowText.toLowerCase().contains('vietnam')
          ? 'vi'
          : rowText.toLowerCase().contains('english')
              ? 'en'
              : 'en';
      out.add(
        ImdbSubtitle(
          id: 'msub_$id',
          url: dlUrl,
          format: 'zip',
          encoding: 'utf-8',
          displayLang: langHint.toUpperCase(),
          language: langHint,
          name: title.isEmpty ? 'MovieSubtitles #$id' : title,
          isHearingImpaired: false,
          source: 'MovieSubtitles',
          referer: movieUrl,
        ),
      );
    }
    out.sort((a, b) => _langRank(a.language).compareTo(_langRank(b.language)));
    return out;
  } catch (e) {
    AppLogger.log('[Subtitles] MovieSubtitles detail error: $e',
        logLevel: LogLevel.warning);
    return const [];
  }
}

/// Addic7ed search (`/search.php?search=...&Submit=Search`).
Future<List<SubtitleSearchHit>> fetchAddic7edSearch(String query) async {
  final http = MClient.init(reqcopyWith: {'useDartHttpClient': true});
  try {
    final base = Uri.parse('https://www.addic7ed.com/');
    final uri = Uri.parse(
      'https://www.addic7ed.com/search.php?search=${Uri.encodeQueryComponent(query)}&Submit=Search',
    );
    final res = await http
        .get(uri, headers: const {'User-Agent': _subBrowserUa})
        .timeout(const Duration(seconds: 12));
    if (res.statusCode != 200) return const [];
    final doc = html_parser.parse(res.body);
    final out = <SubtitleSearchHit>[];
    final seen = <String>{};
    for (final a in doc.querySelectorAll('a[href*="serie/"]')) {
      final href = a.attributes['href'] ?? '';
      final abs = base.resolve(href).toString();
      if (!seen.add(abs)) continue;
      final title = a.text.replaceAll(RegExp(r'\s+'), ' ').trim();
      if (title.isEmpty) continue;
      out.add(
        SubtitleSearchHit(
          title: title,
          url: abs,
          subtitleText: 'Addic7ed.com',
          source: SubtitleProviderSource.addic7ed,
        ),
      );
      if (out.length >= 40) break;
    }
    return out;
  } catch (e) {
    AppLogger.log('[Subtitles] Addic7ed search error: $e',
        logLevel: LogLevel.warning);
    return const [];
  }
}

/// Addic7ed episode page -> `.srt` download links requiring `Referer`.
Future<List<ImdbSubtitle>> fetchAddic7edSubtitles(String episodeUrl) async {
  final http = MClient.init(reqcopyWith: {'useDartHttpClient': true});
  try {
    final base = Uri.parse(episodeUrl);
    final res = await http
        .get(base, headers: const {'User-Agent': _subBrowserUa})
        .timeout(const Duration(seconds: 12));
    if (res.statusCode != 200) return const [];
    final doc = html_parser.parse(res.body);
    final pageTitle =
        doc.querySelector('title')?.text.split('-').first.trim() ?? 'Addic7ed';
    final out = <ImdbSubtitle>[];
    final seen = <String>{};
    for (final a in doc.querySelectorAll('a.buttonDownload[href]')) {
      final href = a.attributes['href'] ?? '';
      if (!href.startsWith('/original/') && !href.startsWith('/updated/')) {
        continue;
      }
      final abs = base.resolve(href).toString();
      if (!seen.add(abs)) continue;
      final table = a.parent?.parent?.parent;
      final langText =
          table?.querySelector('td.language')?.text.replaceAll(RegExp(r'\s+'), ' ').trim() ??
              'English';
      final lower = langText.toLowerCase();
      final code = lower.contains('vietnam')
          ? 'vi'
          : lower.contains('english')
              ? 'en'
              : langText.toLowerCase();
      out.add(
        ImdbSubtitle(
          id: 'addic_$abs',
          url: abs,
          format: 'srt',
          encoding: 'utf-8',
          displayLang: langText,
          language: code,
          name: pageTitle,
          isHearingImpaired: (table?.text ?? '').toLowerCase().contains('hearing impaired'),
          source: 'Addic7ed',
          referer: episodeUrl,
        ),
      );
    }
    out.sort((a, b) => _langRank(a.language).compareTo(_langRank(b.language)));
    return out;
  } catch (e) {
    AppLogger.log('[Subtitles] Addic7ed detail error: $e',
        logLevel: LogLevel.warning);
    return const [];
  }
}

/// Downloads [subtitle], extracts `.zip` in a background isolate if needed,
/// writes to [targetFilePath] or a temp file, and returns the local file path.
Future<String?> downloadAndPrepareSubtitle(
  ImdbSubtitle subtitle, {
  String? targetFilePath,
}) async {
  final rawUrl = subtitle.url?.trim() ?? '';
  if (rawUrl.isEmpty) return null;
  final http = MClient.init(reqcopyWith: {'useDartHttpClient': true});
  try {
    final headers = <String, String>{
      'User-Agent': _subBrowserUa,
      if (subtitle.referer != null && subtitle.referer!.isNotEmpty)
        'Referer': subtitle.referer!,
    };
    final res = await http
        .get(Uri.parse(rawUrl), headers: headers)
        .timeout(const Duration(seconds: 15));
    if (res.statusCode != 200 || res.bodyBytes.isEmpty) {
      AppLogger.log(
        '[Subtitles] HTTP ${res.statusCode} khi tải phụ đề (${subtitle.source})',
        logLevel: LogLevel.warning,
      );
      return null;
    }
    var bytes = res.bodyBytes;
    var ext = (subtitle.format ?? 'srt').toLowerCase();
    final isZip = (bytes.length >= 2 && bytes[0] == 0x50 && bytes[1] == 0x4B) ||
        ext == 'zip';
    if (isZip) {
      final extracted = await compute(_extractSubtitleFromZip, bytes);
      if (extracted == null) {
        AppLogger.log('[Subtitles] Không tìm thấy tệp phụ đề trong gói ZIP',
            logLevel: LogLevel.warning);
        return null;
      }
      bytes = extracted.bytes;
      ext = extracted.ext;
    } else if (ext != 'vtt' && ext != 'ass' && ext != 'ssa') {
      ext = 'srt';
    }
    late final File outFile;
    if (targetFilePath != null && targetFilePath.isNotEmpty) {
      final dir = path.dirname(targetFilePath);
      final baseName = path.basenameWithoutExtension(targetFilePath);
      outFile = File(path.join(dir, '$baseName.$ext'));
    } else {
      final tmp = await getTemporaryDirectory();
      final safeId = subtitle.id.replaceAll(RegExp(r'[^a-zA-Z0-9_-]'), '_');
      outFile = File(path.join(tmp.path, 'yomihub_sub_$safeId.$ext'));
    }
    await outFile.create(recursive: true);
    await outFile.writeAsBytes(bytes);
    return outFile.path;
  } catch (e) {
    AppLogger.log('[Subtitles] Lỗi tải/giải nén phụ đề: $e',
        logLevel: LogLevel.error);
    return null;
  }
}

class ImdbTitle {
  final String id;
  final String? type;
  final String primaryTitle;
  final String? originalTitle;
  final String? primaryImage;
  final int? startYear;
  final int? endYear;
  final double? aggregateRating;
  final int? voteCount;

  ImdbTitle({
    required this.id,
    this.type,
    required this.primaryTitle,
    this.originalTitle,
    this.primaryImage,
    this.startYear,
    this.endYear,
    this.aggregateRating,
    this.voteCount,
  });

  factory ImdbTitle.fromJson(Map<String, dynamic> json) {
    return ImdbTitle(
      id: json["id"],
      type: json["type"],
      primaryTitle: json["primaryTitle"] ?? "???",
      originalTitle: json["originalTitle"],
      primaryImage: json["primaryImage"]?["url"],
      startYear: json["startYear"],
      endYear: json["endYear"],
      aggregateRating: json["rating"]?["aggregateRating"] is int
          ? (json["rating"]?["aggregateRating"] as int).toDouble()
          : json["rating"]?["aggregateRating"],
      voteCount: json["rating"]?["voteCount"],
    );
  }
}

class ImdbEpisode {
  final String id;
  final String title;
  final String? primaryImage;
  final String season;
  final String episode;

  ImdbEpisode({
    required this.id,
    required this.title,
    this.primaryImage,
    required this.season,
    required this.episode,
  });

  factory ImdbEpisode.fromJson(Map<String, dynamic> json) {
    return ImdbEpisode(
      id: json["id"],
      title: json["title"] ?? "???",
      primaryImage: json["primaryImage"]?["url"],
      season: json["season"] ?? "?",
      episode: (json["episodeNumber"] as int?)?.toString() ?? "?",
    );
  }
}

class ImdbSubtitle {
  final String id;
  final String? url;
  final String? flagUrl;
  final String? format;
  final String? encoding;
  final String? displayLang;
  final String? language;
  final String? name;
  final bool isHearingImpaired;
  final String source;
  final String? referer;

  ImdbSubtitle({
    required this.id,
    this.url,
    this.flagUrl,
    this.format,
    this.encoding,
    this.displayLang,
    this.language,
    this.name,
    required this.isHearingImpaired,
    this.source = 'Wyzie',
    this.referer,
  });

  factory ImdbSubtitle.fromJson(Map<String, dynamic> json) {
    return ImdbSubtitle(
      id: json["id"],
      url: json["url"],
      flagUrl: json["flagUrl"],
      format: json["format"],
      encoding: json["encoding"],
      displayLang: json["display"],
      language: json["language"],
      name: json["media"],
      isHearingImpaired: json["isHearingImpaired"] ?? false,
      source: 'Wyzie',
    );
  }
}
