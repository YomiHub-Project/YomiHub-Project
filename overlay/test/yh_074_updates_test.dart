import 'dart:io';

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
import 'package:mangayomi/models/update.dart';
import 'package:mangayomi/modules/library/providers/local_directory_resolver.dart';
import 'package:mangayomi/yomihub/library/library_template.dart';
import 'package:mangayomi/yomihub/perf/updates_preload.dart';

Manga _manga(int id, ItemType type) => Manga(
  id: id,
  source: 's',
  author: '',
  artist: '',
  genre: const [],
  imageUrl: '',
  lang: 'vi',
  link: '/$id',
  name: 'M$id',
  status: Status.unknown,
  description: '',
  sourceId: null,
  itemType: type,
);

void main() {
  late Isar db;
  late Directory dir;

  setUpAll(() async {
    await Isar.initializeIsarCore(download: true);
    dir = await Directory.systemTemp.createTemp('yh-074-updates-');
    db = await Isar.open(
      [
        MangaSchema, ChapterSchema, UpdateSchema, DownloadSchema,
        SettingsSchema, SourceSchema, HistorySchema, TrackSchema,
      ],
      directory: dir.path,
      name: 'yh_074_updates',
    );
    app.isar = db;
    await db.writeTxn(() async {
      for (final (mangaId, type, count) in [
        (1, ItemType.manga, 700),
        (2, ItemType.anime, 20),
        (3, ItemType.novel, 20),
      ]) {
        await db.mangas.put(_manga(mangaId, type));
        for (var i = 0; i < count; i++) {
          final c = Chapter(id: mangaId * 10000 + i, mangaId: mangaId, name: 'C$i');
          await db.chapters.put(c);
          final u = Update(mangaId: mangaId, chapterName: 'C$i', date: '${1000 + i}');
          await db.updates.put(u);
          u.chapter.value = c;
          await u.chapter.save();
        }
      }
    });
  });

  tearDownAll(() async {
    await db.close(deleteFromDisk: true);
    await dir.delete(recursive: true);
  });

  Future<List<Update>> rows(int mangaId) =>
      db.updates.filter().mangaIdEqualTo(mangaId).findAll();

  test('ba tab nạp cùng lúc: mỗi tab giữ đủ truyện/phim của mình', () async {
    await Future.wait([
      preloadUpdateChapters(await rows(1), ItemType.manga),
      preloadUpdateChapters(await rows(2), ItemType.anime),
      preloadUpdateChapters(await rows(3), ItemType.novel),
    ]);
    expect(updateTabCache(ItemType.manga).mangas.keys, [1]);
    expect(updateTabCache(ItemType.anime).mangas.keys, [2]);
    expect(updateTabCache(ItemType.novel).mangas.keys, [3]);
  });

  test('chỉ nạp cửa sổ đầu, mới nhất trước, rồi nạp thêm khi cuộn', () async {
    final all = await preloadUpdateChapters(await rows(1), ItemType.manga);
    expect(all.length, 700);
    expect(all.first.date, '1699');
    expect(all.where((u) => u.chapter.isLoaded).length, kUpdateWindowStep);
    await growUpdateWindow(all, ItemType.manga);
    expect(all.where((u) => u.chapter.isLoaded).length, 2 * kUpdateWindowStep);
    await growUpdateWindow(all, ItemType.manga);
    expect(all.every((u) => u.chapter.isLoaded), isTrue);
  });

  test('ngày rỗng hoặc sai xếp cuối', () {
    Update u(String? d) => Update(mangaId: 1, chapterName: 'x', date: d);
    final s = sortUpdatesNewestFirst([u(null), u('5'), u('abc'), u('9')]);
    expect(s.map((e) => e.date).take(2), ['9', '5']);
  });

  test('thư mục đọc được trả null, thư mục không có trả lỗi', () async {
    expect(await directoryListError(dir), isNull);
    expect(await directoryListError(Directory('${dir.path}/khong-co')), isNotNull);
  });

  test('nhận ra đường dẫn thẻ nhớ rời', () {
    expect(removableVolumeRoot('/storage/7563-670C/Truyen'), '/storage/7563-670C');
    expect(removableVolumeRoot('/storage/emulated/0/YomiHub'), isNull);
    expect(removableVolumeRoot('/storage/self/primary'), isNull);
    expect(removableVolumeRoot(r'D:\\Truyen'), isNull);
  });

  test('bề rộng thẻ hàng ngang theo kích thước lưới', () {
    expect(yhRowCardWidth(400, null, fallback: 92), 92);
    expect(yhRowCardWidth(400, 0, fallback: 92), 92);
    expect(yhRowCardWidth(400, 3, fallback: 92), closeTo(118.67, 0.01));
    expect(yhRowCardWidth(400, 7, fallback: 92), 64);
    expect(yhRowCardWidth(1280, 1, fallback: 92), 260);
  });
}
