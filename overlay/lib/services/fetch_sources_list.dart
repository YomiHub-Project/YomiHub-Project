import 'dart:async';
import 'package:mangayomi/yomihub/extensions/ext_errors.dart';
import 'package:mangayomi/yomihub/extensions/ext_update_failure_cache.dart';
import 'package:mangayomi/yomihub/ireader/ireader_bridge.dart';
import 'package:mangayomi/yomihub/vbook/vbook_bridge.dart';
import 'package:mangayomi/yomihub/net/gh_mirror.dart';
import 'package:mangayomi/yomihub/mes/yomi_mes.dart';
import 'package:mangayomi/yomihub/extensions/url_override.dart';
import 'package:mangayomi/yomihub/prefs/yomi_prefs.dart';
import 'package:mangayomi/yomihub/repos/dead_repos.dart';
import 'package:mangayomi/yomihub/repos/lenient_json.dart';
import 'dart:convert';
import 'dart:io';

import 'package:http_interceptor/http_interceptor.dart';
import 'package:mangayomi/eval/model/filter.dart';
import 'package:mangayomi/eval/model/source_preference.dart';
import 'package:mangayomi/repositories/source_repository.dart';
import 'package:mangayomi/eval/aidoku/service.dart';
import 'package:mangayomi/models/manga.dart';
import 'package:mangayomi/models/settings.dart';
import 'package:mangayomi/models/source.dart';
import 'package:mangayomi/services/http/m_client.dart';
import 'package:mangayomi/services/isolate_service.dart';
import 'package:mangayomi/services/extension_store_service.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:mangayomi/utils/log/logger.dart';

