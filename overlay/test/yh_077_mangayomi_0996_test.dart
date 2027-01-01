import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:mangayomi/models/chapter.dart';
import 'package:mangayomi/models/manga.dart';
import 'package:mangayomi/services/download_manager/delete_after_reading.dart';
import 'package:mangayomi/services/fetch_gate.dart';
import 'package:yomihub_plugin_paper_bookcase/yomihub_plugin_paper_bookcase.dart';

Chapter _chapter(int id) =>
    Chapter(id: id, mangaId: 1, name: 'Chapter $id')..manga.value = Manga(
      source: 's',
      author: '',
      artist: '',
      genre: const [],
      imageUrl: '',
      lang: 'vi',
      link: '',
      name: 'm',
      status: Status.ongoing,
      description: '',
    );

void main() {
  test('a read chapter keeps its files until the reader closes', () async {
    final gone = <int>[];
    PendingDownloadDeletions.add(_chapter(1));
    PendingDownloadDeletions.add(_chapter(2));
    PendingDownloadDeletions.add(_chapter(1));
    expect(PendingDownloadDeletions.chapters.map((c) => c.id), [1, 2]);
    await PendingDownloadDeletions.flush((c) async {
      if (c.id == 1) throw const FileSystemException('locked');
      gone.add(c.id!);
    });
    expect(gone, [2], reason: 'one failure must not keep the others');
    expect(PendingDownloadDeletions.chapters, isEmpty);
  });

  test('the migrate screen shares the gate: never more than three', () async {
    final gate = FetchGate(3);
    var most = 0, now = 0;
    await Future.wait([
      for (var i = 0; i < 12; i++)
        () async {
          await gate.acquire();
          now++;
          if (now > most) most = now;
          await Future<void>.delayed(const Duration(milliseconds: 2));
          now--;
          gate.release();
        }(),
    ]);
    expect(most, 3);
  });

  test('the bookshelf plugin never imports the app', () {
    final files = Directory('packages/yomihub_plugin_paper_bookcase/lib')
        .listSync(recursive: true)
        .whereType<File>()
        .where((f) => f.path.endsWith('.dart'))
        .toList();
    expect(files.length, greaterThan(12));
    for (final f in files) {
      expect(
        RegExp(r"^import 'package:mangayomi/", multiLine: true)
            .hasMatch(f.readAsStringSync()),
        isFalse,
        reason: f.path,
      );
    }
  });

  test('the bookshelf keeps its data box and route', () {
    expect(BookshelfStore.boxName, 'yomihub_bookshelf');
    expect(BookshelfStore.route, '/bookshelf');
  });
}
