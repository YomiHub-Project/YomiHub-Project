import 'filter_models.dart';
import 'filters_core_host.dart';

/// YomiHub 0.6.1 (yêu cầu chủ dự án 19/11/2026 17:29): mọi mục lựa chọn trong
/// bộ lọc là ô chọn và chọn được NHIỀU ô cùng lúc.
///
/// Giao thức tiện ích (Mihon/Aniyomi `Filter.Select`, Mangayomi `SelectFilter`,
/// Kotatsu, LNReader `Picker`, Aidoku `Select`) chỉ nhận MỘT chỉ số. Khi người
/// dùng chọn nhiều ô của một SelectFilter, YomiHub tìm lần lượt với từng ô
/// (tối đa [kYomiMultiMaxVariants] lượt) rồi gộp kết quả, bỏ trùng theo link –
/// tức phép "HOẶC" giữa các ô đã chọn. Nhóm ô chọn/ba trạng thái (Group) vốn đã
/// chọn nhiều ở phía tiện ích nên không cần tách.

/// Số lượt tìm tối đa cho một trang khi chọn nhiều.
const int kYomiMultiMaxVariants = 6;

final RegExp _sortLike = RegExp(
  r'(sort|order|ordenar|orden|ordenação|ordenacao|classificar|trier|tri |'
  r'sắp xếp|sap xep|xếp theo|thứ tự|sırala|sortieren|ordina|сортиров|порядок|'
  r'urutkan|urutan|เรียงตาม|เรียงลำดับ|並べ|並び|ソート|表示順|排序|排列|정렬|'
  r'search (by|type|mode|in)|tìm theo|tìm kiếm theo|kiểu tìm|cách tìm|'
  r'buscar por|pesquisar por|rechercher par|поиск по|검색 기준|ค้นหาตาม)',
  caseSensitive: false,
);

const Set<String> _singleSelectTypes = {
  'sort',
  'order',
  'orderby',
  'sortby',
  'ir_sort',
  'searchby',
  'search_by',
  'searchtype',
  'search_type',
};

final RegExp _allLike = RegExp(
  r'^\s*(all|any|none|default|tất cả|tat ca|mọi|bất kỳ|todos?|todas?|tous|toutes|alle|tutti|全部|すべて|전체|все|hepsi|semua|ทั้งหมด|-+|—|\*)\s*$',
  caseSensitive: false,
);

String _label(dynamic o) {
  try {
    return '${o.name}';
  } catch (_) {
    return '$o';
  }
}

/// Bộ lọc kiểu sắp xếp / "tìm theo" chỉ chọn một (gộp kết quả vô nghĩa).
bool yomiSelectMultiAllowed(SelectFilter f) {
  if (f.values.length <= 2) return false;
  final typeKey = (f.type ?? '').trim().toLowerCase();
  if (typeKey.isNotEmpty && _singleSelectTypes.contains(typeKey)) return false;
  return !_sortLike.hasMatch(f.name);
}

/// Ô [i] là lựa chọn "Tất cả / Mặc định".
bool yomiSelectIsAll(SelectFilter f, int i) =>
    i >= 0 && i < f.values.length && _allLike.hasMatch(_label(f.values[i]));

/// Các ô đang chọn (luôn ≥ 1 phần tử).
List<int> yomiSelectChosen(SelectFilter f) {
  final n = f.values.length;
  final out = f.multi.where((i) => i >= 0 && i < n).toSet().toList()..sort();
  if (out.length > 1) return out;
  final s = (f.state >= 0 && f.state < n) ? f.state : 0;
  return [s];
}

/// Bấm ô [i]: chọn nhiều nếu được phép, nếu không thì chọn một.
/// Trả về true nếu có thay đổi.
bool yomiSelectToggle(SelectFilter f, int i) {
  final n = f.values.length;
  if (i < 0 || i >= n) return false;
  final before = '${f.state}|${f.multi}';
  if (!yomiSelectMultiAllowed(f)) {
    f.multi = <int>[];
    f.state = i;
    return before != '${f.state}|${f.multi}';
  }
  final cur = yomiSelectChosen(f).toSet();
  if (yomiSelectIsAll(f, i)) {
    cur
      ..clear()
      ..add(i);
  } else if (cur.contains(i)) {
    cur.remove(i);
  } else {
    cur.removeWhere((k) => yomiSelectIsAll(f, k));
    cur.add(i);
  }
  if (cur.isEmpty) {
    // bỏ hết → quay về ô "Tất cả" nếu có, không thì ô đầu
    var d = 0;
    for (var k = 0; k < n; k++) {
      if (yomiSelectIsAll(f, k)) {
        d = k;
        break;
      }
    }
    cur.add(d);
  }
  final list = cur.toList()..sort();
  f.state = list.first;
  f.multi = list.length > 1 ? list : <int>[];
  return before != '${f.state}|${f.multi}';
}