Future<void> fetchSourcesList({
  int? id,
  required bool refresh,
  required String androidProxyServer,
  required bool autoUpdateExtensions,
  required ItemType itemType,
  required Repo? repo,
  InterceptedClient? client,
  String? appVersion,
}) async {
  final url = repo?.jsonUrl;
  if (repo == null || url == null || url.trim().isEmpty) {
    throw const FormatException('Missing repository URL');
  }

  if ((repo.name == null ||
          repo.name!.isEmpty ||
          repo.name == '.dist' ||
          repo.name == 'dist')) {
    final uri = Uri.tryParse(url);
    if (uri != null &&
        uri.host == 'raw.githubusercontent.com' &&
        uri.pathSegments.length >= 2) {
      repo.name = uri.pathSegments[1];
    }
  }

  // Ensure persisted dead-repo tracking is open before start-up checks.
  if (!YomiPrefs.isOpen) {
    try {
      await YomiPrefs.ready.timeout(const Duration(seconds: 5));
    } catch (_) {}
  }

  // 0.6.8: a repo that answered 404/410/451 twice in a row is skipped for
  // 3 days (deleted upstream repos warned repeatedly in every session).
  // 0.7.0/0.7.3: collapse all dead/skipped repo warnings to <= 1 line/day.
  if (YomiDeadRepos.shouldSkip(url)) {
    final invalid =
        YomiDeadRepos.codeOf(url) == YomiDeadRepos.invalidFormatCode;
    YomiDeadRepos.logGoneSummaryOnce(url, invalid: invalid);
    throw YomiLoggedError(
      invalid
          ? const FormatException('Invalid repository index (remembered)')
          : const HttpException('Repository removed (remembered)'),
    );
  }

  final http = client ?? MClient.init(reqcopyWith: {'useDartHttpClient': true});
  final currentVersion = appVersion ?? (await PackageInfo.fromPlatform()).version;

  List<Source> sourceList = [];

  // Try parsing with ExtensionStoreService (.pb, NetworkExtensionStore JSON, or legacy min.json)
  final storeResult = await ExtensionStoreService.fetchStore(url, http);
  if (storeResult != null && storeResult.sources.isNotEmpty) {
    if (YomiDeadRepos.strikes(url) > 0) unawaited(YomiDeadRepos.markAlive(url));
    sourceList = storeResult.sources
        .where(
          (source) =>
              source.itemType == itemType &&
              (source.sourceCodeLanguage == SourceCodeLanguage.aidoku ||
                  source.sourceCodeLanguage == SourceCodeLanguage.lnreader ||
                  source.appMinVerReq == null ||
                  source.appMinVerReq!.isEmpty ||
                  compareVersions(yomiEngineVersion(currentVersion), source.appMinVerReq!) > -1),
        )
        .toList();
  } else if (url.toLowerCase().endsWith('.pb') ||
      (storeResult == null &&
          (ExtensionStoreService.lastFailure[url]?.logged == true ||
              ExtensionStoreService.lastFailure[url]?.isFormat == true))) {
    // 0.5.7 (S1): a .pb index can only be read by ExtensionStoreService; the
    // JSON fallback below always ended in "FormatException: Invalid
    // repository index" (logs 7: x.noz.one/yuzono/cursed/index.pb, the first
    // download had simply timed out). Say what really happened instead.
    final f = ExtensionStoreService.lastFailure[url];
    final reason = f?.message ??
        (storeResult != null ? 'chỉ mục không có tiện ích nào' : 'không đọc được chỉ mục');
    if ((f == null || !f.logged) && YomiDeadRepos.markLoggedOnce(url)) {
      AppLogger.logOnce(
        'repo-idx:$url',
        '[Kho tiện ích] $url: $reason',
        logLevel: LogLevel.warning,
      );
    }
    if (f?.isFormat == true && f?.recordedInvalid != true) {
      await YomiDeadRepos.markInvalid(url);
    }
    if (f?.isFormat == true &&
        YomiDeadRepos.strikes(url) >= YomiDeadRepos.skipAfter) {
      YomiDeadRepos.suggestRemovalOnce(url, invalid: true);
    }
    throw YomiLoggedError(FormatException('Không đọc được kho $url: $reason'));
  } else {
    // Fallback parsing for non-Mihon direct JSON lists (LNReader or custom format)
    try {
      var effectiveUrl = url;
      var req = await GhMirror.get(
        http,
        Uri.parse(url),
        timeout: ExtensionStoreService.indexTimeout,
      );
      // 0.6.4 (Windows log 0.6.3: Schnitzel5/sugoi-modules 404): some repos
      // only publish index.json (or only index.min.json) – try the sibling
      // name before giving up.
      final sibling = yomiSiblingIndexUrl(url);
      if (req.statusCode == 404 && sibling != null) {
        final alt = await GhMirror.get(
          http,
          Uri.parse(sibling),
          timeout: ExtensionStoreService.indexTimeout,
        );
        if (alt.statusCode == 200 && alt.bodyBytes.isNotEmpty) {
          req = alt;
          effectiveUrl = sibling;
        }
      }
      if (req.statusCode == 200 && req.bodyBytes.isNotEmpty) {
        dynamic decoded;
        final bytes = req.bodyBytes;
        if (ExtensionStoreService.looksLikeHtml(bytes)) {
          final msg = ExtensionStoreService.htmlMessage(bytes);
          if (YomiDeadRepos.markLoggedOnce(url)) {
            AppLogger.logOnce(
              'repo-html:$url',
              '[Kho tiện ích] $url: $msg',
              logLevel: LogLevel.warning,
            );
          }
          throw YomiLoggedError(FormatException('HTML response instead of index: $msg'));
        }
        if (url.toLowerCase().endsWith('.pb')) {
          decoded = null;
        } else if (bytes.length >= 2 && bytes[0] == 0x1F && bytes[1] == 0x8B) {
          try {
            final uncompressed = gzip.decode(bytes);
            decoded = jsonDecode(utf8.decode(uncompressed));
          } catch (_) {
            decoded = null;
          }
        } else {
          try {
            // 0.6.8: tolerate hand-edited indexes (trailing/missing commas).
            decoded = YomiLenientJson.decode(repoText(req));
          } catch (_) {
            decoded = null;
          }
        }
        if (decoded is Map) {
          final map = decoded is Map<String, dynamic>
              ? decoded
              : Map<String, dynamic>.from(decoded);
          if (ExtensionStoreService.isRecognizedStoreMap(map)) {
            final parsed = await ExtensionStoreService.parseJsonMap(
              effectiveUrl,
              map,
              http,
            );
            if (YomiDeadRepos.strikes(url) > 0) unawaited(YomiDeadRepos.markAlive(url));
            sourceList = (parsed?.sources ?? const <Source>[])
                .where(
                  (source) =>
                      source.itemType == itemType &&
                      (source.sourceCodeLanguage == SourceCodeLanguage.aidoku ||
                          source.sourceCodeLanguage == SourceCodeLanguage.lnreader ||
                          source.appMinVerReq == null ||
                          source.appMinVerReq!.isEmpty ||
                          compareVersions(
                                yomiEngineVersion(currentVersion),
                                source.appMinVerReq!,
                              ) >
                              -1),
                )
                .toList();
          } else {
            throw const FormatException('Invalid repository index');
          }
        } else {
          if (decoded is! List) throw const FormatException('Invalid repository index');
          if (YomiDeadRepos.strikes(url) > 0) unawaited(YomiDeadRepos.markAlive(url));
          sourceList = decoded
              .expand((e) sync* {
                if (e['id'] is String &&
                    e['name'] != null &&
                    e['site'] != null &&
                    e['lang'] != null &&
                    e['version'] != null &&
                    e['url'] != null &&
                    e['iconUrl'] != null) {
                  final src = Source.fromJson(e)
                    ..apiUrl = ''
                    ..appMinVerReq = ''
                    ..dateFormat = ''
                    ..dateFormatLocale = ''
                    ..hasCloudflare = false
                    ..headers = ''
                    ..isActive = true
                    ..isAdded = false
                    ..isFullData = false
                    ..isNsfw = false
                    ..isPinned = false
                    ..lastUsed = false
                    ..sourceCode = ''
                    ..typeSource = ''
                    ..versionLast = e['version'] ?? '0.0.1'
                    ..isObsolete = false
                    ..isLocal = false
                    ..lang = _convertLang(e)
                    ..baseUrl = e['site']
                    ..sourceCodeUrl = e['url']
                    ..sourceCodeLanguage = SourceCodeLanguage.lnreader
                    ..itemType = ItemType.novel
                    ..notes = "Performance might be poor due to limited engine";
                  src.id =
                      'lnreader-plugin-"${src.name}"."${src.lang}"'.hashCode;
                  yield src;
                } else if (e is Map<String, dynamic>) {
                  try {
                    yield Source.fromJson(e);
                  } catch (_) {}
                }
              })
              .where(
                (source) =>
                    source.itemType == itemType &&
                    (source.appMinVerReq == null ||
                        source.appMinVerReq!.isEmpty ||
                        compareVersions(yomiEngineVersion(currentVersion), source.appMinVerReq!) >
                            -1),
              )
              .toList();
        }
      } else if (yomiRepoGone(req.statusCode)) {
        // 0.6.4: a removed repo (404/410, 451 = taken down by DMCA – e.g.
        // MiraiEnoki/anymex_extensions) is not an app error: warn once per
        // session with what to do instead of an ERROR on every refresh.
        await YomiDeadRepos.markGone(url, req.statusCode);
        if (YomiDeadRepos.markLoggedOnce(url) && YomiDeadRepos.consumeDailyDeadLog()) {
          AppLogger.logOnce(
            'repo-gone:$url',
            '[Kho tiện ích] Kho $url không còn tồn tại (HTTP ${req.statusCode}${req.statusCode == 451 ? ' – bị gỡ theo yêu cầu bản quyền' : ''}) – '
                'hãy xoá kho này hoặc thay địa chỉ mới trong Duyệt › Kho tiện ích.',
            logLevel: LogLevel.warning,
          );
        }
        if (YomiDeadRepos.strikes(url) >= YomiDeadRepos.skipAfter) {
          YomiDeadRepos.suggestRemovalOnce(url, invalid: false);
        }
        throw YomiLoggedError(HttpException('Repository removed: HTTP ${req.statusCode}'));
      } else if (req.statusCode >= 500) {
        // 0.6.8: a temporary server error (codeberg.org 503, log 04/12 21:17:
        // ERROR + full Dart stack) is the host's problem, not the app's – one
        // warning per repo and session, no stack trace.
        if (YomiDeadRepos.markLoggedOnce(url)) {
          AppLogger.logOnce(
            'repo-5xx:$url',
            '[Kho tiện ích] Máy chủ kho $url đang lỗi tạm thời (HTTP ${req.statusCode}) – sẽ thử lại ở lần làm mới sau.',
            logLevel: LogLevel.warning,
          );
        }
        throw YomiLoggedError(HttpException('Repository server error: HTTP ${req.statusCode}'));
      } else {
        throw HttpException('Invalid repository response: HTTP ${req.statusCode}');
      }
    } on YomiLoggedError {
      rethrow;
    } catch (e, st) {
      // A failure here drops sources from the list with no sign of why.
      final t = e.toString().toLowerCase();
      // 0.5.2: a repo whose TLS handshake fails (kohiden.xyz, logs 06/11
      // 07:15-07:21: the same ERROR + stack 5 times) is a site problem too.
      if (t.contains('host lookup') || t.contains('socketexception') ||
          t.contains('timeout') || t.contains('connection') ||
          t.contains('handshake') || t.contains('certificate')) {
        // offline / DNS: not an app error. 0.5.1: once per HOST and session
        // (logs 03/11 14:15: 45 lines in 13 s, one per repo, while the
        // device was offline – github.com, codeberg.org, api.github.com and
        // the jsDelivr mirrors all failed at the same time).
        final host = Uri.tryParse(url)?.host ?? url;
        AppLogger.logOnce('repo-net:$host', 'fetchSourcesList: $host unreachable (vd. $url): ${YomiExtErrors.short(e)} – sẽ thử lại khi có mạng');
      } else if (e is FormatException) {
        // 0.7.0 (log 0.6.9: Suwayomi FormatException ×14): invalid/unsupported
        // repository index is the repo's problem, not an app crash – warn once
        // per repo/session without a stack trace and remember repeated errors.
        YomiDeadRepos.markLoggedOnce(url);
        AppLogger.logOnce(
          'repo-fmt:$url',
          '[Kho tiện ích] Chỉ mục kho $url không hợp lệ (${e.message}) – kiểm tra lại địa chỉ kho hoặc xoá nếu kho đã ngừng.',
          logLevel: LogLevel.warning,
        );
        await YomiDeadRepos.markInvalid(url);
        if (YomiDeadRepos.strikes(url) >= YomiDeadRepos.skipAfter) {
          YomiDeadRepos.suggestRemovalOnce(url, invalid: true);
        }
      } else {
        YomiDeadRepos.markLoggedOnce(url);
        AppLogger.logOnce(
          'repo-fail:$url',
          '[Kho tiện ích] Không đọc được kho $url: ${YomiExtErrors.short(e)}',
          logLevel: LogLevel.warning,
        );
      }
      throw YomiLoggedError(e);
    }
  }
  // YomiHub 0.2.2: some repos (kegareta-sauces) publish URLs with an
  // unexpanded branch placeholder ("…/bbranchNamee/…") – icons failed to load.
  for (final s in sourceList) {
    s.iconUrl = yomiFixRepoUrl(s.iconUrl);
    s.sourceCodeUrl = yomiFixRepoUrl(s.sourceCodeUrl);
  }

  // YomiHub 0.1.9: entries without an id / version (some Aidoku, LNReader and
  // hand-made repos) used to hit `source.id!` / `version!` and abort the whole
  // repo with "Null check operator used on a null value" (44x in logs.txt).
  sourceList = sourceList
      .where((s) => s.id != null && (s.name ?? '').isNotEmpty)
      .toList();
  if (id != null) {
    var matchingSource = sourceList.firstWhere(
      (source) => source.id == id,
      orElse: () => Source(),
    );
    if (matchingSource.id == null) {
      // 0.2.0: installed under an older id (see stableSourceId)
      final inst = sourceRepository.getById(id);
      if (inst != null) {
        matchingSource = sourceList.firstWhere(
          (s) =>
              s.sourceCodeLanguage == inst.sourceCodeLanguage &&
              s.lang == inst.lang &&
              (s.name ?? '').toLowerCase() == (inst.name ?? '').toLowerCase(),
          orElse: () => Source(),
        );
        if (matchingSource.id != null) matchingSource.id = id;
      }
    }
    if (matchingSource.id != null &&
        (matchingSource.sourceCodeUrl ?? '').isNotEmpty) {
      if (IReaderBridge.isIReaderSource(matchingSource)) {
        // APK of the IReader bridge, not a script to download
        final row = sourceRepository.getById(matchingSource.id!) ?? matchingSource;
        row
          ..additionalParams = matchingSource.additionalParams
          ..versionLast = matchingSource.versionLast;
        await IReaderBridge.installSource(row);
      } else {
        final repoKey = repo?.jsonUrl ?? repo?.name;
        if (!VBookBridge.isKnownEncrypted(matchingSource, repo: repoKey)) {
          try {
            await _updateSource(matchingSource, androidProxyServer, repo, itemType);
          } catch (e, st) {
            _logUpdateFailure(matchingSource, repo, e, st);
            // 0.2.2: already in the app log – callers must not log it again
            // as "repo fetch failed" with the whole stack a second time
            throw YomiLoggedError(e);
          }
        }
      }
    }
  } else {
    // YomiHub 0.2.0: Aidoku / LNReader ids were String.hashCode values that
    // can change between app versions – find an installed copy by
    // name + language and keep its id, so it is updated instead of being
    // shown as a second, never-updating source.
    final byName = <String, Source>{};
    // 0.5.1: filtered async query instead of getInstalled() on the UI thread
    for (final s in await sourceRepository.installedAidokuLnreaderAsync(itemType)) {
      if (s.itemType == itemType &&
          (s.sourceCodeLanguage == SourceCodeLanguage.aidoku ||
              s.sourceCodeLanguage == SourceCodeLanguage.lnreader)) {
        byName['${s.sourceCodeLanguage.index}|${s.lang}|${(s.name ?? '').toLowerCase()}'] = s;
      }
    }
    final pendingNew = <Source>[];
    final latestOnly = <int, String?>{};
    // 0.7.4 (Note 9: 652 ms stalls in the first 45 s): versions are compared
    // on a light index; a full row is read only when it has to change.
    final known = await sourceRepository.versionIndexAsync();
    final slice = Stopwatch()..start();
    for (var source in sourceList) {
      try {
        if (slice.elapsedMilliseconds > 8) {
          await Future<void>.delayed(Duration.zero); // let a frame through
          slice.reset();
        }
        final row = known[source.id!];
        // 0.7.4: an extension that is not installed kept the name, version and
        // address from the day the repository was added: RoPhim stayed "ended"
        // in the list after its repository had fixed it. Only a newer version
        // counts, so two repositories with the same id do not take turns.
        if (row != null &&
            !row.isAdded &&
            compareVersions(row.version ?? '0', source.version ?? '0') < 0) {
          final old = await sourceRepository.findByIdAsync(source.id!);
          if (old != null &&
              !(old.isAdded ?? false) &&
              !(old.isLocal ?? false)) {
            await _addNewSource(source, repo, itemType, pendingNew, old);
          }
          continue;
        }
        if (row != null &&
            !row.badIcon &&
            !(row.isAdded &&
                compareVersions(row.version ?? '0', source.version ?? '0') <
                    0)) {
          continue;
        }
        // 0.7.4: nothing to install, only the newest version to note down.
        // Written in one go below, and not at all when it is already known:
        // each write made every screen that shows sources read them again.
        if (row != null &&
            !row.badIcon &&
            (!autoUpdateExtensions ||
                (source.sourceCodeUrl ?? '').isEmpty ||
                IReaderBridge.isIReaderSource(source) ||
                VBookBridge.isKnownEncrypted(
                  source,
                  repo: repo?.jsonUrl ?? repo?.name,
                ))) {
          if (row.versionLast != source.version) {
            latestOnly[source.id!] = source.version;
          }
          continue;
        }
        var existingSource = await sourceRepository.findByIdAsync(source.id!);
        if (existingSource == null &&
            (source.sourceCodeLanguage == SourceCodeLanguage.aidoku ||
                source.sourceCodeLanguage == SourceCodeLanguage.lnreader)) {
          final old = byName['${source.sourceCodeLanguage.index}|${source.lang}|${(source.name ?? '').toLowerCase()}'];
          if (old != null && old.id != null) {
            source.id = old.id;
            existingSource = old;
          }
        }
        if (existingSource == null) {
          await _addNewSource(source, repo, itemType, pendingNew);
          continue;
        }
        if ((existingSource.iconUrl ?? '').contains('ranchName')) {
          await sourceRepository.save(existingSource..iconUrl = source.iconUrl);
        }
        final shouldUpdate =
            (existingSource.isAdded ?? false) &&
            compareVersions(
                  existingSource.version ?? '0',
                  source.version ?? '0',
                ) <
                0;
        if (!shouldUpdate) continue;
        // 0.6.8/0.7.2: an author-encrypted vBook plugin already known for this
        // (repo, name, version) or URL + version is not re-fetched or re-warned.
        final repoKey = repo?.jsonUrl ?? repo?.name;
        if (VBookBridge.isKnownEncrypted(source, repo: repoKey)) {
          await sourceRepository.save(existingSource..versionLast = source.version);
          continue;
        }
        if (autoUpdateExtensions &&
            (source.sourceCodeUrl ?? '').isNotEmpty &&
            !IReaderBridge.isIReaderSource(source) &&
            !YomiExtFailureCache.shouldSkip(source, repo: repoKey)) {
          try {
            await _updateSource(source, androidProxyServer, repo, itemType);
            unawaited(YomiExtFailureCache.clear(source, repo: repoKey));
          } catch (e, st) {
            // YomiHub 0.2.1: a failed automatic update is an error in the
            // app log (it used to be a one-line "skipped" warning at most)
            _logUpdateFailure(source, repo, e, st, from: existingSource.version);
            final isEncrypted = e is VBookEncryptedException ||
                (e is YomiLoggedError && e.inner is VBookEncryptedException);
            if (!isEncrypted) {
              final isNet = e is TimeoutException || YomiExtErrors.isNetworkError(e);
              await YomiExtFailureCache.recordFailure(
                source,
                repo: repoKey,
                isNetwork: isNet,
              );
            }
            if (existingSource.versionLast != source.version) {
              await sourceRepository.save(
                existingSource..versionLast = source.version,
              );
            }
          }
        } else {
          if (existingSource.versionLast != source.version) {
            await sourceRepository.save(
              existingSource..versionLast = source.version,
            );
          }
        }
      } catch (e) {
        // one broken entry must not hide the rest of the repo
        AppLogger.logOnce(
          'src:${source.id}',
          'fetchSourcesList: skipped "${source.name}" (${repo.name}): $e',
        );
      }
    }
    await _flushNew(pendingNew);
    await sourceRepository.setLatestVersions(latestOnly);
  }

  await checkIfSourceIsObsolete(sourceList, repo, itemType);
}

