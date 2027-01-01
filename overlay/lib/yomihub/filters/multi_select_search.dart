import 'package:mangayomi/eval/model/m_manga.dart';
import 'package:mangayomi/eval/model/m_pages.dart';
import 'package:yomihub_plugin_filters/yomihub_plugin_filters.dart';

export 'package:yomihub_plugin_filters/yomihub_plugin_filters.dart'
    show
        kYomiMultiMaxVariants,
        yomiSelectMultiAllowed,
        yomiSelectIsAll,
        yomiSelectChosen,
        yomiSelectToggle,
        yomiExpandMultiSelect;

/// Gộp kết quả nhiều lượt tìm, bỏ trùng theo link (hoặc tên khi thiếu link).
MPages yomiMergePages(List<MPages?> pages) =>
    yomiMergeResultPages<MPages, MManga>(
      pages,
      itemsOf: (p) => p.list,
      hasNextOf: (p) => p.hasNextPage,
      keyOf: (m) => (m.link?.isNotEmpty ?? false) ? m.link! : '${m.name}',
      buildPage: (list, hasNext) => MPages(list: list, hasNextPage: hasNext),
    );

/// Chạy [run] cho từng bản bộ lọc và gộp; lỗi của một lượt được ghi nhật ký,
/// chỉ ném lỗi khi mọi lượt đều lỗi.
Future<MPages?> yomiSearchMulti(
  List<dynamic> filters,
  Future<MPages?> Function(List<dynamic> filters) run, {
  String sourceName = '',
}) => yomiSearchMultiGeneric<MPages>(
  filters,
  run,
  merge: yomiMergePages,
  sourceName: sourceName,
);
