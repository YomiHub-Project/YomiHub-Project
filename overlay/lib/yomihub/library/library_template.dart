// YomiHub 0.7.2 – bố cục theo sheet "Mẫu Thư Viện" và "Mẫu Extension"
// (chủ dự án chốt 14/12/2026 15:49: mặc định cho cả 3 kiểu giao diện, có công
// tắc về bố cục cũ trong Cài đặt › Giao diện; hàng Lịch sử theo từng thư viện).
//
// Mẫu Thư Viện (trên → dưới): thanh "Bộ lọc" · hàng ngang "Lịch sử" + "Xem thêm →"
// · đường kẻ · hàng "Danh mục" dạng nút bo tròn cuộn ngang + "Xem thêm →" · hàng bìa
// cuộn ngang của danh mục đang chọn (0.7.5; "Xem thêm" mở lưới đầy đủ).
// Mẫu Extension: xem yomihub/browse/source_overview.dart.
import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:mangayomi/models/chapter.dart';
import 'package:mangayomi/models/history.dart';
import 'package:mangayomi/models/manga.dart';
import 'package:mangayomi/modules/history/providers/isar_providers.dart';
import 'package:mangayomi/modules/library/providers/library_state_provider.dart';
import 'package:mangayomi/modules/library/widgets/library_entry_utils.dart';
import 'package:mangayomi/modules/library/widgets/library_settings_sheet.dart';
import 'package:mangayomi/modules/widgets/cover_view_widget.dart';
import 'package:mangayomi/providers/l10n_providers.dart';
import 'package:mangayomi/repositories/chapter_repository.dart';
import 'package:mangayomi/repositories/manga_repository.dart';
import 'package:mangayomi/utils/extensions/chapter_extensions.dart';
import 'package:mangayomi/utils/platform_utils.dart';
import 'package:mangayomi/yomihub/history/history_rows.dart';
import 'package:mangayomi/yomihub/i18n/yomi_tr.dart';
import 'package:mangayomi/yomihub/prefs/yomi_prefs.dart';

/// Công tắc "Bố cục Thư viện & Tiện ích: Mẫu mới / Cũ" (mặc định: Mẫu mới).
class YhTemplateLayout {
  YhTemplateLayout._();
  static const key = 'templateLayout072';
  static bool get enabled => YomiPrefs.get<bool>(key, true);
  static set enabled(bool v) {
    YomiPrefs.set(key, v);
    YomiPrefs.changes.value++;
  }
}

class YhTemplateLayoutTile extends StatefulWidget {
  const YhTemplateLayoutTile({super.key});
  @override
  State<YhTemplateLayoutTile> createState() => _YhTemplateLayoutTileState();
}

class _YhTemplateLayoutTileState extends State<YhTemplateLayoutTile> {
  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<int>(
      valueListenable: YomiPrefs.changes,
      builder: (context, _, _) {
        final on = YhTemplateLayout.enabled;
        return SwitchListTile(
          secondary: const Icon(Icons.view_agenda_outlined),
          title: Text(tr('Bố cục Thư viện & Tiện ích theo mẫu mới')),
          subtitle: Text(
            on
                ? tr('Lịch sử · Danh mục · lưới bìa; tiện ích: Phổ Biến / Mới Nhất')
                : tr('Đang dùng bố cục cũ'),
          ),
          value: on,
          onChanged: (v) => setState(() => YhTemplateLayout.enabled = v),
        );
      },
    );
  }
}

/// 0.7.4: bề rộng thẻ của hàng ngang theo "Kích thước lưới" của thư viện
/// ([gridSize] cột trên bề ngang [width]); 0 hoặc null = [fallback].
double yhRowCardWidth(double width, int? gridSize, {required double fallback}) {
  if (gridSize == null || gridSize <= 0) return fallback;
  // Lề hai bên 12, khoảng cách giữa các thẻ 10.
  final w = (width - 24 - 10 * (gridSize - 1)) / gridSize;
  return w.clamp(64.0, 260.0);
}

/// Bề rộng thẻ mặc định của các hàng ngang (Kích thước lưới = Mặc định).
double yhDefaultCardWidth(double width) => width >= 600 ? 140 : 112;

/// 0.7.5 (F-11): Khoá danh mục ổn định, tránh trùng id số với 'all'/'uncat'.
String yhLibraryCategoryKey({
  int? categoryId,
  bool withoutCategories = false,
}) => withoutCategories
    ? 'uncat'
    : (categoryId != null ? 'c$categoryId' : 'all');

