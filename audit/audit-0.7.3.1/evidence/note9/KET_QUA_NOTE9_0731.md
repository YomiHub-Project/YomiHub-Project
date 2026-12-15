# Note 9 (SM-N960N, Android 10) – YomiHub 0.7.3.1 (12068, dây chuyền lần 4, APK arm64 17:16) – Claude kiểm 15/12/2026 17:17–17:26
APK `YomiHub-0.7.3.1-arm64-v8a.apk` 188 110 976 B, SHA-256 820E3FEE8D28AC4FC085F980CB4EC31512181312E8ED38AE9F24307D52FE83FD.
Thao tác qua `scripts/test/note9_ui_073.ps1` (cổng foreground trước mỗi lần chạm). Ảnh có bìa 18+ của thư viện cá nhân → chỉ lưu nội bộ.

| # | Ca | Kết quả | Bằng chứng |
|---|---|---|---|
| N1 | Cài đè 0.7.3 (12067) → 0.7.3.1 (12068, versionName 0.7.3.1), mở app, không FATAL/E/flutter | ĐẠT | n9_install.txt, n01_mo_app.png |
| N2 | Yêu cầu 2: thanh điều hướng Thư viện · **Hoạt động (129)** · Booru · Tủ Sách · Duyệt · Thêm – không còn mục Thông báo riêng; Hoạt động có tab **Thông báo** · Cập nhật · Lịch sử, Thông báo Tất cả (3)/Lỗi/Cảnh báo/Thông tin; huy hiệu = 126 cập nhật + 3 thông báo | ĐẠT | n02_hoat_dong.png |
| N3 | Yêu cầu 3: trang nguồn TruyenQQ (Mẫu Extension) có Tìm kiếm · Mở trong trình duyệt · **Cài đặt** · Bố cục cũ; bấm Cài đặt → "Chi tiết tiện ích" (phiên bản 1.6.25, Đổi URL, Cưỡng chế đổi URL, Xoá cookie, Gỡ cài đặt); nguồn truyện không có chip Short (đúng) | ĐẠT | n04_nguon_truyen.png, n05_cai_dat_tien_ich.png |
| N4 | Yêu cầu 4: nguồn YouTube (NewPipe · Pure Tuber) có chip **Short** cạnh Bộ lọc; bấm → "Short Video · YouTube", video dọc phát + âm thanh, nút Chi tiết/Yêu thích/Thư viện/Chia sẻ/Tải xuống/Tiếp; thoát ra thì âm thanh dừng | ĐẠT | n07_youtube.png, n08_short.png, x0731_n9_r6.log |
| N5 | Yêu cầu 1 (logo): kiểm tệp (Copilot A1: 100 tệp khớp `icon_hashes_0731.json`; Claude xem `logo/preview_0731*.png` – tấm trắng giữ nguyên) | ĐẠT (không chụp màn hình chính của chủ dự án – riêng tư) | logo/LOGO_REPORT_0731.md |

## Bản phát hành (dây chuyền lần 6, APK arm64 18:42, SHA-256 9257436264D99C6D39D53883934A0AF7E6A7E9099CBDBEA531BC017D7CE191D6)
| # | Ca | Kết quả | Bằng chứng |
|---|---|---|---|
| N6 | Cài đè 12068 → 12068 (lần 6), mở app | ĐẠT | n9_install_lan6.txt, n10_mo_app_lan6.png |
| N7 | Logo trong app (màn Thêm): ảnh gốc YomiHub.png – vòng gradient + sách/nút phát trên tấm trắng bo góc, không tô màu | ĐẠT | n11_them_logo.png |

## Bản phát hành cuối (dây chuyền lần 7, APK arm64 21:05, SHA-256 C9E9246DEECB917F0B96CFBA91F16330C7B37F96349C99C5A2154B04B43DC09E)
| # | Ca | Kết quả | Bằng chứng |
|---|---|---|---|
| N8 | Cài đè 12068 (lần 7); mở lạnh: màn chờ hệ thống = logo gốc trên tấm trắng bo góc; màn chờ YomiHub bo tròn dần, logo gốc hiện trọn (vòng gradient + sách/nút phát, nền trắng thành viền tròn), không phóng to cắt mép; vào Thư viện bình thường | ĐẠT | n13_man_cho_1..4.png |
