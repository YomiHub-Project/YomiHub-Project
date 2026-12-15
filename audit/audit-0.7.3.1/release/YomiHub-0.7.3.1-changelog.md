# YomiHub 0.7.3.1 (0.7.3+10068) – Nhật ký thay đổi / Changelog

## Tiếng Việt

### Thay đổi
1. **Logo trở về đúng ảnh gốc** `YomiHub.png` / `YomiHub_result.ico` (kho Yomi-Logo; riêng biểu tượng đơn sắc Android 13+ vẫn dùng hình nét `icon-glyph.png`): giữ nguyên tấm nền trắng bo góc, không vẽ lại, không cắt riêng huy hiệu. Mọi cỡ theo bảng `logo_sizes`: icon Android 48–192 px phủ 92 %, icon thích ứng Android 8+ nền trắng (huy hiệu trong vùng an toàn 66 dp), Windows `app_icon.ico` 10 cỡ (16–32 BMP, 40–256 PNG), ô Start/Appx 44–310 kèm các tỉ lệ scale và targetsize, banner Android TV, icon Samsung TV, ảnh trong ứng dụng và README.
2. **Thông báo gộp vào Hoạt động** (giao diện Mới, điện thoại/máy tính bảng/Windows): thanh điều hướng chỉ còn một mục "Hoạt động" ngay sau Thư viện, bên trong có tab Thông báo · Cập nhật · Lịch sử (nhóm hình thành khi còn ít nhất 2 mục đang bật). Huy hiệu trên mục là tổng số cập nhật và thông báo chưa đọc. Giao diện Cũ và Android TV vẫn giữ nút Thông báo riêng.
3. **Trang tiện ích theo mẫu mới có lại các nút đã mất** (nguồn không phải thư mục cục bộ): Cài đặt tiện ích (bánh răng), Mở trong trình duyệt tích hợp và **Short** khi tiện ích được nhận diện có Short Video (YouTube, FikFap, nguồn đã ép chế độ Short…).
4. Logo **bên trong ứng dụng** (thanh bên TV, màn Thêm, Giới thiệu, màn chào, màn đang tải, giao diện Mới) cũng dùng đúng ảnh gốc có tấm trắng thay cho hình nét tô màu. Màn chờ khởi động vẫn bo tròn logo dần (vuông → tròn) nhưng hiện trọn ảnh gốc, không phóng to cắt mép.
5. Android TV: huy hiệu Cập nhật không còn đếm chương mới của Truyện tranh/Tiểu thuyết (2 thư viện này không có trên TV).

### Đã biết / Giới hạn
- Gói Samsung TV giữ số phiên bản 0.7.3 bên trong (Tizen chỉ nhận dạng x.y.z); tên tệp là 0.7.3.1.
- Windows 7, Windows x86 và ARM 32-bit: không hỗ trợ (Flutter không dựng được); Windows 10/11 x64 (ARM64 chưa kiểm trên máy thật).

## English

### Changes
1. **Logo restored to the original artwork** `YomiHub.png` / `YomiHub_result.ico` (Yomi-Logo repo; Android 13+ monochrome icon still uses the `icon-glyph.png` outline): the white rounded tile is kept, nothing is redrawn and the badge is no longer cropped out. All sizes follow the `logo_sizes` sheet: Android 48–192 px icons at 92 %, Android 8+ adaptive icon on white (badge inside the 66 dp safe zone), Windows `app_icon.ico` with 10 sizes (16–32 BMP, 40–256 PNG), Start/Appx tiles 44–310 with scale and targetsize variants, Android TV banner, Samsung TV icon, in-app images and README.
2. **Notifications merged into Activity** (Modern layout on phones, tablets and Windows): one "Activity" entry right after Library, with Notifications · Updates · History tabs (the group forms when at least two of them are visible). Its badge adds up unread updates and notifications. The Classic layout and Android TV keep a separate Notifications button.
3. **The new extension page gets its missing buttons back** (non-local sources): extension Settings (gear), Open in the built-in browser, and **Short** when Short Video support is detected (YouTube, FikFap, sources forced into Short mode…).
4. The **in-app** logo (TV side rail, More, About, welcome, loading screen, Modern layout) now uses the original artwork with its white tile instead of a tinted outline. The launch splash still rounds the logo (square → circle) but shows the whole original artwork, no zoom-in crop.
5. Android TV: the Updates badge no longer counts new comic/novel chapters (those libraries are not on TV).

### Known / Limits
- The Samsung TV package keeps 0.7.3 as its internal version (Tizen accepts x.y.z only); the file is named 0.7.3.1.
- Windows 7, x86 and ARM32 are not supported (Flutter); Windows 10/11 x64 (ARM64 not tested on real hardware).