/// 0.7.5 (F-11): Khoá PageStorage cho ListView dọc của Mẫu Thư Viện.
/// Chỉ theo [itemType] để không remount/nhấp nháy [YhHistoryStrip] khi đổi tab.
String yhLibraryTemplateVerticalKey(ItemType itemType) =>
    'yh_lib_tpl_v_${itemType.name}';

/// 0.7.5 (F-11): Khoá PageStorage cho dải bìa Lịch sử ngang.
String yhLibraryHistoryKey(ItemType itemType) =>
    'yh_lib_hist_${itemType.name}';

/// 0.7.5 (F-11): Khoá PageStorage cho dải bìa ngang của từng danh mục.
String yhLibraryStripKey(
  ItemType itemType, {
  int? categoryId,
  bool withoutCategories = false,
}) =>
    'yh_lib_h_${itemType.name}_${yhLibraryCategoryKey(categoryId: categoryId, withoutCategories: withoutCategories)}';

/// 0.7.5 (F-11): Khoá PageStorage cho lưới/danh sách dọc của từng danh mục.
String yhLibraryVerticalKey(
  ItemType itemType, {
  int? categoryId,
  bool withoutCategories = false,
  bool isList = false,
}) =>
    'yh_lib_${isList ? 'list' : 'v'}_${itemType.name}_${yhLibraryCategoryKey(categoryId: categoryId, withoutCategories: withoutCategories)}';

/// 0.7.5: thanh trượt "Kích thước lưới" mở ngay trong bố cục mẫu.
Future<void> yhShowGridSizeSheet(BuildContext context, ItemType itemType) =>
    showModalBottomSheet<void>(
      context: context,
      useRootNavigator: true, // không để thanh điều hướng nổi che thanh trượt
      builder: (_) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 16),
          child: LibraryGridSizeSlider(itemType: itemType),
        ),
      ),
    );

/// Hàng "Danh mục" của mẫu: các nút cuộn ngang bên trái, "Kích thước lưới" và
/// "Xem thêm →" (hoặc "Thu gọn") đứng yên bên phải nên không bao giờ bị đẩy mất.
class YhCategoryRow extends StatelessWidget {
  const YhCategoryRow({
    super.key,
    required this.chips,
    required this.itemType,
    required this.expanded,
    required this.onToggle,
  });
  final Widget chips;
  final ItemType itemType;
  final bool expanded;
  final VoidCallback onToggle;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final compactMore =
            constraints.maxWidth < 360 &&
            MediaQuery.textScalerOf(context).scale(14.0) >= 19.0;
        final moreLabel = expanded ? tr('Thu gọn') : tr('Xem thêm');
        return Row(
          children: [
            Expanded(child: chips),
            IconButton(
              key: const ValueKey('yh_library_grid_size'),
              tooltip: context.l10n.grid_size,
              visualDensity: VisualDensity.compact,
              icon: const Icon(
                Icons.photo_size_select_large_outlined,
                size: 20,
              ),
              onPressed: () => yhShowGridSizeSheet(context, itemType),
            ),
            if (compactMore)
              IconButton(
                key: const ValueKey('yh_library_more'),
                tooltip: moreLabel,
                visualDensity: VisualDensity.compact,
                icon: Icon(
                  expanded ? Icons.expand_less : Icons.arrow_forward,
                  size: 20,
                ),
                onPressed: onToggle,
              )
            else
              ConstrainedBox(
                constraints: BoxConstraints(
                  maxWidth: constraints.maxWidth * 0.45,
                ),
                child: TextButton(
                  key: const ValueKey('yh_library_more'),
                  onPressed: onToggle,
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Flexible(
                        child: Text(
                          moreLabel,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      const SizedBox(width: 2),
                      Icon(
                        expanded ? Icons.expand_less : Icons.arrow_forward,
                        size: 16,
                      ),
                    ],
                  ),
                ),
              ),
            const SizedBox(width: 4),
          ],
        );
      },
    );
  }
}

// ---------------------------------------------------------------------------
// Tiêu đề một hàng: "Lịch sử" ............ "Xem thêm →"
// ---------------------------------------------------------------------------
class YhRowHeader extends StatelessWidget {
  const YhRowHeader({super.key, required this.title, this.onMore, this.trailing});
  final String title;
  final VoidCallback? onMore;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;
    return Padding(
      padding: const EdgeInsets.fromLTRB(14, 8, 6, 2),
      child: Row(
        children: [
          Expanded(
            child: Text(
              title,
              style: t.titleMedium?.copyWith(fontWeight: FontWeight.w700),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ),
          if (trailing != null) trailing!,
          if (onMore != null)
            TextButton(
              onPressed: onMore,
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(tr('Xem thêm')),
                  const SizedBox(width: 2),
                  const Icon(Icons.arrow_forward, size: 16),
                ],
              ),
            ),
        ],
      ),
    );
  }
}

