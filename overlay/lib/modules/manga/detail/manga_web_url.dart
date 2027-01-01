import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mangayomi/models/manga.dart';
import 'package:mangayomi/modules/manga/detail/providers/update_manga_detail_providers.dart';
import 'package:mangayomi/repositories/manga_repository.dart';
import 'package:mangayomi/utils/extensions/string_extensions.dart';

/// Joins a site address and a path with exactly one "/" between them.
String joinSiteUrl(String baseUrl, String path) {
  final base = baseUrl.trim().replaceFirst(RegExp(r'/+$'), '');
  return path.startsWith('/') ? '$base$path' : '$base/$path';
}

/// Page of [link] on the site [baseUrl]. A link that is only a site address,
/// without a page, gives the home page.
String sitePageUrl(String baseUrl, String link) {
  final path = link.trim().getUrlWithoutDomain;
  if (path.isEmpty || path.startsWith(RegExp('https?://', caseSensitive: false))) {
    return joinSiteUrl(baseUrl, '/');
  }
  return joinSiteUrl(baseUrl, path);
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
