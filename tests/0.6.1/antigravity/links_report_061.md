# Báo cáo Kiểm tra Liên kết & Trang Web – YomiHub 0.6.1
**Thực hiện:** @link_checker (/swarm 2 – YomiHub 0.6.1)  
**Thời gian:** 19/11/2026 20:15  
**Phạm vi:** Phần B theo `BRIEF_swarm2_061.md`  

---

## 1. Đối chiếu Liên kết Tải về trong `README_061.md` với `output/0.6.1/`

### 1.1 Danh sách tệp thật hiện có trong `output/0.6.1/` (15 tệp)
*Ghi nhận tại thời điểm kiểm tra (bước `a6build` đang chạy ở luồng nền máy dựng):*
1. `Install-YomiHub.bat` (458 bytes)
2. `Install-YomiHub.ps1` (1,147 bytes)
3. `SHA256SUMS-0.6.1.txt` (1,347 bytes)
4. `YomiHub-0.6.1-arm64-v8a.apk` (177,211,367 bytes)
5. `YomiHub-0.6.1-armeabi-v7a.apk` (173,886,985 bytes)
6. `YomiHub-0.6.1-changelog.md` (4,137 bytes)
7. `YomiHub-0.6.1-windows-x64-full.zip` (259,508,543 bytes)
8. `YomiHub-0.6.1-windows-x64-Setup.exe` (125,496,320 bytes)
9. `YomiHub-0.6.1-windows-x64.appxbundle` (264,147,210 bytes)
10. `YomiHub-0.6.1-windows-x64.zip` (125,419,809 bytes)
11. `YomiHub-0.6.1-x86_64.apk` (187,000,228 bytes)
12. `YomiHub-RootCA.cer` (822 bytes)
13. `YumiHub-Android-TV-0.6.1-arm64-v8a.apk` (177,046,151 bytes)
14. `YumiHub-Android-TV-0.6.1-armeabi-v7a.apk` (173,710,453 bytes)
15. `YumiHub-Android-TV-0.6.1-x86_64.apk` (186,834,368 bytes)

---

### 1.2 Bảng đối chiếu chi tiết từng liên kết tải về trong `README_061.md`

| STT | Tên tệp trong link `releases/download/v0.6.1/<tệp>` | Mục thiết bị trong README | Tình trạng trong `output/0.6.1/` | Kết luận / Ghi chú |
| :---: | :--- | :--- | :---: | :--- |
| 1 | `YomiHub-0.6.1-arm64-v8a.apk` | Android 7.0+ | **ĐÃ CÓ** (177 MB) | **ĐÚNG** tên tệp |
| 2 | `YomiHub-0.6.1-armeabi-v7a.apk` | Android 7.0+ | **ĐÃ CÓ** (173 MB) | **ĐÚNG** tên tệp |
| 3 | `YomiHub-0.6.1-x86_64.apk` | Android 7.0+ | **ĐÃ CÓ** (187 MB) | **ĐÚNG** tên tệp |
| 4 | `YomiHub-0.6.1-android6-arm64-v8a.apk` | Android 6.0 | *Đang dựng* | **ĐÚNG MẪU** (bước `a6build` đang chạy, sẽ chép vào `output/` ở bước `a6copy`) |
| 5 | `YomiHub-0.6.1-android6-armeabi-v7a.apk` | Android 6.0 | *Đang dựng* | **ĐÚNG MẪU** (bước `a6build` đang chạy, sẽ chép vào `output/` ở bước `a6copy`) |
| 6 | `YomiHub-0.6.1-android6-x86_64.apk` | Android 6.0 | *Đang dựng* | **ĐÚNG MẪU** (bước `a6build` đang chạy, sẽ chép vào `output/` ở bước `a6copy`) |
| 7 | `YumiHub-Android-TV-0.6.1-arm64-v8a.apk` | Android TV | **ĐÃ CÓ** (177 MB) | **ĐÚNG** tên tệp |
| 8 | `YumiHub-Android-TV-0.6.1-armeabi-v7a.apk` | Android TV | **ĐÃ CÓ** (173 MB) | **ĐÚNG** tên tệp |
| 9 | `YumiHub-Android-TV-0.6.1-x86_64.apk` | Android TV | **ĐÃ CÓ** (186 MB) | **ĐÚNG** tên tệp |
| 10 | `YomiHub-0.6.1-windows-x64-Setup.exe` | Windows 10/11 x64 | **ĐÃ CÓ** (125 MB) | **ĐÚNG** tên tệp |
| 11 | `YomiHub-0.6.1-windows-x64.appxbundle` | Windows 10/11 x64 | **ĐÃ CÓ** (264 MB) | **ĐÚNG** tên tệp |
| 12 | `YomiHub-RootCA.cer` | Windows 10/11 x64 | **ĐÃ CÓ** (822 B) | **ĐÚNG** tên tệp |
| 13 | `Install-YomiHub.bat` | Windows 10/11 x64 | **ĐÃ CÓ** (458 B) | **ĐÚNG** tên tệp |
| 14 | `YomiHub-0.6.1-windows-x64.zip` | Windows 10/11 x64 | **ĐÃ CÓ** (125 MB) | **ĐÚNG** tên tệp (portable) |
| 15 | `YomiHub-0.6.1-windows-x64-full.zip` | Windows 10/11 x64 | **ĐÃ CÓ** (259 MB) | **ĐÚNG** tên tệp (full JRE) |
| 16 | `SHA256SUMS-0.6.1.txt` | Kiểm tra tệp | **ĐÃ CÓ** (1,347 B) | **ĐÚNG** tên tệp |

