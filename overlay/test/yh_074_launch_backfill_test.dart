import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:isar_community/isar.dart';
import 'package:mangayomi/main.dart' as app;
import 'package:mangayomi/models/category.dart';
import 'package:mangayomi/models/chapter.dart';
import 'package:mangayomi/models/history.dart';
import 'package:mangayomi/models/manga.dart';
import 'package:mangayomi/models/track.dart';
import 'package:mangayomi/models/update.dart';
import 'package:mangayomi/utils/client_id.dart';
import 'package:mangayomi/yomihub/notify/notification_center.dart';

void main() {
  test('gán clientId cho mọi dòng còn thiếu, giữ mã đã có, qua nhiều đợt', () async {
    await Isar.initializeIsarCore(download: true);
    final dir = await Directory.systemTemp.createTemp('yh_074_backfill');
    final db = app.isar = await Isar.open(
      [CategorySchema, MangaSchema, ChapterSchema, TrackSchema, HistorySchema, UpdateSchema],
      directory: dir.path,
      name: 'backfill',
      inspector: false,
    );
    addTearDown(() async {
      await db.close(deleteFromDisk: true);
      await dir.delete(recursive: true);
    });
    await db.writeTxn(() async {
      await db.chapters.putAll([
        for (var i = 1; i <= 1201; i++)
          Chapter(id: i, name: 'C$i', mangaId: 1, url: 'u$i', clientId: i == 7 ? 77 : null),
      ]);
      await db.historys.put(History(mangaId: 1, date: '1', itemType: ItemType.manga, chapterId: 1));
    });

    await backfillMissingClientIds();

    final chapters = await db.chapters.where().findAll();
    expect(chapters, hasLength(1201));
    expect(chapters.where((c) => c.clientId == null), isEmpty);
    expect(chapters.map((c) => c.clientId).toSet(), hasLength(1201));
    expect(chapters.firstWhere((c) => c.id == 7).clientId, 77);
    expect((await db.historys.where().findFirst())!.clientId, isNotNull);

    final before = chapters.map((c) => c.clientId).toList();
    await backfillMissingClientIds();
    expect((await db.chapters.where().findAll()).map((c) => c.clientId).toList(), before);
  });

  test('tiến độ cập nhật thư viện chỉ chiếm một dòng trong Thông báo', () {
    YhNotificationCenter.resetForTest();
    addTearDown(YhNotificationCenter.resetForTest);
    YhNotificationCenter.add('Có bản mới');
    for (var i = 0; i <= 4377; i++) {
      YhNotificationCenter.add('Đang cập nhật ($i / 4377)', slot: 'library-update');
      if (i == 100) YhNotificationCenter.add('Lỗi khác');
    }
    expect(YhNotificationCenter.items.map((n) => n.text), [
      'Đang cập nhật (4377 / 4377)',
      'Lỗi khác',
      'Có bản mới',
    ]);
    expect(YhNotificationCenter.unread.value, 3);
  });
}
