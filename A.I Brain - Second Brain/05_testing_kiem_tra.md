# Quy trình kiểm tra

## 1. Kiểm thử tự động
- `dart analyze` các tệp đã sửa (0 lỗi) → test mới `overlay/test/yh_<ver>_*_test.dart` + test hồi quy liên quan, chạy qua job `pending_fast` (không chạy 2 `flutter test` cùng lúc trên một thư mục dựng).
- Bước `test` của dây chuyền chạy toàn bộ bộ test; test mạng (vd. Website Scan) có thể trượt do mạng → đọc mục "Failing tests" trong log trước khi kết luận lỗi mã.
- Lần biên dịch test đầu (Windows MSVC) mất 5–7 phút → job test đặt `# timeout: 15–20`.
- i18n: kiểm đối xứng 66 tệp bằng Python/Node `json` (không dùng `ConvertFrom-Json` của PowerShell – không phân biệt hoa/thường).

## 2. Thiết bị thật Android – Samsung Galaxy Note 9 (SM-N960N, Android 10)
- **Note 9 không có khoá màn hình (chủ dự án, 24/12/2026: "Máy Note 9 có khoá màn hình đâu, sau cứ thế mà mở").** Màn hình tắt thì tự bật (`adb -s <serial> shell input keyevent KEYCODE_WAKEUP`) rồi vuốt lên, không nhắn chủ dự án mở giúp. Nếu một ngày máy đòi PIN, hình vẽ hoặc vân tay thì dừng và báo, không nhập gì.
- **Ảnh, video, khung hình chụp trên Note 9 không đưa lên GitHub (kho công khai).** 25/12/2026 đã gỡ ảnh Note 9 của các bản cũ khỏi `main` vì lộ thư viện cá nhân; danh sách: `audit/audit-0.7.4/release/anh_note9_da_go.txt`. Trước khi đẩy `tests/`, chạy `git ls-files | grep -iE "PRIVATE_|note9|n9_|dex_"` và xem tận mắt từng ảnh. Bằng chứng công khai lấy từ máy ảo. Ảnh Xiaomi và nhật ký điện thoại thật cũng vậy. Bản gốc để đối chiếu nằm ở kho riêng tư `YomiHub-Project/YomiHub-Private-Test-Evidence` (giữ nguyên đường dẫn `tests/…`); ảnh máy thật của các bản sau cũng đưa vào đó, không chuyển kho đó sang công khai.
- **Không ghi số máy, DUID của TV hay IP nội bộ vào tệp trên kho công khai** (chủ dự án, 25/12/2026). Kịch bản đọc số máy từ biến môi trường `NOTE9_SERIAL`; đặt biến này trên máy trước khi chạy.
- Đây là máy thật có thư viện thật: sao lưu trong app rồi chỉ cài đè `-r`; không gỡ app, không `pm clear`, không đổi cài đặt máy.
- Điều khiển qua adb bằng `jobs/q059_dev.ps1`: `Launch`, `Stop-App`, `Tap x y`, `Swipe`, `Key`, `Shot <tên>`, `Dump <tên>` (uiautomator), `RecStart <tên> <giây>` / `RecPull`, `PullLog <tên>` (`/sdcard/YomiHub/logs.txt`).
- **Trước chuỗi chạm: chụp/dump kiểm tra đúng màn hình** (hộp thoại hệ thống – vd. Google xác minh đăng nhập – có thể đè lên app; KHÔNG bấm vào hộp thoại tài khoản).
- Cài bản phát hành: `adb install -r output/<ver>/YomiHub-<ver>-arm64-v8a.apk` (cài đè giữ dữ liệu); kiểm `dumpsys package` versionName/Code.
- Kịch bản tối thiểu: khởi động (splash 5 s), Thư viện + lọc/sắp xếp, chi tiết truyện, trình đọc, trình phát/tiếp tục xem, tiện ích & bộ lọc, VPN/Tor, sao lưu/khôi phục, các mục mới của bản. Sau mỗi kịch bản đọc nhật ký phiên mới (từ dòng "Logger initialized" cuối) và lọc bỏ cảnh báo ảnh CDN lặp.
- Bằng chứng lưu `audit/audit-<ver>/evidence/note9/` (ảnh, xml, mp4, log). Ảnh có bìa 18+/bản quyền KHÔNG dùng cho tài liệu công khai/APKPure.
- AVD dùng khi cần Android 6/TV/API khác (`D:\yh\avd`, cửa sổ `qemu-system-x86_64.exe`); APK TV mở bằng `am start -n com.yomihub.app/com.kodjodevf.mangayomi.MainActivity`.

