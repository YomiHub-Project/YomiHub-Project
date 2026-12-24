# Nhóm V — Màn hình TV (`kIsTvBuild`) & Android 6 (API 23) — YomiHub 0.7.4 (Lượt r2)

> **Phạm vi:** CHỈ ĐỌC VÀ SOẠN. Không chạy `flutter`/`gradle`/`dart`/máy ảo/`adb`. Mọi khẳng định kèm `tệp:dòng` đã mở kiểm thật trên nhánh hiện tại. Chỗ chưa kiểm được ghi rõ lý do. Không ghi "ĐẠT" thay cho chạy thử thiết bị.
> **Đối chiếu:** `audit/audit-0.7.4/claude/TV_r6_074.md` (gồm r6, bổ sung 05:12–05:23 và r8 06:45) + `audit/audit-0.7.4/antigravity/S/STATUS_SHEETS_074.md`.

---

## Tóm tắt nhanh

| Hạng mục | Số lượng | Ghi chú chính |
|---|---:|---|
| Màn hình/tab/hộp thoại TV chưa ghi là đã thử trong `TV_r6_074.md` | **24** (chưa kể các trang con Cài đặt vì r8 chỉ ghi "9 trang con Cài đặt đạt" mà không nêu tên) | 7 mục lõi/đang dở + 7 trang con Duyệt/Chi tiết + 10 công cụ ở Thêm/Thư viện |
| Vấn đề D-pad / Back / Focus thật tìm thấy trong mã TV | **7** vấn đề (2 chặn/cao, 4 nên sửa, 1 nhỏ) + **1** lỗi r6 đã có vá chờ thử lại (`manga_home_screen.dart:816-824`) + **1** hộp chờ kết luận (`shader_keep_dialog.dart`) | Nặng nhất: `web_player.dart` không mở lại được thanh điều khiển bằng D-pad sau khi tự ẩn; `yomi_shorts.dart` không có xử lý phím remote nào |
| Tệp Kotlin đã rà trong `overlay/android/app/src/main/kotlin/` | **13/13** tệp | Không thấy lời gọi API > 23 trần gây văng ngay lúc mở app; **3 chỗ chặn `SDK_INT < 24`** trong `overlay` được script vá thành `< 23` trong `build23`; vài ghi chú chữ ký/import (`MainActivity.kt:65`, `YomiHealth.kt:8-9,141`, `YomiIReader.kt:117`) |
| Lỗi/lỗ hổng ở `scripts/build/build_074_android6.ps1` & đầu vào A6 | **1 chặn**, **2 nên sửa**, **2 nhỏ/chưa kiểm** | **Chặn:** `tor-android-0.4.9.13-yh23.aar` tái dựng 15/12/2026 chỉ đổi minSdk 24→23 (`AAR_YH23_README.md:5`), không ghi nhận đã vá `FileObserver(File)` (API 29) trong khi script bỏ chặn Tor |

---

## Phần 1 — TV (`kIsTvBuild` / `isTv`)

### 1.1. Các màn hình bị ẩn/loại khỏi TV (để loại trừ khỏi danh sách thử)
Theo `overlay/lib/router/router.dart:107-113,200-231,272-292,316-359`, `overlay/lib/modules/more/more_screen.dart:18,87,124`, `overlay/lib/modules/more/settings/settings_screen.dart:53-83,220`:
- `/MangaLibrary`, `/NovelLibrary`, `/playBooks`, `/booru`, `/bookshelf`, `/mangaReaderView`, `/novelReaderView`, `/ebookPdf`, `/playBooksSettings`, `/booruSettings`, `/readerMode`, `/novelReaderMode`, `/ExtensionLang` (khác `anime`), `/sourceFilter` (khác `anime`), `/downloadQueue`, `WinDiagScreen` (chỉ Windows).

### 1.2. Đã ghi nhận trong `TV_r6_074.md` (không tính là chưa thử)
- r6: viền tiêu điểm trên Thư viện, Cập nhật, Duyệt (tab Nguồn), tổng quan nguồn (`source_overview.dart`), Lịch sử, Thêm, Cài đặt, Sao lưu, trang chi tiết, hộp danh mục, thanh điều khiển & bảng cài đặt trình phát; Thông báo (`YhNotificationsScreen`); mở được `ErrorReportsScreen`.
- r8: mở phim `hwdec auto` 6 lần, đổi chất lượng giữa phim, thanh trượt, Back trong trang Shader, "9 trang con Cài đặt" (**không liệt kê tên 9 trang** → ghi chú ở mục 1.4).

### 1.3. Từng màn hình TV CHƯA được ghi là đã thử (24 màn hình/tab/hộp thoại)

#### A. Nhóm ưu tiên cao — chưa thử / lỗi r6–r8 / chưa kết luận (7 mục)

