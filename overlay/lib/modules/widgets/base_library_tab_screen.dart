import 'package:mangayomi/yomihub/ui/yh_tabs.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mangayomi/models/manga.dart';
import 'package:mangayomi/modules/main_view/providers/tv_mode_provider.dart';
import 'package:mangayomi/modules/library/widgets/search_text_form_field.dart';
import 'package:mangayomi/modules/more/settings/reader/providers/reader_state_provider.dart';
import 'package:mangayomi/modules/widgets/tv_pill.dart';
import 'package:mangayomi/providers/l10n_providers.dart';
import 'package:mangayomi/utils/platform_utils.dart';
import 'package:mangayomi/utils/item_type_filters.dart';
import 'package:mangayomi/utils/item_type_localization.dart';

abstract class BaseLibraryTabScreenState<T extends ConsumerStatefulWidget>
    extends ConsumerState<T>
    with TickerProviderStateMixin {
  final textEditingController = TextEditingController();
  final FocusNode _searchButtonFocusNode = FocusNode(
    debugLabel: 'tabSearchButton',
  );
  late TabController tabController;
  late List<ItemType> visibleTabTypes;
  late final List<String> hideItems;
  bool isSearch = false;

  /// Screen-specific title
  String get title;

  /// Build the content of each tab
  Widget buildTab(ItemType type);

  /// Optional extra actions (refresh, delete, etc.)
  List<Widget> buildExtraActions(BuildContext context) => [];

  /// Optional custom Tab widget (Updates needs this)
  Widget buildTabLabel(ItemType type, String label) {
    return Tab(text: label);
  }

  @override
  void initState() {
    super.initState();
    hideItems = ref.read(hideItemsStateProvider);

    visibleTabTypes = hiddenItemTypes(hideItems);

    // Anime-only layout: only the anime tab (hides manga/novel in History,
    // Updates, and any other screen built on this base).
    if (ref.read(animeOnlyTvModeProvider)) {
      visibleTabTypes = visibleTabTypes
          .where((t) => t == ItemType.anime)
          .toList();
    }

    final first = visibleTabTypes.indexOf(initialItemType ?? ItemType.manga);
    tabController = TabController(
      length: visibleTabTypes.length,
      initialIndex: first < 0 ? 0 : first,
      vsync: this,
    );

    tabController.addListener(() {
      onTabChanged(visibleTabTypes[tabController.index]);
      setState(() {
        textEditingController.clear();
        isSearch = false;
      });
    });
  }

  /// The tab to open with; the first one when null or hidden.
  ItemType? get initialItemType => null;

  /// Called whenever the active tab type changes.
  void onTabChanged(ItemType type) {}

  @override
  void dispose() {
    _searchButtonFocusNode.dispose();
    tabController.dispose();
    textEditingController.dispose();
    super.dispose();
  }

  void _closeSearch({bool restoreFocus = true}) {
    if (!isSearch) return;
    // Release focus before removing the search field so FocusManager does not
    // fall through to the next AppBar action (e.g. "Xoá tất cả" in History).
    FocusManager.instance.primaryFocus?.unfocus();
    setState(() => isSearch = false);
    textEditingController.clear();
    if (restoreFocus) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted && !isSearch && _searchButtonFocusNode.canRequestFocus) {
          _searchButtonFocusNode.requestFocus();
        }
      });
    }
  }

  ItemType getCurrentItemType() => visibleTabTypes[tabController.index];

  /// Accent focus tint for a top-bar action icon on Android TV so the focused
  /// icon is clearly visible on a remote; `null` (default) off-TV. Subclasses
  /// use this for the icons they add in [buildExtraActions].
  Color? tvIconFocusColor(BuildContext context) => isTv
      ? Theme.of(context).colorScheme.primary.withValues(alpha: 0.4)
      : null;

  /// The tab switcher below the title: TV-home style pills on Android TV, the
  /// classic underline [TabBar] elsewhere. On TV a single visible tab (e.g.
  /// anime-only mode) needs no switcher at all.
  PreferredSizeWidget? _buildTabSwitcher(BuildContext context) {
    final l10n = l10nLocalizations(context)!;
    if (isTv) {
      if (visibleTabTypes.length < 2) return null;
      return PreferredSize(
        preferredSize: const Size.fromHeight(48),
        child: AnimatedBuilder(
          animation: tabController,
          builder: (context, _) => Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: Center(
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  for (var i = 0; i < visibleTabTypes.length; i++) ...[
                    if (i > 0) const SizedBox(width: 8),
                    TvPill(
                      label: visibleTabTypes[i].localized(l10n),
                      selected: tabController.index == i,
                      onTap: () {
                        tabController.animateTo(i);
                        onTabChanged(visibleTabTypes[i]);
                      },
                    ),
                  ],
                ],
              ),
            ),
          ),
        ),
      );
    }
    final scroll = yhTabsScroll(context, visibleTabTypes.length);
    return TabBar(
      controller: tabController,
      isScrollable: scroll,
      tabAlignment: scroll ? TabAlignment.center : null,
      indicatorSize: TabBarIndicatorSize.tab,
      onTap: (i) => onTabChanged(visibleTabTypes[i]),
      tabs: visibleTabTypes.map((type) {
        return buildTabLabel(type, type.localized(l10n));
      }).toList(),
    );
  }

  @override
  Widget build(BuildContext context) {
    // 0.7.4: Back closes the search first; it used to leave the app.
    return PopScope(
      canPop: !isSearch,
      onPopInvokedWithResult: (didPop, _) {
        if (didPop || !isSearch) return;
        _closeSearch();
      },
      child: _buildScreen(context),
    );
  }

  Widget _buildScreen(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        elevation: 0,
        backgroundColor: Colors.transparent,
        title: isSearch
            ? null
            : Text(title, style: TextStyle(color: Theme.of(context).hintColor)),
        actions: [
          isSearch
              ? SeachFormTextField(
                  controller: textEditingController,
                  onChanged: (_) => setState(() {}),
                  onSuffixPressed: () {
                    textEditingController.clear();
                    setState(() {});
                  },
                  onPressed: _closeSearch,
                )
              : IconButton(
                  focusNode: _searchButtonFocusNode,
                  splashRadius: 20,
                  focusColor: tvIconFocusColor(context),
                  onPressed: () => setState(() => isSearch = true),
                  icon: Icon(Icons.search, color: Theme.of(context).hintColor),
                ),
          ...buildExtraActions(context),
        ],
        bottom: _buildTabSwitcher(context),
      ),
      body: TabBarView(
        controller: tabController,
        children: visibleTabTypes.map(buildTab).toList(),
      ),
    );
  }
}