/// Thanh "Bộ lọc" đầu Thư viện / tiện ích.
class YhFilterBar extends StatelessWidget {
  const YhFilterBar({
    super.key,
    required this.onFilter,
    this.active = false,
    this.extra = const [],
    this.trailing,
  });
  final VoidCallback onFilter;
  final bool active;
  final List<Widget> extra;

  /// Nút nằm sát mép phải ("Cài Đặt" trong "Mẫu Extension").
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final filterButton = FilledButton.tonalIcon(
      onPressed: onFilter,
      icon: Icon(Icons.filter_list, color: active ? cs.tertiary : null),
      label: Text(tr('Bộ lọc')),
    );
    return Padding(
      padding: const EdgeInsets.fromLTRB(10, 6, 10, 2),
      child: trailing == null
          ? Wrap(
              spacing: 8,
              runSpacing: 4,
              children: [filterButton, ...extra],
            )
          : LayoutBuilder(
              builder: (context, constraints) {
                final scaledLabel = MediaQuery.textScalerOf(context).scale(14.0);
                final stack = constraints.maxWidth < 380 || scaledLabel > 18.0;
                if (stack) {
                  return Wrap(
                    spacing: 8,
                    runSpacing: 4,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children: [filterButton, ...extra, trailing!],
                  );
                }
                return Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Màn hẹp / chữ to: xuống dòng thay vì tràn ra ngoài.
                    Expanded(
                      child: Wrap(
                        spacing: 8,
                        runSpacing: 4,
                        children: [filterButton, ...extra],
                      ),
                    ),
                    const SizedBox(width: 8),
                    trailing!,
                  ],
                );
              },
            ),
    );
  }
}

// ---------------------------------------------------------------------------
// Hàng "Lịch sử" theo từng thư viện
// ---------------------------------------------------------------------------
class YhHistoryStrip extends ConsumerStatefulWidget {
  const YhHistoryStrip({super.key, required this.itemType, this.limit = 20});
  final ItemType itemType;
  final int limit;

  static const double coverW = 92;
  static const double coverH = 138;

  /// Order-sensitive signature across every [History] row `(id, chapterId, date)`
  /// so middle-item updates are never missed.
  static String computeHistorySignature(
    ItemType itemType,
    int limit,
    List<History> all,
  ) {
    if (all.isEmpty) return '${itemType.index}:$limit:0';
    var hash = Object.hash(itemType.index, limit, all.length);
    for (final e in all) {
      hash = Object.hash(hash, e.id, e.chapterId, e.date);
    }
    return '${itemType.index}:$limit:${all.length}:$hash';
  }

  @override
  ConsumerState<YhHistoryStrip> createState() => _YhHistoryStripState();
}

class _YhHistoryStripState extends ConsumerState<YhHistoryStrip> {
  String _lastSig = '';
  int _resolveSeq = 0;
  List<YhHistoryRow> _rows = const [];

  String _signature(List<History> all) =>
      YhHistoryStrip.computeHistorySignature(widget.itemType, widget.limit, all);

  Future<void> _resolveRows(List<History> all, String sig) async {
    final seq = ++_resolveSeq;
    final headCount = widget.limit * 4;
    final recent = [...all]
      ..sort((a, b) => (yhHistoryMillis(b.date) ?? 0).compareTo(yhHistoryMillis(a.date) ?? 0));
    final head = recent.take(headCount).toList();
    if (head.isEmpty) {
      if (mounted && seq == _resolveSeq && _rows.isNotEmpty) {
        setState(() => _rows = const []);
      }
      return;
    }
    final chIds = head.map((e) => e.chapterId).whereType<int>().toSet().toList();
    final chapters = chIds.isEmpty
        ? const <Chapter?>[]
        : await chapterRepository.getAllByIdsAsync(chIds);
    if (!mounted || seq != _resolveSeq) return;
    final chapterById = {
      for (final c in chapters)
        if (c != null && c.id != null) c.id!: c,
    };
    final mIds = <int>{
      for (final c in chapterById.values)
        if (c.mangaId != null) c.mangaId!,
      for (final e in head)
        if (e.mangaId != null) e.mangaId!,
    }.toList();
    final mangas = mIds.isEmpty
        ? const <Manga?>[]
        : await mangaRepository.getAllByIdsAsync(mIds);
    if (!mounted || seq != _resolveSeq) return;
    final mangaById = {
      for (final m in mangas)
        if (m != null && m.id != null) m.id!: m,
    };
    final resolved = yhLatestPerManga(
      yhBuildHistoryRows(
        entries: head,
        mangaById: mangaById,
        chapterById: chapterById,
        itemType: widget.itemType,
      ),
    ).take(widget.limit).toList();
    if (!mounted || seq != _resolveSeq) return;
    setState(() {
      _lastSig = sig;
      _rows = resolved;
    });
  }

