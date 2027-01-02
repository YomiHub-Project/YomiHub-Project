import 'package:flutter_test/flutter_test.dart';
import 'package:mangayomi/models/manga.dart';
import 'package:mangayomi/modules/manga/detail/detail_overflow_actions.dart';

void main() {
  Manga makeManga({int? id = 1, String? link = '/title/1'}) => Manga(
    id: id,
    source: 'Src',
    author: '',
    artist: '',
    genre: const [],
    imageUrl: '',
    lang: 'vi',
    link: link,
    name: 'Title',
    status: Status.ongoing,
    description: '',
    sourceId: 1,
    itemType: ItemType.manga,
  );

  test('canShareMangaWebUrl requires id, non-blank link, and non-blank baseUrl', () {
    expect(canShareMangaWebUrl(makeManga(), 'https://a.b'), isTrue);
    expect(canShareMangaWebUrl(makeManga(id: null), 'https://a.b'), isFalse);
    expect(canShareMangaWebUrl(makeManga(link: null), 'https://a.b'), isFalse);
    expect(canShareMangaWebUrl(makeManga(link: '   '), 'https://a.b'), isFalse);
    expect(canShareMangaWebUrl(makeManga(), null), isFalse);
    expect(canShareMangaWebUrl(makeManga(), '   '), isFalse);
  });
}
