import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mangayomi/models/manga.dart';
import 'package:mangayomi/models/settings.dart';
import 'package:mangayomi/models/source.dart';
import 'package:mangayomi/services/fetch_sources_list.dart';
import 'package:mangayomi/yomihub/prefs/yomi_hive.dart';
import 'package:mangayomi/yomihub/prefs/yomi_prefs.dart';
import 'package:mangayomi/yomihub/vbook/vbook_bridge.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late Directory tmp;

  setUpAll(() async {
    tmp = await Directory.systemTemp.createTemp('yh_072_vbook_test_');
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(
          const MethodChannel('plugins.flutter.io/path_provider'),
          (_) async => tmp.path,
        );
    await YomiHive.ensure();
    await YomiPrefs.open();
  });

  tearDownAll(() async {
    if (tmp.existsSync()) {
      try {
        await tmp.delete(recursive: true);
      } on FileSystemException catch (_) {} // Windows: Hive còn giữ tệp
    }
  });

  setUp(() async {
    VBookBridge.resetEncryptedCacheForTest();
    await YomiPrefs.set('vbookEncrypted', const []);
  });

  Source makeVbook(String name, String version, String url, {Repo? repo}) {
    return Source(
      name: name,
      version: version,
      sourceCodeUrl: url,
      itemType: ItemType.novel,
      additionalParams: VBookBridge.marker, // phải bắt đầu bằng 'vbook:'
      repo: repo,
    );
  }

  test('remember encrypted vBook plugin by (repo, name, version) even if zip URL changes', () async {
    final repo = Repo(name: 'kychi (vBook)', jsonUrl: 'https://example.com/kychi/repository.json');
    final s1 = makeVbook('HHHTQ', '1.0.2', 'https://cdn1.example.com/hhhtq.zip', repo: repo);
    final s1Mirror = makeVbook('HHHTQ', '1.0.2', 'https://cdn2.example.com/hhhtq.zip', repo: repo);
    final sNextVer = makeVbook('HHHTQ', '1.0.3', 'https://cdn2.example.com/hhhtq.zip', repo: repo);
    final sOtherRepo = makeVbook(
      'HHHTQ',
      '1.0.2',
      'https://other.example.com/hhhtq.zip',
      repo: Repo(name: 'other', jsonUrl: 'https://other.example.com/repository.json'),
    );

    expect(VBookBridge.isKnownEncrypted(s1, repo: repo.jsonUrl), isFalse);
    await VBookBridge.markEncrypted(s1, repo: repo.jsonUrl);

    expect(VBookBridge.isKnownEncrypted(s1, repo: repo.jsonUrl), isTrue);
    expect(VBookBridge.isKnownEncrypted(s1Mirror, repo: repo.jsonUrl), isTrue);
    expect(VBookBridge.isKnownEncrypted(s1Mirror), isTrue);
    expect(VBookBridge.isKnownEncrypted(sNextVer, repo: repo.jsonUrl), isFalse);
    expect(
      VBookBridge.isKnownEncrypted(sOtherRepo, repo: sOtherRepo.repo!.jsonUrl),
      isFalse,
    );

    // Simulated session restart: clear memory cache, prefs remain.
    VBookBridge.resetEncryptedCacheForTest();
    expect(VBookBridge.isKnownEncrypted(s1Mirror, repo: repo.jsonUrl), isTrue);
  });

  test('fetch_sources_list still keeps VBookBridge.markEncrypted(source) contract', () {
    final src = File('lib/services/fetch_sources_list.dart').readAsStringSync();
    expect(src, contains('VBookBridge.markEncrypted(source)'));
    expect(src, contains('VBookBridge.isKnownEncrypted('));
    expect(fetchSourcesList, isNotNull);
  });
}
