import 'dart:collection';
import 'dart:isolate';
import 'dart:async';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:http/http.dart';
import 'package:mangayomi/models/manga.dart';
import 'package:mangayomi/models/page.dart';
import 'package:mangayomi/services/http/m_client.dart';
import 'package:mangayomi/services/http/rhttp/src/model/settings.dart';
import 'package:mangayomi/services/download_manager/m3u8/m3u8_downloader.dart'
    show M3u8Downloader;
import 'package:mangayomi/services/download_manager/m3u8/models/download.dart';
import 'package:mangayomi/services/download_manager/m3u8/models/ts_info.dart';
import 'package:mangayomi/src/rust/frb_generated.dart';
import 'package:mangayomi/utils/downloaded_page_file.dart';
import 'package:mangayomi/utils/log/logger.dart';
import 'package:path/path.dart' as path;
import 'package:encrypt/encrypt.dart' as encrypt;

final downloadTaskCancellation = <String, bool>{};

/// Shared Isolate pool to optimize performance
/// Instead of creating a new Isolate for each download,
/// we use a limited pool of workers that process tasks in queue.
class DownloadIsolatePool {
  static DownloadIsolatePool? _instance;
  final List<_PoolWorker> _workers = [];
  final Queue<_DownloadTask> _taskQueue = Queue();
  final Set<int> _availableWorkers = {}; // Track available workers by index
  final int poolSize;
  bool _initialized = false;
  Future<void>? _initializing;
  final Map<String, _PoolWorker> _runningTasks = {};
  void Function(SendPort)? _testWorkerEntryPoint;

  @visibleForTesting
  DownloadIsolatePool.forTesting({
    this.poolSize = 1,
    required void Function(SendPort) workerEntryPoint,
  }) : _testWorkerEntryPoint = workerEntryPoint;

  DownloadIsolatePool._({this.poolSize = 3});

  /// Get the singleton instance of the pool
  static DownloadIsolatePool get instance {
    _instance ??= DownloadIsolatePool._();
    return _instance!;
  }

  /// Configure the pool size (call before initialize)
  static void configure({int poolSize = 3}) {
    if (_instance != null && _instance!._initialized) {
      if (kDebugMode) {
        print('[DownloadPool] Cannot reconfigure after initialization');
      }
      return;
    }
    _instance = DownloadIsolatePool._(poolSize: poolSize);
  }

  /// Initialize the Isolate pool
  Future<void> initialize() =>
      _initializing ??= _initialize().catchError((Object error) {
        for (final worker in _workers) {
          worker.dispose();
        }
        _workers.clear();
        _availableWorkers.clear();
        _initializing = null;
        throw error;
      });

  Future<void> _initialize() async {
    if (_initialized) return;

    if (kDebugMode) {
      print('[DownloadPool] Initializing with $poolSize workers...');
    }

    for (int i = 0; i < poolSize; i++) {
      final worker = await _PoolWorker.create(
        i,
        entryPoint: _testWorkerEntryPoint,
      );
      _workers.add(worker);
      _availableWorkers.add(i); // All workers start as available
    }

    _initialized = true;
    if (kDebugMode) {
      print('[DownloadPool] Pool initialized with $poolSize workers');
    }
  }

  /// Submit a file download task (manga/anime)
  Future<bool> _prepareSubmission(
    String taskId,
    void Function(Exception) onError,
  ) async {
    downloadTaskCancellation[taskId] = false;
    try {
      if (!_initialized) await initialize();
    } catch (_) {
      downloadTaskCancellation.remove(taskId);
      rethrow;
    }
    if (downloadTaskCancellation[taskId] == true) {
      downloadTaskCancellation.remove(taskId);
      onError(Exception('Download cancelled'));
      return false;
    }
    return true;
  }

  Future<void> submitFileDownload({
    required String taskId,
    required List<PageUrl> pageUrls,
    required int concurrentDownloads,
    required ItemType itemType,
    required void Function(DownloadProgress) onProgress,
    required void Function() onComplete,
    required void Function(Exception) onError,
  }) async {
    if (!await _prepareSubmission(taskId, onError)) return;

    final receivePort = ReceivePort();
    final task = _DownloadTask(
      taskId: taskId,
      type: _TaskType.fileDownload,
      params: FileDownloadParams(
        pageUrls: pageUrls,
        concurrentDownloads: concurrentDownloads,
        itemType: itemType,
      ),
      sendPort: receivePort.sendPort,
    );

    // Listen for progress messages
    _listenToTask(receivePort, taskId, onProgress, onComplete, onError);
    _enqueueTask(task);
  }