  @override
  Widget build(BuildContext context) {
    final history = ref.watch(
      getAllHistoryStreamProvider(itemType: widget.itemType, search: ''),
    );
    final title = widget.itemType == ItemType.anime ? tr('Lịch Sử Xem') : tr('Lịch Sử Đọc');
    return history.when(
      loading: () => const SizedBox.shrink(),
      error: (_, _) => const SizedBox.shrink(),
      data: (all) {
        final sig = _signature(all);
        if (sig != _lastSig) {
          _lastSig = sig;
          unawaited(_resolveRows(all, sig));
        }
        final rows = _rows;
        if (rows.isEmpty) return const SizedBox.shrink();
        final coverW = yhRowCardWidth(
          MediaQuery.sizeOf(context).width,
          ref.watch(libraryGridSizeStateProvider(itemType: widget.itemType)),
          fallback: yhDefaultCardWidth(MediaQuery.sizeOf(context).width),
        );
        final coverH = coverW * YhHistoryStrip.coverH / YhHistoryStrip.coverW;
        final rawTitleH = 4 + MediaQuery.textScalerOf(context).scale(12.0) * 1.6;
        final titleH = rawTitleH < 26.0 ? 26.0 : rawTitleH;
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            YhRowHeader(
              title: title,
              onMore: () {
                ref.read(activeHistoryItemTypeStateProvider.notifier).set(widget.itemType);
                context.go('/history');
              },
            ),
            SizedBox(
              height: coverH + titleH,
              child: ListView.separated(
                key: PageStorageKey<String>(
                  yhLibraryHistoryKey(widget.itemType),
                ),
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(horizontal: 12),
                itemCount: rows.length,
                separatorBuilder: (_, _) => const SizedBox(width: 10),
                itemBuilder: (context, i) {
                  final r = rows[i];
                  return SizedBox(
                    width: coverW,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        SizedBox(
                          width: coverW,
                          height: coverH,
                          child: Builder(
                            builder: (itemCtx) => CoverViewWidget(
                              autofocus: false,
                              image: resolveCoverImage(r.manga, ref),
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
                              onTap: () {
                                final ch = r.chapter;
                                if (ch != null) {
                                  ch.pushToReaderView(context);
                                } else if (r.manga.id != null) {
                                  context.push('/manga-reader/detail', extra: r.manga.id);
                                }
                              },
                              onLongPress: () => context.push('/manga-reader/detail', extra: r.manga.id),
                              children: const [],
                            ),
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          r.manga.name ?? '',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: Theme.of(context).textTheme.labelMedium,
                        ),
                      ],
                    ),
                  );
                },
              ),
            ),
          ],
        );
      },
    );
  }
}

/// Phần đầu Thư viện theo mẫu: Lịch sử · đường kẻ (nút lọc nằm trên thanh trên cùng).
class YhLibraryTemplateHeader extends StatelessWidget {
  const YhLibraryTemplateHeader({
    super.key,
    required this.itemType,
    required this.onFilter,
    this.filterActive = false,
  });
  final ItemType itemType;
  final VoidCallback onFilter;
  final bool filterActive;

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // 0.7.3 (chủ dự án 15/12): bỏ nút "Bộ lọc" – thanh trên cùng đã có biểu tượng lọc
        // (library_app_bar.dart, mở cùng showLibrarySettingsSheet). onFilter/filterActive giữ để không đổi API.
        YhHistoryStrip(itemType: itemType),
        const Padding(
          padding: EdgeInsets.symmetric(horizontal: 10, vertical: 4),
          child: Divider(height: 1, thickness: 1.2),
        ),
      ],
    );
  }
}

/// Kiểu tab "Danh mục" dạng nút bo tròn (theo mẫu).
class YhChipTabStyle {
  static Decoration indicator(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return BoxDecoration(
      color: cs.primary.withValues(alpha: 0.16),
      borderRadius: BorderRadius.circular(12),
      border: Border.all(color: cs.primary, width: 2),
    );
  }

  static Widget wrap(BuildContext context, Widget tab) {
    final cs = Theme.of(context).colorScheme;
    return Container(
      padding: EdgeInsets.symmetric(horizontal: isTv ? 14 : 10),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: cs.outline.withValues(alpha: 0.55), width: 1.2),
      ),
      child: tab,
    );
  }
}
