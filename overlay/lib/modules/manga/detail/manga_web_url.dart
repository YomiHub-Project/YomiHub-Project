import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mangayomi/models/manga.dart';
import 'package:mangayomi/modules/manga/detail/providers/update_manga_detail_providers.dart';
import 'package:mangayomi/repositories/manga_repository.dart';
import 'package:mangayomi/utils/extensions/string_extensions.dart';

/// Joins a site address and a path with exactly one "/" between them.
String joinSiteUrl(String baseUrl, String path) {
  final base = baseUrl.endsWith('/')
      ? baseUrl.substring(0, baseUrl.length - 1)
      : baseUrl;
  return path.startsWith('/') ? '$base$path' : '$base/$path';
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
  return joinSiteUrl(baseUrl, link.getUrlWithoutDomain);
}