  void _listenToTask(
    ReceivePort receivePort,
    String taskId,
    void Function(DownloadProgress) onProgress,
    void Function() onComplete,
    void Function(Exception) onError,
  ) {
    receivePort.listen((message) {
      if (message is DownloadProgress) {
        onProgress(message);
      } else if (message is DownloadComplete || message is Exception) {
        downloadTaskCancellation.remove(taskId);
        receivePort.close();
        if (message is DownloadComplete) onComplete();
        if (message is Exception) onError(message);
      }
    });
  }

  /// Submit an M3U8 segment download task
  Future<void> submitM3u8Download({
    required String taskId,
    required List<TsInfo> segments,
    required String tempDir,
    required int concurrentDownloads,
    required Map<String, String>? headers,
    required ItemType itemType,
    required void Function(DownloadProgress) onProgress,
    required void Function() onComplete,
    required void Function(Exception) onError,
  }) async {
    if (!await _prepareSubmission(taskId, onError)) return;

    final receivePort = ReceivePort();
    final task = _DownloadTask(
      taskId: taskId,
      type: _TaskType.m3u8Download,
      params: M3u8DownloadParams(
        segments: segments,
        tempDir: tempDir,
        concurrentDownloads: concurrentDownloads,
        headers: headers,
        itemType: itemType,
      ),
      sendPort: receivePort.sendPort,
    );

    _listenToTask(receivePort, taskId, onProgress, onComplete, onError);

    _enqueueTask(task);
  }

  /// Cancel a download task
  void cancelTask(String taskId) {
    if (downloadTaskCancellation.containsKey(taskId)) {
      downloadTaskCancellation[taskId] = true;
    }
    final queued = _taskQueue.where((task) => task.taskId == taskId).toList();
    _taskQueue.removeWhere((task) => task.taskId == taskId);
    for (final task in queued) {
      task.sendPort.send(Exception('Download cancelled'));
    }
    _runningTasks[taskId]?.cancelCurrentTask();
  }

  /// Add a task to the queue and try to process it
  void _enqueueTask(_DownloadTask task) {
    _taskQueue.add(task);
    _processQueue();
  }

  /// Process the task queue
  void _processQueue() {
    while (_taskQueue.isNotEmpty && _availableWorkers.isNotEmpty) {
      final task = _taskQueue.removeFirst();
      final workerIndex = _availableWorkers.first;
      _availableWorkers.remove(workerIndex);
      final worker = _workers[workerIndex];

      if (kDebugMode) {
        print(
          '[DownloadPool] Worker $workerIndex starting task ${task.taskId}',
        );
      }

      _runningTasks[task.taskId] = worker;
      worker.executeTask(task).then((_) async {
        // Left in, the map never became empty: idle workers stayed in memory.
        if (_runningTasks[task.taskId] == worker) {
          _runningTasks.remove(task.taskId);
        }
        if (worker.terminated) {
          final pool = _workers;
          try {
            final fresh = await _PoolWorker.create(
              workerIndex,
              entryPoint: _testWorkerEntryPoint,
            );
            // The pool was closed in the meantime.
            if (workerIndex >= pool.length || pool[workerIndex] != worker) {
              fresh.dispose();
              return;
            }
            pool[workerIndex] = fresh;
          } catch (e) {
            // 0.7.6: the place was lost for good; three times and no download
            // started any more. The next one tries again.
            AppLogger.log(
              '[Tải xuống] Không mở lại được luồng tải: $e',
              logLevel: LogLevel.warning,
            );
            _workerLost = true;
            if (_runningTasks.isEmpty) _restart();
            return;
          }
        }
        if (_workerLost && _runningTasks.isEmpty) {
          _restart();
          return;
        }
        _availableWorkers.add(workerIndex); // Worker is free again
        if (kDebugMode) {
          print(
            '[DownloadPool] Worker $workerIndex finished task ${task.taskId}, available workers: ${_availableWorkers.length}',
          );
        }
        _processQueue(); // Process the next task
      });
    }
  }

  bool _workerLost = false;

