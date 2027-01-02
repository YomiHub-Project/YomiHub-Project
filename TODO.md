# Việc cần làm

Các hạng mục còn mở cho các phiên bản tiếp theo:

- [ ] Ứng dụng phụ thuộc trực tiếp vào 7 package plugin (hiện mã vẫn dựng từ mã nguồn chính; dữ liệu plugin đã tải/cập nhật được).
- [ ] Đăng nhập Microsoft/Dropbox/TeraBox bằng tài khoản không cần Client ID: chờ đăng ký ứng dụng của nhà phát triển (Azure, Dropbox production, TeraBox Open Platform).
- [ ] Đưa YomiHub Samsung TV lên Samsung Apps (hiện gói `.wgt` chỉ cài được trên TV có DUID trong chứng chỉ); thử thêm trên TV Samsung đời khác (đã chạy trên UA55MU6500, Tizen 3.0).
- [ ] Windows ARM64 gốc (Flutter/Isar/`libmpv`/JRE chưa có bản nhị phân ARM64 gốc; gói x64 chạy qua giả lập trên Windows 11 ARM64).
- [ ] Android 6: một số nguồn vẫn bị giới hạn TLS; với WebView gốc (Chromium 44) phim web chỉ phát trong trang, nút của ứng dụng chưa điều khiển được vì thư viện WebView không nạp được cầu nối.
- [ ] Giao diện Mangayomi v0.9.96 nguyên khối (cần Flutter 3.50) và nâng Isar 4.
- [ ] Nyora làm kho nguồn.
- [ ] Tải phim: giữ đúng máy chủ khi rời ứng dụng ngay sau khi bấm tải; thử hết máy chủ dự phòng khi máy chủ đầu hỏng.
- [x] Samsung TV: thử thêm tiếng, phụ đề, PhimTV và HotPhim trên TV thật (02/01/2027, gói cuối).
- [ ] Bản sau: nút xoá từng mục trong Lịch sử đọc và Lịch sử xem (hiện chỉ có nút xoá tất cả).
- [ ] Bản sau: sửa lỗi video không phát tiếp khi vào hình trong hình (PiP), ở các nguồn Film & Movie, cụ thể là YouTube.
- [ ] Bản sau: tính năng "Đề Xuất" cho bản Samsung TV (Tizen).
- [ ] Bản sau: tự động cập nhật tiện ích và kho tiện ích cho bản Samsung TV (Tizen).
- [ ] Bản sau: HotPhim trên Samsung TV, tua quanh giây 900 bị nhảy tới khoảng 1595.

Đề xuất mới: mở [Issue](https://github.com/YomiHub-Project/YomiHub-Project/issues).

Quay lại [README](README.md).
