import 'package:mangayomi/yomihub/vpn/auto_tor.dart';
// ignore_for_file: non_nullable_equals_parameter, depend_on_referenced_packages, implementation_imports
import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';
import 'dart:ui' as ui show Codec, ImmutableBuffer;

import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:extended_image_library/src/extended_image_provider.dart';
import 'package:extended_image_library/src/platform.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:http_client_helper/http_client_helper.dart';
import 'package:mangayomi/providers/storage_provider.dart';
import 'package:mangayomi/repositories/settings_repository.dart';
import 'package:mangayomi/services/http/m_client.dart';
import 'package:mangayomi/utils/avif.dart';
import 'package:mangayomi/utils/image_load_timeout.dart';
import 'package:mangayomi/utils/log/logger.dart';
import 'package:mangayomi/yomihub/a6/a6_native.dart';
import 'package:mangayomi/yomihub/cloudflare/cf_backoff.dart';
import 'package:mangayomi/yomihub/library/local_image_uri.dart';
import 'package:mangayomi/yomihub/prefs/yomi_prefs.dart';
import 'package:path/path.dart';
import 'package:extended_image_library/src/network/extended_network_image_provider.dart'
    as image_provider;

// NOTE: encoded image bytes are intentionally NOT cached in memory here.
// The on-disk cache plus Flutter's decoded imageCache already cover repeat
// loads; an extra encoded-bytes layer only added ~50MB of resident memory.

/// Cache metadata for LRU eviction
class _CacheMetadata {
  final String path;
  final int size;
  final DateTime lastAccessed;

  _CacheMetadata({
    required this.path,
    required this.size,
    required this.lastAccessed,
  });
}

/// Global cache manager
class _CacheManager {
  static const _maxCacheSize = 500 * 1024 * 1024; // 500MB
  static final Map<String, DateTime> _lastEvictionCheck = {};
  static const _evictionThrottleInterval = Duration(minutes: 10);
  static bool _isEvicting = false;

  static Future<int> getCacheSize(Directory cacheDir) async {
    if (!await cacheDir.exists()) return 0;

    int totalSize = 0;
    try {
      await for (final entity in cacheDir.list(recursive: true)) {
        if (entity is File) {
          totalSize += await entity.length();
        }
      }
    } catch (_) {}
    return totalSize;
  }

  /// Triggers cache eviction asynchronously in the background without blocking the UI
  static void evictOldestIfNeededThrottled(Directory cacheDir) {
    final now = DateTime.now();
    final lastCheck = _lastEvictionCheck[cacheDir.path];
    if (lastCheck != null &&
        now.difference(lastCheck) < _evictionThrottleInterval) {
      return;
    }
    _lastEvictionCheck[cacheDir.path] = now;
    unawaited(evictOldestIfNeeded(cacheDir));
  }

  static Future<void> evictOldestIfNeeded(Directory cacheDir) async {
    if (_isEvicting) return;
    _isEvicting = true;
    try {
      final size = await getCacheSize(cacheDir);
      if (size <= _maxCacheSize) return;

      // Collect all cache files with metadata
      final List<_CacheMetadata> files = [];
      await for (final entity in cacheDir.list(recursive: true)) {
        if (entity is File) {
          try {
            final stat = await entity.stat();
            final lastTime = stat.accessed.isAfter(stat.modified)
                ? stat.accessed
                : stat.modified;
            files.add(
              _CacheMetadata(
                path: entity.path,
                size: stat.size,
                lastAccessed: lastTime,
              ),
            );
          } catch (_) {}
        }
      }

      // Sort by last accessed/modified (oldest first)
      files.sort((a, b) => a.lastAccessed.compareTo(b.lastAccessed));

      // Delete until under limit
      int currentSize = size;
      for (final file in files) {
        if (currentSize <= _maxCacheSize) break;
        try {
          final f = File(file.path);
          if (await f.exists()) {
            await f.delete();
            currentSize -= file.size;
          }
        } catch (e) {
          if (kDebugMode) print('Failed to delete cache file: $e');
        }
      }
    } catch (e) {
      if (kDebugMode) print('Error during cache eviction: $e');
    } finally {
      _isEvicting = false;
    }
  }
}

/// Callback hook allowing an extension runtime/bridge to fetch bytes for
/// synthetic extension-only image hosts (e.g. `damconuong-cache.local`).
typedef ExtensionImageFetcher = Future<Uint8List?> Function(
  Uri uri, {
  Map<String, String>? headers,
});

const String _kImageHostBreakerPrefsKey = 'imageHostBreaker075';
bool _isNetworkOnline = true;

/// Whether the device has a network, as the system last said.
bool get isDeviceOnline => _isNetworkOnline;
bool _breakerHydrated = false;
Timer? _breakerPersistTimer;
Map<String, dynamic>? _pendingBreakerSnapshot;
StreamSubscription<List<ConnectivityResult>>? _connectivitySub;
Future<void>? _connectivityInitFuture;
ExtensionImageFetcher? _extensionImageFetcher;

