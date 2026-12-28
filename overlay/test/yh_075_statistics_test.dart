import 'dart:io';
import 'dart:math';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:isar_community/isar.dart';
import 'package:mangayomi/main.dart' as app;
import 'package:mangayomi/models/chapter.dart';
import 'package:mangayomi/models/download.dart';
import 'package:mangayomi/models/history.dart';
import 'package:mangayomi/models/manga.dart';
import 'package:mangayomi/models/settings.dart';
import 'package:mangayomi/models/source.dart';
import 'package:mangayomi/models/track.dart';
import 'package:mangayomi/modules/more/statistics/statistics_provider.dart';

Manga _manga(int id, {required bool fav, required Status status, ItemType type = ItemType.manga}) => Manga(
  id: id,
  source: 's',
  author: '',
  artist: '',
  genre: const [],
  imageUrl: '',
  lang: 'vi',
  link: '/$id',
  name: 'M$id',
  status: status,
  description: '',
  sourceId: 1,
  favorite: fav,
  itemType: type,
);

void main() {
  late Directory dir;
  late Isar db;

  setUpAll(() async => Isar.initializeIsarCore(download: true));
  setUp(() async {
    dir = await Directory.systemTemp.createTemp('yh-075-stats-');
    db = await Isar.open(
      [MangaSchema, ChapterSchema, DownloadSchema, SettingsSchema, SourceSchema, HistorySchema, TrackSchema],
      directory: dir.path,
      name: 'yh_075_stats_test',
    );
    app.isar = db;
  });
  tearDown(() async {
    await db.close(deleteFromDisk: true);
    if (await dir.exists()) await dir.delete(recursive: true);
  });

  test('one pass gives the same figures as counting entry by entry', () async {
    final rnd = Random(75);
    final mangas = <Manga>[];
    final chapters = <Chapter>[];
    // More than 4 x 100 favourites, so several rounds of queries are needed.
    for (var id = 1; id <= 700; id++) {
      mangas.add(
        _manga(
          id,
          fav: id % 7 != 0,
          status: id.isEven ? Status.completed : Status.ongoing,
          type: id % 11 == 0 ? ItemType.novel : ItemType.manga,
        ),
      );
      final n = id % 13 == 0 ? 0 : rnd.nextInt(12);
      final all = rnd.nextInt(3) == 0;
      for (var c = 0; c < n; c++) {
        chapters.add(
          Chapter(
            mangaId: id,
            name: 'c$c',
            isRead: all ? true : [true, false, null][rnd.nextInt(3)],
          ),
        );
      }
    }
    await db.writeTxn(() async {
      await db.mangas.putAll(mangas);
      await db.chapters.putAll(chapters);
    });

    var items = 0, total = 0, read = 0, completed = 0;
    for (final m in mangas) {
      if (m.favorite != true || m.itemType != ItemType.manga) continue;
      items++;
      final own = chapters.where((c) => c.mangaId == m.id);
      total += own.length;
      read += own.where((c) => c.isRead == true).length;
      if (m.status == Status.completed && own.isNotEmpty && own.every((c) => c.isRead == true)) {
        completed++;
      }
    }

    final container = ProviderContainer();
    addTearDown(container.dispose);
    final got = await container.read(getStatisticsProvider(itemType: ItemType.manga).future);
    expect(completed, greaterThan(5));
    expect(
      [got.totalItems, got.totalChapters, got.readChapters, got.completedItems, got.downloadedItems],
      [items, total, read, completed, 0],
    );
  });
}
