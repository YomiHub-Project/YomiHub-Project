// YomiHub 0.7.2 – sheet "Mẫu Extension" (chủ dự án 14/12/2026):
// trang đầu của một tiện ích = thanh "Bộ lọc" · hàng ngang "Phổ Biến" + "Xem thêm →"
// · hàng ngang "Mới Nhất" + "Xem thêm →". "Xem thêm" mở danh sách đầy đủ như cũ
// (MangaHomeScreen). Tiện ích không hỗ trợ Mới Nhất: chỉ hàng Phổ Biến.
// Tắt trong Cài đặt › Giao diện › "Bố cục Thư viện & Tiện ích theo mẫu mới".
import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:mangayomi/eval/model/m_manga.dart';
import 'package:mangayomi/eval/model/m_pages.dart';
import 'package:mangayomi/models/manga.dart';
import 'package:mangayomi/models/source.dart';
import 'package:mangayomi/modules/library/providers/library_state_provider.dart';
import 'package:mangayomi/modules/widgets/manga_image_card_widget.dart';
import 'package:mangayomi/repositories/manga_repository.dart';
import 'package:mangayomi/services/get_latest_updates.dart';
import 'package:mangayomi/services/get_popular.dart';
import 'package:mangayomi/services/get_filter_list.dart';
import 'package:mangayomi/services/get_source_baseurl.dart';
import 'package:mangayomi/providers/l10n_providers.dart';
import 'package:mangayomi/services/supports_latest.dart';
import 'package:mangayomi/utils/platform_utils.dart';
import 'package:mangayomi/yomihub/i18n/yomi_tr.dart';
import 'package:mangayomi/yomihub/library/library_template.dart';
import 'package:mangayomi/yomihub/player/yomi_shorts.dart';

/// Shared library lookup index for source browse screens so duplicate DB rows
/// (e.g. a non-favorite browse stub with lower id beside a favorited entry)
/// never mask the library/category bookmark badge.
class YhSourceLibraryIndex {
  YhSourceLibraryIndex(this._map);

  final Map<String, Manga> _map;

  Map<String, Manga> get raw => _map;

  static String linkKey(String link) {
    var l = link.trim().toLowerCase();
    l = l.replaceFirst(RegExp(r'^https?://(www\.)?'), '');
    while (l.endsWith('/')) {
      l = l.substring(0, l.length - 1);
    }
    return 'link:$l';
  }

  static String nameKey(String name) =>
      'name:${name.toLowerCase().replaceAll(RegExp(r'\s+'), ' ').trim()}';

  static bool _isBetterCandidate(Manga candidate, Manga? existing) {
    if (existing == null) return true;
    final cFav = candidate.favorite ?? false;
    final eFav = existing.favorite ?? false;
    if (cFav != eFav) return cFav;
    final cHasCat = candidate.categories?.isNotEmpty ?? false;
    final eHasCat = existing.categories?.isNotEmpty ?? false;
    if (cHasCat != eHasCat) return cHasCat;
    final cId = candidate.id;
    final eId = existing.id;
    return cId != null && eId != null && cId < eId;
  }

  factory YhSourceLibraryIndex.build(Iterable<Manga> mangas, int? sourceId) {
    final map = <String, Manga>{};
    for (final m in mangas.where(
      (e) => e.sourceId == null || e.sourceId == sourceId,
    )) {
      final mName = m.name?.trim();
      if (mName == null || mName.isEmpty) continue;
      for (final key in [
        mName,
        if ((m.link ?? '').isNotEmpty) linkKey(m.link!),
        nameKey(mName),
      ]) {
        if (_isBetterCandidate(m, map[key])) {
          map[key] = m;
        }
      }
    }
    return YhSourceLibraryIndex(map);
  }

  Manga? lookup(MManga m) {
    final rawName = m.name;
    final trimmed = rawName?.trim();
    return (rawName != null ? _map[rawName] : null) ??
        (trimmed != null ? _map[trimmed] : null) ??
        ((m.link ?? '').isNotEmpty ? _map[linkKey(m.link!)] : null) ??
        (trimmed == null ? null : _map[nameKey(trimmed)]);
  }
}

/// The built-in "Local source" row, which has no extension code behind it.
/// `Source.isLocal` is something else: an extension written on this device.
bool isLocalFolderSource(Source source) =>
    source.name == 'local' && (source.lang ?? '').isEmpty;

class YhSourceOverviewScreen extends ConsumerStatefulWidget {
  const YhSourceOverviewScreen({super.key, required this.source});
  final Source source;

  @override
  ConsumerState<YhSourceOverviewScreen> createState() =>
      _YhSourceOverviewScreenState();
}