| # | Màn hình / Route | Trạng thái `TV_r6_074.md` | Kiểm tra D-pad, OK, Back trong mã (`tệp:dòng`) | Mức độ vấn đề |
|---:|---|---|---|---|
| 1 | **Trình phát Web** (`WebPlayer`, mở khi YouTube ngắt > 1 phút) | Chờ thử r14 (sửa `db3c66f`/`6f49fb6`) | **LỖI THẬT:** không có `Focus`/`onKeyEvent` bao ngoài. Thanh điều khiển `_ui` (Back, PiP, Phát, chọn máy chủ) chỉ bật/tắt bằng `GestureDetector` dải cảm ứng 36px ở đỉnh màn hình (`overlay/lib/yomihub/player/web_player.dart:573-582`) → khi `_ui` tự ẩn, người dùng remote TV **không thể** mở lại hay bấm chọn máy chủ/PiP. Ngoài ra `PopScope` (`web_player.dart:444-449`) chặn Back để vào PiP khi `YomiPip.backToPip` bật | **Chặn (TV)** |
| 2 | **Short Video** (`YomiShortsScreen`, mở từ nút `Short` ở `source_overview.dart` / `MangaHomeScreen`) | Chưa thử | **LỖI THẬT:** không có `Focus`, `autofocus`, `onKeyEvent`, hay `Shortcuts` trong toàn bộ `build()` (`overlay/lib/yomihub/player/yomi_shorts.dart:450-689`). Phát/tạm dừng là `GestureDetector.onTap` (`yomi_shorts.dart:513-520`) và mở chi tiết là `onDoubleTap` (`yomi_shorts.dart:521-530`) — remote không bấm tới. `PageView.builder` dọc (`yomi_shorts.dart:463-469`) không bắt Lên/Xuống (chỉ có nút cạnh `Tiếp` `yomi_shorts.dart:618-621`, không có nút `Trước`). Thanh trên (`yomi_shorts.dart:475-503`) và 6 nút `InkWell` bên phải (`yomi_shorts.dart:583-687`) không có viền tiêu điểm TV/autofocus. Back dùng `Navigator.pop` mặc định (không bị bẫy) | **Chặn (TV)** |
| 3 | **Duyệt › tab Tiện ích** (`ExtensionScreen`) | Chưa thử (`TV_r6_074.md:18,25`) | `ExtensionListTileWidget._buildTvRow` dùng `TvListRow` + 2–3 `TvRowButton` riêng cho tên / Cài đặt-Cập nhật / Gỡ cài đặt (`overlay/lib/modules/browse/extension/widgets/extension_list_tile_widget.dart:296-355`), hỗ trợ OK qua `tvIsSelectKey`. Nút `Cập nhật tất cả` là `ElevatedButton` (`overlay/lib/modules/browse/extension/extension_screen.dart:209`). Back bình thường | Không thấy bẫy trong mã (cần thử thật) |
| 4 | **Duyệt › tab Đề xuất** (`YomiSuggestionsView`) | Chưa thử (`TV_r6_074.md:18,25`) | `_SuggestionCard` có `Focus`, viền màu nhấn và `onKeyEvent` xử lý `tvIsSelectKey` → `_open()` (`overlay/lib/yomihub/browse/yomi_suggestions.dart:569-587`). **Thiếu sót:** `_quickAddToLibrary` chỉ gắn ở `InkWell.onLongPress` (`yomi_suggestions.dart:605`), remote giữ OK không kích hoạt được. Chip lọc nhãn (`ChoiceChip`, dòng `457-470`), nút làm mới (`440`) và nút trống `Mở Tiện ích` (`402`) không có `autofocus` / viền TV riêng | **Nên sửa** |
| 5 | **Trang danh sách nguồn đầy đủ** (`MangaHomeScreen`, `/mangaHomeFull`, `/mangaHomeGenre`) | r6 chưa đạt (Lên từ Bộ lọc nhảy về nút Quay lại) | **ĐÃ CÓ VÁ TRONG 0.7.4:** `CallbackShortcuts` trên hàng Phổ biến/Mới nhất/Bộ lọc/Short bắt `arrowUp` chuyển tiêu điểm về `_searchFieldFocus` hoặc `_searchButtonFocus` (`overlay/lib/modules/manga/home/manga_home_screen.dart:816-824`). Thẻ đầu có `autofocus: isTv && index == 0 && !_isSearch` (`manga_home_screen.dart:1070`). Cần thử lại cả bảng lọc `showModalBottomSheet` (`manga_home_screen.dart:166`) xem Back và nút Reset/Áp dụng có với tới được không | Chờ thử lại trên TV |
| 6 | **Hộp giữ shader** (`askKeepShader`, `shader_keep_dialog.dart`) | Chưa kết luận (r6 & r8) | `barrierDismissible: false` (`overlay/lib/yomihub/player/shader_keep_dialog.dart:21`), nút `Giữ nguyên` có `autofocus: true` (`shader_keep_dialog.dart:96`), nút `Tắt` cạnh bên (`94`), tự tắt sau 10 giây (`57`). Khi Back đóng dialog trả `null ?? false` → tắt shader an toàn. Gọi từ `anime_player_view.dart:1056-1067` sau độ trễ 400ms. Cần thử thật khi phim đang phát ổn định xem dialog có nhận OK hay bị `_onPlayerKey` (`anime_player_view.dart:4845`) chặn | Chưa kết luận (cần thử thật) |
| 7 | **Tìm kiếm toàn cục** (`GlobalSearchScreen`, `/globalSearch`) | Chưa thử | `MangaGlobalImageCard` có `Focus` + viền nhấn + `tvIsSelectKey` → `_open()` (`overlay/lib/modules/browse/global_search/global_search_screen.dart:606-625`). **Thiếu sót:** `_quickAddToLibrary` chỉ gắn `GestureDetector.onLongPress` (`global_search_screen.dart:650`), remote giữ OK không kích hoạt được. `AppBar(leading: Container())` (`global_search_screen.dart:165`) ẩn nút Back mặc định (phụ thuộc nút quay lại trong `SeachFormTextField` hoặc phím Back cứng). Lưu ý phụ: `watchFavoritesByItemTypeAndName` tạo lại stream trong `build()` (`global_search_screen.dart:652`) | **Nên sửa** |