/// YomiHub 0.2.1: every failed extension update is written to the app log
/// (Settings › About › App log) with the extension, repo, versions and cause.
void _logUpdateFailure(
  Source source,
  Repo? repo,
  Object e,
  StackTrace st, {
  String? from,
}) {
  // 0.5.0/0.7.2: an author-encrypted vBook plugin is not an app error –
  // remember by (repo, name, version) persistently and warn only once.
  if (e is VBookEncryptedException ||
      (e is YomiLoggedError && e.inner is VBookEncryptedException)) {
    final repoKey = repo?.jsonUrl ?? repo?.name;
    final alreadyKnown = VBookBridge.isKnownEncrypted(source, repo: repoKey);
    VBookBridge.markEncrypted(source);
    if ((repoKey ?? '').isNotEmpty) {
      VBookBridge.markEncrypted(source, repo: repoKey);
    }
    if (!alreadyKnown) {
      AppLogger.log(
        '[Cập nhật tiện ích] $e • kho: ${repo?.name ?? repo?.jsonUrl ?? '?'}',
        logLevel: LogLevel.warning,
      );
    }
    return;
  }
  final installed = from ?? (source.id == null ? null : sourceRepository.getById(source.id!)?.version);
  final msg = e.toString().replaceAll(RegExp(r'\s*statusCode:\s*\d+\s*$'), '').trim();
  // 0.5.7 (S1): the reason is on the first line too (logs 7: "DocTruyen3Q
  // 1.6.42 → 1.6.43" was an ERROR line without a cause; the cause - a 25 s
  // download timeout - was only on line 3). A timeout / dropped connection is
  // a network problem, not an app error.
  final isNet = e is TimeoutException || YomiExtErrors.isNetworkError(e);
  final shortMsg = msg.split('\n').first;
  final line =
      '[Cập nhật tiện ích] "${source.name}" (${source.lang}, ${source.sourceCodeLanguage.name}) '
      '${installed != null && installed == source.version ? 'cài lại ${source.version}' : '${installed ?? '?'} → ${source.version ?? '?'}'}'
      ' • kho: ${repo?.name ?? repo?.jsonUrl ?? '?'} • lỗi: ${shortMsg.length > 160 ? '${shortMsg.substring(0, 160)}…' : shortMsg}\n'
      'URL: ${source.sourceCodeUrl ?? ''}\n'
      'Lỗi: $msg${isNet ? '' : '\n$st'}';
  if (isNet) {
    final srcKey = YomiExtErrors.sourceLogKey(
      source.id,
      source.name,
      source.lang,
      source.sourceCodeLanguage.name,
    );
    AppLogger.logOnce(
      'ext-upd-net:$srcKey',
      line,
      logLevel: LogLevel.warning,
    );
  } else {
    AppLogger.log(line, logLevel: LogLevel.error);
  }
}

