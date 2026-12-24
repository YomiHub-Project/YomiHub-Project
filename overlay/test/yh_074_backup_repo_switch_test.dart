import 'dart:convert';
import 'dart:io';

import 'package:archive/archive_io.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hive/hive.dart';
import 'package:isar_community/isar.dart';
import 'package:mangayomi/eval/model/source_preference.dart';
import 'package:mangayomi/main.dart' as app;
import 'package:mangayomi/models/backup_password_fallback.dart';
import 'package:mangayomi/models/category.dart';
import 'package:mangayomi/models/changed.dart';
import 'package:mangayomi/models/chapter.dart';
import 'package:mangayomi/models/custom_button.dart';
import 'package:mangayomi/models/download.dart';
import 'package:mangayomi/models/history.dart';
import 'package:mangayomi/models/manga.dart';
import 'package:mangayomi/models/settings.dart';
import 'package:mangayomi/models/source.dart';
import 'package:mangayomi/models/sync_preference.dart';
import 'package:mangayomi/models/track.dart';
import 'package:mangayomi/models/track_preference.dart';
import 'package:mangayomi/models/update.dart';
import 'package:mangayomi/modules/more/data_and_storage/providers/backup.dart';
import 'package:mangayomi/modules/more/data_and_storage/providers/restore.dart';
import 'package:mangayomi/repositories/settings_repository.dart';
import 'package:mangayomi/yomihub/prefs/yomi_hive.dart';
import 'package:mangayomi/yomihub/prefs/yomi_prefs.dart';

/// 0.7.4: công tắc sao lưu riêng cho kho tiện ích và nhóm tiện ích đã hợp
/// nhất – sao lưu ra tệp thật, khôi phục lại vào cơ sở dữ liệu thật.
const _repoA = 'https://example.invalid/a/index.json';
const _repoB = 'https://example.invalid/b/index.json';
const _groupA = {
  'a.invalid': {'primary': 1, 'members': [1, 2]},
};
const _groupB = {
  'b.invalid': {'primary': 3, 'members': [3, 4]},
};