  /// Starts the workers anew and goes on with what is waiting.
  void _restart() {
    _workerLost = false;
    for (final worker in _workers) {
      worker.dispose();
    }
    _workers.clear();
    _availableWorkers.clear();
    _initialized = false;
    _initializing = null;
    if (_taskQueue.isEmpty) return;
    initialize().then((_) => _processQueue(), onError: (Object e) {
      while (_taskQueue.isNotEmpty) {
        _taskQueue.removeFirst().sendPort.send(Exception('$e'));
      }
    });
  }

  /// Number of pending tasks
  int get pendingTasks => _taskQueue.length;

  /// Number of active workers
  int get activeWorkers => poolSize - _availableWorkers.length;

  /// YomiHub 0.2.3: frees the worker isolates (~25-40 MB each) when no
  /// download is running; the pool starts again on the next download.
  bool releaseIfIdle() {
    if (!_initialized || _runningTasks.isNotEmpty || _taskQueue.isNotEmpty) return false;
    if (_availableWorkers.length != _workers.length) return false;
    for (final worker in _workers) {
      worker.dispose();
    }
    _workers.clear();
    _availableWorkers.clear();
    _initialized = false;
    _initializing = null;
    return true;
  }

  /// Close the pool
  void dispose() {
    for (final worker in _workers) {
      worker.dispose();
    }
    _workers.clear();
    _taskQueue.clear();
    _availableWorkers.clear();
    downloadTaskCancellation.clear();
    _initialized = false;
    _initializing = null;
    _runningTasks.clear();
  }
}

/// Supported task types
enum _TaskType { fileDownload, m3u8Download }

/// Download task
class _DownloadTask {
  final String taskId;
  final _TaskType type;
  final dynamic params;
  final SendPort sendPort;

  _DownloadTask({
    required this.taskId,
    required this.type,
    required this.params,
    required this.sendPort,
  });
}

/// Parameters for file download
class FileDownloadParams {
  final List<PageUrl> pageUrls;
  final int concurrentDownloads;
  final ItemType itemType;

  FileDownloadParams({
    required this.pageUrls,
    required this.concurrentDownloads,
    required this.itemType,
  });
}

/// Parameters for M3U8 download
class M3u8DownloadParams {
  final List<TsInfo> segments;
  final String tempDir;
  final int concurrentDownloads;
  final Map<String, String>? headers;
  final ItemType itemType;

  M3u8DownloadParams({
    required this.segments,
    required this.tempDir,
    required this.concurrentDownloads,
    required this.headers,
    required this.itemType,
  });
}

/// Pool worker that executes tasks in a persistent Isolate
class _PoolWorker {
  final int id;
  late Isolate _isolate;
  late SendPort _sendPort;
  late ReceivePort _receivePort;
  final Completer<void> _ready = Completer();
  void Function(Exception)? _cancelCurrent;
  bool terminated = false;

  void cancelCurrentTask() =>
      _cancelCurrent?.call(Exception('Download cancelled'));

  _PoolWorker._(this.id);

  static Future<_PoolWorker> create(
    int id, {
    void Function(SendPort)? entryPoint,
  }) async {
    final worker = _PoolWorker._(id);
    await worker._spawn(entryPoint);
    return worker;
  }

  Future<void> _spawn(void Function(SendPort)? entryPoint) async {
    _receivePort = ReceivePort();

    _isolate = await Isolate.spawn(
      entryPoint ?? _workerEntryPoint,
      _receivePort.sendPort,
      onError: _receivePort.sendPort,
      onExit: _receivePort.sendPort,
    );

    // Wait for the worker to be ready and get its SendPort
    final completer = Completer<SendPort>();
    _receivePort.listen((message) {
      if (message is SendPort) {
        if (!completer.isCompleted) completer.complete(message);
      } else {
        final error = DownloadPoolException(
          'Download worker exited or failed to initialize',
          message,
        );
        if (!completer.isCompleted) {
          completer.completeError(error);
        } else {
          _cancelCurrent?.call(error);
        }
      }
    });

    try {
      _sendPort = await completer.future.timeout(const Duration(seconds: 30));
    } catch (_) {
      _isolate.kill(priority: Isolate.immediate);
      _receivePort.close();
      rethrow;
    }
    _ready.complete();
  }

