# KẾ HOẠCH KIỂM THỬ ỔN ĐỊNH VÀ HỒI QUY YOMIHUB 0.6.7

- **Mã tài liệu**: `DEVICE_TEST_PLAN_067.md`
- **Phiên bản mục tiêu**: `YomiHub 0.6.7` (và `YumiHub Android TV 0.6.7`)
- **Tác nhân lập kế hoạch**: `@test_planner` (Phần D4 — Đợt 1)
- **Điều phối**: Claude (thay mặt chủ dự án Kiệt)
- **Ngày lập**: `26/11/2026`
- **Trạng thái kích hoạt**: **CHỜ TÍN HIỆU (`CHƯA CHẠY`)** — chỉ được phép chạy `adb`, khởi động AVD/Emulator hoặc mở app kiểm thử khi đã có tệp `audit/audit-0.6.7/antigravity/GO_DEVICE_067.txt`.

---

## I. QUY TẮC CỨNG & RÀO CHẮN AN TOÀN

1. **Cổng thực thi (`GO_DEVICE_067.txt`)**:
   - Tuyệt đối **KHÔNG** chạy `adb`, khởi động AVD/Tizen Emulator, hoặc thao tác trên thiết bị thật/môi trường cài đặt khi chưa có tệp `audit/audit-0.6.7/antigravity/GO_DEVICE_067.txt`.
   - Không chạy `flutter` / `dart` / `gradle` trong `D:\yh` (khu vực dựng của Claude), không `git commit`/`push`, không chạy `ls -R` / `Get-ChildItem -Recurse` trên `D:\A.I Project`, `D:\yh`, `src/`, không mở `secrets/`, `*.jks`, `input\*.xlsx`.
2. **Bảo vệ thiết bị thật của chủ dự án (`Samsung Galaxy Note 9` — `281038ac31217ece`)**:
   - Tuân thủ `STOP_DEVICE.txt` và `A.I Brain - Second Brain/05_testing_kiem_tra.md` (mục 8): tác nhân Antigravity **CHỈ** kiểm thử trên **AVD**, **Windows cô lập** và **Tizen (trình duyệt PC / Tizen TV Emulator)**; không chạm vào Note 9.
3. **Tiêu chí ĐẠT chung cho mọi ca kiểm thử (bắt buộc ở tất cả 4 nhóm)**:
   - **Đúng phiên bản `0.6.7`**: `versionName` / `ProductVersion` / `version.json` / `AppxBundleManifest.xml` / tiêu đề ứng dụng phải là `0.6.7` (dựng sau mốc biên dịch chính thức của đợt `0.6.7`); thời gian tạo ảnh/video/log phải **sau** thời điểm tạo gói cài đặt.
   - **Bằng chứng thật + `fg=`**:
     - Không chấp nhận ảnh chữ tự dựng (`[PASSED] ...`), không dùng ảnh đen/trắng hoặc ảnh cắt ghép.
     - Trên **AVD Android**: trước khi chạm và ngay lúc chụp ảnh phải chạy `adb -s <emu> shell dumpsys activity activities` (lọc `mResumedActivity` / `topResumedActivity`) ghi rõ `fg=com.yomihub.app/...`; xóa XML tạm trước mỗi lần `uiautomator dump`; nếu gặp hộp thoại `"System UI isn't responding"` phải bấm `"Wait"` trước khi chụp.
     - Trên **Windows**: chụp đúng cửa sổ chính bằng Win32 `EnumWindows` + `IsWindowVisible` + `GetWindowThreadProcessId` + `PrintWindow(..., PW_RENDERFULLCONTENT)` (tuyệt đối không dùng `MainWindowHandle` dễ dính cửa sổ phụ), ghi rõ `fg=proc=YomiHub.exe pid=<pid> hwnd=<hwnd> title='YomiHub'`.
     - Trên **Tizen (trình duyệt PC / Emulator)**: chụp toàn khung 1920×1080 (hoặc khung viewport chuẩn TV), ghi rõ `fg=chrome-headless/edge` kèm URL `http://127.0.0.1:<port>/...` hoặc `fg=tizen-emulator:<id>` (nếu chạy trên Tizen Emulator).
   - **MD5 khác nhau 100%**: mọi tệp ảnh `.png` nộp làm bằng chứng phải có mã băm `MD5` duy nhất (không 2 ca dùng chung 1 ảnh); người kiểm phải trực tiếp mở từng ảnh xem nội dung trước khi kết luận `ĐẠT`.
   - **Trung thực tuyệt đối**: nếu thiếu điều kiện (vd. chưa cài Tizen Studio TV Emulator, hoặc nguồn mạng ISP chặn) phải ghi rõ `BỊ CHẶN` / `KHÔNG ĐẠT` kèm log/ảnh thực tế.
4. **Quy tắc quản lý AVD (chỉ áp dụng sau khi có `GO_DEVICE_067.txt`)**:
   - Dùng thống nhất `adb.exe` theo `scripts/lib/common.ps1` (tránh xung đột 2 server adb).
   - Đặt `$env:ANDROID_SDK_ROOT = $env:ANDROID_HOME = "$env:LOCALAPPDATA\Android\Sdk"` (nơi chứa system image AVD).
   - Trước khi khởi động AVD mới: tắt mọi emulator cũ (`adb emu kill` + dừng tiến trình `emulator`/`qemu`), chờ `>= 15 s`, xóa tệp `*.lock` trong thư mục AVD nếu còn, và dừng `GradleDaemon` / `KotlinCompileDaemon` để giải phóng RAM.
   - Bật AVD bằng: `emulator.exe -avd <ten_avd> -no-boot-anim -no-audio -no-snapshot-load -gpu swiftshader_indirect -memory 1536` và chờ `sys.boot_completed=1`.
5. **Quy tắc bảo vệ dữ liệu thật trên Windows**:
   - Trước khi chạy bất kỳ ca nào có ghi dữ liệu/sao lưu/Tủ Sách/VPN/nhập backup trên Windows:
     1. Kiểm tra `Get-Process YomiHub -ErrorAction SilentlyContinue` — nếu chủ dự án đang mở app thì **HỦY NGAY**, không tự ý tắt app người dùng đang dùng.
     2. Ghi kích thước byte ban đầu của `Documents\Mangayomi\databases\mangayomiDb.isar`.
     3. Đổi tên `Documents\YomiHub` → `Documents\YomiHub.bak_067` và `Documents\Mangayomi` → `Documents\Mangayomi.bak_067`.
     4. Thực hiện kiểm thử trên hồ sơ sạch.
     5. Sau khi xong, tắt `YomiHub.exe`, dời thư mục thử nghiệm sang `audit/audit-0.6.7/scratch/win_profile_bak/`, đổi tên 2 thư mục gốc trở lại và đối chiếu lại kích thước `mangayomiDb.isar` khớp 100%.
6. **An toàn mạng, tài khoản & Cloudflare**:
   - Không đăng nhập tài khoản thật, không tạo tài khoản, không ghi mật khẩu/token/Client Secret/API key vào ảnh hoặc log.
   - Không tự bấm giải CAPTCHA/Turnstile/Cloudflare thay người dùng; với ca Cloudflare chỉ xác minh mở đúng màn hình thử thách WebView và đóng an toàn.
   - Với chức năng "Tìm ảnh" trong trình đọc, chỉ kiểm mở sheet chọn `Google Lens / SauceNAO`, không bấm gửi ảnh ra ngoài.

---

## II. MA TRẬN 4 NHÓM MÔI TRƯỜNG KIỂM THỬ 0.6.7

| Nhóm | Môi trường | Kiến trúc / Gói mục tiêu | Thư mục bằng chứng (`audit/audit-0.6.7/evidence/...`) | Số ca |
|---|---|---|---|---|
| **Nhóm 1** | **AVD Android TV `YomiHub_TV_API34`** | API 34 (`x86,armeabi-v7a,armeabi`) — `output\0.6.7\YumiHub-Android-TV-0.6.7-armeabi-v7a.apk` | `evidence/android_tv/` | 10 ca (`TC067_TV_01` → `TC067_TV_10`) |
| **Nhóm 2** | **AVD Android 6.0 `OOS_Android6_API23`** | API 23 (`x86_64`) — `output\0.6.7\YomiHub-0.6.7-android6-x86_64.apk` | `evidence/android6/` | 12 ca (`TC067_A6_01` → `TC067_A6_12`) |
| **Nhóm 3** | **Windows 10/11 x64** | 3 gói: `YomiHub-0.6.7-windows-x64.zip`, `YomiHub-0.6.7-windows-x64-Setup.exe`, `YomiHub-0.6.7-windows-x64.appxbundle` (mọi gói đều kèm sẵn `yomihub_bin\mes`) | `evidence/windows/` | 9 ca (`TC067_WIN_01` → `TC067_WIN_09`) |
| **Nhóm 4** | **Bản Tizen Samsung TV 2018+** | `audit/audit-0.6.7/antigravity/tizen/` (Tizen Web App ES5 tương thích Tizen 4.0 / Chromium 56): Trình duyệt PC mô phỏng remote (1920×1080) + Tizen TV Emulator (nếu có) | `evidence/tizen/` | 7 ca (`TC067_TIZEN_01` → `TC067_TIZEN_07`) |

---

## III. NHÓM 1 — AVD ANDROID TV `YomiHub_TV_API34`

> **Lưu ý đặc thù Android TV (`YomiHub_TV_API34`)**:
> - AVD `YomiHub_TV_API34` có `ro.product.cpu.abilist = x86,armeabi-v7a,armeabi` (**32-bit**, không cài được bản `x86_64` vốn sẽ báo `INSTALL_FAILED_NO_MATCHING_ABIS`). Bắt buộc cài **`YumiHub-Android-TV-0.6.7-armeabi-v7a.apk`**.
> - APK TV dùng `LEANBACK_LAUNCHER` (dựng với cờ `--dart-define=IS_TV_BUILD=true`), nên lệnh khởi chạy qua `adb` bắt buộc dùng đúng Activity:
>   `adb -s <emu> shell am start -n com.yomihub.app/com.kodjodevf.mangayomi.MainActivity`
> - Điều hướng ưu tiên phím D-pad (`KEYCODE_DPAD_UP/DOWN/LEFT/RIGHT`, `KEYCODE_DPAD_CENTER`, `KEYCODE_BACK`) kết hợp `uiautomator dump` xác nhận nhãn.

### `TC067_TV_01` — Cài đặt & mở APK Android TV (`armeabi-v7a`) bằng `am start`
- **Mã ca**: `TC067_TV_01`
- **Bước thực hiện cụ thể**:
  1. Dọn emulator cũ, đặt `ANDROID_SDK_ROOT` và khởi động `YomiHub_TV_API34` tới `sys.boot_completed=1`.
  2. Chạy `adb -s <emu> install -r -d output\0.6.7\YumiHub-Android-TV-0.6.7-armeabi-v7a.apk`.
  3. Kiểm tra thông tin gói: `adb -s <emu> shell dumpsys package com.yomihub.app` (lọc `versionName`, `versionCode`, `primaryCpuAbi`).
  4. Khởi chạy ứng dụng bằng `adb -s <emu> shell am start -n com.yomihub.app/com.kodjodevf.mangayomi.MainActivity`.
  5. Chờ 7 giây qua màn hình chờ, kiểm tra `dumpsys activity activities` xác nhận `fg=com.yomihub.app/...`, dùng D-pad di chuyển vào **Thêm › Giới thiệu**.
