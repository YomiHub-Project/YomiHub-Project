# Kiểm toán UI che/đè/tràn — YomiHub 0.6.6 (`overlay/lib/`)

**Người rà soát**: `ui-auditor` (Antigravity, R2-1 Phần D đợt 2)  
**Thời điểm rà soát**: 25/11/2026 22:08 (+07)  
**Phạm vi**: `overlay/lib/` trên cả 3 giao diện **Old Version (classic)**, **Shiori (modern)**, **New Version (mv2)**, cho **Android** (gồm màn nhỏ `360×640`) và **Windows** (gồm cửa sổ hẹp `800 px`).  
**Phương pháp**: Kiểm tra tĩnh trực tiếp mã nguồn qua `git ls-files`, `git grep` và đọc mã nguồn tại chỗ; xác minh toàn bộ bản vá bằng `git apply --check` (không sửa `overlay/`, không chạy `flutter`/`dart`/`gradle`).

---

## 1. Đánh giá phần sửa gốc của Claude (`mv2_nav_shell.dart`) & hệ thống insets

- **Đã sửa sạch**: Trong `overlay/lib/yomihub/ui/mangayomi_v2/mv2_nav_shell.dart:339-354`, `Mv2NavShell` đã đổi `Scaffold(extendBody: false)` và truyền `Mv2FloatingNavScope(enabled: false)` (tương tự `mv2_adaptive.dart:1476`). Vì `body` kết thúc phía trên `Mv2FloatingNavBar`, mục cuối các màn hình chính (như **"Giới thiệu"** ở `more_screen.dart:181-187`) không còn bị thanh điều hướng nổi che.
- **Tương tác với `Shiori` & `Old Version`**: `main_screen.dart:593-622` dùng `Scaffold(extendBody: false)` với `bottomNavigationBar: _MobileBottomNavigation(...)` (gồm `SafeArea(top: false, child: ShioriFloatingNavBar(...))` ở `main_screen.dart:1410-1421` và `NavigationBar` ở `1440`), nên nội dung chính cũng kết thúc phía trên thanh điều hướng.
- **Tương tác với `YomiSystemInsets`**: `main.dart:542` bọc toàn bộ cây `Navigator`/`Overlay` trong `YomiSystemInsets` (`overlay/lib/yomihub/ui/system_insets.dart:15-51`), giúp màn hình và sheet/dialog nằm trên phím điều hướng Android.
- **Tác dụng phụ phát hiện**: Việc `Mv2FloatingNavScope.enabledOf(context)` luôn trả `false` làm `BookshelfHomeScreen` (`bookshelf_home_screen.dart:196-197`) chỉ chừa `bottomInset = 16 px` thay vì chừa chỗ cho `FloatingActionButton.extended` ("Quét mã vạch").

---

## 2. Tổng hợp kết quả theo mức độ rủi ro

| Mức độ | Số lượng | Nhóm vấn đề chính |
|---|---:|---|
| **Cao** | 10 | FAB đè mục cuối danh sách (6), `Row` tràn ngang/ép chữ trên màn `360 px` (3), hộp thoại cố định chiều cao `380–420 px` tràn trên `360×640` khi mở bàn phím (1 nhóm gồm 4 tệp) |
| **TB** | 7 | `Row` tràn ngang trong xem trước chuyển nguồn, dialog thiếu cuộn khi bật bàn phím / tràn `SegmentedButton`, nhãn chồng chữ trên thẻ bìa `Mv2MangaCard`, nhãn thời gian đọc chạm `TtsPlayerBar`, cột nút `YomiShorts` dài quá chiều cao ngang, `SourcesScreen` rỗng thiếu cuộn |
| **Thấp** | 2 | `Row(children: [Text(...)])` trong `RadioListTile` settings, `showModalBottomSheet` thiếu `SafeArea`/`viewInsets` phụ trợ |
| **Tổng** | **19 mục** | (13 mục được vá sạch trong 3 tệp `patches_066/ui_*.diff`) |

---

## 3. Chi tiết từng phát hiện