Future<void> _updateSource(
  Source source,
  String androidProxyServer,
  Repo? repo,
  ItemType itemType,
) async {
  final http = MClient.init(reqcopyWith: {'useDartHttpClient': true});
  final String sourceCode;
  if (VBookBridge.isVBookSource(source)) {
    // YomiHub 0.4.9: plugin.zip of a vBook repository → generated script
    sourceCode = await VBookBridge.buildSourceCode(source, http);
  } else {
    sourceCode = await _downloadCode(source, http);
  }


  Map<String, String> headers = {};
  bool? supportLatest;
  FilterList? filterList;
  List<SourcePreference>? preferenceList;
  source.sourceCode = sourceCode;
  if (source.sourceCodeLanguage == SourceCodeLanguage.mihon) {
    androidProxyServer = (await YomiMes.ensure()) ?? androidProxyServer;
    headers = await fetchHeadersDalvik(http, source, androidProxyServer);
    supportLatest = await fetchSupportLatestDalvik(
      http,
      source,
      androidProxyServer,
    );
    filterList = await fetchFilterListDalvik(http, source, androidProxyServer);
    preferenceList = await fetchPreferencesDalvik(
      http,
      source,
      androidProxyServer,
    );
  } else if (source.sourceCodeLanguage == SourceCodeLanguage.aidoku) {
    final service = AidokuExtensionService(source);
    try {
      headers = service.getHeaders();
      supportLatest = service.supportsLatest;
      filterList = await service.fetchFilterList();
    } finally {
      service.dispose();
    }
  } else {
    // 0.7.6 (Bato.to 0.0.12 getHeaders TypeError): mirror fetchHeadersDalvik so
    // a broken getHeaders() never blocks installing or updating the extension.
    try {
      headers = await getIsolateService.get<Map<String, String>>(
        source: source,
        serviceType: 'getHeaders',
      );
    } catch (e) {
      headers = {};
      AppLogger.logOnce(
        'ext-headers:${source.id ?? source.name}:${source.version ?? ''}',
        '[Cập nhật tiện ích] "${source.name}" (${source.version ?? '?'}): getHeaders lỗi (${YomiExtErrors.short(e)}) – tiếp tục cài với header mặc định.',
        logLevel: LogLevel.warning,
      );
    }
  }

  final existing =
      source.id != null ? sourceRepository.getById(source.id!) : null;
  final updatedSource = Source()
    ..headers = jsonEncode(headers)
    ..supportLatest = supportLatest
    ..filterList = filterList != null ? jsonEncode(filterList.toJson()) : null
    ..preferenceList = preferenceList != null
        ? jsonEncode(preferenceList.map((e) => e.toJson()).toList())
        : null
    ..isAdded = true
    ..isPinned = existing?.isPinned ?? false
    ..lastUsed = existing?.lastUsed ?? false
    ..sourceCode = sourceCode
    ..sourceCodeUrl = source.sourceCodeUrl
    ..id = source.id
    ..apiUrl = source.apiUrl
    // YomiHub 0.1.7: keep a user's "Đổi URL" across updates
    ..baseUrl = YomiUrlOverride.baseUrlFor(source.id, source.baseUrl)
    ..dateFormat = source.dateFormat
    ..dateFormatLocale = source.dateFormatLocale
    ..hasCloudflare = source.hasCloudflare
    ..iconUrl = source.iconUrl
    ..typeSource = source.typeSource
    ..lang = source.lang
    ..isNsfw = source.isNsfw
    ..name = source.name
    ..version = source.version
    ..versionLast = source.version
    ..itemType = itemType
    ..isFullData = source.isFullData ?? false
    ..appMinVerReq = source.appMinVerReq
    ..sourceCodeLanguage = source.sourceCodeLanguage
    ..additionalParams = source.additionalParams ?? ""
    ..isObsolete = false
    ..notes = source.notes
    ..repo = repo
    ..updatedAt = DateTime.now().millisecondsSinceEpoch;

  await sourceRepository.save(updatedSource);
}