## 3. Windows 11
- Portable: giải nén `.zip` vào `D:\yh\qa<ver>win`, chạy `YomiHub.exe`, kiểm `FileVersion`.
- Cài đè: chạy `Setup.exe` (không có chế độ im lặng) → computer use, cấp quyền đúng tên tiến trình `yomihub-<ver>-windows-x64-setup.exe`, bấm "Cài Đặt Ngay" → app cài ở `%LOCALAPPDATA%\YomiHub`; kiểm không cửa sổ trắng, các tab chính.
- Kiểm sao lưu không đụng dữ liệu thật: tắt app → đổi tên `Documents\YomiHub`, `Documents\Mangayomi` → thử → đổi tên lại.

## 4. Kiểm tiện ích & kho
- Repo tiện ích: `node .build/test/<nguồn>.mjs` (popular, search, detail, chapters, videos) → `npm run build`.
- Kho/nguồn cập nhật: kiểm HTTP + định dạng index + số tiện ích (báo cáo mẫu `audit/audit-0.5.9/antigravity/extension_repos_report.md`, `update_sources_report.md`).

## 5. Tiêu chí "ĐẠT"
- Có log/ảnh/video thật của đúng bản, đúng tính năng; người kiểm tự mở ảnh xem.
- Phân biệt: kiểm HTTP ≠ phân tích index ≠ cài tiện ích ≠ đọc/phát nội dung.
- Không đánh dấu đạt chỉ vì có nút giao diện; ghi rõ phần cần tài khoản/thiết bị thứ hai/quyền hệ thống chưa kiểm.

## 6. Bổ sung 19/11/2026 (0.6.0)
- Note 9 dùng `jobs/q060_dev.ps1`: thêm `TapText <regex>`, `Find-Node`, `Labels` (đọc uiautomator), `NewLog <tên>` (lọc log từ dòng "Logger initialized" cuối, bỏ cảnh báo ảnh CDN). Job có chữ tiếng Việt (regex TapText) phải lưu UTF-8 **có BOM**, nếu không PowerShell 5 đọc sai → chạm theo toạ độ lấy từ `Labels`.
- Kiểm bộ lọc ô chọn: hồ sơ Mangayomi (vd. MangaDex), Aniyomi (nguồn APK, vd. DocTruyen5s/MoeTruyen), Kotatsu (nguồn có chữ "(Kotatsu)", vd. ComicK (Kotatsu)) – mỗi loại: chọn-một, Sắp xếp bấm lại đổi ↑/↓, thể loại ✓ → ô đỏ loại trừ, áp dụng có kết quả.
- Windows portable: giải nén `.zip` vào `D:\yh\qa<ver>win` bằng job, mở `YomiHub.exe`; computer use phải xin quyền theo **đường dẫn exe** (`d:\a.i project\yh\qa060win\yomihub.exe`) – tên "YomiHub" trỏ về bản đã cài trong `%LOCALAPPDATA%`. Bản portable dùng chung dữ liệu với bản cài (chỉ thao tác xem/lọc). Nguồn APK trên Windows cần bản `-full.zip` (M-Extension-Server).
- Test `yh_055` Case 1 (giao dịch Isar tranh chấp có hẹn giờ) có thể trượt khi máy quá tải → chạy lại riêng trước khi kết luận lỗi mã.

