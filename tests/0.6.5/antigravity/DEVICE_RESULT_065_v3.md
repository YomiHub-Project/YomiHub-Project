# BÁO CÁO KẾT QUẢ KIỂM THỬ THIẾT BỊ YOMIHUB 0.6.5 (VÒNG 3 — ĐỢT 6)
**Mã tài liệu**: `DEVICE_RESULT_065_v3.md`  
**Phiên bản ứng dụng kiểm thử**: `0.6.5` (`0.6.5+58`, bản dựng lại sau `07:48 25/11/2026`)  
**Tác nhân thực hiện**: `@device_tester` / `@antigravity`  
**Thời gian hoàn thành**: `09:45` ngày `25/11/2026` (Đợt 6 + Đợt 7)  
**Phạm vi**: AVD Android TV (`YomiHub_TV_API34`), Windows Portable (`YomiHub-0.6.5-windows-x64.zip`) và AVD Android 6.0 (`OOS_Android6_API23`)  
**Ghi chú quan trọng**: Điện thoại thật Note 9 (`281038ac31217ece`) do Claude tự kiểm thử — Antigravity tuyệt đối không chạm theo `STOP_DEVICE.txt`.

---

## I. BẢNG KẾT QUẢ KIỂM THỬ TỔNG QUAN (TV1–3, W1–3 & A6-1..A6-4)

