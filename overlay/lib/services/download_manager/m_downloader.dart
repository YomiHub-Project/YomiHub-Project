import 'dart:convert';
import 'dart:developer';
import 'dart:io';
import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:mangayomi/models/chapter.dart';
import 'package:mangayomi/models/page.dart';
import 'package:mangayomi/models/video.dart';
import 'package:mangayomi/services/http/m_client.dart';
import 'package:mangayomi/services/http/rhttp/src/model/settings.dart';
import 'package:mangayomi/services/download_manager/download_isolate_pool.dart';
import 'package:mangayomi/services/download_manager/m3u8/m3u8_downloader.dart'
    show subtitleFileName;
import 'package:mangayomi/services/download_manager/m3u8/models/download.dart';
import 'package:mangayomi/utils/log/logger.dart';
import 'package:path/path.dart' as path;

/// Map to allow cancellation of downloads
final isolateChapsSendPorts = <String?, dynamic>{};

class MDownloader {
  List<PageUrl> pageUrls;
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

  MDownloader({
    required this.chapter,
    required this.pageUrls,
    required this.subtitles,
    required this.subDownloadDir,
    this.concurrentDownloads = 1,
  });

  void _log(String message) {
    if (kDebugMode) {
      log('[MDownloader] $message');
    }
  }

  /// Initialize the Isolate pool (call once at app startup)
  /// poolSize = 6 workers allows 6 chapters to download in parallel
  static Future<void> initializeIsolatePool({int poolSize = 6}) async {
    // YomiHub 0.2.3: only configure – the worker isolates are created by the
    // first download (they cost ~25-40 MB each even when nothing downloads;
    // logs 4 showed the system killing the app for memory)
    DownloadIsolatePool.configure(poolSize: poolSize);
  }

  void close() {
    // Cancel the task in the pool
    DownloadIsolatePool.instance.cancelTask('${chapter.id}');
    isolateChapsSendPorts.remove('${chapter.id}');
  }

  static Future<T> _withRetryStatic<T>(
    Future<T> Function() operation,
    int maxRetries,
  ) async {
    int attempts = 0;
    while (true) {
      try {
        attempts++;
        return await operation().timeout(const Duration(seconds: 30));
      } catch (e) {
        if (attempts >= maxRetries) {
          throw MDownloaderException(
            'Operation failed after $maxRetries attempts',
            e,
          );
        }
      }
    }
  }

  Future<void> download(void Function(DownloadProgress) onProgress) async {
    try {
      await _downloadFilesWithProgress(pageUrls, onProgress);

      if (subDownloadDir != null) {
        await saveSubtitles(
          subtitles ?? const <Track>[],
          '${subDownloadDir}_subtitles',
          headers: pageUrls.firstOrNull?.headers,
        );
      }
    } catch (e) {
      throw MDownloaderException('Download failed', e);
    } finally {
      close();
    }
  }

  /// Writes the subtitles of a film that is there already: one that fails does
  /// not take the film away. 0.7.7: AVSub hands over the text of BiliBili's
  /// subtitles itself; it was fetched as an address, and the whole download
  /// was thrown away (Note 9, 02/01/2027).
  @visibleForTesting
  static Future<void> saveSubtitles(
    List<Track> tracks,
    String directory, {
    Map<String, String>? headers,
  }) async {
    final names = <String>{};
    for (final track in tracks) {
      final name = subtitleFileName(track.label, names);
      final text = track.file ?? '';
      final file = File(path.join(directory, '$name.srt'));
      // An empty file is what a failed download of older versions left behind.
      if (text.trim().isEmpty ||
          (file.existsSync() && file.lengthSync() > 0)) {
        continue;
      }
      try {
        final List<int> bytes;
        if (text.startsWith('http')) {
          final response = await _withRetryStatic(
            () => httpClient.get(Uri.parse(text), headers: headers),
            3,
          );
          if (response.statusCode != 200 || response.bodyBytes.isEmpty) {
            AppLogger.log(
              '[Tải xuống] Không tải được phụ đề "${track.label}" (${response.statusCode})',
              logLevel: LogLevel.warning,
            );
            continue;
          }
          bytes = response.bodyBytes;
        } else {
          bytes = utf8.encode(text);
        }
        await file.create(recursive: true);
        await file.writeAsBytes(bytes);
      } catch (e) {
        AppLogger.log(
          '[Tải xuống] Không lưu được phụ đề "${track.label}": $e',
          logLevel: LogLevel.warning,
        );
      }
    }
  }

  Future<void> _downloadFilesWithProgress(
    List<PageUrl> pageUrls,
    void Function(DownloadProgress) onProgress,
  ) async {
    final completer = Completer<void>();
    final taskId = '${chapter.id}';

    // Mark as active for compatibility with cancelDownloads()
    isolateChapsSendPorts[taskId] = true;

    await DownloadIsolatePool.instance.submitFileDownload(
      taskId: taskId,
      pageUrls: pageUrls,
      concurrentDownloads: concurrentDownloads,
      itemType: chapter.manga.value!.itemType,
      onProgress: (progress) {
        onProgress(progress);
      },
      onComplete: () {
        onProgress(
          DownloadProgress(
            1,
            1,
            chapter.manga.value!.itemType,
            isCompleted: true,
          ),
        );
        if (!completer.isCompleted) {
          completer.complete();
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
}

class MDownloaderException implements Exception {
  final String message;
  final String? originalError;

  MDownloaderException(this.message, [Object? error])
      : originalError = error != null ? error.toString() : null;

  @override
  String toString() =>
      'MDownloaderException: $message${originalError != null ? ' ($originalError)' : ''}';
}