class _YhSourceOverviewScreenState
    extends ConsumerState<YhSourceOverviewScreen> {
  StreamSubscription<List<Manga>>? _mangaStreamSub;
  YhSourceLibraryIndex _libraryIndex = YhSourceLibraryIndex(const {});

  // 0.7.3.1: đổi được sau khi mở Cài đặt tiện ích (trả về Source mới).
  late Source source = widget.source;

  /// 0.7.3.1 (chủ dự án 15:26): nút "Short" như bố cục cũ cho tiện ích có
  /// Short Video (YouTube, FikFap, ép chế độ Short…).
  // Copilot r1: tính lại khi Source đổi (sau trang Cài đặt tiện ích).
  Source? _filtersFor;
  List<dynamic> _filtersCache = const <dynamic>[];
  List<dynamic> get _filters {
    if (identical(_filtersFor, source)) return _filtersCache;
    _filtersFor = source;
    if (isLocalFolderSource(source)) return _filtersCache = const <dynamic>[];
    try {
      return _filtersCache = getFilterList(source: source);
    } catch (_) {
      return _filtersCache = const <dynamic>[];
    }
  }

  bool get _shortsOk {
    try {
      return YomiShorts.supports(source, filters: _filters);
    } catch (_) {
      return false;
    }
  }

  final FocusNode _searchFocus = FocusNode(debugLabel: 'yh_source_search');

  /// 0.7.4 (TV): Up from "Bộ lọc" / "Short" goes to Search. By geometry it
  /// landed on the back button, and OK there left the page.
  KeyEventResult _filterBarKey(FocusNode node, KeyEvent event) {
    if (!isTv || event is KeyUpEvent) return KeyEventResult.ignored;
    if (event.logicalKey != LogicalKeyboardKey.arrowUp) {
      return KeyEventResult.ignored;
    }
    _searchFocus.requestFocus();
    return KeyEventResult.handled;
  }

  void _openWebView(BuildContext context) {
    final baseUrl = ref.read(sourceBaseUrlProvider(source: source));
    context.push(
      '/mangawebview',
      extra: <String, dynamic>{
        'url': baseUrl,
        'sourceId': source.id.toString(),
        'title': '',
      },
    );
  }

  /// 0.7.3.1 (chủ dự án 15/12/2026 15:17): "Mẫu Extension" bị mất nút Cài đặt
  /// của tiện ích (bố cục cũ để trong menu ⋮) – nay là nút bánh răng trên thanh trên.
  Future<void> _openSettings(BuildContext context) async {
    final res = await context.push('/extension_detail', extra: source);
    if (res is Source && mounted) setState(() => source = res);
  }

  @override
  void initState() {
    super.initState();
    _mangaStreamSub = mangaRepository
        .watchBySourceAndLang(source.name, source.lang)
        .listen((mangas) {
          if (!mounted) return;
          setState(() {
            _libraryIndex = YhSourceLibraryIndex.build(mangas, source.id);
          });
        });
  }

  @override
  void dispose() {
    _mangaStreamSub?.cancel();
    _searchFocus.dispose();
    super.dispose();
  }

  Future<void> _full(
    BuildContext context, {
    bool latest = false,
    bool filter = false,
  }) async {
    await context.push('/mangaHomeFull', extra: (source, latest, filter));
    // Copilot r1: bố cục cũ có thể bật/tắt "Ép chế độ Short" – vẽ lại chip Short.
    if (mounted) setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    final latestOk = ref.watch(supportsLatestProvider(source: source));
    return Scaffold(
      appBar: AppBar(
        title: Text(source.name ?? ''),
        actions: [
          IconButton(
            focusNode: _searchFocus,
            tooltip: tr('Tìm kiếm'),
            icon: const Icon(Icons.search),
            onPressed: () => context.push(
              '/mangaHomeGenre',
              extra: (source, ''),
            ),
          ),
          if (!isLocalFolderSource(source))
            IconButton(
              key: const ValueKey('yh_source_overview_webview'),
              tooltip: context.l10n.open_in_browser,
              icon: const Icon(Icons.public),
              onPressed: () => _openWebView(context),
            ),
          IconButton(
            key: const ValueKey('yh_source_overview_grid_size'),
            tooltip: context.l10n.grid_size,
            icon: const Icon(Icons.photo_size_select_large_outlined),
            onPressed: () => yhShowGridSizeSheet(context, source.itemType),
          ),
          IconButton(
            tooltip: tr('Bố cục cũ (danh sách đầy đủ)'),
            icon: const Icon(Icons.view_module_outlined),
            onPressed: () => _full(context),
          ),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: () async {
          ref.invalidate(getPopularProvider(source: source, page: 1));
          if (latestOk) {
            ref.invalidate(getLatestUpdatesProvider(source: source, page: 1));
          }
        },
        child: ListView(
          physics: const AlwaysScrollableScrollPhysics(),
          children: [
            Focus(
              canRequestFocus: false,
              skipTraversal: true,
              onKeyEvent: _filterBarKey,
              child: YhFilterBar(
              onFilter: () => _full(context, filter: true),
              // 0.7.5 ("Mẫu Extension"): Cài Đặt ở mép phải, ngang hàng Bộ lọc.
              trailing: isLocalFolderSource(source)
                  ? null
                  : FilledButton.tonalIcon(
                      key: const ValueKey('yh_source_overview_settings'),
                      onPressed: () => _openSettings(context),
                      icon: const Icon(Icons.settings_outlined),
                      label: Text(context.l10n.settings),
                    ),
              extra: [
                if (_shortsOk)
                  FilledButton.tonalIcon(
                    key: const ValueKey('yh_source_overview_short'),
                    onPressed: () => Navigator.of(context).push(
                      MaterialPageRoute(
                        builder: (_) => YomiShortsScreen(source: source),
                      ),
                    ),
                    icon: const Icon(Icons.smart_display_outlined),
                    label: const Text('Short'),
                  ),
              ],
              ),
            ),
            const Padding(
              padding: EdgeInsets.symmetric(horizontal: 10, vertical: 6),
              child: Divider(height: 1, thickness: 1.2),
            ),
            _SourceRow(
              title: tr('Phổ Biến'),
              source: source,
              pages: ref.watch(getPopularProvider(source: source, page: 1)),
              libraryIndex: _libraryIndex,
              onMore: () => _full(context),
              autofocusFirst: isTv,
            ),
            if (latestOk) ...[
              const Padding(
                padding: EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                child: Divider(height: 1, thickness: 1.2),
              ),
              _SourceRow(
                title: tr('Mới Nhất'),
                source: source,
                pages: ref.watch(getLatestUpdatesProvider(source: source, page: 1)),
                libraryIndex: _libraryIndex,
                onMore: () => _full(context, latest: true),
              ),
            ],
            const SizedBox(height: 24),
          ],
        ),
      ),
    );
  }
}

class _SourceRow extends ConsumerWidget {
  const _SourceRow({
    required this.title,
    required this.source,
    required this.pages,
    required this.libraryIndex,
    required this.onMore,
    this.autofocusFirst = false,
  });
  final String title;
  final Source source;
  final AsyncValue<MPages?> pages;
  final YhSourceLibraryIndex libraryIndex;
  final VoidCallback onMore;
  final bool autofocusFirst;

  /// Tên truyện/phim dưới bìa.
  static const double _titleH = 46;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final cardW = yhRowCardWidth(
      MediaQuery.sizeOf(context).width,
      ref.watch(libraryGridSizeStateProvider(itemType: source.itemType)),
      fallback: yhDefaultCardWidth(MediaQuery.sizeOf(context).width),
    );
    final rawTitleH = 12.0 + MediaQuery.textScalerOf(context).scale(12.0) * 2.8;
    final titleH = rawTitleH < _titleH ? _titleH : rawTitleH;
    final rowH = cardW * 1.5 + titleH;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        YhRowHeader(title: title, onMore: onMore),
        SizedBox(
          height: rowH,
          child: pages.when(
            loading: () => ListView.separated(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 12),
              itemCount: 6,
              separatorBuilder: (_, _) => const SizedBox(width: 10),
              itemBuilder: (context, _) => Container(
                width: cardW,
                margin: const EdgeInsets.only(bottom: 40),
                decoration: BoxDecoration(
                  color: Theme.of(context).colorScheme.surfaceContainerHighest,
                  borderRadius: BorderRadius.circular(8),
                ),
              ),
            ),
            error: (e, _) => Center(
              child: Padding(
                padding: const EdgeInsets.all(12),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      tr('Không tải được danh sách'),
                      style: Theme.of(context).textTheme.bodyMedium,
                    ),
                    TextButton(onPressed: onMore, child: Text(tr('Mở danh sách đầy đủ'))),
                  ],
                ),
              ),
            ),
            data: (p) {
              final list = (p?.list ?? const <MManga>[]).take(24).toList();
              if (list.isEmpty) {
                return Center(child: Text(tr('Không có kết quả')));
              }
              return ListView.separated(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(horizontal: 12),
                itemCount: list.length,
                separatorBuilder: (_, _) => const SizedBox(width: 10),
                itemBuilder: (context, i) => SizedBox(
                  width: cardW,
                  child: Builder(
                    builder: (itemCtx) => MangaImageCardWidget(
                      source: source,
                      itemType: source.itemType,
                      getMangaDetail: list[i],
                      libraryManga: libraryIndex.lookup(list[i]),
                      isComfortableGrid: true,
                      autofocus: autofocusFirst && i == 0,
                      onFocusChange: (hasFocus) {
                        if (hasFocus && itemCtx.mounted) {
                          Scrollable.ensureVisible(
                            itemCtx,
                            alignment: 0.5,
                            duration: const Duration(milliseconds: 160),
                            curve: Curves.easeOutCubic,
                          );
                        }
                      },
                    ),
                  ),
                ),
              );
            },
          ),
        ),
      ],
    );
  }
}
