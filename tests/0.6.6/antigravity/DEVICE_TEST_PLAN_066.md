# KẾ HOẠCH KIỂM THỬ ỔN ĐỊNH THIẾT BỊ YOMIHUB 0.6.6

**Mã tài liệu**: `DEVICE_TEST_PLAN_066.md`  
**Phiên bản mục tiêu**: `YomiHub 0.6.6`  
**Tác nhân lập kế hoạch**: `test-planner` (Nhiệm vụ D3 — Phần D, Đợt 1)  
**Điều phối**: Claude (thay mặt chủ dự án Kiệt)  
**Ngày lập**: `25/11/2026`  
**Trạng thái kích hoạt**: **CHỜ TÍN HIỆU** — chỉ thực thi kiểm thử thiết bị/máy ảo sau khi có tệp `audit/audit-0.6.6/antigravity/GO_DEVICE_066.txt`.

---

## I. QUY TẮC CỨNG VÀ RÀO CHẮN AN TOÀN

1. **Cổng thực thi (`GO_DEVICE_066.txt`)**:
   - Tuyệt đối **KHÔNG** chạy `adb`, khởi động AVD/emulator hoặc mở ứng dụng khi chưa có tệp `audit/audit-0.6.6/antigravity/GO_DEVICE_066.txt`.
2. **Bảo vệ thiết bị thật của chủ dự án (`Samsung Galaxy Note 9` — `281038ac31217ece`)**:
   - Tuân thủ tuyệt đối `STOP_DEVICE.txt` và `05_testing_kiem_tra.md` (mục 8): mọi tác tử Antigravity **CHỈ** kiểm thử trên **AVD** và **Windows cô lập**, tuyệt đối không thao tác trên Note 9.
3. **Quy tắc bằng chứng thật (`fg=`, không trùng ảnh, không ảnh chữ tự dựng)**:
   - Không tạo hoặc nộp ảnh chữ tự dựng (`[PASSED] ...`).
   - Không 2 ca kiểm thử dùng chung 1 ảnh (kiểm tra mã băm MD5 duy nhất cho từng ảnh).
   - Thời gian tạo mọi bằng chứng phải **sau mốc thời gian dựng bản `0.6.6`** tương ứng.
   - Mọi ảnh chụp đều phải kèm giá trị `fg=` đo ngay tại thời điểm chụp:
     - **AVD Android**: chạy `adb -s <serial> shell dumpsys activity activities` (lấy dòng `mResumedActivity` / `topResumedActivity`), xác nhận gói đang ở trước là `com.yomihub.app` trước khi chạm và khi chụp ảnh. Thao tác chạm ưu tiên tìm nhãn từ `uiautomator dump` (xóa tệp XML tạm trước khi dump). Nếu xuất hiện hộp thoại hệ thống `"System UI isn't responding"`, bấm `"Wait"` trước khi chụp.
     - **Windows**: chạy Win32 `EnumWindows` + `IsWindowVisible` + `GetWindowThreadProcessId` + `PrintWindow(..., PW_RENDERFULLCONTENT)` để xác minh đúng cửa sổ chính `proc=YomiHub.exe pid=<pid> hwnd=<hwnd> title='YomiHub'`, tuyệt đối không dùng `MainWindowHandle` (dễ trỏ nhầm cửa sổ phụ).
4. **Bảo vệ dữ liệu thật trên Windows**:
   - Do bản Windows Portable dùng chung thư mục dữ liệu `Documents\YomiHub` và `Documents\Mangayomi` (chứa `mangayomiDb.isar` và `databases\yomihub_prefs.hive`), **trước khi** chạy bất kỳ ca nào ghi dữ liệu/sao lưu/Tủ Sách/VPN, bắt buộc:
     1. Tắt hoàn toàn mọi tiến trình `YomiHub.exe`.
     2. Ghi lại kích thước gốc của `Documents\Mangayomi\databases\mangayomiDb.isar` (hoặc vị trí thư mục dữ liệu đang dùng).
     3. Đổi tên tạm `Documents\YomiHub` $\rightarrow$ `Documents\YomiHub.bak_066` và `Documents\Mangayomi` $\rightarrow$ `Documents\Mangayomi.bak_066`.
     4. Thực hiện kiểm thử trên hồ sơ sạch.
     5. Tắt app, xóa/chuyển thư mục thử sang `audit/audit-0.6.6/scratch/` và đổi tên 2 thư mục gốc trở lại nguyên vẹn, đối chiếu lại kích thước `mangayomiDb.isar`.
5. **An toàn mạng, tài khoản & Cloudflare**:
   - Không đăng nhập tài khoản thật, không tạo tài khoản, không nhập mật khẩu/token/API key thật vào bằng chứng hay ghi chú.
   - Không vượt/giải CAPTCHA hay bấm giải Cloudflare thay người dùng; với ca Cloudflare WebView chỉ xác minh ứng dụng mở đúng màn hình thử thách WebView và ghi nhận nhật ký đúng ngữ cảnh.
   - Với chức năng "Tìm ảnh" trong trình đọc, chỉ kiểm tra mở menu/sheet cục bộ, không bấm gửi ảnh thật ra dịch vụ ngoài.
6. **Quy tắc quản lý AVD (khi có `GO_DEVICE_066.txt`)**:
   - Dùng thống nhất `adb.exe` theo `scripts/lib/common.ps1` (tránh xung đột 2 server adb).
   - Đặt `$env:ANDROID_SDK_ROOT = $env:ANDROID_HOME = "$env:LOCALAPPDATA\Android\Sdk"` (nơi chứa system image của AVD).
   - Trước khi bật AVD mới: tắt toàn bộ emulator cũ (`adb emu kill` + dừng tiến trình `emulator`/`qemu`), chờ $\ge 15\text{ s}$, xóa tệp `*.lock` trong thư mục AVD nếu còn, và dừng Gradle/Kotlin daemon nếu chiếm RAM.

---

## II. MA TRẬN MÔI TRƯỜNG VÀ BAO PHỦ HẠNG MỤC BẮT BUỘC

### 2.1 Ba môi trường kiểm thử
| Mã môi trường | Thiết bị / Môi trường | Cấu hình / Kiến trúc | Tệp cài đặt `0.6.6` dự kiến | Thư mục lưu bằng chứng (`audit/audit-0.6.6/evidence/...`) |
|---|---|---|---|---|
| **ENV-TV** | **AVD Android TV** (`YomiHub_TV_API34`; dự phòng kiểm ABI `x86_64` trên `YomiHub056_Phone_API34` nếu cần) | Android TV API 34 (`x86,armeabi-v7a,armeabi`) | `output\0.6.6\YumiHub-Android-TV-0.6.6-armeabi-v7a.apk` *(và `-x86_64.apk` nếu chạy thêm trên API34 x86_64)* | `evidence/android_tv/` |
| **ENV-A6** | **AVD Android 6.0** (`OOS_Android6_API23`) | Android 6.0 Marshmallow, API 23 (`x86_64`) | `output\0.6.6\YomiHub-0.6.6-android6-x86_64.apk` | `evidence/android6/` |
| **ENV-WIN** | **Windows 10/11 x64** | 64-bit desktop (3 gói phân phối) | 1. **Portable**: `YomiHub-0.6.6-windows-x64.zip` *(và `-full.zip` cho kiểm thử MES/Java)*<br>2. **Setup**: `YomiHub-0.6.6-windows-x64-Setup.exe`<br>3. **Appx**: `YomiHub-0.6.6-windows-x64.appxbundle` | `evidence/windows/` |

### 2.2 Đối chiếu 10 hạng mục bắt buộc trên 3 môi trường
| STT | Hạng mục bắt buộc | AVD Android TV (`ENV-TV`) | AVD Android 6 (`ENV-A6`) | Windows (`ENV-WIN`) |
|---|---|---|---|---|
| 1 | **Mở app & kiểm tra gói cài** | `TC_TV_01` | `TC_A6_01` | `TC_WIN_01` (Portable / Setup / Appx) |
| 2 | **Màn hình chờ 5 s (morph vuông→tròn)** | `TC_TV_02` | `TC_A6_02` | `TC_WIN_02` |
| 3 | **Duyệt + bộ lọc ô chọn** | `TC_TV_04` (chỉ nguồn Phim & Điện ảnh) | `TC_A6_03` (Mangayomi/Aniyomi/Kotatsu + ô chọn) | `TC_WIN_03` |
| 4 | **Trình đọc** | *(Không có Comic/Novel/Play Books — kiểm mục cấm ở `TC_TV_03`)* | `TC_A6_04` (Manga + Ebook/PDF + menu Tìm ảnh cục bộ) | `TC_WIN_04` |
| 5 | **Trình phát + nhớ vị trí phát** | `TC_TV_05` (kèm D-pad) | `TC_A6_05` | `TC_WIN_05` |
| 6 | **Tủ Sách Cá Nhân** | `TC_TV_03` (**XÁC MINH KHÔNG CÓ**) | `TC_A6_06` | `TC_WIN_06` |
| 7 | **Sao lưu nhanh** | `TC_TV_06` (trên Thư viện Phim) | `TC_A6_07` | `TC_WIN_07` (cô lập dữ liệu thật) |
| 8 | **VPN & DNS** | `TC_TV_07` | `TC_A6_08` | `TC_WIN_08` (kèm WebView2 proxy) |
| 9 | **Cloudflare WebView** | `TC_TV_08` (mở trang thử thách từ nguồn phim/WebView) | `TC_A6_09` | `TC_WIN_09` |
| 10 | **Nhật ký ứng dụng (`YomiHub-log`)** | `TC_TV_09` | `TC_A6_10` | `TC_WIN_10` |