- **Kết quả mong đợi**:
  - `adb install` trả `Success` (không lỗi `INSTALL_FAILED_NO_MATCHING_ABIS`).
  - `versionName=0.6.7`, `versionCode=10xx` (nhóm `1000 + buildNumber` cho `armeabi-v7a`), `primaryCpuAbi=armeabi-v7a`.
  - Mở được màn chính TV và trang **Giới thiệu** hiển thị tên `YumiHub Android TV` (hoặc nhãn TV tương ứng), phiên bản `0.6.7`, logo glyph hiển thị rõ nét; `logcat` có `0` lỗi `FATAL`, `ANR`, `UnsatisfiedLinkError`.
- **Ảnh/Video cần chụp**:
  - `evidence/android_tv/tv01a_home_sidebar.png`
  - `evidence/android_tv/tv01b_about_067.png`
  - `evidence/android_tv/tv01_dumpsys_logcat.txt`
- **Tiêu chí ĐẠT bắt buộc**:
  - Đúng phiên bản `0.6.7` (kiểm cả `dumpsys package` và trên UI Giới thiệu), ảnh chụp sau mốc dựng bản TV `0.6.7`.
  - Kèm `fg=topResumedActivity=...com.yomihub.app/com.kodjodevf.mangayomi.MainActivity` ở cả 2 ảnh.
  - MD5 của `tv01a_home_sidebar.png` và `tv01b_about_067.png` khác nhau và khác mọi ca khác.

### `TC067_TV_02` — Màn hình chờ 5 giây (morph vuông→tròn) trên Android TV
- **Mã ca**: `TC067_TV_02`
- **Bước thực hiện cụ thể**:
  1. Dừng app hoàn toàn: `adb -s <emu> shell am force-stop com.yomihub.app`.
  2. Chạy song song `adb -s <emu> shell screenrecord --time-limit 10 /sdcard/tv02_splash.mp4` và `adb -s <emu> shell am start -n com.yomihub.app/com.kodjodevf.mangayomi.MainActivity`.
  3. Kéo video về máy (`adb pull /sdcard/tv02_splash.mp4`), trích xuất khung hình đầu pha morph (~0,5 s: góc logo vuông) và pha tròn hoàn toàn (~2,5–3,0 s) và chụp trạng thái sau khi vào màn chính (~5,5 s).
- **Kết quả mong đợi**:
  - `YomiSplash` hiển thị đủ ~5 giây (`5000 ms`), hiệu ứng bo tròn logo từ vuông sang tròn mượt mà trên nền aurora `#0B1024`, thanh tiến độ chạy hết rồi chuyển êm vào giao diện TV không nháy trắng.
- **Ảnh/Video cần chụp**:
  - `evidence/android_tv/tv02_splash_5s.mp4`
  - `evidence/android_tv/tv02a_splash_square.png`
  - `evidence/android_tv/tv02b_splash_round.png`
- **Tiêu chí ĐẠT bắt buộc**:
  - Video thật đủ ~5 s splash, đúng bản `0.6.7`, kèm `fg=com.yomihub.app/...` trong thời gian phát splash.
  - MD5 `tv02a_splash_square.png` ≠ `tv02b_splash_round.png` (nhìn rõ hình học vuông vs tròn khi mở ảnh xem).

### `TC067_TV_03` — Xác minh cứng: Chỉ Phim & Điện ảnh, thanh bên 4 mục, bỏ 5 mục cấm
- **Mã ca**: `TC067_TV_03`
- **Bước thực hiện cụ thể**:
  1. Tại màn hình chính, xóa tệp XML dump cũ, chạy `adb -s <emu> shell uiautomator dump /sdcard/tv03_home.xml` và kéo về phân tích cây thanh bên (`NavigationRail`).
  2. Dùng D-pad di chuyển lần lượt qua tất cả mục trên thanh bên.
  3. Mở tab **Thêm**, cuộn từ đầu đến cuối danh sách bằng `KEYCODE_DPAD_DOWN`, dump `uiautomator` kiểm tra toàn bộ nhãn hiển thị (bao gồm vào **Cài đặt › Bật/Tắt tính năng & Nguồn mở rộng** nếu có).
  4. Tìm kiếm trong các file dump XML chuỗi cấm: `Comic`, `Truyện tranh`, `Novel`, `Tiểu thuyết`, `Play Books`, `Google Play Sách`, `Booru`, `Tủ Sách`, `Bookshelf`.
- **Kết quả mong đợi**:
  - Thanh bên TV có **đúng 4 mục**: **Thư viện**, **Cập nhật**, **Duyệt**, **Thêm**.
  - Tab **Thư viện**, **Cập nhật**, **Duyệt** chỉ có ngữ cảnh **Phim & Điện ảnh** (Anime/Video).
  - Số lần xuất hiện các mục điều hướng/tính năng cấm (`Comic`, `Novel`, `Play Books`, `Booru`, `Tủ Sách`) trên thanh bên và trong tab **Thêm** bằng **`0`**.
- **Ảnh/Video cần chụp**:
  - `evidence/android_tv/tv03a_sidebar_4items.png`
  - `evidence/android_tv/tv03b_more_no_forbidden.png`
  - `evidence/android_tv/tv03_uiautomator_audit.txt` (kết quả grep XML đếm `0` mục cấm)
- **Tiêu chí ĐẠT bắt buộc**:
  - Đúng bản `0.6.7`, `fg=com.yomihub.app/...` cho cả 2 ảnh, MD5 khác nhau.
  - Bằng chứng `uiautomator` chứng minh thanh bên đúng 4 mục và `0` mục cấm hiển thị.

### `TC067_TV_04` — Tiện ích phim trên Android TV (cài/mở nguồn, tìm kiếm, chi tiết, danh sách tập)
- **Mã ca**: `TC067_TV_04`
- **Bước thực hiện cụ thể**:
  1. Từ thanh bên, dùng D-pad chọn **Duyệt** (`DPAD_CENTER`).
  2. Kiểm tra danh sách kho tiện ích mặc định (xác nhận kho `YomiHub-Project/YomiHub-Extension-Repo` hoặc kho hoạt động), mở hoặc cài đặt 1 nguồn Phim & Điện ảnh (ví dụ nguồn JS/Aniyomi khả dụng trên TV).
  3. Mở danh mục phim phổ biến, thực hiện tìm kiếm 1 từ khóa phim/anime qua ô tìm kiếm.
  4. Mở trang chi tiết 1 bộ phim, kiểm tra ảnh bìa, mô tả, danh sách tập và thêm thử vào **Thư viện** (hồ sơ thử AVD).
- **Kết quả mong đợi**:
  - Nguồn Phim & Điện ảnh nạp được danh sách và ảnh bìa; tìm kiếm trả về kết quả; trang chi tiết hiển thị đầy đủ tập phim, thêm vào Thư viện thành công và hiện ở tab **Thư viện**.
  - Nếu nguồn APK cần M-Extension-Server nhúng trên Android TV: máy chủ Dalvik nhúng trong app tự chạy không báo thiếu server.
- **Ảnh/Video cần chụp**:
  - `evidence/android_tv/tv04a_movie_extension_list.png`
  - `evidence/android_tv/tv04b_movie_detail_episodes.png`
- **Tiêu chí ĐẠT bắt buộc**:
  - Bản `0.6.7`, `fg=com.yomihub.app/...`, MD5 2 ảnh khác nhau, thấy rõ danh sách phim và tập phim thật (không báo lỗi màn hình trắng/cài nguồn hỏng).

### `TC067_TV_05` — Bộ lọc ô chọn (`FilterV2Sheet`) bằng D-pad trên Android TV
- **Mã ca**: `TC067_TV_05`
- **Bước thực hiện cụ thể**:
  1. Trong nguồn Phim & Điện ảnh đã mở ở `TC067_TV_04`, dùng D-pad chọn nút **Bộ lọc**.
  2. Dùng `DPAD_UP/DOWN/LEFT/RIGHT` di chuyển qua các nhóm bộ lọc (`Sắp Xếp`, `Thể Loại`, `Quốc Gia Phát Hành` / `Năm`).
  3. Chọn 1 tiêu chí ở `Sắp Xếp` (chọn-một), nhấn lại lần nữa kiểm tra đổi chiều `↑` / `↓`; chọn 1–2 ô ở `Thể Loại` (kiểm tra trạng thái `✓` và `✗` nếu là TriState).
  4. Chọn nút **Bộ Lọc / Áp dụng** và kiểm tra danh sách phim cập nhật.
- **Kết quả mong đợi**:
  - Khung tiêu điểm (focus) D-pad hiển thị rõ ràng trên từng thẻ gập và ô chọn; sheet không tràn mép TV; kết quả lọc thay đổi đúng theo lựa chọn và không phát sinh lỗi `ScrollPosition.restoreScrollOffset`.
- **Ảnh/Video cần chụp**:
  - `evidence/android_tv/tv05a_tv_filter_sheet.png`
  - `evidence/android_tv/tv05b_tv_filter_applied.png`
- **Tiêu chí ĐẠT bắt buộc**:
  - Bản `0.6.7`, `fg=com.yomihub.app/...`, MD5 2 ảnh khác nhau, thấy rõ ô đã tích chọn và kết quả sau khi lọc.

### `TC067_TV_06` — Trình phát video & nhớ vị trí phát (`YomiResumeStore`) bằng D-pad trên Android TV
- **Mã ca**: `TC067_TV_06`
- **Bước thực hiện cụ thể**:
  1. Đẩy 1 tệp video thử cục bộ (`Test_Anime_VOD.mp4` hoặc MP4 thử `>= 60 s`) vào `/sdcard/Movies/` nếu kiểm nguồn cục bộ, hoặc phát 1 tập phim `>= 2 phút` từ nguồn ổn định ở `TC067_TV_04`.
  2. Quay video quá trình kiểm (`screenrecord --time-limit 45 /sdcard/tv06_player.mp4`), mở tập phim và xác nhận video hiển thị hình ảnh (không màn hình đen).
  3. Dùng phím D-pad (`DPAD_RIGHT` / thanh tiến độ) tua tới mốc rõ ràng (ví dụ `00:45` hoặc `01:00`), để phát thêm `5–10 s` để `YomiResumeStore` (`yomihub_resume`) và `lastPageRead` ghi vị trí; chụp ảnh `tv06a_player_seeked.png`.
  4. Nhấn `KEYCODE_BACK` thoát trình phát; chờ 2 s; nhấn `DPAD_CENTER` mở lại **đúng tập phim đó** và chờ `3–5 s`.
  5. Chụp ảnh `tv06b_player_resumed.png` ngay sau khi video tiếp tục phát ở vị trí khôi phục.