## 7. Bổ sung 19/11/2026 (0.6.1) – máy ảo
- AVD có sẵn (`%USERPROFILE%\.android\avd`): `OOS_Android6_API23` (x86_64, Android 6.0 – APK android6 x86_64), `YH_Android10_API29`, `YomiHub056_Phone_API34` (x86_64 – dùng cho APK TV x86_64), `YomiHub_TV_API34` (x86 32-bit – KHÔNG cài được APK x86_64), `Medium_Phone_API_37.0`.
- Mẫu job: tắt máy ảo cũ → đặt `ANDROID_SDK_ROOT` = SDK Android Studio → `Start-Process emulator.exe -avd <tên> -no-boot-anim -no-audio -no-snapshot-load -gpu swiftshader_indirect -memory 1536` → chờ `sys.boot_completed=1` → `install -r -g` → mở app → `screencap` → logcat lọc `FATAL|ANR|UnsatisfiedLink`. Mẫu: `jobs/done/f061_avd6_run5.ps1`, `f061_avdtv_run2.ps1`. Bằng chứng: `audit/audit-<ver>/evidence/avd6/`, `avdtv/`.
- Tiêu chí TV: chỉ thư viện Phim & Điện ảnh, thanh bên Thư viện · Cập nhật · Duyệt · Thêm (không Truyện tranh/Tiểu thuyết/Play Books/Booru).

## 8. Bổ sung 25/11/2026 (0.6.5) – bằng chứng phải thật
- **Không nhận ảnh chữ tự dựng** ("[PASSED] …"), không 2 ca dùng chung 1 ảnh (so md5), mỗi ảnh ghi `fg=` (gói/cửa sổ đang ở trước) lúc chụp. Claude mở xem ảnh trước khi nhận ĐẠT.
- **Điện thoại thật của chủ dự án (Note 9)**: kịch bản chạm theo toạ độ đã mở nhầm TikTok/TeamViewer → chỉ Claude kiểm, bằng `jobs/n9lib.ps1` (Fg/IsYomi/TapText theo nhãn uiautomator, dừng nếu gói trước không phải `com.yomihub.app`); không dùng phím Back ở màn gốc; tránh mở thư viện cá nhân. Tác nhân khác chỉ dùng AVD.
- Ca cần trình đọc (Tìm ảnh) làm trên AVD với ảnh thử cục bộ; không bấm tìm thật (không gửi ảnh ra ngoài).
- Windows: bản portable giải nén vào `audit/.../scratch/win_portable/`, chụp đúng cửa sổ chính YomiHub (EnumWindows, không dùng MainWindowHandle của cửa sổ phụ).

## Bổ sung 26/11/2026 (0.6.6)
- AVD `YomiHub_TV_API34` là 32-bit (`x86,armeabi-v7a`) → cài `YomiHub-Android-TV-*-armeabi-v7a.apk`; x86_64 báo `INSTALL_FAILED_NO_MATCHING_ABIS`. AVD `OOS_Android6_API23` là x86_64.
- `flutter test` chạy trên máy Windows: test kiểm chuỗi phụ thuộc `Platform.isWindows` (vd. gợi ý tiện ích không tương thích) phải chọn kỳ vọng theo nền tảng.
- PowerShell trong job: `"... $k: ..."` là lỗi cú pháp (biến có phạm vi) → job thoát ngay EXIT 1 không log; dùng `${k}`.
- Kiểm Windows portable: job phải tự huỷ nếu `YomiHub.exe` đang chạy (chủ dự án đang dùng) trước khi đổi tên `Documents\YomiHub`/`Mangayomi`.
- `TapText` trên Note 9: nhãn ghép dạng `text|content-desc` → regex `(^|\|)Thêm($|\|)`, không dùng `^Thêm$`.
- **0.6.8:** TV Samsung/PC đổi IP theo DHCP – quét LAN cổng 26101 (TcpClient BeginConnect 1..254) trước `sdb connect`; TV đổi sang Developer mode IP mới phải khởi động lại hẳn. `# timeout:` của job tính bằng phút. Note 9 dùng Laban Key (Telex) → tạm `ime set` Samsung Keyboard khi `input text` URL rồi trả lại. Antigravity kiểm TV/A6 trên AVD, Claude kiểm Note 9/Windows; mọi "ĐẠT" của Antigravity Claude mở ảnh kiểm lại. Android 11+ TV không cấp "Truy cập mọi tệp" → kiểm sao lưu khi KHÔNG cấp quyền (appops default).
- **0.7.0 (11/12/2026):**
  - Kiểm đóng app Windows:
    - đo thời gian từ lúc bấm X tới khi PID biến mất (đạt: 0,1–0,2 s);
    - đếm javaw, tor, xray còn lại (đạt: 0);
    - zip portable: đóng bằng `CloseMainWindow()` qua WMI, 1,1 s.
  - Appx không có admin → 0x800B0109 (chứng chỉ gốc). Ghi lại để chủ dự án chạy Install-YomiHub.bat.
  - Phiên bản trong Programs & Features: nhờ chủ dự án xem (registry đọc từ app Claude là bản ảo).
  - Sau khi dựng lại APK cuối, cài đè Note 9 và cold start bằng `cmd package resolve-activity --brief` (activity thật là `com.kodjodevf.mangayomi.MainActivity`).
  - Trước khi đưa bằng chứng lên `tests/`, ghép ảnh thành bảng nhỏ để soát. Ảnh có email tài khoản và video quay cả thư viện riêng → đổi tên PRIVATE_*.

