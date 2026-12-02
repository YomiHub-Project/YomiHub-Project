# YomiHub 0.6.3 (0.6.3+56) — Ghi chú phát hành / Release Notes

- **Ngày phát hành / Release Date:** 20/11/2026
- **Thẻ phiên bản / Tag:** [`v0.6.3`](https://github.com/kiritokmn1403/YomiHub-Project/releases/tag/v0.6.3)

---

## 🇻🇳 Tiếng Việt

### ✨ Tính năng mới
1. **Tủ Sách Cá Nhân** – nút mới ngay cạnh Booru App, bật/tắt trong *Bật/Tắt tính năng & Nguồn mở rộng*:
   - Tìm nhanh không dấu, hiểu "One Piece 105", tên viết tắt/tên gọi khác ("JJK"); huy hiệu **Đã có / Có bản thường – chưa có Limited / Chưa mua**.
   - Quét mã vạch ISBN (camera) hoặc nhập tay; tự tra Google Books / Open Library; cảnh báo **"Bạn đã có tập này!"**, hỏi bản Thường hay Limited, gợi ý thêm tập vào bộ đã có, tạo nhanh bộ mới; quét hàng loạt.
   - Lưới số tập (chạm = đã mua, chọn hàng loạt "1-50"), phát hiện tập thiếu, danh sách **Cần mua**, thư mục bản Limited/Artbook/Goods với phụ kiện và ảnh thực tế, giá & nơi mua, trạng thái đọc, cho mượn, thống kê.
   - Nhập/xuất CSV; dữ liệu đi kèm sao lưu & sao lưu đám mây (có công tắc riêng). Không có trên bản Android TV.
2. **Tự chuyển qua Tor khi trang bị chặn** (VPN & DNS): khi nhà mạng chặn một trang (lỗi TLS/DNS, mất kết nối), tiện ích tự thử lại qua Tor – kể cả tiện ích ngoài Phạm vi VPN và tiện ích APK (Mihon/Aniyomi).
3. **Hợp nhất**: dấu **"Đã hợp nhất · N nguồn"** và ô chọn nguồn đọc / tiện ích trong bộ hợp nhất ngay trên danh sách chương.
4. **Giao diện YomiHub New Version** cho máy tính bảng, Android TV và Windows (thanh bên thu gọn được, viền focus D-pad).
5. Bổ sung 46 liên kết còn thiếu vào *Dự án GitHub đã sử dụng*; 228 chuỗi mới được dịch sang 18 ngôn ngữ.

### 🛠 Sửa lỗi (từ nhật ký 16–20/11/2026)
- DamCoNuong, ViHentai, VinaHentai, Hako, AVSub, Phimmoi, HentaiVN, Rule34Video… không tải được do nhà mạng chặn → tự đi qua Tor khi Tor đã kết nối.
- Tor báo "kẹt 230 giây" sai khi app bị treo ở nền → thời gian treo nền không còn tính là kẹt.
- Ảnh bìa MangaDex trả về trang HTML chặn ở mỗi lần mở app → lần tải sau đi qua Tor.
- Thông báo dễ hiểu cho lỗi Aidoku "JSON parse error", tiện ích cần trình duyệt ẩn, chứng chỉ SSL thiếu trung gian, trang bị nhà mạng chặn.

### 📦 Gói cài đặt
- Android 7.0+: `YomiHub-0.6.3-{arm64-v8a, armeabi-v7a, x86_64}.apk`
- Android 6.0: `YomiHub-0.6.3-android6-*.apk`
- Android TV: `YumiHub-Android-TV-0.6.3-*.apk` (bỏ Comic, Novel, Google Play Books, Booru, Tủ Sách Cá Nhân)
- Windows 10/11 x64: `.appxbundle`, `Setup.exe`, bản portable `.zip` / `-full.zip`

---

## 🇬🇧 English

### ✨ New
1. **Personal Bookshelf** – new tab right of Booru App (toggle in *Features & extension sources*): instant accent-insensitive search ("One Piece 105", aliases), ownership badges, ISBN barcode scanning with Google Books / Open Library look-up, duplicate-purchase warning (regular vs limited edition), missing-volume detection, to-buy list, limited-edition folders with accessories and photos, prices, reading status, loans, statistics, CSV import/export, included in app backups. Not in the Android TV build.
2. **Automatic Tor for blocked sites** (VPN & DNS): requests the ISP blocks (TLS/DNS errors, dropped connections) are retried through Tor – also for extensions outside the VPN scope and APK (Mihon/Aniyomi) extensions.
3. **Merge**: "Merged · N sources" mark plus source / merged-extension picker above the chapter list.
4. **YomiHub New Version** UI on tablets, Android TV and Windows (collapsible side rail, D-pad focus ring).
5. 46 missing links added to *GitHub projects used*; 228 new strings in 18 languages.

### 🛠 Fixes (logs 16–20/11/2026)
- Extensions blocked by the ISP (DamCoNuong, ViHentai, VinaHentai, Hako, AVSub, Phimmoi, HentaiVN, Rule34Video…) now go through Tor automatically when Tor is connected.
- Tor no longer reports a false "stalled 230 s" after the app was frozen in the background.
- MangaDex covers answered with an ISP block page are loaded through Tor next time.
- Clear messages for Aidoku "JSON parse error", headless-browser extensions, incomplete SSL chains and ISP blocks.

### 📦 Packages
Android 7.0+, Android 6.0 (`android6`), "YumiHub Android TV", Windows 10/11 x64 (`.appxbundle`, `Setup.exe`, portable `.zip` / `-full.zip`).
