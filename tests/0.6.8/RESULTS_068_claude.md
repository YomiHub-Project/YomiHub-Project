# Kết quả kiểm thử 0.6.8 – phần Claude (Note 9 + Windows 11) – 06/12/2026
Bằng chứng: `audit/audit-0.6.8/evidence/note9/`, `evidence/windows/`. Tệp `PRIVATE_*` có bìa/tên 18+, URL riêng hoặc log thô → KHÔNG đưa lên GitHub. Chi tiết: `audit/audit-0.6.8/notes/FINDINGS_DEVICE_068.md`.
Gói kiểm: bản dựng 06/12 00:16–09:23 (trước các sửa TV/UA/tên plugin).

| Ca | Kết quả | Bằng chứng | Ghi chú |
|---|---|---|---|
| TC068_N9_01 | ĐẠT | n9_01_dumpsys_pkg.txt, n9_01_splash.mp4, n9_01_gfx_first_frame.txt | 0.6.8/2062 arm64, cold start 6,8 s, log "YH 0.6.8 (2062)", 0 crash; khung đầu Thư viện 2100 ms (khung chậm còn) |
| TC068_N9_02 | ĐẠT | n9_02a/a2/b/c | 7 plugin, tải Bộ lọc → "Đã cài 0.6.8 • mới nhất", lối vào Yomi-VPN đúng; lỗi tên plugin đã sửa |
| TC068_N9_03 | ĐẠT | n9_03a/b/c | công tắc DevTools mặc định bật, tắt/bật được, FingerprintJS2 tải bình thường; UA cũ 0.6.1 đã sửa |
| TC068_N9_04 | ĐẠT một phần | dumpsys appwidget | YomiWidget đăng ký (250x110dp); chưa kéo ra màn hình chính (không đổi màn hình chính của chủ máy) |
| TC068_N9_05 | ĐẠT | n9_05a–d | 6 icon, OneDrive/Dropbox/TeraBox mở sheet 2 tuỳ chọn, Google Drive đã kết nối |
| TC068_N9_06 | CHƯA CHẠY | – | cần video sạch bản quyền trong thư viện |
| TC068_N9_07 | ĐẠT | n9_07a–j | 96 NXB, tìm PB-03, tác giả, lọc tác giả, nhận diện bìa URL; đã xoá bộ thử |
| TC068_N9_08 | ĐẠT một phần | n9_08a | hộp thoại 4 chế độ; chưa lật trong trình đọc (cần chương sạch) |
| TC068_N9_09 | ĐẠT | n9_09a–e | 5 chuẩn, EAN-13 = 5901234123457, lỗi tiếng Việt, PNG 9112 B |
| TC068_N9_10 | ĐẠT | n9_10b | xoay ngang + bàn phím: đủ nút, 0 RenderFlex |
| TC068_N9_11 | ĐẠT | (log thô PRIVATE) | mất mạng: ERROR 0 / WARNING 19; thử lại 30 s |
| TC068_WIN_01 | ĐẠT | win_01_static_check.txt | 16/16 SHA-256, đủ MES + javaw trong zip & appx |
| TC068_WIN_02 | ĐẠT | win_02_mes_capabilities.txt | /capabilities HTTP 200, mangayomiMihonBridge |
| TC068_WIN_03 | ĐẠT | win_03b_setup_about_068.png (+PRIVATE portable) | Setup 0.6.5→0.6.8+62 thành công, portable chạy |
| TC068_WIN_04 | BỊ CHẶN | – | cần bản mới hơn 0.6.8 trên GitHub để thử tự đóng khi cập nhật |
| TC068_WIN_05 | ĐẠT | win_05a, win_05b | plugin VPN cài 0.6.8 SHA-256 khớp; TeraBox 2 tuỳ chọn |
| TC068_WIN_06 | CHƯA CHẠY | – | cần nội dung sạch |
| TC068_WIN_07 | ĐẠT | win_07a, win_07b | EAN-13 5901234123457; "Chọn nhà xuất bản (96 NXB)" |
| TC068_WIN_08 | ĐẠT | PRIVATE_win_08a | 2 công tắc bật trong WebView2 |
| TC068_WIN_09 | ĐẠT có ghi chú | (log) | phiên 0.6.8: ERROR 1 = "Xray không khởi động được" (đã có từ bản cũ, 3 lần trong lịch sử), 404 kho cũ = WARNING 1 lần/phiên; sao lưu tự động về thư mục mặc định khi đường dẫn Android |
