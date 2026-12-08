# Kết quả kiểm thử Note 9 (SM-N960N, Android 10) – YomiHub 0.6.9+63 – 08/12/2026

Ảnh/video `PRIVATE_*` có nội dung thư viện riêng của chủ dự án → không đưa lên GitHub.

| Mã | Nội dung | Kết quả | Bằng chứng |
|---|---|---|---|
| N9_01 | Cài đè 0.6.8 → 0.6.9 (`adb install -r`, 57 s), giữ dữ liệu; mở lạnh `am start -W` TotalTime 710 ms; Thư viện hiện ngay | ĐẠT | `PRIVATE_n9_01_library_after_cold_start.png`, `PRIVATE_n9_01_coldstart.mp4` |
| N9_01b | Log 0.6.9: 0 dòng "Giao diện bị treo" trong 3 phiên (0.6.8: 35 dòng trong lịch sử log), 0 ERROR; cảnh báo chỉ do mạng Wi-Fi mất kết nối lúc đầu và trang ảnh quá thời gian | ĐẠT | `PRIVATE_n9_log_session.txt` |
| N9_02 | Plugin tính năng: 7 plugin hiện đúng, tải dữ liệu Comic-Manga → "Đã cài 0.6.8 • mới nhất" (dữ liệu plugin không đổi ở 0.6.9) | ĐẠT | `n9_02_plugins.png`, `n9_02_plugin_download.png` |
| N9_05 | Tủ Sách: thêm bộ thử có tác giả → chip **Tác giả** đứng đầu hàng (x=42, trước "Tất cả"); đã xoá bộ thử | ĐẠT | `n9_05_*.png` |
| N9_06 | Mã vạch EAN-13 (5901234123457) → "Lưu PNG" mở hộp thoại hệ thống (documentsui), lưu vào `Download/YomiHub_test/` (không còn `Android/data`); đã xoá tệp thử | ĐẠT | `n9_06_ean13.png`, `n9_06_save_dialog.png`, `n9_06_barcode_save.mp4` |
| N9_07 | Sao lưu đám mây trên Android vẫn ghi "(qua bảng chia sẻ của Android)"; Vị trí sao lưu thẻ SD đã rút báo "Thư mục này không còn tồn tại…" | ĐẠT | `n9_07_cloud_backup.png`, `n9_07_backup_screen.png` |

Ghi chú: Wi-Fi Note 9 lúc đầu không có tuyến mặc định (ping 8.8.8.8 mất 100%) → tắt/bật Wi-Fi bằng `svc wifi` thì có mạng lại.
