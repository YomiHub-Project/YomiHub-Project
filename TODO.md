# Việc cần làm

Các hạng mục còn mở cho các phiên bản tiếp theo:

- [ ] Ứng dụng phụ thuộc trực tiếp vào 7 package plugin (hiện mã vẫn dựng từ mã nguồn chính; dữ liệu plugin đã tải/cập nhật được).
- [ ] Đăng nhập Microsoft/Dropbox/TeraBox bằng tài khoản không cần Client ID: chờ đăng ký ứng dụng của nhà phát triển (Azure, Dropbox production, TeraBox Open Platform).
- [ ] Đưa YomiHub Samsung TV lên Samsung Apps (hiện gói `.wgt` chỉ cài được trên TV có DUID trong chứng chỉ); thử thêm trên TV Samsung đời khác (đã chạy trên UA55MU6500, Tizen 3.0).
- [ ] Windows ARM64 gốc (Flutter/Isar/`libmpv`/JRE chưa có bản nhị phân ARM64 gốc; gói x64 chạy qua giả lập trên Windows 11 ARM64).
- [ ] Android 6: một số nguồn vẫn bị giới hạn TLS; với WebView gốc (Chromium 44) phim web chỉ phát trong trang, nút của ứng dụng chưa điều khiển được vì thư viện WebView không nạp được cầu nối.
- [ ] Giao diện Mangayomi v0.9.96 nguyên khối (cần Flutter 3.50) và nâng Isar 4.
- [ ] Yomihon đọc dọc (Tate-gaki), Nyora làm kho nguồn.

Đề xuất mới: mở [Issue](https://github.com/YomiHub-Project/YomiHub-Project/issues).

Quay lại [README](README.md).