---

## III. KỊCH BẢN KIỂM THỬ CHI TIẾT — ENV-TV (AVD ANDROID TV)

> **Lưu ý đặc thù Android TV**:
> - `YomiHub_TV_API34` có ABI `x86,armeabi-v7a,armeabi` nên cài bản `YumiHub-Android-TV-0.6.6-armeabi-v7a.apk`.
> - Nếu chạy bổ sung trên `YomiHub056_Phone_API34` (`x86_64`), khởi chạy bằng `adb shell am start -n com.yomihub.app/com.kodjodevf.mangayomi.MainActivity`.
> - Điều hướng ưu tiên bằng phím D-pad (`KEYCODE_DPAD_UP/DOWN/LEFT/RIGHT`, `KEYCODE_DPAD_CENTER`) kết hợp xác nhận tọa độ/nhãn qua `uiautomator`.

### `TC_TV_01` — Cài đặt và mở ứng dụng trên AVD Android TV
- **Mục tiêu**: Xác minh APK `YumiHub Android TV 0.6.6` cài đặt thành công, khởi chạy ổn định vào giao diện TV, hiển thị đúng `versionName=0.6.6` và logo `icon-glyph` (sách mở + nút play) trên thanh bên.
- **Nền tảng**: AVD Android TV (`YomiHub_TV_API34`, API 34) — `YumiHub-Android-TV-0.6.6-armeabi-v7a.apk`.
- **Các bước mở & thao tác**:
  1. Dọn emulator cũ, khởi động `YomiHub_TV_API34` tới `sys.boot_completed=1`.
  2. Chạy `adb -s <emu> install -r -d output\0.6.6\YumiHub-Android-TV-0.6.6-armeabi-v7a.apk`.
  3. Kiểm tra gói: `adb -s <emu> shell dumpsys package com.yomihub.app` (lọc `versionCode`, `versionName`, `primaryCpuAbi`).
  4. Khởi chạy app: `adb -s <emu> shell am start -n com.yomihub.app/com.kodjodevf.mangayomi.MainActivity`.
  5. Chờ hết màn hình chờ (6–7 s), kiểm tra `dumpsys activity activities` xác nhận `fg` là `com.yomihub.app`, điều hướng D-pad vào `Thêm › Giới thiệu`.
- **Kết quả mong đợi**:
  - Cài đặt báo `Success`; `versionName` là `0.6.6`.
  - Màn hình chính mở lên mượt mà, thanh bên (`NavigationRail`) hiển thị rõ logo sách + nút play (không bị ô vuông đặc) và nhãn phiên bản `0.6.6`.
  - Không có lỗi `FATAL`, `ANR`, `UnsatisfiedLinkError` trong `logcat`.
- **Ảnh/video/log cần thu thập (kèm kiểm tra `fg=`)**:
  - Ảnh `evidence/android_tv/tv01a_home_sidebar_logo.png` (ghi rõ `fg=topResumedActivity=...com.yomihub.app/...`).
  - Ảnh `evidence/android_tv/tv01b_about_version.png` (ghi rõ `fg=...`).
  - Log `evidence/android_tv/tv01_install_logcat.txt` (kết quả `dumpsys package` + `logcat` lọc `FATAL|ANR|UnsatisfiedLink`).

### `TC_TV_02` — Màn hình chờ 5 s (hiệu ứng morph vuông→tròn) trên Android TV
- **Mục tiêu**: Xác minh màn hình chờ `YomiSplash` chạy đủ ~5 giây và logo thực hiện hiệu ứng biến đổi hình dạng mượt từ vuông sang tròn (`morphRadius` 0 → size/2) cùng nền aurora và thanh tiến độ trước khi vào app.
- **Nền tảng**: AVD Android TV (`YomiHub_TV_API34`).
- **Các bước mở & thao tác**:
  1. Đảm bảo app đã tắt hoàn toàn (`adb -s <emu> shell am force-stop com.yomihub.app`).
  2. Bắt đầu quay màn hình 10 giây: `adb -s <emu> shell screenrecord --time-limit 10 /sdcard/tv02_splash.mp4` đồng thời chạy `am start -n com.yomihub.app/com.kodjodevf.mangayomi.MainActivity`.
  3. Chụp nhanh 2 khung hình hoặc trích xuất từ video tại thời điểm ~0,5 s (logo vuông / đầu pha morph) và ~2,5 s (logo tròn hoàn toàn + trạng thái khởi động), cộng khung hình lúc vừa vào màn chính (~5,5 s).
- **Kết quả mong đợi**:
  - Tổng thời gian hiển thị màn hình chờ xấp xỉ 5 giây (`YomiSplash.total = 5000 ms`).
  - Thấy rõ chuyển động bo tròn dần từ góc vuông sang hình tròn (`borderRadius` tăng dần), tên ứng dụng và thanh tiến độ; sau 5 s chuyển êm sang giao diện TV mà không nháy trắng hay giật dựng lại cây widget.
- **Ảnh/video/log cần thu thập (kèm kiểm tra `fg=`)**:
  - Video `evidence/android_tv/tv02_splash_5s.mp4`.
  - Ảnh `evidence/android_tv/tv02a_splash_square_start.png` và `evidence/android_tv/tv02b_splash_round_end.png` (ghi `fg=` của `com.yomihub.app` trong suốt quá trình mở).

### `TC_TV_03` — Xác minh CỨNG Android TV KHÔNG CÓ Comic, Novel, Play Books, Booru, Tủ Sách
- **Mục tiêu**: Đảm bảo bản dựng Android TV loại bỏ hoàn toàn **Comic (Truyện tranh)**, **Novel (Tiểu thuyết)**, **Google Play Books**, **Booru**, và **Tủ Sách Cá Nhân**.
- **Nền tảng**: AVD Android TV (`YomiHub_TV_API34`).
- **Các bước mở & thao tác**:
  1. Tại màn hình chính, chạy `uiautomator dump` kiểm tra các mục trên thanh bên (`NavigationRail`) và các tab nội dung.
  2. Điều hướng D-pad lần lượt qua 4 mục thanh bên: **Thư viện**, **Cập nhật**, **Duyệt**, **Thêm**.
  3. Tại tab **Thêm**, cuộn hết danh sách từ trên xuống dưới bằng D-pad (`DPAD_DOWN`), đồng thời kiểm tra mục **Bật/Tắt tính năng & Nguồn mở rộng** (nếu có trong Thêm/Cài đặt).
  4. Chạy `uiautomator dump` ở mỗi màn hình và tìm kiếm chuỗi cấm (`Comic`, `Truyện tranh`, `Novel`, `Tiểu thuyết`, `Play Books`, `Booru`, `Tủ Sách`, `Bookshelf`).
- **Kết quả mong đợi**:
  - Thanh bên chỉ có 4 mục: **Thư viện**, **Cập nhật**, **Duyệt**, **Thêm**.
  - Thư viện/Cập nhật/Duyệt chỉ hiển thị nội dung **Phim & Điện ảnh** (Anime/Video).
  - Tab **Thêm** và các trang con **0 có bất kỳ mục nào** thuộc 5 nhóm cấm (`Comic/Truyện tranh`, `Novel/Tiểu thuyết`, `Play Books`, `Booru`, `Tủ Sách Cá Nhân`).
- **Ảnh/video/log cần thu thập (kèm kiểm tra `fg=`)**:
  - Ảnh `evidence/android_tv/tv03a_library_film_only.png` (`fg=...`).
  - Ảnh `evidence/android_tv/tv03b_more_no_forbidden.png` (`fg=...`).
  - Tệp `evidence/android_tv/tv03_uiautomator_audit.txt` (kết quả dump XML & đếm 0 mục cấm).

### `TC_TV_04` — Duyệt nguồn phim & bộ lọc ô chọn bằng D-pad trên Android TV
- **Mục tiêu**: Xác minh màn hình **Duyệt** trên Android TV tải được danh sách nguồn phim/anime, mở được một nguồn, và mở/thao tác **bộ lọc ô chọn (`FilterV2Sheet`)** bằng D-pad không lỗi.
- **Nền tảng**: AVD Android TV (`YomiHub_TV_API34`).
- **Các bước mở & thao tác**:
  1. Từ thanh bên, di chuyển D-pad tới tab **Duyệt** $\rightarrow$ nhấn `DPAD_CENTER`.
  2. Chọn hoặc cài đặt một nguồn Phim & Điện ảnh hoạt động tốt (ví dụ nguồn Anime/Phim khả dụng trên repo cục bộ hoặc nguồn có sẵn).
  3. Mở danh sách phim của nguồn, sau đó nhấn nút **Bộ lọc** trên giao diện.
  4. Dùng D-pad di chuyển giữa các nhóm bộ lọc ô chọn (ví dụ `Sắp Xếp`, `Thể Loại`, `Quốc Gia Phát Hành` nếu nguồn hỗ trợ), chọn 1 tiêu chí sắp xếp (kiểm tra chọn-một) và 1–2 ô thể loại, nhấn **Áp dụng / Bộ Lọc**.