/// Scales extension code download timeout by package type (APK/AIX binaries are
/// larger than JS/Dart scripts and often live on hosts without CDN mirrors).
Duration extensionDownloadTimeoutFor(SourceCodeLanguage lang) {
  switch (lang) {
    case SourceCodeLanguage.mihon:
    case SourceCodeLanguage.aidoku:
      return const Duration(seconds: 60);
    case SourceCodeLanguage.dart:
    case SourceCodeLanguage.javascript:
    case SourceCodeLanguage.lnreader:
      return const Duration(seconds: 35);
  }
}

Future<String> _downloadCode(Source source, dynamic http) async {
  final req = await GhMirror.getValid(
    http,
    Uri.parse(source.sourceCodeUrl!),
    isValid: (r) => yomiLooksLikeExtensionCode(source.sourceCodeLanguage, r.bodyBytes, () => r.body),
    timeout: extensionDownloadTimeoutFor(source.sourceCodeLanguage),
  );
  // YomiHub 0.2.1: never install a 404 page / empty body as the extension
  // (it replaced a working extension with a broken one)
  if (req.statusCode != 200 || req.bodyBytes.isEmpty) {
    throw Exception('Tải mã tiện ích thất bại: HTTP ${req.statusCode} (${req.bodyBytes.length} byte)');
  }
  final isBinary = source.sourceCodeLanguage == SourceCodeLanguage.mihon ||
      source.sourceCodeLanguage == SourceCodeLanguage.aidoku;
  if (isBinary && !(req.bodyBytes.length > 4 && req.bodyBytes[0] == 0x50 && req.bodyBytes[1] == 0x4b)) {
    throw Exception('Tệp tải về không phải gói APK/AIX hợp lệ (${req.bodyBytes.length} byte)');
  }
  if (!isBinary && req.body.trimLeft().toLowerCase().startsWith('<!doctype html')) {
    throw Exception('Máy chủ trả về trang HTML thay vì mã tiện ích');
  }
  // 0.2.2: the body must really be extension code (see GhMirror.getValid)
  if (!yomiLooksLikeExtensionCode(source.sourceCodeLanguage, req.bodyBytes, () => req.body)) {
    throw Exception(
      'Nội dung tải về không phải mã tiện ích (có thể bị nhà mạng/DNS chặn hoặc chuyển hướng): '
      '"${GhMirror.preview(req)}" – bản đã cài được giữ nguyên',
    );
  }
  return
      (source.sourceCodeLanguage == SourceCodeLanguage.mihon ||
          source.sourceCodeLanguage == SourceCodeLanguage.aidoku)
      ? base64.encode(req.bodyBytes)
      : repoText(req);
}

