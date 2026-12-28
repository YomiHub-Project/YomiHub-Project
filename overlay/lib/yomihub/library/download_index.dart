import 'dart:async';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:isar_community/isar.dart';
import 'package:mangayomi/main.dart';
import 'package:mangayomi/models/chapter.dart';
import 'package:mangayomi/models/download.dart';
import 'package:mangayomi/models/manga.dart';
import 'package:mangayomi/providers/storage_provider.dart';
import 'package:mangayomi/repositories/chapter_repository.dart';
import 'package:mangayomi/repositories/db_write_queue.dart';
import 'package:mangayomi/repositories/download_repository.dart';
import 'package:mangayomi/services/downloaded_chapter.dart';
import 'package:mangayomi/utils/downloaded_page_file.dart';
import 'package:mangayomi/utils/extensions/string_extensions.dart';
import 'package:mangayomi/utils/log/logger.dart';
import 'package:mangayomi/yomihub/prefs/yomi_prefs.dart';
import 'package:path/path.dart' as p;

/// Result of one indexing pass.
class DownloadIndexResult {
  final int files;
  final int added;
  final int removed;
  final Duration took;

  /// The folder that was scanned.
  final String folder;
  DownloadIndexResult(this.files, this.added, this.removed, this.took, this.folder);
}

/// YomiHub 0.1.8: download index (Data & storage › "Lập chỉ mục tải xuống",
/// on by default).
///
/// Like Mihon / Aniyomi's DownloadCache and Kotatsu's local index: the
/// download folder is scanned once (one directory listing per title, not one
/// file check per chapter) and compared with the download records, so that
///  * chapters / episodes whose files are on disk but unknown to the app
///    (copied from another phone or PC, restored backup, reinstall, files
///    of Mihon/Aniyomi/Mangayomi moved into the YomiHub folder) show as
///    downloaded and open offline;
///  * records whose files were deleted outside the app are cleared, so
///    "Downloaded" filters and badges stay right.
/// Runs after start-up (at most every 6 h) and from the settings button.
/// The chosen folder on another drive: a USB disk or a new partition table
/// changes "E:" to "D:" and every download was gone (0.7.5). Null when the
/// folder is still there or on no other drive.
String? yhMovedDrive(String path, {bool Function(String)? exists, bool? windows}) {
  if (!(windows ?? Platform.isWindows)) return null;
  if (!RegExp(r'^[A-Za-z]:[\\/].').hasMatch(path)) return null;
  final there = exists ?? (d) => Directory(d).existsSync();
  if (there(path)) return null;
  for (var c = 0x43; c <= 0x5A; c++) {
    final other = String.fromCharCode(c) + path.substring(1);
    if (other[0] != path[0].toUpperCase() && there(other)) return other;
  }
  return null;
}

/// A file or folder name as the disk gives it back. Windows drops the dots and
/// spaces at the end of a folder name and ignores the case, so "Hết rồi..."
/// is stored as "Hết rồi" and never matched the chapter (0.7.5).
String yhDiskName(String name, {bool? windows}) {
  final n = name.trim();
  if (!(windows ?? Platform.isWindows)) return n;
  return n.replaceFirst(RegExp(r'[. ]+$'), '').toLowerCase();
}

/// Every name the downloader may have given to a chapter: the page folder has
/// the group in front and "_" for forbidden characters, the .cbz has spaces.
Set<String> yhChapterDiskNames(String name, String? scanlator, {bool? windows}) {
  final scan = scanlator?.isNotEmpty ?? false
      ? '${scanlator!.replaceForbiddenCharacters('_')}_'
      : '';
  return {
    // Trimmed before the group goes in front, as the downloader does.
    yhDiskName(scan + name.replaceForbiddenCharacters('_').trim(), windows: windows),
    yhDiskName(name.replaceForbiddenCharacters('_'), windows: windows),
    yhDiskName(name.replaceForbiddenCharacters(' '), windows: windows),
  }..remove('');
}

class YomiDownloadIndex {
  YomiDownloadIndex._();

  /// True while a pass is running (the settings page shows it).
  static final running = ValueNotifier<bool>(false);
  static Future<DownloadIndexResult?>? _current;

  static bool get enabled => YomiPrefs.downloadIndexing;
  static int get lastRun => YomiPrefs.get<int>('downloadIndexAt', 0);
  static int get lastFiles => YomiPrefs.get<int>('downloadIndexFiles', 0);

  static const _media = {
    '.cbz', '.zip', '.mp4', '.mkv', '.webm', '.ts', '.m4v', '.avi', '.mov', '.flv', '.wmv', '.html', '.epub',
  };

  /// Key of titles stored without a type folder (Mihon, Aniyomi).
  static const flat = '*';

  static String _typeFolder(ItemType t) => switch (t) {
        ItemType.manga => 'Manga',
        ItemType.anime => 'Anime',
        ItemType.novel => 'Novel',
      };