- **Kết quả mong đợi**:
  - Mở danh sách nguồn và danh mục phim thành công; tiêu điểm (focus) D-pad hiển thị rõ ràng.
  - Bảng bộ lọc ô chọn mở đúng, không tràn màn hình TV, thao tác chọn/bỏ chọn bằng D-pad phản hồi đúng và trả về kết quả lọc tương ứng.
- **Ảnh/video/log cần thu thập (kèm kiểm tra `fg=`)**:
  - Ảnh `evidence/android_tv/tv04a_browse_sources.png` (`fg=...`).
  - Ảnh `evidence/android_tv/tv04b_filter_checkboxes.png` (`fg=...`).
  - Ảnh `evidence/android_tv/tv04c_filter_applied.png` (`fg=...`).

### `TC_TV_05` — Trình phát video & nhớ vị trí phát trên Android TV
- **Mục tiêu**: Xác minh trình phát video TV phát ổn định (không màn hình đen), điều khiển được bằng D-pad (tạm dừng/phát, tua), và **nhớ chính xác vị trí đã xem** khi thoát ra mở lại cùng tập phim.
- **Nền tảng**: AVD Android TV (`YomiHub_TV_API34`).
- **Các bước mở & thao tác**:
  1. Đẩy một video thử cục bộ (ví dụ `Test_Anime_VOD.mp4` hoặc tệp MP4 thử >= 60 giây) vào `/sdcard/Movies/` nếu cần kiểm nguồn cục bộ, hoặc mở một tập từ nguồn phim ổn định có thời lượng >= 2 phút.
  2. Mở tập phim trong trình phát, kiểm tra hình ảnh hiển thị (không đen màn).
  3. Dùng D-pad tua tới mốc thời gian rõ ràng (ví dụ khoảng `00:45` hoặc `01:00`), chờ phát ổn định thêm ~5–10 giây để `resume_store` / `lastPageRead` lưu vị trí.
  4. Chụp ảnh lúc đang ở mốc thời gian này, rồi thoát trình phát (nhấn `KEYCODE_BACK`).
  5. Mở lại chính tập phim đó, quan sát và chờ ~3–5 giây cho quá trình khôi phục vị trí (`resume`).
- **Kết quả mong đợi**:
  - Video phát đúng tỷ lệ khung hình trên TV, điều khiển D-pad (Play/Pause/Seek) hoạt động mượt.
  - Khi mở lại tập phim, trình phát tự động tua và tiếp tục phát gần đúng mốc đã dừng trước đó (sai lệch nằm trong ngưỡng cho phép của HLS/keyframe, không quay về `00:00`).
- **Ảnh/video/log cần thu thập (kèm kiểm tra `fg=`)**:
  - Ảnh `evidence/android_tv/tv05a_player_before_exit.png` (rõ thanh tiến độ ở mốc đã tua, `fg=...`).
  - Ảnh `evidence/android_tv/tv05b_player_resumed.png` (rõ vị trí khôi phục sau khi mở lại, `fg=...`).
  - Video `evidence/android_tv/tv05_dpad_playback_resume.mp4`.

### `TC_TV_06` — Sao lưu nhanh trên Android TV
- **Mục tiêu**: Xác minh nút **Sao lưu nhanh** trên thanh tiêu đề **Thư viện** (hoặc màn hình Sao lưu trong Thêm) tạo tệp `.backup` thành công vào thư mục `autobackup` mà không bị lỗi UI/context trên TV.
- **Nền tảng**: AVD Android TV (`YomiHub_TV_API34`).
- **Các bước mở & thao tác**:
  1. Chuyển sang tab **Thư viện** (hoặc kiểm tra vị trí nút `Sao lưu` trên AppBar TV).
  2. Kiểm tra thư mục `/sdcard/YomiHub/backup/autobackup` trước khi bấm (`adb shell ls -la`).
  3. Dùng D-pad/nhãn `uiautomator` chọn nút **Sao lưu** trên thanh công cụ Thư viện (nếu bật hộp thoại xác nhận thì chọn **Sao lưu**).
  4. Quan sát Toast thông báo và kiểm tra lại tệp mới sinh trong thư mục `autobackup`.
- **Kết quả mong đợi**:
  - Hiển thị Toast `"Đã sao lưu vào ...autobackup"`.
  - Xuất hiện tệp `.backup` mới có dung lượng > 0 byte và thời gian tạo khớp thời điểm kiểm.
- **Ảnh/video/log cần thu thập (kèm kiểm tra `fg=`)**:
  - Ảnh `evidence/android_tv/tv06_quick_backup_toast.png` (`fg=...`).
  - Log `evidence/android_tv/tv06_backup_files.txt` (`ls -la` trước và sau khi bấm).

### `TC_TV_07` — VPN & DNS trên Android TV
- **Mục tiêu**: Xác minh trang **VPN & DNS** mở được từ tab **Thêm**, điều hướng được qua các mục Dịch vụ VPN, Phạm vi, DNS-over-HTTPS (`DoH`) và không crash khi bật/tắt cài đặt DNS hoặc kiểm tra trạng thái dịch vụ.
- **Nền tảng**: AVD Android TV (`YomiHub_TV_API34`).
- **Các bước mở & thao tác**:
  1. Từ tab **Thêm**, dùng D-pad mở mục **VPN & DNS**.
  2. Kiểm tra hiển thị hub 5 mục của `VpnScreen`, mở mục **DNS** (`YomiDnsSection`).
  3. Bật công tắc **DNS-over-HTTPS (DoH)**, mở danh sách **Nhà cung cấp DNS** chọn một provider (ví dụ Cloudflare hoặc Google), rồi quay lại hub VPN & DNS kiểm tra mục **Dịch vụ VPN** / **VPN cho tiện ích, WebView & trình duyệt**.
- **Kết quả mong đợi**:
  - Toàn bộ giao diện `VPN & DNS` hiển thị chuẩn trên màn hình TV, D-pad di chuyển được tới từng mục.
  - Thay đổi DoH/Nhà cung cấp DNS lưu thành công, không treo hoặc văng app.
- **Ảnh/video/log cần thu thập (kèm kiểm tra `fg=`)**:
  - Ảnh `evidence/android_tv/tv07a_vpn_hub.png` (`fg=...`).
  - Ảnh `evidence/android_tv/tv07b_dns_settings.png` (`fg=...`).

### `TC_TV_08` — Cloudflare WebView trên Android TV
- **Mục tiêu**: Xác minh trên Android TV khi truy cập trang/nguồn có Cloudflare (hoặc mở trình duyệt / thử thách WebView `Xác minh Cloudflare · <host>`), WebView khởi tạo thành công, hiển thị giao diện thử thách hoặc thông báo trạng thái rõ ràng mà không crash tiến trình TV (TUYỆT ĐỐI KHÔNG tự giải CAPTCHA).
- **Nền tảng**: AVD Android TV (`YomiHub_TV_API34`).
- **Các bước mở & thao tác**:
  1. Trong mục **Duyệt** (ví dụ nguồn phim báo Cloudflare như AVSub) hoặc **Thêm › Trình duyệt**, kích hoạt mở WebView tới URL mục tiêu có bảo vệ Cloudflare.
  2. Chờ tối đa 15 s để WebView nạp trang `Xác minh Cloudflare · <host>` hoặc trang chờ Cloudflare.
  3. Quan sát UI và trích xuất log ứng dụng / `logcat` liên quan `[Cloudflare]`, rồi đóng màn WebView bằng `KEYCODE_BACK` (không cố bấm vượt CAPTCHA).
- **Kết quả mong đợi**:
  - WebView Android TV mở lên được (không lỗi thiếu WebView provider hay crash `MissingWebViewPackageException`).
  - Ghi nhận log trạng thái Cloudflare rõ ràng trong nhật ký ứng dụng và thoát về màn trước an toàn.
- **Ảnh/video/log cần thu thập (kèm kiểm tra `fg=`)**:
  - Ảnh `evidence/android_tv/tv08_cloudflare_webview.png` (`fg=...`).
  - Log `evidence/android_tv/tv08_cf_log.txt`.

### `TC_TV_09` — Nhật ký ứng dụng & kiểm tra tiền tố `YomiHub-log` trên Android TV
- **Mục tiêu**: Xác minh màn hình **Nhật ký ứng dụng** đọc/lọc được nhật ký mượt mà và **tên tệp nhật ký lưu trên máy / xuất chia sẻ mang tiền tố `YomiHub-log`**.
- **Nền tảng**: AVD Android TV (`YomiHub_TV_API34`).
- **Các bước mở & thao tác**:
  1. Vào **Thêm › Giới thiệu** $\rightarrow$ kiểm tra công tắc **Ghi nhật ký**, mở **Nhật ký ứng dụng** (`/appLog`).
  2. Kiểm tra danh sách dòng log mới nhất, thử lọc `Chỉ lỗi` và ô `Tìm trong nhật ký`.
  3. Kiểm tra thư mục lưu trữ nhật ký mặc định (`/sdcard/YomiHub/` hoặc thư mục app support qua `adb shell ls -la`) và thử bấm **Chia sẻ nhật ký ứng dụng** (chỉ mở sheet chia sẻ/kiểm tên tệp đính kèm, không gửi ra ngoài).
