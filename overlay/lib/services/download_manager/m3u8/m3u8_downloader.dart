import 'dart:developer';
import 'dart:convert';

import 'package:crypto/crypto.dart';

import 'dart:io';
import 'dart:async';
import 'dart:isolate';

import 'package:flutter/foundation.dart';
import 'package:mangayomi/models/chapter.dart';
import 'package:mangayomi/models/video.dart';
import 'package:http/http.dart' as http;
import 'package:mangayomi/services/http/m_client.dart';
import 'package:mangayomi/services/http/rhttp/src/model/settings.dart';
import 'package:mangayomi/services/download_manager/m3u8/models/download.dart';
import 'package:mangayomi/services/download_manager/m3u8/models/ts_info.dart';
import 'package:mangayomi/services/download_manager/download_isolate_pool.dart';
import 'package:mangayomi/services/download_manager/m_downloader.dart';
import 'package:mangayomi/utils/log/logger.dart';
import 'package:mangayomi/yomihub/player/player_net.dart';
import 'package:mangayomi/yomihub/video/dash_media.dart';
import 'package:mangayomi/yomihub/video/fmp4_join.dart';
import 'package:mangayomi/yomihub/video/hls_media.dart';
import 'package:mangayomi/yomihub/video/hls_subtitles.dart';
import 'package:path/path.dart' as path;

class M3u8Downloader {
  final String m3u8Url;
  final String downloadDir;
  final Map<String, String>? headers;
  final String fileName;
  final int concurrentDownloads;
  final Chapter chapter;
  final List<Track>? subtitles;
  final String? subDownloadDir;

  /// The languages wanted for the sound, best first ("vi,en").
  final String preferredAudio;

  /// Subtitles that the film's own list names.
  final _ownSubtitles = <({String label, String url})>[];

  static var httpClient = MClient.httpClient(
    settings: const ClientSettings(
      throwOnStatusCode: false,
      tlsSettings: TlsSettings(verifyCertificates: false),
    ),
  );

  /// True when [raw] is an RFC-2397 `data:` URI (such as
  /// `data:application/x-mpegURL;base64,...`).
  static bool isDataUri(String raw) =>
      raw.trimLeft().toLowerCase().startsWith('data:');

  /// Decodes raw bytes from an RFC-2397 `data:` URI, or returns null when invalid.
  static Uint8List? decodeDataUriBytes(String raw) {
    final trimmed = raw.trim();
    if (!isDataUri(trimmed)) return null;
    final comma = trimmed.indexOf(',');
    if (comma <= 5) return null;
    final meta = trimmed.substring(5, comma).toLowerCase();
    final payload = trimmed.substring(comma + 1);
    final isBase64 = meta.split(';').any((part) => part.trim() == 'base64');
    try {
      final List<int> bytes;
      if (isBase64) {
        final normalized = payload
            .replaceAll(RegExp(r'\s+'), '')
            .replaceAll('-', '+')
            .replaceAll('_', '/');
        bytes = base64Decode(base64.normalize(normalized));
      } else {
        bytes = utf8.encode(Uri.decodeComponent(payload));
      }
      if (bytes.isEmpty) return null;
      return Uint8List.fromList(bytes);
    } catch (_) {
      return null;
    }
  }

  /// Decodes a `data:` URI containing an HLS `.m3u8` playlist, or null if not HLS.
  static String? decodeDataM3u8Uri(String raw) {
    final trimmed = raw.trim();
    if (!isDataUri(trimmed)) return null;
    final comma = trimmed.indexOf(',');
    if (comma <= 5) return null;
    final meta = trimmed.substring(5, comma).toLowerCase();
    final bytes = decodeDataUriBytes(trimmed);
    if (bytes == null) return null;
    final text = utf8.decode(bytes, allowMalformed: true);
    if (meta.contains('mpegurl') ||
        meta.contains('m3u8') ||
        text.trimLeft().startsWith('#EXTM3U')) {
      return text;
    }
    return null;
  }

  /// True when [url] points to an `.m3u8`/`.m3u` playlist or an inline HLS `data:` URI.
  static bool isM3u8Source(String url) {
    // 0.7.6: a DASH list is read the same way, part by part.
    if (isDashSource(url)) return true;
    if (isDataUri(url)) {
      return decodeDataM3u8Uri(url) != null;
    }
    final parsedPath = (Uri.tryParse(url)?.path ?? url).toLowerCase();
    return parsedPath.endsWith('.m3u8') ||
        parsedPath.endsWith('.m3u') ||
        url.toLowerCase().contains('.m3u8');
  }