  /// Background pass after start-up.
  static Future<void> runIfDue() async {
    if (!enabled) return;
    if (DateTime.now().millisecondsSinceEpoch - lastRun < const Duration(hours: 6).inMilliseconds) return;
    await run();
  }

  /// One pass at a time. A second caller gets the result of the running one
  /// (0.7.5: it got null, shown as a failure with nothing in the log).
  static Future<DownloadIndexResult?> run() {
    return _current ??= _run().whenComplete(() {
      _current = null;
      running.value = false;
    });
  }

  /// "<type>/<source (LANG)>/<title>" → name on disk → path of the folder or
  /// media file, or '' for any other file: that is no download, but a record
  /// with that name is not cleared either. [unreadable] gets the folders that
  /// could not be listed.
  @visibleForTesting
  static Future<Map<String, Map<String, String>>> scan(
    Directory downloads,
    List<String> unreadable, {
    bool? windows,
  }) async {
    Future<List<FileSystemEntity>> list(Directory d) async {
      try {
        return await d.list(followLinks: false).toList();
      } on FileSystemException catch (e) {
        unreadable.add('${d.path}: ${e.osError?.message ?? e.message}');
        return const [];
      }
    }

    final index = <String, Map<String, String>>{};
    if (!await downloads.exists()) return index;
    Future<void> source(String type, Directory src) async {
      for (final title in (await list(src)).whereType<Directory>()) {
        final names = index.putIfAbsent(
          '$type/${yhDiskName(p.basename(src.path), windows: windows)}/${yhDiskName(p.basename(title.path), windows: windows)}',
          () => {},
        );
        for (final e in await list(title)) {
          final base = p.basename(e.path);
          if (e is Directory) {
            // "Chapter 1.mp4_subtitles" and the parts of a running download
            // ("Chapter 1_tmp" with Mihon).
            if (base.startsWith('.') || base.endsWith('_subtitles') || base.endsWith('_tmp')) continue;
            final key = yhDiskName(base, windows: windows);
            if (names[key]?.isEmpty ?? true) names[key] = e.path;
          } else {
            final key = yhDiskName(p.basenameWithoutExtension(base), windows: windows);
            if (_media.contains(p.extension(base).toLowerCase())) {
              names[key] = e.path;
            } else {
              names.putIfAbsent(key, () => '');
            }
          }
        }
      }
    }

    final types = {for (final t in ItemType.values) _typeFolder(t)};
    for (final dir in (await list(downloads)).whereType<Directory>()) {
      final name = p.basename(dir.path);
      if (types.contains(name)) {
        for (final src in (await list(dir)).whereType<Directory>()) {
          await source(name, src);
        }
      } else if (name.endsWith(')')) {
        // "<source> (LANG)" right here: the folder of Mihon / Aniyomi.
        await source(flat, dir);
      }
    }
    return index;
  }

