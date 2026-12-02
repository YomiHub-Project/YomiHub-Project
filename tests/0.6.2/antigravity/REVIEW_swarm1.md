# Báo cáo duyệt /swarm 1 — YomiHub 0.6.2

**Người duyệt:** `@reviewer`  
**Ngày giờ hoàn tất duyệt:** 19/11/2026 ~22:41 (Asia/Saigon)  
**Kết quả tổng quát:** **ĐẠT 100%** (sau 1 vòng sửa lỗi đối với `staging\newui\`, từ `#7` đến `#8`).  
**Giới hạn kiểm chứng:** Theo quy tắc cứng của `/swarm 1` (không chạy `flutter`/`dart` CLI, không sửa `overlay\`), mọi kiểm tra ở đây là rà soát mã nguồn tĩnh và kiểm chứng tự động bằng Node.js (`JSON.parse`, kiểm tra tồn tại tệp/import/chuỗi `tr()`). Khi tích hợp vào `overlay\`, Claude cần chạy `dart analyze` và `flutter test` qua runner `pending_fast`.

---

## 1. Danh mục tệp đã duyệt & đầu ra hợp nhất

### 1.1 `staging\newui\` (`@ui_designer` — `NOTES_swarm1_ui_designer.md` ghi `XONG 22:40:13`)
1. `UI_DIFF_0996.md` (167 dòng) — đối chiếu chi tiết v0.9.96 (`src\mangayomi-0.9.96\lib\`) với v0.9.7/v0.9.95/overlay 0.6.1, kèm bảng thay thế cho Flutter 3.47.6 / Dart 3.13.
2. `lib\yomihub\ui\mangayomi_v2\mv2_theme.dart` (903 dòng) — token `Mv2Space`, `Mv2Shape`, `Mv2Motion`, `Mv2Alphas`, `Mv2Scrim`, `Mv2Neutrals`, `Mv2Colors`, `Mv2Density`, `Mv2Type`, `Mv2Tokens`, `Mv2TabIndicator`, `Mv2PageTransitionsBuilder`, `Mv2Theme.light`/`dark`/`build` (kèm `_applyTvFocus` và `applyLiquidGlass`).
3. `lib\yomihub\ui\mangayomi_v2\mv2_nav_shell.dart` (1.434 dòng) — `Mv2NavShell`, `Mv2NavShrink`, `Mv2FloatingNavScope`, `Mv2RestoreBottomPadding`, `Mv2FloatingNavBar` (kính mờ + viền sáng `_Mv2FloatingNavGlassEdge` + kéo-thả + thu gọn khi cuộn + nhãn khi xoay ngang), `NavigationRail` + D-pad `FocusScopeNode` (`_railScope`/`_contentScope`) + `ExcludeFocus` khi ẩn rail cho Android TV, `Mv2SegmentedControl`.
4. `lib\yomihub\ui\mangayomi_v2\mv2_manga_card.dart` (780 dòng) — `Mv2Badge`, `Mv2MangaCard` (tỷ lệ 2:3, `Hero`, focus TV `1.06x` + giữ OK, overlay chọn nhiều, nút đọc tiếp `_Mv2ContinueButton`, thanh tiến độ), `Mv2MangaListTile`, `Mv2MangaGridSkeleton` (`_Mv2PulseBox` tôn trọng `maybeDisableAnimationsOf`).
5. `lib\yomihub\ui\mangayomi_v2\mv2_section_header.dart` (307 dòng) — `Mv2SectionHeader`, `Mv2GroupLabel`, `Mv2SettingsGroup`, `Mv2CollapsibleHeaderPart`, `Mv2CollapsingTitle`.
6. `INTEGRATION.md` (221 dòng) — đề xuất `YomiUiStyle.mangayomiV2` và hướng dẫn tích hợp từng tệp/dòng trong `overlay\`.
7. `i18n_newui.json` (317 dòng) — 15 khóa × 19 ngôn ngữ (`vi` + 18 ngôn ngữ đích).

### 1.2 `staging\filter_v2\` (`@filter_designer` — `NOTES_swarm1_filter_designer.md` ghi `XONG 22:31:48`)
1. `lib\yomihub\filters\filter_v2_classifier.dart` (571 dòng) — `FilterV2Section` (9 nhóm chính đúng thứ tự + `other` ở cuối), `kFilterV2PrimarySections`, `kFilterV2TypeHints`, `kFilterV2Keywords` (bảng hằng đa ngôn ngữ), `classify()`, `groupFiltersV2()`.
2. `lib\yomihub\filters\filter_v2_sheet.dart` (801 dòng) — `FilterV2Sheet` `StatefulWidget` (4 nút trên cùng: Đặt Lại, Nạp Bộ Lọc, Đánh Dấu, Bộ Lọc; 9+1 ô gập/mở giữ trạng thái trong `State`, `Visibility(maintainState: true)`, `YomiFilterStorageScope`, `ScrollController(keepScrollOffset: false)`, không dùng `PageStorageKey`; ép chọn-một ở `Sắp Xếp` và `Tìm Theo`; tái sử dụng `YomiSelectCheckboxes`, `YomiSortCheckboxes`, `YomiTriCheckbox`, `yomiSelectMultiAllowed`).
3. `test\yh_062_filter_v2_classifier_test.dart` (354 dòng) — 28 ca `test()` cho `classify()` & `groupFiltersV2()` + 2 ca `testWidgets()` cho `FilterV2Sheet`.
4. `INTEGRATION.md` (169 dòng) — chỗ gắn vào `YomiFilterSheet`/`FilterWidget`, công tắc `YomiFilterStyleTile` trong `YomiPrefs`/`AppearanceScreen`, và phân tích sửa triệt để lỗi `PageStorageKey` (`bool` → `double?`) trong `filter_checkbox.dart`.
5. `i18n_filter_v2.json` (527 dòng) — 25 khóa × 19 ngôn ngữ (`vi` + 18 ngôn ngữ đích).

### 1.3 Tệp gộp của `@reviewer`
- `staging\i18n_swarm1.json` (842 dòng) — gộp từ `i18n_newui.json` (15 khóa) và `i18n_filter_v2.json` (25 khóa), tổng **40 khóa duy nhất × 19 ngôn ngữ**.

---

## 2. Kết quả kiểm tra theo từng tiêu chí

### 2.1 Kiểm tra `import` & tương thích Flutter 3.47.6 / Dart 3.13
- Đã kiểm toàn bộ lệnh `import` trong cả 7 tệp `.dart` của staging và các `import` đề xuất trong hai tệp `INTEGRATION.md`:
  - **0** sử dụng `package:material_ui`, `package:shiori`, `material_symbols_icons` hay bất kỳ gói nào ngoài `overlay\pubspec.yaml` (chỉ dùng `dart:*`, `package:flutter/...`, `package:flutter_test/...`, `package:flex_color_scheme/flex_color_scheme.dart`, và `package:mangayomi/...`).
  - **100%** đường dẫn `package:mangayomi/...` đều tồn tại thật trong `overlay\lib\` hoặc `src\mangayomi\lib\` (hoặc trong cùng cây `staging\`).
- Kiểm tra API Flutter 3.47.6 / Dart 3.13 dựa trên các tệp đang biên dịch trong `overlay\lib\`:
  - `Color.withValues(alpha:)`, `WidgetStatePropertyAll`, `Matrix4.identity()..scaleByDouble(...)`, `Row(spacing:)`, `Badge.count`, `FontFeature.tabularFigures()`, `MediaQuery.maybeDisableAnimationsOf`, `FlexThemeData.light(colorScheme:...)`, `TabBarThemeData`, wildcard `(_, _, _)`: đều đã được dùng trong `overlay\lib\` (`ui_style.dart`, `cover_view_widget.dart`, `liquid_glass.dart`, `shiori_badge.dart`, `shiori_tokens.dart`, v.v.).
  - `TextFilter.type` là `String?` (`overlay\lib\eval\model\filter.dart:91`), khớp với `f.type?.toLowerCase().startsWith('year') ?? false` trong `filter_v2_sheet.dart:639`.
  - Không dùng `PageStorageKey` ở bất kỳ đâu trong `staging\filter_v2\`.

### 2.2 Kiểm tra đường dẫn upstream trong `staging\newui\UI_DIFF_0996.md`
- Đã kiểm tồn tại thực tế trên ổ đĩa cho **toàn bộ 62 đường dẫn** được trích dẫn trong `UI_DIFF_0996.md` (gồm **57 tệp** trong `src\mangayomi-0.9.96\lib\`, cùng các tệp đối chiếu trong `src\mangayomi\lib\`, `src\mangayomi-0.9.95\packages\shiori\lib\src\`, `overlay\`): **62/62 tồn tại thật (`0 MISSING`)**.

### 2.3 Kiểm tra ca kiểm thử `staging\filter_v2\test\yh_062_filter_v2_classifier_test.dart`
- Số lượng: **28 ca `test()`** (vượt yêu cầu ≥ 25) + **2 ca `testWidgets()`**.
- Phạm vi `classify` & `groupFiltersV2`: đầy đủ 9+1 mục (`sort`, `status`, `category`, `contentRating`, `releaseYear`, `searchBy`, `rating`, `translation`, `genre`, `other`), ưu tiên cụm ghép (`Sort by Rating`, `Content Rating`, `Search by Genre`), chống khớp nhầm chuỗi con (`Stage`, `Subject`, `Italiano`, `少年`/`年齢`), kiểu `type` của Kotatsu/vBook, suy luận `GroupFilter`, gom `HeaderFilter` + `CheckBoxFilter` phẳng, bỏ `SeparatorFilter`, hỗ trợ tiếng Việt, Anh, Nhật, Trung, Bồ Đào Nha, Tây Ban Nha, Pháp, Hàn, Nga.
- Hai ca `testWidgets`: kiểm 4 nút hàng trên cùng, thứ tự Y của 9+1 ô thẻ, `Tìm Theo` chọn-một, `Thể Loại` `TriStateFilter` `0 → 1 → 2`, và gập/mở ô `Năm Phát Hành` có `TextField` không mất chữ và không phát sinh `PageStorageKey` exception (`t.takeException(), isNull`).

### 2.4 Kiểm tra gộp i18n (`staging\i18n_swarm1.json`)
- Đọc và gộp bằng `Node.js` (`JSON.parse` phân biệt hoa/thường theo Second Brain 04):
  - `i18n_newui.json`: 15 khóa, 0 khóa trùng với `i18n_filter_v2.json`.
  - `i18n_filter_v2.json`: 25 khóa.
  - `staging\i18n_swarm1.json`: **40 khóa** × **19 ngôn ngữ** (`vi`, `ar`, `as`, `de`, `en`, `es`, `es_419`, `fr`, `hi`, `id`, `it`, `ja`, `ko`, `pt`, `pt_BR`, `ru`, `th`, `tr`, `zh`).
  - Lỗi thiếu ngôn ngữ / chuỗi rỗng: **0**.
  - Lỗi lệch placeholder (`{p0}`): **0**.
- Đối chiếu toàn bộ chuỗi `tr('...')` xuất hiện trong 7 tệp Dart staging + các chuỗi mới trong hai tệp `INTEGRATION.md`: **100%** có mặt trong `i18n_swarm1.json` (riêng 1 chuỗi có sẵn của Shiori 0.9.95 trong `newui\INTEGRATION.md` đã tồn tại sẵn trong `overlay\assets\yomihub_i18n\`).
- **Lưu ý khi gộp vào `overlay\assets\yomihub_i18n\*.json`:** Có 6 khóa đã tồn tại sẵn trong `en.json` hiện tại (`"Cục bộ"`, `"Đang tải toàn bộ bộ lọc của tiện ích…"`, `"Hợp nhất"`, `"Tiếp tục"`, `"Tìm trong {p0}…"`, `"Trong thư viện"`). Khi chạy script gộp i18n, kiểm tra giữ hoặc đối chiếu bản dịch sẵn có để tránh xung đột không cần thiết.

### 2.5 Đối chiếu `INTEGRATION.md` với mã thật trong `overlay\`
- `filter_v2\INTEGRATION.md`: toàn bộ đường dẫn (`yomi_prefs.dart`, `ui_style.dart`, `appearance_screen.dart`, `manga_home_screen.dart`, `filter_sheet.dart`, `filter_widget.dart`, `filter_profiles.dart`, `multi_select_search.dart`, `filter_checkbox.dart`) và số dòng tham chiếu đều khớp chính xác với mã hiện có trong `overlay\`.
- `newui\INTEGRATION.md`: toàn bộ 9 tệp và số dòng tham chiếu (`ui_style.dart`, `theme_provider.dart`, `appearance_screen.dart`, `custom_navigation_settings.dart`, `main_screen.dart`, `library_gridview_widget.dart`, `library_entry_utils.dart`, `cover_view_widget.dart`, `router.dart`, `extension_merge_screen.dart`) đều khớp thật sau khi sửa vòng 1.

---

## 3. Lỗi đã phát hiện và được sửa trong vòng duyệt

Trong lượt kiểm tra đầu (`#7`), `@reviewer` phát hiện 3 nhóm lỗi/thiếu sót ở `staging\newui\` và đã yêu cầu `@ui_designer` tự sửa:
1. **`staging\newui\INTEGRATION.md` Tệp 9:** ghi nhầm `overlay/lib/yomihub/extensions/merge_screen.dart` (tệp này không có `YomiUi.isModern` / `ShioriSectionHeader`) thay vì **`overlay/lib/yomihub/merge/extension_merge_screen.dart`**, đồng thời hướng dẫn dùng `badgeText:` không tồn tại trên `Mv2SectionHeader`. → **Đã sửa** ở `#8`: trỏ đúng `overlay/lib/yomihub/merge/extension_merge_screen.dart` (dòng 111–115, 130, 132, 158–165) và đổi sang `trailing: Mv2Badge(...)` / `count:`.
2. **`staging\newui\lib\yomihub\ui\mangayomi_v2\mv2_nav_shell.dart`:**
   - Dòng 269–276: `canFloat` chặn toàn bộ `isDesktop` nhưng `floatingActive` không kiểm `canFloat` (làm cửa sổ Windows hẹp bật thanh nổi và mâu thuẫn với `INTEGRATION.md` / upstream `supportsFloatingNav`). → **Đã sửa** ở `#8`: thêm `import 'dart:io' show Platform;`, đồng bộ `canFloat = !_isTv && widget.useFloatingBar && (isApple || Platform.isAndroid || Platform.isLinux)` và `floatingActive = !useRail && canFloat`.
   - Dòng 439–440: khi `hideNavigation == true` (`railWidth == 0`), rail ẩn dưới `OverflowBox` vẫn nhận focus D-pad. → **Đã sửa** ở `#8`: bọc `ExcludeFocus(excluding: !railVisible, ...)`.
3. **`staging\newui\INTEGRATION.md` Tệp 2, 3, 5, 6:** thiếu `import` và chi tiết ghép nối (`NotifierProvider` cho `theme_provider.dart`; `dart:io` + `yomi_prefs.dart` cho `appearance_screen.dart`; bỏ `YomiHubShell` + thêm `side_swipe.dart` cho `main_screen.dart`; `manga_extensions.dart`, `chapter_extensions.dart`, `downloadedChapterIdsProvider`, `ContinueReaderButton` logic cho `library_gridview_widget.dart`). → **Đã sửa** đủ ở `#8`.

---

## 4. Lưu ý cho bước tích hợp tiếp theo (Claude)

1. Chạy `dart analyze` trên toàn bộ tệp mới/đã sửa và chạy `flutter test` (`yh_062_filter_v2_classifier_test.dart` + test `ui_style`/filter/nav liên quan) qua runner `pending_fast`.
2. Khi mở rộng `enum YomiUiStyle { classic, modern, mangayomiV2 }` và đổi nhãn nút ở `YomiUiStyleTile`, kiểm tra các bài test cũ xem có ca nào kiểm cứng `YomiUiStyle.values` hoặc nhãn `'Cũ'`/`'Mới'` không.
3. Thực hiện sửa triệt để `PageStorageKey` trong `overlay/lib/yomihub/filters/filter_checkbox.dart` (dòng 225, 253) theo mục 4 của `staging\filter_v2\INTEGRATION.md`.
4. Kiểm tra đối xứng 18 tệp `overlay/assets/yomihub_i18n/*.json` bằng Python/Node `json` sau khi gộp `staging\i18n_swarm1.json`.