  static bool isDashSource(String url) =>
      !isDataUri(url) &&
      YomiPlayerNet.originOf(url).path.toLowerCase().endsWith('.mpd');

  /// True when the host answers [url] with a playlist, whatever its address
  /// looks like. NguonC's hosts serve playlists without ".m3u8": the list
  /// itself was saved as the film and marked as downloaded.
  static Future<bool> answersWithPlaylist(
    String url,
    Map<String, String>? headers, {
    Duration timeout = const Duration(seconds: 10),
  }) async {
    if (!url.startsWith('http')) return false;
    Future<bool> ask({bool again = true}) async {
      final request = http.Request(
        'GET',
        Uri.parse(await YomiPlayerNet.resolveNetworkStreamUrl(url, headers)),
      )..headers.addAll(headers ?? {});
      final response = await httpClient.send(request);
      if (again &&
          response.statusCode == 403 &&
          await YomiPlayerNet.checkNeedsHttp2On403(url, headers: headers)) {
        await response.stream.listen((_) {}).cancel();
        return ask(again: false);
      }
      final isList =
          response.statusCode >= 200 &&
          response.statusCode < 300 &&
          (response.headers['content-type'] ?? '').toLowerCase().contains(
            'mpegurl',
          );
      // Read no further than the first bytes: it may be a whole film.
      final head = <int>[];
      await for (final chunk in response.stream) {
        head.addAll(chunk.take(64));
        if (isList || head.length >= 16) break;
      }
      return isList || startsLikePlaylist(head);
    }

    try {
      return await ask().timeout(timeout);
    } catch (_) {
      return false;
    }
  }

  M3u8Downloader({
    required this.m3u8Url,
    required this.downloadDir,
    required this.fileName,
    this.headers,
    required this.chapter,
    this.concurrentDownloads = 4,
    required this.subtitles,
    this.subDownloadDir,
    this.preferredAudio = '',
  });

  void _log(String message) {
    if (kDebugMode) {
      log('[M3u8Downloader] $message');
    }
    AppLogger.log(message);
  }

  void close() {
    DownloadIsolatePool.instance.cancelTask('m3u8_${chapter.id}');
    isolateChapsSendPorts.remove('${chapter.id}');
  }

  /// A film host can answer 404 for a moment, until its cache holds the file:
  /// three tries in a row all met it (a.kvp1202.com, 24/12).
  @visibleForTesting
  static List<Duration> retryPauses = const [
    Duration(seconds: 1),
    Duration(seconds: 3),
  ];

  Future<T> _withRetry<T>(Future<T> Function() operation) async {
    int attempts = 0;
    while (true) {
      try {
        attempts++;
        return await operation().timeout(const Duration(seconds: 30));
      } catch (e) {
        if (attempts >= 3) {
          throw M3u8DownloaderException('Operation failed after 3 attempts', e);
        }
        await Future<void>.delayed(retryPauses[attempts - 1]);
      }
    }
  }

  @visibleForTesting
  Future<List<TsInfo>> segmentsForTest() async {
    final (video, audio) = await _getTsList();
    return [...video, ...audio];
  }

  /// The parts of the picture, and those of the sound when the source keeps
  /// it apart.
  Future<(List<TsInfo>, List<TsInfo>)> _getTsList() async {
    try {
      final List<HlsPart> video, audio;
      final dash = await _getDashFilm();
      if (dash != null) {
        video = await _splitWholeFile(dash.video);
        audio = await _splitWholeFile(dash.audio);
      } else {
        final (playlistUri, body, audioUrl) = await _getMediaPlaylist();
        video = parseHlsParts(playlistUri.toString(), body);
        if (audioUrl == null) {
          audio = const [];
        } else {
          final list = await _withRetry(() => _getM3u8Body(audioUrl));
          audio = parseHlsParts(
            YomiPlayerNet.originOf(audioUrl).toString(),
            list,
          );
        }
      }
      final keys = <String, Uint8List>{};
      for (final url in {
        for (final p in [...video, ...audio]) ?p.keyUrl,
      }) {
        keys[url] = await _getKey(url);
      }
      List<TsInfo> named(List<HlsPart> parts, String prefix) => [
        for (final (i, p) in parts.indexed)
          TsInfo(
            '$prefix${i + 1}',
            p.url,
            rangeStart: p.rangeStart,
            rangeEnd: p.rangeEnd,
            key: p.keyUrl == null ? null : keys[p.keyUrl],
            iv: p.iv,
          ),
      ];
      final parts = await _routeSegments([
        ...named(video, 'TS_'),
        ...named(audio, 'AU_'),
      ]);
      _log(
        'Total parts to download: ${video.length}'
        '${audio.isEmpty ? '' : ' + ${audio.length} (sound)'}'
        '${keys.isEmpty ? '' : ', ${keys.length} key(s)'}',
      );
      return (parts.sublist(0, video.length), parts.sublist(video.length));
    } on ProtectedFilmException {
      rethrow;
    } catch (e) {
      throw M3u8DownloaderException('Failed to get TS list', e);
    }
  }