### 1.3 Phân tích tệp trong `output/0.6.1/` chưa được link trong README_061.md
1. `Install-YomiHub.ps1`: Có trong `output/0.6.1/`. Trong README chỉ đặt link cho `Install-YomiHub.bat` (do người dùng Windows click chuột mở file bat trực tiếp). Không bắt buộc sửa nhưng có thể cân nhắc nhắc đến hoặc giữ nguyên như hiện tại.
2. `YomiHub-0.6.1-changelog.md`: Có trong `output/0.6.1/`. README liên kết tới `https://github.com/kiritokmn1403/YomiHub-Project/releases/tag/v0.6.1` để xem ghi chú phát hành, đây là hành vi chuẩn.

---

## 2. Kiểm tra Mã HTTP Thật các Liên kết Ngoài trong `README_061.md`

Tất cả liên kết đã được kiểm tra trực tiếp qua giao thức mạng HTTP/HTTPS với cờ `-L` (Follow Redirects):

| STT | Tên liên kết / Nội dung | URL kiểm tra thực tế | Mã HTTP thật | Kết luận |
| :---: | :--- | :--- | :---: | :--- |
| 1 | Trang chủ GitHub Pages | `https://kiritokmn1403.github.io/YomiHub-Project/` | **HTTP 200** | Hoạt động tốt |
| 2 | Chính sách quyền riêng tư | `https://kiritokmn1403.github.io/YomiHub-Project/privacy.html` | **HTTP 200** | Hoạt động tốt |
| 3 | BUILDING.md (trong repo) | `https://github.com/kiritokmn1403/YomiHub-Project/blob/main/BUILDING.md` | **HTTP 200** | Hoạt động tốt |
| 4 | TECHNICAL_UPDATE_NOTES.md (repo) | `https://github.com/kiritokmn1403/YomiHub-Project/blob/main/TECHNICAL_UPDATE_NOTES.md` | **HTTP 200** | Hoạt động tốt |
| 5 | LICENSE (trong repo) | `https://github.com/kiritokmn1403/YomiHub-Project/blob/main/LICENSE` | **HTTP 200** | Hoạt động tốt |
| 6 | GitHub Issues | `https://github.com/kiritokmn1403/YomiHub-Project/issues` | **HTTP 200** | Hoạt động tốt |
| 7 | GitHub Pull Requests | `https://github.com/kiritokmn1403/YomiHub-Project/pulls` | **HTTP 200** | Hoạt động tốt |
| 8 | GitHub Releases latest | `https://github.com/kiritokmn1403/YomiHub-Project/releases/latest` | **HTTP 200** | Hoạt động tốt (trỏ bản v0.6.0 hiện tại) |
| 9 | Mangayomi Upstream Repo | `https://github.com/kodjodevf/mangayomi` | **HTTP 200** | Hoạt động tốt |
| 10 | Release tag v0.6.1 (chưa publish) | `https://github.com/kiritokmn1403/YomiHub-Project/releases/tag/v0.6.1` | **HTTP 404** | Bình thường (chưa chạy `release_061.ps1`) |

*Ghi chú:* Toàn bộ các liên kết tĩnh trong repo trên nhánh `main` đều tồn tại và trả mã **HTTP 200**. Liên kết tag `v0.6.1` trả 404 vì bản 0.6.1 đang trong quá trình chuẩn bị phát hành và chưa được tạo release trên GitHub.

---

## 3. So sánh Tính Đồng Nhất: `docs/index.html` ↔ `docs/privacy.html`

