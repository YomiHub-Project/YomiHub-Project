import 'package:flutter/material.dart';
import 'package:flutter_qjs/quickjs/ffi.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mangayomi/modules/more/settings/browse/providers/browse_state_provider.dart';
import 'package:mangayomi/modules/widgets/custom_sliver_grouped_list_view.dart';
import 'package:mangayomi/models/manga.dart';
import 'package:mangayomi/models/settings.dart';
import 'package:mangayomi/models/source.dart';
import 'package:mangayomi/modules/browse/extension/providers/extensions_provider.dart';
import 'package:mangayomi/services/fetch_item_sources.dart';
import 'package:mangayomi/modules/widgets/progress_center.dart';
import 'package:mangayomi/providers/l10n_providers.dart';
import 'package:mangayomi/services/fetch_sources_list.dart';
import 'package:mangayomi/utils/language.dart';
import 'package:mangayomi/modules/browse/extension/widgets/extension_list_tile_widget.dart';
import 'package:mangayomi/modules/widgets/extension_server_warning_banner.dart';
import 'package:mangayomi/eval/model/m_bridge.dart' show botToast;
import 'package:mangayomi/utils/platform_utils.dart';
import 'package:mangayomi/yomihub/extensions/extension_update_all.dart';
import 'package:mangayomi/yomihub/vbook/vbook_bridge.dart';

class ExtensionScreen extends ConsumerStatefulWidget {
  final ItemType itemType;
  final String query;
  const ExtensionScreen({
    required this.query,
    required this.itemType,
    super.key,
  });

  @override
  ConsumerState<ExtensionScreen> createState() => _ExtensionScreenState();
}

class _ExtensionScreenState extends ConsumerState<ExtensionScreen> {
  final ScrollController controller = ScrollController();
  Future<void> _refreshSources() {
    return ref.refresh(
      fetchItemSourcesListProvider(
        id: null,
        reFresh: true,
        itemType: widget.itemType,
      ).future,
    );
  }

  @override
  void dispose() {
    controller.dispose();
    super.dispose();
  }

  /// 0.7.5: đọc hết provider TRƯỚC khi chạy. Trước đây mỗi tiện ích lại gọi
  /// `ref.read`, nên rời màn Tiện ích giữa chừng làm mọi tiện ích còn lại hỏng
  /// ("Using ref when a widget is ... unmounted", log 25/12).
  Future<void> Function(Source) _prepareUpdater(List<Source> targets) {
    final reposByType = {
      for (final type in {for (final s in targets) s.itemType})
        type: List<Repo>.of(ref.read(extensionsRepoStateProvider(type))),
    };
    final proxyServer = ref.read(androidProxyServerStateProvider);
    final autoUpdate = ref.read(autoUpdateExtensionsStateProvider);
    return (source) => _updateSource(
      source,
      repos: reposByType[source.itemType] ?? const <Repo>[],
      proxyServer: proxyServer,
      autoUpdate: autoUpdate,
    );
  }

