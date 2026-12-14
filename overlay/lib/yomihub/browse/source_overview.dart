// YomiHub 0.7.2 – sheet "Mẫu Extension" (chủ dự án 14/12/2026):
// trang đầu của một tiện ích = thanh "Bộ lọc" · hàng ngang "Phổ Biến" + "Xem thêm →"
// · hàng ngang "Mới Nhất" + "Xem thêm →". "Xem thêm" mở danh sách đầy đủ như cũ
// (MangaHomeScreen). Tiện ích không hỗ trợ Mới Nhất: chỉ hàng Phổ Biến.
// Tắt trong Cài đặt › Giao diện › "Bố cục Thư viện & Tiện ích theo mẫu mới".
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:mangayomi/eval/model/m_manga.dart';
import 'package:mangayomi/eval/model/m_pages.dart';
import 'package:mangayomi/models/source.dart';
import 'package:mangayomi/modules/widgets/manga_image_card_widget.dart';
import 'package:mangayomi/services/get_latest_updates.dart';
import 'package:mangayomi/services/get_popular.dart';
import 'package:mangayomi/services/supports_latest.dart';
import 'package:mangayomi/utils/platform_utils.dart';
import 'package:mangayomi/yomihub/i18n/yomi_tr.dart';
import 'package:mangayomi/yomihub/library/library_template.dart';

class YhSourceOverviewScreen extends ConsumerWidget {
  const YhSourceOverviewScreen({super.key, required this.source});
  final Source source;

  void _full(BuildContext context, {bool latest = false, bool filter = false}) {
    context.push('/mangaHomeFull', extra: (source, latest, filter));
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final latestOk = ref.watch(supportsLatestProvider(source: source));
    return Scaffold(
      appBar: AppBar(
        title: Text(source.name ?? ''),
        actions: [
          IconButton(
            tooltip: tr('Tìm kiếm'),
            icon: const Icon(Icons.search),
            onPressed: () => context.push(
              '/mangaHomeGenre',
              extra: (source, ''),
            ),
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
          children: [
            YhFilterBar(onFilter: () => _full(context, filter: true)),
            const SizedBox(height: 4),
            _SourceRow(
              title: tr('Phổ Biến'),
              source: source,
              pages: ref.watch(getPopularProvider(source: source, page: 1)),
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

class _SourceRow extends StatelessWidget {
  const _SourceRow({
    required this.title,
    required this.source,
    required this.pages,
    required this.onMore,
    this.autofocusFirst = false,
  });
  final String title;
  final Source source;
  final AsyncValue<MPages?> pages;
  final VoidCallback onMore;
  final bool autofocusFirst;

  static const double cardW = 112;
  static const double rowH = 214;

  @override
  Widget build(BuildContext context) {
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
