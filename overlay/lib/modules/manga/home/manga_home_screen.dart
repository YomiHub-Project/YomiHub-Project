import 'package:mangayomi/modules/widgets/yh_radio_group.dart';
import 'package:mangayomi/yomihub/library/source_attribution.dart';
import 'package:mangayomi/yomihub/filters/filter_loader.dart';
import 'dart:async';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:mangayomi/eval/model/m_manga.dart';
import 'package:mangayomi/eval/model/m_pages.dart';
import 'package:mangayomi/models/manga.dart';
import 'package:mangayomi/models/settings.dart';
import 'package:mangayomi/models/source.dart';
import 'package:mangayomi/repositories/manga_repository.dart';
import 'package:mangayomi/modules/library/providers/file_scanner.dart';
import 'package:mangayomi/modules/library/providers/library_state_provider.dart';
import 'package:mangayomi/providers/storage_provider.dart';
import 'package:mangayomi/services/crash_route_observer.dart';
import 'package:mangayomi/yomihub/library/local_source_refresh.dart';
import 'package:mangayomi/modules/manga/home/genre_filter.dart';
import 'package:mangayomi/modules/manga/home/providers/state_provider.dart';
import 'package:mangayomi/yomihub/browse/source_overview.dart';
import 'package:mangayomi/modules/manga/home/widget/filter_widget.dart';
import 'package:mangayomi/yomihub/filters/filter_sheet.dart';
import 'package:mangayomi/yomihub/filters/latest_emulation.dart';
import 'package:mangayomi/yomihub/player/yomi_shorts.dart';
import 'package:mangayomi/yomihub/player/shorts_store.dart';
import 'package:mangayomi/yomihub/i18n/yomi_tr.dart';
import 'package:mangayomi/yomihub/filters/filter_refresh.dart';
import 'package:mangayomi/yomihub/ui/liquid_glass.dart';
import 'package:mangayomi/eval/model/m_bridge.dart' show botToast;
import 'package:mangayomi/modules/widgets/listview_widget.dart';
import 'package:mangayomi/modules/widgets/progress_center.dart';
import 'package:mangayomi/providers/l10n_providers.dart';
import 'package:mangayomi/services/get_filter_list.dart';
import 'package:mangayomi/services/get_latest_updates.dart';
import 'package:mangayomi/services/get_popular.dart';
import 'package:mangayomi/services/get_source_baseurl.dart';
import 'package:mangayomi/modules/manga/home/providers/saved_searches_provider.dart';
import 'package:mangayomi/services/search.dart';
import 'package:mangayomi/services/supports_latest.dart';
import 'package:mangayomi/utils/extensions/build_context_extensions.dart';
import 'package:mangayomi/modules/library/widgets/search_text_form_field.dart';
import 'package:mangayomi/modules/manga/home/widget/mangas_card_selector.dart';
import 'package:mangayomi/modules/widgets/cover_grid_skeleton.dart';
import 'package:mangayomi/modules/widgets/gridview_widget.dart';
import 'package:mangayomi/modules/widgets/manga_image_card_widget.dart';
import 'package:mangayomi/utils/global_style.dart';
import 'package:mangayomi/utils/item_type_localization.dart';
import 'package:marquee/marquee.dart';
import 'package:super_sliver_list/super_sliver_list.dart';
import 'package:mangayomi/modules/widgets/tv_menu.dart';
import 'package:mangayomi/modules/widgets/tv_pill.dart';
import 'package:mangayomi/utils/platform_utils.dart';
import 'package:mangayomi/yomihub/prefs/yomi_prefs.dart';
import 'package:mangayomi/yomihub/ui/readable_error.dart';

class MangaHomeScreen extends ConsumerStatefulWidget {
  final Source source;
  final bool isSearch;
  final bool isLatest;
  final String query;

  /// Optional genre chip to activate in source filters (falls back to search).
  final String? genre;

  /// 0.7.2: mở bảng Bộ lọc ngay khi vào (nút "Bộ lọc" của trang Mẫu Extension).
  final bool openFilter;
  const MangaHomeScreen({
    required this.source,
    this.query = "",
    this.genre,
    this.isSearch = false,
    this.isLatest = false,
    this.openFilter = false,
    super.key,
  });

  @override
  ConsumerState<MangaHomeScreen> createState() => _MangaHomeScreenState();
}

class TypeMangaSelector {
  final IconData icon;
  final String title;
  TypeMangaSelector(this.icon, this.title);
}