  Future<DashFilm?> _getDashFilm() async {
    if (isDataUri(m3u8Url)) return null;
    if (!isDashSource(m3u8Url)) return null;
    final response = await _withRetry(() => _get(m3u8Url));
    final body = utf8.decode(response.bodyBytes, allowMalformed: true);
    if (response.statusCode >= 300 || !body.contains('<MPD')) {
      throw M3u8DownloaderException(
        '${YomiPlayerNet.originOf(m3u8Url).host} did not return a DASH list '
        '(HTTP ${response.statusCode})',
      );
    }
    return parseDashFilm(
      YomiPlayerNet.originOf(m3u8Url).toString(),
      body,
      preferred: preferredAudio,
    );
  }

  static const _pieceBytes = 8 << 20;

  /// A film in one file is fetched in pieces, so that it shows its progress
  /// and goes on after a break.
  Future<List<HlsPart>> _splitWholeFile(List<HlsPart> parts) async {
    if (parts.length != 1 || parts.single.rangeStart != null) return parts;
    final url = parts.single.url;
    try {
      final request =
          http.Request(
              'GET',
              Uri.parse(
                await YomiPlayerNet.resolveNetworkStreamUrl(url, headers),
              ),
            )
            ..headers.addAll(headers ?? {})
            ..headers['Range'] = 'bytes=0-0';
      final response = await httpClient
          .send(request)
          .timeout(const Duration(seconds: 15));
      await response.stream.listen((_) {}).cancel();
      final total = int.tryParse(
        (response.headers['content-range'] ?? '').split('/').last,
      );
      if (response.statusCode != 206 || total == null || total <= 0) {
        return parts;
      }
      return [
        for (var at = 0; at < total; at += _pieceBytes)
          HlsPart(
            url,
            rangeStart: at,
            rangeEnd: at + _pieceBytes < total
                ? at + _pieceBytes - 1
                : total - 1,
          ),
      ];
    } catch (_) {
      return parts;
    }
  }

  Future<Uint8List> _getKey(String url) async {
    if (isDataUri(url)) {
      final bytes = decodeDataUriBytes(url);
      if (bytes != null && bytes.length == 16) return bytes;
      throw M3u8DownloaderException('Failed to decode the key');
    }
    return _withRetry(() async {
      final response = await _get(url);
      if (response.statusCode != 200 || response.bodyBytes.length != 16) {
        throw M3u8DownloaderException(
          'Failed to load the key from ${YomiPlayerNet.originOf(url).host} '
          '(HTTP ${response.statusCode})',
        );
      }
      return Uint8List.fromList(response.bodyBytes);
    });
  }

  // Do not repeat the episode title: Windows directory enumeration can fail
  // on the resulting long path even when segment writes succeeded.
  //
  // 0.7.6: "2:" because up to 0.7.5 the last quality of a list was taken, not
  // the best one. Pieces of the two must not end up in one film.
  String get _tempDir => path.join(
    path.dirname(fileName),
    m3u8TempDirectoryName('2:${chapter.id}:$m3u8Url'),
  );

  Future<void> _dropOldPieces() async {
    try {
      final dir = Directory(
        path.join(
          path.dirname(fileName),
          m3u8TempDirectoryName('${chapter.id}:$m3u8Url'),
        ),
      );
      if (await dir.exists()) await dir.delete(recursive: true);
    } catch (e) {
      _log('Warning: Failed to clean up temporary directory: $e');
    }
  }

