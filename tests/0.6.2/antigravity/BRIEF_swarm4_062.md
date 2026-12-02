# [Claude (Anthropic) điều phối thay mặt Kiệt] – YomiHub 0.6.2 – /swarm 4 (giao 20/11 00:30)

Gốc: `D:\A.I Project\A.I Project - YomiHub Project\YomiHub-Project`. Đọc trước: Second Brain 05 (mục 2, 5, 6) và `TECHNICAL_UPDATE_NOTES.md` mục "19/11/2026 — YomiHub 0.6.2" (dòng 3729 → cuối).

## Quy tắc cứng
- KHÔNG sửa `overlay\`, `jobs\`, `scripts\`, `src\`, `D:\yh\`, `README.md`, `docs\`; KHÔNG chạy flutter/dart/gradle (dây chuyền dựng đang chạy); KHÔNG commit/push.
- KHÔNG `ls -R` / `Get-ChildItem -Recurse` trên `D:\A.I Project`, `D:\yh`, `src\`.
- KHÔNG cài/gỡ app, KHÔNG xóa dữ liệu app, KHÔNG đăng nhập tài khoản, KHÔNG bấm hộp thoại tài khoản Google/hệ thống. Nếu buộc phải cài tiện ích để kiểm thì ghi rõ vào NOTES.
- Chỉ ghi vào `audit\audit-0.6.2\antigravity\staging\swarm4\`, `audit\audit-0.6.2\evidence\note9_swarm4\` và `NOTES_swarm4_<tác tử>.md` (1 dòng/bước, có giờ). Ghi "XONG <giờ>" khi xong.
- Ưu tiên nguồn KHÔNG 18+ khi chụp ảnh.

## @device_tester – kiểm thử APK 0.6.2 (đã cài sẵn) trên Samsung Galaxy Note 9 qua adb
Thiết bị: Note 9 đang cắm máy (serial xem `jobs\q062_dev.ps1`, chỉ ĐỌC tệp này). Claude KHÔNG dùng Note 9 trong lúc này.
Chụp: `cmd /c "adb -s <serial> exec-out screencap -p > <tệp>.png"`; dump: `adb shell uiautomator dump` rồi `pull`. Trước mỗi chuỗi chạm: chụp/dump kiểm tra đúng màn hình.
Mỗi kịch bản ≥ 1 PNG trong `evidence\note9_swarm4\` (tên `NN_<kịch bản>.png`), ghi kết quả ĐẠT/TRƯỢT + lý do. KHÔNG dừng trước khi làm đủ 7 kịch bản (kịch bản nào không làm được thì ghi rõ vì sao).
1. Khởi động: Thêm › Giới thiệu hiện 0.6.2 (2055).
2. Cài đặt › Giao diện: chọn "YomiHub New Version" → chụp Thư viện (thanh điều hướng nổi, thẻ bìa mới); chọn lại "YomiHub Old Version" → chụp.
3. Bộ lọc mới (New Filter): Duyệt › một nguồn kiểu Mangayomi (vd. MangaDex) › Lọc → chụp sheet (4 nút Đặt Lại / Nạp Bộ Lọc / Đánh Dấu / Bộ Lọc, các ô Sắp Xếp/Tình Trạng/Thể Loại…); tick 1 thể loại → Bộ Lọc → có kết quả → chụp.
4. Hồi quy lỗi văng bool→double: một nguồn APK (Mihon/Keiyoushi) có nhóm Thể loại ≥ 15 mục (vd. MoeTruyen, DocTruyen5s, CuuTruyen – nguồn nào đã cài). Mở Lọc → mở/gập nhóm 3 lần → chạm ô tìm trong nhóm, gõ 2 chữ → gập/mở lại → đổi kiểu bộ lọc (Cài đặt › Giao diện › kiểu bộ lọc cũ/mới) rồi lặp lại. Tiêu chí ĐẠT: app không văng, log không có "is not a subtype of type 'double?'" và "Null check operator".
5. Nguồn Kotatsu: "ComicK (Kotatsu)" (đã cài ở 0.6.0) hoặc nguồn "(Kotatsu)" khác → mở 1 truyện → mở 1 chương → ảnh trang hiện → chụp.
6. Short Video: mở mục Short Video, lướt 3 video → chụp; Sao lưu & Đồng bộ › Google Drive có 2 tùy chọn (đăng nhập Google / Client ID) → chụp (KHÔNG đăng nhập).
7. Nhật ký: `adb pull /sdcard/YomiHub/logs.txt` → `evidence\note9_swarm4\logs_swarm4.txt`; từ dòng "Logger initialized" đầu tiên của 0.6.2 trở đi: mọi dòng đều có nhãn `[YH 0.6.2 (2055)` (đếm số dòng thiếu nhãn); liệt kê mọi dòng ERROR (bỏ cảnh báo ảnh CDN lặp) vào `staging\swarm4\DEVICE_TEST_062.md`.
Ra: `staging\swarm4\DEVICE_TEST_062.md` – bảng 7 kịch bản | ĐẠT/TRƯỢT | ảnh | ghi chú.

## @log_analyst – đối chiếu log người dùng với bản sửa 0.6.x
Đầu vào: `audit\audit-0.6.2\input\logs_11.txt` (log 16–19/11, bản 0.5.7 → 0.6.1; KHÔNG chép link chứa token/chữ ký ra ngoài – rút gọn URL tới tên miền).
Ra: `staging\swarm4\LOG_COVERAGE_062.md` – mỗi LOẠI lỗi/cảnh báo 1 hàng: loại | dòng mẫu (số dòng) | số lần | bản cuối còn gặp | Trạng thái (Đã sửa ở 0.6.x – dẫn mục TECHNICAL_UPDATE_NOTES / Do trang nguồn (404, 52x, DNS, nhà mạng chặn) – không sửa trong app / Còn mở – cần sửa) | bằng chứng mã (tệp:dòng trong `overlay\` – grep thật). Nhóm tối thiểu: ảnh CDN 403/timeout, Tor/cầu nối, kiểm tra cập nhật DNS, tiện ích "cần thư viện mới hơn" (android6), Isar unsendable, Cloudflare cf_clearance/WebView, Kotatsu 127.0.0.1, Health Connect, bool→double + Null check, bộ lọc không tải, tải chương thất bại, Google Drive extension "Collection contains no element", FikFap/Xvideos/Rule34 404, AVSub/Phimmoi tls handshake eof, Anime47 404 API, treo UI/khung hình chậm, thiếu bộ nhớ. Cuối tệp: danh sách "Còn mở – cần sửa" xếp theo ưu tiên, mỗi mục đề xuất hướng sửa 1–2 câu.

## @reviewer
Mở từng PNG của @device_tester (kích thước > 0, đúng màn hình mô tả), đối chiếu 10 dẫn chứng ngẫu nhiên của @log_analyst; ghi `staging\swarm4\REVIEW_swarm4.md`; "XONG <giờ>".