class _MangaHomeScreenState extends ConsumerState<MangaHomeScreen>
    with WidgetsBindingObserver, RouteAware {
  bool _isLoading = false;
  bool _localPermGranted = true;
  bool _localPermPermanentlyDenied = false;
  bool _localBannerDismissed = false;
  bool _localRefreshing = false;
  bool _localSelfScanning = false;
  bool _localWaitingPermission = false;
  bool _localPromptingPermission = false;
  final LocalSourceRefreshGate _localRefreshGate = LocalSourceRefreshGate();
  VoidCallback? _localScanListener;
  ModalRoute<dynamic>? _subscribedRoute;
  final ScrollController _scrollController = ScrollController();
  int _fullDataLength = 50;
  int _page = 1;
  bool _hasNextPage = true;
  late int _selectedIndex = widget.isLatest
      ? 1
      : widget.isSearch
      ? 2
      : 0;
  late Source source = widget.source;
  late bool isLocal = source.name == "local" && source.lang == "";
  late List<dynamic> filters = isLocal ? [] : getFilterList(source: source);
  final List<MManga> _mangaList = [];

  /// Results the result filters left out so far (0.7.4: an empty grid gave no
  /// reason).
  int _hiddenByFilter = 0;

  void _addResults(List<MManga> page, {bool first = false}) {
    final shown = YomiFilterStore.apply(page, source, _libraryIndex);
    if (first) _hiddenByFilter = 0;
    _hiddenByFilter += page.length - shown.length;
    _mangaList.addAll(shown);
  }
  late StreamSubscription<List<Manga>> _mangaStreamSub;
  YhSourceLibraryIndex _libraryWrapper = YhSourceLibraryIndex(const {});
  Map<String, Manga> get _libraryIndex => _libraryWrapper.raw;

  Manga? _libFor(MManga m) => _libraryWrapper.lookup(m);
  List<TypeMangaSelector> _types(BuildContext context) {
    final l10n = l10nLocalizations(context);
    if (l10n == null) return const [];
    return [
      TypeMangaSelector(Icons.favorite, l10n.popular),
      TypeMangaSelector(Icons.new_releases_outlined, l10n.latest),
      TypeMangaSelector(Icons.filter_list_outlined, l10n.filter),
      // YomiHub 0.1.8: vertical Short Video feed (YouTube, FikFap)
      TypeMangaSelector(Icons.smart_display_outlined, 'Short'),
    ];
  }

  Future<MPages?> _loadMore() async {
    MPages? mangaRes;
    if (_isLoading) {
      if (source.isFullData ?? false) {
        await Future.delayed(const Duration(milliseconds: 500));
        _fullDataLength = _fullDataLength + 50;
      } else {
        if (_selectedIndex == 0 && !_isSearch && _query.isEmpty) {
          mangaRes = await ref.read(
            getPopularProvider(source: source, page: _page + 1).future,
          );
        } else if (_selectedIndex == 1 && !_isSearch && _query.isEmpty && !supportsLatest && !_isFiltering) {
          mangaRes = await ref.read(
            getPopularProvider(source: source, page: _page + 1).future,
          );
        } else if (_selectedIndex == 1 && !_isSearch && _query.isEmpty && !_isFiltering) {
          mangaRes = await ref.read(
            getLatestUpdatesProvider(source: source, page: _page + 1).future,
          );
        } else if (_selectedIndex == 2 && (_isSearch && _query.isNotEmpty) ||
            _isFiltering) {
          mangaRes = await ref.read(
            searchProvider(
              source: source,
              query: _query,
              page: _page + 1,
              filterList: filters,
            ).future,
          );
        }
      }
      if (mangaRes != null && mangaRes.list.isNotEmpty) {
        if (mounted) {
          setState(() {
            _page = _page + 1;
            _hasNextPage = mangaRes!.hasNextPage;
          });
        }
      }
    }

    return mangaRes;
  }

  bool _autoFilterDone = false;

  Future<void> _openFilterModal() async {
    final l10n = context.l10n;
    if (filters.isEmpty) {
      filters = filterList;
    }
    // YomiHub 0.2.2: the filter menu opens first; the
    // extension's complete filter list is then loaded
    // inside it (failures go to the app log)
    var sheetLoading = !isLocal && YomiFilterLoader.needsLoad(source, filters);
    String? sheetError;
    var sheetStarted = false;
    final result = await showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: ref.read(liquidGlassProvider).enabled
          // 0.7.5 (sheet Filter Error): nền gần đục để bìa truyện phía sau không
          // lẫn vào danh sách thể loại.
          ? Theme.of(context).colorScheme.surface.withValues(alpha: 0.95)
          : null,
      builder: (context) => StatefulBuilder(
        builder: (context, setState) {
          if (sheetLoading && !sheetStarted) {
            sheetStarted = true;
            WidgetsBinding.instance.addPostFrameCallback((_) async {
              final r = await YomiFilterLoader.loadAll(source, filters);
              if (r.filters != null) filters = r.filters!;
              sheetLoading = false;
              sheetError = r.error;
              if (context.mounted) setState(() {});
            });
          }
          // 0.6.6 (UI-19): shrink above the keyboard
          // and keep clear of the gesture bar.
          // 0.7.0 (A2): no 200 px minimum height, so landscape +
          // keyboard never pushes Reset/Filter off-screen.
          final kb = MediaQuery.viewInsetsOf(context).bottom;
          final avail = MediaQuery.sizeOf(context).height - kb;
          return Padding(
            padding: EdgeInsets.only(bottom: kb),
            child: SafeArea(
              top: false,
              child: SizedBox(
                height: avail > 0 ? avail * 0.85 : 0.0,
                child: YomiFilterSheet(
                  source: source,
                  filters: filters,
                  fallbackBuilder: (list, onChanged, {key}) => FilterWidget(
                    key: key,
                    filterList: list,
                    onChanged: (_) => onChanged(),
                  ),
                  loading: sheetLoading,
                  loadError: sheetError,
                  resetLabel: l10n.reset,
                  filterLabel: l10n.filter,
                  onLoadFilter: () async {
                    setState(() {
                      sheetLoading = true;
                      sheetError = null;
                    });
                    final r = await YomiFilterLoader.loadAll(source, filters);
                    if (r.filters != null) filters = r.filters!;
                    sheetLoading = false;
                    sheetError = r.error;
                    if (context.mounted) setState(() {});
                  },
                  onReset: () async {
                    setState(() {
                      filters = getFilterList(source: source);
                    });
                    // 0.2.1: Reset also reloads filters
                    // that are still a placeholder
                    if (YomiFilterRefresh.supports(source) &&
                        YomiFilterRefresh.needsLoad(filters)) {
                      final fresh = await YomiFilterRefresh.load(source, force: true);
                      if (fresh != null && context.mounted) {
                        setState(() => filters = fresh);
                      }
                    }
                  },
                  onChanged: (values) => setState(() => filters = values),
                  onFilter: () => Navigator.pop(context, 'filter'),
                ),
              ),
            ),
          );
        },
      ),
    );
    if (result == 'filter') {
      _mangaList.clear();
      if (mounted) {
        setState(() {
          _selectedIndex = 2;
          _isFiltering = true;
          _page = 1;
          _isLoading = false;
        });
      }

      _getManga = ref.refresh(
        searchProvider(
          source: source,
          query: _query,
          page: 1,
          filterList: filters,
        ),
      );
    }
  }

  void _openOnGenre() {
    final genre = widget.genre?.trim() ?? '';
    if (genre.isEmpty) return;
    _selectedIndex = 2;
    if (selectGenreFilter(filters, genre)) {
      _isFiltering = true;
    } else {
      _isSearch = true;
      _query = genre;
      _textEditingController.text = genre;
    }
  }

  @override
  void initState() {
    super.initState();
    _openOnGenre();
    // YomiHub: apply this source's default saved filter (Komikku/Nekoyomi).
    if (!isLocal &&
        widget.genre == null &&
        !widget.isLatest &&
        !widget.isSearch &&
        widget.query.isEmpty) {
      final dp = YomiFilterStore.defaultPreset(source.id ?? 0);
      final loaded = dp == null ? null : YomiFilterStore.loadPreset(source.id ?? 0, dp);
      if (loaded != null) {
        filters = loaded;
        _selectedIndex = 2;
        _isFiltering = true;
      }
    }
    if (widget.openFilter && !_autoFilterDone) {
      _autoFilterDone = true;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) unawaited(_openFilterModal());
      });
    }
    // YomiHub 0.2.1: placeholder filters ("Tap 'Reset' to load filters")
    // are loaded in the background a few seconds after the source opens
    if (!isLocal && YomiFilterRefresh.supports(source) && YomiFilterRefresh.needsLoad(filters)) {
      Future.delayed(const Duration(seconds: 6), () async {
        if (!mounted || !YomiFilterRefresh.needsLoad(filters)) return;
        final fresh = await YomiFilterRefresh.load(source);
        if (fresh != null && mounted && !_isFiltering) {
          setState(() => filters = fresh);
          // Opened on a genre before the real filters were known: it fell back
          // to a text search. Use the genre filter now, unless another search
          // was typed meanwhile.
          final genre = widget.genre?.trim() ?? '';
          if (shouldApplyGenreAfterFilterLoad(
                genre: genre,
                isSearch: _isSearch,
                query: _query,
                typedText: _textEditingController.text,
              ) &&
              selectGenreFilter(filters, genre)) {
            setState(() {
              _isSearch = false;
              _isFiltering = true;
              _query = '';
              _textEditingController.clear();
              _mangaList.clear();
              _page = 1;
              _getManga = ref.refresh(
                searchProvider(
                  source: source,
                  query: '',
                  page: 1,
                  filterList: filters,
                ),
              );
            });
          }
        }
      });
    }
    _scrollController.addListener(_onScroll);
    if (isLocal) {
      _localBannerDismissed =
          YomiPrefs.isOpen &&
          YomiPrefs.get<bool>(kLocalPermissionBannerDismissedKey, false);
      WidgetsBinding.instance.addObserver(this);
      _localScanListener = () {
        if (!mounted || _localSelfScanning) return;
        unawaited(_refreshLocalSource(rescan: false, force: true));
      };
      localLibraryScanVersion.addListener(_localScanListener!);
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) unawaited(_refreshLocalSource(rescan: true, force: true));
      });
    }
    _mangaStreamSub = mangaRepository
        .watchBySourceAndLang(source.name, source.lang)
        .listen((mangas) {
          if (mounted) {
            setState(() {
              _libraryWrapper = YhSourceLibraryIndex.build(mangas, source.id);
            });
          }
        });
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!isLocal) return;
    final route = ModalRoute.of(context);
    if (route != null && !identical(route, _subscribedRoute)) {
      if (_subscribedRoute != null) yhRouteObserver.unsubscribe(this);
      _subscribedRoute = route;
      yhRouteObserver.subscribe(this, route);
    }
  }

  @override
  void didPopNext() {
    // Quay lại từ trang chi tiết / trình đọc: chỉ quét khi danh sách đang trống
    // hoặc vừa cấp quyền; danh sách đang có truyện thì giữ nguyên vị trí cuộn.
    if (isLocal && mounted && !_localPromptingPermission &&
        (_mangaList.isEmpty || _localWaitingPermission)) {
      _localWaitingPermission = false;
      unawaited(_refreshLocalSource(rescan: true));
    }
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (isLocal && state == AppLifecycleState.resumed && mounted) {
      if (_localPromptingPermission) return;
      final waitPerm = _localWaitingPermission;
      _localWaitingPermission = false;
      if (!waitPerm && _mangaList.isNotEmpty) return;
      unawaited(_refreshLocalSource(rescan: true, force: waitPerm));
    }
  }

  @override
  void dispose() {
    if (isLocal) {
      WidgetsBinding.instance.removeObserver(this);
      if (_subscribedRoute != null) yhRouteObserver.unsubscribe(this);
      if (_localScanListener != null) {
        localLibraryScanVersion.removeListener(_localScanListener!);
      }
    }
    _mangaStreamSub.cancel();
    _scrollController.removeListener(_onScroll);
    _scrollController.dispose();
    _textEditingController.dispose();
    _searchFieldFocus.dispose();
    _postSearchFocus.dispose();
    _searchButtonFocus.dispose();
    super.dispose();
  }

  void _invalidateCurrentSourcePage() {
    if (_selectedIndex == 2 && (_isSearch && _query.isNotEmpty) ||
        _isFiltering) {
      ref.invalidate(
        searchProvider(
          source: source,
          query: _query,
          page: 1,
          filterList: filters,
        ),
      );
    } else if (_selectedIndex == 1 &&
        !_isSearch &&
        _query.isEmpty &&
        supportsLatest) {
      ref.invalidate(getLatestUpdatesProvider(source: source, page: 1));
    } else {
      ref.invalidate(getPopularProvider(source: source, page: 1));
    }
  }

  Future<void> _updateLocalPermissionState() async {
    final storage = StorageProvider();
    final granted = await storage.hasPermission();
    final permanentlyDenied =
        granted ? false : await storage.isPermissionPermanentlyDenied();
    final dismissed =
        YomiPrefs.isOpen &&
        YomiPrefs.get<bool>(kLocalPermissionBannerDismissedKey, false);
    if (!mounted) return;
    _localPermGranted = granted;
    _localPermPermanentlyDenied = permanentlyDenied;
    _localBannerDismissed = dismissed && !granted;
    if (dismissed && granted) {
      // Taken away again some day, the reminder is new.
      await YomiPrefs.set(kLocalPermissionBannerDismissedKey, false);
    }
  }

  Future<void> _refreshLocalSource({
    required bool rescan,
    bool force = false,
  }) async {
    if (!isLocal || !mounted) return;
    await _localRefreshGate.run(() async {
      if (!mounted) return;
      setState(() => _localRefreshing = true);
      try {
        await _updateLocalPermissionState();
        if (rescan) {
          _localSelfScanning = true;
          try {
            ref.invalidate(scanLocalLibraryProvider);
            await ref.read(scanLocalLibraryProvider.future);
          } catch (_) {
            // Keep UI responsive; permission/denied state is shown below.
          } finally {
            _localSelfScanning = false;
          }
          await _updateLocalPermissionState();
        }
        if (!mounted) return;
        setState(() {
          _mangaList.clear();
          _hiddenByFilter = 0;
          _page = 1;
          _hasNextPage = true;
          _isLoading = false;
        });
        _invalidateCurrentSourcePage();
      } finally {
        if (mounted) {
          setState(() => _localRefreshing = false);
        }
      }
    }, force: force);
  }

  Future<void> _requestLocalPermission() async {
    if (_localPromptingPermission) return;
    _localPromptingPermission = true;
    _localWaitingPermission = true;
    try {
      final granted = await StorageProvider().requestPermission(force: true);
      if (!mounted) return;
      if (granted) {
        _localWaitingPermission = false;
      }
    } finally {
      _localPromptingPermission = false;
    }
    if (!mounted) return;
    await _refreshLocalSource(rescan: true, force: true);
  }

  Future<void> _openLocalPermissionSettings() async {
    _localWaitingPermission = true;
    await StorageProvider().openPermissionSettings();
  }

  Future<void> _dismissLocalPermissionBanner() async {
    setState(() => _localBannerDismissed = true);
    if (YomiPrefs.isOpen) {
      await YomiPrefs.set(kLocalPermissionBannerDismissedKey, true);
    }
  }

  LocalSourceAccessState _currentLocalAccessState() => LocalSourceAccessState(
    isAndroid: Platform.isAndroid,
    storagePermissionGranted: _localPermGranted,
    deniedFolders: deniedLocalFolders.toList()..sort(),
    isPermanentlyDenied: _localPermPermanentlyDenied,
  );

  Widget _buildLocalPermissionBanner(LocalSourceAccessState access) {
    final message = access.hasDeniedFolders
        ? tr('Không có quyền đọc thư mục: {p0}', {
            'p0': access.deniedFolders.join(', '),
          })
        : tr(
            'Chưa cấp quyền truy cập bộ nhớ. Một số tệp mới có thể không hiển thị.',
          );
    return Material(
      color: Theme.of(context).colorScheme.errorContainer.withValues(alpha: 0.6),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        child: LayoutBuilder(
          builder: (context, constraints) {
            final scaledLabel = MediaQuery.textScalerOf(context).scale(14.0);
            final stackVertically =
                constraints.maxWidth < 400 || scaledLabel > 18.0;
            final icon = Icon(
              Icons.folder_off_outlined,
              size: 20,
              color: Theme.of(context).colorScheme.onErrorContainer,
            );
            final text = Text(
              message,
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                color: Theme.of(context).colorScheme.onErrorContainer,
              ),
            );
            final tvMode = isTv || kIsTvBuild;
            final actions = Wrap(
              spacing: 8,
              runSpacing: 6,
              alignment: WrapAlignment.end,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: tvMode
                  ? [
                      TvPill(
                        label: tr('Cấp quyền truy cập tệp'),
                        icon: Icons.lock_open_outlined,
                        onTap: _requestLocalPermission,
                      ),
                      TvPill(
                        label: tr('Bỏ qua'),
                        icon: Icons.close,
                        onTap: _dismissLocalPermissionBanner,
                      ),
                    ]
                  : [
                      TextButton(
                        onPressed: _dismissLocalPermissionBanner,
                        child: Text(tr('Bỏ qua')),
                      ),
                      TextButton(
                        onPressed: _requestLocalPermission,
                        child: Text(tr('Cấp quyền truy cập tệp')),
                      ),
                    ],
            );
            if (stackVertically) {
              return Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      icon,
                      const SizedBox(width: 8),
                      Expanded(child: text),
                    ],
                  ),
                  const SizedBox(height: 6),
                  Align(
                    alignment: AlignmentDirectional.centerEnd,
                    child: actions,
                  ),
                ],
              );
            }
            return Row(
              children: [
                icon,
                const SizedBox(width: 8),
                Expanded(child: text),
                const SizedBox(width: 8),
                actions,
              ],
            );
          },
        ),
      ),
    );
  }

  Widget _buildLocalEmptyState(
    LocalSourceEmptyReason reason,
    LocalSourceAccessState access,
  ) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final isDenied =
        reason == LocalSourceEmptyReason.permissionDenied ||
        reason == LocalSourceEmptyReason.folderDenied;
    return RefreshIndicator(
      onRefresh: () => _refreshLocalSource(rescan: true, force: true),
      child: LayoutBuilder(
        builder: (context, constraints) => SingleChildScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          child: ConstrainedBox(
            constraints: BoxConstraints(minHeight: constraints.maxHeight),
            child: Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      isDenied
                          ? Icons.folder_off_outlined
                          : Icons.folder_open_outlined,
                      size: 48,
                      color: isDenied
                          ? theme.colorScheme.error
                          : theme.hintColor,
                    ),
                    const SizedBox(height: 12),
                    Text(
                      switch (reason) {
                        LocalSourceEmptyReason.permissionDenied => tr(
                          'Chưa có quyền truy cập tệp cục bộ',
                        ),
                        LocalSourceEmptyReason.folderDenied => tr(
                          'Không có quyền đọc thư mục cục bộ',
                        ),
                        _ => l10n.no_result,
                      },
                      textAlign: TextAlign.center,
                      style: theme.textTheme.titleMedium,
                    ),
                    const SizedBox(height: 8),
                    Text(
                      switch (reason) {
                        LocalSourceEmptyReason.permissionDenied => tr(
                          'Cấp quyền truy cập bộ nhớ để YomiHub đọc truyện, phim và sách trong thư mục cục bộ.',
                        ),
                        LocalSourceEmptyReason.folderDenied => tr(
                          'Không có quyền đọc thư mục: {p0}',
                          {'p0': access.deniedFolders.join(', ')},
                        ),
                        _ => tr(
                          'Chép tệp vào thư mục cục bộ rồi kéo xuống để làm mới.',
                        ),
                      },
                      textAlign: TextAlign.center,
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: theme.textTheme.bodyMedium?.color?.withValues(
                          alpha: 0.75,
                        ),
                      ),
                    ),
                    const SizedBox(height: 16),
                    Wrap(
                      alignment: WrapAlignment.center,
                      spacing: 8,
                      runSpacing: 8,
                      children: [
                        if (isDenied)
                          FilledButton.icon(
                            autofocus: isTv,
                            onPressed: _requestLocalPermission,
                            icon: const Icon(Icons.lock_open_outlined),
                            label: Text(tr('Cấp quyền truy cập tệp')),
                          ),
                        if (reason == LocalSourceEmptyReason.folderDenied ||
                            (reason ==
                                    LocalSourceEmptyReason.permissionDenied &&
                                access.isPermanentlyDenied))
                          OutlinedButton.icon(
                            onPressed: _openLocalPermissionSettings,
                            icon: const Icon(Icons.settings_outlined),
                            label: Text(tr('Mở cài đặt ứng dụng')),
                          ),
                        TextButton.icon(
                          autofocus: isTv && !isDenied,
                          onPressed: _localRefreshing
                              ? null
                              : () => _refreshLocalSource(
                                  rescan: true,
                                  force: true,
                                ),
                          icon: const Icon(Icons.refresh),
                          label: Text(l10n.refresh),
                        ),
                        TextButton.icon(
                          onPressed: () => context.push('/downloads'),
                          icon: const Icon(Icons.folder_outlined),
                          label: Text(tr('Quản lý thư mục cục bộ')),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  void _onScroll() {
    if (!_scrollController.hasClients) return;
    if (_scrollController.position.pixels ==
        _scrollController.position.maxScrollExtent) {
      if (_mangaList.isNotEmpty &&
          _hasNextPage &&
          !_isLoading &&
          !(_getManga?.isLoading ?? false)) {
        setState(() => _isLoading = true);
        _loadMore().then(
          (value) {
            if (mounted) {
              setState(() {
                if (value != null) {
                  _addResults(value.list);
                }
                _isLoading = false;
              });
            }
          },
          onError: (_) {
            if (mounted) setState(() => _isLoading = false);
          },
        );
      }
    }
  }

  void _promptSaveSearch() {
    final query = _query.trim();
    if (query.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(context.l10n.enter_search_to_save_first)),
      );
      return;
    }
    final controller = TextEditingController(text: query);
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(context.l10n.save_search),
        content: TextField(
          controller: controller,
          decoration: InputDecoration(labelText: context.l10n.name),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: Text(context.l10n.cancel),
          ),
          TextButton(
            onPressed: () {
              final sourceId = source.id;
              if (sourceId != null) {
                ref
                    .read(savedSearchesProvider.notifier)
                    .add(sourceId, controller.text, query);
              }
              Navigator.pop(ctx);
            },
            child: Text(context.l10n.save),
          ),
        ],
      ),
    );
  }

  void _showSavedSearches() {
    showModalBottomSheet(
      context: context,
      builder: (ctx) => Consumer(
        builder: (ctx, ref, _) {
          final saved =
              ref.watch(savedSearchesProvider)[source.id] ??
              const <SavedSearch>[];
          if (saved.isEmpty) {
            return Padding(
              padding: const EdgeInsets.all(24),
              child: Text(
                context.l10n.no_saved_searches,
                textAlign: TextAlign.center,
              ),
            );
          }
          return ListView(
            shrinkWrap: true,
            children: [
              for (final s in saved)
                ListTile(
                  leading: const Icon(Icons.bookmark_outline),
                  title: Text(s.name),
                  subtitle: Text(
                    s.query,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  trailing: IconButton(
                    icon: const Icon(Icons.delete_outline),
                    onPressed: () {
                      final sourceId = source.id;
                      if (sourceId != null) {
                        ref
                            .read(savedSearchesProvider.notifier)
                            .remove(sourceId, s.name);
                      }
                    },
                  ),
                  onTap: () {
                    Navigator.pop(ctx);
                    _runSavedSearch(s.query);
                  },
                ),
            ],
          );
        },
      ),
    );
  }

  void _runSavedSearch(String query) {
    _mangaList.clear();
    _textEditingController.text = query;
    setState(() {
      _isSearch = true;
      _selectedIndex = 2;
      _query = query;
      _page = 1;
    });
  }

  late final _textEditingController = TextEditingController(text: widget.query);
  // TV search focus flow: opening search puts focus on the field; submitting
  // hands focus to the next button in the row, so it never reverts to Popular /
  // Latest (which, on revert, would re-select and close the search field).
  final _searchFieldFocus = FocusNode();
  final _postSearchFocus = FocusNode();
  final _searchButtonFocus = FocusNode();
  late String _query = widget.query;
  late bool _isSearch = widget.isSearch;
  AsyncValue<MPages?>? _getManga;
  int _length = 0;
  bool _isFiltering = false;
  late final supportsLatest = isLocal
      ? true
      : ref.watch(supportsLatestProvider(source: source));
  late final filterList = isLocal ? [] : getFilterList(source: source);
  Future<void> _onSourceOverflow(int value) async {
    if (value == 0) {
      final baseUrl = ref.read(sourceBaseUrlProvider(source: source));
      final data = {
        'url': baseUrl,
        'sourceId': source.id.toString(),
        'title': '',
      };
      if (mounted) context.push("/mangawebview", extra: data);
    } else if (value == 2) {
      // YomiHub 0.5.7 (U9): "Ép chế độ Short" for this extension
      final on = !ShortsStore.isForced(source);
      await ShortsStore.setForced(source, on);
      if (!mounted) return;
      setState(() {});
      botToast(
        on
            ? tr('Đã bật Ép chế độ Short cho nguồn này')
            : tr('Đã tắt Ép chế độ Short cho nguồn này'),
        second: 2,
      );
    } else {
      final res = await context.push('/extension_detail', extra: source);
      if (res != null && mounted) setState(() => source = res as Source);
    }
  }

  String get _forceShortLabel => ShortsStore.isForced(source)
      ? tr('Tắt Ép chế độ Short')
      : tr('Ép chế độ Short');

  @override
  Widget build(BuildContext context) {
    if (_selectedIndex == 2 && (_isSearch && _query.isNotEmpty) ||
        _isFiltering) {
      _getManga = ref.watch(
        searchProvider(
          source: source,
          query: _query,
          page: 1,
          filterList: filters,
        ),
      );
    } else if (_selectedIndex == 1 && _query.isEmpty && !supportsLatest) {
      _getManga = ref.watch(getPopularProvider(source: source, page: 1));
    } else if (_selectedIndex == 1 && _query.isEmpty) {
      _getManga = ref.watch(getLatestUpdatesProvider(source: source, page: 1));
    } else if (_selectedIndex == 0 && _query.isEmpty) {
      _getManga = ref.watch(getPopularProvider(source: source, page: 1));
    } else {
      _getManga ??= ref.watch(getPopularProvider(source: source, page: 1));
    }
    final l10n = context.l10n;
    final displayType = ref.watch(mangaHomeDisplayTypeStateProvider);
    final displayTypeIcon = switch (displayType) {
      DisplayType.comfortableGrid ||
      DisplayType.compactGrid => Icons.view_module,
      _ => Icons.view_list,
    };
    return Scaffold(
      appBar: AppBar(
        title: _isSearch
            ? null
            : Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    !isLocal
                        ? "${source.name}"
                        : "${context.l10n.local_source} ${source.itemType.localized(context.l10n)}",
                  ),
                  (source.notes?.isNotEmpty ?? false)
                      ? SizedBox(
                          height: 20,
                          child: LayoutBuilder(
                            builder: (context, constraints) {
                              final notesStr = l10n.extension_notes(
                                trNotes(source.notes ?? ''),
                              );
                              // Guard against zero/tiny constraints where Marquee's
                              // ScrollPosition.minScrollExtent can still be null.
                              if (!constraints.hasBoundedWidth ||
                                  constraints.maxWidth <= 24) {
                                return Text(
                                  notesStr,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: const TextStyle(fontSize: 12),
                                );
                              }
                              return Marquee(
                                text: notesStr,
                                style: const TextStyle(fontSize: 12),
                                blankSpace: 40.0,
                                velocity: 30.0,
                                pauseAfterRound: const Duration(seconds: 1),
                                startPadding: 10.0,
                              );
                            },
                          ),
                        )
                      : Container(),
                ],
              ),
        leading: !_isSearch ? null : Container(),
        actions: [
          // YomiHub 0.7.5: explicit refresh for newly copied local files
          if (isLocal && !_isSearch)
            IconButton(
              splashRadius: 20,
              tooltip: l10n.refresh,
              focusColor: isTv
                  ? context.primaryColor.withValues(alpha: 0.4)
                  : null,
              icon: _localRefreshing
                  ? const SizedBox(
                      width: 18,
                      height: 18,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : Icon(Icons.refresh, color: Theme.of(context).hintColor),
              onPressed: _localRefreshing
                  ? null
                  : () => _refreshLocalSource(rescan: true, force: true),
            ),
          // YomiHub 0.2.2: this extension's downloaded + local titles
          if (!isLocal && !_isSearch)
            IconButton(
              splashRadius: 20,
              tooltip: tr('Đã tải & cục bộ'),
              icon: Icon(Icons.download_done_outlined, color: Theme.of(context).hintColor),
              onPressed: () => Navigator.of(context).push(
                MaterialPageRoute(builder: (_) => YomiSourceOfflineScreen(source: source)),
              ),
            ),
          _isSearch
              ? SeachFormTextField(
                  onFieldSubmitted: (submit) {
                    _mangaList.clear();
                    setState(() {
                      if (submit.isNotEmpty) {
                        _selectedIndex = 2;

                        _query = submit;
                      } else {
                        _selectedIndex = 0;
                      }
                      _page = 1;
                    });
                    // Hand focus to the next button in the row so it never
                    // reverts to Popular / Latest.
                    if (isTv) {
                      WidgetsBinding.instance.addPostFrameCallback((_) {
                        if (mounted) _postSearchFocus.requestFocus();
                      });
                    }
                  },
                  onChanged: (value) {},
                  onSuffixPressed: () {
                    _textEditingController.clear();
                    _mangaList.clear();
                    _query = "";
                    setState(() {});
                  },
                  onPressed: () {
                    setState(() {
                      if (_textEditingController.text.isEmpty) {
                        _isSearch = false;
                        _query = "";
                        _isFiltering = false;
                        _selectedIndex = 0;
                        _page = 1;
                        _textEditingController.clear();
                        _mangaList.clear();
                      } else {
                        Navigator.pop(context);
                      }
                    });
                  },
                  controller: _textEditingController,
                  focusNode: _searchFieldFocus,
                )
              : IconButton(
                  focusNode: _searchButtonFocus,
                  splashRadius: 20,
                  onPressed: () {
                    setState(() {
                      _isSearch = true;
                    });
                    // Force focus onto the field so it doesn't revert to the
                    // previously focused pill while the search button unmounts.
                    if (isTv) {
                      WidgetsBinding.instance.addPostFrameCallback((_) {
                        if (mounted) _searchFieldFocus.requestFocus();
                      });
                    }
                  },
                  focusColor: isTv
                      ? context.primaryColor.withValues(alpha: 0.4)
                      : null,
                  icon: Icon(Icons.search, color: Theme.of(context).hintColor),
                ),
          if (isTv)
            IconButton(
              focusNode: _postSearchFocus,
              focusColor: context.primaryColor.withValues(alpha: 0.4),
              icon: Icon(displayTypeIcon),
              onPressed: () async {
                const order = [
                  DisplayType.comfortableGrid,
                  DisplayType.compactGrid,
                  DisplayType.list,
                ];
                final current = ref.read(mangaHomeDisplayTypeStateProvider);
                final picked = await showTvMenu(
                  context,
                  title: context.l10n.display_mode,
                  options: [
                    TvMenuOption(
                      context.l10n.comfortable_grid,
                      selected: current == DisplayType.comfortableGrid,
                    ),
                    TvMenuOption(
                      context.l10n.compact_grid,
                      selected: current == DisplayType.compactGrid,
                    ),
                    TvMenuOption(
                      context.l10n.list,
                      selected: current == DisplayType.list,
                    ),
                  ],
                );
                if (picked != null) {
                  ref
                      .read(mangaHomeDisplayTypeStateProvider.notifier)
                      .setMangaHomeDisplayType(order[picked]);
                }
              },
            )
          else
            PopupMenuButton(
              popUpAnimationStyle: popupAnimationStyle,
              icon: Icon(displayTypeIcon),
              itemBuilder: (context) {
                final displayType = ref.watch(
                  mangaHomeDisplayTypeStateProvider,
                );
                final displayTypeNotifier = ref.read(
                  mangaHomeDisplayTypeStateProvider.notifier,
                );
                return [
                  PopupMenuItem<int>(
                    value: 0,
                    child: YhRadioGroup(
                      groupValue: displayType,
                      onChanged: (a) {
                        context.pop();
                        if (a != null) {
                          displayTypeNotifier.setMangaHomeDisplayType(a);
                        }
                      },
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          RadioListTile(
                            title: Text(context.l10n.comfortable_grid),
                            value: DisplayType.comfortableGrid,
                          ),
                          RadioListTile(
                            title: Text(context.l10n.compact_grid),
                            value: DisplayType.compactGrid,
                          ),
                          RadioListTile(
                            title: Text(context.l10n.list),
                            value: DisplayType.list,
                          ),
                        ],
                      ),
                    ),
                  ),
                  PopupMenuItem<int>(
                    value: 2,
                    child: Text(context.l10n.save_search),
                  ),
                  PopupMenuItem<int>(
                    value: 3,
                    child: Text(context.l10n.saved_searches),
                  ),
                ];
              },
              onSelected: (value) async {
                if (value == 0) {
                  final baseUrl = ref.watch(
                    sourceBaseUrlProvider(source: source),
                  );
                  Map<String, dynamic> data = {
                    'url': baseUrl,
                    'sourceId': source.id.toString(),
                    'title': '',
                  };
                  context.push("/mangawebview", extra: data);
                } else if (value == 1) {
                  final res = await context.push(
                    '/extension_detail',
                    extra: source,
                  );
                  if (res != null && mounted) {
                    setState(() {
                      source = res as Source;
                    });
                  }
                } else if (value == 2) {
                  _promptSaveSearch();
                } else if (value == 3) {
                  _showSavedSearches();
                }
              },
            ),
          if (!isLocal)
            if (isTv)
              IconButton(
                focusColor: context.primaryColor.withValues(alpha: 0.4),
                icon: const Icon(Icons.more_vert),
                onPressed: () async {
                  final picked = await showTvMenu(
                    context,
                    title: source.name ?? '',
                    options: [
                      TvMenuOption(context.l10n.open_in_browser),
                      TvMenuOption(context.l10n.settings),
                      if (source.itemType == ItemType.anime)
                        TvMenuOption(_forceShortLabel),
                    ],
                  );
                  if (picked != null && mounted) _onSourceOverflow(picked);
                },
              )
            else
              PopupMenuButton(
                popUpAnimationStyle: popupAnimationStyle,
                itemBuilder: (context) {
                  return [
                    PopupMenuItem<int>(
                      value: 0,
                      child: Text(context.l10n.open_in_browser),
                    ),
                    PopupMenuItem<int>(
                      value: 1,
                      child: Text(context.l10n.settings),
                    ),
                    if (source.itemType == ItemType.anime)
                      PopupMenuItem<int>(
                        value: 2,
                        child: Text(_forceShortLabel),
                      ),
                  ];
                },
                onSelected: _onSourceOverflow,
              ),
        ],
        bottom: PreferredSize(
          preferredSize: Size.fromHeight(AppBar().preferredSize.height * 0.8),
          child: Column(
            children: [
              CallbackShortcuts(
                // 0.7.4: Up went to the back button, the nearest one above.
                bindings: {
                  if (isTv)
                    const SingleActivator(LogicalKeyboardKey.arrowUp): () =>
                        (_isSearch ? _searchFieldFocus : _searchButtonFocus)
                            .requestFocus(),
                },
                child: SizedBox(
                width: context.width(1),
                height: 45,
                child: SuperListView.builder(
                  scrollDirection: Axis.horizontal,
                  shrinkWrap: true,
                  itemCount: YomiShorts.supports(source, filters: filters) ? 4 : 3,
                  itemBuilder: (context, index) {
                    if (index == 3) {
                      return MangasCardSelector(
                        icon: _types(context)[3].icon,
                        selected: false,
                        text: _types(context)[3].title,
                        onPressed: () => Navigator.of(context).push(
                          MaterialPageRoute(
                            builder: (_) => YomiShortsScreen(source: source, query: _query),
                          ),
                        ),
                      );
                    }
                    return MangasCardSelector(
                      icon: _types(context)[index].icon,
                      selected: _selectedIndex == index,
                      text: _types(context)[index].title,
                      onPressed: () async {
                        if (index == 1 && !supportsLatest) {
                          // YomiHub 0.1.8: "Latest" from the source's own
                          // sort filter, else its popular list
                          final latest = YomiLatestEmulation.apply(filterList);
                          _mangaList.clear();
                          if (latest == null) {
                            botToast(tr('Nguồn này không có danh sách Mới nhất, đang hiện danh sách Phổ biến'), second: 3);
                          }
                          setState(() {
                            _selectedIndex = 1;
                            _isFiltering = latest != null;
                            if (latest != null) filters = latest;
                            _isSearch = false;
                            _query = "";
                            _textEditingController.clear();
                            _page = 1;
                            _isLoading = false;
                          });
                          if (latest == null) {
                            _getManga = ref.refresh(getPopularProvider(source: source, page: 1));
                          } else {
                            _getManga = ref.refresh(
                              searchProvider(source: source, query: '', page: 1, filterList: latest),
                            );
                          }
                          return;
                        }
                        if (index == 2) {
                          await _openFilterModal();
                        } else {
                          if (filters.isEmpty) {
                            filters = filterList;
                          }
                          _mangaList.clear();
                          setState(() {
                            _selectedIndex = index;
                            _isFiltering = false;
                            _isSearch = false;
                            _query = "";
                            _textEditingController.clear();
                            _page = 1;
                            _isLoading = false;
                          });
                        }
                      },
                    );
                  },
                ),
              ),
              ),
              Container(
                color: context.primaryColor,
                height: 0.3,
                width: context.width(1),
              ),
            ],
          ),
        ),
      ),
      body: (_getManga == null || (_getManga?.isLoading ?? false))
          // Fetching a source page is the app's longest routine wait. Lay out
          // the grid the covers will land in rather than a centred spinner;
          // the list mode has no fixed cell shape to stand in for, so it keeps
          // the spinner.
          ? (displayType == DisplayType.list
                ? const ProgressCenter()
                : Consumer(
                    builder: (context, ref, child) => CoverGridSkeleton(
                      gridSize: ref.watch(
                        libraryGridSizeStateProvider(itemType: source.itemType),
                      ),
                      childAspectRatio:
                          displayType == DisplayType.comfortableGrid
                          ? 0.642
                          : 0.69,
                    ),
                  ))
          : _getManga!.when(
              data: (data) {
                final localAccess = isLocal ? _currentLocalAccessState() : null;
                if (data == null) {
                  if (localAccess != null) {
                    return _buildLocalEmptyState(
                      localAccess.emptyReason(hasItems: false),
                      localAccess,
                    );
                  }
                  return Center(child: Text(l10n.no_result));
                }
                if (_hasNextPage) {
                  if (!data.hasNextPage) {
                    if (mounted) {
                      setState(() {
                        _hasNextPage = false;
                      });
                    }
                  }
                }
                if (_mangaList.isEmpty && data.list.isNotEmpty) {
                  _addResults(data.list, first: true);
                }
                Widget buildProgressIndicator() {
                  return !(data.list.isNotEmpty &&
                          (data.hasNextPage || _hasNextPage))
                      ? Container()
                      : _isLoading
                      ? const Center(
                          child: SizedBox(
                            height: 100,
                            width: 200,
                            child: Center(child: CircularProgressIndicator()),
                          ),
                        )
                      : Padding(
                          padding: const EdgeInsets.all(4),
                          child: ElevatedButton(
                            style: ElevatedButton.styleFrom(
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(5),
                              ),
                            ),
                            onPressed: () {
                              if (!(_getManga?.isLoading ?? false)) {
                                if (mounted) {
                                  setState(() {
                                    _isLoading = true;
                                  });
                                }
                                _loadMore().then(
                                  (value) {
                                    if (mounted) {
                                      setState(() {
                                        if (value != null) {
                                          _addResults(value.list);
                                        }
                                        _isLoading = false;
                                      });
                                    }
                                  },
                                  onError: (_) {
                                    if (mounted) {
                                      setState(() => _isLoading = false);
                                    }
                                  },
                                );
                              }
                            },
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.center,
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Text(
                                  l10n.load_more,
                                  style: const TextStyle(
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                  maxLines: 2,
                                ),
                                const Icon(Icons.arrow_forward_outlined),
                              ],
                            ),
                          ),
                        );
                }

                if (data.list.isEmpty) {
                  if (localAccess != null) {
                    return _buildLocalEmptyState(
                      localAccess.emptyReason(hasItems: false),
                      localAccess,
                    );
                  }
                  return Center(child: Text(l10n.no_result));
                }
                _length = (source.isFullData ?? false)
                    ? _fullDataLength
                    : _mangaList.length;
                _length = (_mangaList.length < _length
                    ? _mangaList.length
                    : _length);
                final isComfortableGrid =
                    displayType == DisplayType.comfortableGrid;
                final listBody = displayType == DisplayType.list
                    ? SuperListViewWidget(
                        controller: _scrollController,
                        physics: isLocal
                            ? const AlwaysScrollableScrollPhysics()
                            : null,
                        itemCount: _length + 1,
                        itemBuilder: (context, index) {
                          if (index == _length) {
                            return buildProgressIndicator();
                          }
                          return MangaHomeImageCardListTile(
                            itemType: source.itemType,
                            manga: _mangaList[index],
                            source: source,
                            libraryManga: _libFor(_mangaList[index]),
                          );
                        },
                      )
                    : Consumer(
                        builder: (context, ref, child) {
                          final gridSize = ref.watch(
                            libraryGridSizeStateProvider(
                              itemType: source.itemType,
                            ),
                          );

                          return GridViewWidget(
                            gridSize: gridSize,
                            controller: _scrollController,
                            physics: isLocal
                                ? const AlwaysScrollableScrollPhysics()
                                : null,
                            itemCount: _length + 1,
                            childAspectRatio: isComfortableGrid
                                ? 0.642
                                : 0.69,
                            itemBuilder: (context, index) {
                              if (index == _length) {
                                return buildProgressIndicator();
                              }
                              return MangaHomeImageCard(
                                autofocus:
                                    isTv && index == 0 && !_isSearch,
                                itemType: source.itemType,
                                manga: _mangaList[index],
                                source: source,
                                isComfortableGrid: isComfortableGrid,
                                libraryManga: _libFor(_mangaList[index]),
                              );
                            },
                          );
                        },
                      );
                return Padding(
                  padding: const EdgeInsets.only(top: 10),
                  child: Column(
                    children: [
                      if (localAccess != null &&
                          shouldShowLocalPermissionBanner(
                            access: localAccess,
                            dismissed:
                                _localBannerDismissed ||
                                (YomiPrefs.isOpen &&
                                    YomiPrefs.get<bool>(
                                      kLocalPermissionBannerDismissedKey,
                                      false,
                                    )),
                          ))
                        _buildLocalPermissionBanner(localAccess),
                      if (_hiddenByFilter > 0)
                        Padding(
                          padding: const EdgeInsets.fromLTRB(12, 0, 12, 8),
                          child: Text(
                            tr('Bộ lọc kết quả đang ẩn {p0} mục.', {
                              'p0': _hiddenByFilter,
                            }),
                            textAlign: TextAlign.center,
                            style: TextStyle(color: context.secondaryColor),
                          ),
                        ),
                      Flexible(
                        child: isLocal
                            ? RefreshIndicator(
                                onRefresh: () => _refreshLocalSource(
                                  rescan: true,
                                  force: true,
                                ),
                                child: listBody,
                              )
                            : listBody,
                      ),
                    ],
                  ),
                );
              },
              error: (error, stackTrace) => Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  Padding(
                    padding: const EdgeInsets.all(15),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Column(
                          children: [
                            IconButton(
                              onPressed: () {
                                if (_selectedIndex == 2 &&
                                        (_isSearch && _query.isNotEmpty) ||
                                    _isFiltering) {
                                  ref.invalidate(
                                    searchProvider(
                                      source: source,
                                      query: _query,
                                      page: 1,
                                      filterList: filters,
                                    ),
                                  );
                                } else if (_selectedIndex == 1 &&
                                    !_isSearch &&
                                    _query.isEmpty) {
                                  ref.invalidate(
                                    getLatestUpdatesProvider(
                                      source: source,
                                      page: 1,
                                    ),
                                  );
                                } else if (_selectedIndex == 0 &&
                                    !_isSearch &&
                                    _query.isEmpty) {
                                  ref.invalidate(
                                    getPopularProvider(source: source, page: 1),
                                  );
                                }
                              },
                              icon: const Icon(Icons.refresh),
                            ),
                            Text(l10n.refresh),
                          ],
                        ),
                        const SizedBox(width: 20),
                        Column(
                          children: [
                            IconButton(
                              onPressed: () async {
                                final baseUrl = ref.watch(
                                  sourceBaseUrlProvider(source: source),
                                );
                                Map<String, dynamic> data = {
                                  'url': baseUrl,
                                  'sourceId': source.id.toString(),
                                  'title': '',
                                  "hasCloudFlare":
                                      source.hasCloudflare ?? false,
                                };
                                context.push("/mangawebview", extra: data);
                              },
                              icon: Icon(
                                Icons.public,
                                size: 22,
                                color: context.secondaryColor,
                              ),
                            ),
                            Text(context.l10n.webview),
                          ],
                        ),
                      ],
                    ),
                  ),
                  // This screen keeps its own recovery actions above (refresh
                  // with the right provider, and a webview for Cloudflare), so
                  // only the cause is demoted here to match ErrorState.
                  Padding(
                    padding: const EdgeInsets.all(8.0),
                    child: Text(
                      readableError(error),
                      textAlign: TextAlign.center,
                      maxLines: 4,
                      overflow: TextOverflow.ellipsis,
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: context.textColor.withValues(alpha: 0.7),
                      ),
                    ),
                  ),
                ],
              ),
              loading: () => const Center(child: CircularProgressIndicator()),
            ),
    );
  }
}

