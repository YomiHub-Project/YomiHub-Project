# YomiHub 0.6.7 (0.6.7+61) — Ghi chú phát hành / Release Notes

- **Ngày phát hành / Release Date:** 27/11/2026
- **Thẻ phiên bản / Tag:** [`v0.6.7`](https://github.com/YomiHub-Project/YomiHub-Project/releases/tag/v0.6.7)

---

## 🇻🇳 Tiếng Việt

### 📋 So với 0.6.6: 3 tính năng mới · 8 lỗi đã sửa · 4 cải tiến độ ổn định

- **Tính năng mới:**
  1. **YumiHub cho Samsung Smart TV (Tizen 3.0+, TV đời 2017 trở đi) — bản xem trước:** ứng dụng Tizen Web App (`.wgt`) chỉ có Phim & Điện ảnh, màn chờ 5 giây, thanh bên Thư viện · Cập nhật · Duyệt · Thêm, trình phát nhớ vị trí xem, nhập thư viện từ tệp sao lưu YomiHub; điều khiển bằng remote Samsung (phím mũi tên/OK/Return, Play/Pause/Stop/tua, phím màu A–D). Gói `YumiHub-SamsungTV-0.6.7.wgt` có trong bản phát hành, xem lưu ý thiết bị ở bảng Gói cài đặt; mã nguồn ở thư mục `tizen/`.
  2. **Kiểm tra cập nhật kho tiện ích cho biết kho nào lỗi và vì sao** (DNS, hết thời gian, HTTP <mã>, sai định dạng) thay vì chỉ đếm số kho lỗi.
  3. **Nhật ký lỗi tiện ích ghi thêm ID nguồn và phiên bản tiện ích**; địa chỉ kho trong nhật ký được làm sạch (bỏ tài khoản, tham số, phân đoạn).
- **Lỗi đã sửa:**
  1. Ảnh bìa từ bộ nhớ máy (`content://`, `file://` — Tủ Sách, thư mục cục bộ) không hiện.
  2. Ảnh từ một máy chủ đang lỗi (ví dụ `cdn.donmai.us`) bị thử lại hàng trăm lần mỗi phút làm chậm máy; nay tạm ngưng máy chủ đó 30 giây sau 8 lỗi liên tiếp.
  3. Kho tiện ích mặc định đổi tên thành **YomiHub Extension Repo** (`YomiHub-Project/YomiHub-Extension-Repo`) — kho cũ đã thêm được tự chuyển sang địa chỉ mới, tiện ích đã cài vẫn nhận cập nhật (Issue #2).
  4. Tìm kiếm toàn cục đôi khi chạy quá số nguồn đồng thời cho phép (lượt mới chen lượt đang chờ).
  5. Tìm kiếm toàn cục gọi lại các nguồn có tên miền không còn tồn tại (DNS) — nay bỏ qua trong 10 phút.
  6. Giao diện treo ~2,4 giây khi xem trước tệp sao lưu lớn.
  7. Trình phát mất vị trí xem khi máy chủ video lỗi giữa chừng và tự đổi máy chủ.
  8. Màn chẩn đoán Windows còn nhắc gói `-full.zip` (đã gộp vào `.zip` từ 0.6.6+60) — sửa ở 66 ngôn ngữ.
- **Cải tiến độ ổn định:**
  1. Kiểm thử tự động mới cho ảnh cục bộ, bộ ngắt máy chủ ảnh, đổi tên kho, tìm kiếm toàn cục và Issue #2.
  2. Bản Samsung TV kiểm tra cú pháp ES5 tự động (tương thích trình duyệt của Tizen 3.0/4.0) và đóng gói `.wgt` bằng GitHub Actions.
  3. 65 ngôn ngữ cập nhật chuỗi mới của bản này.
  4. Website chính thức chuyển sang [yomihub-project.github.io/Yomi-Website](https://yomihub-project.github.io/Yomi-Website/); bản sao trên [yomihubproject.wordpress.com](https://yomihubproject.wordpress.com/).
- **Đã biết:** trình phát có lúc khựng 3–4 giây khi đổi máy chủ (đang tìm nguyên nhân, dự kiến 0.6.8); bản Samsung TV là bản xem trước, chưa có trên Samsung Apps, gói `.wgt` chỉ cài được trên TV có DUID trong chứng chỉ; TeraBox chưa hỗ trợ; Android 6 vẫn có nguồn lỗi TLS.

### 📦 Gói cài đặt

| Nền tảng | Tệp |
|---|---|
| Android 7.0+ | `YomiHub-0.6.7-arm64-v8a.apk` (khuyên dùng), `-armeabi-v7a.apk`, `-x86_64.apk` |
| Android 6.0 | `YomiHub-0.6.7-android6-*.apk` |
| Android TV | `YumiHub-Android-TV-0.6.7-*.apk` (không có Comic, Novel, Google Play Books, Booru, Tủ Sách) |
| Samsung TV (Tizen 3.0+) | `YumiHub-SamsungTV-0.6.7.wgt` (bản xem trước) — **chỉ cài được trên TV có mã DUID nằm trong chứng chỉ Samsung đã ký gói**: hiện là Samsung **UA55MU6500** (55" dòng MU6500 đời 2017, Tizen 3.0) đã bật Developer Mode, cài bằng Tizen Studio (`tizen install`) hoặc `sdb` + `vd_appinstall`. TV khác (2017 trở đi, Tizen 3.0+) cần ký lại gói bằng chứng chỉ Samsung có DUID của TV đó (Tizen Studio → Certificate Manager), vì Samsung không cho cài gói `.wgt` ngoài Samsung Apps nếu chữ ký không khớp thiết bị. |
| Windows 10/11 x64 | `YomiHub-0.6.7-windows-x64-Setup.exe`, `.appxbundle` (cần `YomiHub-RootCA.cer`), `.zip` (portable) — tất cả đã kèm M-Extension-Server + Java |

---

## 🇬🇧 English

### 📋 Compared with 0.6.6: 3 new features · 8 fixes · 4 stability improvements

- **New features:**
  1. **YumiHub for Samsung Smart TV (Tizen 3.0+, 2017 models and later) — preview:** a Tizen Web App (`.wgt`) with Movies & TV only, 5-second splash, Library · Updates · Browse · More sidebar, a player that remembers the position, library import from a YomiHub backup; Samsung remote support (arrows/OK/Return, Play/Pause/Stop/seek, colour keys A–D). `YumiHub-SamsungTV-0.6.7.wgt` is attached to this release — see the device note in the Packages table; source is in the repo's `tizen/` folder.
  2. **Checking extension repos for updates now names the failing repo and the reason** (DNS, timeout, HTTP <code>, bad format) instead of only a count.
  3. **Extension error logs include the source ID and extension version**; repo addresses in the log are cleaned (no credentials, query or fragment).
- **Fixes:**
  1. Covers stored on the device (`content://`, `file://` — Bookshelf, local folders) did not show.
  2. Images from a failing host (e.g. `cdn.donmai.us`) were retried hundreds of times per minute; the host is now paused for 30 s after 8 errors in a row.
  3. The default extension repo is renamed **YomiHub Extension Repo** (`YomiHub-Project/YomiHub-Extension-Repo`) — existing repos move to the new address automatically and installed extensions keep updating (Issue #2).
  4. Global search could exceed the concurrent source limit (new requests jumped the queue).
  5. Global search kept calling sources whose domain no longer resolves (DNS) — now skipped for 10 minutes.
  6. UI froze ~2.4 s while previewing a large backup.
  7. The player lost the watch position when a video server failed mid-playback and switched servers.
  8. The Windows diagnostics screen still mentioned the `-full.zip` package (merged into `.zip` since 0.6.6+60) — fixed in 66 languages.
- **Stability improvements:**
  1. New automated tests for local images, the image host breaker, the repo rename, global search and Issue #2.
  2. The Samsung TV app is checked automatically for ES5 syntax (Tizen 3.0/4.0 web engines) and packaged as `.wgt` by GitHub Actions.
  3. 65 languages updated with this release's new strings.
  4. The official website moved to [yomihub-project.github.io/Yomi-Website](https://yomihub-project.github.io/Yomi-Website/); mirror at [yomihubproject.wordpress.com](https://yomihubproject.wordpress.com/).
- **Known issues:** the player can stall 3–4 s when switching servers (being investigated for 0.6.8); the Samsung TV app is a preview, not on Samsung Apps, and the `.wgt` only installs on TVs whose DUID is in the certificate; TeraBox is not supported; Android 6 still has TLS-limited sources.

### 📦 Packages

| Platform | Files |
|---|---|
| Android 7.0+ | `YomiHub-0.6.7-arm64-v8a.apk` (recommended), `-armeabi-v7a.apk`, `-x86_64.apk` |
| Android 6.0 | `YomiHub-0.6.7-android6-*.apk` |
| Android TV | `YumiHub-Android-TV-0.6.7-*.apk` (no Comic, Novel, Google Play Books, Booru, Bookshelf) |
| Samsung TV (Tizen 3.0+) | `YumiHub-SamsungTV-0.6.7.wgt` (preview) — **installs only on TVs whose DUID is in the Samsung certificate that signed it**: currently the Samsung **UA55MU6500** (55" MU6500, 2017, Tizen 3.0) with Developer Mode on, via Tizen Studio (`tizen install`) or `sdb` + `vd_appinstall`. Other TVs (2017+, Tizen 3.0+) need the package re-signed with a Samsung certificate that includes their DUID (Tizen Studio → Certificate Manager); Samsung rejects side-loaded `.wgt` files whose signature does not match the device. |
| Windows 10/11 x64 | `YomiHub-0.6.7-windows-x64-Setup.exe`, `.appxbundle` (needs `YomiHub-RootCA.cer`), `.zip` (portable) — all include M-Extension-Server + Java |
