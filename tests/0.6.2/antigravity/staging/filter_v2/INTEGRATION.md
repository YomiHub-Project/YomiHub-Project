# Hướng dẫn tích hợp Bộ lọc mới (`FilterV2Sheet` / "New Filter") vào YomiHub 0.6.2

Tài liệu này mô tả chính xác các tệp đích cần chép và các dòng cần sửa trong `overlay/` khi tích hợp mã nguồn từ `audit/audit-0.6.2/antigravity/staging/filter_v2/`.

---

## 1. Chép tệp nguồn & tệp kiểm thử vào `overlay/`

1. `staging/filter_v2/lib/yomihub/filters/filter_v2_classifier.dart` → `overlay/lib/yomihub/filters/filter_v2_classifier.dart`
2. `staging/filter_v2/lib/yomihub/filters/filter_v2_sheet.dart` → `overlay/lib/yomihub/filters/filter_v2_sheet.dart`
3. `staging/filter_v2/test/yh_062_filter_v2_classifier_test.dart` → `overlay/test/yh_062_filter_v2_classifier_test.dart`
4. Gộp toàn bộ khóa trong `staging/filter_v2/i18n_filter_v2.json` vào 18 tệp `overlay/assets/yomihub_i18n/*.json` (`ar, as, de, en, es, es_419, fr, hi, id, it, ja, ko, pt, pt_BR, ru, th, tr, zh`).

---

## 2. Công tắc "Bộ lọc mới / Bộ lọc cũ" trong Cài đặt › Giao Diện

### 2.1. Lưu tùy chọn trong `overlay/lib/yomihub/prefs/yomi_prefs.dart`
Thêm khóa và getter/setter vào cuối lớp `YomiPrefs` (sau dòng 80 của `overlay/lib/yomihub/prefs/yomi_prefs.dart`) để tự động đi kèm sao lưu/khôi phục (`YomiPrefs.dump()` / `restore()`) và phát sự kiện `YomiPrefs.changes`:

```dart
  // ───────── Bộ lọc tiện ích (0.6.2) ─────────
  static const newFilterKey = 'useNewFilter';

  /// true = "Bộ lọc mới" (FilterV2Sheet 9 nhóm thẻ), false = "Bộ lọc cũ".
  static bool get useNewFilter => get(newFilterKey, true);
  static set useNewFilter(bool v) => set(newFilterKey, v);
```

*(Có thể đặt mặc định `true` hoặc `false` tùy quyết định phát hành.)*

### 2.2. Thêm widget công tắc `YomiFilterStyleTile` trong `overlay/lib/yomihub/ui/ui_style.dart`
Thêm ngay sau `YomiUiStyleTile` (sau dòng 88 của `overlay/lib/yomihub/ui/ui_style.dart`):

```dart
/// Settings › Appearance: "Giao diện bộ lọc: Bộ lọc mới / Bộ lọc cũ".
class YomiFilterStyleTile extends StatelessWidget {
  const YomiFilterStyleTile({super.key});

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<int>(
      valueListenable: YomiPrefs.changes,
      builder: (context, _, _) {
        final isNew = YomiPrefs.useNewFilter;
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            ListTile(
              leading: const Icon(Icons.filter_list_rounded),
              title: Text(tr('Giao diện bộ lọc')),
              subtitle: Text(
                isNew
                    ? tr('Bộ lọc mới – gom thành 9 nhóm thẻ gập/mở (Sắp Xếp, Tình Trạng, Thể Loại…), toàn bộ dạng ô chọn')
                    : tr('Bộ lọc cũ – danh sách bộ lọc mặc định theo từng kiểu tiện ích'),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
              child: SegmentedButton<bool>(
                key: const ValueKey('yomiFilterStyleSwitch'),
                showSelectedIcon: false,
                segments: [
                  ButtonSegment(
                    value: false,
                    icon: const Icon(Icons.view_list_outlined),
                    label: Text(tr('Bộ lọc cũ')),
                  ),
                  ButtonSegment(
                    value: true,
                    icon: const Icon(Icons.dashboard_outlined),
                    label: Text(tr('Bộ lọc mới')),
                  ),
                ],
                selected: {isNew},
                onSelectionChanged: (s) => YomiPrefs.useNewFilter = s.first,
              ),
            ),
          ],
        );
      },
    );
  }
}
```