### Nhóm A — Nút nổi (`FloatingActionButton`) đè lên mục cuối danh sách

#### UI-01 [Cao] `overlay/lib/yomihub/bookshelf/ui/bookshelf_home_screen.dart:196-197, 296-303, 404, 969, 1066, 1118, 1269, 1304, 1456`
- **Màn hình & Giao diện**: Tủ Sách Cá Nhân (`BookshelfHomeScreen`) — Old Version / Shiori / New Version (`mv2`).
- **Nền tảng**: Android & Windows.
- **Nguyên nhân**: Sau sửa gốc `Mv2FloatingNavScope(enabled: false)` ở `mv2_nav_shell.dart:340`, biến `floatingNav = Mv2FloatingNavScope.enabledOf(context)` luôn là `false`, nên `bottomInset = MediaQuery.paddingOf(context).bottom + (floatingNav ? 82 : 16)` rơi về `16 px`. Trong khi đó `Scaffold` luôn gắn `floatingActionButton: FloatingActionButton.extended` ("Quét mã vạch", cao ~56 px + lề 16 px ≈ 72 px). Khoảng đệm đáy 16 px ở cả 6 tab (`_buildHomeTab`, `_buildShelfTab` grid & list, `_buildLatestTab`, `_buildLimitedTab`, `_buildShoppingTab`, `_buildStatsTab`) khiến FAB che khuất các nút hành động góc phải dưới của mục cuối cùng (`+` ở Mới nhất, `Xoá`/`Đã mua` ở Cần mua, `Đã trả`/`>` ở Thống kê).
- **Đề xuất sửa**: Đổi `bottomInset` thành `MediaQuery.paddingOf(context).bottom + (floatingNav ? 148 : 88)` (đã vá trong `patches_066/ui_01_fab_bottom_padding.diff`).

#### UI-02 [Cao] `overlay/lib/modules/more/settings/browse/source_repositories.dart:115, 280-289`
- **Màn hình & Giao diện**: Cài đặt › Duyệt › Quản lý URL kho tiện ích (`SourceRepositories`) — Old / Shiori / New Version.
- **Nền tảng**: Android & Windows.
- **Nguyên nhân**: `Scaffold` có `floatingActionButton: FloatingActionButton.extended` ("Thêm"), nhưng `SuperListView.builder` không đặt `padding` đáy (mặc định `0`). Khi cuộn xuống cuối danh sách, hàng nút ở góc phải dưới thẻ kho cuối cùng (nhất là nút xoá `Icons.delete_outlined` ở dòng 249-253) bị FAB đè trực tiếp.
- **Đề xuất sửa**: Thêm `padding: const EdgeInsets.only(bottom: 96),` cho `SuperListView.builder` (đã vá trong `patches_066/ui_01_fab_bottom_padding.diff`).

#### UI-03 [Cao] `overlay/lib/modules/more/settings/player/custom_button_screen.dart:55, 162-173`
- **Màn hình & Giao diện**: Cài đặt › Trình phát › Nút tuỳ chỉnh (`CustomButtonScreen`) — Old / Shiori / New Version.
- **Nền tảng**: Android & Windows.
- **Nguyên nhân**: `Scaffold` gắn `floatingActionButton: FloatingActionButton.extended` ("Thêm"), nhưng `ReorderableListView.builder` không có `padding` đáy. Ba nút bên phải hàng cuối cùng (`star`, `mode_edit_outlined`, `delete_outline`, dòng 89-115) bị FAB che khi danh sách dài.
- **Đề xuất sửa**: Thêm `padding: const EdgeInsets.only(bottom: 96),` cho `ReorderableListView.builder` (đã vá trong `patches_066/ui_01_fab_bottom_padding.diff`).