| Mã ca | Hạng mục kiểm thử | Thiết bị / Môi trường | Bằng chứng ảnh thật | Giá trị `fg=` lúc chụp | Trạng thái | Ghi chú |
|:---|:---|:---|:---|:---|:---:|:---|
| **TV1** | Thanh bên có logo hình sách + nút play (không phải ô vuông) | AVD `YomiHub_TV_API34` (`emulator-5554`) | [tv01_sidebar_logo.png](file:///D:/A.I%20Project/A.I%20Project%20-%20YomiHub%20Project/YomiHub-Project/audit/audit-0.6.5/evidence/android_tv_v3/tv01_sidebar_logo.png) (44.664 B) | `topResumedActivity=ActivityRecord{cd34bb u0 com.yomihub.app/com.kodjodevf.mangayomi.MainActivity t435}` | **ĐẠT** | Logo quyển sách mở + nút play xanh + chữ `BETA` sắc nét trên Navigation Rail, hết lỗi ô vuông trống. |
| **TV2** | Không có Comic/Truyện tranh, Novel/Tiểu thuyết, Play Books, Booru, Tủ Sách | AVD `YomiHub_TV_API34` (`emulator-5554`) | [tv02_no_comic_novel.png](file:///D:/A.I%20Project/A.I%20Project%20-%20YomiHub%20Project/YomiHub-Project/audit/audit-0.6.5/evidence/android_tv_v3/tv02_no_comic_novel.png) (77.395 B) | `topResumedActivity=ActivityRecord{e6ea44c u0 com.yomihub.app/com.kodjodevf.mangayomi.MainActivity t437}` | **ĐẠT** | Kiểm chứng `uiautomator dump` tại Thư viện, Duyệt (`Cài đặt tiện ích Phim & Điện ảnh`) và Thêm: **0 mục cấm**. |
| **TV3** | D-pad duyệt được tab Duyệt/Thêm; mở trang Giới thiệu (logo) | AVD `YomiHub_TV_API34` (`emulator-5554`) | [tv03a_browse_dpad.png](file:///D:/A.I%20Project/A.I%20Project%20-%20YomiHub%20Project/YomiHub-Project/audit/audit-0.6.5/evidence/android_tv_v3/tv03a_browse_dpad.png) (123.112 B)<br>[tv03b_more_tab.png](file:///D:/A.I%20Project/A.I%20Project%20-%20YomiHub%20Project/YomiHub-Project/audit/audit-0.6.5/evidence/android_tv_v3/tv03b_more_tab.png) (75.474 B)<br>[tv03c_about_logo.png](file:///D:/A.I%20Project/A.I%20Project%20-%20YomiHub%20Project/YomiHub-Project/audit/audit-0.6.5/evidence/android_tv_v3/tv03c_about_logo.png) (89.233 B) | `tv03a`: `topResumedActivity=ActivityRecord{8211382 u0 com.yomihub.app/com.kodjodevf.mangayomi.MainActivity t436}`<br>`tv03b`, `tv03c`: `topResumedActivity=ActivityRecord{e6ea44c u0 com.yomihub.app/com.kodjodevf.mangayomi.MainActivity t437}` | **ĐẠT** | Điều hướng D-pad sang Duyệt/Thêm và nhấn nhãn `Giới thiệu` thành công; logo sách+play trắng hiện rõ tại Giới thiệu (`Beta (0.6.5)`). |
| **W1** | Tab Cập nhật mở được, không treo / không Stack Overflow | Windows Portable (`audit/audit-0.6.5/scratch/win_portable/YomiHub.exe`) | [w01_updates_tab.png](file:///D:/A.I%20Project/A.I%20Project%20-%20YomiHub%20Project/YomiHub-Project/audit/audit-0.6.5/evidence/windows_v3/w01_updates_tab.png) (149.381 B) | `proc=YomiHub.exe pid=7488 hwnd=0x410996 title='YomiHub' (visible-isolated-desktop)` | **ĐẠT** | Hiển thị đầy đủ danh sách cập nhật (`Truyện tranh 131`, `Phim & Điện ảnh 7`, `Tiểu thuyết 1`), không treo/không Stack Overflow. |
| **W2** | Tab Thêm có logo sách + nút play | Windows Portable (`audit/audit-0.6.5/scratch/win_portable/YomiHub.exe`) | [w02_more_logo.png](file:///D:/A.I%20Project/A.I%20Project%20-%20YomiHub%20Project/YomiHub-Project/audit/audit-0.6.5/evidence/windows_v3/w02_more_logo.png) (325.763 B) | `proc=YomiHub.exe pid=36284 hwnd=0xA0AFE title='YomiHub' (visible-isolated-desktop)` | **ĐẠT** | Logo quyển sách mở + nút play đen hiển thị sắc nét tại đầu tab Thêm trên nền Liquid Glass sáng. |
| **W3** | Trình duyệt trong app mở 1 trang (hết lỗi Tạo WebView thất bại) | Windows Portable (`audit/audit-0.6.5/scratch/win_portable/YomiHub.exe`) | [w03_inapp_browser.png](file:///D:/A.I%20Project/A.I%20Project%20-%20YomiHub%20Project/YomiHub-Project/audit/audit-0.6.5/evidence/windows_v3/w03_inapp_browser.png) (64.337 B) | `proc=YomiHub.exe pid=26068 hwnd=0x5F0AAE title='YomiHub' (visible-isolated-desktop)` | **ĐẠT** *(WebView2 OK)* | Trình duyệt Microsoft Edge WebView2 trong app mở thành công (thanh địa chỉ, nút điều hướng, tab `[1]`), **0 lỗi `"Tạo WebView thất bại"`**. Ghi nhận trung thực: trang hiển thị `ERR_PROXY_CONNECTION_FAILED` do hồ sơ cá nhân đang trỏ proxy chưa bật. |
| **A6-1** | Cài APK `android6`, mở app không văng, `versionName=0.6.5` | AVD `OOS_Android6_API23` (`emulator-5554`, API 23) | [a6_01_library.png](file:///D:/A.I%20Project/A.I%20Project%20-%20YomiHub%20Project/YomiHub-Project/audit/audit-0.6.5/evidence/android6_v3/a6_01_library.png) (76.160 B) | `mResumedActivity: ActivityRecord{8622a7e u0 com.yomihub.app/com.kodjodevf.mangayomi.MainActivity t61}` | **ĐẠT** | `dumpsys package` xác nhận `versionName=0.6.5`, `versionCode=4058`. Màn hình Thư viện mở ổn định, 0 crash. |
| **A6-2** | Tab Thêm có logo sách + play; Giới thiệu ghi `0.6.5` | AVD `OOS_Android6_API23` (`emulator-5554`, API 23) | [a6_02a_more_logo.png](file:///D:/A.I%20Project/A.I%20Project%20-%20YomiHub%20Project/YomiHub-Project/audit/audit-0.6.5/evidence/android6_v3/a6_02a_more_logo.png) (121.820 B)<br>[a6_02b_about.png](file:///D:/A.I%20Project/A.I%20Project%20-%20YomiHub%20Project/YomiHub-Project/audit/audit-0.6.5/evidence/android6_v3/a6_02b_about.png) (161.286 B) | `mResumedActivity: ActivityRecord{8622a7e u0 com.yomihub.app/com.kodjodevf.mangayomi.MainActivity t61}` | **ĐẠT** | Logo quyển sách mở + nút play đen sắc nét tại đầu tab Thêm và trang Giới thiệu (`Phiên bản Beta (0.6.5)`). |
| **A6-3** | Mở Duyệt $\rightarrow$ 1 nguồn tải được danh sách; kiểm TLS | AVD `OOS_Android6_API23` (`emulator-5554`, API 23) | [a6_03_browse_source.png](file:///D:/A.I%20Project/A.I%20Project%20-%20YomiHub%20Project/YomiHub-Project/audit/audit-0.6.5/evidence/android6_v3/a6_03_browse_source.png) (70.539 B) | `mResumedActivity: ActivityRecord{8622a7e u0 com.yomihub.app/com.kodjodevf.mangayomi.MainActivity t61}` | **ĐẠT** | Tải danh sách truyện thật trên **ComicK (Kotatsu)** qua HTTPS (**0 lỗi TLS/chứng chỉ**). Ghi chú: nguồn thử trước là Manga Ball kết nối HTTPS OK nhưng API nguồn trả `HTTP 500: {"error":"Bad position (limit 820): -408"}`. |
| **A6-4** | Sao lưu nhanh trên thanh Thư viện tạo tệp `.backup` | AVD `OOS_Android6_API23` (`emulator-5554`, API 23) | [a6_04_quick_backup.png](file:///D:/A.I%20Project/A.I%20Project%20-%20YomiHub%20Project/YomiHub-Project/audit/audit-0.6.5/evidence/android6_v3/a6_04_quick_backup.png) (105.119 B) | `mResumedActivity: ActivityRecord{8622a7e u0 com.yomihub.app/com.kodjodevf.mangayomi.MainActivity t61}` | **ĐẠT** | Hiện Toast `"Đã sao lưu vào /storage/emulated/0/YomiHub/backup/autobackup"`. Kiểm tra `ls -l` trước (trống) và sau: tạo tệp `.backup` (`19.770 B`). |

---

## II. CHI TIẾT KIỂM THỬ ANDROID TV (`YomiHub_TV_API34`)

- **Tệp APK kiểm thử**: `output\0.6.5\YumiHub-Android-TV-0.6.5-armeabi-v7a.apk` (`180.591.694 bytes`, thời gian sửa đổi: `08:20:08 25/11/2026` — sau mốc `07:48 25/11`, tương thích với ABI `x86,armeabi-v7a,armeabi` của AVD `YomiHub_TV_API34`).
- **Kết quả cài đặt**: `adb -s emulator-5554 install -r -d ...` $\rightarrow$ `Performing Streamed Install` $\rightarrow$ `Success`.
- **Chi tiết từng ca**:
  1. **TV1 (Logo thanh bên)**:
     - Ảnh chụp thật [tv01_sidebar_logo.png](file:///D:/A.I%20Project/A.I%20Project%20-%20YomiHub%20Project/YomiHub-Project/audit/audit-0.6.5/evidence/android_tv_v3/tv01_sidebar_logo.png) (`fg=topResumedActivity=ActivityRecord{cd34bb u0 com.yomihub.app/com.kodjodevf.mangayomi.MainActivity t435}`).
     - Logo góc trên trái thanh bên (`NavigationRail`) đã hiển thị **hình quyển sách mở màu xanh kèm nút play ở giữa** và nhãn `BETA` rõ nét, khắc phục dứt điểm lỗi ô vuông trắng/đen ở bản dựng trước.
  2. **TV2 (Loại bỏ hoàn toàn Comic, Novel, Play Books, Booru, Tủ Sách)**:
     - Kiểm tra `uiautomator dump` tại màn hình chính: chỉ có `Thư viện Phim & Điện ảnh đang trống`, `Thêm phim từ mục Duyệt để hiển thị ở đây`, `Duyệt phim`.
     - Kiểm tra `uiautomator dump` tại trang Duyệt (`tv03a_browse_dpad.png`): chỉ có `Cài đặt tiện ích Phim & Điện ảnh`, `Nguồn`, `Tiện ích 24`, `Đề xuất` cùng các nguồn phim/anime (`HotPhim`, `YouTube (NewPipe · Pure Tuber)`, `AVSub – AnimeVietsub`, `Anime47`, `AnimeVN`, `HayChill`, `HiHiPhim`).
     - Kiểm tra `uiautomator dump` tại tab Thêm (`tv02_no_comic_novel.png`, `fg=topResumedActivity=ActivityRecord{e6ea44c u0 com.yomihub.app/com.kodjodevf.mangayomi.MainActivity t437}`): chỉ gồm `Chỉ mục đã tải`, `Chế độ ẩn danh`, `Lịch sử`, `Chuyển nguồn hàng loạt`, `Trình duyệt`, `Ebook & PDF`, `AirDrop & Quicksharing`, `Hợp nhất tiện ích`, `VPN & DNS`, `Danh mục`, `Thống kê`, `Lịch`, `Sao Lưu & Đồng Bộ`, `Dữ liệu và bộ nhớ`, `Cài đặt`, `Giới thiệu`. **Không có bất kỳ mục Comic, Novel, Google Play Books, Booru hay Tủ Sách nào** (0 mục cấm).
  3. **TV3 (Điều hướng D-pad & Trang Giới thiệu)**:
     - Mở Duyệt qua nút nhãn `Duyệt phim` (`TAP '|Duyệt phim' at 1035,650`) và điều hướng D-pad (`DPAD_LEFT`, `DPAD_DOWN`, `DPAD_CENTER`): chuyển mượt mà sang tab **Duyệt** ([tv03a_browse_dpad.png](file:///D:/A.I%20Project/A.I%20Project%20-%20YomiHub%20Project/YomiHub-Project/audit/audit-0.6.5/evidence/android_tv_v3/tv03a_browse_dpad.png)) và tab **Thêm** ([tv03b_more_tab.png](file:///D:/A.I%20Project/A.I%20Project%20-%20YomiHub%20Project/YomiHub-Project/audit/audit-0.6.5/evidence/android_tv_v3/tv03b_more_tab.png), hiển thị logo sách+play lớn ở phần đầu tab Thêm).
     - Chạm nhãn `Giới thiệu` (`TAP '|Giới thiệu' at 1035,1034`) mở trang **Giới thiệu** ([tv03c_about_logo.png](file:///D:/A.I%20Project/A.I%20Project%20-%20YomiHub%20Project/YomiHub-Project/audit/audit-0.6.5/evidence/android_tv_v3/tv03c_about_logo.png), `fg=topResumedActivity=ActivityRecord{e6ea44c u0 com.yomihub.app/com.kodjodevf.mangayomi.MainActivity t437}`): hiển thị logo quyển sách mở + nút play trắng rõ nét và thông tin `Phiên bản: Beta (0.6.5)`.

---

## III. CHI TIẾT KIỂM THỬ WINDOWS PORTABLE

- **Gói kiểm thử**: `output\0.6.5\YomiHub-0.6.5-windows-x64.zip` (`132.618.152 bytes`, thời gian sửa đổi: `08:51:22 25/11/2026` — sau mốc `07:48 25/11`).
- **Thư mục chạy cô lập**: Đã giải nén trực tiếp vào `audit\audit-0.6.5\scratch\win_portable\` (không cài đặt vào hệ thống).
- **Cơ chế xác minh cửa sổ trước (`fg=`)**: Kiểm tra handle cửa sổ chính có tiêu đề `'YomiHub'` (`EnumWindows` + `IsWindowVisible` + `GetWindowThreadProcessId`) thuộc tiến trình `YomiHub.exe` trước mọi thao tác và chụp ảnh trực tiếp bằng Win32 API `PrintWindow` (`PW_RENDERFULLCONTENT`).

### 1. Kết quả chi tiết W1–W3:
1. **W1 (Tab Cập nhật mở được, không treo / không Stack Overflow)**:
   - Bằng chứng ảnh thật: [w01_updates_tab.png](file:///D:/A.I%20Project/A.I%20Project%20-%20YomiHub%20Project/YomiHub-Project/audit/audit-0.6.5/evidence/windows_v3/w01_updates_tab.png) (`fg=proc=YomiHub.exe pid=7488 hwnd=0x410996 title='YomiHub' (visible-isolated-desktop)`).
   - Màn hình **Hoạt động › Cập nhật** hiển thị đầy đủ 3 tab (`Truyện tranh 131`, `Phim & Điện ảnh 7`, `Tiểu thuyết 1`) và danh sách chương cập nhật mượt mà, không bị đứng UI hay tràn ngăn xếp (`Stack Overflow`).
   - **Trích xuất log từ `C:\Users\nguye\Documents\YomiHub\logs.txt` (phiên `09:01–09:04`)**:
     - Không có bất kỳ lỗi `Stack Overflow` hay `"Tạo WebView thất bại"` nào.
     - Các dòng có nhãn `[Lỗi` xuất hiện trong log (chủ yếu là cảnh báo `[Lỗi Nguồn 404]` / `[Lỗi Mạng]` từ các kho tiện ích cũ bên ngoài không còn tồn tại):
       ```text
       [25/11/2026 09:04:00][WARNING][YH 0.6.5 (58) • Windows 26H2 (build 26300)] [Lỗi Nguồn 404] [Kho tiện ích] Kho https://raw.githubusercontent.com/MiraiEnoki/anymex_extensions/refs/heads/main/novel_index.json không còn tồn tại (HTTP 404) – hãy xoá kho này hoặc thay địa chỉ mới trong Duyệt › Kho tiện ích.
       [25/11/2026 09:04:00][WARNING][YH 0.6.5 (58) • Windows 26H2 (build 26300)] [Lỗi Nguồn 404] [Kho tiện ích] Kho https://raw.githubusercontent.com/Schnitzel5/sugoi-modules/refs/heads/main/nsugoi.json không còn tồn tại (HTTP 404) – hãy xoá kho này hoặc thay địa chỉ mới trong Duyệt › Kho tiện ích.
       [25/11/2026 09:04:04][WARNING][YH 0.6.5 (58) • Windows 26H2 (build 26300)] [Lỗi Mạng] [Kho tiện ích] Không tải được kho https://kohiden.xyz/Kohi-den/extensions/raw/branch/main/index.min.json: ClientException: Connection closed before full header was received, uri=https://kohiden.xyz/Kohi-den/extensions/raw/branch/main/index.min.json
       [25/11/2026 09:04:05][WARNING][YH 0.6.5 (58) • Windows 26H2 (build 26300)] [Lỗi Nguồn 404] [Kho tiện ích] Kho https://raw.githubusercontent.com/MiraiEnoki/anymex_extensions/refs/heads/main/anime_index.json không còn tồn tại (HTTP 404) – hãy xoá kho này hoặc thay địa chỉ mới trong Duyệt › Kho tiện ích.
       [25/11/2026 09:04:06][WARNING][YH 0.6.5 (58) • Windows 26H2 (build 26300)] [Lỗi Nguồn 404] [Kho tiện ích] Kho https://raw.githubusercontent.com/MiraiEnoki/anymex_extensions/refs/heads/main/index.json không còn tồn tại (HTTP 404) – hãy xoá kho này hoặc thay địa chỉ mới trong Duyệt › Kho tiện ích.
       [25/11/2026 09:04:06][WARNING][YH 0.6.5 (58) • Windows 26H2 (build 26300)] [Lỗi Nguồn 404] [Kho tiện ích] Kho https://raw.githubusercontent.com/Schnitzel5/sugoi-modules/refs/heads/main/asugoi.json không còn tồn tại (HTTP 404) – hãy xoá kho này hoặc thay địa chỉ mới trong Duyệt › Kho tiện ích.
       [25/11/2026 09:04:07][WARNING][YH 0.6.5 (58) • Windows 26H2 (build 26300)] [Lỗi Nguồn 404] [Kho tiện ích] Kho https://raw.githubusercontent.com/Schnitzel5/sugoi-modules/refs/heads/main/msugoi.json không còn tồn tại (HTTP 404) – hãy xoá kho này hoặc thay địa chỉ mới trong Duyệt › Kho tiện ích.
       ```
2. **W2 (Tab Thêm có logo sách + nút play)**:
   - Bằng chứng ảnh thật: [w02_more_logo.png](file:///D:/A.I%20Project/A.I%20Project%20-%20YomiHub%20Project/YomiHub-Project/audit/audit-0.6.5/evidence/windows_v3/w02_more_logo.png) (`fg=proc=YomiHub.exe pid=36284 hwnd=0xA0AFE title='YomiHub' (visible-isolated-desktop)`).
   - Xác nhận hiển thị rõ logo quyển sách mở kết hợp nút play sắc nét ở giữa phía trên danh sách tab Thêm.
3. **W3 (Trình duyệt trong app mở 1 trang — kiểm tra lỗi WebView2)**:
   - Bằng chứng ảnh thật: [w03_inapp_browser.png](file:///D:/A.I%20Project/A.I%20Project%20-%20YomiHub%20Project/YomiHub-Project/audit/audit-0.6.5/evidence/windows_v3/w03_inapp_browser.png) (`fg=proc=YomiHub.exe pid=26068 hwnd=0x5F0AAE title='YomiHub' (visible-isolated-desktop)`).
   - Cửa sổ **Trình duyệt** trong ứng dụng khởi tạo thành công nền tảng Microsoft Edge WebView2 (hiển thị đầy đủ thanh địa chỉ URL `https://www.google.com/search?...`, nút Back, Reload, tab `[1]`), **hoàn toàn không còn lỗi `"Tạo WebView thất bại"`** (0 dòng lỗi WebView trong `logs.txt`).
   - *Ghi nhận trung thực*: Trang bên trong WebView2 đang báo `ERR_PROXY_CONNECTION_FAILED` vì hồ sơ dữ liệu người dùng hiện tại đang lưu cấu hình proxy/VPN chưa khởi động dịch vụ proxy.

---

## IV. CHI TIẾT KIỂM THỬ ANDROID 6.0 MARSHMALLOW (`OOS_Android6_API23`)

- **Tệp APK kiểm thử**: `output\0.6.5\YomiHub-0.6.5-android6-x86_64.apk` (`203.944.390 bytes`, thời gian sửa đổi: `09:20:41 AM 25/11/2026`, đã tích hợp logo `icon-glyph`).
- **Môi trường**: Máy ảo `OOS_Android6_API23` (`emulator-5554`, Android 6.0 API 23, ABI `x86_64`, màn hình `1080x1920`).
- **Cài đặt & Xác minh gói**:
  - Lệnh cài đặt: `adb -s emulator-5554 install -r -g YomiHub-0.6.5-android6-x86_64.apk` $\rightarrow$ `Performing Push Install` $\rightarrow$ `Success`.
  - Lệnh `adb -s emulator-5554 shell dumpsys package com.yomihub.app`: `versionCode=4058`, `versionName=0.6.5`, `targetSdk=36`.

### Chi tiết các ca kiểm thử A6-1..A6-4:
1. **A6-1 (Khởi động & Màn hình Thư viện)**:
   - Bằng chứng: [a6_01_library.png](file:///D:/A.I%20Project/A.I%20Project%20-%20YomiHub%20Project/YomiHub-Project/audit/audit-0.6.5/evidence/android6_v3/a6_01_library.png) (`76.160 B`, `fg=mResumedActivity: ActivityRecord{8622a7e u0 com.yomihub.app/com.kodjodevf.mangayomi.MainActivity t61}`).
   - Ứng dụng khởi động bình thường trên Android 6.0, không bị crash hay thiếu thư viện native (`libflutter.so`/`libisar.so`/`libyhcompat.so`), hiển thị đầy đủ thanh điều hướng 6 mục (`Thư viện`, `Booru`, `Tủ Sách`, `Cập nhật`, `Duyệt`, `Thêm`) và 4 tab nội dung (`Truyện tranh`, `Phim & Điện ảnh`, `Tiểu thuyết`, `Play Books`).
2. **A6-2 (Tab Thêm & Trang Giới thiệu)**:
   - Bằng chứng: [a6_02a_more_logo.png](file:///D:/A.I%20Project/A.I%20Project%20-%20YomiHub%20Project/YomiHub-Project/audit/audit-0.6.5/evidence/android6_v3/a6_02a_more_logo.png) (`121.820 B`) và [a6_02b_about.png](file:///D:/A.I%20Project/A.I%20Project%20-%20YomiHub%20Project/YomiHub-Project/audit/audit-0.6.5/evidence/android6_v3/a6_02b_about.png) (`161.286 B`), cùng `fg=mResumedActivity: ActivityRecord{8622a7e u0 com.yomihub.app/com.kodjodevf.mangayomi.MainActivity t61}`.
   - Cả tab **Thêm** và trang **Giới thiệu** hiển thị rõ ràng logo quyển sách mở + nút play đen sắc nét (`icon-glyph`), phần Phiên bản ghi rõ **`Beta (0.6.5)`**.
3. **A6-3 (Mở Duyệt $\rightarrow$ 1 nguồn tải được danh sách & Kiểm tra TLS)**:
   - Bằng chứng: [a6_03_browse_source.png](file:///D:/A.I%20Project/A.I%20Project%20-%20YomiHub%20Project/YomiHub-Project/audit/audit-0.6.5/evidence/android6_v3/a6_03_browse_source.png) (`70.539 B`, `fg=mResumedActivity: ActivityRecord{8622a7e u0 com.yomihub.app/com.kodjodevf.mangayomi.MainActivity t61}`).
   - Cài đặt và mở nguồn **ComicK (Kotatsu)** trong mục Duyệt: kết nối HTTPS thành công trên Android 6.0 (nhờ bộ CA gốc tích hợp sẵn), **0 lỗi TLS/HandshakeException/SSL** trong logcat; tải được danh sách truyện thực tế (`Online Game: Divine Knight, Is ...`, `Currently Filming`, `Invincible Mumu`, `Global Job Change: As a Necromancer, I Alone Am a Natural Disaster`). *(Ghi chú bổ sung: ảnh bìa trên lưới hiển thị icon giữ chỗ trên API 23; nguồn thử trước là Manga Ball cũng kết nối HTTPS bình thường nhưng API của trang trả `Error: Lỗi phản hồi từ nguồn Kotatsu: HTTP 500: {"error":"Bad position (limit 820): -408"}`.)*
4. **A6-4 (Sao lưu nhanh trên thanh Thư viện)**:
   - Bằng chứng: [a6_04_quick_backup.png](file:///D:/A.I%20Project/A.I%20Project%20-%20YomiHub%20Project/YomiHub-Project/audit/audit-0.6.5/evidence/android6_v3/a6_04_quick_backup.png) (`105.119 B`, `fg=mResumedActivity: ActivityRecord{8622a7e u0 com.yomihub.app/com.kodjodevf.mangayomi.MainActivity t61}`).
   - Kiểm tra `adb shell ls -la /sdcard/YomiHub/backup` trước khi bấm: `/sdcard/YomiHub/backup: No such file or directory`.
   - Sau khi nhấn nhãn `Sao lưu` (`TAP '| Sao lưu' at 765,257`): hiển thị ngay Toast `"Đã sao lưu vào /storage/emulated/0/YomiHub/backup/autobackup"` và kiểm tra `ls -la` ghi nhận tệp `.backup` thực tế mới tạo (`yomihub_2026-11-25_09_34_07.316203.backup` và `yomihub_2026-11-25_09_36_58.336449.backup`, kích thước `19.770 bytes`).