- **Kết quả mong đợi**:
  - Màn hình **Nhật ký ứng dụng** tải xong danh sách (không quay vòng vô tận), hiển thị header `Logger initialized (phiên mới) ... YomiHub 0.6.6`.
  - Tệp nhật ký tồn tại trên bộ nhớ và/hoặc tệp chia sẻ có tên bắt đầu bằng tiền tố **`YomiHub-log`** (ví dụ `YomiHub-log*.txt`). Nếu bản dựng vẫn dùng `logs.txt` cũ thì ghi nhận rõ **KHÔNG ĐẠT / LỖI TỒN ĐỌNG** kèm bằng chứng `ls -la`.
  - Không lộ mật khẩu/token/JSON header nhạy cảm trong nội dung log.
- **Ảnh/video/log cần thu thập (kèm kiểm tra `fg=`)**:
  - Ảnh `evidence/android_tv/tv09a_app_log_screen.png` (`fg=...`).
  - Ảnh `evidence/android_tv/tv09b_share_log_prefix.png` (`fg=...`).
  - Log `evidence/android_tv/tv09_log_files_ls.txt` (kết quả `ls -la` thư mục log và trích đoạn đầu tệp log).

---

## IV. KỊCH BẢN KIỂM THỬ CHI TIẾT — ENV-A6 (AVD ANDROID 6.0 MARSHMALLOW)

> **Lưu ý đặc thù Android 6.0 (`OOS_Android6_API23`, API 23 `x86_64`)**:
> - Cài bản `YomiHub-0.6.6-android6-x86_64.apk` bằng `adb -s <emu> install -r -g ...` (cấp sẵn quyền runtime).
> - Android 6 dùng nhánh giải mã ảnh dự phòng Dart và nạp 121 CA gốc (`YomiA6Tls`); một số domain có thể vẫn chịu chặn SNI từ nhà mạng (ghi nhận trung thực đối chứng, phân biệt rõ lỗi TLS hệ thống với lỗi mạng ISP).

### `TC_A6_01` — Cài đặt, mở app & tương thích API 23 trên AVD Android 6
- **Mục tiêu**: Xác minh APK `android6` phiên bản `0.6.6` cài đặt thành công trên Android 6.0 API 23, khởi chạy vào màn hình chính không crash thư viện native (`libflutter.so`, `libisar.so`, `libyhcompat.so`), hiển thị đầy đủ thanh điều hướng 6 mục (gồm `Tủ Sách`) và logo mới ở tab `Thêm` / `Giới thiệu`.
- **Nền tảng**: AVD Android 6.0 (`OOS_Android6_API23`, API 23 `x86_64`) — `YomiHub-0.6.6-android6-x86_64.apk`.
- **Các bước mở & thao tác**:
  1. Dọn emulator cũ, khởi động `OOS_Android6_API23` tới `sys.boot_completed=1`.
  2. Chạy `adb -s <emu> install -r -g output\0.6.6\YomiHub-0.6.6-android6-x86_64.apk`.
  3. Kiểm tra `dumpsys package com.yomihub.app` (`versionName=0.6.6`, `versionCode`).
  4. Mở app từ launcher hoặc `am start`, chờ hết 5 s splash, kiểm tra màn **Thư viện** và điều hướng sang **Thêm › Giới thiệu**.
- **Kết quả mong đợi**:
  - Mở app thành công, `0` lỗi `UnsatisfiedLinkError` / `NoSuchMethodError` / `FATAL` trong `logcat`.
  - Thanh điều hướng hiển thị đủ các mục (kể cả `Booru`, `Tủ Sách`), mục **Thêm** và **Giới thiệu** hiển thị đúng logo sách + nút play và `0.6.6`.
- **Ảnh/video/log cần thu thập (kèm kiểm tra `fg=`)**:
  - Ảnh `evidence/android6/a6_01a_library_home.png` (`fg=mResumedActivity=...com.yomihub.app/...`).
  - Ảnh `evidence/android6/a6_01b_about_066.png` (`fg=...`).
  - Log `evidence/android6/a6_01_dumpsys_logcat.txt`.

### `TC_A6_02` — Màn hình chờ 5 s (morph vuông→tròn) trên AVD Android 6
- **Mục tiêu**: Xác minh `YomiSplash` chạy đủ 5 giây trên thiết bị API 23 cấu hình thấp với hiệu ứng morph từ hình vuông sang hình tròn mượt mà, không văng frame hoặc giữ màn hình trắng.
- **Nền tảng**: AVD Android 6.0 (`OOS_Android6_API23`).
- **Các bước mở & thao tác**:
  1. `adb -s <emu> shell am force-stop com.yomihub.app`.
  2. Chạy đồng thời `screenrecord --time-limit 10 /sdcard/a6_02_splash.mp4` và khởi động `com.yomihub.app`.
  3. Chụp/trích khung hình ở mốc ~0,5 s (logo còn góc vuông), ~2,5 s (logo đã bo tròn hoàn toàn + 3 huy hiệu quay quanh + thanh tiến độ) và ~5,5 s (thoát màn chờ vào Thư viện).
- **Kết quả mong đợi**:
  - Thời lượng màn hình chờ đúng ~5 s; animation morph vuông→tròn nhìn thấy rõ ràng, không bị đứng hình khi `animationBehavior: AnimationBehavior.preserve`.
- **Ảnh/video/log cần thu thập (kèm kiểm tra `fg=`)**:
  - Video `evidence/android6/a6_02_splash_5s.mp4`.
  - Ảnh `evidence/android6/a6_02a_splash_square.png` và `evidence/android6/a6_02b_splash_circle.png` (`fg=...`).

### `TC_A6_03` — Duyệt nguồn & bộ lọc ô chọn đa hồ sơ trên AVD Android 6
- **Mục tiêu**: Kiểm tra ổn định màn **Duyệt**, kết nối HTTPS trên Android 6 (nhờ `YomiA6Tls`), và đầy đủ hành vi của **bộ lọc ô chọn (`FilterV2Sheet`)** trên nhiều loại nguồn: Mangayomi/Mihon (vd. `MangaDex` hoặc nguồn khả dụng), Kotatsu (vd. `ComicK (Kotatsu)`), Aniyomi (nếu nạp được nguồn APK qua MES/cục bộ).
- **Nền tảng**: AVD Android 6.0 (`OOS_Android6_API23`).
- **Các bước mở & thao tác**:
  1. Mở tab **Duyệt**, nạp kho mặc định (`YomiHub-Project/Kiritokmn---Extension-Repo`) hoặc nguồn có sẵn, mở **ComicK (Kotatsu)** (và 1 nguồn Mangayomi/Mihon khả dụng).
  2. Mở sheet **Bộ Lọc**, kiểm tra các nhóm thẻ gập/mở (`Sắp Xếp`, `Tình Trạng`, `Danh Mục`, `Quốc Gia Phát Hành`, `Thể Loại`).
  3. Kiểm tra chọn-một ở `Sắp Xếp` và nhấn lại cùng lựa chọn để kiểm tra đổi chiều `↑` / `↓`.
  4. Trong `Thể Loại` (ô chọn 3 trạng thái), chạm lần 1 ra dấu tích xanh (`✓` — bao gồm), chạm lần 2 ra ô đỏ (`✗` — loại trừ), chạm lần 3 bỏ chọn; sau đó chọn 1–2 mục và bấm **Bộ Lọc** (Áp dụng).
  5. Cuộn danh sách trong sheet khi mở `TextField` tìm kiếm thể loại để chắc chắn không tái diễn lỗi `ScrollPosition.restoreScrollOffset` (`bool` → `double?`).
- **Kết quả mong đợi**:
  - Nguồn tải được danh sách truyện và ảnh bìa trên Android 6 (không lỗi TLS với nguồn không bị ISP chặn).
  - Các nhóm phân loại đúng (ví dụ `Quốc Gia Phát Hành` có `Manga/Manhwa/Manhua`), chọn-một/Sắp xếp ↑↓/ô đỏ loại trừ hoạt động chính xác, áp dụng ra danh sách kết quả mới và không crash UI.
- **Ảnh/video/log cần thu thập (kèm kiểm tra `fg=`)**:
  - Ảnh `evidence/android6/a6_03a_browse_list_covers.png` (`fg=...`).
  - Ảnh `evidence/android6/a6_03b_filter_sort_include_exclude.png` (`fg=...`).
  - Ảnh `evidence/android6/a6_03c_filter_applied_results.png` (`fg=...`).

### `TC_A6_04` — Trình đọc (Manga / Ebook & PDF / menu Tìm ảnh cục bộ) trên AVD Android 6
- **Mục tiêu**: Xác minh trình đọc truyện tranh (cả giải mã ảnh trên Android 6 API 23 không có `AImageDecoder` NDK) và trình đọc **Ebook & PDF** (`ReaderHubScreen`) mở mượt, lật trang ổn định, menu nhấn giữ hiển thị đủ nút (gồm `Tìm ảnh`).
- **Nền tảng**: AVD Android 6.0 (`OOS_Android6_API23`).
- **Các bước mở & thao tác**:
  1. **Trình đọc Manga**: Đẩy 1 chương truyện thử cục bộ (`JPEG/PNG` sạch bản quyền) vào nguồn cục bộ Truyện tranh (hoặc mở từ nguồn đã tải), mở chương đọc.
  2. Cuộn / lật trang qua ít nhất 3 trang ảnh, chạm giữa màn hình kiểm thanh công cụ đọc.
  3. Nhấn giữ 1200 ms lên trang ảnh $\rightarrow$ mở menu đáy $\rightarrow$ chạm **"Tìm ảnh"** để kiểm sheet **Google Lens / SauceNAO** hiển thị đầy đủ nhãn (TUYỆT ĐỐI DỪNG, không bấm tìm thật).
  4. **Trình đọc Ebook & PDF**: Vào **Thêm › Ebook & PDF**, mở 1 tệp `.pdf` hoặc `.epub` thử cục bộ đẩy vào `/sdcard/Download/`, lật trang và kiểm tra mục lịch sử đọc gần đây.