#### UI-04 [Cao] `overlay/lib/yomihub/extensions/merge_screen.dart:361-365, 369`
- **Màn hình & Giao diện**: Thêm › Hợp nhất tiện ích (`ExtensionMergeScreen`) — Old / Shiori / New Version.
- **Nền tảng**: Android & Windows.
- **Nguyên nhân**: `Scaffold` gắn `floatingActionButton: FloatingActionButton.extended` ("Tự chọn tiện ích"), trong khi `ListView` chỉ đặt `padding: const EdgeInsets.only(bottom: 24)`. Khoảng 24 px nhỏ hơn chiều cao FAB (~72 px), làm nút `FilledButton.icon` ("Hợp nhất" / "Lưu thay đổi", dòng 545-549) ở cuối thẻ nhóm cuối cùng bị FAB che.
- **Đề xuất sửa**: Tăng lên `padding: const EdgeInsets.only(bottom: 96),` (đã vá trong `patches_066/ui_01_fab_bottom_padding.diff`).

#### UI-05 [Cao] `overlay/lib/modules/more/download_queue/download_queue_screen.dart:107-125, 152-154`
- **Màn hình & Giao diện**: Thêm › Hàng đợi tải xuống (`DownloadQueueScreen`) — Old / Shiori / New Version.
- **Nền tảng**: Android & Windows.
- **Nguyên nhân**: (1) `ReorderableListView.builder` không có `padding` đáy dù có `floatingActionButton: CustomFloatingActionBtn(...)`, khiến nút `more_vert` (dòng 220-257) của mục tải cuối cùng bị FAB che khuất; (2) Mỗi hàng dùng `SizedBox(height: 60)` cố định cho `Column` gồm 2 dòng chữ + `LinearProgressIndicator`, dễ tràn nhẹ nếu cỡ chữ hệ thống phóng to.
- **Đề xuất sửa**: Thêm `padding: const EdgeInsets.only(bottom: 96),` cho `ReorderableListView.builder` (đã vá trong `patches_066/ui_01_fab_bottom_padding.diff`), và cân nhắc bỏ `height: 60` cứng ở dòng 154.

#### UI-06 [Cao] `overlay/lib/modules/manga/detail/manga_detail_view.dart:377` (kèm `manga_details_view.dart:179`)
- **Màn hình & Giao diện**: Chi tiết truyện / phim / novel (`MangaDetailView`) — Old / Shiori / New Version.
- **Nền tảng**: Android & Windows.
- **Nguyên nhân**: `MangaDetailsView` đặt `floatingActionButton: CustomFloatingActionBtn(...)` ("Đọc"/"Xem"/"Tiếp tục"), nhưng `SliverPadding` quanh danh sách chương trong `MangaDetailView` chỉ có `padding: const EdgeInsets.only(top: 0, bottom: 60)` — nhỏ hơn chiều cao FAB + lề (~72 px), làm nút tải xuống ở góc phải chương cuối bị FAB đè một phần.
- **Đề xuất sửa**: Đổi `bottom: 60` thành `bottom: 96` (đã vá trong `patches_066/ui_01_fab_bottom_padding.diff`).

---

### Nhóm B — `Row` thiếu `Expanded`/`Flexible` gây tràn ngang hoặc ép xuống dòng

#### UI-07 [Cao] `overlay/lib/modules/manga/reader/widgets/image_actions_dialog.dart:103-131, 188-209`
- **Màn hình & Giao diện**: Sheet thao tác ảnh trang đọc (`ImageActionsDialog`) — Old / Shiori / New Version.
- **Nền tảng**: Android (đặc biệt màn hẹp `360 px`) & Windows cửa sổ hẹp.
- **Nguyên nhân**: `Row` chia 4 `_ActionButton` bằng `Expanded`, nhưng mỗi `_ActionButton` lại có `Padding(padding: EdgeInsets.all(15))` bọc ngoài `ElevatedButton` (có sẵn padding ngang ~16–24 px mỗi bên). Trên màn hình rộng `360 px`, mỗi ô chỉ còn `90 - 30 - ~32 = ~28 px` cho văn bản, làm nhãn ("Đặt làm ảnh bìa", "Chia sẻ", "Lưu", "Tìm ảnh") bị bẻ từng chữ xuống dòng hoặc tràn. (Đây là mục tồn đọng từ `TECHNICAL_UPDATE_NOTES.md:3997`.)
- **Đề xuất sửa**: Thu gọn padding ngoài còn `EdgeInsets.symmetric(horizontal: 4, vertical: 8)`, `ElevatedButton` dùng `padding: EdgeInsets.symmetric(horizontal: 4, vertical: 10), minimumSize: Size.zero`, và `Text(..., textAlign: TextAlign.center, maxLines: 2, overflow: TextOverflow.ellipsis, style: TextStyle(fontSize: 12))` (đã vá trong `patches_066/ui_02_narrow_row_overflow.diff`).