  /// Drops the segments kept for a later try, once another server has the film.
  Future<void> discardPartial() async {
    await _dropOldPieces();
    try {
      final dir = Directory(_tempDir);
      if (await dir.exists()) await dir.delete(recursive: true);
    } catch (e) {
      _log('Warning: Failed to clean up temporary directory: $e');
    }
  }

  Future<void> download(void Function(DownloadProgress) onProgress) async {
    final tempDir = _tempDir;

    try {
      final (video, audio) = await _getTsList();

      if (video.isEmpty) {
        throw M3u8DownloaderException('Playlist contains no media segments');
      }
      final tsList = [...video, ...audio];
      await _dropOldPieces();
      // Not earlier: a server without a playlist left an empty folder behind.
      await Directory(tempDir).create(recursive: true);
      // A joining that was cut off (app closed) cannot be continued.
      final cutOff = File('$fileName.part');
      if (await cutOff.exists()) await cutOff.delete();
      final tsListToDownload = await _filterExistingSegments(tsList, tempDir);
      _log('Downloading ${tsListToDownload.length} segments...');

      await _downloadSegmentsWithProgress(
        tsListToDownload,
        video.length,
        audio.length,
        tempDir,
        onProgress,
      );
      await _downloadSubtitles();
    } catch (e) {
      AppLogger.log("Download failed", logLevel: LogLevel.error);
      AppLogger.log(e.toString(), logLevel: LogLevel.error);
      // With no room left even the "failed" state cannot be saved.
      if (isStorageFull(e)) await discardPartial();
      if (e is ProtectedFilmException) rethrow;
      throw M3u8DownloaderException('Download failed', e);
    } finally {
      close();
    }
  }

  /// For a film that was saved in another way (web_capture.dart).
  Future<void> saveSubtitles() => _downloadSubtitles();

  /// The film is there already: subtitles that fail do not take it away.
  Future<void> _downloadSubtitles() async {
    final names = <String>{};
    for (final element in subtitles ?? <Track>[]) {
      try {
        final subtitlesBase = subDownloadDir ?? downloadDir;
        // The label comes from the source or from a web page.
        final label = subtitleFileName(element.label, names);
        final subtitleFile = File(
          path.join('${subtitlesBase}_subtitles', '$label.srt'),
        );
        if (subtitleFile.existsSync() && subtitleFile.lengthSync() > 0) {
          _log('Subtitle file already exists: ${element.label}');
          continue;
        }
        _log('Downloading subtitle file: ${element.label}');
        if (element.file == null || element.file!.trim().isEmpty) {
          _log('Warning: No subtitle file: ${element.label}');
          continue;
        }
        if (element.file!.startsWith("http")) {
          final response = await _withRetry(
            () =>
                httpClient.get(Uri.parse(element.file ?? ''), headers: headers),
          );
          if (response.statusCode != 200 || response.bodyBytes.isEmpty) {
            _log('Warning: Failed to download subtitle file: ${element.label}');
            continue;
          }
          _log('Subtitle file downloaded: ${element.label}');
          await subtitleFile.create(recursive: true);
          await subtitleFile.writeAsBytes(response.bodyBytes);
        } else {
          _log('Subtitle file written: ${element.label}');
          await subtitleFile.create(recursive: true);
          await subtitleFile.writeAsString(element.file!);
        }
      } catch (e) {
        _log('Warning: Failed to save a subtitle file: $e');
      }
    }
    for (final sub in _ownSubtitles) {
      try {
        final label = subtitleFileName(sub.label, names);
        final file = File(
          path.join('${subDownloadDir ?? downloadDir}_subtitles', '$label.srt'),
        );
        if (file.existsSync()) continue;
        final list = await _withRetry(() => _getM3u8Body(sub.url));
        final parts = <String>[], keys = <String, Uint8List>{};
        for (final part in parseHlsParts(
          YomiPlayerNet.originOf(sub.url).toString(),
          list,
        )) {
          var bytes = await _withRetry(() => _subtitlePart(part));
          final keyUrl = part.keyUrl, iv = part.iv;
          if (keyUrl != null && iv != null) {
            bytes = aesDecrypt(
              bytes,
              keys[keyUrl] ??= await _getKey(keyUrl),
              iv,
            );
          }
          parts.add(utf8.decode(bytes, allowMalformed: true));
        }
        final text = joinWebVtt(parts);
        if (!text.contains('-->')) continue;
        await file.create(recursive: true);
        await file.writeAsString(text);
      } catch (e) {
        _log('Warning: Failed to save the subtitle "${sub.label}": $e');
      }
    }
  }