bool _isOnlineFromResults(List<ConnectivityResult> results) =>
    results.any((r) => r != ConnectivityResult.none);

void _schedulePersistBreaker(Map<String, dynamic> snapshot) {
  _pendingBreakerSnapshot = snapshot;
  if (!YomiPrefs.isOpen) return;
  _breakerPersistTimer ??= Timer(const Duration(milliseconds: 400), () {
    _breakerPersistTimer = null;
    final snap = _pendingBreakerSnapshot;
    _pendingBreakerSnapshot = null;
    if (snap == null || !YomiPrefs.isOpen) return;
    unawaited(YomiPrefs.set(_kImageHostBreakerPrefsKey, snap));
  });
}

void _ensureBreakerHydrated() {
  if (_breakerHydrated || !YomiPrefs.isOpen) return;
  _breakerHydrated = true;
  final saved = YomiPrefs.get<Map>(_kImageHostBreakerPrefsKey, const {});
  if (saved.isNotEmpty) {
    _imageHostBreaker.importState(saved);
  }
}

/// YomiHub 0.5.7 (QA3): one WARNING per host per minute for images that fail.
/// 0.6.7: ngắt tạm host ảnh lỗi liên tục (xem [ImageHostBreaker]).
/// 0.7.5: lưu trạng thái host hỏng qua các lần mở app (TTL 6 giờ) + bảo vệ mất
/// mạng chung qua [Connectivity] và giới hạn số host lỗi mạng đồng thời.
final ImageHostBreaker _imageHostBreaker = ImageHostBreaker(
  cooldownLadder: const <Duration>[
    Duration(seconds: 30),
    Duration(minutes: 2),
    Duration(minutes: 5),
    Duration(minutes: 15),
    Duration(minutes: 30),
  ],
  persistenceTtl: const Duration(hours: 6),
  maxPersistedCooldown: const Duration(minutes: 30),
  isOnline: () => _isNetworkOnline,
  onChanged: _schedulePersistBreaker,
);

final ImageFailWarnLog _imageWarnLog = ImageFailWarnLog(
  emit: (line) => AppLogger.log(line, logLevel: LogLevel.warning),
);

