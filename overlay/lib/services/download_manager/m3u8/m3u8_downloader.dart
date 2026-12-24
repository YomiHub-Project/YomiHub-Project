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
import 'package:mangayomi/utils/extensions/string_extensions.dart';
import 'package:mangayomi/utils/log/logger.dart';
import 'package:mangayomi/yomihub/player/player_net.dart';
import 'package:path/path.dart' as path;
import 'package:convert/convert.dart';

class M3u8Downloader {
  final String m3u8Url;
  final String downloadDir;
  final Map<String, String>? headers;
  final String fileName;
  final int concurrentDownloads;
  final Chapter chapter;
  final List<Track>? subtitles;
  final String? subDownloadDir;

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
    if (isDataUri(url)) {
      return decodeDataM3u8Uri(url) != null;
    }
    final parsedPath = (Uri.tryParse(url)?.path ?? url).toLowerCase();
    return parsedPath.endsWith('.m3u8') ||
        parsedPath.endsWith('.m3u') ||
        url.toLowerCase().contains('.m3u8');
  }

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
  Future<List<TsInfo>> segmentsForTest() async => (await _getTsList()).$1;

  Future<(List<TsInfo>, Uint8List?, Uint8List?, int?)> _getTsList() async {
    try {
      final (playlistUri, m3u8Body) = await _getMediaPlaylist();
      final tsList = await _routeSegments(
        _parseTsList(playlistUri, m3u8Body),
      );
      final mediaSequence = _extractMediaSequence(m3u8Body);

      _log("Total TS files to download: ${tsList.length}");

      final (key, iv) = await _getM3u8KeyAndIv(m3u8Body, playlistUri);
      if (key != null) _log("TS Key found");
      if (iv != null) _log("TS IV found");
      if (mediaSequence != null) _log("Media sequence: $mediaSequence");

      return (tsList, key, iv, mediaSequence);
    } catch (e) {
      throw M3u8DownloaderException('Failed to get TS list', e);
    }
  }

  // Do not repeat the episode title: Windows directory enumeration can fail
  // on the resulting long path even when segment writes succeeded.
  String get _tempDir => path.join(
    path.dirname(fileName),
    m3u8TempDirectoryName('${chapter.id}:$m3u8Url'),
  );

  /// Drops the segments kept for a later try, once another server has the film.
  Future<void> discardPartial() async {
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
      final (tsList, key, iv, mediaSequence) = await _getTsList();

      if (tsList.isEmpty) {
        throw M3u8DownloaderException('Playlist contains no media segments');
      }
      // Not earlier: a server without a playlist left an empty folder behind.
      await Directory(tempDir).create(recursive: true);
      // A joining that was cut off (app closed) cannot be continued.
      final cutOff = File('$fileName.part');
      if (await cutOff.exists()) await cutOff.delete();
      final tsListToDownload = await _filterExistingSegments(tsList, tempDir);
      _log('Downloading ${tsListToDownload.length} segments...');

      await _downloadSegmentsWithProgress(
        tsListToDownload,
        tsList.length,
        tempDir,
        key,
        iv,
        mediaSequence,
        onProgress,
      );
      for (var element in subtitles ?? <Track>[]) {
        final subtitlesBase = subDownloadDir ?? downloadDir;
        final subtitleFile = File(
          path.join('${subtitlesBase}_subtitles', '${element.label}.srt'),
        );
        if (subtitleFile.existsSync()) {
          _log('Subtitle file already exists: ${element.label}');
          continue;
        }
        _log('Downloading subtitle file: ${element.label}');
        if (element.file == null || element.file!.trim().isEmpty) {
          _log('Warning: No subtitle file: ${element.label}');
          continue;
        }
        subtitleFile.createSync(recursive: true);
        if (element.file!.startsWith("http")) {
          final response = await _withRetry(
            () =>
                httpClient.get(Uri.parse(element.file ?? ''), headers: headers),
          );
          if (response.statusCode != 200) {
            _log('Warning: Failed to download subtitle file: ${element.label}');
            continue;
          }
          _log('Subtitle file downloaded: ${element.label}');
          await subtitleFile.writeAsBytes(response.bodyBytes);
        } else {
          _log('Subtitle file written: ${element.label}');
          await subtitleFile.writeAsString(element.file!);
        }
      }
    } catch (e) {
      AppLogger.log("Download failed", logLevel: LogLevel.error);
      AppLogger.log(e.toString(), logLevel: LogLevel.error);
      // With no room left even the "failed" state cannot be saved.
      if (isStorageFull(e)) await discardPartial();
      throw M3u8DownloaderException('Download failed', e);
    } finally {
      close();
    }
  }

  Future<List<TsInfo>> _filterExistingSegments(
    List<TsInfo> tsList,
    String tempDir,
  ) async {
    return tsList.where((ts) {
      final file = File(path.join(tempDir, '${ts.name}.ts'));
      return !file.existsSync() || file.lengthSync() == 0;
    }).toList();
  }

  Future<void> _downloadSegmentsWithProgress(
    List<TsInfo> segments,
    int totalSegments,
    String tempDir,
    Uint8List? key,
    Uint8List? iv,
    int? mediaSequence,
    void Function(DownloadProgress) onProgress,
  ) async {
    final completer = Completer<void>();
    final taskId = 'm3u8_${chapter.id}';

    // Mark as active for compatibility with cancelDownloads()
    isolateChapsSendPorts['${chapter.id}'] = true;

    await DownloadIsolatePool.instance.submitM3u8Download(
      taskId: taskId,
      segments: segments,
      tempDir: tempDir,
      key: key,
      iv: iv,
      mediaSequence: mediaSequence,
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
          await _mergeSegments(fileName, tempDir, totalSegments, onProgress);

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
    int totalSegments,
    void Function(DownloadProgress) onProgress,
  ) async {
    _log('Merging segments...');
    try {
      await _mergeTsToMp4(outputFile, tempDir, totalSegments);
      onProgress.call(
        DownloadProgress(
          1,
          1,
          chapter.manga.value!.itemType,
          isCompleted: true,
        ),
      );
      _log('Merge completed successfully');
    } catch (e) {
      throw M3u8DownloaderException('Failed to merge segments', e);
    }
  }

  Future<void> _mergeTsToMp4(
    String fileName,
    String directory,
    int total,
  ) async {
    try {
      await Isolate.run(() => mergeM3u8Segments(fileName, directory, total));
    } catch (e) {
      throw M3u8DownloaderException('Failed to merge TS files', e);
    }
  }

  /// 0.7.4: fetches [url] by the route the player would take. A film that
  /// played could not be downloaded, because only the player knew about hosts
  /// that answer HTTP/2 alone or whose name the ISP blocks.
  Future<http.Response> _get(String url) async {
    Future<http.Response> send() async => httpClient.get(
      Uri.parse(await YomiPlayerNet.resolveNetworkStreamUrl(url, headers)),
      headers: headers,
    );
    final response = await send();
    if (response.statusCode == 403 &&
        await YomiPlayerNet.checkNeedsHttp2On403(url, headers: headers)) {
      return send();
    }
    return response;
  }

  /// Segments often live on another host than the playlist: one probe per host
  /// decides the route of all its segments.
  Future<List<TsInfo>> _routeSegments(List<TsInfo> segments) async {
    final routed = <String, bool>{};
    final out = <TsInfo>[];
    final probes = <String, String>{};
    for (final ts in segments) {
      if (probes.length == 6) break;
      probes.putIfAbsent(YomiPlayerNet.originOf(ts.url).host, () => ts.url);
    }
    await Future.wait([
      for (final url in probes.values)
        YomiPlayerNet.checkNeedsHttp2On403(url, headers: headers),
    ]);
    for (final ts in segments) {
      final host = YomiPlayerNet.originOf(ts.url).host;
      if (!routed.containsKey(host)) {
        routed[host] =
            await YomiPlayerNet.resolveNetworkStreamUrl(ts.url, headers) !=
            ts.url;
      }
      out.add(
        routed[host]!
            ? TsInfo(
                ts.name,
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

  Future<(Uri, String)> _getMediaPlaylist() async {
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
      if (variantUrl == null) return (base, body);
      playlistUri = Uri.parse(variantUrl);
      body = await _withRetry(() => _getM3u8Body(playlistUri.toString()));
    }
    throw M3u8DownloaderException('Too many nested m3u8 playlists');
  }

  List<TsInfo> _parseTsList(Uri playlistUri, String body) {
    final lines = body.split('\n');
    final tsList = <TsInfo>[];
    var index = 0;

    for (final rawLine in lines) {
      final line = rawLine.trim();
      if (line.isEmpty || line.startsWith('#')) continue;
      index++;
      final tsUrl = resolveM3u8Reference(playlistUri.toString(), line);
      tsList.add(TsInfo('TS_$index', tsUrl));
    }
    return tsList;
  }

  Future<(Uint8List?, Uint8List?)> _getM3u8KeyAndIv(
    String m3u8Body,
    Uri playlistUri,
  ) async {
    try {
      for (final line in m3u8Body.split('\n')) {
        if (!line.contains('#EXT-X-KEY')) continue;

        final (keyUrl, iv) = _extractKeyAttributes(line, playlistUri);
        if (keyUrl == null) break;

        if (isDataUri(keyUrl)) {
          final keyBytes = decodeDataUriBytes(keyUrl);
          if (keyBytes != null) return (keyBytes, iv);
          break;
        }
        final response = await _withRetry(
          () => _get(keyUrl),
        );
        if (response.statusCode == 200) {
          return (Uint8List.fromList(response.bodyBytes), iv);
        }
      }
      return (null, null);
    } catch (e) {
      throw M3u8DownloaderException('Failed to get m3u8 key and IV', e);
    }
  }

  (String?, Uint8List?) _extractKeyAttributes(String content, Uri playlistUri) {
    final keyPattern = RegExp(
      r'#EXT-X-KEY:METHOD=AES-128(?:,URI="([^"]+)")?(?:,IV=0x([A-F0-9]+))?',
      caseSensitive: false,
    );
    final match = keyPattern.firstMatch(content);
    if (match == null) return (null, null);

    String? uri = match.group(1);
    if (uri != null) {
      uri = resolveM3u8Reference(playlistUri.toString(), uri);
    }

    final ivStr = match.group(2);
    final iv = ivStr != null
        ? Uint8List.fromList(hex.decode(ivStr.replaceFirst('0x', '')))
        : null;

    return (uri, iv);
  }

  int? _extractMediaSequence(String content) {
    for (final line in content.split('\n')) {
      if (!line.startsWith('#EXT-X-MEDIA-SEQUENCE')) continue;
      return int.tryParse(line.substringAfter(':').trim());
    }
    return null;
  }
}

/// Resolves a playlist reference using URI semantics rather than string
/// concatenation. Mihon's video proxy routes child URLs through `/video/`; keep
/// that route rooted whether a manifest includes its leading slash or not.
String resolveM3u8Reference(String playlistUrl, String reference) {
  final base = Uri.parse(playlistUrl);
  final value = reference.trim();
  if (value.isEmpty) return base.toString();

  final parsed = Uri.parse(value);
  if (parsed.hasScheme) return parsed.toString();
  if (parsed.host.isNotEmpty) return base.resolve(value).toString();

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
  String? bestUrl;
  var bestBandwidth = -1;
  int? pendingBandwidth;

  for (final rawLine in lines) {
    final line = rawLine.trim();
    if (line.isEmpty) continue;
    if (line.toUpperCase().startsWith('#EXT-X-STREAM-INF:')) {
      final bandwidth = RegExp(
        r'(?:^|,)BANDWIDTH=(\d+)',
        caseSensitive: false,
      ).firstMatch(line)?.group(1);
      pendingBandwidth = int.tryParse(bandwidth ?? '') ?? 0;
      continue;
    }
    if (pendingBandwidth == null || line.startsWith('#')) continue;

    final resolved = resolveM3u8Reference(playlistUrl, line);
    if (bestUrl == null || pendingBandwidth >= bestBandwidth) {
      bestUrl = resolved;
      bestBandwidth = pendingBandwidth;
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
  int total,
) async {
  if (total <= 0) throw StateError('No segments to merge');
  final segments = [
    for (var index = 1; index <= total; index++)
      File(path.join(directory, 'TS_$index.ts')),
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

/// ENOSPC, or its two Windows counterparts.
bool isStorageFull(Object error) {
  final text = '$error';
  return text.contains('errno = 28)') ||
      (Platform.isWindows &&
          (text.contains('errno = 112)') || text.contains('errno = 39)')));
}