  Future<List<TsInfo>> _filterExistingSegments(
    List<TsInfo> tsList,
    String tempDir,
  ) async {
    // A film whose parts were joined already only waits for its last step.
    final joined = {
      for (final (file, prefix) in const [
        ('video.bin', 'TS_'),
        ('audio.bin', 'AU_'),
      ])
        if (File(path.join(tempDir, file)).existsSync()) prefix,
    };
    return tsList.where((ts) {
      if (joined.any(ts.name.startsWith)) return false;
      final file = File(path.join(tempDir, '${ts.name}.ts'));
      return !file.existsSync() || file.lengthSync() == 0;
    }).toList();
  }

  Future<void> _downloadSegmentsWithProgress(
    List<TsInfo> segments,
    int videoCount,
    int audioCount,
    String tempDir,
    void Function(DownloadProgress) onProgress,
  ) async {
    final totalSegments = videoCount + audioCount;
    final completer = Completer<void>();
    final taskId = 'm3u8_${chapter.id}';

    // Mark as active for compatibility with cancelDownloads()
    isolateChapsSendPorts['${chapter.id}'] = true;

    await DownloadIsolatePool.instance.submitM3u8Download(
      taskId: taskId,
      segments: segments,
      tempDir: tempDir,
      concurrentDownloads: concurrentDownloads,
      headers: headers,
      itemType: chapter.manga.value!.itemType,
      onProgress: (progress) {
        onProgress(
          DownloadProgress(
            totalSegments - segments.length + progress.completed,
            totalSegments,
            progress.itemType,
            segment: progress.segment,
          ),
        );
      },
      onComplete: () async {
        try {
          // Merge the segments after downloading
          await _mergeSegments(
            fileName,
            tempDir,
            videoCount,
            audioCount,
            onProgress,
          );

          // Clean up the temporary directory
          if (await Directory(tempDir).exists()) {
            try {
              await Directory(tempDir).delete(recursive: true);
            } catch (e) {
              _log('Warning: Failed to clean up temporary directory: $e');
            }
          }

          if (!completer.isCompleted) {
            completer.complete();
          }
        } catch (error, stackTrace) {
          if (!completer.isCompleted) {
            completer.completeError(error, stackTrace);
          }
        }
      },
      onError: (error) {
        if (!completer.isCompleted) {
          completer.completeError(error);
        }
      },
    );

    return completer.future;
  }

  Future<void> _mergeSegments(
    String outputFile,
    String tempDir,
    int videoCount,
    int audioCount,
    void Function(DownloadProgress) onProgress,
  ) async {
    _log('Merging segments...');
    try {
      await Isolate.run(
        () => joinFilmParts(outputFile, tempDir, videoCount, audioCount),
      );
      onProgress.call(
        DownloadProgress(
          1,
          1,
          chapter.manga.value!.itemType,
          isCompleted: true,
        ),
      );
      _log('Merge completed successfully');
    } on ProtectedFilmException {
      rethrow;
    } catch (e) {
      throw M3u8DownloaderException('Failed to merge segments', e);
    }
  }

  /// 0.7.4: fetches [url] by the route the player would take. A film that
  /// played could not be downloaded, because only the player knew about hosts
  /// that answer HTTP/2 alone or whose name the ISP blocks.
  Future<http.Response> _get(String url, {String? range}) async {
    final sent = range == null
        ? headers
        : {
            for (final h in (headers ?? <String, String>{}).entries)
              if (h.key.toLowerCase() != 'range') h.key: h.value,
            'Range': range,
          };
    Future<http.Response> send() async => httpClient.get(
      Uri.parse(await YomiPlayerNet.resolveNetworkStreamUrl(url, headers)),
      headers: sent,
    );
    final response = await send();
    if (response.statusCode == 403 &&
        await YomiPlayerNet.checkNeedsHttp2On403(url, headers: headers)) {
      return send();
    }
    return response;
  }