### 3.1 CSS Styling & Giao diện
- **Biến màu & Chủ đề:** Cả 2 trang dùng chung 100% định nghĩa `:root` (Light Mode: `--fg: #1d1d1f`, `--bg: #fff`, `--acc: #3b5bdb`...) và `@media (prefers-color-scheme: dark)` (Dark Mode: `--fg: #ececf1`, `--bg: #121318`, `--acc: #7c93ff`...).
- **Font chữ & Bố cục:** Cùng cấu trúc font hệ thống `system-ui, -apple-system, "Segoe UI", Roboto, sans-serif`, cùng lớp `.wrap { max-width: 960px; margin: 0 auto; padding: 0 20px }`.
- **Thành phần dùng chung:** Cùng kiểu dáng cho `.nav`, `.nav a`, `.nav a.on`, `header`, `h1`, `h2`, `footer`, `a`, `code`, `.btn`, `.btn.ghost`.
- Trang `privacy.html` bổ sung 3 lớp riêng phục vụ văn bản tài liệu chính sách (`.doc`, `.doc h2`, `header.small`), hoàn toàn kế thừa và không xung đột với phong cách chung.

### 3.2 Thanh điều hướng (Navigation Bar)
- Cấu trúc thanh điều hướng hoàn toàn đồng nhất 4 mục:
  - `index.html`:
    ```html
    <nav class="nav"><a class="on" href="index.html">Trang chủ</a><a href="#tai-ve">Tải về</a><a href="privacy.html">Chính sách quyền riêng tư</a><a href="https://github.com/kiritokmn1403/YomiHub-Project">GitHub</a></nav>
    ```
  - `privacy.html`:
    ```html
    <nav class="nav"><a href="index.html">Trang chủ</a><a href="index.html#tai-ve">Tải về</a><a class="on" href="privacy.html">Chính sách quyền riêng tư</a><a href="https://github.com/kiritokmn1403/YomiHub-Project">GitHub</a></nav>
    ```
- Trạng thái trang đang xem (`class="on"`) được gán chính xác trên từng trang: `Trang chủ` trên `index.html` và `Chính sách quyền riêng tư` trên `privacy.html`.

### 3.3 Chân trang (Footer)
- Chân trang của 2 tệp **khớp nhau 100% từng ký tự**:
  ```html
  <footer>
    <p><a href="https://github.com/kiritokmn1403/YomiHub-Project/releases/latest">Tải về</a> · <a href="https://github.com/kiritokmn1403/YomiHub-Project">GitHub</a> · <a href="privacy.html">Chính sách quyền riêng tư</a> · <a href="https://github.com/kiritokmn1403/YomiHub-Project/issues">Báo lỗi</a></p>
    <p>YomiHub là phần mềm mã nguồn mở. Nội dung truyện/phim do các tiện ích bạn tự cài tải từ trang nguồn; YomiHub không lưu trữ nội dung.</p>
  </footer>
  ```

### 3.4 Liên kết chéo giữa hai trang
- Từ `index.html` sang `privacy.html`:
  - Tại thanh điều hướng: `<a href="privacy.html">Chính sách quyền riêng tư</a>` (dòng 52).
  - Tại chân trang footer: `<a href="privacy.html">Chính sách quyền riêng tư</a>` (dòng 144).
- Từ `privacy.html` sang `index.html`:
  - Tại thanh điều hướng: `<a href="index.html">Trang chủ</a>` và `<a href="index.html#tai-ve">Tải về</a>` (dòng 52).
  - Tại biểu tượng logo đầu trang: `<a href="index.html"><img src="assets/icon-512.png" ...></a>` (dòng 54).
  - Tại nút quay về cuối tài liệu: `<a class="btn ghost" href="index.html">← Về Trang chủ</a>` (dòng 72).

### 3.5 Danh sách liên kết tĩnh còn trỏ `v0.5.9` trong `docs/index.html` (Báo cáo, KHÔNG sửa)
*(Sẽ được tự động hoặc cập nhật sang `v0.6.1` khi phát hành chính thức)*
1. Tiêu đề hiển thị (dòng 61): `<small id="ver">· phiên bản 0.5.9</small>`
2. Android 7.0+ (dòng 64):
   - `https://github.com/kiritokmn1403/YomiHub-Project/releases/download/v0.5.9/YomiHub-0.5.9-arm64-v8a.apk`
   - `https://github.com/kiritokmn1403/YomiHub-Project/releases/download/v0.5.9/YomiHub-0.5.9-armeabi-v7a.apk`
   - `https://github.com/kiritokmn1403/YomiHub-Project/releases/download/v0.5.9/YomiHub-0.5.9-x86_64.apk`
3. Android 6.0 (dòng 65):
   - `https://github.com/kiritokmn1403/YomiHub-Project/releases/download/v0.5.9/YomiHub-0.5.9-android6-arm64-v8a.apk`
   - `https://github.com/kiritokmn1403/YomiHub-Project/releases/download/v0.5.9/YomiHub-0.5.9-android6-armeabi-v7a.apk`
   - `https://github.com/kiritokmn1403/YomiHub-Project/releases/download/v0.5.9/YomiHub-0.5.9-android6-x86_64.apk`