/// Tách danh sách bộ lọc có SelectFilter chọn nhiều thành các bản chọn một.
/// Trả về `[filters]` khi không có chọn nhiều.
List<List<int>> _multiSelectPaths(List<dynamic> items, [List<int> prefix = const []]) {
  final paths = <List<int>>[];
  for (var i = 0; i < items.length; i++) {
    final f = items[i];
    final path = [...prefix, i];
    if (f is SelectFilter && f.multi.length >= 2) {
      paths.add(path);
    } else if (f is GroupFilter) {
      paths.addAll(_multiSelectPaths(f.state, path));
    }
  }
  return paths;
}

SelectFilter? _selectAtPath(List<dynamic> root, List<int> path) {
  dynamic cur = root;
  for (final idx in path) {
    if (cur is List) {
      if (idx < 0 || idx >= cur.length) return null;
      cur = cur[idx];
    } else if (cur is GroupFilter) {
      if (idx < 0 || idx >= cur.state.length) return null;
      cur = cur.state[idx];
    } else {
      return null;
    }
  }
  return cur is SelectFilter ? cur : null;
}

void _clearAllMulti(List<dynamic> items) {
  for (final f in items) {
    if (f is SelectFilter) {
      f.multi = <int>[];
    } else if (f is GroupFilter) {
      _clearAllMulti(f.state);
    }
  }
}

List<List<dynamic>> yomiExpandMultiSelect(List<dynamic> filters) {
  List<List<dynamic>> variants = [filters];
  for (final path in _multiSelectPaths(filters)) {
    final f = _selectAtPath(filters, path);
    if (f == null || f.multi.length < 2) continue;
    final chosen = yomiSelectChosen(f);
    final next = <List<dynamic>>[];
    for (final v in variants) {
      for (final c in chosen) {
        if (next.length >= kYomiMultiMaxVariants) break;
        final copy = _copy(v);
        final sf = _selectAtPath(copy, path);
        if (sf == null) continue;
        sf.state = c;
        sf.multi = <int>[];
        next.add(copy);
      }
    }
    if (next.isNotEmpty) variants = next;
  }
  if (variants.length > 1) {
    // các SelectFilter chọn nhiều còn lại (khi đã chạm trần) → chỉ ô đầu
    for (final v in variants) {
      _clearAllMulti(v);
    }
  }
  return variants;
}

List<dynamic> _copy(List<dynamic> filters) =>
    FilterList.fromJson(FilterList(filters).toJson()).filters;

/// Gộp kết quả nhiều lượt tìm bằng hàm trích trường/dựng trang từ host,
/// bỏ trùng theo khóa trả về bởi [keyOf].
P yomiMergeResultPages<P, T>(
  List<P?> pages, {
  required List<T> Function(P page) itemsOf,
  required bool Function(P page) hasNextOf,
  required String Function(T item) keyOf,
  required P Function(List<T> items, bool hasNextPage) buildPage,
}) {
  final seen = <String>{};
  final list = <T>[];
  var hasNext = false;
  for (final p in pages) {
    if (p == null) continue;
    hasNext = hasNext || hasNextOf(p);
    for (final m in itemsOf(p)) {
      final key = keyOf(m);
      if (seen.add(key)) list.add(m);
    }
  }
  return buildPage(list, hasNext);
}

/// Chạy [run] cho từng bản bộ lọc và gộp; lỗi của một lượt được ghi nhật ký
/// qua [FiltersCoreHostRegistry], chỉ ném lỗi khi mọi lượt đều lỗi.
Future<P?> yomiSearchMultiGeneric<P>(
  List<dynamic> filters,
  Future<P?> Function(List<dynamic> filters) run, {
  required P Function(List<P?> pages) merge,
  String sourceName = '',
}) async {
  final variants = yomiExpandMultiSelect(filters);
  if (variants.length <= 1) return run(variants.first);
  Object? lastErr;
  final results = await Future.wait(
    variants.map((v) async {
      try {
        return await run(v);
      } catch (e) {
        lastErr = e;
        FiltersCoreHostRegistry.current.logWarningOnce(
          'multi_sel:$sourceName:$e',
          '[Bộ lọc] Chọn nhiều – một lượt tìm của "$sourceName" lỗi: $e',
        );
        return null;
      }
    }),
  );
  if (results.every((r) => r == null) && lastErr != null) throw lastErr!;
  return merge(results);
}
