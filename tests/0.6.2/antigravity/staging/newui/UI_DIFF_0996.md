# Phân tích thay đổi giao diện Mangayomi v0.9.96 (so với nền YomiHub `src\mangayomi` v0.9.7 & v0.9.95)

Tài liệu này tổng hợp đầy đủ các thay đổi giao diện của **Mangayomi v0.9.96** (`src\mangayomi-0.9.96\lib\`) đối chiếu trực tiếp với nền đang dựng của YomiHub (`src\mangayomi\lib\` v0.9.7, `overlay\lib\` 0.6.1) và bản chuyển tiếp v0.9.95 (`src\mangayomi-0.9.95\`), kèm phân tích phần nào phụ thuộc **Flutter 3.50 / `package:material_ui`** và phương án thay thế biên dịch sạch trên **Flutter 3.47.6 / Dart 3.13**.

---

## 1. Kiến trúc nền tảng & Hệ thống thiết kế (Shiori + `material_ui`)

### Thay đổi chính ở v0.9.96
- **Tách sang `package:material_ui` (Flutter 3.50)**: Toàn bộ các tệp UI thay `import 'package:flutter/material.dart';` bằng `import 'package:material_ui/material_ui.dart';` (ví dụ: `src\mangayomi-0.9.96\lib\main.dart`, `src\mangayomi-0.9.96\lib\modules\main_view\main_screen.dart`).
- **Cầu nối tương thích thư viện cũ (`LegacyMaterialBridge`)**: Vì các gói ngoài như `bot_toast`, `table_calendar`, `media_kit_video` vẫn dùng `package:flutter/material.dart` cũ, v0.9.96 thêm `LegacyMaterialBridge` bọc `MaterialUiCompatibilityBridge` + `legacy.Material(type: legacy.MaterialType.transparency)` quanh `BotToastInit` (`src\mangayomi-0.9.96\lib\utils\legacy_material.dart`, dùng ở `src\mangayomi-0.9.96\lib\main.dart`).
- **Ủy quyền bản địa hóa mới (`appLocalizationsDelegates`)**: Tách `src\mangayomi-0.9.96\lib\l10n\l10n_delegates.dart` ghép `AppLocalizations.delegate` với `GlobalMaterialLocalizations.delegates` của `material_ui` (thay cho `AppLocalizations.localizationsDelegates` mặc định trong `src\mangayomi-0.9.96\lib\main.dart`).
- **Hệ thống biểu tượng Material Symbols Rounded**: Dùng `Symbols.*_rounded` kèm tham số `fill: 0` / `fill: 1` (từ `material_symbols_icons` đi kèm `packages/shiori`) thay cho `Icons.*` truyền thống ở thanh điều hướng, cài đặt và màn chi tiết (`src\mangayomi-0.9.96\lib\modules\main_view\widgets\nav_destination_builders.dart`, `src\mangayomi-0.9.96\lib\utils\constant.dart`).
- **Chuẩn hóa tỷ lệ TV & giao diện (`AppUiScale`)**: `AppUiScale` đo kích thước thực qua `LayoutBuilder` (thay vì tin `MediaQuery.size` có thể lệch trên desktop), chuẩn hóa TV về `referenceWidth = 1280.0` kết hợp tỷ lệ tinh chỉnh của người dùng (`0.85..1.25`) và cập nhật lại `MediaQuery.padding/viewPadding/viewInsets` (`src\mangayomi-0.9.96\lib\modules\widgets\app_ui_scale.dart`, `src\mangayomi-0.9.96\lib\main.dart`).

---

## 2. Thanh điều hướng (Navigation Shell, Floating Bar, Rail & TV D-pad)

So với `src\mangayomi\lib\modules\main_view\main_screen.dart` (1 tệp đơn khối) và bản port 0.5.6–0.6.1 của YomiHub:

- **Tách mô-đun điều hướng**:
  - `src\mangayomi-0.9.96\lib\modules\main_view\main_screen.dart`: Khung chính gọn, bọc `FloatingNavigationScope`, lắng nghe `ScrollNotification` để thu/mở thanh điều hướng nổi (`_onPageScroll`, `_wakeNav`), đặt `extendBody: useFloatingNav`.
  - `src\mangayomi-0.9.96\lib\modules\main_view\nav_actions.dart`: Thống nhất hành vi nhấn / nhấn đúp `openNavDestination` (nhấn đúp tab thư viện → Global Search đúng `ItemType`; nhấn đúp Activity/History → mở tiếp chương gần nhất `resumeLatestHistory`; cửa sổ 450ms `navDoubleTapWindow`).
- **Gom nhóm đích điều hướng (`NavGroup`)**:
  - `src\mangayomi-0.9.96\lib\modules\main_view\nav_groups.dart`: Gộp `/MangaLibrary`, `/AnimeLibrary`, `/NovelLibrary` thành `_library` và `/updates`, `/history` thành `_activity`; giữ route gốc khi chỉ còn < 2 mục hiển thị; ghi nhớ mục vào gần nhất (`LastNavMemberState`); tắt gộp trên TV (`!isTv && navGroupingProvider`).
  - `src\mangayomi-0.9.96\lib\modules\main_view\widgets\nav_group_switcher.dart`: Thanh chuyển đổi dạng viên thuốc `ShioriSegmentedControl` nằm trong màn hình (`Library` / `Activity`) dùng `Symbols.book_rounded`, `Symbols.video_library_rounded`, `Symbols.auto_stories_rounded`, `Symbols.new_releases_rounded`, `Symbols.history_rounded`.
  - `src\mangayomi-0.9.96\lib\modules\main_view\widgets\nav_group_swipe.dart`: Vuốt ngang giữa các thành viên trong nhóm.
- **Thanh điều hướng nổi trên Mobile (`FloatingNavBar`)**:
  - `src\mangayomi-0.9.96\lib\modules\main_view\widgets\mobile_bottom_navigation.dart` + `src\mangayomi-0.9.96\lib\modules\widgets\floating_nav_bar.dart`:
    - Hình viên nang nổi bo tròn `height / 2`, chiều cao `heightFor()` co giãn (`56.0` mặc định, giảm `3.0` cho mỗi tab vượt quá 5, tối thiểu `44.0`, trừ thêm `6.0` khi viewport thấp `< 480px`).
    - Kính mờ `ImageFilter.blur(sigmaX: 30, sigmaY: 30)` + đổ bóng ngoài `blurRadius: 20, offset: (0, 6)` + nền `surfaceContainerHigh` (0.98 ở chế độ sáng) hoặc `surface` (0.62 ở chế độ tối).
    - **Viền kính loang ánh sáng (`FloatingNavGlassEdge`)**: `src\mangayomi-0.9.96\lib\modules\widgets\floating_nav\glass_edge.dart` vẽ nét mảnh `1.0px` bằng `CustomPaint` theo gradient dọc trên/dưới kết hợp `ShaderMask` (`glassPatchStops`, `glassPatchAlphas`) để tạo hiệu ứng bắt sáng không đều ở mép kính.
    - **Pill trượt & kéo-thả tương tác**: Một viên thuốc `StadiumBorder` duy nhất trượt bằng `AnimatedPositioned`, kéo ngang bằng ngón tay (`onHorizontalDrag*`), dãn theo tốc độ kéo (`_speedStretch = 0.9`, max `24.0`), phóng nhẹ khi chạm/kéo (`_dragZoom = 1.035`, `_pillZoom = 1.04`) và lún nhẹ sang hai đầu (`_barGive = 0.05`).
    - **Chế độ ngang (Landscape) & dọc (Portrait)**: Dọc chỉ hiện icon (căn đều); ngang (`context.isLandscape`) đặt nhãn cạnh icon (`FloatingNavItem`, `labelGap = 6.0`, bar co khít nội dung).
    - **Thu gọn khi cuộn (`NavShrink`)**: `src\mangayomi-0.9.96\lib\modules\main_view\nav_shrink.dart` — cuộn xuống `>= 90px` thu nhỏ thanh bar (`_shrinkScale = 0.14`, 500ms); cuộn lên `>= 40px` hoặc chạm vào thanh thì mở lại ngay (220ms).
  - Bổ sung `RestoreBottomPadding` (`src\mangayomi-0.9.96\lib\modules\widgets\restore_bottom_padding.dart`) & `pageBottomInsets` (`src\mangayomi-0.9.96\lib\utils\platform_utils.dart`) để đáy danh sách không bị thanh nổi che khuất.
- **Điều hướng màn rộng & Android TV (`MainTabletLayout`)**:
  - `src\mangayomi-0.9.96\lib\utils\extensions\build_context_extensions.dart`: `prefersNavRail` xét `size.shortestSide >= 600` (tránh điện thoại xoay ngang bị biến thành Rail) và tắt Rail nếu đang dùng `useFloatingNav`.
  - `src\mangayomi-0.9.96\lib\modules\main_view\widgets\tablet_layout.dart`:
    - `NavigationRail` dùng `labelType: NavigationRailLabelType.all`, `useIndicator: true`, bo góc `ShioriShape.sheet` (20dp).
    - Trên Android TV: tách `FocusScopeNode` `_railScope` và `_contentScope`, bắt phím `arrowLeft`/`arrowRight` để chuyển focus qua lại giữa Rail và lưới nội dung, tự autofocus vào Rail khi mở, căn giữa `groupAlignment: 0.0`, icon `28px`, màu `focusColor` nổi bật (`accent.withValues(alpha: 0.45)`), thêm `_TvRailHeader` (logo đơn sắc tô `accentInk` + nhãn `BETA`).
    - Thu gọn rail mượt `220ms` trên TV khi mở trình đọc/phát (`AnimatedContainer`).
- **Thanh trạng thái chế độ (`DownloadedOnlyBar`, `IncognitoModeBar`)**:
  - `src\mangayomi-0.9.96\lib\modules\main_view\widgets\mode_bars.dart`: Dùng nền `fgMuted` (Downloaded Only) và `accentInk` (Incognito), tính màu chữ tương phản bằng `ShioriColors.onFill` và bọc `AnnotatedRegion<SystemUiOverlayStyle>` để icon thanh trạng thái luôn rõ.
- **Nhãn tab điều hướng đa ngôn ngữ (`NavDestinationBuilders`)**:
  - `src\mangayomi-0.9.96\lib\modules\main_view\widgets\nav_destination_builders.dart`: Cache các danh sách đích desktop/mobile và ngắt dòng thông minh cho nhãn Updates dài (`de`, `es`, `it`, `tr`).

---

## 3. Thẻ truyện, Lưới thư viện & Khung chờ (Manga Card & Library Grid)

- **Thẻ bìa chuẩn Shiori (`CoverViewWidget`)**:
  - `src\mangayomi-0.9.96\lib\modules\widgets\cover_view_widget.dart`:
    - Bo góc `ShioriShape.cover` (`6.0dp`, thay cho `5.0dp` ở v0.9.7), nền placeholder `c.ink2` (không dùng nền trong suốt dễ mất khối).
    - Hỗ trợ `Hero(tag: coverHeroTag(id))` bay mượt từ lưới thư viện vào màn chi tiết.
    - Viền focus D-pad/bàn phím đồng tâm `ShioriShape.cover + 3` màu `c.accent`, độ dày `3px`, phóng to `1.06`, chỉ hiện khi `isTv` hoặc `FocusHighlightMode.traditional`.
    - Màn phủ chọn nhiều dùng `c.accent.withValues(alpha: Alphas.secondary)` kèm biểu tượng `Symbols.check_circle_rounded` màu `c.onAccent` (thay cho lớp đen/primary đơn giản ở v0.9.7).
    - Thanh tiến trình đọc/xem ở đáy bìa (`_ProgressBar` chiều cao mỏng theo `progress 0..1`).
    - Giữ cơ chế bắt phím OK giữ lâu (`_held` / `_pressed`) cho chọn nhiều trên Android TV.
- **Thẻ duyệt nguồn & tìm kiếm (`MangaImageCardWidget`, `MangaImageCardListTileWidget`)**:
  - Chuyển vị trí tệp từ `lib/modules/widgets/manga_image_card_widget.dart` (v0.9.7) sang `src\mangayomi-0.9.96\lib\modules\manga\widgets\manga_image_card_widget.dart` (cùng wrapper `src\mangayomi-0.9.96\lib\modules\manga\home\widget\manga_home_image_card.dart`).
  - Thay lớp phủ tối 50% + icon góc vuông cũ bằng `InLibraryBadge` (`src\mangayomi-0.9.96\lib\modules\widgets\in_library_badge.dart`): veil nhẹ `ShioriScrim.onImage` (`0x66000000`) và chip `EntryBadgeChip` màu `unread` đặt tại `PositionedDirectional(top: s4, start: s4)`.
- **Lưới thư viện & Huy hiệu (`LibraryGridViewWidget`, `LibraryBadgeWidget`, `EntryBadgeChip`, `ContinueReaderButton`)**:
  - `src\mangayomi-0.9.96\lib\modules\library\widgets\library_gridview_widget.dart`:
    - Dùng `PositionedDirectional` (hỗ trợ RTL) với khoảng đệm `ShioriSpace.s4`/`s8`.
    - Bỏ khung vuông `cardColor` cũ quanh huy hiệu ngôn ngữ và nguồn; dùng `EntryBadgeChip` thống nhất (`src\mangayomi-0.9.96\lib\modules\widgets\entry_badge_chip.dart`, bo góc `ShioriShape.badge = 4`, `tokens.text.badge`, chiều rộng tối thiểu `scaled(18)`).
  - `src\mangayomi-0.9.96\lib\modules\library\widgets\library_entry_utils.dart`: `LibraryBadgeWidget` xếp hàng ngang `spacing: 2` gồm tối đa 3 chip độc lập (`Local`, `downloaded` dùng màu `c.downloaded`, `unread` dùng màu `c.unread` – ẩn hẳn khi bằng 0).
  - `src\mangayomi-0.9.96\lib\modules\library\widgets\continue_reader_button.dart`: Nút tròn `32px * scale` màu `c.accent` với biểu tượng `Symbols.play_arrow_rounded` màu `c.onAccent`, tự ẩn khi không còn chương chưa đọc.
  - `src\mangayomi-0.9.96\lib\modules\widgets\bottom_text_widget.dart`: Chế độ `isComfortableGrid` dùng `tokens.text.card` trên nền trang `tokens.color.fg`; chế độ phủ chữ trên ảnh dùng gradient `Colors.transparent → ShioriScrim.underText` (`0x99000000`) + chữ trắng có bóng đổ (`ShioriScrim.shadow`).
  - `src\mangayomi-0.9.96\lib\modules\widgets\gridview_widget.dart`: Nền lưới dùng `context.shiori.color.ink0`, padding trên `ShioriSpace.s12` + `pageBottomInsets(context)`, trên TV chừa khoảng hở `10px` giữa các ô để thẻ phóng `1.06` không chạm nhau.
- **Kệ "Đọc tiếp", Chip lọc nhanh & Skeleton**:
  - `src\mangayomi-0.9.96\lib\modules\library\widgets\continue_shelf.dart`: Kệ ngang `ContinueShelf` ở đầu thư viện (`ShioriSectionHeader(overline: true)` + `ShioriCoverTile` có thanh tiến độ).
  - `src\mangayomi-0.9.96\lib\modules\library\widgets\active_filter_chips.dart`: Hàng `InputChip` hiển thị bộ lọc thư viện đang bật để tắt nhanh từng mục.
  - `src\mangayomi-0.9.96\lib\modules\library\widgets\library_app_bar.dart` + `src\mangayomi-0.9.96\lib\modules\widgets\collapsing_header.dart`: Tiêu đề `CollapsingTitle` trượt dọc chuyển từ tên nhóm ("Thư viện") sang tên loại hình ("Truyện tranh") khi cuộn qua phần đầu (`CollapseOnScroll`), kèm số lượng `EntryBadgeChip`.
  - `src\mangayomi-0.9.96\lib\modules\widgets\cover_grid_skeleton.dart`: Lưới giả lập `ShioriSkeleton.box` + `ShioriSkeleton.line` khi đang tải dữ liệu.

---

## 4. Màn hình chi tiết truyện / phim (Detail View)

So với `src\mangayomi\lib\modules\manga\detail\`:
- **`MangaDetailView` (`src\mangayomi-0.9.96\lib\modules\manga\detail\manga_detail_view.dart`)**:
  - Gỡ bỏ `CustomFloatingActionBtn` che danh sách chương và `CustomDraggableTabBar`; thêm `ChapterSelectionResetScope` và `SuperSliverList.builder` với `ListController` cho phép cuộn mượt tới chương đang đọc (`_jumpTo` thời lượng `ShioriMotion.enter`).
  - Thanh cuộn tương tác `Scrollbar(interactive: true, thickness: 12, radius: Radius.circular(ShioriShape.card))`.
- **`DetailBanner` (`src\mangayomi-0.9.96\lib\modules\manga\detail\widgets\detail_banner.dart`)**:
  - Ảnh bìa làm banner cao `300px`, nén bộ nhớ (`maxBytes: 512 << 10`), phủ lớp `context.shiori.color.ink0` (alpha `0.9` trên mobile khi ở đầu trang, đặc hoàn toàn trên tablet hoặc khi cuộn).
- **`DetailAppBar` (`src\mangayomi-0.9.96\lib\modules\manga\detail\widgets\detail_app_bar.dart`)**:
  - Chế độ chọn nhiều dùng nền `ink0` + lớp phủ `accent.withValues(alpha: 0.2)`, tiêu đề `n_selected`, bổ sung nút chọn khoảng giữa (`Symbols.expand_rounded` – `select_between`).
  - Khi cuộn `offset > 200`, tiêu đề dùng `context.shiori.text.section`; nút lọc đổi màu `accentInk` + `fill: 1` khi đang lọc (thay cho màu vàng `Colors.yellow` cố định ở v0.9.7).
  - Menu tràn đổi sang `ShioriMenuButton` (`MenuAnchor` phong cách Shiori) hoặc `showTvMenu` trên TV.
- **`MangaInfoHeader` (`src\mangayomi-0.9.96\lib\modules\manga\detail\widgets\manga_info_header.dart`)**:
  - Ảnh bìa `100px` rộng theo tỷ lệ `coverAspect` (2:3), bo góc `ShioriShape.cover` (6dp), bọc `Hero(tag: coverHeroTag(id))`.
  - Tiêu đề dùng `context.shiori.text.seriesTitle`, bấm vào tìm toàn cục, nhấn giữ sao chép tên.
  - Hàng thao tác nhanh dùng `DetailHeaderAction` (`src\mangayomi-0.9.96\lib\modules\manga\detail\widgets\detail_header_action.dart`) với icon `Symbols.*_rounded` (`fill: active ? 1 : 0`) và màu `accentInk` khi kích hoạt.
  - Nút hành động chính `ReadActionButton` (`src\mangayomi-0.9.96\lib\modules\manga\detail\widgets\read_action.dart`): `ShioriButton(expand: true)` đặt ngay dưới hàng thao tác, hiển thị `"Tiếp tục · <chương>"` hoặc `"Đọc"`/`"Xem"`.
  - Thẻ thể loại `DetailGenreChip` (`src\mangayomi-0.9.96\lib\modules\manga\detail\widgets\detail_genre_chip.dart`): nút `StadiumBorder` nền `ink2` viền `hairline`, bấm mở `MenuAnchor` chọn tìm trong thư viện hoặc trong nguồn.
  - Bộ lọc chương nhanh `ChapterQuickFilters` (`src\mangayomi-0.9.96\lib\modules\manga\detail\widgets\chapter_quick_filters.dart`): hàng `FilterChip` ngang (Chưa đọc, Đã tải, Đánh dấu kèm số đếm `tabularFigures`, hỗ trợ 3 trạng thái bao gồm/loại trừ) + `ActionChip` mở bảng lọc đầy đủ.
- **`ChapterListTileWidget` (`src\mangayomi-0.9.96\lib\modules\manga\detail\widgets\chapter_list_tile_widget.dart`)**:
  - Thêm vạch chỉ báo dọc `3x40px` bo tròn `pill` bên trái mỗi chương: màu `c.accent` cho chương chưa đọc và `c.hairline` cho chương đã đọc.
  - Nền chọn dùng `c.accent.withValues(alpha: Alphas.accentTint)`, filler dùng `Alphas.tint`, chữ phụ dùng `tokens.text.meta` và `Alphas.secondary` khi đã đọc.

---

## 5. Cài đặt & Màn hình Thêm (More, Settings, Appearance)

- **`MoreScreen` (`src\mangayomi-0.9.96\lib\modules\more\more_screen.dart`)**:
  - Bỏ vùng logo căn giữa + các `Divider` cứng của v0.9.7; dùng tiêu đề lớn `l10n.more` (`text.screenTitle`), thẻ tóm tắt `_ReadingSummary` và gom toàn bộ mục vào các `ShioriSettingsGroup` (`group_modes`, `library`, `group_app`).
- **`SettingsScreen` & `ListTileWidget` (`src\mangayomi-0.9.96\lib\modules\more\settings\settings_screen.dart`, `src\mangayomi-0.9.96\lib\modules\more\widgets\list_tile_widget.dart`)**:
  - Nhóm cài đặt bằng `ShioriSettingsGroup`, hiển thị `subtitle` tóm tắt dưới mỗi dòng; icon dùng `Symbols.*_rounded` tô `context.shiori.color.accentInk`; trên TV bọc `TvListRow` + `TvRowButton`.
  - Thành phần cài đặt dùng chung trong `src\mangayomi-0.9.96\lib\modules\widgets\settings\settings_rows.dart` (`SettingsOptionRow`, `SettingsActionRow`).
- **`AppearanceScreen` (`src\mangayomi-0.9.96\lib\modules\more\settings\appearance\appearance_screen.dart`)**:
  - Tổ chức thành 4 nhóm `ShioriSettingsGroup`: `theme`, `group_interface`, `group_navigation`, `timestamp`.
  - Dùng `ShioriSwitchRow`, `ShioriSliderRow`, `ShioriValueRow`, `ShioriSettingRow` thay cho `SwitchListTile` / `ListTile` + `AlertDialog` rời rạc.
  - Công tắc mới `tint_surfaces_with_palette` (`src\mangayomi-0.9.96\lib\modules\more\settings\appearance\providers\tint_surfaces_state_provider.dart`) bật/tắt việc pha màu chủ đề lên bề mặt; `BlendLevelSlider` chỉ hiện khi `tintSurfaces && (!pureBlackDarkMode || !isDarkTheme)`.
  - Công tắc `floating_navigation_bar` (`src\mangayomi-0.9.96\lib\modules\more\settings\appearance\providers\floating_navigation_bar_state_provider.dart`) chỉ hiện khi `supportsFloatingNav` (`(isApple || Platform.isAndroid || Platform.isLinux) && !isTv`).
  - Trình chọn `Font` dùng `showShioriChoice` tìm kiếm toàn bộ `GoogleFonts.asMap().keys`; thanh `app_ui_scale` (`0.85..1.25`) có nút đặt lại nhanh.
- **`ThemeSelector` (`src\mangayomi-0.9.96\lib\modules\more\settings\appearance\widgets\theme_selector.dart`)**:
  - Dùng `CircleAvatar` màu `c.accent` với dấu check `c.onAccent`, bọc `_TvSwatchFocus` có viền focus 3dp + `Scrollable.ensureVisible` cho điều khiển từ xa.
- **`CustomNavigationSettings` (`src\mangayomi-0.9.96\lib\modules\more\settings\appearance\custom_navigation_settings.dart`)**:
  - Dùng `ShioriSettingsGroup` + `ShioriSwitchRow`, thêm công tắc `group_nav_destinations` (`navGroupingProvider`) và `anime_only_tv_layout` (`animeOnlyTvModeProvider`).

---

## 6. Theme màu, Font chữ, Bo góc & Hiệu ứng

Ghi chú: Trong `src\mangayomi-0.9.96\lib\`, các token Shiori được nhập từ gói `package:shiori/shiori.dart` (tương ứng cấu trúc trong `src\mangayomi-0.9.95\packages\shiori\lib\src\tokens.dart`, `theme.dart`, `alphas.dart`, `page_transitions.dart`) và điều phối qua `src\mangayomi-0.9.96\lib\modules\more\settings\appearance\providers\theme_provider.dart`.

- **Theme màu**:
  - Bảng màu giữ nguyên `FlexColor.schemesList` (`src\mangayomi-0.9.96\lib\providers\flex_scheme_color_state_provider.dart`).
  - **Dải trung tính mặc định (Neutral Ramp — khi `tintSurfaces == false`)**:
    - Sáng (`light`): `ground #F6F6F9`, `low #F1F1F6`, `base #ECECF2`, `high #E5E6EE`, `highest #DEDFE8`, `fg #15161D`, `fgMuted #4B4D5C`, `outlineVariant #C6C8D4`.
    - Tối (`dark`): `ground #0F1016`, `low #14151D`, `base #171823`, `high #20212F`, `highest #292A3A`, `fg #ECEDF5`, `fgMuted #A3A5B8`, `outlineVariant #34364A`.
    - Đen tuyệt đối (`pureBlack`): `ground #000000`, `low #0A0A0F`, `base #111118`, `high #1A1B24`, `highest #23242F`.
  - **Tính tương phản động**:
    - `onFill(fill)`: so sánh tỷ lệ tương phản với đen (`#000000`) và trắng (`#FFFFFF`) theo ngưỡng luminance ~0.18 (không dùng 0.5 để tránh chữ trắng mờ trên nền xanh nhạt).
    - `legibleOn(accent, ink0)`: tự động dịch `accentInk` về phía trắng/đen từng bước `0.05` tới khi đạt tối thiểu `4.5:1` trên nền `ink0`.
  - **Màu trạng thái ngữ nghĩa**: `unread` (theo `accent`/`onAccent`), `downloaded`, `read`, `offline` (vàng hổ phách), `completed` (xanh lá), `newChapter` (tím), `error` (đỏ).
  - **Tập trung TV (`_tvFocus`)**: trong `theme_provider.dart`, thêm `focusColor` alpha `0.45` (`Alphas.tvFocus`) và viền focus `2.5px` màu `onSurface` cho `TextButton`, `ElevatedButton`, `FilledButton`.
- **Font chữ & Thang chữ (Typography)**:
  - Mặc định dùng họ chữ `Figtree` (`Figtree-Variable.ttf`, độ đậm 400–800) hoặc chọn qua `AppFontFamily` (`src\mangayomi-0.9.96\lib\modules\more\settings\appearance\providers\app_font_family.dart` trả tuple `(raw, resolved)` kèm log cảnh báo khi không tìm thấy).
  - 9 cấp chữ cố định nhân với `density.typeScale` (`phone: 1.0`, `desktop: 0.94`, `tv: 1.33`):
    - `screenTitle` (28, w800, tracking -0.02), `seriesTitle` (22, w800, tracking -0.015), `section` (17, w700), `card` (14, w600), `body` (15, w400, height 1.45), `row` (14, w500), `meta` (12, w500, `tabularFigures`), `badge` (11, w800, `tabularFigures`), `overline` (11, w700, tracking 0.12).
- **Bo góc (Shape Tokens)**:
  - 5 mức nhất quán trên toàn bộ theme (`FlexSubThemesData`): `badge = 4`, `cover = 6`, `card = 12` (card, input field, popup menu, menu, snackbar), `sheet = 20` (dialog, date/time picker, bottom sheet, nav indicator), `pill = 999` (`StadiumBorder` cho chip, nút, thanh tab, floating nav bar).
- **Hiệu ứng & Chuyển động (Motion & Transitions)**:
  - 5 mốc thời gian: `fast = 120ms`, `standard = 220ms`, `enter = 350ms`, `exitSlow = 500ms`, `ambient = 1100ms`.
  - Đường cong Material 3: `standardCurve = Cubic(0.2, 0, 0, 1)`, `enterCurve = Cubic(0.05, 0.7, 0.1, 1)`, `exitCurve = Cubic(0.3, 0, 0.8, 0.15)`; `global_style.dart` dùng `AnimationStyle(curve: Curves.easeInOutCubicEmphasized)`.
  - Tắt toàn bộ animation khi hệ điều hành bật giảm chuyển động (`MediaQuery.maybeDisableAnimationsOf(context)`).
  - `TabBarThemeData`: chỉ báo dạng viên thuốc màu `accent.withValues(alpha: 0.16)`, bỏ vạch chia đáy (`Colors.transparent`), phản hồi chạm gọn trong viên thuốc (`ShioriTabIndicator`, `ShioriTabSplashFactory`).
  - Chuyển trang Shared Axis trên trục X (±30px trượt + mờ dần `280ms` trên Android/Windows/Linux; giữ Cupertino trên iOS/macOS) trong `src\mangayomi-0.9.96\lib\router\router.dart` & `theme.dart`.

---

## 7. Thành phần cần Flutter 3.50 / `material_ui` & Cách thay thế trên Flutter 3.47.6

| Thành phần ở v0.9.96 | Phụ thuộc Flutter 3.50 / gói ngoài | Cách thay thế tương thích Flutter 3.47.6 / Dart 3.13 (`overlay\pubspec.yaml`) |
|---|---|---|
| `import 'package:material_ui/material_ui.dart'` (hầu hết widget UI) | Gói `material_ui` tách riêng của Flutter 3.50 | Dùng `import 'package:flutter/material.dart';` chuẩn của SDK Flutter 3.47.6. |
| `LegacyMaterialBridge` & `MaterialUiCompatibilityBridge` (`lib/utils/legacy_material.dart`) | Chỉ sinh ra để nối `material_ui` với thư viện dùng `flutter/material.dart` | **Bỏ qua** trên 3.47.6 vì toàn app và `bot_toast`/`table_calendar` đều dùng chung một thư viện `flutter/material.dart`. |
| `appLocalizationsDelegates` (`lib/l10n/l10n_delegates.dart`) | Lấy `GlobalMaterialLocalizations` từ `material_ui` | Giữ `AppLocalizations.localizationsDelegates` (đã gồm `flutter_localizations` trong `overlay\pubspec.yaml`). |
| `import 'package:shiori/shiori.dart'` | Local path package `packages/shiori` (không có trong `overlay\pubspec.yaml`) | Hiện thực độc lập dưới `lib/yomihub/ui/mangayomi_v2/` (`mv2_theme.dart`, `mv2_nav_shell.dart`, `mv2_manga_card.dart`, `mv2_section_header.dart`) không cần sửa `pubspec.yaml`. |
| `Symbols.*_rounded` & `Icon(..., fill: 1)` (`material_symbols_icons`) | Gói `material_symbols_icons` (không có trong `overlay\pubspec.yaml`) | Dùng cặp `Icons.*_outlined` / `Icons.*_rounded` hoặc `Icons.*` của `material.dart`; với icon không có bản đặc (`history`, `more_horiz`), dùng `Shadows` nhẹ hoặc đổi màu `primary`/`onSecondaryContainer` như `FloatingNavItem`. |
| Font `packages/shiori/Figtree` (`Figtree-Variable.ttf`) | Asset font đóng gói trong `packages/shiori` | Trên 3.47.6 không thêm font vào `pubspec.yaml` khi staging: dùng `fontFamily` từ `appFontFamilyProvider` hoặc `GoogleFonts.figtree().fontFamily` bọc `try/catch` (fallback về font hệ thống khi ngoại tuyến). |
| `ShioriTabIndicator`, `ShioriTabSplashFactory`, `ShioriSegmentedControl` | Lớp thuộc `package:shiori` | Hiện thực thuần Flutter bằng `Decoration` + `BoxPainter` (`Canvas.drawRRect`), `AnimatedAlign` + `FractionallySizedBox` + `StadiumBorder` trong `mv2_theme.dart` và `mv2_nav_shell.dart`. |
| `AnimationStyle`, `Row(spacing:)`, `Color.withValues(alpha:)`, `MediaQuery.maybeDisableAnimationsOf` | Có sẵn từ Flutter 3.22–3.27 | **Chạy trực tiếp trên Flutter 3.47.6**, không cần thay thế (đã kiểm chứng tồn tại trong `overlay\lib\yomihub\ui\shiori\shiori_tokens.dart` và `liquid_glass.dart`). |
| Tương tác với YomiHub `LiquidGlass` (`overlay\lib\yomihub\ui\liquid_glass.dart`) | Khác với v0.9.96 (chỉ có blur ở `FloatingNavBar`) | Gọi `applyLiquidGlass(theme, glass)` trên `Mv2Theme` và bọc `LiquidGlassBar(area: 'rail' | 'nav')` cho `NavigationRail` / `NavigationBar` để giữ đồng bộ hiệu ứng kính của YomiHub. |
