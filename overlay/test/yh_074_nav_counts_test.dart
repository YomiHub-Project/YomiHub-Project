import 'dart:async';
import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:isar_community/isar.dart';
import 'package:mangayomi/main.dart' as app;
import 'package:mangayomi/models/chapter.dart';
import 'package:mangayomi/models/history.dart';
import 'package:mangayomi/models/manga.dart';
import 'package:mangayomi/models/source.dart';
import 'package:mangayomi/models/update.dart';
import 'package:mangayomi/utils/utils.dart';
import 'package:mangayomi/yomihub/perf/nav_counts.dart';

Source _s(
  int id, {
  String name = 'S',
  String lang = 'vi',
  ItemType type = ItemType.manga,
  String latest = '1.0.0',
  bool added = true,
  bool active = true,
  bool obsolete = false,
  String? code = 'mã',
}) => Source(
  id: id, name: name, lang: lang, itemType: type, version: '1.0.0', versionLast: latest,
  isAdded: added, isActive: active, isObsolete: obsolete, sourceCode: code,
);

void main() {
  late Isar db;
  late Directory dir;

  setUpAll(() async {
    await Isar.initializeIsarCore(download: true);
    dir = await Directory.systemTemp.createTemp('yh_074_counts');
    db = app.isar = await Isar.open(
      [SourceSchema, MangaSchema, ChapterSchema, HistorySchema, UpdateSchema],
      directory: dir.path,
      name: 'counts',
      inspector: false,
    );
  });
  tearDownAll(() async {
    await db.close(deleteFromDisk: true);
    await dir.delete(recursive: true);
  });
  setUp(() => db.writeTxn(() => db.clear()));

  test('đếm tiện ích có bản mới theo loại, bỏ loại chưa cài, tắt, lỗi thời', () async {
    await db.writeTxn(() => db.sources.putAll([
      _s(1, latest: '1.1.0'),
      _s(2),
      _s(3, latest: '2.0.0', type: ItemType.anime),
      _s(4, latest: '2.0.0', added: false),
      _s(5, latest: '2.0.0', active: false),
      _s(6, latest: '2.0.0', obsolete: true),
    ]));
    expect(await countExtensionUpdates(), {
      ItemType.manga: 1, ItemType.anime: 1, ItemType.novel: 0,
    });
  });

  test('nhiều lần ghi liên tiếp chỉ đếm lại vài lần, số cuối đúng', () async {
    await db.writeTxn(() => db.sources.putAll([for (var i = 1; i <= 60; i++) _s(i)]));
    final container = ProviderContainer();
    addTearDown(container.dispose);
    final seen = <int>[];
    container.listen(extensionUpdateCountsProvider, (_, next) {
      final v = next.value;
      if (v != null) seen.add(v[ItemType.manga]!);
    });
    await Future<void>.delayed(const Duration(milliseconds: 100));
    for (var i = 1; i <= 60; i++) {
      await db.writeTxn(() => db.sources.put(_s(i, latest: '1.1.0')));
    }
    await Future<void>.delayed(const Duration(milliseconds: 1300));
    expect(seen.last, 60);
    expect(seen.length, lessThanOrEqualTo(4));
  });

  test('đếm cập nhật chưa đọc, bỏ loại đang ẩn', () async {
    await db.writeTxn(() async {
      for (final (id, type, read) in [
        (1, ItemType.manga, false),
        (2, ItemType.anime, false),
        (3, ItemType.anime, true),
      ]) {
        final m = Manga(
          id: id, name: 'M$id', source: 's', lang: 'vi', link: '', author: '', artist: '',
          genre: [], imageUrl: '', status: Status.unknown, description: '', itemType: type, sourceId: 1,
        );
        await db.mangas.put(m);
        final c = Chapter(id: id, name: 'C', mangaId: id, url: '', isRead: read)..manga.value = m;
        await db.chapters.put(c);
        await c.manga.save();
        final u = Update(mangaId: id, chapterName: 'C', date: '1')..chapter.value = c;
        await db.updates.put(u);
        await u.chapter.save();
      }
    });
    Future<int> count(HiddenTypes hidden) async {
      final container = ProviderContainer();
      addTearDown(container.dispose);
      final done = Completer<int>();
      container.listen(unreadUpdateCountProvider(hidden), (_, next) {
        if (next.hasValue && !done.isCompleted) done.complete(next.value);
      });
      return done.future.timeout(const Duration(seconds: 5));
    }

    expect(await count((manga: false, anime: false, novel: false)), 2);
    expect(await count((manga: true, anime: false, novel: false)), 1);
    expect(await count((manga: true, anime: true, novel: false)), 0);
  });

  test('getSource: theo id, không có thì theo tên và ngôn ngữ', () async {
    await db.writeTxn(() => db.sources.putAll([
      _s(1, name: 'MangaDex', lang: 'en'),
      _s(2, name: 'MangaDex', lang: 'vi'),
      _s(3, name: 'Tắt', active: false),
      _s(4, name: 'Không mã', code: null),
    ]));
    expect(getSource('en', 'khác tên', 2)!.id, 2);
    expect(getSource('vi', 'mangadex', 999)!.id, 2);
    expect(getSource('en', 'MANGADEX', null)!.id, 1);
    expect(getSource('fr', 'MangaDex', null), isNull);
    expect(getSource('vi', 'Tắt', 3)!.id, 3);
    expect(getSource('vi', 'Tắt', 3, installedOnly: true), isNull);
    expect(getSource('vi', 'Không mã', 4), isNull);
  });
}