## Bổ sung 15/12/2026 (0.7.3)
- **Windows cài đè bằng computer use:** chạy `Setup.exe` qua job `Start-Process`; xin quyền theo **đường dẫn đầy đủ** exe (`computer_resolve_access` với `d:\...\output\<ver>\yomihub-<ver>-windows-x64-setup.exe`) + `YomiHub` (`%LOCALAPPDATA%\YomiHub\yomihub.exe`). `app_click` "Cài Đặt Ngay" báo "not responding" nhưng vẫn cài (500 tệp ~40 s). Hộp "Cài đặt YomiHub v<ver> thành công!" là cửa sổ riêng (owner = Setup) → bấm OK theo tọa độ. Kiểm phiên bản thật bằng job: `Get-Process` → `MainModule.FileVersion` (vd. `0.7.3+10067`) + `HKCU\...\Uninstall` DisplayVersion + tiến trình `javaw` (MES), `tor`, `xray`.
- **Chụp màn hình Windows làm bằng chứng:** job `System.Windows.Forms.Screen` + `CopyFromScreen` (ảnh có bìa 18+ của thư viện cá nhân → chỉ lưu nội bộ `audit/.../evidence/windows/`).
- **Duyệt ảnh AVD của tác nhân:** luôn ghép bảng (PIL) và mở xem; 0.7.3 lần 1 có 4/8 ảnh sai nhãn (Duyệt thay trình đọc, Thư viện thay Cài đặt/Sao lưu, launcher Android TV thay app). Hai ảnh cùng md5 giữa 2 lần chạy là dấu hiệu chụp lại cùng màn – kiểm kỹ.
- Ca tối thiểu AVD đã dùng: A6 – mở app, Thư viện, trình đọc trang 1/4 → 2/4, Back còn trong app; TV – màn chính chỉ phim, D-pad, Cài đặt, Tạo bản sao lưu (không Booru/Tủ Sách). Tệp CBZ test tự tạo `yh_test_073.cbz` ("YomiHub A6 Test – Page n / 4") dùng được làm nguồn cục bộ.
- `tests/<ver>/` công khai chỉ đưa ảnh AVD (không có thư viện cá nhân); Note 9/Windows ghi bảng kết quả, ảnh giữ nội bộ.