- **Kết quả mong đợi**:
  - Video phát đúng tỷ lệ khung hình trên màn TV, D-pad điều khiển Play/Pause/Tua mượt mà.
  - Khi mở lại tập phim, trình phát tự động tua và tiếp tục gần đúng mốc đã dừng trước đó (ví dụ ~`00:45`–`00:55`, không quay về `00:00`).
- **Ảnh/Video cần chụp**:
  - `evidence/android_tv/tv06_dpad_playback_resume.mp4`
  - `evidence/android_tv/tv06a_player_seeked.png`
  - `evidence/android_tv/tv06b_player_resumed.png`
- **Tiêu chí ĐẠT bắt buộc**:
  - Bản `0.6.7`, `fg=com.yomihub.app/...`, MD5 2 ảnh khác nhau; thanh thời gian trên `tv06b_player_resumed.png` chứng minh vị trí khôi phục khác `00:00` và khớp mốc `tv06a_player_seeked.png`.

### `TC067_TV_07` — Sao lưu nhanh (`YomiQuickBackup`) trên Android TV
- **Mã ca**: `TC067_TV_07`
- **Bước thực hiện cụ thể**:
  1. Kiểm tra thư mục đích trước khi bấm: `adb -s <emu> shell ls -la /sdcard/YomiHub/backup/autobackup`.
  2. Chuyển sang tab **Thư viện**, dùng D-pad/nhãn `uiautomator` di chuyển tới nút **Sao lưu** trên thanh công cụ Thư viện và nhấn `DPAD_CENTER` (xác nhận hộp thoại nếu bật `libraryBackupConfirm`).
  3. Chụp ảnh Toast thông báo hoàn tất, kiểm tra lại `ls -la /sdcard/YomiHub/backup/autobackup`.
- **Kết quả mong đợi**:
  - Toast hiện thông báo đã sao lưu vào thư mục `autobackup`; xuất hiện tệp `.backup` mới có kích thước `> 0 byte` và thời gian khớp thời điểm thử nghiệm; không lỗi `Cannot use "ref"` trong `logcat`.
- **Ảnh/Video cần chụp**:
  - `evidence/android_tv/tv07_quick_backup_toast.png`
  - `evidence/android_tv/tv07_backup_ls.txt`
- **Tiêu chí ĐẠT bắt buộc**:
  - Bản `0.6.7`, `fg=com.yomihub.app/...`, MD5 duy nhất, log `ls -la` chứng minh tệp `.backup` mới được tạo sau thời điểm dựng bản `0.6.7`.

### `TC067_TV_08` — VPN & DNS trên Android TV
- **Mã ca**: `TC067_TV_08`
- **Bước thực hiện cụ thể**:
  1. Từ tab **Thêm**, dùng D-pad mở **VPN & DNS**.
  2. Mở mục **DNS**, bật công tắc **DNS-over-HTTPS (DoH)**, chọn nhà cung cấp DNS (ví dụ Cloudflare), quay lại kiểm tra hub VPN & DNS (Phạm vi, Dịch vụ VPN).
  3. Tắt lại VPN/proxy thử nghiệm trước khi sang ca sau.
- **Kết quả mong đợi**:
  - Giao diện `VPN & DNS` hiển thị chuẩn trên màn TV 16:9, không bị tràn chữ hay mất tiêu điểm D-pad; cấu hình DoH lưu ổn định không crash.
- **Ảnh/Video cần chụp**:
  - `evidence/android_tv/tv08a_tv_vpn_hub.png`
  - `evidence/android_tv/tv08b_tv_dns_doh.png`
- **Tiêu chí ĐẠT bắt buộc**:
  - Bản `0.6.7`, `fg=com.yomihub.app/...`, MD5 2 ảnh khác nhau.

### `TC067_TV_09` — Cloudflare WebView trên Android TV (an toàn, không giải CAPTCHA)
- **Mã ca**: `TC067_TV_09`
- **Bước thực hiện cụ thể**:
  1. Mở một nguồn phim báo Cloudflare (hoặc **Thêm › Trình duyệt**) tới trang bảo vệ Cloudflare để kích hoạt màn hình `Xác minh Cloudflare · <host>`.
  2. Chờ tối đa 15 giây để WebView tải giao diện thử thách, chụp ảnh màn hình, sau đó thoát bằng `KEYCODE_BACK` (**TUYỆT ĐỐI KHÔNG bấm giải CAPTCHA**).
  3. Kiểm tra dòng `[Cloudflare]` trong nhật ký ứng dụng / `logcat`.
- **Kết quả mong đợi**:
  - WebView trên Android TV khởi tạo bình thường (không lỗi thiếu WebView provider hay crash), đóng an toàn về màn trước, log ghi trạng thái rõ ràng không lộ cookie/bí mật.
- **Ảnh/Video cần chụp**:
  - `evidence/android_tv/tv09_tv_cf_webview.png`
  - `evidence/android_tv/tv09_cf_log.txt`
- **Tiêu chí ĐẠT bắt buộc**:
  - Bản `0.6.7`, `fg=com.yomihub.app/...`, MD5 duy nhất, tuân thủ quy tắc không giải CAPTCHA.

