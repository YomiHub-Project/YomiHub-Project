import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:mangayomi/services/downloaded_chapter.dart';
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

  test('the folder of Mihon has no type folder', () async {
    final root = await Directory.systemTemp.createTemp('yh_index');
    addTearDown(() => root.delete(recursive: true));
    final title = await Directory(p.join(root.path, 'CBHentai (VI)', 'Bộ_ B')).create(recursive: true);
    await File(p.join(title.path, 'Nhóm A_Chap 1.cbz')).writeAsString('x');
    await Directory(p.join(title.path, 'Oneshot_tmp')).create();
    await Directory(p.join(root.path, 'linh tinh', 'x')).create(recursive: true);
    final index = await YomiDownloadIndex.scan(root, [], windows: true);
    expect(index.keys, ['${YomiDownloadIndex.flat}/cbhentai (vi)/bộ_ b']);
    // What is indexed must also open in the reader.
    expect(yhChapterDiskNames('Chap 1', 'Nhóm A', windows: true), contains(index.values.single.keys.single));
    expect(findChapterArchive(title, 'Chap 1', folderName: 'Nhóm A_Chap 1'), isNotNull);
    expect(findChapterArchive(title, 'Chap 2', folderName: 'Nhóm A_Chap 2'), isNull);
  });

  test('the same folder under another drive letter is offered', () {
    bool on(String d) => d == r'D:\Backup\Apps';
    expect(yhMovedDrive(r'E:\Backup\Apps', exists: on, windows: true), r'D:\Backup\Apps');
    expect(yhMovedDrive(r'D:\Backup\Apps', exists: on, windows: true), isNull);
    expect(yhMovedDrive(r'E:\Khac', exists: on, windows: true), isNull);
    expect(yhMovedDrive(r'E:\', exists: (_) => true, windows: true), isNull);
    expect(yhMovedDrive('/storage/7563-670C', exists: on, windows: false), isNull);
  });

  test('a missing download folder is empty, not an error', () async {
    final bad = <String>[];
    final gone = Directory(p.join(Directory.systemTemp.path, 'yh_khong_co_075'));
    expect(await YomiDownloadIndex.scan(gone, bad), isEmpty);
    expect(bad, isEmpty);
  });
}
