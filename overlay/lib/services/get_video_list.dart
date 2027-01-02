import 'dart:async';
import 'dart:io';

import 'package:mangayomi/yomihub/player/mpv_conf_fix.dart';
import 'package:mangayomi/yomihub/player/start_timeline.dart';
import 'package:mangayomi/yomihub/merge/chapter_origins.dart';
import 'package:mangayomi/utils/log/logger.dart';

import 'package:mangayomi/repositories/download_repository.dart';

import 'package:mangayomi/models/chapter.dart';
import 'package:mangayomi/models/video.dart';
import 'package:mangayomi/modules/library/providers/file_scanner.dart';
import 'package:mangayomi/modules/more/settings/browse/providers/browse_state_provider.dart';
import 'package:mangayomi/modules/more/settings/player/providers/player_state_provider.dart';
import 'package:mangayomi/providers/storage_provider.dart';
import 'package:mangayomi/services/downloaded_chapter.dart';
import 'package:mangayomi/services/download_manager/m3u8/m3u8_downloader.dart'
    show filmSoundPath;
import 'package:mangayomi/services/isolate_service.dart';
import 'package:mangayomi/services/torrent_server.dart';
import 'package:mangayomi/utils/utils.dart';
import 'package:mangayomi/utils/extensions/string_extensions.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:path/path.dart' as p;

import '../models/source.dart';
part 'get_video_list.g.dart';

/// The film is on the device, but the app may not read it. The player only
/// showed a black picture at 00:00 (0.7.5).
class LocalFilmDeniedException implements Exception {
  const LocalFilmDeniedException();
  @override
  String toString() => 'LocalFilmDeniedException';
}

/// Throws [LocalFilmDeniedException] when the system refuses to open [path].
Future<void> checkLocalFilmReadable(
  String path, {
  Future<void> Function(String path)? open,
}) async {
  try {
    await (open ?? (p) async => (await File(p).open()).close())(path);
  } on FileSystemException catch (e) {
    // EPERM, EACCES; anything else is told by the player.
    if (const {1, 13}.contains(e.osError?.errorCode)) {
      throw const LocalFilmDeniedException();
    }
  }
}

/// The servers of the next episode, asked for while this one is ending: the
/// source alone often took 2–5 s before the next film could even be opened.
class NextEpisodeServers {
  static const _freshFor = Duration(minutes: 4);
  static ({String key, DateTime at, Future<List<Video>> servers})? _ready;

  static String _key(Source? source, Chapter episode) =>
      '${source?.id ?? '${source?.name}/${source?.lang}'}|${episode.url}';

  static void ask(
    Source? source,
    Chapter episode,
    Future<List<Video>> Function() load, {
    DateTime? now,
  }) {
    final key = _key(source, episode);
    final at = now ?? DateTime.now();
    final ready = _ready;
    if (ready != null &&
        ready.key == key &&
        at.difference(ready.at) <= _freshFor) {
      return;
    }
    final servers = load();
    // A failure is told when the episode is opened and asks again.
    servers.ignore();
    _ready = (key: key, at: at, servers: servers);
  }

  /// Given out once, so that "Retry" asks the source again.
  static Future<List<Video>?> take(
    Source? source,
    Chapter episode, {
    DateTime? now,
  }) async {
    final ready = _ready;
    if (ready == null || ready.key != _key(source, episode)) return null;
    _ready = null;
    // Addresses with a signature do not live long.
    if ((now ?? DateTime.now()).difference(ready.at) > _freshFor) return null;
    try {
      final servers = await ready.servers;
      return servers.isEmpty ? null : servers;
    } catch (_) {
      return null;
    }
  }
}

/// Only for an episode that has to be streamed from a source.
Future<void> askNextEpisodeServers(Chapter episode, String proxyServer) async {
  final manga = episode.manga.value;
  final url = episode.url;
  if (manga == null || url == null || url.isEmpty) return;
  if ((manga.isLocalArchive ?? false) || manga.source == 'torrent') return;
  if (downloadRepository.getByChapterId(episode.id)?.isDownload == true) return;
  final source = ChapterOrigins.sourceFor(episode);
  if (source == null ||
      source.isTorrent ||
      (source.name ?? '').contains('(Torrent')) {
    return;
  }
  NextEpisodeServers.ask(
    source,
    episode,
    () => getIsolateService.get<List<Video>>(
      url: url,
      source: source,
      serviceType: 'getVideoList',
      proxyServer: proxyServer,
    ),
  );
}