/// 0.7.4: the text of a repository file. A mirror that names no charset made
/// `Response.body` read it as Latin-1 ("Relay dự phòng" came out garbled).
String repoText(Response r) =>
    utf8.decode(r.bodyBytes, allowMalformed: true);

/// YomiHub 0.2.1: new rows of a repository refresh are written in batches
/// (keiyoushi / Kotatsu add 1 000+ rows; one write transaction per row on
/// the UI isolate made the app stutter for several seconds).
Future<void> _flushNew(List<Source> pending) async {
  for (var i = 0; i < pending.length; i += 150) {
    final end = i + 150 < pending.length ? i + 150 : pending.length;
    await sourceRepository.putAll(pending.sublist(i, end));
    await Future<void>.delayed(Duration.zero); // let a frame through
  }
  pending.clear();
}

/// [old] is the listed, not installed row this one replaces.
Future<void> _addNewSource(
  Source source,
  Repo? repo,
  ItemType itemType, [
  List<Source>? pending,
  Source? old,
]) async {
  final newSource = Source()
    ..sourceCodeUrl = source.sourceCodeUrl
    ..id = source.id
    ..sourceCode = source.sourceCode
    ..apiUrl = source.apiUrl
    // YomiHub 0.1.7: keep a user's "Đổi URL" across updates
    ..baseUrl = YomiUrlOverride.baseUrlFor(source.id, source.baseUrl)
    ..dateFormat = source.dateFormat
    ..dateFormatLocale = source.dateFormatLocale
    ..hasCloudflare = source.hasCloudflare
    ..iconUrl = source.iconUrl
    ..typeSource = source.typeSource
    ..lang = source.lang
    ..isNsfw = source.isNsfw
    ..name = source.name
    ..version = source.version
    ..versionLast = source.version
    ..itemType = itemType
    ..sourceCodeLanguage = source.sourceCodeLanguage
    ..isFullData = source.isFullData ?? false
    ..appMinVerReq = source.appMinVerReq
    ..isObsolete = false
    ..notes = source.notes
    ..additionalParams = source.additionalParams
    ..repo = repo
    ..updatedAt = DateTime.now().millisecondsSinceEpoch;
  if (old != null) {
    newSource
      ..isActive = old.isActive
      ..isPinned = old.isPinned
      ..lastUsed = old.lastUsed;
  }
  if (pending != null) {
    pending.add(newSource);
    if (pending.length >= 150) await _flushNew(pending);
    return;
  }
  await sourceRepository.save(newSource);
}

