import 'dart:convert';
import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hive/hive.dart';
import 'package:mangayomi/models/manga.dart';
import 'package:mangayomi/models/settings.dart';
import 'package:mangayomi/yomihub/backup/yomi_backup_extras.dart';
import 'package:mangayomi/yomihub/browser/browser_screen.dart' show BrowserHistory;
import 'package:mangayomi/yomihub/library/category_display_store.dart';
import 'package:mangayomi/yomihub/merge/chapter_origins.dart';
import 'package:mangayomi/yomihub/prefs/yomi_hive.dart';
import 'package:mangayomi/yomihub/prefs/yomi_prefs.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late Directory tmp;

  setUpAll(() async {
    tmp = await Directory.systemTemp.createTemp('yh_073_backup_sec_');
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(
          const MethodChannel('plugins.flutter.io/path_provider'),
          (_) async => tmp.path,
        );
    await YomiHive.ensure();
    await YomiPrefs.open();
  });

  tearDownAll(() async {
    try {
      await Hive.close();
    } catch (_) {}
    if (tmp.existsSync()) {
      try {
        await tmp.delete(recursive: true);
      } on FileSystemException catch (_) {}
    }
  });

  group('0.7.3 Backup selection, merge restore & off-device security', () {
    test('sensitiveKeys includes Frank Yomik, iLovePDF and VPN profiles', () {
      expect(
        YomiBackupExtras.sensitiveKeys,
        containsAll([
          'warpAccount',
          'proxyPassword',
          'proxyUrl',
          'creds',
          'saucenaoApiKey',
          'frankYomikToken',
          'ilovepdfPublicKey',
          'profiles',
        ]),
      );
    });

    test('YomiBackupExtras.collect strips sensitive keys when includeSensitive is false', () async {
      await YomiPrefs.set('backupBooru', true);
      await YomiPrefs.set('backupVpn', true);
      await YomiPrefs.set('backupBrowserHistory', true);
      await YomiPrefs.set('saucenaoApiKey', 'sauce-secret');
      await YomiPrefs.set('frankYomikToken', 'frank-secret');
      await YomiPrefs.set('ilovepdfPublicKey', 'ilove-secret');

      final vpnBox = await YomiHive.open('yomihub_vpn');
      await vpnBox.put('torEnabled', true);
      await vpnBox.put('warpAccount', '{"token":"warp-secret"}');
      await vpnBox.put('proxyUrl', 'http://user:pass@1.2.3.4:8080');
      await vpnBox.put(
        'profiles',
        jsonEncode([
          {'id': 'wg1', 'name': 'WG', 'type': 'wireguard', 'config': 'PrivateKey = SECRET', 'password': 'pw'},
        ]),
      );

      final booruBox = await YomiHive.open('yomihub_booru');
      await booruBox.put('history', ['tag_one']);
      await booruBox.put('creds', {'danbooru': {'login': 'u', 'key': 'k'}});

      final trackersBox = await YomiHive.open('yomihub_trackers');
      await trackersBox.put('anilist', {'token': 'tracker-secret'});

      final safe = await YomiBackupExtras.collect(
        hasExtensions: true,
        hasExtensionPrefs: true,
        includeSensitive: false,
      );
      final boxes = safe['boxes'] as Map<String, dynamic>;
      expect(boxes.containsKey('yomihub_trackers'), isFalse);

      final prefs = boxes['yomihub_prefs'] as Map<String, dynamic>;
      expect(prefs.containsKey('saucenaoApiKey'), isFalse);
      expect(prefs.containsKey('frankYomikToken'), isFalse);
      expect(prefs.containsKey('ilovepdfPublicKey'), isFalse);

      final vpn = boxes['yomihub_vpn'] as Map<String, dynamic>;
      expect(vpn['torEnabled'], isTrue);
      expect(vpn.containsKey('warpAccount'), isFalse);
      expect(vpn.containsKey('proxyUrl'), isFalse);
      expect(vpn.containsKey('profiles'), isFalse);

      final booru = boxes['yomihub_booru'] as Map<String, dynamic>;
      expect(booru['history'], ['tag_one']);
      expect(booru.containsKey('creds'), isFalse);

      // Local backup with includeSensitive: true retains them.
      final full = await YomiBackupExtras.collect(
        hasExtensions: true,
        hasExtensionPrefs: true,
        includeSensitive: true,
      );
      final fullBoxes = full['boxes'] as Map<String, dynamic>;
      expect(fullBoxes.containsKey('yomihub_trackers'), isTrue);
      expect((fullBoxes['yomihub_prefs'] as Map)['frankYomikToken'], 'frank-secret');
      expect((fullBoxes['yomihub_vpn'] as Map).containsKey('profiles'), isTrue);
    });

    test('backupVpn=false excludes both yomihub_vpn and VPN keys in yomihub_prefs', () async {
      await YomiPrefs.set('backupVpn', false);
      await YomiPrefs.set('autoTor', true);
      await YomiPrefs.set('urbanCountry', 'jp');
      await YomiHive.open('yomihub_vpn');

      final out = await YomiBackupExtras.collect(
        hasExtensions: true,
        hasExtensionPrefs: true,
        includeSensitive: false,
      );
      final boxes = out['boxes'] as Map<String, dynamic>;
      expect(boxes.containsKey('yomihub_vpn'), isFalse);
      final prefs = boxes['yomihub_prefs'] as Map<String, dynamic>;
      expect(prefs.containsKey('autoTor'), isFalse);
      expect(prefs.containsKey('urbanCountry'), isFalse);

      await YomiPrefs.set('backupVpn', true);
    });

    test('YomiBackupExtras.restore merges categoryDisplay, mergeGroups and browser history on merge=true', () async {
      await CategoryDisplayStore.put(
        ItemType.manga,
        'LocalCat',
        const CategoryDisplay(display: DisplayType.list, sort: 2, reverse: true),
      );
      await YomiPrefs.set('mergeGroups', {
        '0|local.site': {'primary': 1, 'members': [1, 2]},
      });
      await BrowserHistory.replaceAll([
        {'url': 'https://local.example', 'title': 'Local', 'time': 200},
      ]);

      await YomiBackupExtras.restore(
        {
          'boxes': {
            'yomihub_prefs': {
              CategoryDisplayStore.key: {
                'v': 1,
                'items': {
                  CategoryDisplayStore.keyOf(ItemType.manga, 'LocalCat'): {'display': 0, 'sort': 5},
                  CategoryDisplayStore.keyOf(ItemType.anime, 'BackupCat'): {'display': 3, 'sort': 1, 'reverse': false},
                },
              },
              'mergeGroups': {
                '0|local.site': {'primary': 2, 'members': [1, 2]},
                '0|backup.site': {'primary': 10, 'members': [10, 11], 'active': 11},
                '0|overlap.site': {'primary': 1, 'members': [1, 99]},
              },
            },
            'yomihub_browser_history': {
              '0': jsonEncode({'url': 'https://backup.example', 'title': 'Backup', 'time': 100}),
            },
          },
        },
        merge: true,
        hasTopBrowserHistory: false,
        sourceIdMap: {10: 100, 11: 110},
      );

      final localCd = CategoryDisplayStore.of(ItemType.manga, 'LocalCat');
      expect(localCd?.display, DisplayType.list);
      expect(localCd?.sort, 2);
      final backupCd = CategoryDisplayStore.of(ItemType.anime, 'BackupCat');
      expect(backupCd?.display, DisplayType.list);
      expect(backupCd?.sort, 1);

      final groups = YomiPrefs.get<Map>('mergeGroups', {});
      expect(groups['0|local.site']['primary'], 1);
      expect(groups['0|backup.site']['primary'], 100);
      expect(groups['0|backup.site']['active'], 110);
      expect(groups['0|backup.site']['members'], [100, 110]);
      expect(groups.containsKey('0|overlap.site'), isFalse);

      final bh = await BrowserHistory.all();
      expect(bh.map((e) => e['url']).toList(), ['https://local.example', 'https://backup.example']);
    });

    test('ChapterOrigins.restore remaps both chapterId and mangaId on merge', () async {
      await YomiPrefs.set('mergedChapterOrigins', <String, dynamic>{});
      await YomiPrefs.set('mergedReadSource', <String, dynamic>{});

      await ChapterOrigins.restore(
        {
          '10': {'sourceId': 5, 'source': 'SrcA', 'lang': 'vi', 'mangaId': 20, 'chapterUrl': '/c10'},
        },
        idMap: {10: 101},
        mangaIdMap: {20: 202},
      );
      expect(ChapterOrigins.isMangaMerged(202), isTrue);
      expect(ChapterOrigins.isMangaMerged(20), isFalse);

      await ChapterOrigins.restoreReadSources({'20': '5|SrcA|vi'}, mangaIdMap: {20: 202});
      expect(ChapterOrigins.preferredSource(202), '5|SrcA|vi');
    });

    test('backup.dart enforces backupBrowserHistory toggle; cloud keeps the user's section-8 choice', () {
      final f = File('lib/modules/more/data_and_storage/providers/backup.dart');
      final src = (f.existsSync()
              ? f
              : File('overlay/lib/modules/more/data_and_storage/providers/backup.dart'))
          .readAsStringSync();
      expect(src, contains("YomiPrefs.get<bool>('backupBrowserHistory', true)"));
      expect(src, isNot(contains('_uploadSanitizedCloudBackup')));
      expect(src, contains("j['cookiesList'] = []"));
    });
  });
}