- **Kết quả mong đợi**:
  - Ảnh truyện giải mã và hiển thị đầy đủ trên API 23 (không bị `"Không tải được ảnh này"` hay `"Codec failed to produce an image"`).
  - Sheet `"Tìm kiếm bằng hình ảnh"` hiện đúng; màn hình hẹp không mất chữ nút.
  - Ebook & PDF mở nội dung bình thường, thoát ra không crash.
- **Ảnh/video/log cần thu thập (kèm kiểm tra `fg=`)**:
  - Ảnh `evidence/android6/a6_04a_manga_reader.png` (`fg=...`).
  - Ảnh `evidence/android6/a6_04b_find_image_sheet.png` (`fg=...`).
  - Ảnh `evidence/android6/a6_04c_ebook_pdf_reader.png` (`fg=...`).

### `TC_A6_05` — Trình phát video & nhớ vị trí phát trên AVD Android 6
- **Mục tiêu**: Xác minh trình phát trên Android 6 (bắt buộc ép `SurfaceTexture` / tắt Impeller để không bị màn hình đen trên Android $\le 10$) phát được video có hình, và lưu/khôi phục đúng vị trí phát (`resume_store.dart` / `lastPageRead`).
- **Nền tảng**: AVD Android 6.0 (`OOS_Android6_API23`).
- **Các bước mở & thao tác**:
  1. Đẩy tệp video thử `.mp4` (>= 60 s) vào `/sdcard/Movies/` và mở từ nguồn cục bộ Phim & Điện ảnh (hoặc nguồn anime khả dụng).
  2. Xác nhận video hiện khung hình (không màn hình đen, chỉ có tiếng).
  3. Tua đến khoảng 40–50% thời lượng (ví dụ `00:35`), để phát 5–10 s cho lưu vị trí.
  4. Thoát trình phát, mở lại đúng tập phim đó và quan sát vị trí bắt đầu phát.
- **Kết quả mong đợi**:
  - Video hiển thị hình ảnh bình thường trên API 23; sau khi mở lại tự khôi phục đúng vị trí đã xem trước đó.
  - Nhật ký không ghi lỗi `resume-store-put` hay `SurfaceTexture` crash.
- **Ảnh/video/log cần thu thập (kèm kiểm tra `fg=`)**:
  - Ảnh `evidence/android6/a6_05a_player_seeked.png` (`fg=...`).
  - Ảnh `evidence/android6/a6_05b_player_resumed.png` (`fg=...`).
  - Video `evidence/android6/a6_05_player_resume.mp4`.

### `TC_A6_06` — Tủ Sách Cá Nhân (`/bookshelf`) trên AVD Android 6
- **Mục tiêu**: Kiểm tra **Tủ Sách Cá Nhân** (nút trên thanh điều hướng cạnh `Booru App`, bật/tắt trong `Bật/Tắt tính năng & Nguồn mở rộng`, các tab chức năng và thêm/cập nhật tập truyện thử nghiệm).
- **Nền tảng**: AVD Android 6.0 (`OOS_Android6_API23`).
- **Các bước mở & thao tác**:
  1. Kiểm tra trên thanh điều hướng: nút **Tủ Sách** nằm cạnh **Booru** (nếu ẩn, vào **Thêm › Cài đặt › Bật/Tắt tính năng & Nguồn mở rộng** để bật `Tủ Sách Cá Nhân`).
  2. Mở **Tủ Sách Cá Nhân**, chạm lần lượt qua các tab `SegmentedButton`: **Tìm nhanh**, **Tủ truyện**, **Tập mới nhất hiện có**, **Bản Limited**, **Cần mua**, **Thống kê**.
  3. Thực hiện thêm 1 đầu bộ sách thử (ví dụ `"Test Series 066"`), thêm 1–2 tập vào tủ truyện, thử tìm kiếm trong `Tìm nhanh` và kiểm tra cập nhật số liệu ở tab **Thống kê**.
  4. Mở thử màn hình **Quét mã vạch** trong Tủ Sách kiểm tra giao diện mở không crash (chấp nhận camera giả lập AVD, không cần quét thật nếu AVD không cấp ảnh).
  5. Tắt rồi bật lại công tắc `Tủ Sách Cá Nhân` trong `Bật/Tắt tính năng & Nguồn mở rộng` để xác nhận nút trên thanh điều hướng ẩn/hiện tức thì.
- **Kết quả mong đợi**:
  - Toàn bộ 6 tab của Tủ Sách Cá Nhân mở mượt, không lỗi render/overflow trên màn hình `1080x1920`.
  - Dữ liệu bộ sách thử lưu xuống Hive (`yomihub_bookshelf`) và hiển thị đúng sau khi chuyển tab hoặc mở lại app; công tắc bật/tắt hoạt động tức thì.
- **Ảnh/video/log cần thu thập (kèm kiểm tra `fg=`)**:
  - Ảnh `evidence/android6/a6_06a_bookshelf_home_tabs.png` (`fg=...`).
  - Ảnh `evidence/android6/a6_06b_bookshelf_series_added.png` (`fg=...`).
  - Ảnh `evidence/android6/a6_06c_bookshelf_toggle.png` (`fg=...`).

### `TC_A6_07` — Sao lưu nhanh trên AVD Android 6
- **Mục tiêu**: Xác minh nút **Sao lưu** (`YomiQuickBackupButton`) trên thanh tiêu đề **Thư viện** tạo được tệp `.backup` hợp lệ (bao gồm `yomihub_bookshelf`, lịch sử duyệt, VPN/DNS nếu có chọn trong cài đặt sao lưu) và không lỗi `Cannot use "ref"` nếu điều hướng sang tab khác khi đang sao lưu.
- **Nền tảng**: AVD Android 6.0 (`OOS_Android6_API23`).
- **Các bước mở & thao tác**:
  1. Kiểm tra `/sdcard/YomiHub/backup/autobackup` trước khi chạy (`ls -la`).
  2. Vào **Thư viện**, chạm biểu tượng **Sao lưu** trên AppBar.
  3. Chờ Toast hoàn tất, chụp ảnh; sau đó thử bấm **Sao lưu** lần 2 rồi chuyển nhanh sang tab **Cập nhật** để kiểm tra ổn định bản vá `V3/V4` (nếu bản dựng 0.6.6 đã gộp `patches_066`).
  4. Kiểm tra lại `/sdcard/YomiHub/backup/autobackup` xem tệp `.backup` mới tạo và dung lượng.
- **Kết quả mong đợi**:
  - Toast báo `"Đã sao lưu vào .../autobackup"`, tệp `.backup` tạo mới kích thước > 0 byte.
  - Không phát sinh ngoại lệ `ref after widget was disposed` trong `logcat` hay `Nhật ký ứng dụng`.
- **Ảnh/video/log cần thu thập (kèm kiểm tra `fg=`)**:
  - Ảnh `evidence/android6/a6_07_quick_backup.png` (`fg=...`).
  - Log `evidence/android6/a6_07_backup_ls_logcat.txt`.

### `TC_A6_08` — VPN & DNS trên AVD Android 6
- **Mục tiêu**: Kiểm tra màn hình **VPN & DNS** trên Android 6 (cấu hình DoH, Proxy riêng, chọn phạm vi tiện ích/WebView/trình duyệt, bật/tắt VPN nội bộ/Tor thử nghiệm) và kiểm tra không giữ trạng thái proxy hỏng khi tắt.
- **Nền tảng**: AVD Android 6.0 (`OOS_Android6_API23`).
- **Các bước mở & thao tác**:
  1. Vào **Thêm › VPN & DNS**.
  2. Mở mục **DNS**, bật `DNS-over-HTTPS (DoH)`, đổi qua lại 2 nhà cung cấp (vd. Cloudflare $\rightarrow$ Google) rồi kiểm tra tùy chọn `Tuỳ chỉnh`.
  3. Mở mục **VPN cho tiện ích, WebView & trình duyệt** (`scope`), bật/tắt lựa chọn trình duyệt/tiện ích.
  4. Mở mục **Dịch vụ VPN**, kiểm tra giao diện **Proxy riêng** (nhập thử mẫu định dạng hợp lệ rồi bấm Hủy hoặc lưu + tắt ngay để không làm kẹt mạng các ca sau) và thử bật/tắt **Tor** (nếu mạng AVD cho phép) hoặc xác minh thông báo trạng thái rõ ràng, sau đó tắt về trạng thái mặc định.
- **Kết quả mong đợi**:
  - Toàn bộ 5 màn con trong `VPN & DNS` mở bình thường, không lỗi giao diện hay `Null check`.
  - Khi tắt VPN/Proxy, các tiện ích quay về kết nối trực tiếp bình thường (không dính proxy cũ).