#### B. Các trang con từ Duyệt & Trang chi tiết (7 mục)

| # | Màn hình / Route | Trạng thái | Kiểm tra D-pad, OK, Back (`tệp:dòng`) | Mức độ |
|---:|---|---|---|---|
| 8 | **Lọc nguồn** (`/sourceFilter`, `SourcesFilterScreen`) | Chưa thử | Có `tvPageInsets` (`overlay/lib/modules/browse/sources/sources_filter_screen.dart:25`). Dùng `SwitchListTile` (nhóm ngôn ngữ, dòng `39`) & `CheckboxListTile` (nguồn, dòng `84`), tiêu điểm/OK mặc định Material; không có `autofocus` | Không thấy bẫy (cần thử) |
| 9 | **Ngôn ngữ tiện ích** (`/ExtensionLang`, `ExtensionsLang`) | Chưa thử | Có `tvPageInsets` (`overlay/lib/modules/browse/extension/extension_lang.dart:131`). **Thiếu sót:** khi `_isSearching`, `TextField(autofocus: true)` (`extension_lang.dart:39-41`) không có `PopScope`, bấm Back thoát hẳn màn hình thay vì đóng ô tìm kiếm. Menu bật/tắt tất cả dùng `PopupMenuButton` góc trên (`extension_lang.dart:70-88`) khó dùng bằng remote hơn `showTvMenu` | **Nên sửa** |
| 10 | **Chi tiết tiện ích** (`/extension_detail`, `ExtensionDetail`) | Chưa thử | `BackButton` + nút `ElevatedButton` + cài đặt nguồn (`overlay/lib/modules/browse/extension/extension_detail.dart:60-245`). `source_preference_widget.dart:132` dùng `YhRadioGroup`. Không có `autofocus` | Không thấy bẫy (cần thử) |
| 11 | **Chuyển nguồn một bộ** (`/migrate`, `MigrationScreen`) | Chưa thử | Có cơ chế `_claimAutofocus()` đặt `autofocus` cho hàng kết quả đầu tiên trên TV (`overlay/lib/modules/manga/detail/widgets/migrate_screen.dart:44-49,118,265,312`) | Tốt trên mã (cần thử) |
| 12 | **Liên quan** (`/related`, `RelatedScreen`) | Chưa thử | Dùng `InkWell(autofocus: isTv && index == 0)` (`overlay/lib/modules/manga/detail/widgets/related_screen.dart:124-127`) | Tốt trên mã (cần thử) |
| 13 | **Đề xuất cùng bộ** (`/recommendations`, `RecommendationScreen`) | Chưa thử | Dùng `InkWell(autofocus: isTv && index == 0)` (`overlay/lib/modules/manga/detail/widgets/recommendation_screen.dart:130-133`) | Tốt trên mã (cần thử) |
| 14 | **Thứ tự xem** (`/watchOrder`, `WatchOrderScreen`) | Chưa thử | Mục chính dùng `InkWell(autofocus: isTv && isCurrent)` (`overlay/lib/modules/manga/detail/widgets/watch_order_screen.dart:261-262`). **Thiếu sót:** ảnh bìa thu nhỏ là `GestureDetector(onTap: _openImage)` trần (`watch_order_screen.dart:566-569`) → remote không chọn phóng to được. Trong dialog xem ảnh, `PhotoViewGallery` bọc `GestureDetector(onTap: Navigator.pop)` (`616`), vẫn thoát được bằng phím Back cứng | **Nên sửa** |

#### C. Công cụ từ màn Thêm (`MoreScreen`) & nhánh chính (10 mục)