  /// Execute a task in this worker
  Future<void> executeTask(_DownloadTask task) async {
    await _ready.future;

    final completer = Completer<void>();

    // Create a port to receive messages from this worker
    final taskPort = ReceivePort();
    _cancelCurrent = (error) {
      // Cancellation must stop disk writes and settle the waiting downloader,
      // otherwise its per-source gate remains held forever.
      _cancelCurrent = null;
      terminated = true;
      _isolate.kill(priority: Isolate.immediate);
      _receivePort.close();
      taskPort.close();
      task.sendPort.send(error);
      if (!completer.isCompleted) completer.complete();
    };

    taskPort.listen((message) {
      // Forward the message to the original task port
      task.sendPort.send(message);

      if (message is DownloadComplete || message is Exception) {
        _cancelCurrent = null;
        taskPort.close();
        completer.complete();
      }
    });

    // Send the task to the worker
    _sendPort.send(
      _WorkerTask(
        taskId: task.taskId,
        type: task.type,
        params: task.params,
        replyPort: taskPort.sendPort,
      ),
    );

    return completer.future;
  }

  void dispose() {
    _isolate.kill();
    _receivePort.close();
  }
}

/// Task sent to the worker
class _WorkerTask {
  final String taskId;
  final _TaskType type;
  final dynamic params;
  final SendPort replyPort;

  _WorkerTask({
    required this.taskId,
    required this.type,
    required this.params,
    required this.replyPort,
  });
}

/// Isolate worker entry point
void _workerEntryPoint(SendPort mainPort) async {
  // Initialize dependencies in the Isolate
  await RustLib.init();

  final httpClient = MClient.httpClient(
    settings: const ClientSettings(
      throwOnStatusCode: false,
      tlsSettings: TlsSettings(verifyCertificates: false),
    ),
  );

  // Create the receive port for this worker
  final receivePort = ReceivePort();

  // Send the SendPort to the main isolate
  mainPort.send(receivePort.sendPort);

  if (kDebugMode) {
    print('[Download worker] Ready');
  }

  // Listen for tasks
  await for (final message in receivePort) {
    if (message is _WorkerTask) {
      try {
        if (message.type == _TaskType.fileDownload) {
          await processFileDownload(
            message.params as FileDownloadParams,
            message.replyPort,
            httpClient,
          );
        } else if (message.type == _TaskType.m3u8Download) {
          await processM3u8Download(
            message.params as M3u8DownloadParams,
            message.replyPort,
            httpClient,
          );
        }
      } catch (e) {
        message.replyPort.send(DownloadPoolException('Task failed', e.toString()));
      }
    }
  }
}

/// Process a file download
Future<void> processFileDownload(
  FileDownloadParams params,
  SendPort replyPort,
  Client client,
) async {
  int completed = 0;
  final total = params.pageUrls.length;
  final queue = Queue<PageUrl>.from(params.pageUrls);
  final List<Future<void>> activeTasks = [];

  try {
    while (queue.isNotEmpty || activeTasks.isNotEmpty) {
      while (queue.isNotEmpty &&
          activeTasks.length < params.concurrentDownloads) {
        final pageUrl = queue.removeFirst();
        final task = _downloadFile(pageUrl, client, params.itemType, replyPort)
            .then((_) {
              if (params.itemType != ItemType.anime) {
                completed++;
                replyPort.send(
                  DownloadProgress(
                    pageUrl: pageUrl,
                    completed,
                    total,
                    params.itemType,
                  ),
                );
              }
            })
            .catchError((error) {
              final safeErr = DownloadPoolException(
                'Error downloading ${pageUrl.fileName}',
                error.toString(),
              );
              replyPort.send(safeErr);
              throw safeErr;
            });

        activeTasks.add(task);
      }

      if (activeTasks.isNotEmpty) {
        await Future.wait(activeTasks.toList(), eagerError: true);
        activeTasks.clear();
      }
    }

    replyPort.send(DownloadComplete());
  } catch (e) {
    replyPort.send(DownloadPoolException('Download failed', e.toString()));
  }
}

