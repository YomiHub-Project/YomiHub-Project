import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mangayomi/eval/model/m_manga.dart';
import 'package:mangayomi/models/manga.dart';
import 'package:mangayomi/models/source.dart';
import 'package:mangayomi/yomihub/browse/source_overview.dart';
import 'package:mangayomi/yomihub/filters/filter_sheet.dart';

Manga _manga({
  required int id,
  required String name,
  required String link,
  bool favorite = false,
  int lastRead = 0,
}) => Manga(
  id: id,
  source: 'TestSrc',
  author: '',
  artist: '',
  genre: const [],
  imageUrl: '',
  lang: 'vi',
  link: link,
  name: name,
  status: Status.ongoing,
  description: '',
  sourceId: 42,
  favorite: favorite,
  lastRead: lastRead,
);

void main() {
  late Directory temp;
  final source = Source(id: 42, name: 'TestSrc', lang: 'vi');

  setUpAll(() async {
    TestWidgetsFlutterBinding.ensureInitialized();
    temp = await Directory.systemTemp.createTemp('yomihub-074-filter-lookup-');
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(
          const MethodChannel('plugins.flutter.io/path_provider'),
          (_) async => temp.path,
        );
    await YomiFilterStore.open();
  });

  tearDown(() async {
    await YomiFilterStore.setGlobal(42, false);
    await YomiFilterStore.setHideLibrary(42, false);
    await YomiFilterStore.setHideRead(42, false);
  });

  test('YomiFilterStore.apply matches YhSourceLibraryIndex normalized name and link keys', () async {
    final index = YhSourceLibraryIndex.build([
      _manga(
        id: 1,
        name: 'Frieren: Beyond Journey',
        link: 'https://www.example.com/manga/frieren/',
        favorite: true,
        lastRead: 1700000000000,
      ),
      _manga(
        id: 2,
        name: 'One   Piece',
        link: 'https://example.com/manga/one-piece',
        favorite: true,
      ),
    ], 42);

    final items = [
      MManga(name: 'Alias Name', link: 'http://example.com/manga/frieren', imageUrl: 'x'),
      MManga(name: 'one piece ', link: 'https://other.example/op', imageUrl: 'x'),
      MManga(name: 'Unseen Series', link: 'https://example.com/manga/unseen', imageUrl: 'x'),
    ];

    await YomiFilterStore.setHideLibrary(42, true);
    final hiddenFavs = YomiFilterStore.apply(items, source, index.raw);
    expect(hiddenFavs.map((e) => e.name), ['Unseen Series']);

    await YomiFilterStore.setHideLibrary(42, false);
    await YomiFilterStore.setHideRead(42, true);
    final hiddenRead = YomiFilterStore.apply(items, source, index.raw);
    expect(hiddenRead.map((e) => e.name), ['one piece ', 'Unseen Series']);
  });
}
