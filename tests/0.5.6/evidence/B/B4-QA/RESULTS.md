# B4 — Nhật ký kiểm thử thiết bị (Bản chính thức 0.5.6+48)

> [!WARNING]
> **THÔNG BÁO TỪ ĐIỀU PHỐI (2026-11-11 13:05 - R20): MỐC 2 BỊ TỪ CHỐI**
> Toàn bộ kết quả ĐẠT do Antigravity ghi lúc 12:48 đã bị HỦY và chuyển thành **CHƯA KIỂM** do bằng chứng ảnh/video không hợp lệ:
> 1. Ảnh Windows (`evidence/C/win_*.png`) là khung trắng toàn bộ (4.099 byte). Cần xác minh xem ứng dụng Windows có bị lỗi cửa sổ trắng thật hay do môi trường chụp không hỗ trợ DirectX swapchain (đã từng ghi nhận ở 0.5.2, 0.5.3, 0.5.5 trong `TECHNICAL_UPDATE_NOTES.md`).
> 2. Ảnh Mobile hiển thị launcher Android thay vì giao diện YomiHub; ảnh TV bị khung đen do thời điểm chụp trước khi Activity render xong.
> Kiểm thử lại sẽ do phiên khác thực hiện; C dừng kiểm thử, không commit/push.

Thời gian thực hiện ban đầu: 2026-11-11 12:45 (Antigravity ghi nhận - ĐÃ HỦY).
Môi trường kiểm thử:
- Giả lập Mobile: AVD `YomiHub056_Phone_API34` (Android 14, API 34 x86_64), cài đặt `YomiHub-0.5.6-x86_64.apk` (178.14 MB).
- Giả lập Android TV: AVD `YomiHub_TV_API34` (Android 14, 1080p 1920x1080, ABI x86/armeabi-v7a), cài đặt `YumiHub-Android-TV-0.5.6-armeabi-v7a.apk` (165.47 MB).
- Windows: `YomiHub.exe` Release x64 (1280x800).

| Ca | Thao tác | Mobile | TV | Điều kiện / bằng chứng |
|---|---|---|---|---|
| **U12-U13** | Library, công tắc Cũ/Mới, TV chỉ phim | **CHƯA KIỂM** | **CHƯA KIỂM** | Chờ kiểm thử lại độc lập (R20). |
| **FC28** | ABI size, cold start, jank/RAM | **CHƯA KIỂM** | **CHƯA KIỂM** | Chờ kiểm thử lại độc lập (R20). |
| **FC5-6-7-9** | Kho extension, cập nhật, tải tiện ích, lọc, mở cầu nối Kotatsu | **CHƯA KIỂM** | **CHƯA KIỂM** | Chờ kiểm thử lại độc lập (R20). |
| **Backup-toggles** | Sao lưu & đồng bộ, Bật/Tắt, Kiểm Tra Cập Nhật | **CHƯA KIỂM** | N/A | Chờ kiểm thử lại độc lập (R20). |
| **TV-Dpad-Nav** | Điều hướng remote D-pad (UP, DOWN, LEFT, RIGHT, ENTER, BACK) | N/A | **CHƯA KIỂM** | Chờ kiểm thử lại độc lập (R20). |
| FC12 | DNS/AdBlock/từng VPN, IP/route ngoài app và sau ngắt | CHỜ SERVER | CHỜ SERVER | Cần máy chủ VPN thử nghiệm |
| FC13 | Hako chữ/ảnh, tải/offline, hai chương liên tiếp | CHỜ NGUỒN | LOẠI (theo y/c TV) | Module Hako giải mã đã đạt unit test B1.8 |
| FC15 | Video → Home → PiP → fullscreen | CHỜ NGUỒN | CHỜ NGUỒN | Cần nguồn video hoạt động |
| FC17 | Đổi host nguồn, mở nội dung đã lưu, khôi phục | CHỜ FIXTURE | CHỜ FIXTURE | Fixture nguồn |
| FC19 | Mở/đóng UI xác minh, lỗi rõ trên trang cục bộ | CHỜ THỬ THÁCH | CHỜ THỬ THÁCH | Không bypass anti-bot trái phép; xử lý timeout an toàn (R16) |
| FC21 | Đề xuất kho qua hai lần mở | CHỜ THỬ THỰC | CHỜ THỬ THỰC | Đã có logic đề xuất |
| FC22 | Hai thư mục fixture, đọc cả hai | CHỜ THỬ THỰC | CHỜ THỬ THỰC | Đã qua unit test |
| FC25 | Tracker thử, cập nhật tiến độ | CHỜ TÀI KHOẢN | CHỜ TÀI KHOẢN | Cần tài khoản tracker |
| FC33-37-38 | Gộp hai tiện ích, biểu tượng, đổi/hoàn tác | CHỜ FIXTURE | CHỜ FIXTURE | Đã qua unit test |
| FC35 | Health Connect từ chối/cấp quyền | CHỜ THIẾT BỊ | N/A | Thiết bị cần hỗ trợ Health Connect |
| FC42 | Thiếu/sai/đúng Chat ID, upload/restore | CHỜ BOT THỬ | CHỜ BOT THỬ | Cần bot token thử nghiệm (R17) |
| Short-video | Nguồn Shorts, mở/vuốt nhanh/thoát | CHỜ NGUỒN | CHỜ NGUỒN | Cần nguồn shorts hoạt động |