  /// The bytes of one part of a subtitle list, still encrypted if it is.
  Future<Uint8List> _subtitlePart(HlsPart part) async {
    final start = part.rangeStart, end = part.rangeEnd;
    final Uint8List bytes;
    var whole = true;
    if (isDataUri(part.url)) {
      bytes = decodeDataUriBytes(part.url) ?? Uint8List(0);
    } else {
      final response = await _get(
        part.url,
        range: start == null ? null : 'bytes=$start-${end ?? ''}',
      );
      whole = response.statusCode == 200;
      if (!whole && (start == null || response.statusCode != 206)) {
        throw M3u8DownloaderException('HTTP ${response.statusCode}');
      }
      bytes = response.bodyBytes;
    }
    // A host that ignores the range sends the whole file.
    if (start == null || !whole) return bytes;
    final to = end == null ? bytes.length : end + 1;
    if (start >= to || to > bytes.length) {
      throw M3u8DownloaderException('Incomplete subtitle part');
    }
    return Uint8List.sublistView(bytes, start, to);
  }

  /// Segments often live on another host than the playlist: one probe per host
  /// decides the route of all its segments.
  Future<List<TsInfo>> _routeSegments(List<TsInfo> segments) async {
    final routed = <String, bool>{};
    final out = <TsInfo>[];
    final probes = <String, String>{};
    for (final ts in segments) {
      if (probes.length == 6) break;
      if (isDataUri(ts.url)) continue;
      probes.putIfAbsent(YomiPlayerNet.originOf(ts.url).host, () => ts.url);
    }
    await Future.wait([
      for (final url in probes.values)
        YomiPlayerNet.checkNeedsHttp2On403(url, headers: headers),
    ]);
    for (final ts in segments) {
      if (isDataUri(ts.url)) {
        out.add(ts);
        continue;
      }
      final host = YomiPlayerNet.originOf(ts.url).host;
      if (!routed.containsKey(host)) {
        routed[host] =
            await YomiPlayerNet.resolveNetworkStreamUrl(ts.url, headers) !=
            ts.url;
      }
      out.add(
        routed[host]!
            ? ts.withUrl(
                await YomiPlayerNet.resolveNetworkStreamUrl(ts.url, headers),
              )
            : ts,
      );
    }
    return out;
  }

  Future<String> _getM3u8Body(String url) async {
    if (isDataUri(url)) {
      final decoded = decodeDataM3u8Uri(url);
      if (decoded == null || decoded.isEmpty) {
        throw M3u8DownloaderException('Failed to decode data URI m3u8');
      }
      return decoded;
    }
    final localFile = File(url);
    if (await localFile.exists()) {
      return await localFile.readAsString();
    }
    final response = await _get(url);
    // Where it failed, without the parts of the address that may hold a token.
    final origin = YomiPlayerNet.originOf(url);
    final parts = origin.pathSegments;
    final host =
        '${origin.host}${parts.length > 2 ? '/…' : ''}/'
        '${parts.skip(parts.length > 2 ? parts.length - 2 : 0).join('/')}';
    if (response.statusCode != 200 && response.statusCode != 206) {
      throw M3u8DownloaderException(
        'Failed to load m3u8 body from $host (HTTP ${response.statusCode})',
      );
    }
    // A block page answered with 200 was read as a list of segments.
    if (!response.body.trimLeft().startsWith('#EXT')) {
      throw M3u8DownloaderException('$host did not return an m3u8 playlist');
    }
    return response.body;
  }

  Future<(Uri, String, String?)> _getMediaPlaylist() async {
    String? audioUrl;
    var playlistUri = Uri.parse(m3u8Url);
    var body = await _withRetry(() => _getM3u8Body(playlistUri.toString()));

    // A source may return a master playlist even when the selected video URL
    // looks like a media playlist. Follow the highest-bandwidth variant before
    // interpreting playlist entries as TS segments.
    for (var depth = 0; depth < 5; depth++) {
      // The bridge may hand over the original list: relative entries belong
      // to the original address, not to 127.0.0.1.
      final base = playlistUri.scheme.startsWith('http')
          ? YomiPlayerNet.originOf(playlistUri.toString())
          : playlistUri;
      final variantUrl = selectM3u8VariantUrl(base.toString(), body);
      if (variantUrl == null) return (base, body, audioUrl);
      audioUrl ??= selectHlsAudioUrl(
        base.toString(),
        body,
        variantUrl,
        preferred: preferredAudio,
      );
      if (depth == 0) _ownSubtitles.clear();
      if (_ownSubtitles.isEmpty) {
        _ownSubtitles.addAll(
          hlsSubtitles(base.toString(), body, variantUrl: variantUrl),
        );
      }
      playlistUri = Uri.parse(variantUrl);
      body = await _withRetry(() => _getM3u8Body(playlistUri.toString()));
    }
    throw M3u8DownloaderException('Too many nested m3u8 playlists');
  }
}

