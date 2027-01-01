import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mangayomi/models/manga.dart';
import 'package:mangayomi/modules/manga/detail/providers/update_manga_detail_providers.dart';
import 'package:mangayomi/repositories/manga_repository.dart';
import 'package:mangayomi/utils/extensions/string_extensions.dart';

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

/// Address the WebView button opens for [manga].
///
/// A search result may carry an address only the extension understands; the
/// real page is saved with the details. Pressing the button before they had
/// loaded opened the site's 404 page (AVSub, Note 9, 01/01/2027), so this waits
/// for the load already running and then reads the saved address again.
Future<String> mangaWebUrl(WidgetRef ref, Manga manga, String baseUrl) async {
  var link = manga.link!;
  try {
    await ref
        .read(
          updateMangaDetailProvider(mangaId: manga.id, isInit: true).future,
        )
        .timeout(const Duration(seconds: 30));
    link = (await mangaRepository.findByIdAsync(manga.id!))?.link ?? link;
  } catch (_) {
    // Details unavailable: the address known so far is still the best guess.
  }
  return sitePageUrl(baseUrl, link);
}