@riverpod
Future<(List<Video>, bool, List<String>, Directory?)> getVideoList(
  Ref ref, {
  required Chapter episode,
}) async {
  (List<Video>, bool, List<String>, Directory?) result;
  final keepAlive = ref.keepAlive();
  try {
    final storageProvider = StorageProvider();
    // Only touch the (public) mpv config dir when the mpv-config feature is on.
    // Otherwise a fresh install with no all-files access would hit a permission
    // error just for streaming an episode — the dir was being created on every
    // play even though useMpvConfig defaults to false. See #740.
    final useMpvConfig = ref.read(useMpvConfigStateProvider);
    final mpvDirectory = useMpvConfig
        ? await storageProvider.getMpvDirectory()
        : null;
    if (mpvDirectory != null) await repairMpvConf(mpvDirectory);
    final isLocalArchive =
        episode.manga.value!.isLocalArchive! &&
        episode.manga.value!.source != "torrent";
    // Episodes downloaded on the builds that sent downloads to a local folder
    // are still in that folder, so look there as well as in the downloads
    // directory rather than only where new downloads land.
    final episodeFileName =
        "${episode.name!.replaceForbiddenCharacters(' ')}.mp4";
    final candidateDirectories = await downloadedMangaDirectories(episode);
    var downloadedDirectory = candidateDirectories.first;
    for (final directory in candidateDirectories) {
      if (await File(p.join(directory.path, episodeFileName)).exists()) {
        downloadedDirectory = directory;
        break;
      }
    }
    final mp4animePath = p.join(downloadedDirectory.path, episodeFileName);
    final resolvedArchivePath = episode.archivePath?.isNotEmpty ?? false
        ? await resolveLocalArchivePath(episode.archivePath!)
        : null;
    List<String> infoHashes = [];
    // A partial file from a failed download is not a playable local source.
    final incomplete =
        downloadRepository.getByChapterId(episode.id)?.isDownload == false;
    if ((!incomplete && await File(mp4animePath).exists()) || isLocalArchive) {
      final animeDir =
          resolvedArchivePath != null && episode.manga.value?.source == "local"
          ? Directory(p.dirname(resolvedArchivePath))
          : null;
      final chapterDirectory = (await storageProvider.getMangaChapterDirectory(
        episode,
        mangaMainDirectory: animeDir ?? downloadedDirectory,
      ))!;
      final path = isLocalArchive ? resolvedArchivePath : mp4animePath;
      if (Platform.isAndroid && path != null) {
        await checkLocalFilmReadable(path);
      }
      final subtitlesDir = Directory(
        p.join('${chapterDirectory.path}_subtitles'),
      );
      List<Track> subtitles = [];
      if (await subtitlesDir.exists()) {
        await for (final element in subtitlesDir.list()) {
          if (element is File) {
            final subtitle = Track(
              label: element.uri.pathSegments.last.replaceAll('.srt', ''),
              file: element.uri.toString(),
            );
            subtitles.add(subtitle);
          }
        }
      }
      keepAlive.close();
      return (
        [
          Video(
            path!,
            episode.name!,
            path,
            subtitles: subtitles,
            // 0.7.6: sound that could not be put into the film's own file.
            audios: [
              if (await File(filmSoundPath(path)).exists())
                Track(file: filmSoundPath(path), label: 'Audio'),
            ],
          ),
        ],
        true,
        infoHashes,
        mpvDirectory,
      );
    }
    final source = ChapterOrigins.sourceFor(episode);
    final proxyServer = ref.read(androidProxyServerStateProvider);

    final isMihonTorrent =
        source?.sourceCodeLanguage == SourceCodeLanguage.mihon &&
        source!.name!.contains("(Torrent");
    if ((source?.isTorrent ?? false) ||
        episode.manga.value!.source == "torrent" ||
        isMihonTorrent) {
      List<Video> list = [];

      List<Video> torrentList = [];
      if (episode.archivePath?.isNotEmpty ?? false) {
        final (videos, infohash) = await MTorrentServer().getTorrentPlaylist(
          episode.url,
          episode.archivePath,
        );
        keepAlive.close();
        final hashes = <String>{};
        if (infohash != null && infohash.isNotEmpty) {
          hashes.add(infohash);
        }
        for (var video in videos) {
          final h = Uri.tryParse(video.url)?.queryParameters['infohash'];
          if (h != null && h.isNotEmpty) {
            hashes.add(h);
          }
        }
        return (videos, false, hashes.toList(), mpvDirectory);
      }

      try {
        list = await getIsolateService.get<List<Video>>(
          url: episode.url!,
          source: source,
          serviceType: 'getVideoList',
          proxyServer: proxyServer,
        );
      } catch (e) {
        list = [Video(episode.url!, episode.name!, episode.url!)];
      }

      for (var v in list) {
        final (videos, infohash) = await MTorrentServer().getTorrentPlaylist(
          v.url,
          episode.archivePath,
        );
        if (infohash != null &&
            infohash.isNotEmpty &&
            !infoHashes.contains(infohash)) {
          infoHashes.add(infohash);
        }
        for (var video in videos) {
          torrentList.add(
            video..quality = video.quality.substringBeforeLast("."),
          );
          final videoHash = Uri.tryParse(video.url)
              ?.queryParameters['infohash'];
          if (videoHash != null &&
              videoHash.isNotEmpty &&
              !infoHashes.contains(videoHash)) {
            infoHashes.add(videoHash);
          }
        }
      }
      keepAlive.close();
      return (torrentList, false, infoHashes, mpvDirectory);
    }

    final asked = Stopwatch()..start();
    final startKey = '${episode.id}';
    YhStartTimeline.begin(startKey);
    final List<Video> list =
        await NextEpisodeServers.take(source, episode) ??
        await getIsolateService.get<List<Video>>(
          url: episode.url!,
          source: source,
          serviceType: 'getVideoList',
          proxyServer: proxyServer,
        );
    YhStartTimeline.mark(startKey, YhStartStep.list);
    if (list.isEmpty) {
      AppLogger.log(
        '[Trình phát] Nguồn "${source?.name}" không trả về máy chủ nào sau ${asked.elapsed.inSeconds} giây – tập "${episode.name}"',
        logLevel: LogLevel.warning,
      );
    }
    List<Video> videos = [];

    for (var video in list) {
      if (!videos.any((element) => element.quality == video.quality)) {
        videos.add(video);
      }
    }

    result = (videos, false, infoHashes, mpvDirectory);

    keepAlive.close();
    return result;
  } catch (e) {
    keepAlive.close();
    rethrow;
  }
}