### 2.3. Gắn vào `overlay/lib/modules/more/settings/appearance/appearance_screen.dart`
Tại `SettingsSection(title: l10n.appearance, children: [...])` (dòng 105–112 của `appearance_screen.dart`), thêm `const YomiFilterStyleTile(),` ngay sau `const YomiUiStyleTile(),` (dòng 109):

```dart
            SettingsSection(
              title: l10n.appearance,
              children: [
                // YomiHub 0.5.6: Cũ (YomiHub) / Mới (Mangayomi)
                const YomiUiStyleTile(),
                // YomiHub 0.6.2: Bộ lọc mới / Bộ lọc cũ
                const YomiFilterStyleTile(),
                // YomiHub 0.1.5
                const LiquidGlassSettings(),
```

---

## 3. Chỗ gắn vào `YomiFilterSheet` và `FilterWidget`

### 3.1. Gắn `FilterV2Sheet` vào `overlay/lib/yomihub/filters/filter_sheet.dart`
`MangaHomeScreen` (`overlay/lib/modules/manga/home/manga_home_screen.dart`, dòng 735–772) mở `YomiFilterSheet` bên trong `showModalBottomSheet` và truyền đủ các callback: `filters`, `loading`, `loadError`, `onLoadFilter`, `onReset`, `onChanged`, `onFilter`.

Trong `overlay/lib/yomihub/filters/filter_sheet.dart`:
1. Thêm import đầu tệp:
   ```dart
   import 'package:mangayomi/yomihub/filters/filter_v2_sheet.dart';
   import 'package:mangayomi/yomihub/prefs/yomi_prefs.dart';
   ```
2. Trong `_YomiFilterSheetState.build` (dòng 350–538):
   - Tách phần `ExpansionTile` **"Lọc kết quả (mọi tiện ích)"** (dòng 420–495) thành hàm trợ giúp `Widget? _buildClientResultFilters(BuildContext context)` (trả về `null` khi `!_ready`).
   - Khi `YomiPrefs.useNewFilter` là `true`, dùng `FilterV2Sheet` làm `body` (vẫn giữ lớp bọc `LiquidGlassSurface` ở dòng 527–537 để tương thích hiệu ứng Liquid Glass!):

   ```dart
   final Widget body = YomiPrefs.useNewFilter
       ? FilterV2Sheet(
           filters: widget.filters,
           onChanged: widget.onChanged,
           onReset: widget.onReset,
           onLoad: widget.onLoadFilter == null
               ? null
               : () => widget.onLoadFilter!(),
           onBookmark: _presets,
           onApply: widget.onFilter,
           loading: widget.loading,
           loadError: widget.loadError,
           headerExtra: _buildClientResultFilters(context),
         )
       : SafeArea(...); // giữ nguyên giao diện "Bộ lọc cũ" hiện tại (dòng 353–525)
   ```

   - **Lưu ý về `FilterWidget` (`overlay/lib/modules/manga/home/widget/filter_widget.dart`):**
     - `FilterWidget` (dòng 10–128) tiếp tục được giữ nguyên cho chế độ **"Bộ lọc cũ"** (hồ sơ Mangayomi, chế độ tìm kiếm trong `filter_sheet.dart:516`, và nhánh fallback trong `filter_profiles.dart:47, 155, 205, 258`).
     - Không cần sửa chữ ký `FilterWidget` hay `manga_home_screen.dart`: `manga_home_screen.dart` (dòng 742–770) đã xử lý sẵn `onLoadFilter` (`YomiFilterLoader.loadAll`), `onReset` (`getFilterList` + `YomiFilterRefresh.load`), `onChanged`, và `onFilter` (`Navigator.pop(context, 'filter')`).

### 3.2. Đồng bộ `multi_select_search.dart` (tùy chọn bổ sung)
Trong `overlay/lib/yomihub/filters/multi_select_search.dart` (dòng 19–23), biểu thức `_sortLike` quyết định `yomiSelectMultiAllowed(f)` trả về `false` (chọn-một) cho bộ lọc kiểu Sắp xếp / Tìm theo. `FilterV2Sheet` đã tự ép chọn-một cho mọi `SelectFilter` thuộc `FilterV2Section.sort` và `FilterV2Section.searchBy`; tuy nhiên để chế độ "Bộ lọc cũ" cũng nhất quán cho mọi ngôn ngữ mới (như Bồ Đào Nha `classificar`, Hàn `정렬`/`검색 기준`, Nga `сортировка`/`поиск по`), nên bổ sung các từ khóa này vào `_sortLike` trong `multi_select_search.dart`.

---

## 4. Hướng dẫn sửa lỗi `PageStorageKey` trong `filter_checkbox.dart` (lỗi 0.6.1)

