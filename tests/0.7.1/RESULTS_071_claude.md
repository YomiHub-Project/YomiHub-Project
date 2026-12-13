# Kết quả kiểm thử 0.7.1 – Claude (13/12/2026)

| Nền tảng | Hạng mục | Kết quả |
|---|---|---|
| Dựng | Test tự động 1206/1206 (1 ca mạng thật bỏ qua), dây chuyền sync → test → apk → tv → wintest → win → pack → Android 6 → verify | ĐẠT (16:19; đóng gói lại 17:05 sau khi sửa changelog) |
| Gói | SHA256 18/18 tệp khớp `SHA256SUMS-0.7.1.txt` | ĐẠT |
| Windows 11 | Setup.exe `/quiet` cài đè 0.7.0+64 → 0.7.1+10065 trong 88 s, giữ thư viện, đủ bridge/mes/tor | ĐẠT |
| Windows 11 | Zip portable 0.7.1+10065 đủ thư mục | ĐẠT |
| Windows 11 | Appxbundle: manifest 0.7.1.0, chữ ký cần cài `YomiHub-RootCA.cer` (quyền admin) | Giới hạn đã biết |
| Windows 11 | Phát phim HLS "Vision" Tập 01: lần mở đầu lỗi mở luồng qua proxy và đứng vòng quay; mở lại phát được, tiếp tục từ 14:12, 13 s sau 14:27/53:00 | ĐẠT (lỗi lần mở đầu để 0.7.2) |
| Note 9 (Android 10) | Cài đè 0.7.0 (2064) → 0.7.1 (12065) giữ dữ liệu | ĐẠT |
| Note 9 | Phát "Đảo Hải Tặc [Vietsub] Tập 1180": thanh thời gian 23:35/23:35 (tải đủ luồng qua DoH khi DNS nhà mạng chặn tên miền) | ĐẠT |
| Note 9 | Lịch Sử mới → cũ, tab Phim, tìm không dấu; trình đọc mở danh sách chương không văng | ĐẠT (ảnh không công bố vì chứa thư viện cá nhân) |
| AVD Android 6 (API 23) | Cài APK android6 x86_64 (versionCode 14065), mở app 2 s, Thư viện + thanh dưới đúng, không văng | ĐẠT phần lõi; bước chạm tự động theo nhãn chưa tin cậy |
| AVD Android TV (API 34) | Cài APK TV (11065), màn chính chỉ Thư viện/Cập nhật/Duyệt/Thêm (ẩn Truyện tranh, Tiểu thuyết, Play Books, Booru), banner TV | ĐẠT |
| Samsung TV | Gói `.wgt` đã ký | Chưa cài (TV chưa bật Developer mode) |

## Để dành 0.7.2
- Thông báo (toast/SnackBar) hiện đè nội dung khi đang xem phim; thêm nút "Thông báo" hiển thị toàn bộ thông báo ứng dụng.
- Lần mở phim đầu qua proxy cục bộ có thể lỗi và không tự thử lại.
- Hộp danh sách chương hiện trạng thái đánh dấu cũ trong cùng phiên; MP4 trực tiếp trên tên miền bị DNS chặn chưa qua DoH.
