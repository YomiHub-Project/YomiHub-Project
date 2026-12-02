# Google Antigravity — Phần D, đợt 1 (0.6.7) — đọc `audit/audit-0.6.7/coordination/BRIEF_COMMON_067.md` trước

Tác tử gợi ý: @tizen_researcher, @tizen_builder, @repo_checker, @test_planner, @verifier. Chỉ ghi vào `audit/audit-0.6.7/antigravity/`.

## D1. @tizen_researcher → `antigravity/TIZEN_PLAN_067.md` (ƯU TIÊN SỐ 1)
Mục tiêu: YomiHub cho Samsung Smart TV chạy Tizen, **đời 2018 trở đi**, chỉ có Phim & Điện ảnh (như APK "YumiHub Android TV", cờ `IS_TV_BUILD`).
Cần trả lời có nguồn (link tài liệu chính thức Samsung/Tizen/flutter-tizen, ghi ngày truy cập):
1. Bảng đời TV ↔ phiên bản Tizen (2018 = 4.0, 2019 = 5.0, 2020 = 5.5, 2021 = 6.0, 2022 = 6.5, 2023 = 7.0, 2024+ = 8.0…) – kiểm lại, không đoán.
2. flutter-tizen (github.com/flutter-tizen/flutter-tizen) hỗ trợ TV từ bản Tizen nào; phiên bản Flutter tương ứng so với Flutter 3.47.6 của dự án.
3. Rà `overlay/pubspec.yaml`: mỗi gói (isar, rhttp/flutter_rust_bridge, media_kit/mpv, flutter_inappwebview, hive, path_provider, file_picker, permission_handler, workmanager, …) có bản Tizen không (`flutter-tizen/plugins`); gói nào phải thay/tắt trên Tizen.
4. Hai phương án, ưu/nhược + công sức: (a) flutter-tizen dựng `.tpk` từ chính mã YomiHub (chỉ được TV mới); (b) **Tizen Web App `.wgt`** (HTML/JS, chạy được cả TV 2018–2019 Tizen 4.0/5.0): trình phát AVPlay/HTML5 video, điều khiển remote (phím mũi tên/OK/Back/Play), đọc thư viện & lịch sử từ bản sao lưu YomiHub (`.backup` JSON nén) hoặc qua máy chủ trong mạng (ApkBridge/M-Extension-Server).
5. Đề xuất cuối: dùng phương án nào cho TV 2018+, cái gì làm được ngay trong 0.6.7, cái gì để 0.6.8.
6. Công cụ cần cài trên máy Windows (Tizen Studio CLI, TV Extension, Certificate Manager, emulator TV) – ghi đường tải chính thức, dung lượng; KHÔNG tự cài, KHÔNG tạo chứng chỉ (chứng chỉ Samsung cần tài khoản của chủ dự án).

## D2. @tizen_builder → `antigravity/tizen/` (sau khi D1 có đề xuất)
Nếu D1 chọn phương án (b) hoặc cả hai: dựng **khung Tizen Web App** chạy được trên trình duyệt máy tính (mô phỏng phím remote bằng bàn phím): `config.xml` (Tizen 4.0 tương thích, privilege tối thiểu, `tizen:profile name="tv"`), `index.html`, `js/`, `css/`; màn chờ 5 s logo tròn (`overlay/assets/app_icons/icon-red.png`), thanh bên Thư viện · Cập nhật · Duyệt · Thêm, lưới Phim & Điện ảnh, trang chi tiết, trình phát HTML5 có nhớ vị trí xem (localStorage), nhập thư viện từ tệp sao lưu YomiHub (đọc định dạng trong `overlay/lib/yomihub/backup/`). Chỉ ES5/ES2015 (Chromium 56 của Tizen 4.0) – không dùng tính năng JS mới hơn. Kèm `README_tizen.md` (cách đóng gói `.wgt` bằng `tizen package -t wgt`, cách cài lên TV bằng Developer Mode). Kiểm bằng Chrome/Edge headless + ảnh chụp thật (không ảnh chữ tự dựng).

## D3. @repo_checker → `antigravity/REPO_COMPAT_067.md`
14 URL sheet "Extension Repo" + 13 trang sheet "Website Scan - Extension Repo" (`audit/audit-0.6.7/input/Project_YomiHub_masked.txt`): HTTP, định dạng, số tiện ích (đếm thật), so với `audit/audit-0.6.6/antigravity/REPO_COMPAT_066.md` (mới chết/mới sống). Thêm kho `YomiHub-Project/YomiHub-Extension-Repo` (tên mới) và kiểm URL mặc định trong app (`git grep -n "Extension-Repo" overlay/lib`) có trỏ đúng tên mới không.

## D4. @test_planner → `antigravity/DEVICE_TEST_PLAN_067.md`
Kịch bản kiểm ổn định (bước – kết quả mong đợi – ảnh cần chụp) cho: AVD TV `YomiHub_TV_API34` (APK armeabi-v7a), AVD `OOS_Android6_API23`, Windows portable/Setup/appx, bản Tizen (trình duyệt + emulator nếu có). CHỈ lập kế hoạch – KHÔNG chạy adb/AVD/thiết bị cho tới khi có `antigravity/GO_DEVICE_067.txt`.

Tiến độ `antigravity/NOTES_067.md` 5 phút/lần; xong `antigravity/DONE_067_r1.txt`.
