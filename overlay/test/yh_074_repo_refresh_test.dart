import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:hive/hive.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:http_interceptor/http_interceptor.dart';
import 'package:isar_community/isar.dart';
import 'package:mangayomi/main.dart' as app;
import 'package:mangayomi/models/manga.dart';
import 'package:mangayomi/models/settings.dart';
import 'package:mangayomi/models/source.dart';
import 'package:mangayomi/services/fetch_sources_list.dart';
import 'package:mangayomi/yomihub/prefs/yomi_prefs.dart';

const _repoA = 'https://example.invalid/a/index.json';
const _repoB = 'https://example.invalid/b/index.json';

Source _row(int id, String repo, {bool added = false, String code = '', String version = '1.0.0'}) =>
    Source(
      id: id,
      name: 'S$id',
      lang: 'vi',
      baseUrl: 'https://s$id.invalid',
      version: version,
      versionLast: version,
      itemType: ItemType.manga,
      isAdded: added,
      isActive: true,
      isLocal: false,
      isObsolete: false,
      sourceCode: code,
      repo: Repo(name: repo, jsonUrl: repo),
    )..sourceCodeLanguage = SourceCodeLanguage.javascript;

Map<String, dynamic> _entry(int id, {String version = '1.0.0'}) => {
  'id': id,
  'name': 'S$id',
  'lang': 'vi',
  'baseUrl': 'https://s$id.invalid',
  'version': version,
  'itemType': ItemType.manga.index,
  'sourceCodeLanguage': SourceCodeLanguage.javascript.index,
  'sourceCodeUrl': 'https://example.invalid/$id.js',
};

void main() {
  late Isar db;
  late Directory dir;
  final served = <String, List<Map<String, dynamic>>>{};

  setUpAll(() async {
    await Isar.initializeIsarCore(download: true);
    dir = await Directory.systemTemp.createTemp('yh-074-repo-');
    Hive.init(dir.path);
    await YomiPrefs.open();
    db = await Isar.open([SourceSchema, SettingsSchema], directory: dir.path, name: 'yh_074_repo');
    app.isar = db;
  });

  tearDownAll(() async {
    await db.close(deleteFromDisk: true);
    await Hive.close();
    await dir.delete(recursive: true);
  });

  setUp(() => db.writeTxn(() => db.sources.clear()));

  Future<void> refresh(String url) => fetchSourcesList(
    refresh: false,
    androidProxyServer: '',
    autoUpdateExtensions: false,
    itemType: ItemType.manga,
    repo: Repo(name: url, jsonUrl: url),
    appVersion: '0.7.4',
    client: InterceptedClient.build(
      interceptors: const [],
      client: MockClient(
        (r) async => http.Response(jsonEncode(served[r.url.toString()]), 200),
      ),
    ),
  );

  test('kho này không xoá dấu "lỗi thời" của kho khác', () async {
    await db.writeTxn(() => db.sources.putAll([
      _row(1, _repoA, added: true),
      _row(2, _repoA),
      _row(3, _repoB, added: true),
    ]));
    served[_repoA] = [_entry(10)];
    served[_repoB] = [_entry(3)];

    await refresh(_repoA);
    expect((await db.sources.get(1))!.isObsolete, isTrue);
    expect(await db.sources.get(2), isNull);
    expect((await db.sources.get(10))!.isAdded ?? false, isFalse);

    await refresh(_repoB);
    expect((await db.sources.get(1))!.isObsolete, isTrue);
    expect((await db.sources.get(3))!.isObsolete, isFalse);
  });

  test('có bản mới: chỉ đổi versionLast, giữ mã đã cài', () async {
    await db.writeTxn(() => db.sources.put(_row(1, _repoA, added: true, code: 'cũ')));
    served[_repoA] = [_entry(1, version: '1.2.0')];
    await refresh(_repoA);
    final s = (await db.sources.get(1))!;
    expect((s.version, s.versionLast, s.sourceCode), ('1.0.0', '1.2.0', 'cũ'));
  });

  test('tiện ích chưa cài nhận tên và số bản mới của kho', () async {
    await db.writeTxn(() => db.sources.putAll([
      _row(1, _repoA)
        ..name = 'S1 (Ngừng hoạt động)'
        ..isActive = false,
      _row(2, _repoA, version: '2.0.0'),
      _row(3, _repoA, added: true, code: 'cũ')..name = 'Tên cũ',
    ]));
    served[_repoA] = [for (var i = 1; i <= 3; i++) _entry(i, version: '1.2.0')];
    await refresh(_repoA);
    final s = (await db.sources.get(1))!;
    expect((s.name, s.version, s.versionLast), ('S1', '1.2.0', '1.2.0'));
    expect(s.sourceCodeUrl, 'https://example.invalid/1.js');
    expect((s.isAdded ?? false, s.isActive), (false, false));
    // An older copy in another repository does not win.
    expect((await db.sources.get(2))!.version, '2.0.0');
    final own = (await db.sources.get(3))!;
    expect((own.name, own.version, own.sourceCode), ('Tên cũ', '1.0.0', 'cũ'));

    var writes = 0;
    final sub = db.sources.watchLazy().listen((_) => writes++);
    addTearDown(sub.cancel);
    await Future<void>.delayed(const Duration(milliseconds: 50));
    writes = 0;
    await refresh(_repoA);
    await Future<void>.delayed(const Duration(milliseconds: 50));
    expect(writes, 0);
  });

  test('bản mới đã biết thì lần mở app sau không ghi lại dòng nào', () async {
    await db.writeTxn(() => db.sources.putAll([
      for (var i = 1; i <= 50; i++) _row(i, _repoA, added: true, code: 'mã'),
    ]));
    served[_repoA] = [for (var i = 1; i <= 50; i++) _entry(i, version: '1.2.0')];
    var writes = 0;
    final sub = db.sources.watchLazy().listen((_) => writes++);
    addTearDown(sub.cancel);

    await refresh(_repoA);
    await Future<void>.delayed(const Duration(milliseconds: 50));
    expect((await db.sources.where().findAll()).map((s) => s.versionLast).toSet(), {'1.2.0'});
    expect(writes, lessThanOrEqualTo(5));

    writes = 0;
    await refresh(_repoA);
    await Future<void>.delayed(const Duration(milliseconds: 50));
    expect(writes, 0);
  });

  test('làm mới kho không khựng dù tiện ích đã cài có mã lớn', () async {
    final code = 'x' * (2 << 20);
    await db.writeTxn(() => db.sources.putAll([
      for (var i = 0; i < 1500; i++) _row(i + 1, _repoA, added: i < 40, code: i < 40 ? code : ''),
    ]));
    served[_repoA] = [for (var i = 0; i < 1500; i++) _entry(i + 1)];
    var longest = 0, last = 0;
    final sw = Stopwatch()..start();
    final beat = Timer.periodic(const Duration(milliseconds: 4), (_) {
      final now = sw.elapsedMilliseconds;
      if (now - last > longest) longest = now - last;
      last = now;
    });
    await refresh(_repoA);
    await Future<void>.delayed(const Duration(milliseconds: 20));
    beat.cancel();
    // ignore: avoid_print
    print('Làm mới 1 kho: ${sw.elapsedMilliseconds} ms, đứng lâu nhất $longest ms');
    expect(await db.sources.count(), 1500);
  });
}