#### UI-08 [Cao] `overlay/lib/modules/manga/detail/widgets/chapter_list_tile_widget.dart:170-238`
- **Màn hình & Giao diện**: Danh sách chương/tập (`ChapterListTileWidget`) — Old / Shiori / New Version.
- **Nền tảng**: Android (`360 px`) & Windows cửa sổ hẹp.
- **Nguyên nhân**: Dòng phụ (`subtitle`) đặt trực tiếp các `Text` ngày tải, tiến độ, tên nhóm dịch (`scanlator`) và dung lượng tải trong `Row(children: [...])` mà không có bất kỳ `Flexible`/`Expanded` nào. Khi tên nhóm dịch dài hoặc đủ 4 mục trên màn `360 px`, `Row` bị tràn ngang (`RenderFlex overflowed`).
- **Đề xuất sửa**: Đặt `mainAxisSize: MainAxisSize.min` cho các cụm phụ và bọc cụm `scanlator` trong `Flexible` + `Text(..., maxLines: 1, overflow: TextOverflow.ellipsis)` (đã vá trong `patches_066/ui_02_narrow_row_overflow.diff`).

#### UI-09 [Cao] `overlay/lib/modules/browse/sources/widgets/source_list_tile.dart:96-148`
- **Màn hình & Giao diện**: Duyệt › Nguồn (`SourceListTile`) — Old / Shiori / New Version.
- **Nền tảng**: Android (`360 px`).
- **Nguyên nhân**: `ListTile` giữ cố định `trailing: SizedBox(width: 150, ...)` (nút Mới nhất + Ghim), nên trên màn hình `360 px` phần `subtitle` chỉ còn ~93–105 px. Trong `subtitle: Row(children: [Builder(...), if (source.isNsfw) ...])`, cả cụm chọn ngôn ngữ (`Row(mainAxisSize: MainAxisSize.min)` chứa icon + `completeLanguageName` + mũi tên) lẫn nhãn `NSFW` đều không bọc `Flexible`. Khi ngôn ngữ dài (vd. `Portuguese (Brazil)`, `Vietnamese`) đi kèm `NSFW`, `Row` tràn ngang.
- **Đề xuất sửa**: Bọc `Builder` trong `Flexible`, bọc `label` trong `Flexible` và thêm `maxLines: 1, overflow: TextOverflow.ellipsis` (đã vá trong `patches_066/ui_02_narrow_row_overflow.diff`).

#### UI-10 [TB] `overlay/lib/modules/manga/detail/widgets/migrate_screen.dart:364-393`
- **Màn hình & Giao diện**: Xem trước chuyển nguồn (`MigrationScreen`) — Old / Shiori / New Version.
- **Nền tảng**: Android (`360 px`) & Windows hẹp.
- **Nguyên nhân**: `subtitle: Row(children: [Text(dateUpload), if (scanlator) Row([Text(' • '), Text(scanlator)])])` trong `AlertDialog` không có `Flexible`, tràn ngang khi tên `scanlator` dài.
- **Đề xuất sửa**: Bọc phần `scanlator` bằng `Flexible` và `Text(..., maxLines: 1, overflow: TextOverflow.ellipsis)` (đã vá trong `patches_066/ui_02_narrow_row_overflow.diff`).