Future<void> checkIfSourceIsObsolete(
  List<Source> sourceList,
  Repo repo,
  ItemType itemType,
) async {
  if (sourceList.isEmpty) return;

  final sourceIds = sourceList.map((e) => e.id).nonNulls.toSet();
  if (sourceIds.isEmpty) return;

  // 0.7.4: only the rows of this repository. Every refresh used to load all
  // sources of the type with their code, once per repository, and also cleared
  // the "obsolete" mark another repository had just set.
  final rows = await sourceRepository.repoRowsLiteAsync(itemType, repo.jsonUrl);
  final toFlip = <int, bool>{};
  final toDelete = <int>[];
  for (final row in rows) {
    final isNowObsolete = !sourceIds.contains(row.id);
    if (!row.isAdded && isNowObsolete) {
      // Not installed and gone from the repo: nothing to install, so
      // remove the dead row instead of leaving it in the browse list.
      toDelete.add(row.id);
    } else if (row.isObsolete != isNowObsolete) {
      toFlip[row.id] = isNowObsolete;
    }
  }
  if (toFlip.isNotEmpty) {
    final sources = await sourceRepository.getAllByIdsAsync(
      toFlip.keys.toList(),
    );
    for (final source in sources) {
      source
        ..isObsolete = toFlip[source.id]
        ..updatedAt = DateTime.now().millisecondsSinceEpoch;
    }
    await sourceRepository.putAll(sources);
  }
  if (toDelete.isNotEmpty) {
    await sourceRepository.deleteAll(toDelete);
  }
}

int compareVersions(String version1, String version2) {
  final clean1 = version1
      .trim()
      .replaceFirst(RegExp(r'^[vV]'), '')
      .split(RegExp(r'[-+]'))
      .first;
  final clean2 = version2
      .trim()
      .replaceFirst(RegExp(r'^[vV]'), '')
      .split(RegExp(r'[-+]'))
      .first;

  final v1Parts = clean1.split('.');
  final v2Parts = clean2.split('.');
  final maxLength = v1Parts.length > v2Parts.length
      ? v1Parts.length
      : v2Parts.length;

  for (var i = 0; i < maxLength; i++) {
    final v1Value = i < v1Parts.length ? (int.tryParse(v1Parts[i]) ?? 0) : 0;
    final v2Value = i < v2Parts.length ? (int.tryParse(v2Parts[i]) ?? 0) : 0;

    final comparison = v1Value.compareTo(v2Value);
    if (comparison != 0) return comparison;
  }

  return 0;
}

Future<Map<String, String>> fetchHeadersDalvik(
  InterceptedClient client,
  Source source,
  String androidProxyServer,
) async {
  try {
    final name = source.itemType == ItemType.anime ? "Anime" : "Manga";
    final res = await YomiMes.dalvik(
      androidProxyServer,
      jsonEncode({
        "method": "headers$name",
        "data": source.sourceCode,
        "lang": source.lang,
        "sourceId": source.id?.toString(),
      }),
    );
    final data = jsonDecode(res.body) as List;
    final Map<String, String> headers = {};
    for (var i = 0; i + 1 < data.length; i += 2) {
      headers[data[i]] = data[i + 1];
    }
    return headers;
  } catch (_) {
    return {};
  }
}

Future<bool> fetchSupportLatestDalvik(
  InterceptedClient client,
  Source source,
  String androidProxyServer,
) async {
  try {
    final name = source.itemType == ItemType.anime ? "Anime" : "Manga";
    final res = await YomiMes.dalvik(
      androidProxyServer,
      jsonEncode({
        "method": "supportLatest$name",
        "data": source.sourceCode,
        "lang": source.lang,
        "sourceId": source.id?.toString(),
      }),
    );
    return res.body.trim() == "true";
  } catch (_) {
    return false;
  }
}

/// 0.5.7 (S1): why the last [fetchFilterListDalvik] returned null (exception
/// text), so the filter loader can tell "no filters" from "failed to load".
String? yomiLastFilterFetchError;

Future<FilterList?> fetchFilterListDalvik(
  InterceptedClient client,
  Source source,
  String androidProxyServer,
) async {
  try {
    final name = source.itemType == ItemType.anime ? "Anime" : "Manga";
    final res = await YomiMes.dalvik(
      androidProxyServer,
      jsonEncode({
        "method": "filters$name",
        "data": source.sourceCode,
        "lang": source.lang,
        "sourceId": source.id?.toString(),
      }),
    );
    final data = jsonDecode(res.body) as List;

    yomiLastFilterFetchError = null;
    return FilterList(filtersFromJson(data));
  } catch (e) {
    yomiLastFilterFetchError = YomiExtErrors.short(e);
    return null;
  }
}

// 0.6.0 (port of Mangayomi v0.9.96 "skip malformed filter options instead of
// dropping the list", PR #1150; Feature Check 7 – filters of extensions):
// one malformed option/filter used to throw and the whole filter list of the
// extension was lost ("Không tải được bộ lọc"). Options are now built
// defensively and a broken entry is skipped on its own.
String? _optText(dynamic v) {
  if (v == null) return null;
  if (v is String) return v;
  if (v is num || v is bool) return '$v';
  return null;
}

SelectFilterOption? _selectOption(dynamic e) {
  if (e is Map) {
    final v = _optText(e['value']) ?? _optText(e['name']);
    if (v == null) return null;
    return SelectFilterOption(_optText(e['name']) ?? v, v, null);
  }
  final v = _optText(e);
  return v == null ? null : SelectFilterOption(v, v, null);
}

List<SelectFilterOption> _selectOptions(dynamic list) => list is List
    ? list.map(_selectOption).whereType<SelectFilterOption>().toList()
    : <SelectFilterOption>[];

List<SelectFilterOption> _valsOptions(dynamic list) {
  if (list is! List) return <SelectFilterOption>[];
  final out = <SelectFilterOption>[];
  for (final e in list) {
    if (e is! Map) continue;
    final first = _optText(e['first']);
    if (first == null) continue;
    out.add(SelectFilterOption(first, _optText(e['second']) ?? first, null));
  }
  return out;
}

