# YomiHub 0.6.4 (0.6.4+57) — Ghi chú phát hành / Release Notes

- **Ngày phát hành / Release Date:** 21/11/2026
- **Thẻ phiên bản / Tag:** [`v0.6.4`](https://github.com/kiritokmn1403/YomiHub-Project/releases/tag/v0.6.4)

---

## 🇻🇳 Tiếng Việt

### 📋 So với 0.6.3: Tính năng mới / Lỗi đã sửa

- **Tính năng mới (3 hạng mục – Tủ Sách Cá Nhân giai đoạn 3):**
  1. **Thanh "Ấn phẩm liên quan tủ sách của bạn" (FN-16):** trên màn hình Tủ Sách, YomiHub đọc trang sách mới của NXB Kim Đồng, NXB Trẻ, IPM, AMAK (và Hikari nếu bạn nhập địa chỉ) tối đa 1 lần/ngày, chỉ hiện những ấn phẩm khớp tên bộ bạn đang có (kể cả tên gốc, bí danh, không dấu). Mỗi tin ghi rõ NXB và loại tin (Limited/đặc biệt, Artbook, Poster, ColorWalk, DataBook/Fanbook, Boxset); chạm để mở trang NXB.
  2. **Cài đặt thanh gợi ý & nguồn tin (FN-29):** bật/tắt thanh, bật/tắt và sửa địa chỉ từng NXB (trang HTML hoặc RSS/Atom), chọn loại tin quan tâm, số tin tối đa (1–20), **Ẩn tin này**, **Không quan tâm bộ này**, khôi phục tin đã ẩn. Lọc hoàn toàn trên máy, lưu trong dữ liệu Tủ Sách (có trong sao lưu).
  3. **Nhận diện bìa bằng ảnh (FN-22):** chọn/chụp ảnh bìa sách cũ mất mã vạch hoặc ấn phẩm không có ISBN → YomiHub so ảnh với bìa các bộ trong tủ (mã băm cảm nhận dHash 64 bit, có bù lề ảnh chụp) và gợi ý tối đa 3 bộ giống nhất kèm % giống. Chạy trên cả Android 6 và Windows, không cần máy chủ hay thư viện ML.
- **Lỗi đã sửa (theo nhật ký logs_13 – bản 0.6.3 trên Xiaomi 15T):**
  1. **Tor báo "chưa kết nối được (dừng ở 100%: Done)" dù đã tải xong:** khi hết 90 giây chờ mà Tor đã khởi động 100% và có mạch kết nối, ứng dụng nhận đúng trạng thái kết nối (Kotlin `YomiVpn`) và tự kiểm tra lại sau 3/8/20 giây (Dart) thay vì để mọi tiện ích bị chặn.
  2. **Trình phát báo "Failed to open http://127.0.0.1:…/yh_hls":** bộ lọc quảng cáo trong video (HLS) giới hạn 25 giây đọc playlist; nếu lỗi mạng/proxy thì chuyển thẳng trình phát tới máy chủ gốc (302) thay vì trả lỗi 502 làm hỏng cả máy chủ phát.
  3. **Tiện ích APK treo tới 3 phút ở danh sách trang (CBHentai, DamCoNuong…):** duyệt/tìm kiếm/danh sách trang dừng sau 90 giây; khi quá thời gian, tên miền của tiện ích được tự chuyển qua Tor (nếu bật "Tự chuyển qua Tor") và thử lại 1 lần, còn không thì báo lỗi rõ ràng kèm hướng dẫn.
- **Bản dịch:** +24 chuỗi giao diện × 18 ngôn ngữ cốt lõi.
- **Dự án GitHub:** đã đối chiếu toàn bộ sheet Project GitHub (525 kho + 165 trang/tổ chức) – không còn liên kết nào thiếu trong **Dự án GitHub đã sử dụng**.

### 📦 Gói cài đặt

| Nền tảng | Tệp |
|---|---|
| Android 7.0+ | `YomiHub-0.6.4-arm64-v8a.apk` (khuyên dùng), `-armeabi-v7a.apk`, `-x86_64.apk` |
| Android 6.0 | `YomiHub-0.6.4-android6-*.apk` |
| Android TV | `YumiHub-Android-TV-0.6.4-*.apk` (không có Comic, Novel, Google Play Books, Booru, Tủ Sách) |
| Windows 10/11 x64 | `YomiHub-0.6.4-windows-x64-Setup.exe`, `.appxbundle` (cần `YomiHub-RootCA.cer`), `.zip` (portable), `-full.zip` (kèm Java cho tiện ích APK) |

---

## 🇬🇧 English

### 📋 Compared with 0.6.3: New features / Fixes

- **New features (3 – Personal Bookshelf phase 3):**
  1. **"Releases related to your bookshelf" bar (FN-16):** the Bookshelf screen reads the new-books pages of NXB Kim Đồng, NXB Trẻ, IPM, AMAK (and Hikari if you enter its address) at most once a day and only shows releases that match series you own (original titles, aliases, accent-insensitive). Each card shows the publisher and kind (Limited/special, Artbook, Poster, ColorWalk, DataBook/Fanbook, Boxset); tap to open the publisher page.
  2. **Suggestion bar & news source settings (FN-29):** turn the bar on/off, enable/disable and edit each publisher address (HTML page or RSS/Atom), pick the kinds of news, maximum cards (1–20), **Hide this news**, **Not interested in this series**, restore hidden items. Filtering runs on the device; data lives in the Bookshelf data (included in backups).
  3. **Recognise a cover from a photo (FN-22):** pick/take a photo of an old book without barcode or goods without ISBN → YomiHub compares it with the covers of your series (64-bit dHash, tolerant of photo margins) and suggests up to 3 look-alike series with a likeness %. Works on Android 6 and Windows, no server or ML library.
- **Fixes (from logs_13 – 0.6.3 on Xiaomi 15T):**
  1. **Tor reported "not connected (stopped at 100%: Done)" although it had finished:** when the 90 s wait ends with a 100 % bootstrap and an established circuit, the app now takes Tor as connected (Kotlin `YomiVpn`) and re-checks after 3/8/20 s (Dart) instead of blocking every source.
  2. **Player "Failed to open http://127.0.0.1:…/yh_hls":** the in-video ad filter (HLS) reads the playlist for at most 25 s and on any network/proxy failure sends the player straight to the origin (302) instead of a 502 that broke the server.
  3. **APK extensions hanging up to 3 minutes on page lists (CBHentai, DamCoNuong…):** browsing/search/page lists stop after 90 s; on timeout the extension's host goes through Tor once (when "Auto Tor" is on), otherwise a clear error with advice is shown.
- **Translations:** +24 UI strings × 18 core languages.
- **GitHub projects:** the whole Project GitHub sheet (525 repositories + 165 pages/orgs) is now covered by **GitHub projects used**.

### 📦 Packages

| Platform | Files |
|---|---|
| Android 7.0+ | `YomiHub-0.6.4-arm64-v8a.apk` (recommended), `-armeabi-v7a.apk`, `-x86_64.apk` |
| Android 6.0 | `YomiHub-0.6.4-android6-*.apk` |
| Android TV | `YumiHub-Android-TV-0.6.4-*.apk` (no Comic, Novel, Google Play Books, Booru, Bookshelf) |
| Windows 10/11 x64 | `YomiHub-0.6.4-windows-x64-Setup.exe`, `.appxbundle` (needs `YomiHub-RootCA.cer`), `.zip` (portable), `-full.zip` (with Java for APK extensions) |
