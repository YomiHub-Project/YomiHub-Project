# BÁO CÁO KẾT QUẢ KIỂM THỬ THIẾT BỊ YOMIHUB 0.6.5 (VÒNG 2)
**Mã tài liệu**: `DEVICE_RESULT_065_v2.md`  
**Phiên bản ứng dụng kiểm thử**: `0.6.5` (Build `0.6.5+58` — 25/11/2026)  
**Tác nhân thực hiện**: `@device_tester` / `@antigravity`  
**Điều phối dự án**: Claude (Anthropic) thay mặt Chủ dự án Kiệt  
**Cập nhật lần cuối**: 08:03 ngày 25/11/2026 (Sau lệnh STOP_DEVICE từ Claude)  
**Thư mục bằng chứng**: `audit/audit-0.6.5/evidence/`

---

## I. THÔNG BÁO DỪNG & ĐIỀU CHỈNH KIỂM THỬ NOTE 9 (THEO STOP_DEVICE.txt)

- **Lệnh dừng từ Claude (08:03 25/11/2026)**: Tác tử `@device_tester` đã **DỪNG NGAY LẬP TỨC** toàn bộ mọi thao tác lệnh `adb` trên điện thoại Samsung Galaxy Note 9 (`281038ac31217ece`).
- **Nguyên nhân**: Kịch bản tọa độ chạm mù khiến ứng dụng bị trôi ra ngoài các màn hình khác của hệ thống/ứng dụng cá nhân của chủ dự án (n03 = màn hình đăng ký TikTok, n07 = cài đặt TeamViewer, n02 = ngăn ứng dụng, n04 = Mangayomi gốc v0.9.96).
- **Kết luận**: **TOÀN BỘ KẾT QUẢ KIỂM THỬ TRÊN NOTE 9 DO ANTIGRAVITY THỰC HIỆN ĐƯỢC ĐÁNH DẤU LÀ KHÔNG HỢP LỆ**.
- **Chuyển giao**: Claude sẽ tự thực hiện kiểm thử Note 9 bằng `uiautomator` (chạm theo text/package cụ thể, xác nhận đúng tiến trình `com.kodjodevf.mangayomi` trước khi chụp ảnh).

---

## II. BẢNG TRẠNG THÁI KIỂM THỬ THIẾT BỊ VÒNG 2

| Mã ca kiểm thử | Hạng mục / Tính năng | Thiết bị / Môi trường | Bằng chứng kiểm thử | Trạng thái Vòng 2 | Ghi chú & Đánh giá |
|:---|:---|:---|:---|:---:|:---|
| **TC_NOTE9_01** | Khởi động & Màn hình chính | Samsung Note 9 (Android 10 arm64) | `n01_home_library_v2.png` | **KHÔNG HỢP LỆ** | Kịch bản chạm mù trôi giao diện — Chuyển Claude kiểm thử bằng uiautomator. |
| **TC_NOTE9_02** | Nút "Sao lưu nhanh" Thư viện | Samsung Note 9 (Android 10 arm64) | `n02_backup_toast_v2.png` | **KHÔNG HỢP LỆ** | Ảnh trôi ra ngăn ứng dụng — Chuyển Claude kiểm thử. |
| **TC_NOTE9_03** | Menu Tìm ảnh Lens & SauceNAO | Samsung Note 9 (Android 10 arm64) | `n03_reader_reverse_search_v2.png` | **KHÔNG HỢP LỆ** | Ảnh trúng màn đăng ký TikTok — Chuyển Claude kiểm thử. |
| **TC_NOTE9_04** | Sao lưu đám mây OneDrive/Dropbox | Samsung Note 9 (Android 10 arm64) | `n04_cloud_backup_onedrive_dropbox_v2.png` | **KHÔNG HỢP LỆ** | Ảnh trúng Mangayomi v0.9.96 — Chuyển Claude kiểm thử. |
| **TC_NOTE9_05** | Cập nhật đa nguồn | Samsung Note 9 (Android 10 arm64) | `n05_multi_source_update_v2.png` | **KHÔNG HỢP LỆ** | Chuyển Claude tự kiểm thử. |
| **TC_NOTE9_06** | Tải trước trang Cập nhật | Samsung Note 9 (Android 10 arm64) | `n06_updates_preload_v2.png` | **KHÔNG HỢP LỆ** | Chuyển Claude tự kiểm thử. |
| **TC_NOTE9_07** | Bộ lọc MangaDex "Quốc Gia Phát Hành" | Samsung Note 9 (Android 10 arm64) | `n07_filter_v2_country_v2.png` | **KHÔNG HỢP LỆ** | Ảnh trúng cài đặt TeamViewer — Chuyển Claude kiểm thử. |
| **TC_NOTE9_08** | Nhật ký ứng dụng | Samsung Note 9 (Android 10 arm64) | `n08_app_logs_v2.png` | **KHÔNG HỢP LỆ** | Chuyển Claude tự kiểm thử. |
| **TC_ATV_01** | Bản Android TV: Logo glyph mới & Không Comic/Novel | AVD Android TV API 34 | Chờ APK TV sau 07:48 | **ĐANG CHỜ BẢN MỚI** | Chờ dây chuyền hoàn thành bước `tv` (sau 07:48 25/11). |
| **TC_ATV_02** | Điều hướng D-pad & Giới thiệu Android TV | AVD Android TV API 34 | Chờ APK TV sau 07:48 | **ĐANG CHỜ BẢN MỚI** | Chờ dây chuyền hoàn thành bước `tv`. |
| **TC_WIN_01** | Cửa sổ Windows (Setup.exe & Portable) | Windows 10/11 x64 | Chờ bản Windows sau 07:48 | **ĐANG CHỜ BẢN MỚI** | Sẽ dùng Win32 API PrintWindow chụp cửa sổ thật khi bản mới hoàn tất. |
| **TC_WIN_02** | Trang Cập nhật Windows (Không Stack Overflow) | Windows 10/11 x64 | Chờ bản Windows sau 07:48 | **ĐANG CHỜ BẢN MỚI** | Chờ bản Windows sau 07:48. |
| **TC_AND6_01** | Tương thích Android 6.0 Marshmallow | AVD Android 6.0 API 23 | Chờ APK android6 sau 07:48 | **ĐANG CHỜ BẢN MỚI** | Chờ bước `a6build` sau cùng. |

---

## III. KẾ HOẠCH BƯỚC TIẾP THEO

1. **Tuân thủ lệnh dừng**: Tuyệt đối không gửi thêm bất kỳ lệnh nào tới điện thoại Samsung Galaxy Note 9.
2. **Theo dõi bước TV và Windows**: Chờ tệp APK TV và bản dựng Windows mới được tạo sau 07:48 25/11 để tiếp tục kiểm thử môi trường máy ảo Android TV và Windows theo phân công.