- **Thử app Samsung TV không cần TV (25/12/2026):** dùng Chromium 47 thật (`chromium-browser-snapshots/Linux_x64/352221`) và Node 4.4.3, chạy `tizen/tools/test/tv_e2e.mjs` và `bridge.test.mjs`. Trình duyệt mới không lộ lỗi bố cục và cú pháp của TV 2017. `sources.mjs` đo nguồn với trang thật, thêm `--original <kho tiện ích>` để biết lỗi do bản ES5 hay do chính nguồn. AVPlay và chứng chỉ chỉ thử được trên TV.
- **TV Samsung, thử không cần mạng thật (31/12/2026):** `node tizen/tools/test/mse_parse.mjs` (đọc MP4, HLS), `spare_match.mjs` (đúng tên, đúng tập, đúng tiếng Việt), `source_errors.test.mjs`, `detail_cancel.test.mjs`, `bridge.test.mjs`. Khung trang web dùng để thử trên TV phải nằm ngoài màn hình, vì chủ dự án đang nhìn TV.
- **01/01/2027:** chủ dự án cho đăng lại APK Android TV 0.7.6 (chỉ đổi tên hiển thị) mà không thử máy ảo, **duy nhất lần này**. Các lần sau vẫn phải thử nâng cấp trên máy ảo TV trước khi đăng.
## Bổ sung 01/01/2027 (0.7.7) – ngôn ngữ và phụ đề của phim
- Mỗi lần thử phát, đổi máy chủ hoặc tải phim phải ghi: tên máy chủ, tiếng nghe được, ngôn ngữ phụ đề. Chạy được nhưng sai tiếng hoặc sai phụ đề là KHÔNG ĐẠT.
- Với phim đã tải: ngắt mạng, mở lại, nghe ở giữa phim và xem phụ đề có hiện, có khớp lời không.
- Thử ít nhất một tập có cả Vietsub và thuyết minh hoặc lồng tiếng, và một danh sách HLS có nhiều tiếng.
- **Nguồn 18+ (chủ dự án 01/01/2027):** bản Samsung TV không kiểm các nguồn 18+ (chỉ bỏ khỏi bài thử, không gỡ nguồn). Nền tảng khác chỉ kiểm bằng số liệu tệp, không mở, chụp hay trích khung hình.
- **Thử trên Samsung TV xong phải xoá lịch sử do bài thử tạo ra, giữ nguyên dữ liệu của chủ dự án (02/01/2027).** Sao lưu dữ liệu app của TV về máy trước khi thử và trước khi xoá (không đưa lên GitHub), đối chiếu theo thời gian và tên phim; mục không chắc thì để lại và báo. Xoá xong mở lại app, kiểm lịch sử và thư viện cũ còn đủ.
- **Thử tải HihiSex (02/01/2027):** đa số phim của trang mất đoạn, nên chọn phim trước khi thử. Trong WebView, phát tắt tiếng ở 0, 30, 60 và 90% độ dài, mỗi chỗ hai lần đọc đồng hồ cách nhau 3,5 giây: nhảy quá 2 giây là phim mất đoạn. Phim dưới 35 phút thì vừa máy ảo (1080p khoảng 0,5 MB mỗi giây; lúc ghép cần thêm chỗ bằng cả tệp).
- **Đọc đồng hồ trình phát mà không lưu hình phim:** ở màn hình dọc, chụp rồi chỉ giữ dải điều khiển dưới cùng (phim nằm giữa màn hình). Chờ thanh điều khiển ẩn hẳn (khoảng 6 giây) rồi mới chạm để hiện và tua; chạm lúc nó đang hiện là làm nó ẩn, lần tua không có tác dụng.
- **Danh sách tiện ích chờ cập nhật:** mỗi hàng có hai nút, trái là cập nhật, phải là gỡ. Trên Note 9 nút cập nhật ở x≈1048; bấm nhầm bên phải thì hộp "Gỡ tiện ích" hiện ra, chọn Hủy.
- **Samsung TV, phát thử bằng thẻ `<video>` riêng:** khung hình phải nằm trong màn hình. Đặt ngoài màn hình thì TV báo đã tải đủ nhưng đồng hồ phim đứng yên, dễ kết luận sai là phim hỏng (02/01/2027).
- **Âm lượng khi thử trên Note 9 (chủ dự án xác nhận 01/01/2027 23:23):** thang âm lượng media là 0–15; nấc 1 thực tế là tắt âm, nấc 2 là mức nhỏ nhất còn nghe được. Khi thử luôn đặt nấc 2: `adb shell media volume --stream 3 --set 2`, kiểm lại bằng `--get`. Chỉ đổi âm lượng media, không đổi chuông và báo thức.

