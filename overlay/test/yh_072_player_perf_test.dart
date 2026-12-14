import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:isar_community/isar.dart';
import 'package:mangayomi/main.dart' as app;
import 'package:mangayomi/models/chapter.dart';
import 'package:mangayomi/models/history.dart';
import 'package:mangayomi/models/manga.dart';
import 'package:mangayomi/models/settings.dart';
import 'package:mangayomi/models/source.dart';
import 'package:mangayomi/models/track.dart';
import 'package:mangayomi/modules/anime/providers/anime_player_controller_provider.dart';

void main() {
  late Directory databaseDirectory;
  late Isar database;
  late ProviderContainer container;

  setUpAll(() async {
    await Isar.initializeIsarCore(download: true);
  });

  setUp(() async {
    databaseDirectory = await Directory.systemTemp.createTemp(
      'yh-072-player-perf-',
    );
    database = await Isar.open(
      [
        MangaSchema,
        ChapterSchema,
        HistorySchema,
        SettingsSchema,
        SourceSchema,
        TrackSchema,
      ],
      directory: databaseDirectory.path,
      name: 'yh_072_player_perf_test',
    );
    app.isar = database;
    await database.writeTxn(() => database.settings.put(Settings()));
    container = ProviderContainer();
  });

  tearDown(() async {
    container.dispose();
    await database.close(deleteFromDisk: true);
    if (await databaseDirectory.exists()) {
      await databaseDirectory.delete(recursive: true);
    }
  });

  group('0.7.2 L1 /animePlayerView UI freeze & async offloading', () {
    test('saveCurrentPositionAsync persists position off sync Isar reads', () async {
      final episode = Chapter(mangaId: 1, name: 'Ep 1', isRead: false);
      await database.writeTxn(() => database.chapters.put(episode));

      final controller = container.read(
        animeStreamControllerProvider(episode: episode).notifier,
      );
      await controller.saveCurrentPositionAsync(
        const Duration(seconds: 75),
        const Duration(minutes: 24),
        save: true,
      );

      final saved = await database.chapters.get(episode.id!);
      expect(saved?.lastPageRead, '75000');
      expect(saved?.duration, '1440000');
    });

    test('setCurrentPosition(save: true) preserves immediate persistence contract', () async {
      final episode = Chapter(mangaId: 1, name: 'Ep 2', isRead: false);
      await database.writeTxn(() => database.chapters.put(episode));

      container
          .read(animeStreamControllerProvider(episode: episode).notifier)
          .setCurrentPosition(
            const Duration(seconds: 49),
            const Duration(minutes: 24),
            save: true,
          );
      await Future<void>.delayed(Duration.zero);

      final saved = await database.chapters.get(episode.id!);
      expect(saved?.lastPageRead, '49000');
      expect(saved?.duration, '1440000');
    });

    test('anime_player_view avoids sync temp-file I/O and awaits history before flush', () {
      final view = File('lib/modules/anime/anime_player_view.dart').readAsStringSync();
      expect(view, isNot(contains('existsSync()')));
      expect(view, isNot(contains('deleteSync()')));
      expect(view, contains('saveCurrentPositionAsync'));
      expect(view, contains('_persistOnDisposeAsync'));
    });

    test('backup.dart uses async Isar queries instead of blocking findAllSync', () {
      final backup = File('lib/modules/more/data_and_storage/providers/backup.dart').readAsStringSync();
      expect(backup, contains('getFavoritesNonLocalArchiveAsync()'));
      expect(backup, contains('historyRepository.getAllAsync()'));
      expect(backup, contains('updateRepository.getAllAsync()'));
      expect(backup, contains('downloadRepository.getAllAsync()'));
      expect(backup, isNot(contains('lengthSync()')));
      final extras = File('lib/yomihub/backup/yomi_backup_extras.dart').readAsStringSync();
      expect(extras, contains('sourceRepository.getAllAsync()'));
      expect(extras, contains('sourcePreferenceRepository.getAllAsync()'));
    });
  });
}