- **Ảnh/video/log cần thu thập (kèm kiểm tra `fg=`)**:
  - Ảnh `evidence/android6/a6_08a_vpn_hub.png` (`fg=...`).
  - Ảnh `evidence/android6/a6_08b_dns_doh.png` (`fg=...`).

### `TC_A6_09` — Cloudflare WebView trên AVD Android 6
- **Mục tiêu**: Xác minh màn hình **Xác minh Cloudflare · &lt;host&gt;** (`cf_challenge.dart`) và trình duyệt WebView khi gặp trang Cloudflare trên Android 6 mở đúng giao diện thử thách WebView, ghi nhận log đầy đủ và không treo/văng app (KHÔNG tự vượt CAPTCHA).
- **Nền tảng**: AVD Android 6.0 (`OOS_Android6_API23`).
- **Các bước mở & thao tác**:
  1. Mở một nguồn có Cloudflare (ví dụ trong Duyệt hoặc Booru khi báo chặn Cloudflare bấm **"Vượt Cloudflare bằng WebView"** / hoặc truy cập trang thử thách qua trình duyệt nhúng).
  2. Quan sát màn hình `Xác minh Cloudflare · <host>` nạp trong 10–15 s.
  3. Chụp ảnh màn hình WebView đang hiển thị thử thách Cloudflare, sau đó đóng WebView (`Back` / nút đóng) — tuyệt đối không tự bấm giải CAPTCHA.
  4. Kiểm tra nhật ký ứng dụng xem có ghi nhận thông điệp `[Cloudflare]` đúng chuẩn (và không lộ cookie/bí mật nhạy cảm).
- **Kết quả mong đợi**:
  - WebView thử thách Cloudflare hiển thị đúng trên Android 6, không màn hình trắng, không crash `WebViewFactory`.
  - Log ghi rõ trạng thái chưa vượt/đóng phiên một cách an toàn.
- **Ảnh/video/log cần thu thập (kèm kiểm tra `fg=`)**:
  - Ảnh `evidence/android6/a6_09_cloudflare_webview.png` (`fg=...`).
  - Log `evidence/android6/a6_09_cf_log.txt`.

