import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:mangayomi/models/chapter.dart';
import 'package:mangayomi/yomihub/player/resume_policy.dart';
import 'package:mangayomi/yomihub/player/resume_store.dart';

void main() {
  group('0.7.1 /animePlayerView UI freeze & async Isar offloading', () {
    test('anime_player_view loads episode and custom buttons asynchronously', () {
      final src = File('lib/modules/anime/anime_player_view.dart').readAsStringSync();
      expect(src, isNot(contains('late final Chapter episode = chapterRepository.getById')));
      expect(src, contains('_loadEpisodeAsync'));
      expect(src, contains('chapterRepository.findById(widget.episodeId)'));
      expect(src, contains('customButtonRepository.getAllSortedByPosAsync()'));
      expect(src, contains('_prewarmNavigationAndPosition()'));
      expect(src, contains("subfont_len_v1"));
    });

    // 0.7.1 (Claude): đường GHI vị trí giữ đồng bộ như 0.7.0 (hợp đồng yh_039);
    // chỉ đường ĐỌC lúc mở trình phát là bất đồng bộ.
    test('anime_player_controller_provider reads position without sync Isar on open', () {
      final src = File(
        'lib/modules/anime/providers/anime_player_controller_provider.dart',
      ).readAsStringSync();
      expect(src, contains('getCachedPosition'));
      expect(src, contains('getCurrentPositionAsync'));
      expect(src, contains('await chapterRepository.findById(episode.id!)'));
    });

    test('chapter_controller_mixin uses async history lookup and caches chapter lengths', () {
      final src = File(
        'lib/modules/manga/reader/mixins/chapter_controller_mixin.dart',
      ).readAsStringSync();
      expect(src, contains('prewarmChapterNavigation'));
      expect(src, contains('_cachedRawLength'));
      expect(src, contains('findFirstByMangaIdAsync'));
      expect(src, isNot(contains('isEmptyForManga(')));
    });

    test('get_video_list avoids sync existsSync inside candidateDirectories loop', () {
      final src = File('lib/services/get_video_list.dart').readAsStringSync();
      expect(src, isNot(contains('existsSync()')));
    });

    test('YomiResumeStore provides zero-Isar cached position for first frame', () {
      final ep = Chapter(id: 77, mangaId: 5, name: 'Ep 1', lastPageRead: '45000', duration: '1200000', updatedAt: 100);
      YomiResumeStore.remember(77, const Duration(seconds: 90), const Duration(minutes: 20));
      final pos = YomiResumePolicy.storedPosition(
        dbPositionMs: int.parse(ep.lastPageRead!),
        dbTotalMs: int.parse(ep.duration!),
        dbUpdatedAtMs: ep.updatedAt!,
        mark: YomiResumeStore.peek(77),
      );
      expect(pos, const Duration(seconds: 90));
    });
  });
}