### Kinh nghiệm thử trên điện thoại (02/01/2027)
- Biểu tượng đổi trạng thái không có nghĩa là đã tải xong: phải xem tệp và dung lượng.
- Trước khi kết luận lỗi do một nguyên nhân, làm đối chứng đúng cùng máy chủ. "Thử lại" có thể đi máy chủ khác.
- Xem ứng dụng đang treo ở máy chủ nào: đọc `/proc/net/tcp` và `/proc/net/tcp6` theo uid của ứng dụng, so địa chỉ với kết quả phân giải tên.
- Kịch bản chạm phải dừng ngay khi không thấy nhãn, không chạm tiếp theo toạ độ đoán.
- Bàn phím Telex đổi chữ khi gõ qua adb ("doraemon" thành "dỏaemon"): chọn từ không bị đổi.
- Màn hình khoá không mật khẩu: `wm dismiss-keyguard`. Có mật khẩu thì dừng, nhờ chủ máy mở.
- Trước khi tìm lỗi trong ứng dụng, xem **phiên bản tiện ích trên máy** và so với kho: lỗi có thể đã được sửa ở bản mới.
- Độ dài ghi trong danh sách HLS có thể sai. Đếm khung hình và chia cho tốc độ hình thật rồi mới kết luận phim thừa hay thiếu.
- Trang chỉ có trình phát web không chạy trên WebView quá cũ (máy ảo Android 10 gốc là bản 74). Xem phiên bản WebView (`dumpsys webviewupdate`) trước khi kết luận tải hỏng.

### Kinh nghiệm thử trên TV (02/01/2027)
- **Gắn công cụ gỡ lỗi có thể làm sai kết quả trên TV cũ.** Trang AVSub nạp mãi không xong khi có kết nối gỡ lỗi, nhưng xong trong 9 giây khi không có. Cách đo đúng: cho ứng dụng tự ghi trạng thái vào một biến mỗi 2–3 giây, ngắt kết nối, rồi quay lại đọc.
- Trình duyệt cũ (Tizen 3.0 là Chromium 47, WebView dưới khoảng 106) chặn yêu cầu `Range` sang máy chủ khác, nên trình phát của trang không có hình. Danh sách phim của trang vẫn dùng được: đưa qua cầu nối rồi cho trình phát của TV mở.
- Máy chủ giấu phim sau một ảnh nhỏ (`#EXT-X-BYTERANGE:…@128`): khi thử đoạn đầu phải đọc từ đúng vị trí đó. Đọc từ byte 0 sẽ gặp ảnh và loại nhầm phim.
- Mỗi máy chủ trong danh sách phải có mã riêng. Hai máy chủ cùng mã `web0` làm TV tưởng đã thử rồi và bỏ qua.
- Khung hệ thống như WebView nằm trong giao diện được co giãn có thể bị cắt: phải bỏ co giãn quanh khung đó.
- Phím lùi trên Android TV phải thử cả lúc phim đang chạy lẫn lúc dừng.
- **Dọn lịch sử thử ngay sau mỗi bài, đừng để cuối buổi:** TV có thể tắt bất cứ lúc nào.
- Không chạy đóng gói TV cùng lúc với bản dựng Android: ổ D: quá tải, cả hai chậm hẳn và git của bản tự lưu bị quá giờ.

## Bổ sung 02/01/2027 – thử gói cuối 0.7.7
- **Chép APK sang ổ C: rồi mới cài lên máy ảo.** Ổ D: chậm, cài thẳng từ đó dễ quá giờ. Chỉ chạy một máy ảo một lúc (RAM 15,8 GB).
- **Nâng cấp thật đáng tin hơn cài mới:** giữ sẵn máy ảo Android 6 có bản trước và dữ liệu mẫu để thử cài đè, nhất là khi đổi phiên bản Isar.
- **WebView cũ là một ca thử riêng:** Android 10 gốc có WebView 74, phim web không phát được. Điều cần kiểm là câu báo và nút "Xem trang gốc", không phải phim có chạy.
- **Thử Setup.exe mà không đụng bản đang cài:** chép thư mục cài ra chỗ khác, chạy `/quiet /nodesktop /nostartmenu /D=<thư mục>`; xuất khoá `Uninstall\YomiHub` trước, nhập lại sau.
- **Samsung TV treo khi cài:** ứng dụng đang mở ở chế độ gỡ lỗi. Dừng lệnh, tắt bằng `was_kill`, kết nối lại rồi cài: 14 giây.
- **Tua phim phải thử nhiều mốc.** HotPhim trên Samsung TV chỉ lỗi quanh giây 900, các mốc 100, 500, 1300, 2000, 3000 đều đúng.
- Thanh điều khiển của trình phát tự ẩn sau vài giây: bấm hiện và chạm nút phải nằm trong cùng một lệnh adb.