| # | Màn hình / Route | Trạng thái | Kiểm tra D-pad, OK, Back (`tệp:dòng`) | Ghi chú |
|---:|---|---|---|---|
| 15 | **Chuyển đổi hàng loạt** (`/massMigration`, `MassMigrationSourceSelectionScreen`) | Chưa thử (mục riêng TV ở `more_screen.dart:106-114`) | Dùng `TvListRow` + `TvRowButton(autofocus: index == 0)` (`overlay/lib/modules/mass_migration/mass_migration_source_selection_screen.dart:70-81`) | Tốt trên mã (cần thử) |
| 16 | **Trình duyệt web** (`/browser`, `BrowserScreen`) | Chưa thử | Có `PopScope(canPop: !t.canBack)` lùi trang web trước khi thoát (`overlay/lib/yomihub/browser/browser_screen.dart:1064-1068`). Không có `Focus`/`onKeyEvent` riêng cho nội dung trang WebView hay điều hướng chuột ảo → **Chưa kiểm được** khả năng cuộn/chọn link trong trang bằng D-pad | Cần thử thật trên TV |
| 17 | **WebView nguồn** (`/mangawebview`, `MangaWebView`) | Chưa thử | Có `PopScope` (`webview.dart`) và 2 chỗ `Focus`/`autofocus`. Không rà hết nội dung bên trong (chưa mở toàn tệp) | Cần thử thật |
| 18 | **AirDrop & Quicksharing** (`/airdropQuickshare`, `AirDropQuickShareScreen`) | Chưa thử | Quét nhanh: `focus=0, pop=0, GD=0, rad=0` trong `overlay/lib/yomihub/share/share_screen.dart` (chỉ có nút Material tiêu chuẩn) | Cần thử thật |
| 19 | **Hợp nhất tiện ích** (`/mergeExtensions`, `ExtensionMergeScreen`) | Chưa thử | Dùng `YhRadioGroup<int>` (`overlay/lib/yomihub/extensions/merge_screen.dart:485`), có 2 ô `TextField`. Không có `autofocus` | Cần thử thật |
| 20 | **VPN & DNS** (`/vpn`, `VpnScreen`) | Chưa thử | Dùng `YhRadioGroup<WarpMode>` (`overlay/lib/yomihub/vpn/vpn_screen.dart:582,619`); màn chọn ứng dụng có `PopScope` lưu lựa chọn khi Back (`vpn_screen.dart:1497-1498`). Có 1 `PopupMenuButton` và 12 `TextField` | Cần thử thật (bẫy bàn phím TV với TextField) |
| 21 | **Danh mục** (`/categories`, `CategoriesScreen`) | Chưa thử | Dùng `ReorderableListView.builder` (`overlay/lib/modules/more/categories/categories_screen.dart:128`). Kéo sắp xếp bằng chuột/cảm ứng không hoạt động tự nhiên với D-pad — cần thử xem có nút lên/xuống hoặc chỉ đổi tên/thêm/xoá | Cần thử thật |
| 22 | **Thống kê** (`/statistics`, `StatisticsScreen`) | Chưa thử | Quét nhanh: `focus=0, pop=0, GD=0` (`statistics_screen.dart`) — màn hiển thị tĩnh | Cần thử cuộn bằng D-pad |
| 23 | **Lịch phát sóng** (`/calendarScreen`, `CalendarScreen`) | Chưa thử | Quét nhanh: `focus=0, pop=0, GD=0` (`calendar_screen.dart`) | Cần thử chọn ngày/phim |
| 24 | **Dữ liệu & Bộ nhớ / Tạo sao lưu / Sao lưu mây / Giới thiệu / Theo dõi** (`/dataAndStorage`, `/createBackup`, `/cloudBackup`, `/about`, `/trackerLibrary`) | r6 chỉ ghi "Sao lưu" đạt chung chung | `data_and_storage.dart:115,304,373` đều dùng `YhRadioGroup`. `create_backup.dart:78` dùng `ListTileChapterFilter` (`focus=0`). `about_screen.dart:53-148` dùng `ListTile`/`SwitchListTile`. `tracker_library_screen.dart` có 4 nhánh `isTv` | Cần thử chi tiết từng trang |

### 1.4. Ghi chú về các trang con Cài đặt (`SettingsScreen`)
`TV_r6_074.md:34` ghi r8: *"9 trang con Cài đặt: đạt"* nhưng **không nêu tên 9 trang**. Do đó chưa xác định được trang nào trong danh sách còn lại mở trên TV (`general`, `appearance`, `featureToggle`, `customNavigationSettings`, `playerOverview`, `playerMode`, `playerDecoderScreen`, `playerAudioScreen`, `playerAdvancedScreen`, `customButtonScreen`, `downloads`, `cloudscraper`, `track`, `sync`, `browseS`, `extensionServer`, `extensionsRepo`, `SourceRepositories`, `adblock`, `gifViewer`, `speedtest`, `wifiSettings`, `pipSettings`, `webScanner`, `qr`, `microg`, `contentMerge`, `healthConnect`, `security`, `appLog`) đã được thử hay chưa.

**Kiểm tra `RadioGroup` toàn `overlay/lib`:** Tất cả **39** chỗ dùng `RadioGroup` đều đã bọc qua `YhRadioGroup` (`overlay/lib/modules/widgets/yh_radio_group.dart:11-43`, giữ phím mũi tên chỉ di chuyển tiêu điểm, OK mới chọn). Ngoại lệ duy nhất dùng `RadioListTile.groupValue` cũ (không bọc `YhRadioGroup`) là **`overlay/lib/yomihub/wifi/wifi_settings_screen.dart:487-527`** — cần kiểm thử phím Xuống trên TV.

### 1.5. Danh sách thao tác cụ thể để Claude thử trên máy ảo TV (dùng `scripts/test/tv_remote_074.py`)
*(Không dùng `adb input keyevent` để chấm viền tiêu điểm vì gửi mã thiết bị -1.)*

1. **YouTube > 1 phút → `WebPlayer`:** Mở 1 video YouTube dài > 2 phút → chờ > 1 phút (sau khi ngắt chuyển sang WebPlayer) → chờ thanh trên tự ẩn → bấm Lên/Xuống/Trái/Phải/OK.
   - *Kỳ vọng:* mở lại được thanh điều khiển hoặc chọn được nút Quay lại / Đổi máy chủ.
   - *Dấu hiệu lỗi:* không có cách nào hiện lại thanh `_ui` bằng D-pad; bấm Back nhảy vào PiP thay vì đóng phim (khi bật `backToPip`).
2. **Hộp giữ shader (`ShaderKeepDialog`):** Mở phim phát ổn → Cài đặt trình phát → chọn 1 shader (vd. Anime4K) → chờ 1 giây thấy hộp `Giữ shader này? Tự tắt sau ... giây`.
   - *Lượt A:* bấm OK trên `Giữ nguyên` → kỳ vọng hộp đóng, shader còn bật, phim vẫn chạy.
   - *Lượt B:* đổi sang shader khác → không bấm gì 10 giây → kỳ vọng tự tắt shader.
   - *Lượt C:* bấm Back khi hộp đang mở → kỳ vọng đóng hộp và tắt shader, không thoát phim.
   - *Dấu hiệu lỗi:* OK bị lớp phím trình phát ăn mất, hoặc Back thoát hẳn phim.
