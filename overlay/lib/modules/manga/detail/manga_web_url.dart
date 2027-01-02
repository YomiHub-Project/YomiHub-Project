import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mangayomi/models/chapter.dart';
import 'package:mangayomi/models/manga.dart';
import 'package:mangayomi/models/source.dart';
import 'package:mangayomi/modules/manga/detail/providers/update_manga_detail_providers.dart';
import 'package:mangayomi/repositories/manga_repository.dart';
import 'package:mangayomi/services/get_detail.dart';
import 'package:mangayomi/utils/extensions/string_extensions.dart';
import 'package:mangayomi/utils/utils.dart';
import 'package:mangayomi/yomihub/merge/chapter_origins.dart';

final _schemeUrl = RegExp(r'^[a-zA-Z][a-zA-Z0-9+.-]*://');
final _httpScheme = RegExp(r'^https?://', caseSensitive: false);
final _protoRelative = RegExp(r'^//[^/]');

/// Joins a site address and a path with exactly one "/" between them.
/// Absolute URLs and protocol-relative (`//host/...`) paths are preserved
/// instead of being prefixed with [baseUrl].
String joinSiteUrl(String baseUrl, String path) {
  final base = baseUrl.trim().replaceFirst(RegExp(r'/+$'), '');
  final clean = path.trim();
  if (clean.isEmpty) return base.isEmpty ? '/' : '$base/';
  if (_schemeUrl.hasMatch(clean)) return clean;
  if (_protoRelative.hasMatch(clean)) {
    final scheme = Uri.tryParse(base)?.scheme;
    return scheme != null && scheme.isNotEmpty ? '$scheme:$clean' : clean;
  }
  if (base.isEmpty) return clean.startsWith('/') ? clean : '/$clean';
  return clean.startsWith('/') ? '$base$clean' : '$base/$clean';
}

/// Page of [link] on the site [baseUrl]. A link that is only a site address,
/// without a page, gives the home page.
String sitePageUrl(String baseUrl, String link) {
  final base = baseUrl.trim().replaceFirst(RegExp(r'/+$'), '');
  final raw = link.trim();
  if (raw.isEmpty) return joinSiteUrl(base, '/');
  if (_protoRelative.hasMatch(raw)) {
    final uri = Uri.tryParse(raw);
    if (uri == null ||
        (uri.path.isEmpty && uri.query.isEmpty && uri.fragment.isEmpty)) {
      return joinSiteUrl(base, '/');
    }
    var rel = uri.path;
    if (uri.query.isNotEmpty) rel += '?${uri.query}';
    if (uri.fragment.isNotEmpty) rel += '#${uri.fragment}';
    return joinSiteUrl(base, rel);
  }
  if (base.isEmpty && _httpScheme.hasMatch(raw)) return raw;
  final rawUri = Uri.tryParse(raw.replaceAll(' ', '%20'));
  if (rawUri != null &&
      rawUri.hasScheme &&
      rawUri.scheme != 'http' &&
      rawUri.scheme != 'https') {
    return joinSiteUrl(base, '/');
  }
  final path = raw.getUrlWithoutDomain;
  if (path.isEmpty ||
      _protoRelative.hasMatch(path) ||
      _httpScheme.hasMatch(path)) {
    return joinSiteUrl(base, '/');
  }
  return joinSiteUrl(base, path);
}

/// Address of a link found inside a page: full links stay as they are, the
/// others are read from the page [pageUrl]. Null when there is nothing to open.
String? linkInPage(String pageUrl, String href) {
  final link = href.trim();
  if (link.isEmpty || link.startsWith('#')) return null;
  final uri = Uri.tryParse(link);
  if (uri == null || uri.hasScheme) return link;
  final page = Uri.tryParse(pageUrl);
  return page != null && page.hasScheme
      ? page.resolveUri(uri).toString()
      : link;
}

final _searchPage = RegExp(r'/tim-kiem/|[/?&]search\b', caseSensitive: false);