void main() {
  late Isar db;
  late Directory dir;
  late ProviderContainer container;

  setUpAll(() async {
    TestWidgetsFlutterBinding.ensureInitialized();
    await Isar.initializeIsarCore(download: true);
    dir = await Directory.systemTemp.createTemp('yh-074-switch-');
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger.setMockMethodCallHandler(
      const MethodChannel('plugins.flutter.io/path_provider'),
      (_) async => dir.path,
    );
    await YomiHive.ensure();
    await YomiPrefs.open();
    db = await Isar.open(
      [
        MangaSchema, ChangedPartSchema, ChapterSchema, CategorySchema, CustomButtonSchema,
        UpdateSchema, HistorySchema, DownloadSchema, SourceSchema, SettingsSchema,
        TrackPreferenceSchema, TrackSchema, SyncPreferenceSchema, SourcePreferenceSchema,
        SourcePreferenceStringValueSchema, BackupPasswordFallbackSchema,
      ],
      directory: dir.path,
      name: 'yh_074_switch',
    );
    app.isar = db;
    container = ProviderContainer();
  });

  tearDownAll(() async {
    container.dispose();
    await db.close(deleteFromDisk: true);
    await Hive.close();
    try {
      await dir.delete(recursive: true);
    } on FileSystemException catch (_) {}
  });

  Future<void> device(String repo, Map<String, Object> groups) async {
    final s = Settings()
      ..id = 227
      ..mangaExtensionsRepo = [Repo(name: 'M', jsonUrl: repo)]
      ..animeExtensionsRepo = [Repo(name: 'A', jsonUrl: '$repo?anime')]
      ..novelExtensionsRepo = [Repo(name: 'N', jsonUrl: '$repo?novel')];
    await db.writeTxn(() async {
      await db.settings.clear();
      await db.settings.put(s);
    });
    await YomiPrefs.set('mergeGroups', groups);
  }

  Future<(String, Map<String, dynamic>)> backup(List<int> list) async {
    final zip = await writeMangayomiBackupZip(list: list, directory: dir.path, encrypt: false);
    final raw = utf8.decode(ZipDecoder().decodeBytes(await File(zip).readAsBytes()).files.single.content as List<int>);
    return (raw, jsonDecode(raw) as Map<String, dynamic>);
  }

  Future<void> restore(Map<String, dynamic> json, {bool merge = false}) async {
    final p = restoreBackupProvider(json, merge: merge);
    final sub = container.listen(p, (_, _) {});
    await container.read(p.future);
    sub.close();
  }

  List<String?> urls() {
    final s = settingsRepository.currentOrNull!;
    return [
      for (final l in [s.mangaExtensionsRepo, s.animeExtensionsRepo, s.novelExtensionsRepo])
        for (final r in l ?? <Repo>[]) r.jsonUrl,
    ];
  }

  Map<dynamic, dynamic> groups() => YomiPrefs.get<Map>('mergeGroups', {});

  Future<void> switches({required bool repos, required bool merged}) async {
    await YomiPrefs.set('backupExtensionRepos', repos);
    await YomiPrefs.set('backupMergeGroups', merged);
  }

  for (final list in [<int>[], [6]]) {
    group(list.isEmpty ? 'không chọn mục Cài đặt' : 'có chọn mục Cài đặt', () {
      test('bật cả hai: kho và nhóm quay lại trên máy mới', () async {
        await switches(repos: true, merged: true);
        await device(_repoA, _groupA);
        final (_, json) = await backup(list);
        await device(_repoB, const {});
        await restore(json);
        expect(urls(), containsAll([_repoA, '$_repoA?anime', '$_repoA?novel']));
        expect(groups().keys, ['a.invalid']);
      });

      test('tắt kho: tệp không có địa chỉ kho, khôi phục giữ kho của máy', () async {
        await switches(repos: false, merged: true);
        await device(_repoA, _groupA);
        final (raw, json) = await backup(list);
        expect(raw, isNot(contains('example.invalid')));
        await device(_repoB, const {});
        await restore(json);
        expect(urls(), [_repoB, '$_repoB?anime', '$_repoB?novel']);
        expect(groups().keys, ['a.invalid'], reason: 'nhóm vẫn được sao lưu');
      });

      test('tắt nhóm: tệp không có nhóm, khôi phục giữ nhóm của máy', () async {
        await switches(repos: true, merged: false);
        await device(_repoA, _groupA);
        final (raw, json) = await backup(list);
        expect(raw, isNot(contains('a.invalid')));
        await device(_repoB, _groupB);
        await restore(json);
        expect(groups().keys, ['b.invalid']);
        expect(urls(), contains(_repoA), reason: 'kho vẫn được sao lưu');
      });

      test('tắt cả hai, khôi phục kiểu Gộp: máy không đổi', () async {
        await switches(repos: false, merged: false);
        await device(_repoA, _groupA);
        final (_, json) = await backup(list);
        await device(_repoB, _groupB);
        await restore(json, merge: true);
        expect(urls(), [_repoB, '$_repoB?anime', '$_repoB?novel']);
        expect(groups().keys, ['b.invalid']);
      });
    });
  }

  test('hai công tắc có bản dịch ở mọi ngôn ngữ', () {
    final files = Directory('assets/yomihub_i18n').listSync().whereType<File>().where((f) => f.path.endsWith('.json')).toList();
    expect(files.length, greaterThanOrEqualTo(65));
    for (final f in files) {
      final m = jsonDecode(f.readAsStringSync()) as Map;
      for (final k in ['Sao lưu kho tiện ích', 'Sao lưu nhóm tiện ích đã hợp nhất']) {
        expect(m[k], isNotEmpty, reason: '${f.path}: $k');
        expect(m[k], isNot(k), reason: '${f.path}: $k');
      }
    }
  });
}