/// Download an individual file
Future<void> _downloadFile(
  PageUrl pageUrl,
  Client client,
  ItemType itemType,
  SendPort replyPort,
) async {
  try {
    String fileUrl = pageUrl.url;
    if (fileUrl.startsWith('yhweb:')) {
      fileUrl = fileUrl.substring(6);
      if (fileUrl.contains('embed') || fileUrl.contains('player') || fileUrl.contains('.html')) {
        throw DownloadPoolException('Nguồn video nhúng web (yhweb:) không hỗ trợ tải trực tiếp. Vui lòng xem online.');
      }
    }
    if (itemType != ItemType.anime) {
      final response = await _withRetry(
        () => client
            .get(Uri.parse(fileUrl), headers: pageUrl.headers)
            .timeout(const Duration(seconds: 30)),
        3,
      );
      if (response.statusCode != 200) {
        throw DownloadPoolException(
          'Failed to download file: ${pageUrl.fileName!}',
        );
      }

      final bytes = response.bodyBytes;
      final realExt = detectImageExtension(bytes);
      // fileName has no extension at this point (see download_provider.dart)
      // - the real one is only knowable now that the bytes are in hand.
      final targetFile = File(path.setExtension(pageUrl.fileName!, realExt));
      await targetFile.writeAsBytes(bytes);
    } else {
      // Streaming for videos (saves RAM)
      await _withRetry(() async {
        var request = Request('GET', Uri.parse(fileUrl));
        request.headers.addAll(pageUrl.headers ?? {});
        // Connection/response-headers timeout. Without it, a wifi drop after
        // streaming has begun makes the stream idle-timeout fire, retry, and
        // then hang forever on this send with no network — the download stalls
        // with no progress, no retry, and no error. Bail so _withRetry cycles
        // and, once exhausted, the failure propagates to the UI.
        StreamedResponse response = await client
            .send(request)
            .timeout(const Duration(seconds: 30));
        // Accept any 2xx — including 206 Partial Content, which the server
        // returns when the source extension sends `Range: bytes=0-` on the
        // streaming request (e.g. AnimeGG). Rejecting 206 here caused 3
        // retries → silent stall.
        if (response.statusCode < 200 || response.statusCode >= 300) {
          throw DownloadPoolException(
            'Failed to download file: ${pageUrl.fileName!} '
            '(status ${response.statusCode})',
          );
        }
        int total = response.contentLength ?? 0;
        int received = 0;
        final head = <int>[];
        // Throttle progress. Emitting on every chunk floods the main isolate
        // with synchronous DB writes (setProgress) and freezes the whole UI
        // while a download runs — worst with large single files (anime .mp4).
        // Send at most once per 1% step (known length) or every 250ms
        // (unknown length); the final 100% is delivered by onComplete.
        int lastPercent = -1;
        final progressWatch = Stopwatch()..start();

        // Under another name until it is whole: a film cut off half-way was
        // taken for a finished one at the next try.
        final file = File('${pageUrl.fileName!}.part');
        final sink = file.openWrite();
        try {
          // Idle timeout: if no bytes arrive for 30s the connection has
          // stalled, so fail (and retry) instead of hanging the whole
          // download forever with no progress.
          await for (var value in response.stream.timeout(
            const Duration(seconds: 30),
            onTimeout: (sink) => sink.addError(
              TimeoutException('Download stalled (no data for 30s)'),
            ),
          )) {
            if (head.length < 64) head.addAll(value.take(64));
            if (received < 64 && isNotAFilm(head)) {
              throw DownloadPoolException(
                '${Uri.parse(fileUrl).host} did not return a video file',
              );
            }
            sink.add(value);
            received += value.length;
            final percent = total > 0 ? (received / total * 100).toInt() : -1;
            final shouldSend = percent >= 0
                ? percent != lastPercent
                : progressWatch.elapsedMilliseconds >= 250;
            if (shouldSend) {
              lastPercent = percent;
              if (percent < 0) progressWatch.reset();
              try {
                replyPort.send(
                  DownloadProgress(
                    percent < 0 ? 0 : percent,
                    100,
                    pageUrl: pageUrl,
                    itemType,
                  ),
                );
              } catch (_) {}
            }
          }
        } finally {
          try {
            await sink.flush();
          } finally {
            await sink.close();
          }
        }
        if (received == 0 || received < total) {
          throw DownloadPoolException(
            'Incomplete file ($received of $total bytes)',
          );
        }
        await file.rename(pageUrl.fileName!);
      }, 3);
    }
  } catch (e) {
    if (itemType == ItemType.anime) {
      try {
        await File('${pageUrl.fileName!}.part').delete();
      } catch (_) {
        // never created
      }
    }
    throw DownloadPoolException(
      'Failed to process file: ${pageUrl.fileName!}',
      e,
    );
  }
}

