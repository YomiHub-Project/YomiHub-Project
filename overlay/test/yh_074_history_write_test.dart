import 'dart:async';
import 'dart:io';
import 'dart:isolate';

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
import 'package:mangayomi/repositories/history_repository.dart';

const _name = 'yh_074_history';
const _hold = Duration(milliseconds: 1500);

final _schemas = [
  MangaSchema, ChapterSchema, DownloadSchema, SettingsSchema,
  SourceSchema, HistorySchema, TrackSchema,
];

/// Holds the database write lock from another isolate, as a library update does.
Future<void> _holdLock((String, SendPort) args) async {
  await Isar.initializeIsarCore(download: true);
  final db = await Isar.open(_schemas, directory: args.$1, name: _name);
  await db.writeTxn(() async {
    await db.chapters.put(Chapter(id: 99, mangaId: 9, name: 'khóa'));
    args.$2.send('locked');
    await Future<void>.delayed(_hold);
  });
  await db.close();
  args.$2.send('done');
}

void main() {
  test('lưu lịch sử không chặn luồng giao diện khi isolate khác đang ghi', () async {
    await Isar.initializeIsarCore(download: true);
    final dir = await Directory.systemTemp.createTemp('yh-074-history-');
    final db = await Isar.open(_schemas, directory: dir.path, name: _name);
    app.isar = db;
    final chapter = Chapter(id: 1, mangaId: 1, name: 'Tập 1');
    await db.writeTxn(() => db.chapters.put(chapter));

    final port = ReceivePort();
    final events = StreamIterator(port);
    await Isolate.spawn(_holdLock, (dir.path, port.sendPort));
    await events.moveNext();
    expect(events.current, 'locked');

    var longestGap = 0;
    final sw = Stopwatch()..start();
    var last = 0;
    final beat = Timer.periodic(const Duration(milliseconds: 20), (_) {
      final now = sw.elapsedMilliseconds;
      if (now - last > longestGap) longestGap = now - last;
      last = now;
    });
    await historyRepository.save(
      History(
        mangaId: 1,
        date: '1',
        itemType: ItemType.anime,
        chapterId: 1,
      )..chapter.value = chapter,
    );
    await Future<void>.delayed(const Duration(milliseconds: 60));
    beat.cancel();

    final saved = await db.historys.where().findFirst();
    await saved!.chapter.load();
    expect(saved.chapter.value?.id, 1);
    expect(saved.updatedAt, greaterThan(0));
    // ignore: avoid_print
    print('Khoảng đứng dài nhất của luồng giao diện: $longestGap ms');
    expect(longestGap, lessThan(500));

    await events.moveNext();
    port.close();
    await db.close(deleteFromDisk: true);
    await dir.delete(recursive: true);
  });
}
