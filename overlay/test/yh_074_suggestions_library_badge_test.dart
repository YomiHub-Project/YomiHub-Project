import 'package:flutter_test/flutter_test.dart';
import 'package:mangayomi/eval/model/m_manga.dart';
import 'package:mangayomi/models/manga.dart';
import 'package:mangayomi/models/source.dart';
import 'package:mangayomi/yomihub/browse/yomi_suggestions.dart';

Manga _fav({
  required String name,
  ItemType itemType = ItemType.manga,
  bool favorite = true,
  String source = 'SrcA',
  String lang = 'vi',
}) => Manga(
  source: source,
  author: '',
  artist: '',
  genre: const [],
  imageUrl: '',
  lang: lang,
  link: '',
  name: name,
  status: Status.ongoing,
  description: '',
  sourceId: 1,
  itemType: itemType,
  favorite: favorite,
);

void main() {
  group('0.7.4 Group F – yomiSuggestionMatchesLibrary', () {
    final src = Source(id: 1, name: 'SrcA', lang: 'vi', itemType: ItemType.manga);

    test('returns true only for favorited entries of same itemType and normalized title', () {
      final candidate = MManga(name: '  Dandadan   ', link: '/dandadan');

      expect(yomiSuggestionMatchesLibrary(const [], src, candidate), isFalse);
      expect(
        yomiSuggestionMatchesLibrary([_fav(name: 'Dandadan', favorite: false)], src, candidate),
        isFalse,
      );
      expect(
        yomiSuggestionMatchesLibrary([_fav(name: 'Dandadan', itemType: ItemType.anime)], src, candidate),
        isFalse,
      );
      expect(
        yomiSuggestionMatchesLibrary([_fav(name: 'One Piece')], src, candidate),
        isFalse,
      );
      expect(
        yomiSuggestionMatchesLibrary([_fav(name: 'dandadan', source: 'SrcB')], src, candidate),
        isTrue,
      );
    });
  });
}
