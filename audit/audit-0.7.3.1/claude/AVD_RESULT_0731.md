# AVD 0.7.3.1 – Claude (Antigravity hết credits)
Kịch bản `scripts/test/avd_d2_0731.ps1` (sao từ `audit/audit-0.7.3/antigravity/D2/run_d2_073.ps1`), cờ `claude/GO_DEVICE_0731.txt`, chỉ serial `emulator-*`.

| # | Bản | Ca | Kết quả | Bằng chứng |
|---|---|---|---|---|
| TV1 | lần 4 (17:41) | YumiHub Android TV armeabi-v7a 11068 trên YomiHub_TV_API34: thanh bên Thư viện·Thông báo·Cập nhật·Duyệt·Thêm, không có Truyện/Tiểu thuyết/Play Books/Booru; Cài đặt, Tạo sao lưu không có Booru; logcat 0 lỗi | ĐẠT – nhưng Claude thấy logo thanh bên là glyph tô màu + viền lạ → sửa logo trong app | D2/runs/20261215_174145 |
| TV2 | lần 6 (19:05) | Như TV1; logo thanh bên = ảnh gốc có tấm trắng, hết viền | ĐẠT | D2/runs/20261215_190455/avdtv_api34/TV_02_nav_clean.png |
| A6 | lần 6 (a6build 19:42–20:21, AAR yh23 dựng lại) | OOS_Android6_API23: `YomiHub-0.7.3.1-android6-x86_64.apk` 14068 cài OK; Thư viện không còn nút "Bộ lọc"; trình đọc TestMangaA6 1/4 → 2/4, Back về Thư viện; logcat 0 lỗi nghiêm trọng, 0 dòng NoClassDefFound/VerifyError/UnsatisfiedLink. Bố cục giao diện Cũ: Thông báo + Cập nhật tách (đúng thiết kế – gộp Hoạt động chỉ ở giao diện Mới). Lần 1 (20:30) AVD khởi động quá 240 s khi máy đang test → tăng chờ lên 600 s | ĐẠT (VPN WireGuard/Tor chưa chạy thử trên AVD – cần cấu hình máy chủ; lớp vá kiểm bằng javap) | D2/runs/20261215_203618/avd6_mobile |
