# Tiến độ YomiHub 0.7.2 – lưu 14/12/2026 17:15

## Đã xong
- Mã: nút Thông báo (chuông, sau Thư viện) + chặn thông báo đè; logo phương án A (96 tệp); Mẫu Thư Viện / Mẫu Extension (mặc định + công tắc); trình phát (thử lại proxy cục bộ, khung lỗi, MP4 qua DoH); Issue #3 mục 2; hộp danh sách chương đọc trạng thái mới (việc tồn 0.7.1); i18n 26 khoá × 66 tệp.
- Antigravity: r1 (I, L, T) + r2 (7 bản vá R, Tizen, i18n, changelog) đã áp; r3 (rà mã 0 Cao, sheet cuối, thống kê) XONG 17:12 – chờ Claude đọc.
- Kiểm c1–c8 đạt (analyze 0 lỗi, 19 tệp test 0.7.2). Changelog chốt: `audit/audit-0.7.2/release/YomiHub-0.7.2-changelog.md`.

## Đang làm
- Dây chuyền `run_072_main.ps1` lần 1 (17:03) dừng ở bước test: 9 ca test cũ hỏng do thay đổi có chủ ý (chuông trong thanh điều hướng – yh_056_a; Shorts gọi apply với `resolved.resource` – yh_053) và 1 hồi quy L/01 (`YomiBackupExtras.collect` cần Isar – yh_058). Đã sửa: test 053/056_a, `yomi_backup_extras.dart` try/catch, `buildMainNav` khi không có Thư viện đặt chuông ở vị trí 2.
- Kiểm c9: 053 đạt; 056_a còn 2 ca (A2/U12) cần sửa kỳ vọng; 058, notify đang chạy.

## Tiếp theo
1. Sửa 2 ca 056_a → chạy lại dây chuyền đủ bước.
2. Kiểm thiết bị: Note 9, AVD Android 6, AVD TV, Windows (Setup/portable/appx), Tizen nếu TV bật; VPN ngoài app; ảnh + video.
3. Phát hành v0.7.2 (Release, README có link, tests/test app), xoá tệp kiểm thử + bản cũ sau khi GitHub đủ; cập nhật Second Brain; thống kê.