dynamic _filterFromJson(dynamic e, {bool inGroup = false}) {
  if (e is! Map) return null;
  final name = e['name'];
  final state = e['state'];
  if (name is String && state is Map && e['values'] is List) {
    final idx = state['index'];
    return SortFilter(
      "${name}Filter",
      name,
      SortState(idx is int ? idx : 0, state['ascending'] == true, null),
      _selectOptions(e['values']),
      null,
    );
  } else if (name is String && state is int && (e['values'] is List || e['vals'] is List)) {
    final opts = e['vals'] is List ? _valsOptions(e['vals']) : _selectOptions(e['values']);
    return SelectFilter(
      "${name}Filter",
      name,
      opts.isEmpty ? 0 : state.clamp(0, opts.length - 1),
      opts,
      "SelectFilter",
    );
  } else if (name is String && state is bool) {
    return CheckBoxFilter(null, name, _optText(e['id']) ?? name, null, state: state);
  } else if ((e['included'] is bool && e['ignored'] is bool && e['excluded'] is bool) ||
      (e['isIncluded'] is bool && e['isExcluded'] is bool)) {
    if (name is! String) return null;
    return TriStateFilter(null, name, _optText(e['id']) ?? name, null, state: state is int ? state : 0);
  } else if (name is String && state is List) {
    return GroupFilter("${name}Filter", name, filtersFromJson(state, inGroup: true), "GroupFilter");
  } else if (name is String && state is String) {
    return TextFilter("${name}Filter", name, null, state: state);
  } else if (name is String &&
      state is int &&
      state >= 0 &&
      state <= 2 &&
      (inGroup || e['type'] == 'TriStateFilter' || e['type_name'] == 'TriState')) {
    // 0.6.3 (chủ dự án 20/11 11:28, DamCoNuong – Keiyoushi KeiSource): mục
    // Thể loại kiểu TriState đến chỉ còn {name, state: 0..2} (không có khóa
    // included/ignored/excluded) và bị đọc thành Header → hiện ⓘ, không chọn
    // được. Mihon không đặt Header trong Group, nên mục số nguyên trong Group
    // (hoặc có type TriStateFilter) là ô 3 trạng thái.
    return TriStateFilter(null, name, _optText(e['id']) ?? name, null, state: state);
  } else if (name is String && state is int) {
    return HeaderFilter(name, "${name}Filter");
  }
  return null;
}

List<dynamic> filtersFromJson(List<dynamic> json, {bool inGroup = false}) {
  final out = <dynamic>[];
  for (final e in json) {
    try {
      final f = _filterFromJson(e, inGroup: inGroup);
      if (f != null) out.add(f);
    } catch (_) {
      // a single malformed filter must not drop the extension's whole list
    }
  }
  return out;
}

Future<List<SourcePreference>?> fetchPreferencesDalvik(
  InterceptedClient client,
  Source source,
  String androidProxyServer,
) async {
  try {
    final name = source.itemType == ItemType.anime ? "Anime" : "Manga";
    final res = await YomiMes.dalvik(
      androidProxyServer,
      jsonEncode({
        "method": "preferences$name",
        "data": source.sourceCode,
        "lang": source.lang,
        "sourceId": source.id?.toString(),
      }),
    );
    final data = jsonDecode(res.body) as List;
    return data
        .map(
          (e) => SourcePreference.fromJson(e)
            ..id = null
            ..sourceId = source.id,
        )
        .toList();
  } catch (_) {
    return null;
  }
}

String _convertLang(dynamic e) {
  return ExtensionStoreService.convertLnreaderLang(e);
}


/// YomiHub keeps its own version number (0.1.x) but runs the Mangayomi 0.9.7
/// extension engine. Repositories state "min app version" against
/// Mangayomi, so comparing with YomiHub's own number hid almost every
/// extension of Mangayomi-format repositories.
const String kYomiEngineVersion = '0.9.7';
String yomiEngineVersion(String appVersion) =>
    compareVersions(appVersion, kYomiEngineVersion) > 0 ? appVersion : kYomiEngineVersion;


/// YomiHub 0.2.2: sanity check of a downloaded extension before it replaces
/// the installed one.
bool yomiLooksLikeExtensionCode(
  SourceCodeLanguage lang,
  List<int> bytes,
  String Function() body,
) {
  if (bytes.length < 16) return false;
  switch (lang) {
    case SourceCodeLanguage.mihon:
    case SourceCodeLanguage.aidoku:
      return bytes[0] == 0x50 && bytes[1] == 0x4b;
    case SourceCodeLanguage.javascript:
      final b = body();
      return b.contains('DefaultExtension') || b.contains('mangayomiSources');
    case SourceCodeLanguage.dart:
      final b = body();
      return b.contains('class ') || b.contains('getSource');
    case SourceCodeLanguage.lnreader:
      final b = body();
      return !b.trimLeft().startsWith('<');
  }
}


/// YomiHub 0.2.2: an error that has already been written to the app log.
class YomiLoggedError implements Exception {
  final Object inner;
  YomiLoggedError(this.inner);
  @override
  String toString() => inner.toString();
}


String? yomiFixRepoUrl(String? u) {
  if (u == null || !u.contains('ranchName')) return u;
  return u
      .replaceAll('/bbranchNamee/', '/main/')
      .replaceAll('/{branchName}/', '/main/')
      .replaceAll('/\${branchName}/', '/main/')
      .replaceAll('/branchName/', '/main/');
}

/// 0.6.3 (chủ dự án 20/11 12:24): danh sách bộ lọc của tiện ích APK được lưu
/// trong Source (Isar) lúc cài/cập nhật. Bản lưu bởi YomiHub ≤ 0.6.3 cũ đã đọc
/// mục TriState trong Group thành HeaderFilter (ⓘ) – sửa ngay khi đọc, không
/// cần tải lại bộ lọc (tải lại có thể thất bại khi trang bị chặn).
List<dynamic> yomiHealGroupHeaders(List<dynamic> filters) {
  for (final f in filters) {
    if (f is GroupFilter) {
      f.state = f.state
          .map((e) => e is HeaderFilter ? TriStateFilter(null, e.name, e.name, null, state: 0) : e)
          .toList();
      yomiHealGroupHeaders(f.state);
    }
  }
  return filters;
}

/// 0.6.4: `…/index.min.json` ↔ `…/index.json` (null for other names). Public
/// for tests.
String? yomiSiblingIndexUrl(String url) =>
    ExtensionStoreService.siblingIndexUrl(url);

/// 0.6.4: HTTP codes meaning the repository index is gone for good.
bool yomiRepoGone(int code) => code == 404 || code == 410 || code == 451;
