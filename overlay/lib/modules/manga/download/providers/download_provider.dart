import 'package:mangayomi/utils/log/logger.dart';

import 'dart:async';
import 'dart:io';
import 'dart:isolate';
import 'dart:ui';

import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:flutter/widgets.dart';
import 'package:mangayomi/eval/lib.dart';
import 'package:mangayomi/eval/model/m_bridge.dart';
import 'package:mangayomi/models/manga.dart';
import 'package:mangayomi/models/page.dart';
import 'package:mangayomi/repositories/download_repository.dart';
import 'package:mangayomi/models/chapter.dart';
import 'package:mangayomi/models/video.dart';
import 'package:mangayomi/modules/library/providers/file_scanner.dart';
import 'package:mangayomi/modules/manga/detail/providers/export_metadata.dart';
import 'package:mangayomi/modules/manga/download/providers/convert_to_cbz.dart';
import 'package:mangayomi/modules/manga/download/providers/download_gate.dart';
import 'package:mangayomi/modules/more/settings/browse/providers/browse_state_provider.dart';
import 'package:mangayomi/modules/more/settings/downloads/providers/downloads_state_provider.dart';
import 'package:mangayomi/modules/more/settings/general/providers/general_state_provider.dart';
import 'package:mangayomi/providers/storage_provider.dart';
import 'package:mangayomi/services/download_manager/download_queue_order.dart';
import 'package:mangayomi/services/download_manager/m_downloader.dart';
import 'package:mangayomi/services/get_video_list.dart';
import 'package:mangayomi/services/chapter_cache.dart';
import 'package:mangayomi/services/get_chapter_pages.dart';
import 'package:mangayomi/services/http/m_client.dart';
import 'package:mangayomi/services/download_manager/m3u8/m3u8_downloader.dart';
import 'package:mangayomi/yomihub/library/local_folders.dart';
import 'package:mangayomi/services/download_manager/m3u8/models/download.dart';
import 'package:mangayomi/utils/chapter_recognition.dart';
import 'package:mangayomi/utils/downloaded_page_file.dart';
import 'package:mangayomi/utils/extensions/string_extensions.dart';
import 'package:mangayomi/utils/headers.dart';
import 'package:mangayomi/utils/localized_message.dart';
import 'package:mangayomi/utils/reg_exp_matcher.dart';
import 'package:mangayomi/utils/utils.dart';
import 'package:mangayomi/yomihub/i18n/yomi_tr.dart';
import 'package:mangayomi/modules/more/settings/player/providers/player_audio_state_provider.dart';
import 'package:mangayomi/yomihub/player/away_watch.dart';
import 'package:mangayomi/yomihub/player/film_language.dart';
import 'package:mangayomi/yomihub/player/watched_server.dart';
import 'package:mangayomi/yomihub/player/web_capture.dart';
import 'package:mangayomi/yomihub/player/web_stream.dart';
import 'package:mangayomi/yomihub/video/fmp4_join.dart';
import 'package:mangayomi/yomihub/video/hls_media.dart';
import 'package:mangayomi/yomihub/notify/notification_center.dart'
    show YhNoticeKind;
import 'package:path/path.dart' as p;
import 'package:riverpod_annotation/riverpod_annotation.dart';
part 'download_provider.g.dart';

@riverpod
Future<void> addDownloadToQueue(Ref ref, {required Chapter chapter}) async {
  await downloadRepository.enqueue(chapter);
}

@riverpod
Future<void> downloadChapter(
  Ref ref, {
  required Chapter chapter,
  bool? useWifi,
  VoidCallback? callback,
}) async {
  if (!scheduleDownload(chapter.id!)) return;
  final keepAlive = ref.keepAlive();
  final isFilm = chapter.manga.value?.itemType == ItemType.anime;
  final away = AwayWatch(enabled: isFilm ? null : false);
  try {
    if (await _downloadOnce(ref, chapter, useWifi, callback, away)) return;
    // Still shown as being downloaded until the user is back.
    AppLogger.log(
      '[Tải xuống] Tập "${chapter.name}": ứng dụng rời màn hình khi đang tìm phim, làm lại khi quay về',
      logLevel: LogLevel.warning,
    );
    if (await away.untilBack(() => isDownloadCancelled(chapter))) {
      await _downloadOnce(ref, chapter, useWifi, callback, away);
    } else {
      callback?.call();
    }
  } finally {
    away.dispose();
    unscheduleDownload(chapter.id);
    keepAlive.close();
  }
}