#### UI-11 [Thấp] `overlay/lib/modules/more/settings/appearance/appearance_screen.dart:447-450, 514-520` & `overlay/lib/modules/more/settings/reader/reader_screen.dart:104-114, 170-179, 236-245`
- **Màn hình & Giao diện**: Cài đặt › Giao diện / Trình đọc (`AlertDialog` chọn ngày giờ, chế độ đọc, kiểu thu phóng, màu nền) — Old / Shiori / New Version.
- **Nền tảng**: Android (`360 px`).
- **Nguyên nhân**: Nhiều `RadioListTile` đặt `title: Row(children: [Text(...)])` không bọc `Expanded`/`Flexible` bên trong dialog rộng `context.width(0.8)`. Nếu chuỗi bản địa hoá dài hơn chiều rộng còn lại (~200 px), `Row` sẽ tràn ngang.
- **Đề xuất sửa**: Bỏ `Row` thừa để dùng trực tiếp `Text(...)` hoặc bọc `Expanded(child: Text(...))`.

---

### Nhóm C — Hộp thoại / Sheet chiều cao cố định hoặc thiếu cuộn trên màn `360×640`

#### UI-12 [Cao] Các `AlertDialog` chọn hợp nhất có `height: 380–420` cố định
- `overlay/lib/modules/more/data_and_storage/widgets/source_management_tiles.dart:662-664` (`_manualMergeManga`, `height: 400`)
- `overlay/lib/yomihub/extensions/merge_screen.dart:163-165` (`_pickCustom`, `height: 420`)
- `overlay/lib/yomihub/merge/content_merge_screen.dart:372-374` (`height: 380`)
- `overlay/lib/yomihub/merge/extension_merge_screen.dart:294-296` (`height: 380`)
- **Màn hình & Giao diện**: Dữ liệu & Lưu trữ / Hợp nhất tiện ích / Hợp nhất nội dung — Old / Shiori / New Version.
- **Nền tảng**: Android (`360×640`, đặc biệt khi bàn phím ảo bật lên).
- **Nguyên nhân**: Cả 4 `AlertDialog` đều gán `SizedBox(width: double.maxFinite, height: 380/400/420)` chứa `TextField` tìm kiếm + `Expanded(ListView)`. Trên màn `360×640`, khi chạm vào `TextField` làm bàn phím chiếm ~260–300 px, phần khung còn lại chỉ ~340–380 px. Cộng thêm tiêu đề, hàng nút `actions` và `insetPadding` (48 px), hộp thoại cố định `380–420 px` sẽ tràn dọc hoặc che khuất hàng nút xác nhận.
- **Đề xuất sửa**: Tính chiều cao theo phần hiển thị thực tế khi trừ bàn phím: `((MediaQuery.sizeOf(ctx).height - MediaQuery.viewInsetsOf(ctx).bottom) * 0.52).clamp(160.0, <max>)` (đã vá cả 4 tệp trong `patches_066/ui_03_dialog_height_360x640.diff`).

#### UI-13 [TB] `overlay/lib/yomihub/bookshelf/ui/bookshelf_dialogs.dart:680-692, 975-988, 1384-1443` (`showBsAddWishDialog`, `showBsVolumeEditDialog`, `showBsBulkSelectDialog`)
- **Màn hình & Giao diện**: Các hộp thoại Tủ Sách Cá Nhân — Old / Shiori / New Version.
- **Nền tảng**: Android (`360×640`).
- **Nguyên nhân**: (1) `showBsAddWishDialog` (dòng 1384-1443) dùng `Column(mainAxisSize: MainAxisSize.min)` chứa 2 `TextField`, `DropdownButtonFormField` và `SegmentedButton` mà không bọc `SingleChildScrollView`, nên dễ tràn dọc khi bật bàn phím trên `360×640`; (2) `SegmentedButton<BsEdition>` với 3 nhãn tiếng Việt ("Bản thường", "Bản Limited", "Bản đặc biệt") trong `AlertDialog` rộng ~232 px dễ ép vỡ/xuống dòng chữ.
- **Đề xuất sửa**: Bọc `Column` trong `SingleChildScrollView` ở `showBsAddWishDialog`, và đặt `maxLines: 1, overflow: TextOverflow.ellipsis` cho nhãn `ButtonSegment` ở cả 3 hộp thoại (đã vá trong `patches_066/ui_03_dialog_height_360x640.diff`).

