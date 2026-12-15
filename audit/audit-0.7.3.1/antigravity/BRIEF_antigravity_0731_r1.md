# BRIEF Google Antigravity – YomiHub 0.7.3.1 – lượt r1 (Claude, 15/12/2026 15:55)

Đọc trước: `A.I Brain - Second Brain/` 00→13, `TECHNICAL_UPDATE_NOTES.md` mục "0.7.3.1".
KHÔNG commit/push, KHÔNG mở `secrets/`, KHÔNG nhập mật khẩu/mã. Ghi mọi kết quả vào `audit/audit-0.7.3.1/antigravity/`.

## Việc A1 (làm ngay) – Kiểm logo
So các tệp do `scripts/media/make_icons_0731.py` sinh ra (xem `audit/audit-0.7.3.1/logo/LOGO_REPORT_0731.md`, `preview_0731.png`, `preview_0731b.png`) với 2 ảnh gốc `D:\A.I Project\GitHub\Yomi-Logo\Yomi-Icon\PNG\YomiHub.png`, `...\ICO\YomiHub_result.ico` và sheet kích thước (`logo_sizes`: Android 92 %, Appx 44 95 %, 50 96 %, 150/310 76 %, ICO 16/20/24/32 BMP + 40/48/64/96/128/256 PNG). Báo tệp nào sai cỡ/tỉ lệ/mất nền trắng → `A1/LOGO_CHECK_0731.md`.

## Việc A2 (khi `output\0.7.3.1\` có APK – Claude sẽ nhắn "GO A2") – Thử trên AVD
AVD Android 6 (API 23) + AVD Android TV (như r3 0.7.3, script `scripts/test/avd_test_073.ps1` làm mẫu):
1. Icon launcher: tấm trắng bo góc + huy hiệu, không cắt méo (cả adaptive trên API 26+ nếu có AVD).
2. Điện thoại, giao diện Mới: thanh dưới có "Hoạt động" ngay sau Thư viện, KHÔNG còn nút Thông báo riêng; trong Hoạt động có tab Thông báo · Cập nhật · Lịch sử.
3. Duyệt → một tiện ích (ví dụ YouTube/tiện ích phim): trang mẫu có nút ⚙ Cài đặt, 🌐 Mở trong trình duyệt, chip "Short" (tiện ích có Short Video); bấm ⚙ mở trang cài đặt tiện ích.
4. TV: thanh bên vẫn có nút Thông báo riêng, không lỗi tiêu điểm.
Ảnh chụp `A2/*.png` (không bìa 18+), kết quả `A2/KET_QUA_A2_0731.md`, xong ghi `DONE_0731_r1.txt`.