/// Resolves a playlist reference using URI semantics rather than string
/// concatenation. Mihon's video proxy routes child URLs through `/video/`; keep
/// that route rooted whether a manifest includes its leading slash or not.
String resolveM3u8Reference(String playlistUrl, String reference) {
  final base = Uri.parse(playlistUrl);
  final value = reference.trim();
  if (value.isEmpty) return base.toString();

  // Some lists hold addresses with a bare space, bracket or "%".
  final parsed = Uri.tryParse(value) ?? Uri.parse(Uri.encodeFull(value));
  if (parsed.hasScheme) return parsed.toString();
  if (parsed.host.isNotEmpty) return base.resolveUri(parsed).toString();

  if (base.pathSegments.isNotEmpty &&
      base.pathSegments.first == 'video' &&
      parsed.pathSegments.isNotEmpty &&
      parsed.pathSegments.first == 'video') {
    return base
        .replace(
          path: parsed.path.startsWith('/') ? parsed.path : '/${parsed.path}',
          query: parsed.hasQuery ? parsed.query : null,
          fragment: parsed.hasFragment ? parsed.fragment : null,
        )
        .toString();
  }
  return base.resolve(value).toString();
}

/// Returns the highest-bandwidth variant URL when [body] is a master playlist.
/// A media playlist returns null so callers can parse its segment entries.
String? selectM3u8VariantUrl(String playlistUrl, String body) {
  final lines = body.split('\n');
  final attrRe = RegExp(r'([A-Z0-9-]+)=("[^"]*"|[^",]*)', caseSensitive: false);
  const audioOnlyPrefixes = <String>[
    'mp4a',
    'ac-3',
    'ec-3',
    'ac-4',
    'opus',
    'vorbis',
    'flac',
    'alac',
    'mp3',
    'dtsc',
    'dtse',
    'dtsh',
    'dtsl',
    'dts+',
  ];
  bool isVideoVariant(Map<String, String> attrs) {
    final res = attrs['RESOLUTION'];
    if (res != null && res.isNotEmpty) return true;
    final codecs = attrs['CODECS'];
    if (codecs == null || codecs.trim().isEmpty) return true;
    for (final raw in codecs.split(',')) {
      final c = raw.trim().toLowerCase();
      if (c.isEmpty) continue;
      if (!audioOnlyPrefixes.any(c.startsWith)) return true;
    }
    return false;
  }

  String? bestUrl;
  var bestBandwidth = -1;
  var bestHasVideo = false;
  int? pendingBandwidth;
  var pendingHasVideo = true;

  for (final rawLine in lines) {
    final line = rawLine.trim();
    if (line.isEmpty) continue;
    if (line.toUpperCase().startsWith('#EXT-X-STREAM-INF:')) {
      final colon = line.indexOf(':');
      final attrs = <String, String>{
        for (final m in attrRe.allMatches(line.substring(colon + 1)))
          m.group(1)!.toUpperCase(): m.group(2)!.replaceAll('"', ''),
      };
      pendingBandwidth = int.tryParse(attrs['BANDWIDTH'] ?? '') ?? 0;
      pendingHasVideo = isVideoVariant(attrs);
      continue;
    }
    if (pendingBandwidth == null || line.startsWith('#')) continue;

    final resolved = resolveM3u8Reference(playlistUrl, line);
    final betterClass = pendingHasVideo && !bestHasVideo;
    final sameClass = pendingHasVideo == bestHasVideo;
    if (bestUrl == null ||
        betterClass ||
        (sameClass && pendingBandwidth >= bestBandwidth)) {
      bestUrl = resolved;
      bestBandwidth = pendingBandwidth;
      bestHasVideo = pendingHasVideo;
    }
    pendingBandwidth = null;
  }
  return bestUrl;
}

class M3u8DownloaderException implements Exception {
  final String message;
  final dynamic originalError;

  M3u8DownloaderException(this.message, [this.originalError]);

  @override
  String toString() =>
      'M3u8DownloaderException: $message${originalError != null ? ' ($originalError)' : ''}';
}

/// Short, source-specific name prevents long Windows paths and mixing variants.
String m3u8TempDirectoryName(String url) =>
    '.tmp_hls_${sha256.convert(utf8.encode(url)).toString().substring(0, 16)}';