/// Process an M3U8 download
Future<void> processM3u8Download(
  M3u8DownloadParams params,
  SendPort replyPort,
  Client client,
) async {
  int completed = 0;
  final total = params.segments.length;
  final queue = Queue<TsInfo>.from(params.segments);
  Object? failure;
  Future<void> worker() async {
    while (queue.isNotEmpty && failure == null) {
      final segment = queue.removeFirst();
      try {
        await _downloadSegment(segment, params, client);
        completed++;
        replyPort.send(
          DownloadProgress(completed, total, params.itemType, segment: segment),
        );
      } catch (error) {
        failure ??= error;
      }
    }
  }

  // Refill each slot immediately; a slow segment must not hold up a batch.
  // Settle all writers before reporting failure or reusing this worker.
  await Future.wait(
    List.generate(params.concurrentDownloads.clamp(1, 8), (_) => worker()),
  );
  if (failure != null) {
    replyPort.send(DownloadPoolException('M3U8 download failed', failure.toString()));
  } else {
    replyPort.send(DownloadComplete());
  }
}

bool _startsWithText(List<int> head, String text) =>
    String.fromCharCodes(
      head.take(64),
    ).replaceFirst('\u00EF\u00BB\u00BF', '').trimLeft().toLowerCase().startsWith(text);

/// The first bytes of an HLS playlist.
bool startsLikePlaylist(List<int> head) => _startsWithText(head, '#extm3u');

/// A playlist or a web page: text that must not be saved as a film.
bool isNotAFilm(List<int> head) =>
    startsLikePlaylist(head) ||
    _startsWithText(head, '<!doctype') ||
    _startsWithText(head, '<html');

/// Where the MPEG-TS packets start in a segment that a host disguised as a
/// PNG, JPEG or GIF picture; 0 when [head] is an ordinary segment.
int disguisedTsOffset(Uint8List head) {
  bool starts(List<int> magic) {
    if (head.length < magic.length) return false;
    for (var i = 0; i < magic.length; i++) {
      if (head[i] != magic[i]) return false;
    }
    return true;
  }

  if (!starts(const [0x89, 0x50, 0x4E, 0x47]) &&
      !starts(const [0xFF, 0xD8, 0xFF]) &&
      !starts(const [0x47, 0x49, 0x46, 0x38])) {
    return 0;
  }
  for (var i = 4; i + 376 < head.length; i++) {
    if (head[i] == 0x47 && head[i + 188] == 0x47 && head[i + 376] == 0x47) {
      return i;
    }
  }
  return 0;
}

Future<void> _stripImageHeader(File file) async {
  final input = await file.open();
  final Uint8List head;
  try {
    head = await input.read(64 * 1024);
  } finally {
    await input.close();
  }
  final offset = disguisedTsOffset(head);
  if (offset == 0) return;
  final bytes = await file.readAsBytes();
  await file.writeAsBytes(Uint8List.sublistView(bytes, offset));
}