/// Whether [link] should be asked from the extension again before its page is
/// opened.
///
/// The extensions of the YomiHub repo that read a film from a public list
/// keep that address for themselves and add the page of the site in front of
/// it: `page#yh=own address` (their `__paged`). A title saved before the
/// extension could do that, or while the site did not answer, still has the
/// bare address or only a search page.
bool needsPageLookup(String? sourceCode, String link) =>
    (sourceCode ?? '').contains('__paged(') &&
    (!link.contains('#yh=') || _searchPage.hasMatch(link.split('#').first));

/// The title's address at the source picked under "Nguồn đọc" of a merged
/// title. Null when that is the title's own source, or is not known.
String? linkOfPickedSource(
  Manga manga,
  Iterable<Chapter> chapters,
  String? picked,
) {
  if (picked == null ||
      picked == '${manga.sourceId}|${manga.source}|${manga.lang}') {
    return null;
  }
  for (final c in chapters) {
    if (ChapterOrigins.sourceKey(c, manga) != picked) continue;
    final link = ChapterOrigins.of(c)?['link'];
    if (link is String && link.trim().isNotEmpty) return link;
  }
  return null;
}

/// Source and address for the WebView button of [manga]: those of the source
/// being read from when the title is merged. Null when nothing can be opened.
Future<(Source, String)?> mangaWebPage(WidgetRef ref, Manga manga) async {
  final picked = ChapterOrigins.preferredSource(manga.id);
  if (picked != null) {
    await manga.chapters.load();
    final saved = linkOfPickedSource(manga, manga.chapters, picked);
    final source = saved == null
        ? null
        : ChapterOrigins.sourceFor(
            manga.chapters.firstWhere(
              (c) => ChapterOrigins.sourceKey(c, manga) == picked,
            ),
          );
    if (saved != null && source != null && (source.baseUrl ?? '').isNotEmpty) {
      var link = saved;
      if (needsPageLookup(source.sourceCode, link)) {
        try {
          final detail = await ref
              .read(getDetailProvider(url: link, source: source).future)
              .timeout(const Duration(seconds: 30));
          link = detail.link.trimmedOrDefault(link)!;
        } catch (_) {
          // The address known so far is still the best guess.
        }
      }
      return (source, sitePageUrl(source.baseUrl!, link));
    }
  }
  final source = getSource(
    manga.lang!,
    manga.source!,
    manga.sourceId,
    installedOnly: true,
  );
  final baseUrl = source?.baseUrl ?? '';
  if (source == null || baseUrl.isEmpty || manga.link == null) return null;
  return (source, await mangaWebUrl(ref, manga, baseUrl));
}

/// Address the WebView button opens for [manga].
///
/// A search result may carry an address only the extension understands; the
/// real page is saved with the details. Pressing the button before they had
/// loaded opened the site's 404 page (AVSub, Note 9, 01/01/2027), so this waits
/// for the load already running and then reads the saved address again. A title
/// that already has its episodes is not loaded by that, so one from an older
/// version of the extension kept its wrong address for ever (AVSub, "Mizu
/// Zokusei no Mahoutsukai", 02/01/2027): it is refreshed here.
Future<String> mangaWebUrl(WidgetRef ref, Manga manga, String baseUrl) async {
  var link = manga.link!;
  Future<void> load({required bool isInit}) async {
    try {
      await ref
          .read(
            updateMangaDetailProvider(
              mangaId: manga.id,
              isInit: isInit,
              // The same arguments as the detail page, to wait for its load.
              showToast: isInit,
            ).future,
          )
          .timeout(const Duration(seconds: 30));
      link = (await mangaRepository.findByIdAsync(manga.id!))?.link ?? link;
    } catch (_) {
      // Details unavailable: the address known so far is still the best guess.
    }
  }

  await manga.chapters.load();
  final hadEpisodes = manga.chapters.isNotEmpty;
  await load(isInit: true);
  if (hadEpisodes) {
    final source = getSource(
      manga.lang!,
      manga.source!,
      manga.sourceId,
      installedOnly: true,
    );
    if (needsPageLookup(source?.sourceCode, link)) await load(isInit: false);
  }
  return sitePageUrl(baseUrl, link);
}