/// Joins the segments into [output] and removes each one as soon as it is in.
///
/// 0.7.4: keeping them until the end needed room for the film twice. A phone
/// that ran out of space in the middle left the queue standing at 100%.
Future<void> mergeM3u8Segments(
  String output,
  String directory,
  int total, {
  String prefix = 'TS_',
}) async {
  if (total <= 0) throw StateError('No segments to merge');
  final segments = [
    for (var index = 1; index <= total; index++)
      File(path.join(directory, '$prefix$index.ts')),
  ];
  // Nothing is removed before every segment is known to be there.
  for (final (i, file) in segments.indexed) {
    if (!await file.exists() || await file.length() == 0) {
      throw StateError('Missing or empty segment ${i + 1}');
    }
  }
  final partial = File('$output.part');
  // Not an IOSink: that reports a full disk a second time, as an error that
  // nothing can catch.
  final out = await partial.open(mode: FileMode.write);
  try {
    try {
      for (final file in segments) {
        await for (final chunk in file.openRead()) {
          await out.writeFrom(chunk);
        }
        await file.delete();
      }
      await out.flush();
    } finally {
      await out.close();
    }
    await partial.rename(output);
  } catch (_) {
    try {
      if (await partial.exists()) await partial.delete();
    } catch (_) {
      // the first error is the one to report
    }
    rethrow;
  }
}

/// A name for the subtitle file that every system accepts and that no other
/// track in [used] has.
String subtitleFileName(String? label, Set<String> used) {
  var name = (label ?? '')
      .replaceAll(RegExp(r'[\\/:*?"<>|\x00-\x1F]'), ' ')
      .replaceAll(RegExp(r'\s+'), ' ')
      .replaceAll(RegExp(r'^[. ]+|[. ]+$'), '');
  if (name.length > 80) name = name.substring(0, 80).trim();
  if (name.isEmpty) name = 'Sub';
  var out = name;
  for (var i = 2; !used.add(out.toLowerCase()); i++) {
    out = '$name $i';
  }
  return out;
}

/// Sound that could not be put into the film's own file lies next to it. The
/// player opens it together with the film.
String filmSoundPath(String film) => '${path.withoutExtension(film)}.yhaudio';

/// Makes one film out of its downloaded parts.
///
/// MPEG-TS parts only need to be put one behind the other. Fragmented MP4 gets
/// ordinary tables, so that every player can seek in it, and takes in the sound
/// when the source keeps it apart.
Future<void> joinFilmParts(
  String output,
  String directory,
  int videoCount,
  int audioCount,
) async {
  Future<bool> isMp4(String file) async {
    final f = await File(file).open();
    try {
      return looksLikeMp4(await f.read(16));
    } finally {
      await f.close();
    }
  }

  // Both are kept until the film is whole: a try that fails here goes on from
  // them without downloading anything again.
  final video = path.join(directory, 'video.bin');
  final audio = path.join(directory, 'audio.bin');
  // Left by an earlier film of the same name.
  final sound = File(filmSoundPath(output));
  if (await sound.exists()) await sound.delete();
  final first = path.join(directory, 'TS_1.ts');
  final joined = await File(video).exists();
  final fragmented =
      (joined || await File(first).exists()) &&
      await isMp4(joined ? video : first);
  if (!fragmented && audioCount == 0 && !joined) {
    await mergeM3u8Segments(output, directory, videoCount);
    return;
  }
  if (!await File(video).exists()) {
    await mergeM3u8Segments(video, directory, videoCount);
  }
  if (audioCount > 0 && !await File(audio).exists()) {
    await mergeM3u8Segments(audio, directory, audioCount, prefix: 'AU_');
  }
  final partial = File('$output.part');
  try {
    final withSound = audioCount > 0 && await isMp4(audio);
    if (fragmented && (audioCount == 0 || withSound)) {
      if (await joinFragmentedMp4([
        video,
        if (withSound) audio,
      ], partial.path)) {
        await partial.rename(output);
        return;
      }
    }
    await File(video).rename(output);
    if (audioCount > 0) await File(audio).rename(sound.path);
  } catch (_) {
    try {
      if (await partial.exists()) await partial.delete();
    } catch (_) {
      // the first error is the one to report
    }
    rethrow;
  }
}

/// ENOSPC, or its two Windows counterparts.
bool isStorageFull(Object error) {
  final text = '$error';
  return text.contains('errno = 28)') ||
      (Platform.isWindows &&
          (text.contains('errno = 112)') || text.contains('errno = 39)')));
}
