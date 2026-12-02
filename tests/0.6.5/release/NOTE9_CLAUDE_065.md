# Kiểm thử Note 9 do Claude thực hiện (25/11/2026) — bản 0.6.5+58 (versionCode 2058, cài 07:54)
Cách làm: adb + uiautomator, chạm theo nhãn, kiểm gói đang ở trước (com.yomihub.app) trước mỗi thao tác (jobs/n9lib.ps1). Ảnh: evidence/note9_claude/ (không đưa lên GitHub).

| Ca | Kết quả | Bằng chứng |
|---|---|---|
| Cài đè bản mới | ĐẠT | dumpsys: versionName 0.6.5, versionCode 2058, lastUpdateTime 07:54:48 |
| Logo glyph tab Thêm | ĐẠT | c03_more_tab_logo.png (hình sách + play, không còn ô vuông) |
| Sao lưu nhanh (nút "Sao lưu" thanh Thư viện) | ĐẠT | c02_quickbackup_*.png; tệp mới /sdcard/YomiHub/backup/autobackup/yomihub_2026-11-25_08_04_08.821212.backup 25 359 468 B |
| Bộ lọc Quốc Gia Phát Hành | **LỖI (bản 07:46) → ĐẠT (bản 10:22)** | Comick: nhóm Sắp Xếp/Tình Trạng/Danh Mục/Năm Phát Hành/Thể Loại; "Type: Manga/Manhwa/Manhua" bị xếp vào Danh Mục (c05_comick_type.png). MangaDex: "Original language" → Bản dịch (đúng thiết kế). Sửa: `_looksLikeOrigin` trong filter_v2_classifier.dart + 3 test yh_062. |
| Tìm ảnh (Lens/SauceNAO) | CHƯA KIỂM | — |

## Claude kiểm ảnh TV của Antigravity (08:43) — evidence/android_tv_v3/
- tv01_sidebar_logo.png: ảnh thật YomiHub TV, thanh bên có logo sách + play + BETA, chỉ có Thư viện/Cập nhật/Duyệt/Thêm → **ĐẠT** (logo đã sửa).
- tv03b_more_tab.png: tab Thêm, logo sách + play trắng trên nền tối → **ĐẠT**.
- tv03c_about_logo.png: Giới thiệu, logo đúng, "Phiên bản Beta (0.6.5)" → **ĐẠT**.
- 5 ảnh khác nhau (md5 khác nhau).

## Claude kiểm ảnh Windows của Antigravity (09:18) — evidence/windows_v3/ (bản portable 08:51 25/11)
- w01_updates_tab.png: cửa sổ YomiHub thật, tab Cập nhật hiện danh sách chương (Truyện tranh 133) — **ĐẠT** (không Stack Overflow).
- w02_more_logo.png: tab Thêm, logo sách + play — **ĐẠT**.
- w03_inapp_browser.png: WebView2 tạo được (trang lỗi Edge hiển thị trong app) → lỗi "Tạo WebView thất bại" **ĐÃ HẾT**. Trang báo ERR_PROXY_CONNECTION_FAILED: `vpn_service.dart:394 windowsWebViewProxyArg()` cho WebView đi qua 127.0.0.1:<httpPort> khi cài đặt VPN đã lưu bật dịch vụ + phạm vi WebView/Trình duyệt, nhưng dịch vụ chưa chạy. Mã không đổi so với v0.6.4 → ghi "Đã biết" (cùng nhóm K2 Danbooru), đề xuất 0.6.6: chỉ đặt --proxy-server khi dịch vụ đã lên, hoặc báo rõ trong trình duyệt.
- 3 ảnh khác nhau (md5 khác nhau).

## Claude kiểm ảnh Android 6 của Antigravity (09:47) — evidence/android6_v3/ (APK android6-x86_64 09:20)
- a6_02a_more_logo.png, a6_02b_about.png: ảnh thật, logo sách + play, "Beta (0.6.5)" — **ĐẠT**.
- a6_03_browse_source.png: ComicK (Kotatsu) tải danh sách tên truyện — **ĐẠT** phần danh sách; **ảnh bìa chưa hiện** (ô xám) — cần kiểm thêm (chờ tải hay lỗi chứng chỉ CDN ảnh trên Android 6) → ghi "cần kiểm".

## Android 6 — ảnh bìa (Claude kiểm 10:18, evidence/android6_v3/a6_05_*)
- ComicK: chờ 60 s → 4/4 bìa hiện (a6_05_covers_comick.png) — **ĐẠT** (ô xám lúc trước chỉ là chưa tải xong).
- MangaDex (Kotatsu: HTTP 500 Handshake failed; Kiritokmn: HTTP 0) trên Android 6 — ghi "Đã biết" trong changelog (giới hạn TLS Android 6); trên Note 9 Android 10 MangaDex chạy.


## Bộ lọc Quốc Gia — kiểm lại trên bản dựng main4 (APK arm64 10:22, cài 10:26:35, versionCode 2058)
- Comick → Bộ lọc: nhóm (uiautomator) Sắp Xếp | Tình Trạng | Danh Mục | **Quốc Gia Phát Hành** | Năm Phát Hành | Thể Loại | Khác.
- c06_country_filter_comick.png: Danh Mục = Shounen/Shoujo/Seinen/Josei (không còn Type).
- c07_country_options.png: **Quốc Gia Phát Hành = Manga / Manhwa / Manhua** — **ĐẠT**.

## TV bản cuối (main4, APK TV x86_64 10:46) — Claude kiểm 11:04
- evidence/android_tv_v4/tv_01_logo_v4.png: ảnh thật, thanh bên có logo sách + play + BETA; chỉ Thư viện/Cập nhật/Duyệt/Thêm — **ĐẠT** (không hồi quy). APK TV chứa icon-glyph.png sha256 khớp overlay.

## Android 6 bản cuối (main4, android6-x86_64 11:34) — Claude kiểm 12:06, evidence/android6_v4/
- a6v4_02_comick_country.png: ComicK (Kotatsu) "Quốc Gia Phát Hành" = Manga/Manhwa/Manhua/Khác — **ĐẠT**.
- a6v4_06_reader_longpress_menu.png + a6v4_07_find_image_sheet.png: giữ trang → nút "Tìm ảnh" → sheet "Tìm kiếm bằng hình ảnh" (Google Lens mờ vì trang cục bộ không có URL công khai; SauceNAO + ô API key) — **ĐẠT** (không bấm tìm thật).
- Nhỏ (0.6.6): nhãn nút sheet ảnh xuống dòng từng chữ trên màn hẹp.
## Tổng hợp trước phát hành (12:06)
- verify_sha256_065.ps1: 17 KHỚP, 0 lỗi, 0 thừa. Pipeline verify 11:38 exit 0. Test pipeline 1044/1044; yh_062 36/36 (x065_b08).