/// One try. False when it failed while the app was away and is to be done
/// over; every other end, good or bad, has been dealt with.
Future<bool> _downloadOnce(
  Ref ref,
  Chapter chapter,
  bool? useWifi,
  VoidCallback? callback,
  AwayWatch away,
) async {
  final keepAlive = ref.keepAlive();

  // Every download path funnels through here, so acquiring the shared gate is
  // what makes the concurrency limit, per-source serialization (#645) and the
  // start delay/jitter (#621) apply no matter how the download was started.
  final sourceKey = chapterSourceKey(chapter);
  var acquired = false;
  try {
    final maxConcurrent = ref.read(allowConcurrentDownloadsStateProvider)
        ? ref.read(concurrentDownloadsStateProvider)
        : 1;
    final delaySeconds = ref.read(downloadDelaySecondsStateProvider);
    await downloadRepository.enqueue(chapter);
    if (downloadRepository.getById(chapter.id!)?.isDownload == true) return true;
    await DownloadGate.instance.acquire(
      id: chapter.id!,
      sourceKey: sourceKey,
      maxConcurrent: maxConcurrent,
      delaySeconds: delaySeconds,
    );
    acquired = true;
    // Cancelled while it waited for a slot in the gate? Its record was deleted,
    // so don't resurrect it.
    if (isDownloadCancelled(chapter)) {
      keepAlive.close();
      return true;
    }
    bool onlyOnWifi = useWifi ?? ref.read(onlyOnWifiStateProvider);
    final connectivity = await Connectivity().checkConnectivity();
    final isOnWifi =
        connectivity.contains(ConnectivityResult.wifi) ||
        connectivity.contains(ConnectivityResult.ethernet);
    if (onlyOnWifi && !isOnWifi) {
      AppLogger.log(
        '[Tải xuống] Không tải "${chapter.name}": đang bật "chỉ tải qua Wi-Fi" nhưng máy không có Wi-Fi/Ethernet',
        logLevel: LogLevel.warning,
      );
      botToast(localizedMessage((l10n) => l10n.downloads_are_limited_to_wifi));
      keepAlive.close();
      return true;
    }
    final http = MClient.init(
      reqcopyWith: {'useDartHttpClient': true, 'followRedirects': false},
    );

    List<PageUrl> pageUrls = [];
    PageUrl? novelPage;
    List<PageUrl> pages = [];
    final StorageProvider storageProvider = StorageProvider();
    await storageProvider.requestPermission(force: true);
    final manga = chapter.manga.value!;
    final itemType = manga.itemType;
    final mangaMainDirectory = (await storageProvider.getMangaMainDirectory(
      chapter,
    ))!;
    await storageProvider.createDirectorySafely(mangaMainDirectory.path);
    if (!await mangaMainDirectory.exists()) {
      throw Exception(
        tr(
          'Thư mục này không còn tồn tại (thẻ nhớ đã tháo hoặc đổi?) – chọn lại vị trí tải xuống.',
        ),
      );
    }
    final metadataHeaders = (manga.isLocalArchive ?? false)
        ? null
        : ref.read(
            headersProvider(
              source: manga.source!,
              lang: manga.lang!,
              sourceId: manga.sourceId,
            ),
          );
    await exportMangaMetadata(
      manga: manga,
      directory: mangaMainDirectory,
      headers: metadataHeaders,
      onlyIfMissing: true,
    );
    List<Track>? subtitles;
    bool isOk = false;
    // Reason the download couldn't be prepared, if any — used to fail loudly
    // instead of hanging in the wait-loop below.
    String? startFailure;
    final chapterName = chapter.name!.replaceForbiddenCharacters(' ');
    final chapterDirectory = itemType == ItemType.anime
        ? Directory(p.join(mangaMainDirectory.path, chapterName))
        : (await storageProvider.getMangaChapterDirectory(
            chapter,
            mangaMainDirectory: mangaMainDirectory,
          ))!;
    if (itemType != ItemType.anime) {
      await storageProvider.createDirectorySafely(chapterDirectory.path);
    }
    final subtitleDirectoryBase = itemType == ItemType.anime
        ? p.join(mangaMainDirectory.path, chapterName)
        : chapterDirectory.path;
    Map<String, String> videoHeader = {};
    Map<String, String> htmlHeader = {
      "Priority": "u=0, i",
      "User-Agent": ref.read(userAgentStateProvider),
    };
    bool hasM3U8File = false;
    bool nonM3U8File = false;
    // One per server, in the order the source lists them.
    var m3u8Downloaders = <M3u8Downloader>[];
    // A film extension may ask several directories first; the player waits two
    // minutes for it, a download gets the same.
    var startDeadline = DateTime.now().add(
      Duration(
        seconds: chapter.manga.value?.itemType == ItemType.anime ? 125 : 45,
      ),
    );
    // 0.7.6: servers that are only a web page. The film is looked for inside
    // the page, when no other server of the episode can be downloaded.
    var webServers = <Video>[];
    // 0.7.7: pages whose film has no address that works outside of them. When
    // nothing else is left, what the page plays is written down.
    final onlyInPage = <Video>[];
    Video? captured;
    // The sound, when the server keeps it apart from the picture.
    Track? soundOf(Video film) {
      final tracks = film.audios ?? const <Track>[];
      return preferredLanguage(
            tracks,
            ref.read(audioPreferredLangStateProvider),
            (t) => [t.label],
          ) ??
          tracks.firstOrNull;
    }

    Track? sound;
    // Other servers, for when the one that was watched cannot be kept.
    final spare = <Video>[];
    Future<Video?> filmFromWeb() async {
      Object? protected;
      while (webServers.isNotEmpty) {
        final server = webServers.removeAt(0);
        if (startFailure != null || isDownloadCancelled(chapter)) return null;
        startDeadline = DateTime.now().add(const Duration(minutes: 5));
        try {
          final film = await YomiWebStream.resolve(
            server,
            cancelled: () => isDownloadCancelled(chapter),
          );
          if (isDownloadCancelled(chapter)) return null;
          onlyInPage.add(server);
          if (film != null) return film;
        } on ProtectedFilmException catch (e) {
          protected = e;
        }
      }
      if (onlyInPage.isNotEmpty) {
        return YomiWebCapture.videoFor(onlyInPage.removeAt(0));
      }
      if (spare.isNotEmpty) return spare.removeAt(0);
      if (protected != null) throw protected;
      return null;
    }

    final preferredAudio = ref.read(audioPreferredLangStateProvider);
    M3u8Downloader listDownloader(Video video) => M3u8Downloader(
      m3u8Url: video.url,
      downloadDir: chapterDirectory.path,
      headers: video.headers ?? {},
      subtitles: video.subtitles,
      subDownloadDir: subtitleDirectoryBase,
      fileName: p.join(mangaMainDirectory.path, "$chapterName.mp4"),
      chapter: chapter,
      preferredAudio: preferredAudio,
    );

    Future<void> exportCoverFromDownloadedPages() async {
      if (itemType != ItemType.manga) return;
      if (findMangaCoverFile(mangaMainDirectory) != null) return;

      final dir = Directory(chapterDirectory.path);
      if (!await dir.exists()) return;

      final imageFiles =
          await dir
                .list()
                .where(
                  (entity) =>
                      entity is File && isRecognizedImageFile(entity.path),
                )
                .cast<File>()
                .toList()
            ..sort((a, b) => a.path.compareTo(b.path));
      if (imageFiles.isEmpty) return;

      await exportMangaCoverFromFile(
        directory: mangaMainDirectory,
        imageFile: imageFiles.first,
        onlyIfMissing: true,
      );
    }

    Future<void> deleteEmptyAnimeEpisodeDirectory() async {
      if (itemType != ItemType.anime) return;
      if (!await chapterDirectory.exists()) return;
      if (await chapterDirectory.list().isEmpty) {
        await chapterDirectory.delete();
      }
    }

    Future<void> processConvert() async {
      await exportCoverFromDownloadedPages();
      if (!ref.read(saveAsCBZArchiveStateProvider)) return;
      try {
        // Extract chapter number from name (e.g., "Chapter 5" → "5")
        final chapterNumber = ChapterRecognition().parseChapterNumber(
          chapter.manga.value!.name!,
          chapter.name!,
        );

        final comicInfo = ComicInfoData(
          title: chapter.name,
          series: manga.name,
          number: chapterNumber.toString(),
          writer: manga.author,
          penciller: manga.artist,
          summary: manga.description,
          genre: manga.genre?.join(', '),
          translator: chapter.scanlator,
          publishingStatusStr: manga.status.name,
        );

        await ref.read(
          convertToCBZProvider(
            chapterDirectory.path,
            mangaMainDirectory.path,
            chapterName,
            pages.map((e) => e.fileName!).toList(),
            comicInfo: comicInfo,
          ).future,
        );
      } catch (error) {
        yomiLogDownloadError(chapter, 'Tạo tệp CBZ thất bại: $error');
        botToast(localizedMessage((l10n) => l10n.failed_to_create_cbz(error)));
      }
    }

    int lastPersistedPercent = -1;
    var lastPersistTime = DateTime.fromMillisecondsSinceEpoch(0);
    Future<void> setProgress(DownloadProgress progress) async {
      if (progress.isCompleted && itemType == ItemType.manga) {
        await processConvert();
      }
      final percent = progress.completed == 0 || progress.total == 0
          ? 0
          : (progress.completed / progress.total * 100).toInt();
      // Progress events arrive per network chunk (hundreds per video);
      // persisting each one floods the UI isolate with sync transactions.
      // Only write when the visible percentage changes (rate-limited) or on
      // completion.
      final now = DateTime.now();
      if (!progress.isCompleted &&
          (percent == lastPersistedPercent ||
              now.difference(lastPersistTime).inMilliseconds < 500)) {
        return;
      }
      lastPersistedPercent = percent;
      lastPersistTime = now;
      final download = downloadRepository.getById(chapter.id!);
      // Cancellation deletes the queue record. A late progress callback must
      // not recreate it and make a cancelled item reappear.
      if (download != null && progress.total != 0) {
        await downloadRepository.save(
          download
            ..succeeded = percent
            ..total = 100
            ..failed = 0
            ..isDownload = progress.isCompleted,
        );
      }
    }

    setProgress(DownloadProgress(0, 0, itemType));
    void savePageUrls() {
      // Re-downloading a chapter that is already on disk reads it locally, and
      // local pages carry no url. Storing those placeholders would leave the
      // chapter unreadable from its source once the download is deleted.
      if (pageUrls.every((pageUrl) => pageUrl.url.isEmpty)) return;
      ChapterCache().putPageListToCache(chapter, pageUrls);
    }

    if (itemType == ItemType.manga) {
      ref
          .read(getChapterPagesProvider(chapter: chapter).future)
          .then((value) {
            if (value.pageUrls.isNotEmpty) {
              pageUrls = value.pageUrls;
              isOk = true;
            } else {
              startFailure = "No pages returned by the source";
            }
          })
          .catchError((Object e) {
            startFailure = "Failed to load chapter pages: $e";
          });
    } else if (itemType == ItemType.anime) {
      ref
          .read(getVideoListProvider(episode: chapter).future)
          .then((value) async {
            // Came after the time was up, or after a cancel.
            if (startFailure != null || isDownloadCancelled(chapter)) return;
            bool isM3u8Url(String url) => M3u8Downloader.isM3u8Source(url);

            bool isDirectVideoUrl(String url) {
              return url.isMediaVideo() ||
                  (Uri.tryParse(url)?.path ?? url).isMediaVideo();
            }

            // 0.7.7: nobody is asked during a download, so a server with
            // another voice or other subtitles never stands in for the one
            // that the player would open.
            final offered = value.$1;
            // What was watched is what is kept, and says which voice is meant.
            final watched = YhWatchedServer.among(chapter.id, offered);
            final wanted =
                filmVoice(watched?.quality) ??
                filmVoice(chapter.name) ??
                filmVoice(offered.firstOrNull?.quality);
            final fitting = serversOfVoice(offered, wanted, (v) => v.quality);
            final all = fitting.isEmpty ? offered : fitting;
            if (fitting.isEmpty && offered.isNotEmpty) {
              AppLogger.log(
                '[Tải xuống] Tập "${chapter.name}": không có máy chủ nào đúng loại tiếng của tập, lấy máy chủ đang có',
                logLevel: LogLevel.warning,
              );
            }
            if (all.length < offered.length) {
              AppLogger.log(
                '[Tải xuống] Tập "${chapter.name}": bỏ qua máy chủ khác ngôn ngữ: ${offered.where((v) => !all.contains(v)).map((v) => v.quality).join(', ')}',
              );
            }
            webServers = [
              for (final v in all)
                if (v.url.startsWith(YomiWebStream.prefix) &&
                    YomiWebStream.canLookInto(YomiWebStream.pageOf(v)))
                  v,
            ];
            var servers = [
              for (final v in all)
                if (!v.url.startsWith(YomiWebStream.prefix)) v,
            ];
            // The site's own player included. The others stand in when that
            // does not work.
            if (watched != null && webServers.contains(watched)) {
              spare.addAll(servers);
              servers = [];
              webServers
                ..remove(watched)
                ..insert(0, watched);
              final rest = webServers.sublist(1);
              webServers.removeRange(1, webServers.length);
              final film = await filmFromWeb();
              webServers.addAll(rest);
              if (film != null) {
                spare.remove(film);
                servers = [film];
              }
            } else if (watched != null) {
              final list =
                  isM3u8Url(watched.url) || isM3u8Url(watched.originalUrl);
              bool sameKind(Video v) =>
                  list && (isM3u8Url(v.url) || isM3u8Url(v.originalUrl));
              // Lists and single files are fetched in different ways.
              spare.addAll(servers.where((v) => v != watched && !sameKind(v)));
              servers = [
                watched,
                for (final v in servers)
                  if (v != watched && sameKind(v)) v,
              ];
            }
            if (servers.length == 1 &&
                YomiWebCapture.isCapture(servers.first.url)) {
              captured = servers.first;
              subtitles = captured!.subtitles;
              isOk = true;
              return;
            }
            if (servers.isEmpty && all.isNotEmpty) {
              final onlyYouTube = webServers.isEmpty;
              servers = [?await filmFromWeb()];
              if (servers.isEmpty) {
                final none = tr(
                  'Không tìm thấy phim trong trang web của máy chủ này',
                );
                startFailure = onlyYouTube ? 'YouTube: $none' : none;
                return;
              }
              if (YomiWebCapture.isCapture(servers.first.url)) {
                captured = servers.first;
                subtitles = captured!.subtitles;
                isOk = true;
                return;
              }
            }

            final m3u8Urls = servers
                .where(
                  (element) =>
                      isM3u8Url(element.url) || isM3u8Url(element.originalUrl),
                )
                .toList();
            final nonM3u8Urls = servers
                .where(
                  (element) =>
                      isDirectVideoUrl(element.url) ||
                      isDirectVideoUrl(element.originalUrl),
                )
                .toList();

            if (nonM3u8Urls.isNotEmpty) {
              nonM3U8File = true;
              hasM3U8File = false;
            } else if (m3u8Urls.isNotEmpty) {
              nonM3U8File = false;
              hasM3U8File = true;
            } else if (servers.isNotEmpty) {
              final fallbackHasM3u8 = servers.any(
                (e) =>
                    isM3u8Url(e.url) ||
                    isM3u8Url(e.originalUrl) ||
                    e.url.contains(".m3u") ||
                    e.originalUrl.contains(".m3u"),
              );
              if (fallbackHasM3u8 ||
                  (await Future.wait([
                    for (final video in servers.take(4))
                      M3u8Downloader.answersWithPlaylist(
                        video.url,
                        video.headers,
                      ),
                  ])).contains(true)) {
                hasM3U8File = true;
                nonM3U8File = false;
              } else {
                hasM3U8File = false;
                nonM3U8File = true;
              }
            }

            final List<Video> videosUrls = nonM3U8File
                ? (nonM3u8Urls.isNotEmpty ? nonM3u8Urls : servers)
                : (m3u8Urls.isNotEmpty ? m3u8Urls : servers);

            if (videosUrls.isNotEmpty) {
              AppLogger.log(
                '[Tải xuống] Tập "${chapter.name}": tải từ máy chủ "${videosUrls.first.quality}" (${Uri.tryParse(videosUrls.first.url)?.host ?? ''})',
              );
              subtitles = videosUrls.first.subtitles;
              if (hasM3U8File) {
                m3u8Downloaders = [
                  for (final video in videosUrls) listDownloader(video),
                ];
              } else {
                pageUrls = [PageUrl(videosUrls.first.url)];
                sound = soundOf(videosUrls.first);
                spare.insertAll(0, [
                  for (final v in servers)
                    if (v != videosUrls.first && !spare.contains(v)) v,
                ]);
              }
              videoHeader.addAll(videosUrls.first.headers ?? {});
              isOk = true;
            } else {
              startFailure = "No videos returned by the source";
            }
          })
          .catchError((Object e) {
            startFailure = e is ProtectedFilmException
                ? '$e'
                : "Failed to load the video list: $e";
          });
    } else if (itemType == ItemType.novel && chapter.url != null) {
      final manga = chapter.manga.value!;
      final source = getSource(
        manga.lang!,
        manga.source!,
        manga.sourceId,
        installedOnly: true,
      )!;
      final chapterUrl = "${source.baseUrl}${chapter.url!.getUrlWithoutDomain}";
      final cookie = MClient.getCookiesPref(chapterUrl);
      final headers = htmlHeader;
      if (cookie.isNotEmpty) {
        final userAgent = ref.read(userAgentStateProvider);
        headers.addAll(cookie);
        headers[HttpHeaders.userAgentHeader] = userAgent;
      }
      final res = await http.get(Uri.parse(chapterUrl), headers: headers);
      if (res.headers.containsKey("Location")) {
        novelPage = PageUrl(res.headers["Location"]!);
      } else {
        novelPage = PageUrl(chapterUrl);
      }
      isOk = true;
    }

    // Wait for the source to resolve pages/video — but never forever. Bail on
    // a recorded failure or after a timeout so a bad/unmatched URL surfaces an
    // error instead of a silent, endless stall.
    await Future.doWhile(() async {
      await Future.delayed(const Duration(seconds: 1));
      if (isOk == true || startFailure != null) {
        return false;
      }
      if (DateTime.now().isAfter(startDeadline)) {
        startFailure = "Timed out preparing the download";
        return false;
      }
      return true;
    });

    if (!isOk) {
      if (!isDownloadCancelled(chapter) && away.askAgain()) return false;
      botToast(startFailure ?? "Couldn't start the download");
      await markDownloadFailed(
        chapter,
        startFailure ?? "Couldn't start the download",
      );
      if (callback != null) callback();
      keepAlive.close();
      return true;
    }

    // Cancelled during the (up to 45s) prep wait? Bail before writing files.
    if (isDownloadCancelled(chapter)) {
      keepAlive.close();
      return true;
    }

    // Said before anything is written, not after an hour.
    if (itemType == ItemType.anime) {
      final (free, _) =
          await YomiLocalFolders.diskSpace(chapterDirectory.path) ??
          (1 << 40, 0);
      if (free < 200 << 20) {
        throw FileSystemException(
          '',
          chapterDirectory.path,
          OSError('No space left on device', Platform.isWindows ? 112 : 28),
        );
      }
    }

    // A list need not be called .m3u8.
    Future<bool> isList(Video film) async =>
        !YomiWebCapture.isCapture(film.url) &&
        (M3u8Downloader.isM3u8Source(film.url) ||
            await M3u8Downloader.answersWithPlaylist(film.url, film.headers));

    // Files that go with the film. What an earlier try or another server left
    // must never end up beside, or inside, a new film.
    final filmFile = p.join(mangaMainDirectory.path, "$chapterName.mp4");
    final soundFile = filmSoundPath(filmFile);
    Future<void> dropSound() async {
      for (final name in [soundFile, '$soundFile.part']) {
        final f = File(name);
        if (await f.exists()) await f.delete();
      }
    }

    Future<void> capture(Video first) async {
      await dropSound();
      final output = filmFile;
      for (Video? film = first; film != null;) {
        try {
          lastPersistedPercent = -1;
          // A page does not start its film now: no use in waiting for it.
          if (away.isAway && away.canAskAgain) {
            throw CaptureException(
              tr('Không tìm thấy phim trong trang web của máy chủ này'),
            );
          }
          final found = await YomiWebCapture.save(
            film,
            output: output,
            tempDir: p.join(
              mangaMainDirectory.path,
              m3u8TempDirectoryName('cap:${chapter.id}'),
            ),
            cancelled: () => isDownloadCancelled(chapter),
            // The last step, joining, still has to come.
            onProgress: (done) => setProgress(
              DownloadProgress((done * 98).toInt(), 100, itemType),
            ),
          );
          if (found.isNotEmpty) {
            final page = Uri.tryParse(
              film.url.substring(YomiWebCapture.prefix.length),
            );
            await listDownloader(
              Video(
                film.url,
                film.quality,
                film.url,
                headers: {
                  ...?film.headers,
                  if (page != null) 'Referer': '${page.origin}/',
                },
                subtitles: found,
              ),
            ).saveSubtitles();
          }
          break;
        } catch (e) {
          if (onlyInPage.isEmpty ||
              isStorageFull(e) ||
              isDownloadCancelled(chapter)) {
            rethrow;
          }
          film = YomiWebCapture.videoFor(onlyInPage.removeAt(0));
        }
      }
      await setProgress(DownloadProgress(1, 1, itemType, isCompleted: true));
    }

    // A single film is written to one file, kept for the next try unless the
    // download was called off. The worker may hold it a moment longer.
    Future<void> dropPartOfCancelled() async {
      if (itemType != ItemType.anime || !isDownloadCancelled(chapter)) return;
      for (var i = 0; i < 10; i++) {
        try {
          // The picture comes first: alone it would pass for a whole film.
          for (final name in ['$filmFile.part', filmFile]) {
            final f = File(name);
            if (await f.exists()) await f.delete();
          }
          await dropSound();
          return;
        } catch (_) {
          await Future<void>.delayed(const Duration(milliseconds: 500));
        }
      }
    }

    PageUrl? soundPage(Track? track, Map<String, String>? headers) {
      final url = track?.file?.trim() ?? '';
      return url.startsWith('http')
          ? PageUrl(url, headers: headers, fileName: soundFile)
          : null;
    }

    // One file with both, for other players too. Left side by side when the
    // two cannot be joined: the app's player opens them together.
    Future<void> joinSound() async {
      final film = filmFile, apart = soundFile, part = '$filmFile.part';
      if (!await File(apart).exists() || !await File(film).exists()) return;
      try {
        if (await Isolate.run(() => joinFragmentedMp4([film, apart], part))) {
          await File(part).rename(film);
          await File(apart).delete();
        }
      } catch (e) {
        AppLogger.log(
          '[Tải xuống] Không ghép được tiếng vào phim, để hai tệp cạnh nhau: $e',
          logLevel: LogLevel.warning,
        );
        try {
          if (await File(part).exists()) await File(part).delete();
        } catch (_) {}
      }
    }

    // "Downloaded" is only said when the sound is in its place too.
    void whileFilmComes(DownloadProgress p) {
      if (itemType == ItemType.anime && p.isCompleted) return;
      setProgress(p);
    }

    // A film found inside a server's web page, after the other servers failed.
    Future<void> downloadFoundFilm(Video film) async {
      void progress(DownloadProgress p) {
        setProgress(p);
      }

      lastPersistedPercent = -1;
      if (YomiWebCapture.isCapture(film.url)) {
        await capture(film);
        return;
      }
      if (await isList(film)) {
        await listDownloader(film).download(progress);
        return;
      }
      await dropSound();
      try {
        await MDownloader(
          chapter: chapter,
          pageUrls: [
            PageUrl(
              film.url,
              headers: film.headers,
              fileName: p.join(mangaMainDirectory.path, "$chapterName.mp4"),
            ),
            ?soundPage(soundOf(film), film.headers),
          ],
          subtitles: film.subtitles,
          subDownloadDir: subtitleDirectoryBase,
        ).download(whileFilmComes);
        await joinSound();
        await setProgress(DownloadProgress(1, 1, itemType, isCompleted: true));
      } catch (_) {
        await dropPartOfCancelled();
        rethrow;
      }
    }

    // Goes through the servers that are left. The first error is the one that
    // is reported: it is about the server that was asked for.
    Future<void> downloadFromTheRest(Object error, StackTrace trace) async {
      while (true) {
        if (isStorageFull(error) || isDownloadCancelled(chapter)) break;
        final film = await filmFromWeb();
        if (film == null) break;
        AppLogger.log(
          '[Tải xuống] Không tải được tập "${chapter.name}", thử máy chủ "${film.quality}": $error',
          logLevel: LogLevel.warning,
        );
        try {
          await downloadFoundFilm(film);
          return;
        } catch (e) {
          if (isStorageFull(e) || isDownloadCancelled(chapter)) rethrow;
        }
      }
      Error.throwWithStackTrace(error, trace);
    }

    if (captured != null) {
      try {
        await capture(captured!);
      } catch (e, s) {
        await downloadFromTheRest(e, s);
      }
    } else if (pageUrls.isNotEmpty) {
      // A stalled or failed attempt can leave a partial single-file download
      // (anime .mp4, novel .html) on disk. The existence check below would then
      // treat it as already downloaded and mark it complete — a truncated but
      // "finished" file. If this chapter's download record is not actually
      // complete, delete any such leftover first so it re-downloads fresh.
      final downloadRecord = downloadRepository.getById(chapter.id!);
      if (!(downloadRecord?.isDownload ?? false)) {
        for (final leftover in [
          File(p.join(mangaMainDirectory.path, "$chapterName.mp4")),
          File(p.join(mangaMainDirectory.path, "$chapterName.html")),
        ]) {
          if (leftover.existsSync()) {
            try {
              leftover.deleteSync();
            } catch (_) {
              // Held open, by the player for one: it must not pass for the
              // film that is being asked for.
              if (itemType == ItemType.anime) rethrow;
            }
          }
        }
        if (itemType == ItemType.anime) await dropSound();
      }
      bool cbzFileExist =
          (await File(p.join(mangaMainDirectory.path, "${chapter.name}.cbz"))
                  .exists() ||
              await File(p.join(mangaMainDirectory.path, "$chapterName.cbz"))
                  .exists()) &&
          ref.read(saveAsCBZArchiveStateProvider);
      bool mp4FileExist = await File(
        p.join(mangaMainDirectory.path, "$chapterName.mp4"),
      ).exists();
      bool htmlFileExist = await File(
        p.join(mangaMainDirectory.path, "$chapterName.html"),
      ).exists();
      if (!cbzFileExist && itemType == ItemType.manga ||
          !mp4FileExist && itemType == ItemType.anime ||
          !htmlFileExist && itemType == ItemType.novel) {
        final mainDirectory = (await storageProvider.getDirectory())!;
        storageProvider.createDirectorySafely(mainDirectory.path);
        for (var index = 0; index < pageUrls.length; index++) {
          if (Platform.isAndroid) {
            if (!(await File(p.join(mainDirectory.path, ".nomedia"))
                .exists())) {
              await File(p.join(mainDirectory.path, ".nomedia")).create();
            }
          }
          final page = pageUrls[index];
          final cookie = MClient.getCookiesPref(page.url);
          final headers = itemType == ItemType.manga
              ? ref.read(
                  headersProvider(
                    source: manga.source!,
                    lang: manga.lang!,
                    sourceId: manga.sourceId,
                  ),
                )
              : itemType == ItemType.anime
              ? videoHeader
              : htmlHeader;
          if (cookie.isNotEmpty) {
            final userAgent = ref.read(userAgentStateProvider);
            headers.addAll(cookie);
            headers[HttpHeaders.userAgentHeader] = userAgent;
          }
          Map<String, String> pageHeaders = headers;
          pageHeaders.addAll(page.headers ?? {});

          if (itemType == ItemType.manga) {
            final existing = findDownloadedPageFile(chapterDirectory, index);
            if (existing == null) {
              pages.add(
                PageUrl(
                  page.url.trim(),
                  headers: pageHeaders,
                  // No extension - the real one is only knowable once the
                  // response arrives (see download_isolate_pool.dart), which
                  // appends whatever detectImageExtension() finds. Every
                  // later lookup goes through findDownloadedPageFile, not
                  // this literal path.
                  fileName: p.join(chapterDirectory.path, padIndex(index)),
                ),
              );
            }
          } else if (itemType == ItemType.anime) {
            final file = File(
              p.join(mangaMainDirectory.path, "$chapterName.mp4"),
            );
            if (!file.existsSync()) {
              pages.add(
                PageUrl(
                  page.url.trim(),
                  headers: pageHeaders,
                  fileName: p.join(mangaMainDirectory.path, "$chapterName.mp4"),
                ),
              );
            }
          }
        }
      }

      if (pages.isEmpty && pageUrls.isNotEmpty) {
        await processConvert();
        savePageUrls();
        await setProgress(DownloadProgress(1, 1, itemType, isCompleted: true));
      } else {
        savePageUrls();
        if (itemType == ItemType.anime) {
          final apart = soundPage(sound, pages.first.headers);
          if (apart != null) pages.add(apart);
        }
        try {
          await MDownloader(
            chapter: chapter,
            pageUrls: pages,
            subtitles: subtitles,
            subDownloadDir: subtitleDirectoryBase,
          ).download(whileFilmComes);
          if (itemType == ItemType.anime) {
            if (sound != null) await joinSound();
            await setProgress(
              DownloadProgress(1, 1, itemType, isCompleted: true),
            );
          }
        } catch (e, s) {
          await dropPartOfCancelled();
          if (itemType != ItemType.anime) rethrow;
          await downloadFromTheRest(e, s);
        }
        await exportCoverFromDownloadedPages();
      }
    } else if (itemType == ItemType.novel) {
      final file = File(p.join(chapterDirectory.path, "$chapterName.html"));
      if (!file.existsSync() && novelPage != null) {
        final source = getSource(
          manga.lang!,
          manga.source!,
          manga.sourceId,
          installedOnly: true,
        )!;
        p.join(chapterDirectory.path, "$chapterName.html");
        final html = await withExtensionService(
          source,
          ref.read(androidProxyServerStateProvider),
          (service) =>
              service.getHtmlContent(chapter.manga.value!.name!, chapter.url!),
        );
        if (html.isNotEmpty) {
          await file.writeAsString(html);
          await setProgress(
            DownloadProgress(1, 1, itemType, isCompleted: true),
          );
        } else {
          // 0.2.3: an empty chapter used to stay "downloading" silently
          throw Exception('Tiện ích trả về nội dung chương rỗng');
        }
      } else {
        await setProgress(DownloadProgress(1, 1, itemType, isCompleted: true));
      }
    } else if (hasM3U8File) {
      ProtectedFilmException? protected;
      for (var i = 0; i < m3u8Downloaders.length; i++) {
        final downloader = m3u8Downloaders[i];
        try {
          lastPersistedPercent = -1;
          await downloader.download((progress) {
            setProgress(progress);
          });
          for (final failed in m3u8Downloaders.take(i)) {
            await failed.discardPartial();
          }
          break;
        } catch (e) {
          if (isDownloadCancelled(chapter)) {
            // Nobody will carry on with these pieces.
            for (final d in m3u8Downloaders) {
              await d.discardPartial();
            }
            rethrow;
          }
          if (isStorageFull(e)) rethrow;
          if (e is ProtectedFilmException) protected = e;
          if (i == m3u8Downloaders.length - 1) {
            final film = await filmFromWeb();
            // A lock says more than the network error of another server.
            if (film == null && protected != null) throw protected;
            if (film == null) rethrow;
            if (!await isList(film)) {
              await downloadFoundFilm(film);
              for (final failed in m3u8Downloaders) {
                await failed.discardPartial();
              }
              break;
            }
            m3u8Downloaders.add(listDownloader(film));
          }
          AppLogger.log(
            '[Tải xuống] Máy chủ ${i + 1}/${m3u8Downloaders.length} không tải được tập "${chapter.name}", thử máy chủ kế tiếp: $e',
            logLevel: LogLevel.warning,
          );
        }
      }
    }
    if (callback != null) {
      callback();
    }
    await deleteEmptyAnimeEpisodeDirectory();
    await ref.read(scanLocalLibraryProvider.future);
    keepAlive.close();
  } catch (e) {
    // Surface the failure instead of swallowing it — a silent catch here is
    // exactly how "downloads just don't start" stays invisible.
    if (isDownloadCancelled(chapter)) {
      await markDownloadFailed(chapter);
    } else if (!isStorageFull(e) &&
        e is! ProtectedFilmException &&
        away.askAgain()) {
      return false;
    } else {
      botToast(
        tr('Không tải được: {p0}', {
          'p0': '${chapter.name ?? ''} – ${shortDownloadError(e)}',
        }),
        kind: YhNoticeKind.error,
      );
      await markDownloadFailed(
        chapter,
        e is MDownloaderException && e.originalError != null
            ? '${e.message}: ${e.originalError}'
            : e,
      );
    }
    if (callback != null) callback();
    keepAlive.close();
  } finally {
    if (acquired) DownloadGate.instance.release(sourceKey);
    keepAlive.close();
  }
  return true;
}

