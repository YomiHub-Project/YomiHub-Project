import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:hive/hive.dart';
import 'package:isar_community/isar.dart';
import 'package:mangayomi/main.dart' as app;
import 'package:mangayomi/models/chapter.dart';
import 'package:mangayomi/models/manga.dart';
import 'package:mangayomi/models/source.dart';
import 'package:mangayomi/yomihub/library/source_attribution.dart';

Manga _m(int id, String name, String source, {String link = '', String lang = '', bool local = false}) =>
    Manga(
      id: id, name: name, source: source, lang: lang, link: link, favorite: true,
      isLocalArchive: local, itemType: ItemType.manga, author: '', artist: '', genre: [],
      imageUrl: '', status: Status.unknown, description: '', sourceId: local ? null : 900 + id,
    );

void main() {
  test('bộ cục bộ vẫn gắn đúng tiện ích theo thư mục và theo tên', () async {
    await Isar.initializeIsarCore(download: true);
    final dir = await Directory.systemTemp.createTemp('yh_074_origin');
    Hive.init(dir.path);
    final db = app.isar = await Isar.open(
      [MangaSchema, ChapterSchema, SourceSchema],
      directory: dir.path,
      name: 'origin',
      inspector: false,
    );
    addTearDown(() async {
      await db.close(deleteFromDisk: true);
      await Hive.close();
      await dir.delete(recursive: true);
    });
    await db.writeTxn(() async {
      await db.sources.putAll([
        Source(id: 1, name: 'MangaDex', lang: 'en', itemType: ItemType.manga, isAdded: true),
        Source(id: 2, name: 'MangaDex', lang: 'vi', itemType: ItemType.manga, isAdded: true),
      ]);
      await db.mangas.put(_m(1, 'One Piece', 'Nguồn A', lang: 'vi'));
    });
    expect(await YomiSourceAttribution.refresh(), 0);

    await db.writeTxn(() => db.mangas.putAll([
      _m(10, 'Theo thư mục', 'local', link: 'local/MangaDex (VI)/Theo thư mục', local: true),
      _m(11, 'one-piece', 'local', link: 'local/khác/one-piece', local: true),
      _m(12, 'Không rõ', 'local', link: 'local/khác/Không rõ', local: true),
    ]));
    expect(await YomiSourceAttribution.refresh(), 2);
    Future<YomiOrigin?> of(int id) async => YomiSourceAttribution.of((await db.mangas.get(id))!);
    expect((await of(10))!.sourceId, 2);
    expect((await of(11))!.label, 'Nguồn A · VI');
    expect((await of(11))!.sourceId, 901);
    expect(await of(12), isNull);
  });
}