### `TC067_TV_10` — Nhật ký ứng dụng & tiền tố `YomiHub-log` trên Android TV
- **Mã ca**: `TC067_TV_10`
- **Bước thực hiện cụ thể**:
  1. Vào **Thêm › Giới thiệu › Nhật ký ứng dụng**, bật thử **Chỉ lỗi** và nhập từ khóa vào **Tìm trong nhật ký**.
  2. Chạy `adb -s <emu> shell ls -la /sdcard/YomiHub/` (và thư mục app files nếu fallback) kiểm tra tệp log vật lý trên đĩa.
  3. Kiểm tra nút **Chia sẻ nhật ký ứng dụng** (chỉ xem tên tệp đính kèm trên sheet hệ thống, không gửi đi) và đọc phần đầu tệp log kiểm tra từ khóa nhạy cảm (`token=[DA-AN], `Authorization`, `Cookie`).
- **Kết quả mong đợi**:
  - Header nhật ký hiển thị đúng `YomiHub 0.6.7` (hoặc `YH 0.6.7 (...)`); tên tệp log vật lý và tệp chia sẻ mang tiền tố **`YomiHub-log`** (`YomiHub-log.txt`); 0 lộ thông tin nhạy cảm.
- **Ảnh/Video cần chụp**:
  - `evidence/android_tv/tv10a_tv_app_log.png`
  - `evidence/android_tv/tv10b_tv_share_log_prefix.png`
  - `evidence/android_tv/tv10_log_ls_and_head.txt`
- **Tiêu chí ĐẠT bắt buộc**:
  - Bản `0.6.7`, `fg=com.yomihub.app/...` (riêng `tv10b` ghi nhận sheet chia sẻ mở từ `com.yomihub.app`), MD5 2 ảnh khác nhau, log chứng minh tên tệp `YomiHub-log*`.

---

## IV. NHÓM 2 — AVD ANDROID 6.0 `OOS_Android6_API23`

> **Lưu ý đặc thù Android 6.0 (`OOS_Android6_API23`, API 23 `x86_64`)**:
> - Cài đặt bằng `adb -s <emu> install -r -g output\0.6.7\YomiHub-0.6.7-android6-x86_64.apk` (cờ `-g` cấp sẵn quyền runtime).
> - Bản `android6` nạp trước thư viện native (`libqjs.so`, `libsubsampling_scale_image_view.so`) qua `yhA6PreloadNative()` (`overlay/lib/yomihub/a6/a6_native.dart`) và nạp chứng chỉ gốc Let's Encrypt thế hệ Y (`YomiExtraRoots`) trong cả main và isolate (`overlay/lib/yomihub/net/extra_roots.dart`).
> - Một số CDN có thể vẫn bị chặn SNI từ nhà mạng; phải phân biệt rạch ròi lỗi mạng ISP với lỗi TLS hệ thống API 23.

### `TC067_A6_01` — Cài đặt, mở app & kiểm tra native library trên AVD Android 6
- **Mã ca**: `TC067_A6_01`
- **Bước thực hiện cụ thể**:
  1. Dọn emulator cũ, khởi động `OOS_Android6_API23` tới `sys.boot_completed=1`.
  2. Chạy `adb -s <emu> install -r -g output\0.6.7\YomiHub-0.6.7-android6-x86_64.apk`.
  3. Chạy `adb -s <emu> shell dumpsys package com.yomihub.app` kiểm tra `versionName`, `versionCode`, `primaryCpuAbi`.
  4. Mở app bằng `adb -s <emu> shell am start -n com.yomihub.app/com.kodjodevf.mangayomi.MainActivity`, chờ 7 s qua splash.
  5. Kiểm tra thanh điều hướng đầy đủ (Thư viện, Booru, Tủ Sách, Cập nhật, Duyệt, Thêm) và mở **Thêm › Giới thiệu**. Kiểm tra `logcat` lọc `YomiA6Native|FATAL|ANR|UnsatisfiedLinkError|dlopen`.
- **Kết quả mong đợi**:
  - Cài đặt `Success`, `versionName=0.6.7`, `versionCode=40xx` (`x86_64`), `primaryCpuAbi=x86_64`.
  - App mở mượt vào **Thư viện**, đầy đủ các tab (kể cả `Booru`, `Tủ Sách`), **Giới thiệu** hiển thị `0.6.7` và **không** bật cảnh báo `YomiA6Notice` (vì đúng là SDK 23 `< 24`).
  - `logcat` ghi `[YomiA6Native] ... da nap truoc: libqjs.so, libsubsampling_scale_image_view.so` và `0` lỗi `FATAL` / `UnsatisfiedLinkError`.
- **Ảnh/Video cần chụp**:
  - `evidence/android6/a6_01a_library_home.png`
  - `evidence/android6/a6_01b_about_067.png`
  - `evidence/android6/a6_01_dumpsys_logcat.txt`
- **Tiêu chí ĐẠT bắt buộc**:
  - Bản `0.6.7`, `fg=mResumedActivity=...com.yomihub.app/...` ở cả 2 ảnh, MD5 khác nhau, `logcat` xác nhận nạp trước native thành công.

### `TC067_A6_02` — Màn hình chờ 5 giây (morph vuông→tròn) trên Android 6
- **Mã ca**: `TC067_A6_02`
- **Bước thực hiện cụ thể**:
  1. `adb -s <emu> shell am force-stop com.yomihub.app`.
  2. Chạy đồng thời `screenrecord --time-limit 10 /sdcard/a6_02_splash.mp4` và khởi động app.
  3. Trích xuất khung hình ở ~0,5 s (logo còn vuông), ~2,5–3,0 s (logo đã bo tròn + 3 huy hiệu quay quanh + thanh tiến độ) và lúc vừa vào màn chính (~5,5 s).
- **Kết quả mong đợi**:
  - `YomiSplash` giữ đủ ~5 s trên API 23 (`animationBehavior: AnimationBehavior.preserve`), chuyển đổi vuông→tròn rõ ràng, không trắng màn hình hay khựng chết khung hình.
- **Ảnh/Video cần chụp**:
  - `evidence/android6/a6_02_splash_5s.mp4`
  - `evidence/android6/a6_02a_splash_square.png`
  - `evidence/android6/a6_02b_splash_round.png`
- **Tiêu chí ĐẠT bắt buộc**:
  - Bản `0.6.7`, `fg=com.yomihub.app/...`, MD5 2 ảnh khác nhau, video đủ ~5 s morph thật.

### `TC067_A6_03` — QuickJS trên Android 6 (`libqjs.so` trong main & isolate)
- **Mã ca**: `TC067_A6_03`
- **Bước thực hiện cụ thể**:
  1. Trước hoặc sau khi mở WebView (để kiểm chứng cả tình huống `LD_LIBRARY_PATH` bị `System.loadLibrary` ghi đè trên API 23), vào tab **Duyệt**.
  2. Mở ít nhất 1 nguồn **JavaScript / vBook / LNReader** dùng QuickJS (`flutter_qjs`), ví dụ nguồn truyện/phim JS hoặc LNReader trong kho mặc định.
  3. Thực hiện tải danh sách phổ biến, tìm kiếm 1 từ khóa và mở 1 trang chi tiết để kích hoạt lời gọi `JsEvalResult` trên QuickJS.
  4. Kiểm tra `logcat` và **Nhật ký ứng dụng** xem có lỗi `dlopen failed: library "libqjs.so" not found` hoặc lỗi cú pháp QuickJS hay không.
- **Kết quả mong đợi**:
  - Nguồn JS/vBook/LNReader chạy thành công, trả về danh sách và chi tiết bình thường.
  - `0` lỗi `libqjs.so not found` / `Failed to load dynamic library` dù đã mở WebView trước đó.
- **Ảnh/Video cần chụp**:
  - `evidence/android6/a6_03a_quickjs_source_list.png`
  - `evidence/android6/a6_03b_quickjs_detail.png`
  - `evidence/android6/a6_03_quickjs_logcat.txt`
- **Tiêu chí ĐẠT bắt buộc**:
  - Bản `0.6.7`, `fg=com.yomihub.app/...`, MD5 2 ảnh khác nhau, log chứng minh `libqjs.so` hoạt động ổn định.

### `TC067_A6_04` — HTTPS & CA gốc mở rộng (`YomiExtraRoots`) trên Android 6
- **Mã ca**: `TC067_A6_04`
- **Bước thực hiện cụ thể**:
  1. Khởi động app và mở **Duyệt › Kho tiện ích**, thực hiện làm mới kho mặc định và các kho dùng chứng chỉ Let's Encrypt thế hệ mới (như kho `kohiden.xyz` hoặc nguồn HTTPS dùng Root YE/YR nếu khả dụng).
  2. Thử mở danh sách truyện/phim và ảnh bìa trên kết nối HTTPS ở cả luồng chính và worker isolate.
  3. Kiểm tra **Nhật ký ứng dụng** và `logcat` lọc `YomiExtraRoots|CERTIFICATE_VERIFY_FAILED|HandshakeException|unable to get local issuer`.
- **Kết quả mong đợi**:
  - Kho và nguồn dùng Let's Encrypt Root YE/YR kết nối HTTPS thành công trên Android 6 API 23 (không báo `CERTIFICATE_VERIFY_FAILED: unable to get local issuer certificate`).
  - Nếu có domain bị nhà mạng ISP chặn SNI (ví dụ `mangadex.org`), ghi rõ trạng thái đối chứng ISP khác với lỗi chứng chỉ gốc.
- **Ảnh/Video cần chụp**:
  - `evidence/android6/a6_04a_https_repo_refresh.png`
  - `evidence/android6/a6_04b_https_covers_loaded.png`
  - `evidence/android6/a6_04_tls_log.txt`
- **Tiêu chí ĐẠT bắt buộc**:
  - Bản `0.6.7`, `fg=com.yomihub.app/...`, MD5 2 ảnh khác nhau, log xác nhận không có lỗi thiếu CA gốc Let's Encrypt YE/YR.

### `TC067_A6_05` — Thư viện & cài đặt hiển thị riêng từng Danh mục trên Android 6
- **Mã ca**: `TC067_A6_05`
- **Bước thực hiện cụ thể**:
  1. Mở tab **Thư viện**, thêm ít nhất 2 mục thử nghiệm vào 2 Danh mục khác nhau (hoặc dùng Danh mục mặc định và 1 Danh mục tạo mới `"Test Cat 067"`).
  2. Chuyển chế độ giữa **Truyện tranh** / **Phim & Điện ảnh** / **Tiểu thuyết** nếu có, thử sắp xếp/lọc trong Thư viện và kiểm tra Lịch sử thời gian thực trong Thư viện.
  3. Nhấn giữ tab Danh mục `"Test Cat 067"` để mở hộp thoại cài đặt hiển thị riêng cho danh mục đó (`display`, `sort`, `reverse`), đổi sang dạng danh sách/lưới khác với danh mục kia rồi chuyển qua lại giữa 2 tab.
- **Kết quả mong đợi**:
  - Thư viện hiển thị mượt trên API 23 (không treo UI khi tính số chương hoặc kích thước thư mục); mỗi danh mục giữ đúng kiểu hiển thị và thứ tự sắp xếp riêng.
- **Ảnh/Video cần chụp**:
  - `evidence/android6/a6_05a_library_categories.png`
  - `evidence/android6/a6_05b_category_display_dialog.png`
- **Tiêu chí ĐẠT bắt buộc**:
  - Bản `0.6.7`, `fg=com.yomihub.app/...`, MD5 2 ảnh khác nhau.

### `TC067_A6_06` — Duyệt & bộ lọc ô chọn (`FilterV2Sheet`) đa hồ sơ trên Android 6
- **Mã ca**: `TC067_A6_06`
- **Bước thực hiện cụ thể**:
  1. Trong **Duyệt**, mở lần lượt tối thiểu 2 loại hồ sơ nguồn: **Kotatsu** (vd. `ComicK (Kotatsu)`) và **Mangayomi/Mihon APK** (nếu nạp qua cầu Dalvik nội bộ).
  2. Mở **Bộ Lọc**, kiểm tra thu/mở các nhóm (`Sắp Xếp`, `Tình Trạng`, `Danh Mục`, `Quốc Gia Phát Hành`, `Thể Loại`).
  3. Chọn-một ở `Sắp Xếp` và nhấn lại cùng mục để xác minh đổi chiều `↑` / `↓`.
  4. Trong `Thể Loại` (3 trạng thái), chạm lần 1 hiện `✓` xanh (bao gồm), chạm lần 2 hiện `✗` đỏ (loại trừ), chạm lần 3 bỏ chọn; gõ vào ô `TextField` tìm thể loại và cuộn lên/xuống để kiểm tra không tái diễn lỗi `ScrollPosition.restoreScrollOffset` (`bool` → `double?`).
  5. Bấm **Áp dụng / Bộ Lọc** và chụp kết quả.
- **Kết quả mong đợi**:
  - Phân nhóm bộ lọc chính xác, chọn-một/đổi chiều `↑↓`/ô đỏ loại trừ hoạt động đúng, gõ tìm kiếm và cuộn mượt không crash.
- **Ảnh/Video cần chụp**:
  - `evidence/android6/a6_06a_filter_states.png`
  - `evidence/android6/a6_06b_filter_results.png`
- **Tiêu chí ĐẠT bắt buộc**:
  - Bản `0.6.7`, `fg=com.yomihub.app/...`, MD5 2 ảnh khác nhau.

### `TC067_A6_07` — Sao lưu nhanh (`YomiQuickBackup`) trên Android 6
- **Mã ca**: `TC067_A6_07`
- **Bước thực hiện cụ thể**:
  1. Kiểm tra thư mục trước khi chạy: `adb -s <emu> shell ls -la /sdcard/YomiHub/backup/autobackup`.
  2. Tại tab **Thư viện**, chạm nút **Sao lưu** trên AppBar.
  3. Ngay khi tiến trình sao lưu đang chạy, chuyển nhanh sang tab **Cập nhật** để kiểm tra không dính lỗi `Cannot use "ref" after the widget was disposed`.
  4. Chờ Toast `"Đã sao lưu vào .../autobackup"`, chụp ảnh và chạy lại `ls -la /sdcard/YomiHub/backup/autobackup`.
- **Kết quả mong đợi**:
  - Tạo thành công tệp `.backup` mới (`> 0 byte`), Toast hiển thị đúng đường dẫn, `0` ngoại lệ `ref after widget was disposed` trong `logcat` / Nhật ký ứng dụng.
- **Ảnh/Video cần chụp**:
  - `evidence/android6/a6_07_quick_backup_toast.png`
  - `evidence/android6/a6_07_backup_ls_logcat.txt`
- **Tiêu chí ĐẠT bắt buộc**:
  - Bản `0.6.7`, `fg=com.yomihub.app/...`, MD5 duy nhất, log chứng minh có tệp `.backup` mới tạo.

### `TC067_A6_08` — Trình đọc (Manga giải mã ảnh API 23 + sheet Tìm ảnh cục bộ + Ebook/PDF)
- **Mã ca**: `TC067_A6_08`
- **Bước thực hiện cụ thể**:
  1. Đẩy 1 chương truyện thử cục bộ (ảnh PNG/JPEG sạch bản quyền) và 1 tệp `.pdf` / `.epub` thử vào `/sdcard/Download/` qua `adb push`.
  2. Mở chương truyện thử trong trình đọc Manga, lật qua ít nhất 3 trang (xác nhận nhánh giải mã ảnh dự phòng Dart hoạt động vì API 23 không có `AImageDecoder` NDK).
  3. Nhấn giữ `1200 ms` lên trang ảnh → chọn **"Tìm ảnh"** → kiểm tra sheet **Google Lens / SauceNAO** hiển thị đủ nhãn và không cắt chữ (**KHÔNG bấm tìm thật**), chụp ảnh rồi đóng sheet.
  4. Vào **Thêm › Ebook & PDF**, mở tệp `.pdf`/`.epub` thử, lật trang và thoát ra kiểm tra lịch sử đọc gần đây.
- **Kết quả mong đợi**:
  - Ảnh truyện hiển thị sắc nét trên API 23 (không lỗi `"Không tải được ảnh này"` hay `"Codec failed to produce an image"`); sheet `Tìm ảnh` hiện đủ nút; Ebook/PDF đọc và lật trang mượt.
- **Ảnh/Video cần chụp**:
  - `evidence/android6/a6_08a_manga_reader.png`
  - `evidence/android6/a6_08b_find_image_sheet.png`
  - `evidence/android6/a6_08c_ebook_pdf_reader.png`
- **Tiêu chí ĐẠT bắt buộc**:
  - Bản `0.6.7`, `fg=com.yomihub.app/...`, MD5 cả 3 ảnh khác nhau.

### `TC067_A6_09` — Trình phát video (`SurfaceTexture`) & nhớ vị trí phát trên Android 6
- **Mã ca**: `TC067_A6_09`
- **Bước thực hiện cụ thể**:
  1. Đẩy tệp video `.mp4` thử (`>= 60 s`) vào `/sdcard/Movies/` (hoặc mở tập phim ổn định) và phát trong trình phát video.
  2. Xác nhận hiển thị hình ảnh thật (không màn hình đen do Impeller/Surface trên Android `<= 10`).
  3. Tua tới mốc ~`00:35`–`00:45`, để phát thêm `5–10 s` cho `YomiResumeStore` lưu, chụp ảnh `a6_09a_player_seeked.png`.
  4. Thoát trình phát (`KEYCODE_BACK`), chờ 2 s, mở lại đúng video/tập đó, chờ `3–5 s` và chụp ảnh `a6_09b_player_resumed.png`.
- **Kết quả mong đợi**:
  - Video có hình rõ ràng, không đen màn; khi mở lại tự khôi phục đúng mốc đã dừng trước đó, không quay về `00:00`.
- **Ảnh/Video cần chụp**:
  - `evidence/android6/a6_09_player_resume.mp4`
  - `evidence/android6/a6_09a_player_seeked.png`
  - `evidence/android6/a6_09b_player_resumed.png`
- **Tiêu chí ĐẠT bắt buộc**:
  - Bản `0.6.7`, `fg=com.yomihub.app/...`, MD5 2 ảnh khác nhau, vị trí phát trên `a6_09b` khớp mốc khôi phục từ `a6_09a`.

### `TC067_A6_10` — Hồi quy Tủ Sách Cá Nhân (`/bookshelf`) trên Android 6
- **Mã ca**: `TC067_A6_10`
- **Bước thực hiện cụ thể**:
  1. Mở **Tủ Sách** từ thanh điều hướng (hoặc bật trong **Thêm › Cài đặt › Bật/Tắt tính năng & Nguồn mở rộng**).
  2. Duyệt qua cả 6 tab: **Tìm nhanh**, **Tủ truyện**, **Tập mới nhất hiện có**, **Bản Limited**, **Cần mua**, **Thống kê**.
  3. Thêm 1 bộ sách thử `"Test Series 067"` cùng 2 tập (1 bản thường, 1 bản Limited), mở tab **Thống kê** kiểm tra cập nhật số liệu.
  4. Thử tắt rồi bật lại công tắc `Tủ Sách Cá Nhân` kiểm tra nút điều hướng ẩn/hiện tức thì.
- **Kết quả mong đợi**:
  - Giao diện 6 tab không bị che bởi thanh điều hướng, lưu trữ Hive `yomihub_bookshelf` bền vững, ẩn/hiện tab tức thì.
- **Ảnh/Video cần chụp**:
  - `evidence/android6/a6_10a_bookshelf_tabs.png`
  - `evidence/android6/a6_10b_bookshelf_stats.png`
- **Tiêu chí ĐẠT bắt buộc**:
  - Bản `0.6.7`, `fg=com.yomihub.app/...`, MD5 2 ảnh khác nhau.

### `TC067_A6_11` — VPN & DNS và Cloudflare WebView trên Android 6
- **Mã ca**: `TC067_A6_11`
- **Bước thực hiện cụ thể**:
  1. Vào **Thêm › VPN & DNS**, bật `DNS-over-HTTPS (DoH)`, đổi qua lại 2 nhà cung cấp (Cloudflare / Google), kiểm tra mục **VPN cho tiện ích, WebView & trình duyệt**, rồi tắt lại trạng thái VPN/proxy để không kẹt mạng.
  2. Mở luồng thử thách Cloudflare (`Xác minh Cloudflare · <host>`) từ nguồn/trình duyệt nhúng, chờ `10–15 s`, chụp ảnh màn thử thách rồi nhấn `KEYCODE_BACK` thoát (**KHÔNG tự giải CAPTCHA**).
- **Kết quả mong đợi**:
  - Màn VPN & DNS đầy đủ không crash; WebView thử thách Cloudflare hiển thị đúng trên Android 6 (không trắng màn, không crash `WebViewFactory`), log `[Cloudflare]` sạch sẽ.
- **Ảnh/Video cần chụp**:
  - `evidence/android6/a6_11a_vpn_dns.png`
  - `evidence/android6/a6_11b_cf_webview.png`
  - `evidence/android6/a6_11_cf_log.txt`
- **Tiêu chí ĐẠT bắt buộc**:
  - Bản `0.6.7`, `fg=com.yomihub.app/...`, MD5 2 ảnh khác nhau.

### `TC067_A6_12` — Nhật ký ứng dụng & tiền tố `YomiHub-log` trên Android 6
- **Mã ca**: `TC067_A6_12`
- **Bước thực hiện cụ thể**:
  1. Vào **Thêm › Giới thiệu › Nhật ký ứng dụng**, thử bộ lọc `Chỉ lỗi`, ô tìm kiếm và nút **Sao chép**.
  2. Kiểm tra tệp log vật lý: `adb -s <emu> shell ls -la /sdcard/YomiHub/` và kiểm tra tên tệp đính kèm khi bấm **Chia sẻ nhật ký ứng dụng** (không gửi đi).
  3. Quét tệp log kiểm tra dòng mở phiên `YomiHub 0.6.7` và bảo đảm không rò rỉ `token=[DA-AN], `Authorization`, `Cookie`, `api_key=[DA-AN]
- **Kết quả mong đợi**:
  - Tệp nhật ký mang tiền tố **`YomiHub-log`** (`YomiHub-log.txt`), header đúng `0.6.7`, 0 bí mật lộ trong log.
- **Ảnh/Video cần chụp**:
  - `evidence/android6/a6_12a_app_log.png`
  - `evidence/android6/a6_12b_share_log_sheet.png`
  - `evidence/android6/a6_12_log_ls_and_head.txt`
- **Tiêu chí ĐẠT bắt buộc**:
  - Bản `0.6.7`, `fg=com.yomihub.app/...`, MD5 2 ảnh khác nhau, xác nhận tên tệp bắt đầu bằng `YomiHub-log`.

---

## V. NHÓM 3 — WINDOWS 10/11 X64 (PORTABLE `.zip`, `Setup.exe`, `.appxbundle`)

> **Lưu ý đặc thù Windows (`0.6.7`)**:
> - Theo quy tắc 26/11 trong `A.I Brain - Second Brain/07_performance_rules_cac_quy_tac_thuc_hien.md` và bài học hotfix `0.6.6+60`, **cả 3 gói phân phối Windows** (`.zip`, `Setup.exe`, `.appxbundle`) đều phải tích hợp sẵn `yomihub_bin\mes\MExtensionServer-*.jar` + JRE (`javaw.exe`). Không còn phát hành `-full.zip` tách rời.
> - Tuyệt đối **cô lập dữ liệu thật** (`Documents\YomiHub`, `Documents\Mangayomi`) theo mục I.5 trước khi chạy thử nghiệm có ghi dữ liệu.
> - Chụp ảnh cửa sổ bằng `EnumWindows` + `PrintWindow(..., PW_RENDERFULLCONTENT)` kèm `fg=proc=YomiHub.exe pid=<pid> hwnd=<hwnd> title='YomiHub'`.

### `TC067_WIN_01` — Kiểm tra tĩnh & quy trình đóng gói 3 gói Windows + `SHA256SUMS-0.6.7.txt`
- **Mã ca**: `TC067_WIN_01`
- **Bước thực hiện cụ thể**:
  1. Kiểm tra bảng băm `output\0.6.7\SHA256SUMS-0.6.7.txt` khớp `Get-FileHash -Algorithm SHA256` cho tất cả tệp trong `output\0.6.7\`.
  2. Kiểm tra `YomiHub-0.6.7-windows-x64.zip` bằng `System.IO.Compression.ZipFile`: xác nhận có đủ `YomiHub.exe`, `flutter_windows.dll`, `data/app.so`, `data/flutter_assets/version.json` (`"version":"0.6.7"`), `yomihub_bin/xray.exe`, `yomihub_bin/tor/tor.exe`, **đúng 1 tệp `yomihub_bin/mes/*MExtensionServer*.jar`** và **`yomihub_bin/mes/.../javaw.exe`**.
  3. Giải nén `YomiHub-0.6.7-windows-x64.zip` vào `audit\audit-0.6.7\scratch\win_portable\`, kiểm tra `(Get-Item ...\YomiHub.exe).VersionInfo.ProductVersion` bắt đầu bằng `0.6.7+`.
  4. Kiểm tra `YomiHub-0.6.7-windows-x64-Setup.exe`: có PE header `MZ`, dung lượng `>= 200 MB` (đã nhúng payload ZIP có sẵn MES/JRE), `AssemblyVersion` = `0.6.7`.
  5. Kiểm tra `YomiHub-0.6.7-windows-x64.appxbundle`: đọc `AppxMetadata/AppxBundleManifest.xml` xác nhận `Version="0.6.7.0"` và payload bên trong chứa `yomihub_bin/mes/*MExtensionServer*.jar` + `javaw.exe`, kiểm tra chữ ký `signtool verify` với `YomiHub-RootCA.cer`.
- **Kết quả mong đợi**:
  - `sha256sum` đạt 100% các tệp; cả 3 gói đều chứa `0.6.7` và tích hợp đầy đủ `MExtensionServer-*.jar` + `javaw.exe`.
- **Ảnh/Video cần chụp**:
  - `evidence/windows/win01_package_static_verify.txt` (toàn bộ đầu ra kiểm tra băm, cấu trúc ZIP/Setup/AppxBundle, `ProductVersion` và `version.json`)
- **Tiêu chí ĐẠT bắt buộc**:
  - Đúng phiên bản `0.6.7`, 0 tệp thiếu, 0 sai lệch `SHA-256`, cả 3 gói đều có đủ `MExtensionServer-*.jar` và `javaw.exe`.
  - Lưu ý `fg=` / `MD5`: ca kiểm tĩnh chỉ thu log `.txt` (không chụp ảnh); yêu cầu mã `SHA-256` duy nhất và khớp `SHA256SUMS-0.6.7.txt` theo đúng bản dựng `0.6.7`.

### `TC067_WIN_02` — BẮT BUỘC: Chạy thật `javaw.exe` + `MExtensionServer-*.jar` với đúng tham số app & kiểm `/capabilities` HTTP 200
- **Mã ca**: `TC067_WIN_02`
- **Bước thực hiện cụ thể**:
  1. Từ thư mục giải nén `audit\audit-0.6.7\scratch\win_portable\`, xác định đường dẫn chính xác của `javaw.exe` và `MExtensionServer-*.jar` trong `yomihub_bin\mes\`.
  2. Chọn cổng rảnh (vd. `47399`) và thư mục dữ liệu thử `audit\audit-0.6.7\scratch\mes_data\`.
  3. Chạy `javaw.exe` với **đúng thứ tự và tham số** mà `YomiMes._startWindows()` (`overlay/lib/yomihub/mes/yomi_mes.dart:311-331`) sử dụng:
     ```powershell
     & $javaw -Xmx768m -Dfile.encoding=UTF-8 -XX:+UnlockDiagnosticVMOptions -XX:-BytecodeVerificationRemote -jar $jar 47399 $mesDataDir
     ```
     *(Lưu ý: bắt buộc `-XX:+UnlockDiagnosticVMOptions` đứng trước `-XX:-BytecodeVerificationRemote`, nếu không JDK 21 sẽ thoát ngay.)*
  4. Chờ tối đa `15 s` (thăm dò mỗi `500 ms`) gọi `Invoke-WebRequest -UseBasicParsing http://127.0.0.1:47399/capabilities`.
  5. Ghi lại mã trạng thái HTTP, toàn bộ nội dung JSON trả về và `stderr`/`stdout` của tiến trình Java; sau đó dừng tiến trình `javaw.exe` thử nghiệm.
  6. Thực hiện bước xác minh tích hợp tương tự với bản cài từ `Setup.exe` (tại `%LOCALAPPDATA%\YomiHub\yomihub_bin\mes\`) hoặc kiểm tra trong app `YomiHub.exe` khi mở 1 tiện ích APK trên Windows (xác nhận `YomiMes` khởi động JVM tự động, không báo `MesUnavailableException`).
- **Kết quả mong đợi**:
  - `javaw.exe` khởi chạy ổn định, **không** báo `VM option 'BytecodeVerificationRemote' is diagnostic` và **không** tự thoát.
  - `GET http://127.0.0.1:47399/capabilities` trả về **HTTP `200`** và thân phản hồi chứa chuỗi **`mangayomiMihonBridge`**.
- **Ảnh/Video cần chụp**:
  - `evidence/windows/win02_mes_capabilities_verify.txt` (lệnh đã chạy, exit code, HTTP StatusCode `200`, nội dung `/capabilities` có `mangayomiMihonBridge`)
  - `evidence/windows/win02_mes_running_in_app.png` (màn hình YomiHub Windows mở nguồn APK/Cài đặt MES đang hoạt động, `fg=proc=YomiHub.exe ...`)
- **Tiêu chí ĐẠT bắt buộc**:
  - Đúng bản `0.6.7`, HTTP Status = `200`, body chứa `mangayomiMihonBridge`, tiến trình test được từ chính tệp đóng gói trong gói phát hành `0.6.7`; ảnh `win02_mes_running_in_app.png` có `fg=proc=YomiHub.exe` và MD5 duy nhất.

### `TC067_WIN_03` — Cài đặt & kiểm tra 3 gói Windows + xác minh cửa sổ không trắng
- **Mã ca**: `TC067_WIN_03`
- **Bước thực hiện cụ thể**:
  1. **Cô lập dữ liệu thật** theo mục I.5: kiểm tra `Get-Process YomiHub` trống → ghi kích thước `mangayomiDb.isar` → đổi tên `Documents\YomiHub` và `Documents\Mangayomi` sang `.bak_067`.
  2. **Portable (`.zip`)**: chạy `audit\audit-0.6.7\scratch\win_portable\YomiHub.exe`. Sau splash 5 s, bấm lần lượt tất cả các tab chính (**Thư viện**, **Cập nhật**, **Duyệt**, **Booru**, **Tủ Sách**, **Thêm** và **Thêm › Giới thiệu**).
  3. **Setup.exe**: chạy `output\0.6.7\YomiHub-0.6.7-windows-x64-Setup.exe`, bấm **"Cài Đặt Ngay"** (cài vào `%LOCALAPPDATA%\YomiHub\YomiHub.exe`), kiểm tra ghi đè sạch DLL/data không xóa mất thư mục cấu hình, khởi chạy bản cài, mở tab **Cập nhật** & **Giới thiệu**, chụp ảnh rồi tắt app.
  4. **Appxbundle**: kiểm tra/cài `YomiHub-RootCA.cer` vào `TrustedPeople` nếu cần, chạy `Add-AppxPackage -Path output\0.6.7\YomiHub-0.6.7-windows-x64.appxbundle`, kiểm `Get-AppxPackage *YomiHub*` (`Version = 0.6.7.0`), khởi chạy từ AppX, chụp ảnh màn chính & **Giới thiệu**, rồi tắt app.
- **Kết quả mong đợi**:
  - Cả 3 hình thức khởi chạy ổn định, `0` cửa sổ trắng, `0` lỗi thiếu `vcruntime140*.dll`.
  - Tab **Cập nhật** mở mượt không Stack Overflow; mục **Giới thiệu** trong tab **Thêm** không bị thanh điều hướng che khuất; hiển thị đúng `0.6.7`.
- **Ảnh/Video cần chụp**:
  - `evidence/windows/win03a_portable_updates_no_blank.png`
  - `evidence/windows/win03b_setup_about_not_covered.png`
  - `evidence/windows/win03c_appxbundle_home.png`
  - `evidence/windows/win03_packages_versions.txt`
- **Tiêu chí ĐẠT bắt buộc**:
  - Đúng bản `0.6.7` trên cả 3 gói; mỗi ảnh có `fg=proc=YomiHub.exe pid=<pid> hwnd=<hwnd> title='YomiHub'`; MD5 3 ảnh khác nhau.

### `TC067_WIN_04` — Màn hình chờ 5 giây (morph vuông→tròn) trên Windows
- **Mã ca**: `TC067_WIN_04`
- **Bước thực hiện cụ thể**:
  1. Đảm bảo không còn tiến trình `YomiHub.exe` nào đang chạy.
  2. Chạy kịch bản chụp `PrintWindow` liên tiếp mỗi `0,5 s` (hoặc quay cửa sổ `YomiHub.exe`) ngay khi khởi động `YomiHub.exe`.
  3. Lưu khung hình đầu pha morph (~0,5 s: góc vuông), pha tròn (~2,5–3,0 s: logo tròn + thanh tiến độ) và ngay sau 5 s vào giao diện chính.
- **Kết quả mong đợi**:
  - `YomiSplash` chạy đủ ~5 s, hiệu ứng morph vuông→tròn mượt mà trên nền aurora, chuyển vào cửa sổ chính không trắng màn hình.
- **Ảnh/Video cần chụp**:
  - `evidence/windows/win04a_splash_square.png`
  - `evidence/windows/win04b_splash_round.png`
- **Tiêu chí ĐẠT bắt buộc**:
  - Đúng bản `0.6.7`, `fg=proc=YomiHub.exe ...`, MD5 2 ảnh khác nhau và nhìn rõ 2 trạng thái hình học của logo.

### `TC067_WIN_05` — Duyệt nguồn (APK qua MES + JS/Kotatsu) & bộ lọc ô chọn trên Windows
- **Mã ca**: `TC067_WIN_05`
- **Bước thực hiện cụ thể**:
  1. Mở **Duyệt** trên bản Portable/Setup (hồ sơ sạch), xác nhận nạp kho mặc định (`YomiHub-Project/YomiHub-Extension-Repo`).
  2. Mở 1 nguồn Kotatsu/JS và 1 nguồn Aniyomi/Mihon APK (kiểm tra M-Extension-Server tự khởi động ở `127.0.0.1:47321`).
  3. Mở **Bộ Lọc (`FilterV2Sheet`)**, kiểm tra chọn-một ở `Sắp Xếp` + đổi chiều `↑`/`↓`, tích `✓` xanh và `✗` đỏ ở `Thể Loại`, gõ ô tìm kiếm thể loại và áp dụng lọc.
- **Kết quả mong đợi**:
  - Nguồn APK chạy được trên Windows qua `yomihub_bin\mes` tích hợp sẵn (không đòi tải ngoài); bộ lọc trả kết quả đúng, không exception.
- **Ảnh/Video cần chụp**:
  - `evidence/windows/win05a_browse_filter_checked.png`
  - `evidence/windows/win05b_browse_filter_results.png`
- **Tiêu chí ĐẠT bắt buộc**:
  - Đúng bản `0.6.7`, `fg=proc=YomiHub.exe ...`, MD5 2 ảnh khác nhau.

### `TC067_WIN_06` — Trình đọc (Manga + Ebook/PDF) & Trình phát video nhớ vị trí trên Windows
- **Mã ca**: `TC067_WIN_06`
- **Bước thực hiện cụ thể**:
  1. Mở chương truyện thử cục bộ trong trình đọc Manga, chuyển trang bằng `ArrowLeft`/`ArrowRight`, mở menu chuột phải/nhấn giữ kiểm tra nút `Tìm ảnh` mở sheet `Google Lens / SauceNAO` (đóng ngay, không bấm gửi).
  2. Vào **Thêm › Ebook & PDF**, mở 1 tệp `.pdf` / `.epub` thử trong `audit/audit-0.6.7/scratch/`, lật trang rồi đóng.
  3. Mở 1 tệp video `.mp4` thử (`>= 60 s`), tua tới mốc `00:35`–`00:45`, để phát thêm `5–8 s`, chụp `win06c_player_seeked.png`, đóng trình phát, mở lại chính video đó và chụp `win06d_player_resumed.png`.
- **Kết quả mong đợi**:
  - Trình đọc Manga và Ebook/PDF hiển thị sắc nét (không trắng cửa sổ); trình phát `media_kit`/mpv có hình, tự khôi phục đúng mốc đã dừng trước đó.
- **Ảnh/Video cần chụp**:
  - `evidence/windows/win06a_manga_reader.png`
  - `evidence/windows/win06b_ebook_pdf.png`
  - `evidence/windows/win06c_player_seeked.png`
  - `evidence/windows/win06d_player_resumed.png`
- **Tiêu chí ĐẠT bắt buộc**:
  - Đúng bản `0.6.7`, `fg=proc=YomiHub.exe ...`, MD5 cả 4 ảnh khác nhau, `win06d` cho thấy thanh tiến độ tiếp tục tại mốc `win06c`.

### `TC067_WIN_07` — Sao lưu nhanh, khôi phục & Tủ Sách Cá Nhân an toàn trên hồ sơ cô lập
- **Mã ca**: `TC067_WIN_07`
- **Bước thực hiện cụ thể**:
  1. Xác nhận lại `Documents\YomiHub` và `Documents\Mangayomi` hiện là **thư mục thử nghiệm sạch** (bản thật đang ở `.bak_067`).
  2. Mở **Tủ Sách Cá Nhân**, kiểm tra 6 tab, thêm 1 bộ sách thử `"Test Windows 067"` + 2 tập (1 thường, 1 Limited), kiểm tab **Thống kê**.
  3. Tại tab **Thư viện**, bấm nút **Sao lưu** (`YomiQuickBackup`), quan sát Toast và kiểm tra tệp `.backup` mới tạo trong `Documents\YomiHub\backup\autobackup\`.
  4. Thử khôi phục chính tệp `.backup` đó trên hồ sơ sạch để xác minh khôi phục toàn vẹn dữ liệu Tủ Sách (`yomihub_bookshelf`) và cài đặt.
- **Kết quả mong đợi**:
  - Tệp `.backup` tạo mới `> 0 byte`, khôi phục thành công trên hồ sơ sạch, dữ liệu Tủ Sách hiển thị đầy đủ; tuyệt đối không đụng chạm dữ liệu thật của chủ dự án.
- **Ảnh/Video cần chụp**:
  - `evidence/windows/win07a_bookshelf_added.png`
  - `evidence/windows/win07b_quick_backup_toast.png`
  - `evidence/windows/win07_backup_verify.txt`
- **Tiêu chí ĐẠT bắt buộc**:
  - Đúng bản `0.6.7`, `fg=proc=YomiHub.exe ...`, MD5 2 ảnh khác nhau, log chứng minh hồ sơ cô lập đang hoạt động khi sao lưu/khôi phục.

### `TC067_WIN_08` — WebView2 (trình duyệt nhúng, proxy an toàn VPN & DNS, Cloudflare WebView2)
- **Mã ca**: `TC067_WIN_08`
- **Bước thực hiện cụ thể**:
  1. Vào **Thêm › VPN & DNS**, bật `DNS-over-HTTPS (DoH)` (Cloudflare/Google), bật thử phạm vi WebView/trình duyệt trong khi dịch vụ VPN chưa chạy (để kiểm tra bản vá không gắn cổng đóng cho WebView2).
  2. Mở **Thêm › Trình duyệt** (Microsoft Edge WebView2) truy cập `https://example.com`.
  3. Kích hoạt mở màn `Xác minh Cloudflare · <host>` trên WebView2 từ một nguồn có Cloudflare, chờ `10–15 s`, chụp ảnh rồi đóng cửa sổ (**KHÔNG giải CAPTCHA**).
  4. Tắt lại phạm vi proxy thử nghiệm trong VPN & DNS.
- **Kết quả mong đợi**:
  - WebView2 khởi tạo mượt mà (không báo `"Tạo WebView thất bại"` và không lỗi `ERR_PROXY_CONNECTION_FAILED` khi VPN tắt); màn Cloudflare WebView2 hiển thị chuẩn, đóng không treo UI.
- **Ảnh/Video cần chụp**:
  - `evidence/windows/win08a_webview2_loaded.png`
  - `evidence/windows/win08b_webview2_cloudflare.png`
- **Tiêu chí ĐẠT bắt buộc**:
  - Đúng bản `0.6.7`, `fg=proc=YomiHub.exe ...`, MD5 2 ảnh khác nhau.

### `TC067_WIN_09` — Nhật ký ứng dụng (`YomiHub-log`) & hoàn trả dữ liệu thật 100% trên Windows
- **Mã ca**: `TC067_WIN_09`
- **Bước thực hiện cụ thể**:
  1. Vào **Thêm › Giới thiệu › Nhật ký ứng dụng**, thử lọc `Chỉ lỗi`, tìm từ khóa, bấm **Sao chép**.
  2. Kiểm tra tệp log vật lý trong thư mục thử nghiệm `Documents\YomiHub\` bằng `Get-ChildItem`: xác nhận tên tệp bắt đầu bằng **`YomiHub-log`** (`YomiHub-log.txt`), mở đọc header (`0.6.7`) và xác nhận không lộ mật khẩu/token/cookie.
  3. Tắt mọi tiến trình `YomiHub.exe`, dời thư mục thử sang `audit/audit-0.6.7/scratch/win_profile_bak/`.
  4. Đổi tên `Documents\YomiHub.bak_067` → `Documents\YomiHub` và `Documents\Mangayomi.bak_067` → `Documents\Mangayomi`.
  5. Đo lại kích thước `Documents\Mangayomi\databases\mangayomiDb.isar` và đối chiếu khớp **100%** số byte ban đầu ghi ở `TC067_WIN_03`.
- **Kết quả mong đợi**:
  - Tệp nhật ký mang tiền tố `YomiHub-log`, sạch bí mật; dữ liệu thật của chủ dự án được khôi phục nguyên vẹn 100%.
- **Ảnh/Video cần chụp**:
  - `evidence/windows/win09_app_log_win.png`
  - `evidence/windows/win09_restore_real_data_verify.txt` (chứa kích thước `mangayomiDb.isar` trước và sau khôi phục + `Get-ChildItem` tên tệp `YomiHub-log*`)
- **Tiêu chí ĐẠT bắt buộc**:
  - Đúng bản `0.6.7`, `fg=proc=YomiHub.exe ...`, MD5 duy nhất, `SizeBefore == SizeAfter` cho `mangayomiDb.isar`.

---

## VI. NHÓM 4 — BẢN TIZEN SAMSUNG TV 2018+ (`audit/audit-0.6.7/antigravity/tizen/`)

> **Lưu ý đặc thù Tizen Samsung TV 2018+**:
> - Tizen TV đời 2018 chạy **Tizen 4.0** (trình duyệt nền **Chromium 56**), do đó mã JS của bản mẫu Tizen Web App bắt buộc là **ES5 thuần** (không `let`, `const`, `=>`, `async`/`await`, template literal `` `...` ``, `?.`, `??`).
> - Gồm 2 lớp thực thi:
>   - **(A) Bắt buộc chạy được ngay trên PC**: phục vụ thư mục `audit/audit-0.6.7/antigravity/tizen/` qua HTTP cục bộ (`http://127.0.0.1:<port>/index.html`) và mở bằng **Chrome/Edge 1920×1080** (mô phỏng remote TV bằng bàn phím PC). Không mở bằng `file://` để tránh lỗi CORS/Fetch/localStorage giữa các nguồn.
>   - **(B) Tùy chọn khi có Tizen Studio CLI + TV Extension**: đóng gói `.wgt` và chạy trên **Tizen TV Emulator**.

### `TC067_TIZEN_01` — Kiểm tĩnh `config.xml`, chuẩn ES5 thuần (Chromium 56) & đóng gói `.wgt`
- **Mã ca**: `TC067_TIZEN_01`
- **Bước thực hiện cụ thể**:
  1. Kiểm tra `audit/audit-0.6.7/antigravity/tizen/config.xml` có đủ: `<tizen:application ... required_version="4.0"/>`, `<tizen:profile name="tv"/>`, độ phân giải/navigation TV và privilege tối thiểu (`internet`, `tv.inputdevice` nếu dùng remote key).
  2. Quét toàn bộ `audit/audit-0.6.7/antigravity/tizen/js/*.js` bằng kiểm tra cú pháp ES5 (tìm `let `, `const `, `=>`, `async `, `await `, dấu `` ` ``, `?.`, `??`, `class `).
  3. Kiểm tra bằng Node/Acorn/ES5 parser (hoặc trình duyệt) bảo đảm `0` lỗi cú pháp ES5.
  4. *(Nếu máy đã cài Tizen Studio CLI)*: chạy `tizen package -t wgt` trên bản sao thư mục nguồn để kiểm tra xuất ra tệp `.wgt` hợp lệ.
- **Kết quả mong đợi**:
  - `config.xml` đạt chuẩn Tizen 4.0 TV (`required_version="4.0"`, `<tizen:profile name="tv"/>`).
  - `0` cú pháp ES6+ trong `tizen/js/`; kiểm tra parser ES5 pass 100%; `.wgt` đóng gói không lỗi (nếu có CLI).
- **Ảnh/Video cần chụp**:
  - `evidence/tizen/tizen01_es5_and_config_check.txt` (kết quả quét ES5 + nội dung kiểm `config.xml` + log `tizen package` nếu có)
- **Tiêu chí ĐẠT bắt buộc**:
  - Đúng phiên bản `0.6.7` trong `audit/audit-0.6.7/antigravity/tizen/`, `0` dòng vi phạm ES5.
  - Lưu ý `fg=` / `MD5`: ca kiểm tĩnh chỉ thu log `.txt` (không chụp ảnh; các ca ảnh giao diện Tizen kiểm từ `TC067_TIZEN_02` trở đi bắt buộc đủ `fg=` và `MD5` khác nhau).

### `TC067_TIZEN_02` — Màn hình chờ 5 giây (morph vuông→tròn logo `icon-red.png`) trên Tizen Web App
- **Mã ca**: `TC067_TIZEN_02`
- **Bước thực hiện cụ thể**:
  1. Khởi chạy máy chủ HTTP tĩnh cục bộ trỏ vào `audit/audit-0.6.7/antigravity/tizen/`.
  2. Mở trình duyệt Chrome/Edge kích thước cửa sổ `1920×1080` truy cập `http://127.0.0.1:<port>/index.html` (xóa `sessionStorage`/`localStorage` hoặc mở tab ẩn danh để splash chạy lại từ đầu).
  3. Ghi lại ảnh ở mốc `~0,5 s` (logo `icon-red.png` còn dạng vuông / bắt đầu bo góc), mốc `~2,5–3,0 s` (logo bo tròn hoàn toàn trên nền aurora `#0B1024`, chỉ hiển thị badge **Phim & Điện ảnh**, thanh tiến độ đang chạy) và mốc `~5,5 s` (vừa thoát màn chờ vào màn chính).
  4. Kiểm tra bảng điều khiển Console trình duyệt (`0` lỗi JS).
- **Kết quả mong đợi**:
  - Màn chờ kéo dài xấp xỉ `5000 ms`, logo morph mượt từ vuông sang tròn, chỉ có badge Phim & Điện ảnh (không có badge Comic/Novel), tự chuyển sang giao diện chính sau 5 s, `0` lỗi Console.
- **Ảnh/Video cần chụp**:
  - `evidence/tizen/tizen02a_splash_square.png`
  - `evidence/tizen/tizen02b_splash_round.png`
  - `evidence/tizen/tizen02_console.txt`
- **Tiêu chí ĐẠT bắt buộc**:
  - Đúng bản mẫu Tizen `0.6.7`, `fg=chrome/edge (1920x1080) url=http://127.0.0.1:<port>/index.html`, MD5 2 ảnh khác nhau và nhìn thấy rõ hình vuông vs hình tròn khi mở xem.

### `TC067_TIZEN_03` — Chỉ Phim & Điện ảnh, thanh bên 4 mục, không có 5 mục cấm
- **Mã ca**: `TC067_TIZEN_03`
- **Bước thực hiện cụ thể**:
  1. Sau khi hết màn chờ 5 s, quan sát thanh bên trái trên màn hình `1920×1080`.
  2. Kiểm tra DOM và nội dung hiển thị trên toàn bộ các mục thanh bên (**Thư viện**, **Cập nhật**, **Duyệt**, **Thêm**).
  3. Quét toàn văn bản hiển thị trong DOM (và mã HTML/JS) để xác nhận không có các mục điều hướng/tính năng: **Comic / Truyện tranh**, **Novel / Tiểu thuyết**, **Google Play Books**, **Booru**, **Tủ Sách Cá Nhân**.
- **Kết quả mong đợi**:
  - Thanh bên có đúng 4 mục: **Thư viện**, **Cập nhật**, **Duyệt**, **Thêm**.
  - Giao diện chỉ phục vụ **Phim & Điện ảnh** (lưới phim, trang chi tiết tập phim); `0` mục cấm hiển thị trên thanh bên hoặc trang con.
- **Ảnh/Video cần chụp**:
  - `evidence/tizen/tizen03a_sidebar_4items_library.png`
  - `evidence/tizen/tizen03b_more_tab_clean.png`
  - `evidence/tizen/tizen03_dom_audit.txt`
- **Tiêu chí ĐẠT bắt buộc**:
  - Đúng bản `0.6.7`, `fg=chrome/edge (1920x1080)`, MD5 2 ảnh khác nhau, log DOM xác nhận `0` mục cấm.

### `TC067_TIZEN_04` — Điều hướng remote Samsung TV mô phỏng bằng bàn phím PC
- **Mã ca**: `TC067_TIZEN_04`
- **Bước thực hiện cụ thể**:
  1. Tại màn hình chính Tizen Web App (`1920×1080`), **không dùng chuột**, chỉ dùng bàn phím PC mô phỏng remote Samsung TV:
     - `ArrowDown` / `ArrowUp`: chuyển giữa 4 mục thanh bên (**Thư viện** → **Cập nhật** → **Duyệt** → **Thêm**).
     - `ArrowRight` / `ArrowLeft`: di chuyển tiêu điểm từ thanh bên vào lưới phim và giữa các thẻ phim.
     - `Enter` (OK): mở trang chi tiết của 1 bộ phim trong lưới.
     - `ArrowDown` / `Enter`: di chuyển vào danh sách tập phim ở trang chi tiết.
     - `Escape` hoặc `Backspace` (tương đương phím Return `10009` trên remote Samsung): quay lại từ trang chi tiết về lưới phim.
  2. Chụp ảnh rõ trạng thái focus viền sáng khi đang ở thanh bên, trên thẻ phim và trong trang chi tiết.
- **Kết quả mong đợi**:
  - Mỗi phím điều hướng đều di chuyển tiêu điểm (focus ring) rõ ràng, không bị mất focus hay kẹt ở vùng không nhìn thấy; phím `Enter` mở đúng chi tiết phim, phím `Back` quay về màn trước mượt mà; `0` lỗi Console.
- **Ảnh/Video cần chụp**:
  - `evidence/tizen/tizen04a_remote_focus_grid.png`
  - `evidence/tizen/tizen04b_remote_movie_detail.png`
- **Tiêu chí ĐẠT bắt buộc**:
  - Đúng bản `0.6.7`, `fg=chrome/edge (1920x1080)`, MD5 2 ảnh khác nhau, thấy rõ viền focus di chuyển giữa 2 màn hình khác nhau.

### `TC067_TIZEN_05` — Nhập tệp sao lưu `.backup` từ YomiHub & lọc đúng `itemType === 1` (Phim & Điện ảnh)
- **Mã ca**: `TC067_TIZEN_05`
- **Bước thực hiện cụ thể**:
  1. Chuẩn bị 1 tệp `.backup` mẫu thử nghiệm (ZIP chứa `*.backup.db` JSON hoặc tệp JSON mẫu xuất từ hồ sơ sạch YomiHub) có trộn cả dữ liệu **Comic (`itemType: 0`)**, **Phim & Điện ảnh (`itemType: 1`)**, và **Novel (`itemType: 2`)**, cùng `categories` (`forItemType: 0/1/2`), `chapters`, `history`. *(Tuyệt đối không dùng `.backup` chứa dữ liệu thật/nhạy cảm của chủ dự án.)*
  2. Trên Tizen Web App, mở phần nhập sao lưu (trong **Thêm** hoặc **Thư viện**), chọn nạp tệp `.backup` thử nghiệm.
  3. Quan sát danh sách phim và lịch sử hiển thị sau khi nhập; kiểm tra dữ liệu lưu vào `localStorage`.
- **Kết quả mong đợi**:
  - Tệp `.backup` được giải nén/đọc thành công hoàn toàn trên trình duyệt bằng JS ES5 (không lỗi JS).
  - Chỉ các mục có `itemType === 1` (Phim & Điện ảnh) và danh mục/tập/lịch sử tương ứng xuất hiện trong Thư viện; **0** bộ Truyện tranh (`0`) hay Tiểu thuyết (`2`) bị lọt vào danh sách.
- **Ảnh/Video cần chụp**:
  - `evidence/tizen/tizen05a_backup_imported_movies.png`
  - `evidence/tizen/tizen05b_backup_filter_count_log.txt` (số lượng mục đầu vào `0/1/2` vs số lượng hiển thị sau khi lọc chỉ `1`)
- **Tiêu chí ĐẠT bắt buộc**:
  - Đúng bản `0.6.7`, `fg=chrome/edge (1920x1080)`, MD5 duy nhất, log đối chiếu chứng minh lọc đúng `itemType === 1`.

### `TC067_TIZEN_06` — Phát video & nhớ vị trí xem qua `localStorage` trên Tizen Web App
- **Mã ca**: `TC067_TIZEN_06`
- **Bước thực hiện cụ thể**:
  1. Từ trang chi tiết 1 bộ phim trong Tizen Web App (hoặc video thử cục bộ MP4 sạch bản quyền đặt trong `scratch/` / server cục bộ), nhấn `Enter` để mở trình phát video HTML5 (`<video>`).
  2. Xác nhận video phát có hình (không đen màn); dùng phím điều hướng / `Space` / `ArrowRight` tua tới mốc thời gian rõ ràng (ví dụ `00:30` hoặc `00:45`).
  3. Chờ `3–5 s` để trình phát ghi vị trí vào `localStorage`, chụp ảnh `tizen06a_player_seeked.png` (kèm chụp/đọc giá trị `localStorage` trong DevTools/script).
  4. Nhấn `Back` (`Escape`) hoặc **tải lại toàn bộ trang (`F5`)**, chờ hết splash 5 s (hoặc bỏ qua nếu có cơ chế phiên), mở lại **đúng bộ phim và tập đó**.
  5. Chụp ảnh `tizen06b_player_resumed.png` khi video bắt đầu phát lại.
- **Kết quả mong đợi**:
  - Giá trị vị trí phát được lưu chính xác trong `localStorage` theo mã phim/tập.
  - Sau khi tải lại trang và mở lại cùng tập phim, trình phát tự đặt `currentTime` khôi phục đúng mốc đã dừng trước đó (không bắt đầu lại từ `00:00`).
- **Ảnh/Video cần chụp**:
  - `evidence/tizen/tizen06a_player_seeked.png`
  - `evidence/tizen/tizen06b_player_resumed.png`
  - `evidence/tizen/tizen06_localstorage_dump.txt` (nội dung khóa `localStorage` ghi nhận trước và sau khi tải lại trang)
- **Tiêu chí ĐẠT bắt buộc**:
  - Đúng bản `0.6.7`, `fg=chrome/edge (1920x1080)`, MD5 2 ảnh khác nhau, thanh tiến độ và `localStorage` chứng minh khôi phục vị trí xem thành công.

### `TC067_TIZEN_07` — Kiểm thử trên Tizen TV Emulator (tùy chọn khi đã cài Tizen Studio + TV Extension)
- **Mã ca**: `TC067_TIZEN_07`
- **Bước thực hiện cụ thể**:
  1. Kiểm tra trên máy xem đã cài Tizen Studio CLI (`tizen.bat`), `sdb.exe` và TV Emulator (`T-samsung-4.0-x86` hoặc mới hơn) chưa. *(Nếu chưa cài: **KHÔNG tự cài**, ghi nhận trạng thái `BỊ CHẶN — chờ chủ dự án cài Tizen Studio`.)*
  2. Nếu đã có: khởi động Tizen TV Emulator, cài tệp `.wgt` đã đóng gói từ `TC067_TIZEN_01` bằng `tizen install -n YomiHubTV.wgt -t <emu_id>` và khởi chạy bằng `tizen run -p <app_id> -t <emu_id>`.
  3. Thực hiện tối thiểu: kiểm màn chờ 5 s, thanh bên 4 mục Phim & Điện ảnh, di chuyển bằng phím mũi tên/Enter/Return (`10009`) của remote emulator, và kiểm tra không có lỗi trong `sdb dlog`.
- **Kết quả mong đợi**:
  - Ứng dụng `.wgt` cài đặt và chạy ổn định trên màn hình TV Emulator, điều hướng phím cứng Samsung TV (`10009` Return, `Arrow`, `Enter`) phản hồi chính xác.
- **Ảnh/Video cần chụp**:
  - `evidence/tizen/tizen07_emulator_running.png` (hoặc ghi chú `BỊ CHẶN` nếu chưa có Tizen Studio)
  - `evidence/tizen/tizen07_sdb_dlog.txt`
- **Tiêu chí ĐẠT bắt buộc**:
  - Đúng gói `.wgt` bản `0.6.7`, `fg=tizen-emulator:<id>`, MD5 duy nhất (hoặc trạng thái `BỊ CHẶN` trung thực nếu chưa có công cụ).

---

## VII. BẢNG TỔNG HỢP ĐIỀU KIỆN NGHIỆM THU CUỐI ĐỢT KIỂM THỬ 0.6.7

Khi có `audit/audit-0.6.7/antigravity/GO_DEVICE_067.txt` và thực thi xong toàn bộ 4 nhóm, đợt kiểm thử **CHỈ ĐƯỢC KẾT LUẬN ĐẠT** khi đáp ứng đủ 6 tiêu chuẩn sau:

1. **Đúng bản dựng `0.6.7`**: Tất cả APK, gói Windows và bản mẫu Tizen đều mang đúng phiên bản `0.6.7`, thời gian chụp ảnh/log nằm sau mốc thời gian dựng.
2. **Đủ `fg=` & không trùng MD5**: 100% ảnh bằng chứng ghi rõ `fg=` (`com.yomihub.app/...`, `YomiHub.exe`, `chrome/edge`, `tizen-emulator`), không ảnh chữ tự dựng, và tất cả ảnh đều có mã `MD5` phân biệt (không ca nào dùng chung ảnh).
3. **Android TV đạt chuẩn cô gọn**: Chỉ Phim & Điện ảnh, thanh bên 4 mục (`Thư viện`, `Cập nhật`, `Duyệt`, `Thêm`), `0` mục `Comic/Novel/Play Books/Booru/Tủ Sách`, cài được bản `armeabi-v7a` trên `YomiHub_TV_API34` và mở bằng `am start`.
4. **Android 6 đạt tương thích API 23**: Nạp trước QuickJS (`libqjs.so`), CA gốc Let's Encrypt (`YomiExtraRoots`), giải mã ảnh Dart dự phòng và `SurfaceTexture` không đen video.
5. **Windows đạt quy tắc MES 26/11 & an toàn dữ liệu**: Chạy thật `javaw.exe` + `MExtensionServer-*.jar` với `-XX:+UnlockDiagnosticVMOptions -XX:-BytecodeVerificationRemote` trả `/capabilities` HTTP `200` chứa `mangayomiMihonBridge`; 3 gói chạy không trắng cửa sổ, WebView2 hoạt động; `Documents\YomiHub` và `Documents\Mangayomi` nguyên vẹn 100% sau kiểm thử sao lưu (`SizeBefore == SizeAfter`).
6. **Tizen TV 2018+ đạt ES5 & luồng cơ bản**: Không cú pháp ES6+ trong `tizen/js/`, màn chờ 5 s, 4 mục Phim & Điện ảnh, điều hướng remote bàn phím, lọc đúng `.backup` (`itemType === 1`), nhớ vị trí video qua `localStorage`.