@riverpod
Future<void> processDownloads(Ref ref, {bool? useWifi}) async {
  final keepAlive = ref.keepAlive();
  try {
    // Fire in the user's manual queue order (#514) so the initial slots go to
    // the highest-priority chapters; the gate then keeps honoring live reorders
    // as later slots free.
    final ongoingDownloads = DownloadQueueOrder.sorted(
      await downloadRepository.getPendingStarted(),
    );
    if (!ref.mounted) return;
    // Kick off every pending download. The shared DownloadGate enforces the
    // concurrency limit, per-source serialization (#645), the start delay
    // (#621) and the manual order (#514), so they can all be fired at once and
    // will queue themselves instead of being paced here (which used to block on
    // the main isolate).
    for (final downloadItem in ongoingDownloads) {
      if (!downloadItem.chapter.isLoaded) {
        try {
          downloadItem.chapter.loadSync();
        } catch (e) {
          AppLogger.log(
            '[Tải xuống] Không đọc được chương trong hàng chờ: $e',
            logLevel: LogLevel.warning,
          );
        }
      }
      final chapter = downloadItem.chapter.value;
      if (chapter == null) continue;
      if (isDownloadScheduled(chapter.id)) continue;
      final provider = downloadChapterProvider(
        chapter: chapter,
        useWifi: useWifi,
      );
      ref.invalidate(provider);
      ref.read(provider);
    }
  } catch (error) {
    AppLogger.log(
      '[Tải xuống] Không khởi động được hàng chờ tải xuống: $error',
      logLevel: LogLevel.error,
    );
    botToast('Could not start download queue: $error');
  } finally {
    keepAlive.close();
  }
}