3. **Hộp chọn `YhRadioGroup` (chờ r14):** Cài đặt › Trình phát › Bộ giải mã phần cứng → bấm Xuống 2 lần rồi bấm OK. Cũng làm ở Cài đặt › Giao diện và `wifi_settings_screen.dart` (NetSetMan DNS).
   - *Kỳ vọng:* bấm Xuống chỉ dời viền sáng, không tự chọn và đóng hộp; OK mới áp dụng.
   - *Dấu hiệu lỗi:* bấm Xuống lần đầu đã đổi giá trị hoặc đóng hộp.
4. **Duyệt › tab Tiện ích (`ExtensionScreen`):** Chuyển sang phân đoạn `Tiện ích` → Xuống vào danh sách → Phải qua nút Cài đặt/Cập nhật → Phải qua nút Xoá → Lên tới `Cập nhật tất cả` → Back.
   - *Kỳ vọng:* viền sáng rõ ở cả 3 nút của mỗi dòng; OK mở được chi tiết/hộp gỡ cài đặt.
   - *Dấu hiệu lỗi:* mất tiêu điểm khi cài/gỡ hoặc kẹt trong dòng.
5. **Duyệt › tab Đề xuất (`YomiSuggestionsView`):** Chuyển sang `Đề xuất` → Xuống tới chip nhãn → OK lọc → Xuống tới lưới thẻ → OK mở chi tiết → Back → thử giữ OK 1 giây trên 1 thẻ.
   - *Kỳ vọng:* mở chi tiết được; ghi nhận giữ OK có thêm nhanh thư viện được không (mã hiện chưa hỗ trợ).
6. **Trang danh sách đầy đủ (`MangaHomeScreen`):** Vào nguồn → `Xem thêm` → đưa tiêu điểm xuống nút `Bộ lọc` → bấm **Lên**. Rồi bấm OK mở `Bộ lọc` → Xuống qua danh sách → tới nút `Đặt lại`/`Áp dụng` → Back.
   - *Kỳ vọng:* Lên từ `Bộ lọc` nhảy về nút `Tìm kiếm` (không phải nút Quay lại). Trong bảng lọc đóng bằng Back không thoát trang nguồn.
7. **Short Video (`YomiShortsScreen`):** Vào nguồn có nút `Short` (YouTube) → bấm OK vào Short → thử Lên/Xuống/Phải/OK/Back.
   - *Kỳ vọng:* chuyển được clip, tạm dừng được, tới được 6 nút bên phải.
   - *Dấu hiệu lỗi (dự đoán từ mã):* Lên/Xuống không đổi clip, OK không tạm dừng, mất dấu tiêu điểm ở nút `InkWell`.
8. **Tìm kiếm toàn cục & Ngôn ngữ tiện ích & Lọc nguồn:**
   - Từ Duyệt bấm biểu tượng kính lúp toàn cục → nhập chữ → Xuống tới hàng nguồn → Phải qua các bìa → OK mở chi tiết → Back.
   - Từ Duyệt › Tiện ích bấm biểu tượng ngôn ngữ (`/ExtensionLang`) → bấm Tìm kiếm → nhập chữ → bấm **Back**.
   - *Dấu hiệu lỗi (dự đoán):* Back ở ô tìm kiếm `/ExtensionLang` thoát luôn màn hình; `PopupMenuButton` khó chọn.
9. **Chuyển đổi hàng loạt (`MassMigration`) & Thứ tự xem (`WatchOrder`) & Trang con Cài đặt còn lại:**
   - Từ `Thêm` → `Chuyển đổi hàng loạt` → kiểm tiêu điểm dòng đầu, OK vào xem trước, Back quay về.
   - Từ trang chi tiết phim có `Thứ tự xem` → thử di chuyển tới ảnh bìa nhỏ (dự đoán: không tới được).
   - Đi lượt qua `VPN & DNS` (mở chọn ứng dụng, thử Back), `Cài Đặt Wifi` (bấm Xuống ở 4 mục DNS), `Danh mục` (thử thêm/sửa/xoá), `Hợp nhất tiện ích`, `AirDrop & Quicksharing`, `Dữ liệu & Bộ nhớ` / `Tạo sao lưu`, `Giới thiệu`.

---

## Phần 2 — Android 6 (API 23)

### 2.1. Rà từng tệp Kotlin trong `overlay/android/app/src/main/kotlin/com/kodjodevf/mangayomi/` (13/13 tệp)