class CustomExtendedNetworkImageProvider
    extends ImageProvider<image_provider.ExtendedNetworkImageProvider>
    with ExtendedImageProvider<image_provider.ExtendedNetworkImageProvider>
    implements image_provider.ExtendedNetworkImageProvider {
  /// Deduplication map for in-flight image downloads to prevent multiple concurrent HTTP GET requests for the same URL
  static final Map<String, Future<Uint8List?>> _inFlightRequests = {};

  /// Registers an extension bridge callback used to fetch synthetic local
  /// image hosts (e.g. `damconuong-cache.local`). Pass `null` to clear.
  static void registerExtensionImageFetcher(ExtensionImageFetcher? fetcher) {
    _extensionImageFetcher = fetcher;
  }

  /// Hydrates persisted broken image hosts from [YomiPrefs] and attaches a
  /// lightweight connectivity listener so offline conditions do not trip
  /// per-host breakers. Safe to call multiple times.
  static Future<void> initImageHostBreakerPersistence() {
    _ensureBreakerHydrated();
    if (_connectivitySub != null) return Future<void>.value();
    return _connectivityInitFuture ??= _attachConnectivityListener();
  }

  static Future<void> _attachConnectivityListener() async {
    try {
      final conn = Connectivity();
      final current = await conn.checkConnectivity();
      if (current.isNotEmpty) {
        _isNetworkOnline = _isOnlineFromResults(current);
      }
      _connectivitySub ??= conn.onConnectivityChanged.listen((results) {
        if (results.isNotEmpty) {
          _isNetworkOnline = _isOnlineFromResults(results);
        }
      });
    } catch (_) {
      // Leave _isNetworkOnline = true when the platform channel is absent.
    } finally {
      _connectivityInitFuture = null;
    }
  }

  /// Decode Base64 or URL-encoded data URI (e.g. data:image/gif;base64,...)
  static Uint8List? tryDecodeDataUri(String url) {
    if (!url.startsWith('data:')) return null;
    try {
      final commaIndex = url.indexOf(',');
      if (commaIndex != -1) {
        final headerPart = url.substring(0, commaIndex);
        final dataPart = url.substring(commaIndex + 1);
        if (headerPart.contains(';base64')) {
          return base64Decode(dataPart.replaceAll(RegExp(r'\s+'), ''));
        } else {
          return Uint8List.fromList(utf8.encode(Uri.decodeComponent(dataPart)));
        }
      }
    } catch (_) {}
    return null;
  }

  /// Creates an object that fetches the image at the given URL.
  ///
  /// The arguments must not be null.
  CustomExtendedNetworkImageProvider(
    this.url, {
    this.scale = 1.0,
    this.headers,
    this.cache = true,
    this.retries = 3,
    this.timeLimit,
    this.timeRetry = const Duration(milliseconds: 100),
    this.cacheKey,
    this.printError = true,
    this.cacheRawData = false,
    this.cancelToken,
    this.imageCacheName,
    this.imageCacheFolderName,
    this.cacheMaxAge = const Duration(days: 30),
    this.showCloudFlareError = false,
    this.isCover = false,
  });

  /// The name of [ImageCache], you can define custom [ImageCache] to store this provider.
  @override
  final String? imageCacheName;

  /// Whether cache raw data if you need to get raw data directly.
  /// For example, we need raw image data to edit,
  /// but [ui.Image.toByteData()] is very slow. So we cache the image
  /// data here.
  @override
  final bool cacheRawData;

  /// The time limit to request image
  @override
  final Duration? timeLimit;

  /// The time to retry to request
  @override
  final int retries;

  /// The time duration to retry to request
  @override
  final Duration timeRetry;

  /// Whether cache image to local
  @override
  final bool cache;

  /// The URL from which the image will be fetched.
  @override
  final String url;

  /// The scale to place in the [ImageInfo] object of the image.
  @override
  final double scale;

  /// The HTTP headers that will be used with [HttpClient.get] to fetch image from network.
  @override
  final Map<String, String>? headers;

  /// The token to cancel network request
  @override
  final CancellationToken? cancelToken;

  /// Custom cache key
  @override
  final String? cacheKey;

  /// print error
  @override
  final bool printError;

  /// The max duration to cache image.
  /// After this time the cache is expired and the image is reloaded.
  @override
  final Duration? cacheMaxAge;

  final bool showCloudFlareError;

  /// True for cover/thumbnail images, which use shorter timeouts and prefer
  /// stale on-disk cache when the host is degraded or offline.
  final bool isCover;

  /// Last network error of this provider (reason shown to the user).
  Object? _lastNetError;

  final String? imageCacheFolderName;

  @override
  ImageStreamCompleter loadImage(
    image_provider.ExtendedNetworkImageProvider key,
    ImageDecoderCallback decode,
  ) {
    // Ownership of this controller is handed off to [_loadAsync]; it is that
    // method's responsibility to close the controller's stream when the image
    // has been loaded or an error is thrown.
    final StreamController<ImageChunkEvent> chunkEvents =
        StreamController<ImageChunkEvent>();

    return MultiFrameImageStreamCompleter(
      codec: _loadAsync(
        key as CustomExtendedNetworkImageProvider,
        chunkEvents,
        decode,
      ),
      scale: key.scale,
      chunkEvents: chunkEvents.stream,
      debugLabel: key.url,
      informationCollector: () {
        return <DiagnosticsNode>[
          DiagnosticsProperty<ImageProvider>('Image provider', this),
          DiagnosticsProperty<image_provider.ExtendedNetworkImageProvider>(
            'Image key',
            key,
          ),
        ];
      },
    );
  }

  @override
  Future<CustomExtendedNetworkImageProvider> obtainKey(
    ImageConfiguration configuration,
  ) {
    return SynchronousFuture<CustomExtendedNetworkImageProvider>(this);
  }

  @override
  Future<bool> evict({
    ImageCache? cache,
    ImageConfiguration configuration = ImageConfiguration.empty,
    bool includeLive = true,
  }) async {
    final String md5Key = cacheKey ?? keyToMd5(url);
    try {
      final Directory cacheImagesDirectory = await StorageProvider()
          .createCacheDirectory(imageCacheFolderName);
      final File cacheFile = File(join(cacheImagesDirectory.path, md5Key));
      if (await cacheFile.exists()) {
        await cacheFile.delete();
      }
    } catch (_) {}
    return super.evict(
      cache: cache,
      configuration: configuration,
      includeLive: includeLive,
    );
  }

  @override
  Future<ui.Codec> instantiateImageCodec(
    Uint8List data,
    ImageDecoderCallback decode,
  ) async {
    try {
      return await super.instantiateImageCodec(data, decode);
    } catch (_) {
      if (!Platform.isIOS || !isAvifImage(data)) rethrow;
      final png = await decodeAvifToPng(data);
      return decode(await ui.ImmutableBuffer.fromUint8List(png));
    }
  }

  Future<ui.Codec> _loadAsync(
    CustomExtendedNetworkImageProvider key,
    StreamController<ImageChunkEvent> chunkEvents,
    ImageDecoderCallback decode,
  ) async {
    try {
      assert(key == this);
      if (key.url.startsWith('data:')) {
        final dataUriBytes = tryDecodeDataUri(key.url);
        if (dataUriBytes != null) {
          try {
            return await instantiateImageCodec(dataUriBytes, decode);
          } catch (e) {
            throw StateError('Failed to load data URI $url: $e');
          }
        }
      }

      final String md5Key = cacheKey ?? keyToMd5(key.url);
      ui.Codec? result;
      // Kept so the final error, if any, says why instead of just "failed" —
      // both attempts below were previously swallowing the real exception.
      Object? lastError;
      bool networkAttempted = false;
      if (cache) {
        try {
          final cached = await _loadCacheWithStatus(key, chunkEvents, md5Key);
          networkAttempted = cached.attemptedNetwork;
          final Uint8List? data = cached.data;
          if (data != null) {
            result = await instantiateImageCodec(data, decode);
          }
        } catch (e) {
          lastError = e;
          if (kDebugMode) {
            print(e);
          }
        }
      }

      // A timed-out host (or a cache miss that already tried the network)
      // must not burn a second back-to-back request.
      if (result == null &&
          !networkAttempted &&
          !isImageLoadTimeout(lastError)) {
        try {
          final Uint8List? data = await _loadNetworkWithDeduplication(
            key,
            chunkEvents,
            md5Key,
          );
          if (data != null) {
            result = await instantiateImageCodec(data, decode);
          }
        } catch (e) {
          lastError = e;
          if (kDebugMode) {
            print(e);
          }
        }
      }

      //Failed to load
      if (result == null) {
        //result = await ui.instantiateImageCodec(kTransparentImage);
        final cause = lastError ?? key._lastNetError ?? _lastNetError;
        throw StateError(
          'Failed to load $url.${cause != null ? ' Cause: $cause' : ''}',
        );
      }

      return result;
    } finally {
      if (!chunkEvents.isClosed) {
        await chunkEvents.close();
      }
    }
  }

  /// Helper to deduplicate in-flight network downloads for non-cached or fallback requests
  Future<Uint8List?> _loadNetworkWithDeduplication(
    CustomExtendedNetworkImageProvider key,
    StreamController<ImageChunkEvent>? chunkEvents,
    String md5Key,
  ) async {
    final existingRequest = _inFlightRequests[md5Key];
    if (existingRequest != null) {
      return await existingRequest;
    }

    final future = _loadNetwork(key, chunkEvents);
    _inFlightRequests[md5Key] = future;
    try {
      return await future;
    } finally {
      _inFlightRequests.remove(md5Key);
    }
  }

  /// Get the image from cache folder with in-flight deduplication.
  Future<Uint8List?> _loadCache(
    CustomExtendedNetworkImageProvider key,
    StreamController<ImageChunkEvent>? chunkEvents,
    String md5Key,
  ) async => (await _loadCacheWithStatus(key, chunkEvents, md5Key)).data;

  Future<({Uint8List? data, bool attemptedNetwork})> _loadCacheWithStatus(
    CustomExtendedNetworkImageProvider key,
    StreamController<ImageChunkEvent>? chunkEvents,
    String md5Key,
  ) async {
    _ensureBreakerHydrated();
    final Directory cacheImagesDirectory = await StorageProvider()
        .createCacheDirectory(imageCacheFolderName);
    Uint8List? data;
    Uint8List? staleData;
    final File cacheFile = File(join(cacheImagesDirectory.path, md5Key));

    // exist, try to find cache image file
    if (await cacheFile.exists()) {
      final now = DateTime.now();
      bool expired = false;
      if (key.cacheMaxAge != null) {
        final DateTime lastModified = await cacheFile.lastModified();
        expired = now.difference(lastModified) > key.cacheMaxAge!;
      }
      Uint8List? diskBytes;
      try {
        diskBytes = await cacheFile.readAsBytes();
      } catch (_) {}
      if (diskBytes != null && diskBytes.isEmpty) {
        try {
          await cacheFile.delete();
        } catch (_) {}
      } else if (diskBytes != null) {
        if (!expired) {
          data = diskBytes;
          // Update last modified timestamp asynchronously for LRU tracking
          unawaited(cacheFile.setLastModified(now).catchError((_) {}));
        } else {
          // Keep expired cover/page bytes on disk until fresh bytes replace
          // them so a degraded or offline host never leaves a cached image blank.
          if (shouldKeepExpiredCacheFile(
                isCover: key.isCover,
                hasValidBytes: true,
              ) ||
              diskBytes.isNotEmpty) {
            staleData = diskBytes;
          }
          final uri = _resolveImageUri(key);
          final targetHost = uri == null ? '' : effectiveImageHost(uri);
          final isHostBlocked = targetHost.isNotEmpty &&
              _imageHostBreaker.blockedFor(targetHost) != null;
          final isFakeHost = uri != null &&
              isFakeLocalImageHost(uri.host) &&
              _extensionImageFetcher == null;
          if (shouldPreferStaleCache(
            isHostBlocked: isHostBlocked,
            isOffline: !_isNetworkOnline,
            isFakeLocalHost: isFakeHost,
          )) {
            return (data: staleData, attemptedNetwork: false);
          }
        }
      }
    }

    // load from network with in-flight request coalescing
    if (data == null) {
      final existingRequest = _inFlightRequests[md5Key];
      if (existingRequest != null) {
        final fetched = await existingRequest;
        return (data: fetched ?? staleData, attemptedNetwork: true);
      }

      final future = _loadNetwork(key, chunkEvents);
      _inFlightRequests[md5Key] = future;

      try {
        data = await future;
        if (data != null) {
          try {
            // cache image file
            await File(join(cacheImagesDirectory.path, md5Key))
                .writeAsBytes(data);
            // Evict old cache in background if needed (throttled)
            _CacheManager.evictOldestIfNeededThrottled(cacheImagesDirectory);
          } catch (_) {}
        } else if (staleData != null) {
          return (data: staleData, attemptedNetwork: true);
        }
      } catch (e) {
        if (staleData != null && e is! OperationCanceledError) {
          return (data: staleData, attemptedNetwork: true);
        }
        rethrow;
      } finally {
        _inFlightRequests.remove(md5Key);
      }
    }

    return (data: data, attemptedNetwork: data == null);
  }

  Uri? _resolveImageUri(CustomExtendedNetworkImageProvider key) {
    String resolvedUrl = key.url.trim();
    if (resolvedUrl.startsWith('//')) {
      resolvedUrl = 'https:$resolvedUrl';
    } else if (resolvedUrl.startsWith('/') ||
        (!resolvedUrl.startsWith('http://') &&
            !resolvedUrl.startsWith('https://'))) {
      final ref =
          key.headers?['Referer'] ??
          key.headers?['referer'] ??
          key.headers?['Origin'] ??
          key.headers?['origin'];
      if (ref != null && ref.isNotEmpty) {
        final refUri = Uri.tryParse(ref);
        if (refUri != null && refUri.hasScheme && refUri.hasAuthority) {
          final slash = resolvedUrl.startsWith('/') ? '' : '/';
          resolvedUrl = '${refUri.scheme}://${refUri.authority}$slash$resolvedUrl';
        }
      }
    }
    final Uri? resolved = Uri.tryParse(resolvedUrl);
    if (resolved == null || !resolved.hasScheme || !resolved.hasAuthority) {
      return null;
    }
    return resolved;
  }

  /// Get the image from network.
  Future<Uint8List?> _loadNetwork(
    CustomExtendedNetworkImageProvider key,
    StreamController<ImageChunkEvent>? chunkEvents,
  ) async {
    if (key.url.startsWith('data:')) {
      return tryDecodeDataUri(key.url);
    }
    // 0.6.7 (log 17 dòng 946/1015/1029): ảnh bìa từ bộ nhớ máy (content://,
    // file://) đọc thẳng – trước đây bị gửi như URL HTTP và luôn "từ chối".
    if (isLocalImageUri(key.url)) {
      try {
        return await readLocalImageUri(key.url);
      } catch (e) {
        _lastNetError = e;
        key._lastNetError = e;
        AppLogger.logOnce(
          'local-img:${key.url.hashCode}',
          '[Ảnh cục bộ] Không đọc được ảnh từ bộ nhớ máy.',
          logLevel: LogLevel.warning,
        );
        return null;
      }
    }
    try {
      _ensureBreakerHydrated();
      final Uri? resolved = _resolveImageUri(key);
      if (resolved == null) {
        return null;
      }
      // 0.7.5: synthetic extension-only local hosts (e.g. damconuong-cache.local)
      // cannot be resolved over DNS. Route through the extension bridge hook if
      // registered, otherwise fail fast without retries or breaker pollution.
      if (isFakeLocalImageHost(resolved.host)) {
        final fetcher = _extensionImageFetcher;
        if (fetcher == null) {
          final msg =
              'Tên miền ảnh nội bộ giả (${resolved.host}) cần tiện ích xử lý';
          _lastNetError = msg;
          key._lastNetError = msg;
          AppLogger.logOnce(
            'fake-local-img:${resolved.host.toLowerCase()}',
            '[Ảnh] Bỏ qua tên miền nội bộ giả ${resolved.host} (chưa có cầu nối tiện ích)',
            logLevel: LogLevel.warning,
          );
          return null;
        }
        try {
          final limit = imageTimeoutFor(resolved, isCover: key.isCover);
          final extBytes = await withImageTimeout(
            fetcher(resolved, headers: key.headers),
            host: resolved.host,
            phase: 'extension',
            timeout: limit,
          );
          if (extBytes != null && extBytes.isNotEmpty) return extBytes;
          return null;
        } catch (e) {
          _lastNetError = e;
          key._lastNetError = e;
          AppLogger.logOnce(
            'fake-local-img-err:${resolved.host.toLowerCase()}',
            '[Ảnh] Không tải được ${resolved.host} qua cầu nối tiện ích: $e',
            logLevel: LogLevel.warning,
          );
          return null;
        }
      }
      final cosmeticIcon = isCosmeticIconFailure(resolved.toString());
      if (cosmeticIcon && isKnownFailedIconUrl(resolved.toString())) {
        return null;
      }
      final targetHost = effectiveImageHost(resolved);
      final cfHostKey = targetHost.isEmpty ? '' : CfBackoff.hostKey(targetHost);
      if (key.isCover && !showCloudFlareError && cfHostKey.isNotEmpty) {
        final cfWait = CfBackoff.instance.remainingCooldown(cfHostKey);
        if (cfWait != null) {
          CfBackoff.instance.recordSuppressed(cfHostKey, label: targetHost);
          final msg = '$targetHost tạm nghỉ Cloudflare ${CfBackoff.formatDurationVi(cfWait)}';
          _lastNetError = msg;
          key._lastNetError = msg;
          return null;
        }
      }
      final pause = targetHost.isEmpty ? null : _imageHostBreaker.blockedFor(targetHost);
      if (pause != null) {
        final msg = '$targetHost tạm ngưng ${pause.inSeconds}s sau nhiều lần lỗi liên tiếp';
        _lastNetError = msg;
        key._lastNetError = msg;
        return null;
      }
      final StreamedResponse? response = await _tryGetResponse(
        resolved,
        isCover: key.isCover,
      );

      if (response != null) {
        _imageHostBreaker.noteHttpResponse(response.statusCode);
      }

      if (response == null || response.statusCode != HttpStatus.ok) {
        yhA6Diag('img ${resolved.host} HTTP ${response?.statusCode} ${response?.headers['server'] ?? ''} ${response?.headers['content-type'] ?? ''}');
        final httpErr = 'HTTP ${response?.statusCode}';
        _lastNetError = httpErr;
        key._lastNetError = httpErr;
        if (cosmeticIcon) {
          markFailedIconUrl(resolved.toString());
          return null;
        }
        _imageWarnLog.record(logImageHost(resolved.toString()), '${logImageHost(resolved.toString())} $httpErr');
        if (targetHost.isNotEmpty &&
            ImageHostBreaker.countsAsHostFailure(response?.statusCode) &&
            _imageHostBreaker.fail(targetHost, statusCode: response?.statusCode)) {
          final dur = _imageHostBreaker.lastCooldownFor(targetHost);
          final lvl = _imageHostBreaker.tripLevel(targetHost);
          final durLabel = dur.inMinutes >= 1
              ? '${dur.inMinutes} phút'
              : '${dur.inSeconds} giây';
          AppLogger.logOnce(
            'img-breaker:$targetHost:$lvl',
            '[Ảnh] ${logImageHost(resolved.toString())} lỗi liên tục ($httpErr) – tạm ngưng tải ảnh từ máy chủ này $durLabel',
            logLevel: LogLevel.warning,
          );
        }
        return null;
      }

      final int total = response.contentLength ?? 0;
      final BytesBuilder bytesBuilder = BytesBuilder(copy: false);
      int received = 0;

      final recvLimit = imageTimeoutFor(resolved, isCover: key.isCover);
      await for (final chunk in response.stream.timeout(
        recvLimit,
        onTimeout: (sink) => sink.addError(
          ImageLoadTimeoutException(resolved.host, recvLimit, phase: 'receive'),
        ),
      )) {
        bytesBuilder.add(chunk);
        received += chunk.length;
        if (chunkEvents != null && !chunkEvents.isClosed) {
          chunkEvents.add(
            ImageChunkEvent(
              cumulativeBytesLoaded: received,
              expectedTotalBytes: total > 0 ? total : null,
            ),
          );
        }
      }

      final Uint8List bytes = bytesBuilder.takeBytes();
      if (bytes.isEmpty) {
        return await Future<Uint8List>.error(
          StateError('NetworkImage is an empty file: $resolved'),
        );
      }
      if (bytes.length >= 6) {
        final prefix = String.fromCharCodes(bytes.sublist(0, bytes.length < 40 ? bytes.length : 40)).toLowerCase();
        if (prefix.contains('<!doctype') || prefix.contains('<html') || prefix.contains('{"error"') || prefix.contains('{"code"')) {
          // 0.6.3 (log 18–20/11: uploads.mangadex.org covers at every start):
          // an ISP block page instead of the picture – the next loads of this
          // host go through Tor when Tor is connected.
          if (prefix.contains('<html') || prefix.contains('<!doctype')) {
            if (YomiAutoTor.torProxy() != null && YomiAutoTor.enabled && !YomiAutoTor.isRouted(resolved.host)) {
              YomiAutoTor.remember(resolved.host, 'trang HTML thay vì ảnh');
            }
          }
          return await Future<Uint8List>.error(
            StateError('Server returned error/HTML instead of image: $resolved'),
          );
        }
      }

      final okHost = effectiveImageHost(resolved);
      if (okHost.isNotEmpty) {
        _imageHostBreaker.success(okHost);
        CfBackoff.instance.clear(okHost);
      }
      return bytes;
    } on OperationCanceledError catch (_) {
      if (kDebugMode) {
        print('User cancel request $url.');
      }
      return Future<Uint8List>.error(StateError('User cancel request $url.'));
    } catch (e) {
      yhA6Diag('img ${key.url.length > 90 ? key.url.substring(0, 90) : key.url} LOI $e');
      if (kDebugMode) {
        print(e);
      }
      _lastNetError = e;
      key._lastNetError = e;
      if (isCosmeticIconFailure(key.url)) {
        markFailedIconUrl(key.url);
        return null;
      }
      _imageWarnLog.record(
        logImageHost(key.url),
        e is ImageLoadTimeoutException ? e : '${key.url} $e',
      );
      final keyUri = _resolveImageUri(key);
      final failedHost = keyUri == null ? '' : effectiveImageHost(keyUri);
      if (failedHost.isNotEmpty && _imageHostBreaker.fail(failedHost, statusCode: null)) {
        final dur = _imageHostBreaker.lastCooldownFor(failedHost);
        final lvl = _imageHostBreaker.tripLevel(failedHost);
        final durLabel = dur.inMinutes >= 1
            ? '${dur.inMinutes} phút'
            : '${dur.inSeconds} giây';
        AppLogger.logOnce(
          'img-breaker:$failedHost:$lvl',
          '[Ảnh] ${logImageHost(key.url)} lỗi liên tục – tạm ngưng tải ảnh từ máy chủ này $durLabel',
          logLevel: LogLevel.warning,
        );
      }
      // A timeout is surfaced (not swallowed into null) so the in-flight
      // entry is released and the UI can say why; "Thử lại" re-requests.
      if (isImageLoadTimeout(e)) rethrow;
    } finally {
      // StreamController ownership belongs to _loadAsync, so it is not closed prematurely here.
    }
    return null;
  }

  /// YomiHub 0.1.6: covers/pages that failed in 0.1.5 logs fell in three
  /// groups, each with its own retry here:
  ///  * hotlink protection (e.g. i.hinhhinh.com, xvideos-cdn, uploads.mangadex.org):
  ///    401/403/404 unless the site's Referer or root domain is sent;
  ///  * domains the ISP DNS does not resolve (connection error before any
  ///    response): retried once through DNS-over-HTTPS;
  ///  * Cloudflare challenge on the image host: handled by MClient (cookie +
  ///    matching User-Agent, see YomiCf).
  Future<StreamedResponse> _getResponse(
    Uri resolved, {
    bool isCover = false,
  }) async {
    final base = <String, String>{
      ...?headers,
      'Accept-Encoding': 'gzip, deflate, br',
      'Accept': 'image/avif,image/webp,image/apng,image/svg+xml,image/*,*/*;q=0.8',
      'Connection': 'keep-alive',
    };
    if (base['User-Agent'] == 'Aidoku') {
      base['User-Agent'] = settingsRepository.current.userAgent!;
    }

    final targetHost = effectiveImageHost(resolved);
    final connectLimit = imageConnectTimeoutFor(
      resolved,
      priorHostFailures:
          targetHost.isEmpty ? 0 : _imageHostBreaker.failCountFor(targetHost),
      isCover: isCover,
    );
    Future<StreamedResponse> send(
      Map<String, String> h, {
      bool dartClient = false,
      bool doh = false,
    }) {
      final r = Request('GET', resolved)..headers.addAll(h);
      final reqOpts = <String, dynamic>{
        if (dartClient) 'useDartHttpClient': true,
        if (connectLimit != null) 'connectTimeout': connectLimit.inSeconds,
      };
      final client = doh
          ? MClient.dohFallback(showCloudFlareError: showCloudFlareError)
          : MClient.init(
              reqcopyWith: reqOpts.isEmpty ? null : reqOpts,
              showCloudFlareError: showCloudFlareError,
            );
      return client.send(r);
    }

    Future<void> drain(StreamedResponse r) async {
      try {
        await r.stream.drain<void>();
      } catch (_) {}
    }

    StreamedResponse response;
    try {
      response = await send(base);
    } catch (e) {
      // DNS / connection failure: try the other HTTP stack, then DoH.
      try {
        response = await send(base, dartClient: true);
      } catch (_) {
        try {
          response = await send(base, doh: true);
        } catch (_) {
          rethrow;
        }
      }
    }
    if (response.statusCode == HttpStatus.ok) return response;

    // 0.7.6 (Nhóm I): a Cloudflare challenge cannot be solved by trying
    // different Referer headers — avoid sending 4 extra useless requests per
    // blocked cover/page and rest silent background fetches.
    if (isCloudflareChallengeResponse(response.statusCode, response.headers)) {
      if (!showCloudFlareError) {
        final cfKey = CfBackoff.hostKey(effectiveImageHost(resolved));
        if (cfKey.isNotEmpty) {
          CfBackoff.instance.recordBlock(cfKey, label: cfKey);
        }
      }
      return response;
    }

    final variants = <Map<String, String>>[];
    if (response.statusCode == HttpStatus.forbidden ||
        response.statusCode == HttpStatus.unauthorized ||
        response.statusCode == HttpStatus.notFound ||
        response.statusCode >= 500) {
      final hasRef = base.keys.any((k) => k.toLowerCase() == 'referer');
      // 1. Without referer (if base had referer)
      if (hasRef) {
        variants.add(Map.of(base)..removeWhere((k, _) => k.toLowerCase() == 'referer'));
      }
      // 2. Referer with exact host
      variants.add({...base, 'Referer': '${resolved.scheme}://${resolved.host}/'});

      // 3. Root domain referer (e.g. for uploads.mangadex.org -> https://mangadex.org/)
      final hostParts = resolved.host.split('.');
      if (hostParts.length > 2) {
        final rootHost = hostParts.sublist(hostParts.length - 2).join('.');
        variants.add({...base, 'Referer': '${resolved.scheme}://$rootHost/'});
      }

      // 4. Without referer (if base did not have one)
      if (!hasRef) {
        variants.add(Map.of(base)..removeWhere((k, _) => k.toLowerCase() == 'referer'));
      }
    }

    for (var i = 0; i < variants.length; i++) {
      await drain(response);
      try {
        final next = await send(variants[i], dartClient: i == 0, doh: i == variants.length - 1);
        if (next.statusCode == HttpStatus.ok) {
          return next;
        }
        response = next;
      } catch (_) {
        // continue trying next variant
      }
    }
    return response;
  }

  // Http get with cancel, exponential backoff retry
  Future<StreamedResponse?> _tryGetResponse(
    Uri resolved, {
    bool isCover = false,
  }) async {
    cancelToken?.throwIfCancellationRequested();

    int attempt = 0;
    final limit = imageTimeoutFor(resolved, isCover: isCover); // 0.6.2: cổng Kotatsu chờ lâu hơn; 0.7.5: ảnh bìa ngắn hơn
    final deadline = DateTime.now().add(limit);
    while (attempt < retries) {
      try {
        final remaining = deadline.difference(DateTime.now());
        if (remaining <= Duration.zero) {
          throw ImageLoadTimeoutException(resolved.host, limit);
        }
        return await CancellationTokenSource.register(
          cancelToken,
          withImageTimeout(
            _getResponse(resolved, isCover: isCover),
            host: resolved.host,
            timeout: remaining,
          ),
        );
      } catch (e) {
        if (e is ImageLoadTimeoutException) rethrow;
        attempt++;
        if (attempt >= retries) {
          rethrow;
        }

        // Exponential backoff: 100ms, 200ms, 400ms, 800ms, etc.
        final backoffDelay = Duration(
          milliseconds: timeRetry.inMilliseconds * (1 << attempt),
        );

        if (kDebugMode) {
          print(
            'Retry attempt $attempt/$retries after ${backoffDelay.inMilliseconds}ms',
          );
        }

        await Future.delayed(backoffDelay);
        cancelToken?.throwIfCancellationRequested();
      }
    }

    return null;
  }

  @override
  bool operator ==(dynamic other) {
    if (other.runtimeType != runtimeType) {
      return false;
    }
    return other is CustomExtendedNetworkImageProvider &&
        url == other.url &&
        scale == other.scale &&
        cacheRawData == other.cacheRawData &&
        timeLimit == other.timeLimit &&
        cancelToken == other.cancelToken &&
        timeRetry == other.timeRetry &&
        cache == other.cache &&
        cacheKey == other.cacheKey &&
        //headers == other.headers &&
        retries == other.retries &&
        imageCacheName == other.imageCacheName &&
        cacheMaxAge == other.cacheMaxAge;
  }

  @override
  int get hashCode => Object.hash(
    url,
    scale,
    cacheRawData,
    timeLimit,
    cancelToken,
    timeRetry,
    cache,
    cacheKey,
    //headers,
    retries,
    imageCacheName,
    cacheMaxAge,
  );

  @override
  String toString() => '$runtimeType("$url", scale: $scale)';

  @override
  /// Get network image data from cached
  Future<Uint8List?> getNetworkImageData({
    StreamController<ImageChunkEvent>? chunkEvents,
  }) async {
    if (url.startsWith('data:')) {
      return tryDecodeDataUri(url);
    }

    final String uId = cacheKey ?? keyToMd5(url);

    if (cache) {
      return await _loadCache(this, chunkEvents, uId);
    }

    return await _loadNetworkWithDeduplication(this, chunkEvents, uId);
  }

  @override
  WebHtmlElementStrategy get webHtmlElementStrategy =>
      WebHtmlElementStrategy.fallback;
}