4. Android TV (dòng 66):
   - `https://github.com/kiritokmn1403/YomiHub-Project/releases/download/v0.5.9/YumiHub-Android-TV-0.5.9-arm64-v8a.apk`
   - `https://github.com/kiritokmn1403/YomiHub-Project/releases/download/v0.5.9/YumiHub-Android-TV-0.5.9-armeabi-v7a.apk`
   - `https://github.com/kiritokmn1403/YomiHub-Project/releases/download/v0.5.9/YumiHub-Android-TV-0.5.9-x86_64.apk`
5. Windows 10/11 x64 (dòng 67):
   - `https://github.com/kiritokmn1403/YomiHub-Project/releases/download/v0.5.9/YomiHub-0.5.9-windows-x64-Setup.exe`
   - `https://github.com/kiritokmn1403/YomiHub-Project/releases/download/v0.5.9/YomiHub-0.5.9-windows-x64.appxbundle`
   - `https://github.com/kiritokmn1403/YomiHub-Project/releases/download/v0.5.9/YomiHub-0.5.9-windows-x64.zip`
   - `https://github.com/kiritokmn1403/YomiHub-Project/releases/download/v0.5.9/YomiHub-0.5.9-windows-x64-full.zip`
*Tổng cộng:* 13 liên kết tải về tĩnh + 1 nhãn phiên bản tĩnh.  
*Cơ chế tự động:* Đoạn mã JavaScript (dòng 70–76) trong `index.html` tự động truy vấn API GitHub `releases/latest` để thay thế `{v}` thành phiên bản mới nhất khi tải trang trên trình duyệt.

---

## 4. Kiểm tra HTML Hợp lệ Cơ bản

### 4.1 Thẻ đóng mở HTML & SVG
- Đã chạy kiểm tra cú pháp cấu trúc thẻ (HTML/SVG DOM Tag Balance Checker) trên cả `docs/index.html` và `docs/privacy.html`:
  - **`docs/index.html`:** Hoàn toàn hợp lệ (0 thẻ lệch, 0 thẻ chưa đóng). Toàn bộ các thẻ lồng nhau `<html>`, `<head>`, `<body>`, `<div class="wrap">`, `<nav>`, `<header>`, `<table>`, `<tr>`, `<th>`, `<td>`, `<a>`, `<svg>`, `<div>`, `<ul>`, `<li>`, `<footer>`, `<script>` đều được đóng đúng cặp và đúng thứ tự.
  - **`docs/privacy.html`:** Hoàn toàn hợp lệ (0 thẻ lệch, 0 thẻ chưa đóng).

### 4.2 Kiểm tra neo liên kết `id="tai-ve"`
- Trong `docs/index.html` (dòng 61): `<h2 id="tai-ve">Chọn bản cài <small id="ver">· phiên bản 0.5.9</small></h2>`  
  -> **Tồn tại thuộc tính `id="tai-ve"`**.
- Liên kết nội bộ từ thanh điều hướng `docs/index.html` (dòng 52): `<a href="#tai-ve">Tải về</a>` nhảy chính xác đến mục chọn bản cài.
- Liên kết từ thanh điều hướng `docs/privacy.html` (dòng 52): `<a href="index.html#tai-ve">Tải về</a>` trỏ chính xác về neo `#tai-ve` của trang chủ `index.html`.

---

## 5. Kết luận Phần B

1. **Liên kết `README_061.md`**:
   - 16/16 liên kết tải về v0.6.1 đều đúng quy chuẩn đặt tên tệp của dự án YomiHub.
   - 13/16 tệp đã có mặt thực tế trong `output/0.6.1/` (kích thước đầy đủ).
   - 3 tệp Android 6.0 (`YomiHub-0.6.1-android6-*.apk`) đang được hoàn thiện bởi bước `a6build` và sẽ được đưa vào `output/0.6.1/` ở bước `a6copy`.
   - 10/10 liên kết ngoài (Pages, privacy, BUILDING.md, TECHNICAL_UPDATE_NOTES.md, LICENSE, Issues, Pulls, Latest, Upstream) đều đã kiểm tra mạng thật và trả về mã **HTTP 200** (liên kết tag v0.6.1 trả 404 là đúng vì bản phát hành chưa công bố).
2. **Trang web GitHub Pages (`docs/`)**:
   - `docs/index.html` và `docs/privacy.html` đạt tính đồng nhất cao: cùng CSS, cùng thanh điều hướng, cùng chân trang, liên kết chéo 2 chiều đầy đủ.
   - Mã HTML của cả hai trang chuẩn mực, không có lỗi thẻ đóng mở. Neo `id="tai-ve"` tồn tại và hoạt động chuẩn xác cho liên kết `#tai-ve`.
   - Báo cáo rõ ràng danh sách 13 liên kết tĩnh trỏ `v0.5.9` (sẵn sàng để thay bằng `v0.6.1` khi phát hành).