| # | Tệp | API > 23 / Kiểm tra `SDK_INT` | Kết luận |
|---:|---|---|---|
| 1 | `MainActivity.kt` | `yhUseLegacyVideoTextures()` (`:34-35`): `if (Build.VERSION.SDK_INT > 29) return` (chạy trên API 23..29, reflection trong `try/catch`). `pipParams()` (`:65-76`): `if (SDK_INT < O) return null`; `setAutoEnterEnabled`/`setSeamlessResizeEnabled` (`:72-75`) bọc `SDK_INT >= 31`. `enterWebPip()` (`:79`): `SDK_INT < O`. `onUserLeaveHint()` (`:85`): `O until 31`. `pipChannel` `"supported"` (`:146`), `"setup"` (`:149`), `"inPip"` (`:159`): đều có guard `>= O` / `>= N`. `installApk()` (`:238-243`): `SDK_INT >= N`, fallback `Uri.fromFile` cho API 23 | **An toàn lúc chạy**, nhưng **Lưu ý nhỏ:** `pipParams(): PictureInPictureParams?` (`:65`) để lớp API 26 ngay ở kiểu trả về và không gắn `@RequiresApi(26)`; `onPictureInPictureModeChanged` (`:120`) ghi đè phương thức API 24 (OS 23 không gọi). Chưa kiểm logcat `Failed to verify` trên AVD API 23 |
| 2 | `YomiBluetooth.kt` | `perms()` (`:63`): `if (Build.VERSION.SDK_INT >= 31)` trả `BLUETOOTH_CONNECT/SCAN/ADVERTISE`, ngược lại `BLUETOOTH/BLUETOOTH_ADMIN`. `FileProvider` dùng AndroidX (`:21,156`). Các API Bluetooth khác đều ≤ API 18 | Không thấy lỗi API > 23 |
| 3 | `YomiGecko.kt` | `MIN_SDK = 26` (`:33`), `supported = SDK_INT >= 26` (`:37`). `Factory.create()` (`:101`) trả `Unsupported(context)` nếu `!supported` | An toàn qua `Factory`. **Lưu ý nhỏ:** hàm public `runtime(ctx)` (`:39`) và `ensureUblock(ctx)` (`:59`) không tự kiểm `supported` nếu bị nơi khác gọi thẳng |
| 4 | `YomiHealth.kt` | `platformApi()` (`:56`): `SDK_INT >= 34`. `isAvailable()` (`:62`): `>= 28` cho app ngoài → API 23 trả `false`. `canWriteMindfulness()` (`:66`): `>= 34`. `granted()` (`:76`): `platformApi() && checkSelfPermission(...)`. `syncSession()` (`:129`) chặn trước khi gọi `writeMindfulness()` (`:141`). Dùng `java.time.Instant`/`ZoneId` (`:12-13`), được desugar bởi `coreLibraryDesugaringEnabled true` (`overlay/android/app/build.gradle:51,154`) | **An toàn lúc chạy** (API 23 trả `false`/`UNSUPPORTED`). **Lưu ý nhỏ:** import `android.os.OutcomeReceiver` (API 31, `:8`), import thừa `android.os.ext.SdkExtensions` (API 30, `:9`), và `writeMindfulness` (`:140-141`) dùng `@SuppressLint("NewApi")` thay vì `@RequiresApi(34)` |
| 5 | `YomiIReader.kt` | `start()` (`:106-108`): `if (Build.VERSION.SDK_INT < 26) throw UnsupportedOperationException(...)`. `load()` (`:123`): `pm.getPackageArchiveInfo` có guard `SDK_INT >= 33`. `codeCacheDir` (API 21, `:134`) | **Lưu ý nhỏ:** `load(apk)` (`:117`) không tự kiểm `SDK_INT < 26`; hiện an toàn vì phía Dart (`overlay/lib/yomihub/ireader/ireader_bridge.dart:65,74,111,130`) chỉ gọi `_load` sau khi `start()` trả `true` |
| 6 | `YomiKotatsu.kt` | `toLanguageTag` / `Locale.forLanguageTag` (API 21, `:478,537-538`), `WebView.evaluateJavascript` (API 19, `:781`), `CookieManager` (API 1, `:726,732`), `android.util.Base64` (API 8, `:757`) | Không thấy lời gọi API > 23 trực tiếp. Lưu ý: thư viện `YomiNet` / `kotatsu-parsers-redo` ngoài thư mục `overlay/android/app/src/main/kotlin/` → **Chưa kiểm được** |
| 7 | `YomiOcr.kt` | Chỉ dùng `BitmapFactory`, `CountDownLatch`, `ConcurrentHashMap`, ML Kit | Không thấy API > 23 |
| 8 | `YomiTools.kt` | `uriFor()` (`:246-247`): `SDK_INT >= N`, fallback `Uri.fromFile`. `PdfRenderer` / `allNetworks` / `getNetworkCapabilities` (API 21, `:65,160-161`). `StatFs.availableBytes` (API 18, `:60`). `isLowRamDevice` (API 19, `:173`) | Không thấy lỗi API > 23 |
| 9 | `YomiTorVpnService.kt` | `b.setMetered(false)` (`:111`) có guard `SDK_INT >= Q`. `addDisallowedApplication`/`addAllowedApplication` (API 21, `:97,101`). Được gọi qua `ctx.startService` (`YomiVpn.kt:233`), không dùng `startForegroundService` (API 26) | Không thấy lỗi API > 23 trong mã Kotlin. (`libhev-socks5-tunnel.so`: xem mục 2.2) |
| 10 | `YomiTunnels.kt` | `alive()` (`:98`) tự tránh `Process.isAlive` (API 26). `ovpnLog` là `kotlin.collections.ArrayDeque` (stdlib, `:39`). **`wgUp` (`:160-162`) có `if (Build.VERSION.SDK_INT < 24) result.error("WG", ...)`** | Trong `overlay/` gốc là chặn API 23; `build_074_android6.ps1:195-198` vá thành `< 23` trong `build23` |
| 11 | `YomiVpn.kt` | **`warpUp` (`:188-190`) có `SDK_INT < 24`** và **`torStart` (`:386`) có `SDK_INT < 24`**. `torVpnStart` (`:233`) gọi `ctx.startService(i)` (an toàn API 23). `listAllPackages` / `listApps` (`:534,547`) dùng API ≤ 23 | Trong `overlay/` gốc là chặn API 23; `build_074_android6.ps1:195-198,209` vá thành `< 23` trong `build23`. **Xem cảnh báo chặn Tor ở mục 2.2!** |
| 12 | `YomiWg.kt` | Gọi `GoBackend(ctx)` (`:24`), `getState` (`:47`), `getStatistics` (`:57`), `latestHandshakeEpochMillis()` (`:64`), `rxBytes()` (`:65`) | Phụ thuộc `tunnel-1.0.20260102-yh23.aar` + `YhA6Future.kt` + desugaring → cần kiểm chạy thật trên API 23 |
| 13 | `YomiWidget.kt` | `FLAG_IMMUTABLE` (`:54`) có guard `SDK_INT >= 23`. Các API `AppWidgetManager`/`RemoteViews` còn lại ≤ API 16 | Không thấy lỗi API > 23 |