### 4.1. Nguyên nhân lỗi trong log 0.6.1 (19/11/2026 21:53–21:54)
- `FlutterError: type 'bool' is not a subtype of type 'double?' in type cast` xảy ra tại `ScrollPosition.restoreScrollOffset`, kéo theo lỗi Null check ở `EditableText`.
- **Cơ chế gây lỗi:** `ExpansionTile` mặc định lưu trạng thái mở/gập kiểu `bool` vào `PageStorage.of(context)`. Khi bên trong `ExpansionTile` có `TextField` (ô tìm kiếm trong nhóm dài ≥ 15 mục) hoặc `SuperListView`/`ListView` lồng nhau đọc `PageStorage` với cùng ngữ cảnh/định danh, `ScrollPosition.restoreScrollOffset()` đọc giá trị `bool` mà `ExpansionTile` vừa lưu và ép kiểu sang `double?`.

### 4.2. Hiện trạng trong `overlay/` và điểm cần sửa dứt điểm ở `filter_checkbox.dart`
Trong `overlay/lib/yomihub/filters/filter_checkbox.dart` đã có bước bảo vệ đầu tiên là `YomiFilterStorageScope` (dòng 66–86) bọc phần `children` của `_YomiCheckboxGroup` (dòng 179–202), giúp `TextField` bên trong (dòng 191) đọc từ một `PageStorageBucket` con riêng biệt.

Tuy nhiên, tại dòng 225 và 253 của `filter_checkbox.dart`, `YomiSelectCheckboxes` và `YomiSortCheckboxes` **vẫn truyền `PageStorageKey` vào `_YomiCheckboxGroup` (`ExpansionTile`)**:
- Dòng 225: `key: PageStorageKey<String>('yh_sel_${f.name}_${f.values.length}')`
- Dòng 253: `key: PageStorageKey<String>('yh_sort_${f.name}_${f.values.length}')`

Nếu dùng chung ngoài `YomiFilterStorageScope` hoặc khi hai nhóm có cùng tên/số lượng, `PageStorageKey` vẫn có thể gây xung đột hoặc ghi đè `PageStorage` của vùng cuộn bao quanh. **Khuyến nghị sửa triệt để trong `overlay/lib/yomihub/filters/filter_checkbox.dart`:**

1. Bỏ `PageStorageKey` ở dòng 225 (`YomiSelectCheckboxes`) và dòng 253 (`YomiSortCheckboxes`), thay bằng `ValueKey<String>(...)` hoặc để trống `key`.
2. Quản lý trạng thái mở/gập bằng biến `bool _expanded` trong `_YomiCheckboxGroupState` (dòng 143) hoặc dùng `ExpansionTile.initiallyExpanded` không gắn `PageStorageKey`, tương tự cách `FilterV2Sheet` quản lý bằng `Map<FilterV2Section, bool> _expanded` trong `State`.
3. Gắn `scrollController: ScrollController(keepScrollOffset: false)` (nhớ `dispose()` trong `_YomiCheckboxGroupState`) cho `TextField` ở dòng 191 của `filter_checkbox.dart`, đảm bảo `EditableText` không bao giờ đọc/ghi `PageStorage` dù nằm trong bất kỳ `ExpansionTile` nào.
4. Giữ nguyên `ScrollController(keepScrollOffset: false)` trong `filter_widget.dart:31` và `YomiFilterStorageScope` trong `filter_widget.dart:94`, `filter_profiles.dart:236`, `filter_sheet.dart:428`.

### 4.3. Cách `FilterV2Sheet` phòng tránh triệt để
- Không dùng `ExpansionTile` kèm `PageStorageKey` cho 9+1 ô thẻ: trạng thái gập/mở giữ trong `Map<FilterV2Section, bool> _expanded` và `Map<String, bool> _groupExpanded` của `_FilterV2SheetState`.
- Không làm mất dữ liệu `TextField` và bộ lọc tìm kiếm khi cuộn hoặc gập ô: dùng `SingleChildScrollView(controller: ScrollController(keepScrollOffset: false))`, quản lý `TextEditingController` trong `State`, và dùng `Visibility(visible: isExpanded, maintainState: true, ...)` cho thân từng ô.
- Vẫn bọc phần thân mỗi ô bằng `YomiFilterStorageScope` để cô lập an toàn các `YomiSelectCheckboxes`/`YomiSortCheckboxes` tái sử dụng từ `filter_checkbox.dart`.
