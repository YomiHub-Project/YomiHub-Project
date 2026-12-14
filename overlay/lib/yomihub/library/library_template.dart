// YomiHub 0.7.2 – bố cục theo sheet "Mẫu Thư Viện" và "Mẫu Extension"
// (chủ dự án chốt 14/12/2026 15:49: mặc định cho cả 3 kiểu giao diện, có công
// tắc về bố cục cũ trong Cài đặt › Giao diện; hàng Lịch sử theo từng thư viện).
//
// Mẫu Thư Viện (trên → dưới): thanh "Bộ lọc" · hàng ngang "Lịch sử" + "Xem thêm →"
// · đường kẻ · hàng "Danh mục" dạng nút bo tròn cuộn ngang · lưới bìa.
// Mẫu Extension: xem yomihub/browse/source_overview.dart.
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:mangayomi/models/manga.dart';
import 'package:mangayomi/modules/history/providers/isar_providers.dart';
import 'package:mangayomi/modules/library/widgets/library_entry_utils.dart';
import 'package:mangayomi/modules/widgets/cover_view_widget.dart';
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
  static set enabled(bool v) => YomiPrefs.set(key, v);
}

class YhTemplateLayoutTile extends StatefulWidget {
  const YhTemplateLayoutTile({super.key});
  @override
  State<YhTemplateLayoutTile> createState() => _YhTemplateLayoutTileState();
}

class _YhTemplateLayoutTileState extends State<YhTemplateLayoutTile> {
  @override
  Widget build(BuildContext context) {
    final on = YhTemplateLayout.enabled;
    return SwitchListTile(
      secondary: const Icon(Icons.view_agenda_outlined),
      title: Text(tr('Bố cục Thư viện & Tiện ích theo mẫu mới')),
      subtitle: Text(
        on
            ? tr('Bộ lọc · Lịch sử · Danh mục · lưới bìa; tiện ích: Phổ Biến / Mới Nhất')
            : tr('Đang dùng bố cục cũ'),
      ),
      value: on,
      onChanged: (v) => setState(() => YhTemplateLayout.enabled = v),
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
  const YhFilterBar({super.key, required this.onFilter, this.active = false, this.extra = const []});
  final VoidCallback onFilter;
  final bool active;
  final List<Widget> extra;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return Padding(
      padding: const EdgeInsets.fromLTRB(10, 6, 10, 2),
      child: Row(
        children: [
          FilledButton.tonalIcon(
            onPressed: onFilter,
            icon: Icon(Icons.filter_list, color: active ? cs.tertiary : null),
            label: Text(tr('Bộ lọc')),
          ),
          const SizedBox(width: 8),
          ...extra,
        ],
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Hàng "Lịch sử" theo từng thư viện
// ---------------------------------------------------------------------------
class YhHistoryStrip extends ConsumerWidget {
  const YhHistoryStrip({super.key, required this.itemType, this.limit = 20});
  final ItemType itemType;
  final int limit;

  static const double coverW = 92;
  static const double coverH = 138;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final history = ref.watch(
      getAllHistoryStreamProvider(itemType: itemType, search: ''),
    );
    final title = itemType == ItemType.anime ? tr('Lịch Sử Xem') : tr('Lịch Sử Đọc');
    return history.when(
      loading: () => const SizedBox.shrink(),
      error: (_, _) => const SizedBox.shrink(),
      data: (all) {
        // Chỉ tra bộ/chương cho phần đầu danh sách (mới nhất) – rẻ, không chặn UI.
        final recent = [...all]
          ..sort((a, b) => (yhHistoryMillis(b.date) ?? 0).compareTo(yhHistoryMillis(a.date) ?? 0));
        final head = recent.take(limit * 4).toList();
        final chapterById = {
          for (final c in chapterRepository.getAllByIds(head.map((e) => e.chapterId).whereType<int>().toList()))
            if (c != null && c.id != null) c.id!: c,
        };
        final mangaById = {
          for (final m in mangaRepository.getAllByIds(<int>{
            for (final c in chapterById.values)
              if (c.mangaId != null) c.mangaId!,
            for (final e in head)
              if (e.mangaId != null) e.mangaId!,
          }.toList()))
            if (m != null && m.id != null) m.id!: m,
        };
        final rows = yhLatestPerManga(
          yhBuildHistoryRows(
            entries: head,
            mangaById: mangaById,
            chapterById: chapterById,
            itemType: itemType,
          ),
        ).take(limit).toList();
        if (rows.isEmpty) return const SizedBox.shrink();
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            YhRowHeader(
              title: title,
              onMore: () {
                ref.read(activeHistoryItemTypeStateProvider.notifier).set(itemType);
                context.go('/history');
              },
            ),
            SizedBox(
              height: coverH + 26,
              child: ListView.separated(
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
                          child: CoverViewWidget(
                            autofocus: false,
                            image: resolveCoverImage(r.manga, ref),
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

/// Phần đầu Thư viện theo mẫu: Bộ lọc · Lịch sử · đường kẻ.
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
        YhFilterBar(onFilter: onFilter, active: filterActive),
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