### 2.2. Rà `scripts/build/build_074_android6.ps1` & các bản vá A6

**Những gì script vá & kiểm tra regex trên `overlay/` hiện tại (đã đối chiếu):**
- `minSdk` 24 → 23 (`build_074_android6.ps1:121`, khớp `overlay/android/app/build.gradle:31`).
- `android:vmSafeMode="true"` (`build_074_android6.ps1:175-176`, tránh lỗi ART 6.0 `dex2oat`).
- Tắt `cargokit` trong `rust_builder/android/build.gradle` (`build_074_android6.ps1:180-185`).
- Thay `tunnel-1.0.20260102-yh23.aar` + `YhA6Future.kt` (`build_074_android6.ps1:192-194`), vá `YomiVpn.kt:190` & `YomiTunnels.kt:162` `< 24` → `< 23` (`build_074_android6.ps1:195-198`, regex khớp cả hai).
- Thay `tor-android-0.4.9.13-yh23.aar` (`build_074_android6.ps1:205-206`), vá `YomiVpn.kt:386` `< 24` → `< 23` (`build_074_android6.ps1:207-209`, regex khớp).
- Bơm `yhA6InstallCa()` vào `main.dart:113`, `download_isolate_pool.dart:472`, `isolate_service.dart:109` (`build_074_android6.ps1:224-229`) + `YomiA6Tls.install()` vào `MainActivity.kt:126` (`build_074_android6.ps1:235-236`) + `A6 finish()` vào `MainActivity.kt:21` (`build_074_android6.ps1:240-241`) — đã kiểm: **tất cả regex đều khớp `True`**.
- `YomiA6Tls.kt:38` đặt `TMPDIR` (dùng `android.system.Os`, API 21, an toàn trên API 23) và né lỗi Chromium 44 WebView (`YomiA6Tls.kt:102-105,121`).
- `proguard-rules.pro` được chèn `-keep class com.kodjodevf.mangayomi.YomiA6** { *; }` (`build_074_android6.ps1:243-246`).

**Các lỗ hổng / lỗi phát hiện:**

1. **[CHẶN — Tor trên Android 6]** Mâu thuẫn trực tiếp giữa `build_074_android6.ps1:202-209` và `audit/audit-0.5.8/android6/AAR_YH23_README.md:5`:
   - `build_074_android6.ps1:202-209` (copy AAR ở `:205`, vá `YomiVpn.kt` ở `:207-209`) bỏ chặn `SDK_INT < 24` của Tor với chú thích *"Dùng AAR đã vá (tor\PatchTorFileObserver.java, ASM: File.getAbsolutePath + FileObserver(String)) và bỏ chặn Tor"* (`:203`).
   - Nhưng `audit/audit-0.5.8/android6/AAR_YH23_README.md:5` ghi rõ bản AAR tái dựng ngày 15/12/2026: **`tor/tor-android-0.4.9.13-yh23.aar`: chỉ đổi minSdk 24→23** (không ghi nhận vá `FileObserver(File)` API 29!).
   - Bước `verify` (`build_074_android6.ps1:284-330`) **không** kiểm tra SHA hay bytecode của 2 tệp `.aar`.
   - `TECHNICAL_UPDATE_NOTES.md` (15/12) cũng xác nhận `(VPN WireGuard/Tor chưa chạy thử)`.
   - *Chưa kiểm được:* nội dung bytecode bên trong tệp nhị phân `tor-android-0.4.9.13-yh23.aar` (không chạy `javap`/giải nén AAR trong lượt chỉ đọc). Cần kiểm bằng `javap` hoặc chạy thử thật trên AVD API 23.