#### UI-14 [TB] `overlay/lib/yomihub/bookshelf/ui/bookshelf_feed_ui.dart:274-290` (`showBsCoverMatch`)
- **Màn hình & Giao diện**: Tủ Sách Cá Nhân › Nhận diện bìa bằng ảnh — Old / Shiori / New Version.
- **Nền tảng**: Android (`360×640`).
- **Nguyên nhân**: Trả về `Column(mainAxisSize: MainAxisSize.min)` gồm ảnh xem trước `height: 140` và danh sách `ListTile` kết quả mà không bọc `SingleChildScrollView`. Khi có ≥3–4 kết quả trên màn `360×640`, nội dung tràn dọc khỏi `AlertDialog`.
- **Đề xuất sửa**: Bọc `Column` bằng `SingleChildScrollView` (đã vá trong `patches_066/ui_03_dialog_height_360x640.diff`).

#### UI-15 [TB] `overlay/lib/modules/browse/sources/sources_screen.dart:104-154`
- **Màn hình & Giao diện**: Duyệt › Nguồn (trạng thái chưa cài nguồn) — Old / Shiori / New Version.
- **Nền tảng**: Android (xoay ngang) & Windows (cửa sổ thấp).
- **Nguyên nhân**: Khi `sources.isEmpty`, màn hình dựng `Column(mainAxisAlignment: MainAxisAlignment.center, ...)` gồm `ExtensionServerWarningBanner` (Windows), thông báo, nút "Hiện tiện ích" và `SourceListTile` cục bộ mà không có `SingleChildScrollView`, dễ tràn dọc trên màn thấp.
- **Đề xuất sửa**: Bọc bằng `Center(child: SingleChildScrollView(child: Column(...)))`.

---

### Nhóm D — `Positioned` / `Stack` đè nội dung & `showModalBottomSheet`

#### UI-16 [TB] `overlay/lib/yomihub/ui/mangayomi_v2/mv2_manga_card.dart:222-256, 334-354`
- **Màn hình & Giao diện**: Thư viện / Lịch sử / Tìm kiếm lưới thu gọn (`!isComfortableGrid && !isCoverOnly`) — **New Version (`mv2`)**.
- **Nền tảng**: Android & Windows.
- **Nguyên nhân**: Trong `Stack` của `Mv2MangaCard`, khi `showOverlayTitle` bật, hộp tiêu đề chiếm 70 px ở đáy thẻ (`Positioned(left: 0, right: 0, bottom: 0)`). Nhưng `sourceLabel` (`PositionedDirectional(bottom: 4, start: 4)`) và `showContinueButton` (`PositionedDirectional(bottom: 8, end: 8)`) cũng ghim ở đáy thẻ, đè trực tiếp lên tên truyện khi bật nhãn nguồn hoặc nút đọc tiếp.
- **Đề xuất sửa**: Khi `showOverlayTitle == true`, nâng khoảng `bottom` của `sourceLabel` và `showContinueButton` lên phía trên vùng chữ hoặc đưa `sourceLabel` vào dòng phụ dưới tên truyện.

#### UI-17 [TB] `overlay/lib/modules/novel/novel_reader_view.dart:1360-1404`
- **Màn hình & Giao diện**: Trình đọc tiểu thuyết (`NovelReaderView`) — Old / Shiori / New Version.
- **Nền tảng**: Android & Windows.
- **Nguyên nhân**: Trong `Stack`, nhãn ước tính thời gian đọc đặt ở `Positioned(bottom: 124, right: 12)` trong khi `TtsPlayerBar` đặt ở `Positioned(bottom: _isView ? 145 : 0, left: 0, right: 0)`. Khi cả `_isView`, `showReadingTime` và `_showTts` đều bật, cạnh trên của nhãn thời gian đọc (`124..~148`) đè lên mép dưới `TtsPlayerBar` (`145..`). Ngoài ra khi `_isView == false`, `TtsPlayerBar` ở `bottom: 0` che các dòng văn bản cuối khung.
- **Đề xuất sửa**: Khi `_showTts` bật, dịch `bottom` của nhãn thời gian đọc lên trên `TtsPlayerBar` (ví dụ `_showTts ? 210 : 124`) hoặc tạm ẩn khi thanh TTS mở.

