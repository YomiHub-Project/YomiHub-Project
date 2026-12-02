# YomiHub 0.6.2 (0.6.2+55) — Ghi chú phát hành / Release Notes

- **Ngày phát hành / Release Date:** 20/11/2026
- **Thẻ phiên bản / Tag:** [`v0.6.2`](https://github.com/kiritokmn1403/YomiHub-Project/releases/tag/v0.6.2)

---

## 🇻🇳 Tiếng Việt

### ✨ Tính năng mới

1. **Bộ lọc mới (`New Filter` – 9 nhóm thẻ + Khác):**
   - Phân loại thông minh mọi bộ lọc của bất kỳ tiện ích nào (Mangayomi, Mihon/Aniyomi, Kotatsu, vBook, LNReader, IReader, Aidoku) vào **9 nhóm thẻ cố định**: **Sắp Xếp**, **Tình Trạng**, **Danh Mục**, **Phân Loại Nội Dung**, **Năm Phát Hành**, **Tìm Theo**, **Đánh Giá**, **Bản Dịch**, **Thể Loại** cùng nhóm **Khác** ở cuối (`filter_v2_classifier.dart`).
   - Thuật toán `_matchText()` ưu tiên tuyệt đối cho nhóm **Sắp Xếp** (ví dụ `"Sort by Rating"`, `"Sort by Year"`) và chọn **từ khóa khớp dài nhất** trên toàn bộ các nhóm có kiểm tra ranh giới từ đa ngôn ngữ (tránh nhận nhầm `"Thể loại"` vào `"loại"` của Danh Mục).
   - Giao diện bảng bộ lọc mới (`FilterV2Sheet` trong `filter_v2_sheet.dart`) với thanh công cụ 4 nút trên cùng (**Đặt Lại**, **Nạp Bộ Lọc**, **Đánh Dấu**, **Bộ Lọc**), toàn bộ mục lựa chọn hiển thị dạng ô chọn (checkbox), hỗ trợ chọn nhiều ô cho `SelectFilter` (trừ nhóm Sắp Xếp / Tìm Theo chỉ chọn một) và ô chọn 3 trạng thái bao gồm → loại trừ → tắt.
   - Tùy chọn chuyển đổi trực tiếp giữa **Bộ lọc mới** và **Bộ lọc cũ** tại **Cài đặt › Giao diện › Giao diện bộ lọc** (`YomiFilterStyleTile`, khóa `YomiPrefs.useNewFilter`, mặc định bật và được lưu kèm bản sao lưu).

2. **Giao diện `"YomiHub New Version"` (dựa trên Mangayomi v0.9.96):**
   - Bổ sung hệ thống chủ đề và thành phần giao diện mới tương thích Flutter 3.47.6: `mv2_theme.dart` (`Mv2Theme.light` / `Mv2Theme.dark`, thang khoảng cách `Mv2Space`, bo góc `Mv2Shape`, chuyển động `Mv2Motion`), `mv2_nav_shell.dart` (`Mv2NavShell` với thanh điều hướng viên thuốc nổi hỗ trợ kéo-thả chuyển tab và tự thu gọn khi cuộn qua `Mv2NavShrink`), `mv2_manga_card.dart` (`Mv2MangaCard` tỉ lệ 2:3 với huy hiệu `Mv2Badge`), và `mv2_section_header.dart` (`Mv2SectionHeader`).
   - Công tắc 3 chế độ trong **Cài đặt › Giao diện › Giao diện ứng dụng** (`YomiUiStyleTile` trong `ui_style.dart`): **YomiHub Old Version** (`classic`) / **Shiori (0.9.95)** (`modern`) / **YomiHub New Version** (`mangayomiV2`).

3. **Mở rộng đa ngôn ngữ lên 67 ngôn ngữ giao diện (+48 ngôn ngữ mới):**
   - Bổ sung **48 ngôn ngữ mới** đồng bộ từ Aniyomi, Nekoyomi và Kotatsu: `am, be, bg, bn, ca, cs, da, el, et, eu, fa, fi, fil, gl, gu, he, hr, hu, ka, kk, km, kn, lo, lt, lv, ml, mr, ms, my, nb, ne, nl, or, pa, pl, ro, si, sk, sl, sq, sr, sv, ta, te, uk, ur, uz, zh_Hant` (loại trừ `ceb, eo, jv, nn` do Flutter Material/Cupertino không hỗ trợ bản địa hóa).
   - Mỗi ngôn ngữ gồm đầy đủ **1.727 khóa** trong `assets/yomihub_i18n/<mã>.json` và **1.004 khóa** trong `lib/l10n/app_<mã>.arb`, nâng tổng số ngôn ngữ giao diện của YomiHub lên **67 ngôn ngữ** (19 ngôn ngữ sẵn có + 48 ngôn ngữ mới), hỗ trợ đầy đủ chữ Hán Phồn thể (`zh_Hant` qua `Locale.fromSubtags`).

### 🐛 Sửa lỗi & Cải tiến

1. **Sửa lỗi văng `type 'bool' is not a subtype of type 'double?' in type cast` và `Null check operator` ở bộ lọc:**
   - **Nguyên nhân:** `ExpansionTile` của nhóm bộ lọc ghi trạng thái đóng/mở (`bool`) vào `PageStorage`, khiến `Scrollable` bên trong cùng định danh (ô tìm kiếm `TextField` của nhóm ≥ 15 mục hoặc danh sách `FilterWidget` lồng trong `GroupFilter`) đọc nhầm giá trị `bool` làm vị trí cuộn (`double?`) tại `ScrollPosition.restoreScrollOffset`, dẫn tới hỏng trạng thái `EditableTextState.renderEditable`.
   - **Khắc phục:** Bổ sung `YomiFilterStorageScope` tạo `PageStorageBucket` riêng cho phần thân của mỗi nhóm bộ lọc trong `filter_checkbox.dart` (`_YomiCheckboxGroup`), `modules/manga/home/widget/filter_widget.dart` (`GroupFilter` kèm `PageStorageKey('yh_grp_…')` và `ScrollController(keepScrollOffset: false)`), `filter_profiles.dart` (`AniyomiFilterView` kèm `PageStorageKey('yh_prof_…')`) và mục `"Lọc kết quả (mọi tiện ích)"` trong `filter_sheet.dart` (`_resultFiltersTile()`).

2. **Sửa lỗi bộ lọc không tải được ở các tiện ích chỉ nạp thể loại khi tìm kiếm (MeHentai, Comick (Unoriginal), Hentai Cosplay):**
   - Trong `filter_refresh.dart` (`YomiFilterRefresh._load`): lượt thử thứ 2 (`attempt == 1`) làm nóng tiện ích bằng truy vấn tìm kiếm rỗng (`serviceType: 'search', query: ''`) thay vì chỉ gọi trang phổ biến (`getPopular`). Nếu sau 3 lượt thử mà danh sách thể loại vẫn là dòng `"Tap Reset…"` nhưng tiện ích còn các bộ lọc khác dùng được (Sắp xếp, Trạng thái…), đánh dấu `partialOnly` và trả về danh sách bộ lọc đó.
   - Trong `filter_loader.dart` (`YomiFilterLoader.loadAll`): hiển thị các bộ lọc dùng được kèm cảnh báo mức `WARNING` gợi ý bật VPN/Tor rồi bấm `"Nạp bộ lọc"` khi trang nguồn bị chặn, thay vì báo hỏng toàn bộ bảng bộ lọc.

3. **Sửa lỗi Kotatsu không tải được ảnh/chương khi CDN ảnh bật thử thách Cloudflare (SayHentai):**
   - Trong `YomiKotatsu.kt` (`image()`): phát hiện phản hồi thử thách Cloudflare từ CDN ảnh (HTTP `403`/`503` trả HTML kèm header `cf-mitigated` hoặc `Server: cloudflare`) và ném `IOException("Kotatsu: Cloudflare chặn ảnh. Status=403, URL=<ảnh>")` để `withCf` nhận diện, mở WebView giải thử thách, lưu User-Agent theo tên miền rồi tự tải lại ảnh.
   - Trong `utils/image_load_timeout.dart` (`imageTimeoutFor()`) và `custom_extended_image_provider.dart`: tăng hạn chờ tải ảnh qua cổng nội bộ `127.0.0.1/kotatsu/*` lên **120 giây** (`kImageLocalBridgeTimeout`) để WebView đủ thời gian giải Cloudflare (60–150 giây) mà không bị cắt ngang ở mốc 30 giây.

4. **Sửa lỗi dòng nhật ký thiếu nhãn phiên bản/thiết bị và đứng trước dòng mở phiên:**
   - Trong `utils/log/logger.dart` (`AppLogger.init()`): gọi `deviceDescription()` và `appVersionDescription()`, gán `_tag = buildTag(ver, dev)` **trước khi** mở `_sink` và trước khi đặt `_initialized = true`, đảm bảo các dòng nhật ký phát sinh sớm khi khởi động (như `"Refreshed MAL/Trakt token"`) luôn nằm sau dòng mở phiên và có đủ nhãn `[YH 0.6.2 (55) • <thiết bị>]`.

5. **Chuẩn hóa thông báo khi thiếu Google Drive Client ID:**
   - Trong `cloud_backup_service.dart` (`CloudInputError`, `GoogleDriveClientIdProvider.beginAuth()`) và `cloud_backup_screen.dart` (`_guard()`): bỏ tiền tố `"Exception: "` trên thông báo người dùng và ghi nhật ký ở mức `LogLevel.warning` thay vì `LogLevel.error` khi người dùng bấm kết nối mà chưa nhập Client ID.

---

## 🇬🇧 English

### ✨ New Features

1. **Redesigned Filter Sheet (`New Filter` – 9 Categorized Cards + Other):**
   - Automatically classifies filters from any extension platform (Mangayomi, Mihon/Aniyomi, Kotatsu, vBook, LNReader, IReader, Aidoku) into **9 fixed collapsible cards**: **Sort** (`Sắp Xếp`), **Status** (`Tình Trạng`), **Category** (`Danh Mục`), **Content Rating** (`Phân Loại Nội Dung`), **Release Year** (`Năm Phát Hành`), **Search By** (`Tìm Theo`), **Rating** (`Đánh Giá`), **Translation** (`Bản Dịch`), **Genre** (`Thể Loại`), plus **Other** (`Khác`) (`filter_v2_classifier.dart`).
   - `_matchText()` enforces absolute priority for **Sort** (e.g., `"Sort by Rating"`, `"Sort by Year"`) and selects the **longest matching multilingual keyword** with word-boundary checks so compound terms (such as Vietnamese `"Thể loại"`) are never misclassified into shorter substring matches.
   - `FilterV2Sheet` (`filter_v2_sheet.dart`) features a 4-button top action bar (**Reset**, **Load Filters**, **Presets/Bookmarks**, **Filter**), renders all options as checkboxes, supports multi-select checkboxes for `SelectFilter` (while keeping Sort / Search By single-select), and tri-state checkboxes (include → exclude → off).
   - Added a filter layout switch in **Settings › Appearance › Filter Style** (`YomiFilterStyleTile`, backed by `YomiPrefs.useNewFilter`, enabled by default and included in backups).

2. **`"YomiHub New Version"` UI Style (based on Mangayomi v0.9.96):**
   - Ported the Mangayomi v0.9.96 design system to Flutter 3.47.6 without external Flutter 3.50 dependencies: `mv2_theme.dart` (`Mv2Theme.light` / `Mv2Theme.dark`, `Mv2Space`, `Mv2Shape`, `Mv2Motion`), `mv2_nav_shell.dart` (`Mv2NavShell` with a floating glass capsule bar on phones supporting drag-to-switch and scroll-shrink via `Mv2NavShrink`), `mv2_manga_card.dart` (`Mv2MangaCard` 2:3 cover card with `Mv2Badge`), and `mv2_section_header.dart` (`Mv2SectionHeader`).
   - Added a 3-way segmented control in **Settings › Appearance › App UI Style** (`YomiUiStyleTile` in `ui_style.dart`): **YomiHub Old Version** (`classic`) / **Shiori (0.9.95)** (`modern`) / **YomiHub New Version** (`mangayomiV2`).

3. **Expanded Interface Localization to 67 Languages (+48 New Languages):**
   - Added **48 new languages** sourced from Aniyomi, Nekoyomi, and Kotatsu: `am, be, bg, bn, ca, cs, da, el, et, eu, fa, fi, fil, gl, gu, he, hr, hu, ka, kk, km, kn, lo, lt, lv, ml, mr, ms, my, nb, ne, nl, or, pa, pl, ro, si, sk, sl, sq, sr, sv, ta, te, uk, ur, uz, zh_Hant` (excluding `ceb, eo, jv, nn` which lack Flutter Material/Cupertino delegate support).
   - Every language ships with **1,727 keys** in `assets/yomihub_i18n/<code >.json` and **1,004 keys** in `lib/l10n/app_<code>.arb`, bringing YomiHub to **67 UI languages** in total (19 existing + 48 new), including full Traditional Chinese (`zh_Hant`) script resolution via `Locale.fromSubtags`.

### 🐛 Bug Fixes & Improvements

1. **Fixed `type 'bool' is not a subtype of type 'double?' in type cast` and `Null check operator` crash in extension filters:**
   - **Root cause:** Filter group `ExpansionTile` widgets persisted their expanded state (`bool`) into `PageStorage`, which inner `Scrollable` widgets sharing the same storage scope (the search `TextField` in groups with ≥ 15 items or nested `FilterWidget` lists inside `GroupFilter`) read back as a scroll offset (`double?`) in `ScrollPosition.restoreScrollOffset`, subsequently corrupting `EditableTextState.renderEditable`.
   - **Fix:** Introduced `YomiFilterStorageScope` with a dedicated `PageStorageBucket` per group body in `filter_checkbox.dart` (`_YomiCheckboxGroup`), `modules/manga/home/widget/filter_widget.dart` (`GroupFilter` with `PageStorageKey('yh_grp_…')` and `ScrollController(keepScrollOffset: false)`), `filter_profiles.dart` (`AniyomiFilterView` with `PageStorageKey('yh_prof_…')`), and the client-side result filters tile in `filter_sheet.dart` (`_resultFiltersTile()`).

2. **Fixed extension filters failing to load on sources that populate genres only during search (MeHentai, Comick (Unoriginal), Hentai Cosplay):**
   - In `filter_refresh.dart` (`YomiFilterRefresh._load`): the second attempt (`attempt == 1`) now warms up the extension with an empty search request (`serviceType: 'search', query: ''`) in addition to `getPopular`. If after 3 attempts the genre placeholder (`"Tap Reset…"`) remains but other usable filters exist, the source is marked in `partialOnly` and the usable filters are returned.
   - In `filter_loader.dart` (`YomiFilterLoader.loadAll`): displays the available filters together with a `WARNING` banner advising the user to enable VPN/Tor and tap `"Load Filters"` if the source website is blocked, instead of failing the entire filter sheet.

3. **Fixed Kotatsu chapter/image loading failures when image CDNs trigger a Cloudflare challenge (SayHentai):**
   - In `YomiKotatsu.kt` (`image()`): detects Cloudflare challenge responses from image CDNs (HTTP `403`/`503` HTML responses carrying `cf-mitigated` or `Server: cloudflare` headers) and throws `IOException("Kotatsu: Cloudflare chặn ảnh. Status=403, URL=<imageUrl>")` so `withCf` intercepts it, solves the challenge via WebView, caches the host User-Agent, and retries.
   - In `utils/image_load_timeout.dart` (`imageTimeoutFor()`) and `custom_extended_image_provider.dart`: increased the image load timeout for local Kotatsu bridge URLs (`127.0.0.1/kotatsu/*`) to **120 seconds** (`kImageLocalBridgeTimeout`) so WebView Cloudflare solving is not cut off at 30 seconds.

4. **Fixed early log lines missing the version/device tag and appearing before the session header:**
   - In `utils/log/logger.dart` (`AppLogger.init()`): `deviceDescription()` and `appVersionDescription()` are now awaited and `_tag = buildTag(ver, dev)` is set **before** opening `_sink` and before setting `_initialized = true`, ensuring early startup log entries (such as `"Refreshed MAL/Trakt token"`) are flushed after the session header with the full `[YH 0.6.2 (55) • <device>]` tag.

5. **Cleaned up Google Drive Client ID validation messages:**
   - In `cloud_backup_service.dart` (`CloudInputError`, `GoogleDriveClientIdProvider.beginAuth()`) and `cloud_backup_screen.dart` (`_guard()`): stripped the `"Exception: "` prefix from user-facing messages and logged missing Client ID input at `LogLevel.warning` instead of `LogLevel.error`.

---

## 📦 Tệp phát hành / Release Assets (`v0.6.2`)

| Nền tảng / Platform | Tệp tải về / Download Links |
| :--- | :--- |
| **Android 7.0+** | [YomiHub-0.6.2-arm64-v8a.apk](https://github.com/kiritokmn1403/YomiHub-Project/releases/download/v0.6.2/YomiHub-0.6.2-arm64-v8a.apk) · [YomiHub-0.6.2-armeabi-v7a.apk](https://github.com/kiritokmn1403/YomiHub-Project/releases/download/v0.6.2/YomiHub-0.6.2-armeabi-v7a.apk) · [YomiHub-0.6.2-x86_64.apk](https://github.com/kiritokmn1403/YomiHub-Project/releases/download/v0.6.2/YomiHub-0.6.2-x86_64.apk) |
| **Android 6.0** | [YomiHub-0.6.2-android6-arm64-v8a.apk](https://github.com/kiritokmn1403/YomiHub-Project/releases/download/v0.6.2/YomiHub-0.6.2-android6-arm64-v8a.apk) · [YomiHub-0.6.2-android6-armeabi-v7a.apk](https://github.com/kiritokmn1403/YomiHub-Project/releases/download/v0.6.2/YomiHub-0.6.2-android6-armeabi-v7a.apk) · [YomiHub-0.6.2-android6-x86_64.apk](https://github.com/kiritokmn1403/YomiHub-Project/releases/download/v0.6.2/YomiHub-0.6.2-android6-x86_64.apk) |
| **Android TV** | [YumiHub-Android-TV-0.6.2-arm64-v8a.apk](https://github.com/kiritokmn1403/YomiHub-Project/releases/download/v0.6.2/YumiHub-Android-TV-0.6.2-arm64-v8a.apk) · [YumiHub-Android-TV-0.6.2-armeabi-v7a.apk](https://github.com/kiritokmn1403/YomiHub-Project/releases/download/v0.6.2/YumiHub-Android-TV-0.6.2-armeabi-v7a.apk) · [YumiHub-Android-TV-0.6.2-x86_64.apk](https://github.com/kiritokmn1403/YomiHub-Project/releases/download/v0.6.2/YumiHub-Android-TV-0.6.2-x86_64.apk) |
| **Windows 10/11 x64** | [YomiHub-0.6.2-windows-x64-Setup.exe](https://github.com/kiritokmn1403/YomiHub-Project/releases/download/v0.6.2/YomiHub-0.6.2-windows-x64-Setup.exe) · [YomiHub-0.6.2-windows-x64.appxbundle](https://github.com/kiritokmn1403/YomiHub-Project/releases/download/v0.6.2/YomiHub-0.6.2-windows-x64.appxbundle) · [YomiHub-RootCA.cer](https://github.com/kiritokmn1403/YomiHub-Project/releases/download/v0.6.2/YomiHub-RootCA.cer) · [Install-YomiHub.bat](https://github.com/kiritokmn1403/YomiHub-Project/releases/download/v0.6.2/Install-YomiHub.bat) · [YomiHub-0.6.2-windows-x64.zip](https://github.com/kiritokmn1403/YomiHub-Project/releases/download/v0.6.2/YomiHub-0.6.2-windows-x64.zip) · [YomiHub-0.6.2-windows-x64-full.zip](https://github.com/kiritokmn1403/YomiHub-Project/releases/download/v0.6.2/YomiHub-0.6.2-windows-x64-full.zip) |
| **SHA-256 Checksums** | [SHA256SUMS-0.6.2.txt](https://github.com/kiritokmn1403/YomiHub-Project/releases/download/v0.6.2/SHA256SUMS-0.6.2.txt) |

---

## 🔍 Bằng chứng mã nguồn (Grep Evidence – đối chiếu `overlay\lib` & `overlay\android`)

| STT | Mục tính năng / sửa lỗi 0.6.2 | Đường dẫn tệp : Dòng | Lớp / Hàm / Biến trong mã nguồn |
| :---: | :--- | :--- | :--- |
| 1 | **New Filter – Phân loại 9 nhóm + Khác, ưu tiên Sort & khớp từ khóa dài nhất** | `overlay/lib/yomihub/filters/filter_v2_classifier.dart:5-45`<br>`overlay/lib/yomihub/filters/filter_v2_classifier.dart:392-414`<br>`overlay/lib/yomihub/filters/filter_v2_classifier.dart:502-583` | `enum FilterV2Section`, `kFilterV2PrimarySections`, `FilterV2SectionMeta.titleKey`<br>`_matchText(String text)`<br>`classify(dynamic filter)`, `groupFiltersV2(List<dynamic> filters)` |
| 2 | **New Filter – Giao diện `FilterV2Sheet` (4 nút Đặt Lại / Nạp Bộ Lọc / Đánh Dấu / Bộ Lọc) & tùy chọn `useNewFilter`** | `overlay/lib/yomihub/filters/filter_v2_sheet.dart:20-56`<br>`overlay/lib/yomihub/filters/filter_v2_sheet.dart:359-413`<br>`overlay/lib/yomihub/filters/filter_sheet.dart:352-428`<br>`overlay/lib/yomihub/filters/filter_sheet.dart:533-548`<br>`overlay/lib/yomihub/prefs/yomi_prefs.dart:83-87`<br>`overlay/lib/yomihub/ui/ui_style.dart:129-175`<br>`overlay/lib/modules/more/settings/appearance/appearance_screen.dart:111` | `class FilterV2Sheet`<br>`_FilterV2SheetState._buildTopBar()`<br>`_resultFiltersTile()`<br>`YomiPrefs.useNewFilter ? SafeArea(child: FilterV2Sheet(...)) : oldBody`<br>`YomiPrefs.newFilterKey = 'useNewFilter'`, `YomiPrefs.useNewFilter`<br>`class YomiFilterStyleTile`<br>`const YomiFilterStyleTile()` |
| 3 | **Giao diện `"YomiHub New Version"` (Mangayomi v0.9.96)** | `overlay/lib/yomihub/ui/ui_style.dart:21-69`<br>`overlay/lib/yomihub/ui/ui_style.dart:71-125`<br>`overlay/lib/yomihub/ui/mangayomi_v2/mv2_theme.dart:10-100`<br>`overlay/lib/yomihub/ui/mangayomi_v2/mv2_nav_shell.dart:19-100`<br>`overlay/lib/yomihub/ui/mangayomi_v2/mv2_manga_card.dart:11-100`<br>`overlay/lib/yomihub/ui/mangayomi_v2/mv2_section_header.dart:9-40`<br>`overlay/lib/modules/more/settings/appearance/providers/theme_provider.dart:57-98`<br>`overlay/lib/modules/main_view/main_screen.dart:533-590`<br>`overlay/lib/modules/library/widgets/library_gridview_widget.dart:66-99` | `enum YomiUiStyle { classic, modern, mangayomiV2 }`, `YomiUi.isModern`, `YomiUi.isV2`, `yomiUiStyleProvider`<br>`class YomiUiStyleTile` (`YomiHub Old Version`, `Shiori (0.9.95)`, `YomiHub New Version`)<br>`Mv2Space`, `Mv2Shape`, `Mv2Motion`, `Mv2Alphas`, `Mv2Scrim`, `Mv2Theme`<br>`Mv2NavDestination`, `Mv2NavGroupTab`, `Mv2NavShrink`, `Mv2NavShell`<br>`class Mv2Badge`, `class Mv2MangaCard`<br>`class Mv2SectionHeader`<br>`lightThemeProvider` (`Mv2Theme.light`), `darkThemeProvider` (`Mv2Theme.dark`)<br>`useV2`, `v2Shell()` (`Mv2NavShell`)<br>`if (YomiUi.isV2 && !isTv) ... Mv2MangaCard(...)` |
| 4 | **Sửa lỗi văng `bool` → `double?` ở PageStorage bộ lọc & `Null check operator`** | `overlay/lib/yomihub/filters/filter_checkbox.dart:66-86`<br>`overlay/lib/yomihub/filters/filter_checkbox.dart:179-203`<br>`overlay/lib/modules/manga/home/widget/filter_widget.dart:31`<br>`overlay/lib/modules/manga/home/widget/filter_widget.dart:89-104`<br>`overlay/lib/yomihub/filters/filter_profiles.dart:229-253`<br>`overlay/lib/yomihub/filters/filter_sheet.dart:360-425` | `class YomiFilterStorageScope` (`PageStorageBucket _bucket`)<br>`_YomiCheckboxGroupState.build()` bọc `YomiFilterStorageScope`<br>`final ScrollController _scroll = ScrollController(keepScrollOffset: false)`<br>`GroupFilter` với `PageStorageKey<String>('yh_grp_${idx}_${filterState.name}')` + `YomiFilterStorageScope`<br>`AniyomiFilterView` với `PageStorageKey<String>('yh_prof_${i}_${f.name}')` + `YomiFilterStorageScope`<br>`_resultFiltersTile()` bọc `YomiFilterStorageScope` |
| 5 | **Sửa lỗi bộ lọc không tải được (MeHentai, Comick (Unoriginal), Hentai Cosplay)** | `overlay/lib/yomihub/filters/filter_refresh.dart:41`<br>`overlay/lib/yomihub/filters/filter_refresh.dart:121-150`<br>`overlay/lib/yomihub/filters/filter_loader.dart:64-81` | `static final Set<int> partialOnly = {}`<br>`if (attempt == 1)` gọi `serviceType: 'search', query: ''`; trả về `lastFl!.filters` khi `partial.isNotEmpty`<br>`YomiFilterLoader.loadAll()` ghi `LogLevel.warning` (`filter_partial:${source.id}`) và trả thông báo gợi ý bật VPN/Tor rồi bấm `"Nạp bộ lọc"` |
| 6 | **Sửa lỗi Kotatsu Cloudflare CDN ảnh (SayHentai) & tăng hạn chờ ảnh cổng nội bộ** | `overlay/android/app/src/main/kotlin/com/kodjodevf/mangayomi/YomiKotatsu.kt:123-133`<br>`overlay/android/app/src/main/kotlin/com/kodjodevf/mangayomi/YomiKotatsu.kt:186-195`<br>`overlay/android/app/src/main/kotlin/com/kodjodevf/mangayomi/YomiKotatsu.kt:622-668`<br>`overlay/lib/utils/image_load_timeout.dart:25-32`<br>`overlay/lib/modules/widgets/custom_extended_image_provider.dart:515-520` | `YomiKotatsu.isCloudflare()` (`Status=(403\|503)`)<br>`YomiKotatsu.withCf()`<br>`YomiKotatsu.image()` phát hiện `403`/`503` + `cf-mitigated`/`Server: cloudflare`, ném `Status=403, URL=$it`<br>`kImageLocalBridgeTimeout = Duration(seconds: 120)`, `imageTimeoutFor(Uri u)`<br>`response.stream.timeout(imageTimeoutFor(resolved), ...)` |
| 7 | **Sửa nhãn nhật ký phiên bản/thiết bị trước khi mở sink** | `overlay/lib/utils/log/logger.dart:95-110` | `AppLogger.init()` lấy `deviceDescription()`, `appVersionDescription()`, đặt `_tag = buildTag(ver, dev)` ở dòng 100 trước `_sink = _logFile!.openWrite(...)` (dòng 105) và `_initialized = true` (dòng 106) |
| 8 | **Chuẩn hóa thông báo Google Drive Client ID trống** | `overlay/lib/yomihub/cloud/cloud_backup_service.dart:75-80`<br>`overlay/lib/yomihub/cloud/cloud_backup_service.dart:532-537`<br>`overlay/lib/yomihub/cloud/cloud_backup_screen.dart:45-51` | `class CloudInputError implements Exception`<br>`GoogleDriveClientIdProvider.beginAuth()` ném `CloudInputError`<br>`_CloudBackupScreenState._guard()` bỏ tiền tố `^Exception:\s*` và ghi `LogLevel.warning` khi `e is CloudInputError` |
| 9 | **48 ngôn ngữ mới từ Aniyomi, Nekoyomi, Kotatsu (tổng 67 ngôn ngữ giao diện)** | `overlay/lib/yomihub/i18n/yomi_tr.dart:20-29`<br>`overlay/lib/yomihub/i18n/yomi_tr.dart:41-58`<br>`overlay/lib/utils/language.dart:11-17`<br>`overlay/lib/providers/l10n_providers.dart:11-34`<br>`overlay/lib/main.dart:500` | `YomiTr.languages` (bổ sung 48 mã `am..zh_Hant`)<br>`YomiTr.use()` nhận `zh_Hant`<br>`languagesMap` (`Galego`, `Norsk bokmål`, `ଓଡ଼ିଆ`, `繁體中文`)<br>`L10nLocaleState.build()` & `setLocale()` xử lý `scriptCode` (`Hant`)<br>`YomiTr.use(locale.languageCode, locale.countryCode ?? locale.scriptCode)` |