/// Download a TS segment
Future<void> _downloadSegment(
  TsInfo ts,
  M3u8DownloadParams params,
  Client client,
) async {
  final file = File(path.join(params.tempDir, '${ts.name}.ts'));
  Uint8List decrypt(Uint8List bytes) {
    final iv = ts.iv;
    if (iv == null) {
      throw DownloadPoolException('Missing IV for segment: ${ts.name}');
    }
    return _aesDecrypt(bytes, ts.key!, iv);
  }

  final partial = File('${file.path}.part');
  try {
    await _withRetry(() async {
      try {
        if (M3u8Downloader.isDataUri(ts.url)) {
          final bytes = M3u8Downloader.decodeDataUriBytes(ts.url);
          final last = ts.rangeEnd ?? (bytes?.length ?? 0) - 1;
          if (bytes == null ||
              bytes.isEmpty ||
              (ts.rangeStart ?? 0) > last ||
              last >= bytes.length) {
            throw DownloadPoolException('Damaged segment: ${ts.name}');
          }
          final at = ts.rangeStart;
          var piece = at == null
              ? bytes
              : Uint8List.sublistView(bytes, at, last + 1);
          if (ts.key != null) piece = decrypt(piece);
          await partial.writeAsBytes(piece);
          await partial.rename(file.path);
          return;
        }
        final request = Request('GET', Uri.parse(ts.url));
        request.headers.addAll(params.headers ?? {});
        if (ts.rangeStart != null) {
          request.headers.removeWhere(
            (name, _) => name.toLowerCase() == HttpHeaders.rangeHeader,
          );
          request.headers[HttpHeaders.rangeHeader] =
              'bytes=${ts.rangeStart}-${ts.rangeEnd ?? ''}';
        } else if (!request.headers.keys.any(
          (name) => name.toLowerCase() == HttpHeaders.rangeHeader,
        )) {
          request.headers[HttpHeaders.rangeHeader] = 'bytes=0-';
        }
        final response = await client
            .send(request)
            .timeout(const Duration(seconds: 30));
        if (response.statusCode != 200 && response.statusCode != 206) {
          await response.stream.listen((_) {}).cancel();
          throw DownloadPoolException(
            'Failed to download segment: ${ts.name} (status ${response.statusCode})',
          );
        }
        final sink = partial.openWrite();
        try {
          await sink.addStream(
            response.stream.timeout(const Duration(seconds: 30)),
          );
          await sink.flush();
        } finally {
          await sink.close();
        }
        final length = await partial.length();
        if (length == 0 ||
            (response.contentLength != null &&
                length != response.contentLength)) {
          throw DownloadPoolException('Incomplete segment: ${ts.name}');
        }
        // A host that ignores the range sends the whole file every time.
        final start = ts.rangeStart, end = ts.rangeEnd;
        if (start != null && end != null && length != end - start + 1) {
          if (response.statusCode != 200 || length <= end) {
            throw DownloadPoolException('Incomplete segment: ${ts.name}');
          }
          final whole = await partial.open();
          final Uint8List piece;
          try {
            await whole.setPosition(start);
            piece = await whole.read(end - start + 1);
          } finally {
            await whole.close();
          }
          await partial.writeAsBytes(piece);
        }
        if (ts.key != null) {
          await partial.writeAsBytes(
            decrypt(await partial.readAsBytes()),
          );
        }
        await _stripImageHeader(partial);
        // A login or block page answered with 200 instead of the part.
        final opened = await partial.open();
        final List<int> start64;
        try {
          start64 = await opened.read(64);
        } finally {
          await opened.close();
        }
        if (isNotAFilm(start64)) {
          throw DownloadPoolException('Not a film segment: ${ts.name}');
        }
        // Only complete, decrypted segments may be reused after a retry.
        await partial.rename(file.path);
      } catch (_) {
        if (await partial.exists()) await partial.delete();
        rethrow;
      }
    }, 3);
  } catch (e) {
    throw DownloadPoolException('Failed to process segment: ${ts.name}', e);
  }
}

/// AES decryption
Uint8List _aesDecrypt(Uint8List encrypted, Uint8List key, Uint8List iv) {
  try {
    final encrypter = encrypt.Encrypter(
      encrypt.AES(encrypt.Key(key), mode: encrypt.AESMode.cbc),
    );
    return Uint8List.fromList(
      encrypter.decryptBytes(encrypt.Encrypted(encrypted), iv: encrypt.IV(iv)),
    );
  } catch (e) {
    throw DownloadPoolException('Decryption failed', e);
  }
}

/// Helper for retry
Future<T> _withRetry<T>(Future<T> Function() operation, int maxRetries) async {
  int attempts = 0;
  while (true) {
    try {
      attempts++;
      return await operation();
    } catch (e) {
      if (attempts >= maxRetries) {
        throw DownloadPoolException(
          'Operation failed after $maxRetries attempts',
          e,
        );
      }
      // 0.7.6: three tries within a few milliseconds were one try.
      await Future<void>.delayed(Duration(milliseconds: 400 * attempts));
    }
  }
}

/// Pool exception - ensure errors are stringified so they are guaranteed sendable across isolates
class DownloadPoolException implements Exception {
  final String message;
  final String? originalError;

  DownloadPoolException(this.message, [Object? error])
      : originalError = error != null ? '$error' : null;

  @override
  String toString() =>
      'DownloadPoolException: $message${originalError != null ? ' ($originalError)' : ''}';
}