  static Future<void> _updateSource(
    Source source, {
    required List<Repo> repos,
    required String proxyServer,
    required bool autoUpdate,
  }) {
    // 0.7.4 (Issue #3 mục 8): fetchItemSourcesListProvider gọi
    // refreshExtensionRepos vốn nuốt mọi lỗi (kể cả TimeoutException), khiến
    // vòng tự thử lại trong YomiExtensionUpdateAll không bao giờ chạy.
    return YomiExtensionUpdateAll.runSingleSourceUpdate(
      targetRepo: source.repo,
      repos: repos,
      fetchOne: (repo) => fetchSourcesList(
        id: source.id,
        refresh: true,
        androidProxyServer: proxyServer,
        autoUpdateExtensions: autoUpdate,
        itemType: source.itemType,
        repo: repo,
      ),
      refreshAll: (list, fn) async {
        final r = await refreshExtensionReposDetailed(list, fn);
        return (ok: r.ok, failures: r.failures);
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    ref.read(
      fetchItemSourcesListProvider(
        id: null,
        reFresh: false,
        itemType: widget.itemType,
      ),
    );

    final streamExtensions = ref.watch(
      getExtensionsStreamProvider(widget.itemType),
    );
    final repositories = ref.watch(
      extensionsRepoStateProvider(widget.itemType),
    );
    final showNSFW = ref.watch(showNSFWStateProvider);

    final l10n = l10nLocalizations(context)!;

    return RefreshIndicator(
      onRefresh: _refreshSources,
      child: Padding(
        // Match the sources tab's inset so the two Browse tabs line up on TV.
        padding: EdgeInsets.only(
          top: 10,
          left: isTv ? 8 : 0,
          right: isTv ? 8 : 0,
        ),
        child: streamExtensions.when(
          data: (data) {
            final filteredData = widget.query.isEmpty
                ? data
                : data
                      .where(
                        (element) =>
                            element.name?.toLowerCase().contains(
                              widget.query.toLowerCase(),
                            ) ??
                            false,
                      )
                      .toList();

            final updateEntries = <Source>[];
            final installedEntries = <Source>[];
            final notInstalledEntries = <Source>[];
            var showWarning = false;

            for (var element in filteredData) {
              if (repositories
                      .firstWhereOrNull((e) => e == element.repo)
                      ?.hidden ??
                  false) {
                continue;
              }
              if (!showNSFW && (element.isNsfw ?? false)) {
                continue;
              }
              if (element.sourceCodeLanguage == SourceCodeLanguage.mihon) {
                showWarning = true;
              }
              final isInstalled = element.isAdded ?? false;
              final hasUpdate =
                  isInstalled &&
                  !(element.isObsolete ?? false) &&
                  compareVersions(
                    element.version ?? '',
                    element.versionLast ?? '',
                  ) <
                  0;

              if (hasUpdate) {
                updateEntries.add(element);
              } else if (isInstalled) {
                installedEntries.add(element);
              } else {
                notInstalledEntries.add(element);
              }
            }

            return Scrollbar(
              interactive: true,
              controller: controller,
              thickness: 12,
              radius: const Radius.circular(10),
              child: CustomScrollView(
                controller: controller,
                slivers: [
                  if (showWarning)
                    const SliverToBoxAdapter(
                      child: ExtensionServerWarningBanner(),
                    ),
                  if (updateEntries.isNotEmpty)
                    _buildUpdateSection(updateEntries, l10n),
                  if (installedEntries.isNotEmpty)
                    _buildInstalledSection(installedEntries, l10n),
                  if (notInstalledEntries.isNotEmpty)
                    _buildNotInstalledSection(notInstalledEntries),
                ],
              ),
            );
          },
          error: (error, _) => Center(
            child: ElevatedButton(
              onPressed: _refreshSources,
              child: Text(context.l10n.refresh),
            ),
          ),
          loading: () => const ProgressCenter(),
        ),
      ),
    );
  }

  Widget _buildUpdateSection(List<Source> updateEntries, dynamic l10n) {
    return CustomSliverGroupedListView<Source, String>(
      elements: updateEntries,
      groupBy: (_) => "",
      groupSeparatorBuilder: (_) => StatefulBuilder(
        builder: (context, setState) {
          return Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  l10n.update_pending,
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 13,
                  ),
                ),
                ValueListenableBuilder<bool>(
                  valueListenable: YomiExtensionUpdateAll.running,
                  builder: (context, isUpdating, _) => ElevatedButton(
                    onPressed: isUpdating
                        ? null
                        : () async {
                            final targets = updateEntries
                                .where((s) => !VBookBridge.isKnownEncrypted(s))
                                .toList();
                            if (targets.isEmpty) return;
                            final updateOne = _prepareUpdater(targets);
                            // Chạy tiếp ở nền kể cả khi người dùng rời màn này.
                            final result =
                                await YomiExtensionUpdateAll.runAllExclusive(
                                  targets,
                                  updateOne,
                                );
                            if (result == null) return;
                            botToast(
                              YomiExtensionUpdateAll.summaryMessage(result),
                              second: result.failed > 0 ? 5 : 3,
                            );
                          },
                    child: isUpdating
                        ? const SizedBox(
                            width: 16,
                            height: 16,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          )
                        : Text(l10n.update_all),
                  ),
                ),
              ],
            ),
          );
        },
      ),
      itemBuilder: (context, Source element) =>
          ExtensionListTileWidget(key: ValueKey(element.id), source: element),
      groupComparator: (group1, group2) => group1.compareTo(group2),
      itemComparator: (item1, item2) =>
          item1.name?.compareTo(item2.name ?? '') ?? 0,
      order: GroupedListOrder.ASC,
    );
  }

  Widget _buildInstalledSection(List<Source> installedEntries, dynamic l10n) {
    return CustomSliverGroupedListView<Source, String>(
      elements: installedEntries,
      groupBy: (_) => "",
      groupSeparatorBuilder: (_) => Padding(
        padding: const EdgeInsets.symmetric(horizontal: 12),
        child: Text(
          l10n.installed,
          style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13),
        ),
      ),
      itemBuilder: (context, Source element) =>
          ExtensionListTileWidget(key: ValueKey(element.id), source: element),
      groupComparator: (group1, group2) => group1.compareTo(group2),
      itemComparator: (item1, item2) =>
          item1.name?.compareTo(item2.name ?? '') ?? 0,
      order: GroupedListOrder.ASC,
    );
  }

  Widget _buildNotInstalledSection(List<Source> notInstalledEntries) {
    return CustomSliverGroupedListView<Source, String>(
      elements: notInstalledEntries,
      groupBy: (element) =>
          completeLanguageName(element.lang?.toLowerCase() ?? ''),
      groupSeparatorBuilder: (String groupByValue) => Padding(
        padding: const EdgeInsets.only(left: 12),
        child: Text(
          groupByValue,
          style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13),
        ),
      ),
      itemBuilder: (context, Source element) =>
          ExtensionListTileWidget(key: ValueKey(element.id), source: element),
      groupComparator: (group1, group2) => group1.compareTo(group2),
      itemComparator: (item1, item2) =>
          item1.name?.compareTo(item2.name ?? '') ?? 0,
      order: GroupedListOrder.ASC,
    );
  }
}
