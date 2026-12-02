# Nhật ký tiến độ — `@web_writer` (Phần F1 — Đợt 3: Cập nhật Yomi-Website + nháp README 0.6.7)

- **Ngày thực hiện:** 26/11/2026
- **Phạm vi tệp sở hữu (đã kiểm soát chặt, không chạm tệp khóa):**
  - `Yomi-Website/index.html` & `Yomi-Website/en/index.html` (sửa)
  - `Yomi-Website/download.html` & `Yomi-Website/en/download.html` (sửa)
  - `Yomi-Website/guide.html` & `Yomi-Website/en/guide.html` (sửa)
  - `YomiHub-Project/audit/audit-0.6.7/antigravity/README_067_draft.md` (tạo mới)
  - `YomiHub-Project/audit/audit-0.6.7/antigravity/web_shots/r3_*.png` (8 ảnh chụp thật)
  - `YomiHub-Project/audit/audit-0.6.7/antigravity/NOTES_web_writer.md` (tệp này)

## 1. Cập nhật Trang Chủ (`index.html` & `en/index.html`)
- Đổi `<meta name="description">` và dòng `.shelf-note` đầu trang từ `0.6.6` sang `0.6.7` (kèm liên kết `releases/tag/v0.6.7` và `download.html`, **không** thêm liên kết tải tệp trực tiếp lên Trang Chủ).
- Thêm mục **Có gì mới trong 0.6.7** / **What’s new in 0.6.7** ở đầu `<main class="wrap">` đúng cấu trúc `.whatsnew-grid` / `.card.new` + `.card.fix` sẵn có, lấy đầy đủ nội dung từ `audit/audit-0.6.7/release/YomiHub-0.6.7-changelog.md`:
  - 3 tính năng mới (YumiHub Samsung Smart TV Tizen 4.0+ bản xem trước; báo rõ kho tiện ích lỗi và lý do; nhật ký lỗi tiện ích kèm ID nguồn, phiên bản và làm sạch URL kho).
  - 8 lỗi đã sửa (ảnh bìa cục bộ `content://`/`file://`; tạm ngưng máy chủ ảnh lỗi 30s sau 8 lỗi; đổi tên **YomiHub Extension Repo** & chuyển kho cũ tự động cho Issue #2; giới hạn đồng thời tìm kiếm toàn cục; bỏ qua nguồn lỗi DNS 10 phút; hết treo ~2,4s xem trước sao lưu lớn; trình phát giữ vị trí xem khi tự đổi máy chủ; bỏ nhắc `-full.zip` trên Windows ở 66 ngôn ngữ).
  - 4 cải tiến độ ổn định & mục Đã biết (giữ mục 0.6.4 bên dưới với `id="moi-064"` làm lịch sử phiên bản trước, tránh trùng `id="moi"`).

## 2. Cập nhật Trang Tải Về (`download.html` & `en/download.html`)
- Đổi toàn bộ liên kết phát hành và tên tệp từ `v0.6.6`/`0.6.6` sang `v0.6.7`/`0.6.7`, giữ nguyên `data-pat` chứa `{v}` để `assets/site.js` tự cập nhật khi Release mới xuất hiện trên GitHub, khớp 100% bảng gói trong `YomiHub-0.6.7-changelog.md`:
  - Android 7.0+: `YomiHub-0.6.7-{arm64-v8a,armeabi-v7a,x86_64}.apk`
  - Android 6.0: `YomiHub-0.6.7-android6-{arm64-v8a,armeabi-v7a,x86_64}.apk`
  - Android TV: `YumiHub-Android-TV-0.6.7-{arm64-v8a,armeabi-v7a,x86_64}.apk`
  - Windows 10/11 x64: `YomiHub-0.6.7-windows-x64-Setup.exe`, `.appxbundle` (+ `YomiHub-RootCA.cer`, `Install-YomiHub.bat`, `Install-YomiHub.ps1`), `.zip`
  - Kiểm tra: `SHA256SUMS-0.6.7.txt`, `YomiHub-0.6.7-changelog.md`
- **Không** bịa SHA-256 giả: giữ trạng thái `Chờ SHA-256 v0.6.7` / `Pending SHA-256 for v0.6.7` và `disabled data-copy=""`.
- Thêm nút chọn nhanh và khối **Samsung TV (Tizen 4.0+) — bản xem trước** / **Samsung TV (Tizen 4.0+) — preview** (`#samsung-tv`): nêu rõ chưa có gói ký sẵn, dẫn mã nguồn tại `https://github.com/YomiHub-Project/YomiHub-Project/tree/main/tizen`, tên gói xem trước `YumiHub-SamsungTV-0.6.7.wgt` và hướng dẫn cài thử qua Developer Mode.
- Trong lần kiểm ảnh đầu (`r3_07_download_samsung_desktop.png`), phát hiện nhãn nút + huy hiệu `.dl-primary` dài hơn cột `240px` gây đè chữ sang `.dl-hint` -> đã rút gọn nhãn (`Mã nguồn` + `Tizen 4.0+`, `Bản .wgt` + `Chưa ký` / `Source` + `Tizen 4.0+`, `Preview .wgt` + `Unsigned`) và chụp kiểm lại hết đè hoàn toàn.

## 3. Cập nhật Trang Hướng Dẫn (`guide.html` & `en/guide.html`)
- Thêm chương ngắn `<section class="chapter" id="samsung-tv">` (dùng chung `id="samsung-tv"` ở cả VI và EN để nút `VI | EN` giữ `#anchor`; `assets/site.js` tự sinh mục lục desktop + mobile cho cả 18 chương).
- Nội dung gồm: điều khiển remote Samsung (D-pad/OK/Return, Play/Pause/Stop/tua 10s, 4 phím màu A–D = Thư viện / Cập nhật / Duyệt / Thêm), nhập thư viện từ tệp sao lưu `.backup` / `.backup.db` của YomiHub, và lưu ý cài thử qua Developer Mode.

## 4. Nháp README 0.6.7 (`audit/audit-0.6.7/antigravity/README_067_draft.md`)
- Dựng từ `YomiHub-Project/README.md`: cập nhật badge `v0.6.7`, mục **Có gì mới ở 0.6.7**, mục riêng **Samsung TV (Tizen 4.0+) — bản xem trước**, bảng tải `releases/download/v0.6.7/...` khớp changelog, bảng yêu cầu hệ thống (thêm Samsung TV Tizen 4.0+), lộ trình 0.6.7 (kèm mục trình phát khựng 3–4s dự kiến 0.6.8), giữ nguyên liên kết GitHub Pages và bổ sung liên kết website WordPress `https://yomihubproject.wordpress.com/`.

## 5. Kiểm tra hợp lệ HTML, bảo mật & chụp ảnh Chrome Headless
- **Kiểm tra tĩnh bằng Node.js (`verify_and_shoot.mjs`):**
  - Cân bằng thẻ mở/đóng HTML: **6/6** tệp đạt (`0` lỗi).
  - Trùng `id`: **0** trên cả 6 tệp (`index`: 2 id, `download`: 8 id, `guide`: 23 id).
  - Chuỗi cấm (`Kiritokmn...`): **0** kết quả trên 6 tệp HTML và `README_067_draft.md`.
  - Mã SHA-256 64 ký tự hex giả: **0** kết quả; không còn `0.6.6` sót ngoài chuỗi lịch sử `0.6.6+60` trong changelog.
  - `git status -sb` trên `Yomi-Website`: chỉ đúng 6 tệp HTML được sửa (`privacy.html`, `en/privacy.html`, `assets/site.css`, `assets/site.js`, `wp-export/`, `tools/` nguyên vẹn).
- **Chụp ảnh thật bằng Chrome Headless qua máy chủ HTTP cục bộ tạm (đã tắt sạch Chrome & HTTP server sau khi chụp):**
  - `0` lỗi console / `Runtime.exceptionThrown` / `Log.entryAdded`.
  - Không tràn ngang ở `390x844` trên `index.html`, `download.html`, `guide.html`, `en/guide.html` (`scrollWidth === 390`). Ghi chú: `en/download.html` ở `390x844` có phần tử có sẵn `.appxbundle package` + `Pending verification` rộng `413px`, còn các mục mới Samsung TV không tràn.
  - Danh sách 8 ảnh `audit/audit-0.6.7/antigravity/web_shots/r3_*.png` (8 MD5 khác nhau, đã tự mở xem từng ảnh bằng `read_file`):
    - `r3_01_index_desktop.png` (`1366x900`, `488.095` B, MD5 `55a7f7bf18e3b886ddb30c6399fb53e8`)
    - `r3_02_index_mobile.png` (`390x844`, `224.102` B, MD5 `f90799d5b7be99841df4be729812c36b`)
    - `r3_03_download_desktop.png` (`1366x900`, `289.598` B, MD5 `de41dec622575e46d419d466d8c66e51`)
    - `r3_04_download_mobile.png` (`390x844`, `118.379` B, MD5 `0f3296c8e6100863a6c6f503d64deb9b`) — ghi nhận `site.js` gọi GitHub API `releases/latest` (đang là `v0.6.6`) nên `#ver` đổi tạm trên bản xem trực tiếp cho tới khi tag `v0.6.7` được phát hành.
    - `r3_05_guide_desktop.png` (`1366x900`, `197.547` B, MD5 `3daefa2c0a22d1a5cd3f6d8e85194b9d`) — hiển thị chương `Samsung TV (Tizen)` + mục lục 18 chương.
    - `r3_06_guide_mobile.png` (`390x844`, `60.824` B, MD5 `d6204fbfc5bf773c2ec25c2829ac6ba0`)
    - `r3_07_download_samsung_desktop.png` (`1366x900`, `145.513` B, MD5 `c31d487d3dee5461ddb936121bb401af`) — khối Samsung TV (Tizen 4.0+) rõ nét, không đè chữ.
    - `r3_08_en_index_desktop.png` (`1366x900`, `496.477` B, MD5 `b0c6627059d4949c746b667d1f4a7cc4`) — Trang chủ EN `What’s new in 0.6.7`.
