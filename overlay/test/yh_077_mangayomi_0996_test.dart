import 'package:mangayomi/yomihub/playbooks/playbooks_host_wiring.dart';
import 'package:yomihub_plugin_play_books/yomihub_plugin_play_books.dart';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:mangayomi/models/chapter.dart';
import 'package:mangayomi/models/manga.dart';
import 'package:mangayomi/modules/manga/download/providers/download_gate.dart';
import 'package:mangayomi/services/download_manager/delete_after_reading.dart';
import 'package:mangayomi/services/fetch_gate.dart';
import 'package:yomihub_plugin_paper_bookcase/yomihub_plugin_paper_bookcase.dart';

Chapter _chapter(int id) =>
    Chapter(id: id, mangaId: 1, name: 'Chapter $id')..manga.value = Manga(
      source: 's',
      sourceId: 1,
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

  test('a paused queue starts nothing until it is resumed', () async {
    final gate = DownloadGate.instance;
    gate.setPaused(true);
    var started = false;
    final wait = gate
        .acquire(id: 7, sourceKey: 'a', maxConcurrent: 2, delaySeconds: 0)
        .then((_) => started = true);
    await Future<void>.delayed(const Duration(milliseconds: 20));
    expect(started, isFalse);
    gate.setPaused(false);
    await wait;
    expect(started, isTrue);
    gate.release('a');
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

  test('the Play Books plugin knows whether this is a TV', () {
    // 0.7.7: the first version of the wiring asked itself and never returned.
    configureYomiPlayBooksHost();
    expect(PlayBooksHostRegistry.current.isTv, isFalse);
    expect(YomiPlayBooks.enabled, isTrue);
  });
}