#### UI-18 [TB] `overlay/lib/yomihub/player/yomi_shorts.dart:493-542`
- **Màn hình & Giao diện**: YomiShorts (`YomiShortsScreen`) — Old / Shiori / New Version.
- **Nền tảng**: Android (màn thấp / xoay ngang) & Windows (cửa sổ thấp).
- **Nguyên nhân**: Cột nút phải (`Positioned(right: 8, bottom: 24)`) xếp 6 nút `_side(...)` (~59 px/nút ≈ 354 px) theo chiều dọc cố định, vượt quá chiều cao khả dụng dưới `AppBar` nếu chiều cao cửa sổ ~360 px.
- **Đề xuất sửa**: Đặt cụm nút trong `SafeArea` + `ConstrainedBox`/`SingleChildScrollView` hoặc giảm `padding` giữa các nút khi `MediaQuery.sizeOf(context).height < 520`.

#### UI-19 [Thấp] `overlay/lib/yomihub/vpn/vpn_screen.dart:1225-1243`, `overlay/lib/yomihub/reader/ebook_reader_screen.dart:518-538`, `overlay/lib/modules/manga/home/manga_home_screen.dart:285-328, 742-803`
- **Màn hình & Giao diện**: Các modal bottom sheet chọn máy chủ Urban VPN, tìm trong ebook, tìm kiếm đã lưu, bộ lọc nguồn (`YomiFilterSheet`) — Old / Shiori / New Version.
- **Nền tảng**: Android (đặc biệt khi mở bàn phím trong `YomiFilterSheet`).
- **Nguyên nhân**: Dù `YomiSystemInsets` bọc `Navigator` trên Android, các sheet trên vẫn thiếu `SafeArea(top: false)` (quan trọng nếu chạy trên iOS hoặc thiết bị có inset riêng) và `manga_home_screen.dart:760` cố định `height: MediaQuery.of(context).size.height * 0.85` không cộng/trừ `viewInsets.bottom` khi nhập từ khoá lọc.
- **Đề xuất sửa**: Bọc `SafeArea(top: false)` và dùng `Padding(padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(ctx).bottom))` cho `YomiFilterSheet`.

---

## 4. Bản vá unified diff đã tạo và kiểm tra `git apply --check`

Thư mục: `D:\A.I Project\A.I Project - YomiHub Project\YomiHub-Project\audit\audit-0.6.6\antigravity\patches_066\`

| Tệp patch | Nội dung vá | Kết quả `git apply --check` |
|---|---|---|
| `ui_01_fab_bottom_padding.diff` | Đệm đáy thoát FAB cho `bookshelf_home_screen.dart`, `source_repositories.dart`, `custom_button_screen.dart`, `merge_screen.dart`, `download_queue_screen.dart`, `manga_detail_view.dart` (UI-01 → UI-06) | **EXIT 0** |
| `ui_02_narrow_row_overflow.diff` | Chống ép dòng/tràn `Row` trên màn hẹp `360 px` cho `image_actions_dialog.dart`, `chapter_list_tile_widget.dart`, `source_list_tile.dart`, `migrate_screen.dart` (UI-07 → UI-10) | **EXIT 0** |
| `ui_03_dialog_height_360x640.diff` | Chiều cao thích ứng bàn phím + `SingleChildScrollView` + chống tràn `SegmentedButton` cho `source_management_tiles.dart`, `merge_screen.dart`, `content_merge_screen.dart`, `extension_merge_screen.dart`, `bookshelf_dialogs.dart`, `bookshelf_feed_ui.dart` (UI-12 → UI-14) | **EXIT 0** |
| **Gộp cả 3 file cùng lúc** | `git apply --check ui_01_fab_bottom_padding.diff ui_02_narrow_row_overflow.diff ui_03_dialog_height_360x640.diff` | **EXIT 0** |

> Lưu ý: Chỉ kiểm tra bằng `git apply --check`, tuyệt đối không áp vào `overlay/`.