class MangaHomeImageCard extends ConsumerStatefulWidget {
  final MManga manga;
  final ItemType itemType;
  final Source source;
  final bool isComfortableGrid;
  final Manga? libraryManga;
  final bool autofocus;
  const MangaHomeImageCard({
    super.key,
    required this.manga,
    required this.source,
    required this.itemType,
    required this.isComfortableGrid,
    this.libraryManga,
    this.autofocus = false,
  });

  @override
  ConsumerState<MangaHomeImageCard> createState() => _MangaHomeImageCardState();
}

class _MangaHomeImageCardState extends ConsumerState<MangaHomeImageCard> {
  @override
  Widget build(BuildContext context) {
    return MangaImageCardWidget(
      getMangaDetail: widget.manga,
      source: widget.source,
      itemType: widget.itemType,
      isComfortableGrid: widget.isComfortableGrid,
      libraryManga: widget.libraryManga,
      autofocus: widget.autofocus,
    );
  }
}

class MangaHomeImageCardListTile extends ConsumerStatefulWidget {
  final MManga manga;
  final ItemType itemType;
  final Source source;
  final Manga? libraryManga;
  const MangaHomeImageCardListTile({
    super.key,
    required this.manga,
    required this.source,
    required this.itemType,
    this.libraryManga,
  });

  @override
  ConsumerState<MangaHomeImageCardListTile> createState() =>
      _MangaHomeImageCardListTileState();
}

class _MangaHomeImageCardListTileState
    extends ConsumerState<MangaHomeImageCardListTile> {
  @override
  Widget build(BuildContext context) {
    return MangaImageCardListTileWidget(
      getMangaDetail: widget.manga,
      source: widget.source,
      itemType: widget.itemType,
      libraryManga: widget.libraryManga,
    );
  }
}