  static Future<DownloadIndexResult?> _run() async {
    running.value = true;
    final sw = Stopwatch()..start();
    var added = 0, removed = 0;
    try {
      final root = await StorageProvider().getDirectory();
      if (root == null) {
        AppLogger.log('Download index: no download folder', logLevel: LogLevel.warning);
        return null;
      }
      final unreadable = <String>[];
      final index = <String, Map<String, String>>{};
      for (final dir in await StorageProvider().getDownloadRoots()) {
        for (final MapEntry(:key, :value) in (await scan(dir, unreadable)).entries) {
          (index[key] ??= {}).addAll(value);
        }
      }
      // Counted per type: one comic on disk says nothing about films on a card
      // that is not mounted.
      final perType = <String, int>{};
      for (final MapEntry(:key, value: names) in index.entries) {
        final type = key.split('/').first;
        perType[type] = (perType[type] ?? 0) + names.values.where((v) => v.isNotEmpty).length;
      }
      final files = perType.values.fold<int>(0, (a, b) => a + b);
      if (unreadable.isNotEmpty) {
        AppLogger.log(
          'Download index: ${unreadable.length} folders could not be read, e.g. ${unreadable.first}',
          logLevel: LogLevel.warning,
        );
      }
      // Titles worth reading: those with a folder on disk or a record. 0.7.5:
      // the chapters of every library title were read, each time through the
      // whole chapter table and on the UI thread. With thousands of titles the
      // app froze and the pass never came to an end.
      final recorded = await downloadRepository.getAllAsync();
      final recordedIds = {for (final d in recorded) d.id!: d};
      final recordedTitles = <int>{
        for (final c in await isar.chapters.getAll(recordedIds.keys.toList()))
          if (c?.mangaId != null) c!.mangaId!,
      };
      final titles = <int, Manga>{
        for (final m in await isar.mangas.filter().favoriteEqualTo(true).findAll()) m.id!: m,
      };
      final others = recordedTitles.where((id) => !titles.containsKey(id)).toList();
      for (final m in await isar.mangas.getAll(others)) {
        if (m != null) titles[m.id!] = m;
      }
      final toAdd = <Chapter>[];
      final toRemove = <int>[];
      final pause = Stopwatch()..start();
      for (final MapEntry(key: mid, value: m) in titles.entries) {
        if (m.name == null || m.source == null || (m.isLocalArchive ?? false)) continue;
        final title =
            '${yhDiskName('${m.source} (${(m.lang ?? '').toUpperCase()})')}/${yhDiskName(m.name!.replaceForbiddenCharacters('_'))}';
        final own = index['${_typeFolder(m.itemType)}/$title'];
        final other = index['$flat/$title'];
        final names = own == null || other == null ? own ?? other : {...other, ...own};
        if (names == null && !recordedTitles.contains(mid)) continue;
        for (final c in await chapterRepository.getAllByMangaIdAsync(mid)) {
          // Let the interface draw. Counted in time: a 2 ms wait lasts about
          // 15 ms on Windows.
          if (pause.elapsedMilliseconds > 8) {
            await Future.delayed(Duration.zero);
            pause.reset();
          }
          if (c.id == null || c.name == null) continue;
          final rec = recordedIds[c.id!];
          if (names == null && rec == null) continue;
          final hits = names == null
              ? const <String>[]
              : [
                  for (final n in yhChapterDiskNames(c.name!, c.scanlator))
                    if (names[n] case final path?) path,
                ];
          if (hits.isNotEmpty) {
            if (rec?.isDownload == true || rec?.isStartDownload == true) continue;
            // A folder of a download that was cut short stays unfinished: its
            // record says so. A file is written whole.
            for (final path in hits) {
              if (path.isEmpty || !await _holdsDownload(path, folders: rec == null)) continue;
              toAdd.add(c);
              break;
            }
          } else if ((perType[_typeFolder(m.itemType)] ?? 0) > 0 &&
              unreadable.isEmpty &&
              rec?.isDownload == true) {
            if (await findDownloadedChapter(c) == null) toRemove.add(c.id!);
          }
        }
      }
      // YomiHub 0.2.1: an empty or unreadable download folder (storage
      // permission not granted yet, SD card / OneDrive folder not mounted,
      // download location changed) must not wipe every "downloaded" mark.
      // Records are only cleared when the folder really holds downloads.
      if (files == 0 && recorded.any((d) => d.isDownload == true)) {
        AppLogger.log(
          'Download index: ${root.path} is empty or unreadable – kept the records',
          logLevel: LogLevel.warning,
        );
      }
      if (toAdd.isNotEmpty || toRemove.isNotEmpty) {
        await isar.writeTxnQ(() async {
          for (final c in toAdd) {
            // The pass takes a while: a download started meanwhile goes first.
            if ((await isar.downloads.get(c.id!))?.isStartDownload ?? false) continue;
            final d = Download(
              id: c.id,
              succeeded: 1,
              failed: 0,
              total: 1,
              isDownload: true,
              isStartDownload: false,
            )..chapter.value = c;
            await isar.downloads.put(d);
            await d.chapter.save();
          }
          await isar.downloads.deleteAll(toRemove);
        });
      }
      added = toAdd.length;
      removed = toRemove.length;
      await YomiPrefs.set('downloadIndexAt', DateTime.now().millisecondsSinceEpoch);
      await YomiPrefs.set('downloadIndexFiles', files);
      AppLogger.log(
        'Download index: $files on disk, +$added, -$removed, ${sw.elapsedMilliseconds} ms',
        logLevel: LogLevel.info,
      );
      return DownloadIndexResult(files, added, removed, sw.elapsed, root.path);
    } catch (e, st) {
      AppLogger.log('Download index failed: $e\n$st', logLevel: LogLevel.error);
      return null;
    }
  }

  /// Whether [path] is a file with content, or (with [folders]) a folder that
  /// holds at least one page. "Thumbs.db" or an empty file is not a download.
  static Future<bool> _holdsDownload(String path, {required bool folders}) async {
    Future<bool> filled(File f) async => await f.length() > 0;
    try {
      if (!await FileSystemEntity.isDirectory(path)) return await filled(File(path));
      if (!folders) return false;
      await for (final e in Directory(path).list(followLinks: false)) {
        if (e is! File) continue;
        final ext = p.extension(e.path).toLowerCase();
        if ((isRecognizedImageFile(e.path) || _media.contains(ext)) && await filled(e)) return true;
      }
      return false;
    } on FileSystemException {
      return false;
    }
  }

  @visibleForTesting
  static Future<bool> holdsDownload(String path, {bool folders = true}) =>
      _holdsDownload(path, folders: folders);
}
