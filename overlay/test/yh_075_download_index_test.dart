import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:mangayomi/yomihub/library/download_index.dart';
import 'package:path/path.dart' as p;

void main() {
  test('Windows names: no dots or spaces at the end, no case', () {
    expect(yhDiskName('Hết rồi... ', windows: true), 'hết rồi');
    expect(yhDiskName('Chapter 1.5', windows: true), 'chapter 1.5');
    expect(yhDiskName('Hết rồi...', windows: false), 'Hết rồi...');
  });

  test('a chapter is found as page folder and as .cbz', () {
    final names = yhChapterDiskNames('Chap 3: End?', 'Nhóm A', windows: true);
    expect(names, contains('nhóm a_chap 3_ end_'));
    expect(names, contains(yhDiskName('Chap 3  End ', windows: true)));
    expect(yhChapterDiskNames('...', null, windows: true), isEmpty);
    expect(yhChapterDiskNames(' Chap 1', 'Nhóm A', windows: true), contains('nhóm a_chap 1'));
  });

  test('scan lists titles, page folders and archives', () async {
    final root = await Directory.systemTemp.createTemp('yh_index');
    addTearDown(() => root.delete(recursive: true));
    final title = Directory(p.join(root.path, 'Manga', 'MangaDex (VI)', 'Bộ A'));
    await Directory(p.join(title.path, 'Chương 1')).create(recursive: true);
    await File(p.join(title.path, 'Chương 2.cbz')).writeAsString('x');
    await File(p.join(title.path, 'cover.jpg')).writeAsString('x');
    final bad = <String>[];
    final index = await YomiDownloadIndex.scan(root, bad, windows: true);
    expect(bad, isEmpty);
    expect(index.keys, ['Manga/mangadex (vi)/bộ a']);
    final names = index.values.single;
    expect(names.keys, unorderedEquals(['chương 1', 'chương 2', 'cover']));
    expect(p.basename(names['chương 2']!), 'Chương 2.cbz');
    expect(names['cover'], ''); // not a download, but not "gone" either
    expect(p.basename(names['chương 1']!), 'Chương 1');
  });

  test('only a folder with a real page or a filled file is a download', () async {
    final root = await Directory.systemTemp.createTemp('yh_index');
    addTearDown(() => root.delete(recursive: true));
    final dir = await Directory(p.join(root.path, 'Chương 1')).create();
    await File(p.join(dir.path, 'Thumbs.db')).writeAsString('x');
    await File(p.join(dir.path, '001.jpg')).writeAsString('');
    expect(await YomiDownloadIndex.holdsDownload(dir.path), isFalse);
    await File(p.join(dir.path, '002.jpg')).writeAsString('x');
    expect(await YomiDownloadIndex.holdsDownload(dir.path), isTrue);
    expect(await YomiDownloadIndex.holdsDownload(dir.path, folders: false), isFalse);
    final cbz = File(p.join(root.path, 'a.cbz'));
    await cbz.writeAsString('');
    expect(await YomiDownloadIndex.holdsDownload(cbz.path), isFalse);
    await cbz.writeAsString('x');
    expect(await YomiDownloadIndex.holdsDownload(cbz.path, folders: false), isTrue);
  });

  test('a missing download folder is empty, not an error', () async {
    final bad = <String>[];
    final gone = Directory(p.join(Directory.systemTemp.path, 'yh_khong_co_075'));
    expect(await YomiDownloadIndex.scan(gone, bad), isEmpty);
    expect(bad, isEmpty);
  });
}