2. **[NÊN SỬA — Thư viện Rust cũ từ 0.6.7]** `build_074_android6.ps1:23,180-185` tắt `cargokit` và chép `librust_lib_mangayomi.so` từ `audit/audit-0.5.8/android6/jnilibs23/` — vốn dựng ngày **05/12/2026 (bản 0.6.7)** theo `audit/audit-0.5.8/android6/jnilibs23/MANIFEST.txt:1`. Trong khi 0.7.4 đã sửa `overlay/rust/src/api/rhttp/client.rs` (ALPN `h2` cho cầu phim `streamc.xyz`) → APK Android 6 sẽ **thiếu bản vá HTTP/2 của 0.7.4** và có nguy cơ lệch giao diện FFI nếu phía Rust đổi chữ ký.
3. **[NÊN SỬA — Lỗi lặp khối Gradle khi chạy lại `-step patch`]** `build_074_android6.ps1:123` kiểm tra `if ($g -notmatch 'A6 0\.5\.7 BLOCK')`, nhưng dòng `126` lại ghi `// ===== A6 0.7.4 BLOCK`. Chạy lại `-step patch` trên cùng `build23` mà không `-step sync` sẽ nối thêm lần thứ hai cả khối `android { packagingOptions ... }` và `dependencies { ... }`.
4. **[NHỎ / CHƯA KIỂM]**
   - `build_074_android6.ps1:132` (`pickFirsts`/`keepDebugSymbols`) chỉ liệt kê 6 tệp (`libflutter.so`, `libisar.so`, `libtor.so`, `libmpv.so`, `librust_lib_mangayomi.so`, `libyhcompat.so`), không có `libhev-socks5-tunnel.so`, `liblyrebird.so`, `libxray.so` (nằm trong `overlay/android/app/src/main/jniLibs/`). Mức min-API của 3 `.so` này: **Chưa kiểm được** (không chạy `readelf`/NDK).
   - Trong `jnilibs23/MANIFEST.txt`, `libmpv.so` bản vá chỉ có cho `armeabi-v7a` (không có `arm64-v8a` / `x86_64`).
   - `overlay/android/app/src/main/AndroidManifest.xml:8` có `tools:overrideLibrary` cho 13 thư viện khai `minSdk 24`; mã Kotlin/Java bên trong các plugin/AAR ngoài `overlay/android/app/src/main/kotlin/` chưa nằm trong phạm vi rà này (**Chưa kiểm được**).
   - `YomiA6Notice` (`overlay/lib/yomihub/a6/a6_notice.dart:35,40-54`) cảnh báo đúng khi cài APK `android6` lên Android 7.0+ (`sdkInt >= 24`).
   - Ghi nhận thêm từ `audit/audit-0.5.8/android6/wg/YhA6Future.kt`: chỉ cài 5 phương thức (`<init>`, `complete`, `isDone`, `get(timeout, unit)`, `newIncompleteFuture`); nếu bản nâng cấp `wireguard-android` sau này gọi thêm phương thức khác của `CompletableFuture` sẽ ném `NoSuchMethodError` (nhưng hiện khớp với `AAR_YH23_README.md:4`).

### 2.3. Danh sách thao tác cụ thể để Claude thử trên máy ảo Android 6 (API 23)
*(Chạy cùng lúc kiểm `adb logcat` lọc `AndroidRuntime`, `NoSuchMethodError`, `NoClassDefFoundError`, `VerifyError`, `UnsatisfiedLinkError`, `YomiA6`.)*

1. **Mở app + Back ở màn gốc:** Cài `YomiHub-0.7.4-android6-<abi>.apk` → mở app → đợi vào Thư viện → kiểm log có dòng `[YomiA6Tls]` và `[YomiA6Native]` → bấm **Back** đưa app xuống nền → mở lại từ icon/recents.
   - *Kỳ vọng:* mở lạnh bình thường, mở lại không kẹt ở logo (`A6 finish()`), logcat không có `SIGSEGV`/`VerifyError`/`NoClassDefFoundError`.
   - *Dấu hiệu lỗi:* văng ngay khi mở (`dex2oat`/R8), kẹt logo khi mở lại sau Back, hoặc cảnh báo thiếu `libqjs.so`.
2. **Xem phim (mpv + HTTPS/TLS + HTTP/2):** Mở một nguồn phim HTTPS (và thử `streamc.xyz` nếu dùng được) → phát 1 tập 30–60 giây → tua giữa tập → thoát rồi mở lại.
   - *Kỳ vọng:* tải danh sách/bìa/luồng HTTPS không lỗi `CERTIFICATE_VERIFY_FAILED`; video có hình + tiếng; tua và tiếp mốc bình thường.
   - *Dấu hiệu lỗi:* lỗi TLS/SSL, đen màn hình, `UnsatisfiedLinkError` ở `libmpv.so`, hoặc `streamc.xyz` trả 403 (do `librust_lib_mangayomi.so` bản 0.6.7 thiếu ALPN `h2`).
3. **WireGuard / WARP:** Vào `Cài đặt › VPN & DNS` → bật `WARP` (chấp nhận hộp quyền VPN) → chờ 15–30 giây → kiểm trạng thái và mở trang HTTPS ngoài app hoặc trong trình duyệt app → tắt WARP. Cũng thử nếu có profile WireGuard `.conf`.
   - *Kỳ vọng:* không ném `NoClassDefFoundError: CompletableFuture` hay `NoSuchMethodError` trên `YhA6Future`; bật/tắt sạch, mạng hoạt động.
   - *Dấu hiệu lỗi:* văng khi bấm bật, kẹt mãi "Đang kết nối…", hoặc `NoSuchMethodError` ở `YhA6Future`/`Statistics`.
4. **Tor (ưu tiên kiểm do mâu thuẫn `AAR_YH23_README.md:5`):**
   - *Bước 4a (Tor trong app):* Vào `VPN & DNS` → bật `Tor` (phạm vi chỉ trong YomiHub) → theo dõi `logcat` 60 giây.
   - *Bước 4b (Tor toàn thiết bị):* Nếu 4a kết nối thành công → bật phạm vi toàn thiết bị (`YomiTorVpnService`) → kiểm `libhev-socks5-tunnel.so` nạp được và tắt sạch.
   - *Kỳ vọng:* bootstrap lên 100%, không văng app.
   - *Dấu hiệu lỗi (nghi vấn cao):* **`NoSuchMethodError: No direct method <init>(Ljava/io/File;)V in class Landroid/os/FileObserver;`** (chứng tỏ AAR tái dựng 15/12 chưa vá `FileObserver(File)`), hoặc `UnsatisfiedLinkError` ở `libhev-socks5-tunnel.so` / `liblyrebird.so`.
   - *(Khuyến nghị kiểm nhanh trước khi mở AVD: dùng `javap` / `dexdump` kiểm `tor-android-0.4.9.13-yh23.aar` có còn gọi `FileObserver.<init>(Ljava/io/File;)V` không.)*