### `TC_A6_10` — Nhật ký ứng dụng & kiểm tra tiền tố `YomiHub-log` trên AVD Android 6
- **Mục tiêu**: Xác minh màn hình **Nhật ký ứng dụng** hoạt động ổn định, không rò rỉ bí mật (URL query, JSON, Header Authorization/Cookie), và **tệp nhật ký thực tế / tệp chia sẻ có tiền tố `YomiHub-log`**.
- **Nền tảng**: AVD Android 6.0 (`OOS_Android6_API23`).
- **Các bước mở & thao tác**:
  1. Vào **Thêm › Giới thiệu › Nhật ký ứng dụng**.
  2. Bật chip **Chỉ lỗi**, gõ từ khóa vào **Tìm trong nhật ký**, thử nút **Sao chép** và **Làm mới**.
  3. Chạm **Chia sẻ nhật ký ứng dụng** (kiểm tra tên tệp được đính kèm trong Intent/sheet chia sẻ rồi đóng sheet).
  4. Chạy `adb -s <emu> shell ls -la /sdcard/YomiHub/` (và thư mục `files/` của app nếu fallback) để kiểm tra tên tệp nhật ký vật lý trên máy; kéo tệp nhật ký về đọc phần header và kiểm tra các từ khóa bí mật (`token=[DA-AN], `Authorization`, `Cookie`, `api_key=[DA-AN]
- **Kết quả mong đợi**:
  - Tệp nhật ký mang tiền tố **`YomiHub-log`** (ghi nhận rõ ĐẠT nếu đã đổi sang `YomiHub-log*`, hoặc báo LỖI TỒN ĐỌNG nếu vẫn là `logs.txt`).
  - Nội dung có dòng mở phiên `===== Logger initialized (phiên mới) • ... YomiHub 0.6.6 ... =====` và không chứa giá trị bí mật chưa che.
- **Ảnh/video/log cần thu thập (kèm kiểm tra `fg=`)**:
  - Ảnh `evidence/android6/a6_10a_app_log_screen.png` (`fg=...`).
  - Ảnh `evidence/android6/a6_10b_share_log_sheet.png` (`fg=...`).
  - Tệp `evidence/android6/a6_10_log_ls_and_head.txt`.

---

## V. KỊCH BẢN KIỂM THỬ CHI TIẾT — ENV-WIN (WINDOWS 10/11 X64)

> **Lưu ý đặc thù Windows**:
> - Kiểm tra đủ 3 gói cài đặt: **Portable (`.zip` / `-full.zip`)**, **`Setup.exe`**, và **`.appxbundle`**.
> - Luôn xin quyền / thao tác theo **đường dẫn `.exe` chính xác** (tránh nhầm giữa bản Portable và bản cài ở `%LOCALAPPDATA%\YomiHub\YomiHub.exe` hoặc gói AppX).
> - Áp dụng quy trình **cô lập dữ liệu thật** tại mục I.4 (`Documents\YomiHub` và `Documents\Mangayomi`) trước mọi thao tác ghi/sao lưu/Tủ Sách/VPN, và khôi phục nguyên trạng ngay khi hoàn tất!
> - Chụp ảnh màn hình bằng Win32 `PrintWindow(..., PW_RENDERFULLCONTENT)` kèm xác nhận `fg=proc=YomiHub.exe pid=... hwnd=... title='YomiHub'`.

### `TC_WIN_01` — Kiểm thử đủ 3 định dạng phân phối Windows (Portable / Setup.exe / appxbundle)
- **Mục tiêu**: Xác minh cả 3 hình thức phát hành trên Windows 10/11 x64 đều cài đặt/giải nén, khởi chạy sạch sẽ, đúng `FileVersion = 0.6.6`, không thiếu DLL runtime và không bị cửa sổ trắng hoặc Stack Overflow ở trang Cập nhật.
- **Nền tảng**: Windows 10/11 x64 (`ENV-WIN`).
- **Các bước mở & thao tác**:
  1. **Cô lập dữ liệu thật** (tắt mọi `YomiHub.exe`, sao lưu/đổi tên `Documents\YomiHub` và `Documents\Mangayomi`, ghi lại kích thước `mangayomiDb.isar`).
  2. **Portable**: Giải nén `output\0.6.6\YomiHub-0.6.6-windows-x64.zip` vào `audit\audit-0.6.6\scratch\win_portable\`, kiểm tra `(Get-Item ...\YomiHub.exe).VersionInfo.FileVersion`, chạy `YomiHub.exe`, xác nhận cửa sổ chính mở bình thường, chụp ảnh tab **Cập nhật** + **Thêm › Giới thiệu**, rồi tắt app.
  3. **Setup.exe**: Chạy `output\0.6.6\YomiHub-0.6.6-windows-x64-Setup.exe` (lưu ý Setup không có chế độ im lặng; thao tác wizard bấm **"Cài Đặt Ngay"**), xác nhận cài vào `%LOCALAPPDATA%\YomiHub\YomiHub.exe`, kiểm tra `FileVersion`, mở app kiểm tra màn chính + tab **Cập nhật**, chụp ảnh, rồi tắt app.
  4. **Appxbundle**: Kiểm tra chứng chỉ `YomiHub-RootCA.cer` đã tin cậy chưa (nếu chưa, cài theo `Install-YomiHub.ps1` sau khi xác nhận), cài `Add-AppxPackage -Path output\0.6.6\YomiHub-0.6.6-windows-x64.appxbundle`, kiểm tra `Get-AppxPackage *YomiHub*` (`Version = 0.6.6.0`), khởi chạy app từ AppX package, kiểm tra màn chính + **Giới thiệu**, chụp ảnh, rồi tắt app (và gỡ AppX test nếu cần giữ môi trường gọn).
- **Kết quả mong đợi**:
  - Cả 3 gói đều hiển thị đúng phiên bản `0.6.6`, mở được cửa sổ chính (không trắng màn hình, không lỗi thiếu `vcruntime`/`webview2`), tab **Cập nhật** mở mượt không Stack Overflow.
- **Ảnh/video/log cần thu thập (kèm kiểm tra `fg=`)**:
  - Ảnh `evidence/windows/win01a_portable_updates.png` (`fg=proc=YomiHub.exe ... title='YomiHub'`).
  - Ảnh `evidence/windows/win01b_setup_installed_about.png` (`fg=proc=YomiHub.exe ...`).
  - Ảnh `evidence/windows/win01c_appxbundle_launched.png` (`fg=proc=YomiHub.exe ...`).
  - Log `evidence/windows/win01_versions_packages.txt` (`FileVersion` cả 3 gói + `Get-AppxPackage`).

### `TC_WIN_02` — Màn hình chờ 5 s (morph vuông→tròn) trên Windows
- **Mục tiêu**: Xác minh màn hình chờ `YomiSplash` trên Windows hiển thị trọn vẹn 5 giây, logo morph mượt từ vuông sang tròn trên nền aurora cùng thanh tiến độ và chuyển êm vào giao diện Liquid Glass chính.
- **Nền tảng**: Windows 10/11 x64 (`audit\audit-0.6.6\scratch\win_portable\YomiHub.exe`).
- **Các bước mở & thao tác**:
  1. Đảm bảo không có tiến trình `YomiHub.exe` nào đang chạy.
  2. Khởi chạy bộ ghi hình cửa sổ/màn hình Windows (hoặc chuỗi chụp liên tiếp mỗi 0,5 s nhắm đúng `hwnd` cửa sổ `YomiHub.exe`) ngay lúc mở `YomiHub.exe`.
  3. Thu giữ khung hình ở đầu pha morph (~0,5 s), giữa/cuối pha morph tròn (~2,5–3 s) và ngay sau mốc 5 s khi vào màn hình chính.
- **Kết quả mong đợi**:
  - Logo chuyển rõ từ bo góc vuông sang hình tròn, tổng thời gian chờ ~5 s, chuyển sang màn hình chính không nhấp nháy hay dựng lại từ đầu gây khựng khung hình.
- **Ảnh/video/log cần thu thập (kèm kiểm tra `fg=`)**:
  - Video (hoặc chuỗi khung hình) `evidence/windows/win02_splash_5s.mp4`.
  - Ảnh `evidence/windows/win02a_splash_square.png` và `evidence/windows/win02b_splash_round.png` (`fg=proc=YomiHub.exe ...`).

### `TC_WIN_03` — Duyệt & bộ lọc ô chọn trên Windows (bao gồm nguồn APK qua MES nếu dùng `-full.zip`)
- **Mục tiêu**: Xác minh màn **Duyệt** trên Windows tải được danh sách từ kho tiện ích và **bộ lọc ô chọn (`FilterV2Sheet`)** hoạt động đầy đủ (Mangayomi/Kotatsu và Aniyomi APK qua M-Extension-Server trên bản `-full.zip` / Setup).
- **Nền tảng**: Windows 10/11 x64 (bản Setup hoặc `-full.zip` Portable có sẵn MES/Java).
- **Các bước mở & thao tác**:
  1. Vào **Duyệt**, kiểm tra nạp kho tiện ích mặc định `YomiHub-Project/Kiritokmn---Extension-Repo`.
  2. Mở một nguồn Kotatsu/Mangayomi (vd. `ComicK (Kotatsu)`) và một nguồn Phim/Truyện qua MES (nếu chạy trên bản `-full.zip` / đã cài).
  3. Mở **Bộ Lọc**, kiểm tra thu gọn/mở rộng các nhóm (`Sắp Xếp`, `Quốc Gia Phát Hành`, `Thể Loại`), thử chọn-một ở `Sắp Xếp` (nhấn lại đổi `↑`/`↓`), thử ô chọn 3 trạng thái ở `Thể Loại` (`✓` xanh và ô đỏ `✗` loại trừ), gõ ô tìm kiếm thể loại và nhấn áp dụng.
- **Kết quả mong đợi**:
  - Danh sách và ảnh bìa hiển thị ổn định trên desktop; bộ lọc ô chọn phân nhóm đúng, áp dụng ra kết quả phù hợp, không lỗi Dart exception.
- **Ảnh/video/log cần thu thập (kèm kiểm tra `fg=`)**:
  - Ảnh `evidence/windows/win03a_browse_filters_checked.png` (`fg=proc=YomiHub.exe ...`).
  - Ảnh `evidence/windows/win03b_browse_filter_results.png` (`fg=proc=YomiHub.exe ...`).

### `TC_WIN_04` — Trình đọc trên Windows (Manga + Ebook & PDF)
- **Mục tiêu**: Xác minh trình đọc truyện tranh và trình đọc **Ebook & PDF** trên Windows hiển thị sắc nét trên màn hình desktop, hỗ trợ thao tác chuột/bàn phím (`ArrowLeft`/`ArrowRight`, cuộn trang), menu chuột phải/nhấn giữ hiển thị đủ tùy chọn (gồm `Tìm ảnh` không bấm gửi).
- **Nền tảng**: Windows 10/11 x64 (`ENV-WIN`).
- **Các bước mở & thao tác**:
  1. Mở một chương truyện thử cục bộ hoặc từ nguồn đã duyệt trong trình đọc Manga, thử đổi chế độ đọc / phóng to thu nhỏ / chuyển trang bằng phím mũi tên.
  2. Mở menu thao tác trang ảnh, kiểm tra nút `Tìm ảnh` hiện sheet `Google Lens / SauceNAO` (đóng lại, không bấm tìm thật).
  3. Vào **Thêm › Ebook & PDF**, mở 1 tệp `.pdf` hoặc `.epub` thử cục bộ trong `audit/audit-0.6.6/scratch/`, chuyển trang và đóng trình đọc.
- **Kết quả mong đợi**:
  - Trình đọc Manga và Ebook/PDF hiển thị mượt, không trắng cửa sổ, phím mũi tên và cuộn hoạt động đúng.
- **Ảnh/video/log cần thu thập (kèm kiểm tra `fg=`)**:
  - Ảnh `evidence/windows/win04a_manga_reader.png` (`fg=proc=YomiHub.exe ...`).
  - Ảnh `evidence/windows/win04b_ebook_pdf_reader.png` (`fg=proc=YomiHub.exe ...`).

### `TC_WIN_05` — Trình phát video & nhớ vị trí phát trên Windows
- **Mục tiêu**: Xác minh trình phát `media_kit`/mpv (hoặc `web_player`) trên Windows phát được video thử cục bộ/nguồn phim ổn định và **lưu + khôi phục đúng vị trí phát** khi đóng mở lại.
- **Nền tảng**: Windows 10/11 x64 (`ENV-WIN`).
- **Các bước mở & thao tác**:
  1. Mở 1 tệp video thử cục bộ (`.mp4` >= 60 s trong `scratch/`) hoặc tập phim từ nguồn ổn định.
  2. Tua thanh tiến độ đến mốc `00:35`–`00:45`, để phát thêm ~5–8 s, chụp ảnh xác nhận mốc thời gian.
  3. Đóng trình phát, mở lại chính tập/video đó và quan sát vị trí khôi phục.
- **Kết quả mong đợi**:
  - Video phát có hình và thanh điều khiển mượt trên Windows; khi mở lại tự tiếp tục tại vị trí đã dừng trước đó (không quay lại `00:00`).
- **Ảnh/video/log cần thu thập (kèm kiểm tra `fg=`)**:
  - Ảnh `evidence/windows/win05a_player_before_close.png` (`fg=proc=YomiHub.exe ...`).
  - Ảnh `evidence/windows/win05b_player_resumed.png` (`fg=proc=YomiHub.exe ...`).

### `TC_WIN_06` — Tủ Sách Cá Nhân trên Windows
- **Mục tiêu**: Xác minh **Tủ Sách Cá Nhân** trên Windows (giao diện desktop rộng, nút cạnh `Booru`, bật/tắt trong `Bật/Tắt tính năng & Nguồn mở rộng`, 6 tab, thêm/nhập bộ sách thử trên hồ sơ cô lập).
- **Nền tảng**: Windows 10/11 x64 (`ENV-WIN`, chạy trên hồ sơ dữ liệu cô lập).
- **Các bước mở & thao tác**:
  1. Từ thanh điều hướng bên trái, xác nhận vị trí nút **Tủ Sách** nằm cạnh **Booru**.
  2. Mở Tủ Sách, duyệt lần lượt qua 6 tab (`Tìm nhanh`, `Tủ truyện`, `Tập mới nhất hiện có`, `Bản Limited`, `Cần mua`, `Thống kê`).
  3. Thêm 1 bộ truyện thử vào Tủ Sách, thêm 2 tập (1 bản thường, 1 bản Limited), kiểm tra hiển thị trong `Tủ truyện`, `Bản Limited` và `Thống kê`.
  4. Thử tắt rồi bật lại `Tủ Sách Cá Nhân` trong `Bật/Tắt tính năng & Nguồn mở rộng`.
- **Kết quả mong đợi**:
  - Bố cục desktop Liquid Glass không bị chồng lấn chữ; thêm/lọc/thống kê chính xác; tắt/bật phản hồi ngay.
- **Ảnh/video/log cần thu thập (kèm kiểm tra `fg=`)**:
  - Ảnh `evidence/windows/win06a_bookshelf_tabs.png` (`fg=proc=YomiHub.exe ...`).
  - Ảnh `evidence/windows/win06b_bookshelf_stats_added.png` (`fg=proc=YomiHub.exe ...`).

### `TC_WIN_07` — Sao lưu nhanh trên Windows (trên hồ sơ cô lập dữ liệu thật)
- **Mục tiêu**: Xác minh nút **Sao lưu** trên thanh công cụ **Thư viện** tạo tệp `.backup` vào thư mục `autobackup` của hồ sơ thử nghiệm trên Windows mà không đụng dữ liệu thật của chủ dự án.
- **Nền tảng**: Windows 10/11 x64 (`ENV-WIN`, hồ sơ cô lập).
- **Các bước mở & thao tác**:
  1. Xác nhận lại `Documents\YomiHub` và `Documents\Mangayomi` hiện tại là **thư mục thử nghiệm sạch** (bản thật đã đổi tên `.bak_066`).
  2. Mở màn **Thư viện**, kiểm tra thư mục đích `autobackup` trước khi bấm.
  3. Bấm nút **Sao lưu** trên AppBar Thư viện, quan sát Toast thông báo.
  4. Kiểm tra tệp `.backup` mới tạo trên đĩa (tên, kích thước > 0 byte), kiểm tra thử khôi phục tệp đó trên chính hồ sơ sạch để xác nhận toàn vẹn cả dữ liệu Tủ Sách Cá Nhân và cấu hình VPN/DNS.
- **Kết quả mong đợi**:
  - Toast báo đường dẫn sao lưu thành công, tệp `.backup` tạo ra hợp lệ và khôi phục lại không lỗi.
- **Ảnh/video/log cần thu thập (kèm kiểm tra `fg=`)**:
  - Ảnh `evidence/windows/win07_quick_backup_win.png` (`fg=proc=YomiHub.exe ...`).
  - Log `evidence/windows/win07_backup_dir_verify.txt` (kèm bằng chứng kích thước `mangayomiDb.isar` gốc trước/sau khi hoàn trả thư mục thật).

### `TC_WIN_08` — VPN & DNS và hành vi WebView2 Proxy trên Windows
- **Mục tiêu**: Xác minh trang **VPN & DNS** trên Windows (cài đặt DoH, Proxy riêng, phạm vi WebView/trình duyệt) và kiểm tra thực tế bản vá WebView2 proxy (`V15_webview_proxy`: khi proxy chưa chạy thì WebView2 không bị gán cổng đóng gây `ERR_PROXY_CONNECTION_FAILED`).
- **Nền tảng**: Windows 10/11 x64 (`ENV-WIN`).
- **Các bước mở & thao tác**:
  1. Vào **Thêm › VPN & DNS**, mở **DNS**, bật `DNS-over-HTTPS (DoH)` và chọn nhà cung cấp (Cloudflare/Google).
  2. Kiểm tra mục **VPN cho tiện ích, WebView & trình duyệt** (`scope`), bật thử lựa chọn WebView/trình duyệt trong khi dịch vụ VPN chưa chạy (hoặc khởi động lại app ở trạng thái đó).
  3. Mở **Thêm › Trình duyệt** (Microsoft Edge WebView2) truy cập 1 trang web công khai bình thường (vd. `https://example.com`).
  4. Ghi nhận kết quả hiển thị WebView2 và kiểm tra nhật ký xem có cảnh báo khởi động proxy an toàn (không còn `ERR_PROXY_CONNECTION_FAILED` khi cổng chưa mở), sau đó tắt lại phạm vi proxy thử nghiệm.
- **Kết quả mong đợi**:
  - Mục VPN & DNS trên Windows hoạt động đầy đủ; WebView2 khởi tạo không báo `"Tạo WebView thất bại"` và không kẹt `ERR_PROXY_CONNECTION_FAILED` khi dịch vụ VPN chưa chạy.
- **Ảnh/video/log cần thu thập (kèm kiểm tra `fg=`)**:
  - Ảnh `evidence/windows/win08a_vpn_dns_win.png` (`fg=proc=YomiHub.exe ...`).
  - Ảnh `evidence/windows/win08b_webview2_no_proxy_err.png` (`fg=proc=YomiHub.exe ...`).

### `TC_WIN_09` — Cloudflare WebView trên Windows (WebView2)
- **Mục tiêu**: Xác minh khi nguồn/trình duyệt trên Windows gặp trang có Cloudflare (`Xác minh Cloudflare · <host>`), cửa sổ WebView2 mở được trang thử thách an toàn, không crash và ghi nhận log đúng chuẩn (KHÔNG tự vượt CAPTCHA).
- **Nền tảng**: Windows 10/11 x64 (`ENV-WIN`).
- **Các bước mở & thao tác**:
  1. Từ **Duyệt** (một nguồn đang chặn Cloudflare) hoặc **Trình duyệt nhúng**, mở luồng xác minh Cloudflare (`Xác minh Cloudflare · <host>`).
  2. Chờ 10–15 s để WebView2 tải trang thử thách, chụp ảnh màn hình cửa sổ `YomiHub`.
  3. Đóng cửa sổ/màn xác minh Cloudflare (không giải CAPTCHA), kiểm tra app trở về bình thường và ghi dòng log `[Cloudflare]` tương ứng.
- **Kết quả mong đợi**:
  - WebView2 mở trang thử thách Cloudflare mượt mà, không `"Tạo WebView thất bại"`, không treo luồng UI khi đóng lại.
- **Ảnh/video/log cần thu thập (kèm kiểm tra `fg=`)**:
  - Ảnh `evidence/windows/win09_cloudflare_webview2.png` (`fg=proc=YomiHub.exe ...`).
  - Log `evidence/windows/win09_cf_log.txt`.

### `TC_WIN_10` — Nhật ký ứng dụng & kiểm tra tiền tố `YomiHub-log` trên Windows
- **Mục tiêu**: Xác minh màn hình **Nhật ký ứng dụng** trên Windows đọc/lọc/sao chép bình thường, không lộ bí mật JSON/header, và **tệp nhật ký được tạo/chia sẻ có tiền tố `YomiHub-log`**.
- **Nền tảng**: Windows 10/11 x64 (`ENV-WIN`).
- **Các bước mở & thao tác**:
  1. Vào **Thêm › Giới thiệu › Nhật ký ứng dụng**, kiểm tra danh sách log, thử lọc `Chỉ lỗi`, tìm kiếm từ khóa và bấm nút **Sao chép**.
  2. Kiểm tra thư mục dữ liệu thử nghiệm (`Documents\YomiHub\` và `%APPDATA%` nếu fallback) bằng `Get-ChildItem`: xác nhận tên tệp nhật ký có bắt đầu bằng tiền tố **`YomiHub-log`** hay không.
  3. Thử bấm **Chia sẻ nhật ký ứng dụng** trong mục Giới thiệu, kiểm tra tên tệp được xuất/sao chép.
  4. Cuối phiên kiểm thử Windows: tắt `YomiHub.exe`, dọn thư mục thử, **khôi phục nguyên trạng `Documents\YomiHub.bak_066` $\rightarrow$ `Documents\YomiHub` và `Documents\Mangayomi.bak_066` $\rightarrow$ `Documents\Mangayomi`**, đối chiếu kích thước `mangayomiDb.isar` khớp 100% ban đầu.
- **Kết quả mong đợi**:
  - Màn hình `Nhật ký ứng dụng` hoạt động tốt; tệp log sử dụng đúng tiền tố **`YomiHub-log`** (nếu còn dùng `logs.txt` thì báo rõ **KHÔNG ĐẠT**).
  - Không có bí mật chưa che; dữ liệu thật của chủ dự án trên Windows được khôi phục nguyên vẹn 100%.
- **Ảnh/video/log cần thu thập (kèm kiểm tra `fg=`)**:
  - Ảnh `evidence/windows/win10_app_log_win.png` (`fg=proc=YomiHub.exe ...`).
  - Log `evidence/windows/win10_log_prefix_and_restore_check.txt` (danh sách tệp nhật ký kiểm tra tiền tố `YomiHub-log` + xác nhận kích thước `mangayomiDb.isar` trước và sau khôi phục).

---

## VI. TIÊU CHÍ NGHIỆM THU ĐỢT KIỂM THỬ THIẾT BỊ (KHI CÓ `GO_DEVICE_066.txt`)

Một ca kiểm thử chỉ được đánh dấu **ĐẠT** khi hội đủ 5 điều kiện sau:
1. **Đúng bản dựng `0.6.6`**: `versionName` / `FileVersion` và thời gian sửa đổi tệp cài đặt khớp bản dựng `0.6.6` mới nhất; thời gian tạo bằng chứng nằm sau mốc dựng.
2. **Đủ `fg=` & bằng chứng thật**: Mỗi ảnh đi kèm `fg=` xác nhận cửa sổ/Activity trước mặt đúng là `com.yomihub.app` / `YomiHub.exe`; mỗi ca 1 ảnh riêng biệt (MD5 khác nhau), người kiểm đã mở xem ảnh.
3. **Đạt các tiêu chí cứng theo môi trường**:
   - **AVD Android TV**: 0 mục `Comic/Truyện tranh`, `Novel/Tiểu thuyết`, `Google Play Books`, `Booru`, `Tủ Sách Cá Nhân`.
   - **AVD Android 6**: Mở app, màn chờ 5 s morph, Duyệt + bộ lọc ô chọn, Trình đọc, Trình phát + nhớ vị trí, Tủ Sách, Sao lưu nhanh, VPN & DNS, Cloudflare WebView, Nhật ký (`YomiHub-log`) không crash/ANR/TLS bất thường.
   - **Windows**: Cả 3 gói `Portable`, `Setup.exe`, `appxbundle` chạy ổn định, không Stack Overflow, không lỗi giả WebView2 proxy, dữ liệu thật người dùng nguyên vẹn 100%.
4. **Kiểm tra tiền tố `YomiHub-log`**: Xác nhận bằng chứng `ls -la` / `Get-ChildItem` tên tệp log vật lý và tên tệp khi chia sẻ.
5. **Trung thực tuyệt đối**: Mọi ca lỗi, lỗi mạng ISP, hoặc mục chưa đổi tên (vd. nếu `YomiHub-log` chưa được áp dụng ở bản dựng) phải ghi rõ **KHÔNG ĐẠT** hoặc **BỊ CHẶN** kèm log/ảnh thực tế, không tự suy đoán.
