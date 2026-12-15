import 'dart:async';

import 'package:flutter_riverpod/misc.dart';
import 'package:mangayomi/repositories/chapter_repository.dart';
import 'package:mangayomi/repositories/db_write_queue.dart';
import 'package:mangayomi/repositories/settings_repository.dart';
import 'package:mangayomi/repositories/track_repository.dart';
import 'package:mangayomi/models/chapter.dart';
import 'package:mangayomi/modules/manga/reader/mixins/chapter_controller_mixin.dart';
import 'package:mangayomi/utils/extensions/chapter_extensions.dart';
import 'package:mangayomi/modules/more/settings/player/providers/player_state_provider.dart';
import 'package:mangayomi/services/aniskip.dart';
import 'package:mangayomi/utils/chapter_recognition.dart';
import 'package:mangayomi/utils/log/logger.dart';
import 'package:mangayomi/utils/riverpod.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:mangayomi/yomihub/integrations/zenshin_anime_tracker.dart';
import 'package:mangayomi/yomihub/player/resume_policy.dart';
import 'package:mangayomi/yomihub/player/resume_store.dart';
part 'anime_player_controller_provider.g.dart';

final fullscreenProvider = StateProvider<bool>(() => false);

@riverpod
class AnimeStreamController extends _$AnimeStreamController
    with ChapterControllerMixin {
  @override
  KeepAliveLink build({required Chapter episode}) {
    _keepAliveLink = ref.keepAlive();
    return _keepAliveLink!;
  }

  KeepAliveLink? _keepAliveLink;
  KeepAliveLink? get keepAliveLink => _keepAliveLink;

  // Bridge the mixin's `chapter` contract to the `episode` build parameter.
  @override
  Chapter get chapter => episode;

  // Keep incognitoMode as a final field (read once, not on every access).
  @override
  final bool incognitoMode = settingsRepository.currentOrNull?.incognitoMode ?? false;

  // ---------------------------------------------------------------------------
  // Anime-flavoured aliases (preserve the existing public API)
  // ---------------------------------------------------------------------------

  (int, bool) getEpisodeIndex() => getChapterIndex();

  Chapter getPrevEpisode() => getPrevChapter();
  Chapter getNextEpisode() => getNextChapter();

  bool get hasPreviousEpisode => hasPreviousChapter;
  bool get hasNextEpisode => hasNextChapter;

  int getEpisodesLength(bool isInFilterList) =>
      getChaptersLength(isInFilterList);

  // ---------------------------------------------------------------------------
  // Playback position
  // ---------------------------------------------------------------------------

  /// Returns the in-memory / side-store position without performing a
  /// synchronous Isar read on the UI thread.
  Duration getCachedPosition() {
    if (incognitoMode) return Duration.zero;
    final pos = int.tryParse(episode.lastPageRead ?? '') ?? 0;
    final total = int.tryParse(episode.duration ?? '') ?? 0;
    return YomiResumePolicy.storedPosition(
      dbPositionMs: pos,
      dbTotalMs: total,
      dbUpdatedAtMs: episode.updatedAt ?? 0,
      mark: YomiResumeStore.peek(episode.id),
    );
  }

  /// Queries the latest persisted chapter asynchronously off the UI critical path.
  Future<Duration> getCurrentPositionAsync() async {
    if (incognitoMode) return Duration.zero;
    final freshEp =
        (episode.id != null
            ? await chapterRepository.findById(episode.id!)
            : null) ??
        episode;
    final pos = int.tryParse(freshEp.lastPageRead ?? '') ?? 0;
    final total = int.tryParse(freshEp.duration ?? '') ?? 0;
    return YomiResumePolicy.storedPosition(
      dbPositionMs: pos,
      dbTotalMs: total,
      dbUpdatedAtMs: freshEp.updatedAt ?? 0,
      mark: YomiResumeStore.peek(episode.id),
    );
  }

  Duration getCurrentPosition() => getCachedPosition();

  int _lastSavedPositionMs = 0;
  // 0.5.7 (U5, Zenshin): the tracker is updated once per playback.
  bool _trackerSynced = false;
  // 0.7.1: giữ đường ghi ĐỒNG BỘ của 0.7.0 cho vị trí xem (test hợp đồng
  // yh_039 / anime_player_position: save:true phải ghi ngay). Bản vá L/03 chỉ
  // giữ phần đọc nhanh (getCachedPosition / getCurrentPositionAsync).
  void setCurrentPosition(
    Duration duration,
    Duration? totalDuration, {
    bool save = false,
  }) {
    if (incognitoMode) return;
    final wasRead = episode.isRead ?? false;
    final markEpisodeAsSeenType = ref.read(markEpisodeAsSeenTypeStateProvider);
    final isWatch =
        totalDuration != null &&
            totalDuration != Duration.zero &&
            duration != Duration.zero
        ? duration.inSeconds >=
              ((totalDuration.inSeconds * markEpisodeAsSeenType) / 100).ceil()
        : false;
    final syncTracker = YomiResumePolicy.shouldSyncTracker(
      zenshinEnabled: ZenshinAnimeTracker.autoSyncEnabled,
      reachedThreshold:
          totalDuration != null &&
          ZenshinAnimeTracker.hasReachedWatchThreshold(duration, totalDuration),
      markedSeenNow: isWatch && !wasRead,
      alreadySynced: _trackerSynced,
    );
    if ((isWatch && !wasRead) ||
        save ||
        syncTracker ||
        (duration.inMilliseconds - _lastSavedPositionMs).abs() >= 1000) {
      _lastSavedPositionMs = duration.inMilliseconds;
      final ep = episode.id != null
          ? chapterRepository.findByIdSync(episode.id!)
          : null;
      // A chapter removed while playing must not be resurrected by a timer.
      if (ep == null) return;
      YomiResumeStore.remember(episode.id, duration, totalDuration);
      ep.isRead = isWatch || wasRead;
      ep.lastPageRead = (duration.inMilliseconds).toString();
      if (totalDuration != null && totalDuration > Duration.zero) {
        ep.duration = totalDuration.inMilliseconds.toString();
      }
      ep.updatedAt = DateTime.now().millisecondsSinceEpoch;
      try {
        // 0.5.7 (FC32): a write that fails, or that is still waiting in the
        // database write queue after 20 s, is reported in the app log.
        chapterRepository
            .save(ep)
            .timeout(const Duration(seconds: 20))
            .catchError((Object e, StackTrace stack) {
              AppLogger.logOnce(
                'save_ep_pos_err_${ep.id}',
                e is TimeoutException
                    ? '[Trình phát] Trình phát video không lưu đúng vị trí đã xem: tập "${ep.name}" chờ ghi cơ sở dữ liệu quá 20 giây (hàng đợi ghi đang bận) – vị trí vẫn được giữ ở bộ nhớ phụ'
                    : '[Trình phát] Trình phát video không lưu đúng vị trí đã xem: tập "${ep.name}": $e',
                logLevel: LogLevel.warning,
              );
            });
        episode.lastPageRead = ep.lastPageRead;
        episode.duration = ep.duration;
        episode.isRead = ep.isRead;
      } catch (e) {
        AppLogger.log(
          '[Trình phát] Lỗi khi gửi vị trí tập "${ep.name}" vào hàng đợi: $e',
          logLevel: LogLevel.warning,
        );
      }
      if (syncTracker) {
        _trackerSynced = true;
        episode.updateTrackChapterRead(ref);
      }
    }
  }

  /// Persists the terminal playback state before the player route is replaced.
  /// Some backends emit `completed` before their final position event, so the
  /// known total duration is the deterministic terminal position.
  /// 0.7.2 (L1): Asynchronous position saver for periodic timer ticks,
  /// pause/lifecycle hooks, and disposal. Uses [chapterRepository.findById]
  /// off the UI critical path instead of blocking on [findByIdSync] while
  /// preserving [setCurrentPosition] for the synchronous `save: true` contract.
  Future<void> saveCurrentPositionAsync(
    Duration duration,
    Duration? totalDuration, {
    bool save = false,
  }) async {
    if (incognitoMode) return;
    final wasRead = episode.isRead ?? false;
    final markEpisodeAsSeenType = ref.read(markEpisodeAsSeenTypeStateProvider);
    final isWatch =
        totalDuration != null &&
            totalDuration != Duration.zero &&
            duration != Duration.zero
        ? duration.inSeconds >=
              ((totalDuration.inSeconds * markEpisodeAsSeenType) / 100).ceil()
        : false;
    final syncTracker = YomiResumePolicy.shouldSyncTracker(
      zenshinEnabled: ZenshinAnimeTracker.autoSyncEnabled,
      reachedThreshold:
          totalDuration != null &&
          ZenshinAnimeTracker.hasReachedWatchThreshold(duration, totalDuration),
      markedSeenNow: isWatch && !wasRead,
      alreadySynced: _trackerSynced,
    );
    if ((isWatch && !wasRead) ||
        save ||
        syncTracker ||
        (duration.inMilliseconds - _lastSavedPositionMs).abs() >= 1000) {
      _lastSavedPositionMs = duration.inMilliseconds;
      YomiResumeStore.remember(episode.id, duration, totalDuration);
      final ep = episode.id != null
          ? await chapterRepository.findById(episode.id!)
          : null;
      if (ep == null) return;
      ep.isRead = isWatch || wasRead;
      ep.lastPageRead = (duration.inMilliseconds).toString();
      if (totalDuration != null && totalDuration > Duration.zero) {
        ep.duration = totalDuration.inMilliseconds.toString();
      }
      ep.updatedAt = DateTime.now().millisecondsSinceEpoch;
      try {
        await chapterRepository
            .savePlaybackPositionAsync(ep)
            .timeout(const Duration(seconds: 20));
        episode.lastPageRead = ep.lastPageRead;
        episode.duration = ep.duration;
        episode.isRead = ep.isRead;
      } on TimeoutException {
        AppLogger.logOnce(
          'save_ep_pos_err_${ep.id}',
          '[Trình phát] Trình phát video không lưu đúng vị trí đã xem: tập "${ep.name}" chờ ghi cơ sở dữ liệu quá 20 giây (hàng đợi ghi đang bận) – vị trí vẫn được giữ ở bộ nhớ phụ',
          logLevel: LogLevel.warning,
        );
      } catch (e) {
        AppLogger.logOnce(
          'save_ep_pos_err_${ep.id}',
          '[Trình phát] Trình phát video không lưu đúng vị trí đã xem: tập "${ep.name}": $e',
          logLevel: LogLevel.warning,
        );
      }
      if (syncTracker) {
        _trackerSynced = true;
        episode.updateTrackChapterRead(ref);
      }
    }
  }

  Future<void> completeEpisode(
    Duration totalDuration, {
    int elapsedSeconds = 0,
  }) async {
    if (incognitoMode) return;
    final completedPosition = totalDuration > Duration.zero
        ? totalDuration
        : Duration(milliseconds: int.tryParse(episode.lastPageRead ?? '') ?? 0);
    await saveCurrentPositionAsync(completedPosition, totalDuration, save: true);
    await setHistoryUpdate(elapsedSeconds: elapsedSeconds);
    await dbWriteQueue.flush();
  }

  // ---------------------------------------------------------------------------
  // AniSkip
  // ---------------------------------------------------------------------------

  Future<(int, int)?> _getTrackIdAsync() async {
    final mangaId = episode.manga.value?.id;
    if (mangaId == null) return null;
    final malId = await trackRepository.getMediaIdBySyncAndMangaAsync(
      1,
      mangaId,
    );
    if (malId != null) return (malId, 1);
    final aniId = await trackRepository.getMediaIdBySyncAndMangaAsync(
      2,
      mangaId,
    );
    if (aniId != null) return (aniId, 2);
    return null;
  }

  Future<List<Results>?> getAniSkipResults(
    Function(List<Results>) result,
  ) async {
    await Future.delayed(const Duration(milliseconds: 300));
    final id = await _getTrackIdAsync();
    if (id != null) {
      final res = await ref
          .read(aniSkipProvider.notifier)
          .getResult(
            id,
            ChapterRecognition().parseEpisodeNumber(
              episode.manga.value!.name!,
              episode.name!,
            ),
            0,
          );
      result.call(res ?? []);
      return res;
    }
    return null;
  }
}
