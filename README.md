<p align="center">
  <a href="https://github.com/YomiHub-Project/YomiHub-Project" rel="noopener">
 <img width=200px height=200px src="https://raw.githubusercontent.com/YomiHub-Project/Yomi-Logo/main/YomiHub.png" alt="Logo YomiHub"></a>
</p>

<h3 align="center">YomiHub</h3>

<div align="center">

  [![Status](https://img.shields.io/badge/status-active-success.svg)](https://github.com/YomiHub-Project/YomiHub-Project/releases)
  [![Download](https://img.shields.io/badge/download-v0.7.5-blue.svg)](https://github.com/YomiHub-Project/YomiHub-Project/releases/latest)
  [![GitHub Issues](https://img.shields.io/github/issues/YomiHub-Project/YomiHub-Project.svg)](https://github.com/YomiHub-Project/YomiHub-Project/issues)
  [![GitHub Pull Requests](https://img.shields.io/github/issues-pr/YomiHub-Project/YomiHub-Project.svg)](https://github.com/YomiHub-Project/YomiHub-Project/pulls)
  [![License](https://img.shields.io/badge/license-GPLv3-blue.svg)](LICENSE)

</div>

---

<p align="center"> Đọc truyện, xem phim và quản lý tủ sách trong một ứng dụng cho Android, Android TV, Samsung TV và Windows.
    <br>
</p>

## 📝 Mục lục
- [Giới thiệu](#about)
- [Bắt đầu](#getting_started)
- [Kiểm thử](#tests)
- [Sử dụng](#usage)
- [Dựng và phát hành](#deployment)
- [Công nghệ](#built_using)
- [Việc cần làm](TODO.md)
- [Đóng góp](CONTRIBUTING.md)
- [Tác giả](#authors)
- [Ghi nhận](#acknowledgement)

## 🧐 Giới thiệu <a name = "about"></a>
YomiHub tập hợp trình đọc truyện tranh, trình phát phim/anime, trình đọc sách (tiểu thuyết, EPUB, PDF) và các công cụ quản lý bộ sưu tập trên Android, Android TV, Samsung TV (Tizen) và Windows 10/11. Bạn có thể bật hoặc tắt từng nhóm tính năng phù hợp với nhu cầu sử dụng.

### Tính năng <a name="features"></a>
- **Comic:** trình đọc truyện tranh trong ứng dụng, hỗ trợ lật trang, tự xử lý an toàn khi chương trả về 0 trang và đồng bộ dấu trang ngay khi đóng hộp danh sách chương.
- **Film & Movie:** trình phát phim và anime (`libmpv`), hỗ trợ giao diện điều khiển D-pad trên TV, cầu HTTP/2 `/yh_h2` (ví dụ `streamc.xyz`) và định tuyến DNS-over-HTTPS (`/yh_seg`).
- **Novel và sách trên máy:** trình đọc tiểu thuyết (có đọc to TTS và dịch), trình đọc EPUB/MOBI và PDF.
- **Google Play Books:** màn hình Google Play Sách tích hợp.
- **Booru:** màn hình duyệt ảnh Booru và phần cài đặt riêng.
- **Tủ Sách Cá Nhân:** quản lý bộ sưu tập sách, quét mã vạch sách (EAN-13, EAN-8, UPC-A), nhập và xuất CSV.
- **Thông báo tập trung (Quả chuông):** nút Thông báo đặt ngay dưới/sau Thư viện, gom thông báo và cảnh báo vào trung tâm thông báo (`YhNotificationCenter`) để không che nội dung đang đọc hoặc xem.
- **Bố cục Mẫu Thư Viện & Mẫu Extension:** bật mặc định trên cả 3 kiểu giao diện (*Old*, *Shiori*, *New Version*) kèm nút chỉnh kích thước lưới ngay trong bố cục mẫu, công tắc chuyển về bố cục cũ trong *Cài đặt › Giao diện*, và hỗ trợ *Bộ lọc mới* dạng ô chọn (chọn, loại trừ hoặc bỏ qua khi nguồn hỗ trợ).
- **Sao lưu & Đồng bộ:** sao lưu cục bộ có tùy chọn từng mục (6 công tắc dữ liệu YomiHub), nút **Sao lưu nhanh** ở Thư viện và giao diện sao lưu đám mây (Google Drive, OneDrive, Dropbox, TeraBox, MediaFire, Telegram Bot, Rclone, WebDAV); Google Drive, OneDrive, Dropbox, TeraBox có 2 tùy chọn kết nối (đăng nhập tài khoản hoặc Client ID riêng); tự cắt tỉa bản cũ theo "Số bản sao lưu giữ lại".
- **Trình duyệt tích hợp & Mạng:** mở trang web trong ứng dụng, chặn quảng cáo (AdBlock), vượt Cloudflare qua WebView và cấu hình VPN/DNS (Tor, WARP, WireGuard, OpenVPN, VPN Gate, Xray, DoH).
- **Tùy chỉnh & Plugin tính năng:** bật/tắt nhóm tính năng trong phần cài đặt; 7 gói plugin tính năng (Bộ lọc, Truyện tranh, Phim, Tiểu thuyết, Booru, Tủ Sách, VPN — TV hiển thị 3 plugin Phim/Bộ lọc/VPN) tải và cập nhật dữ liệu từ repo riêng.
- **Tiện ích khác:** tạo/quét mã QR và mã vạch, tìm ảnh (Google Lens, SauceNAO), widget Android, chia sẻ mạng LAN (AirDrop & Quicksharing), Health Connect, tìm phụ đề (TheSubtitleDB API v1, Wyzie) và nhật ký ứng dụng `YomiHub-log.txt`.

### Có gì mới <a name="moi"></a>
**Có gì mới ở 0.7.5** (chi tiết: [YomiHub-0.7.5-changelog.md](https://github.com/YomiHub-Project/YomiHub-Project/releases/download/v0.7.5/YomiHub-0.7.5-changelog.md)):

- **Phụ đề TheSubtitleDB hoạt động trở lại** (Issue #8): chuyển sang API v1 (`/v1/by-imdb/{id}`), ưu tiên tiếng Việt và tiếng Anh.
- **Ảnh bìa từ máy chủ hỏng:** ghi nhớ máy chủ lỗi có thời hạn để không thử lại dồn dập khi mở lại app, đặt thời gian chờ riêng ngắn hơn cho ảnh bìa (12 giây) và giữ bìa đã lưu đệm khi mất mạng.
- **Android TV:** cửa sổ phim thu nhỏ tự ẩn khi mở Short; đóng ô tìm kiếm ở Lịch sử/Cập nhật đưa tiêu điểm về nút kính lúp; giữ OK để thêm/bỏ nhanh thư viện ở Đề xuất và Tìm kiếm toàn cục.
- **Nguồn cục bộ:** báo rõ khi thiếu quyền đọc tệp kèm nút cấp quyền/mở Cài đặt; thêm kéo xuống làm mới, nút Làm mới và tự cập nhật khi quay lại màn hình.
- **Mẫu Thư Viện & Mẫu Extension:** có nút chỉnh **Kích thước lưới** ngay trong bố cục mẫu; nút **Cài đặt** của Mẫu Extension đặt ngang hàng bên phải **Bộ lọc**.
- **Sao lưu:** đủ 6 công tắc riêng cho dữ liệu YomiHub (Booru, Tủ Sách, kho tiện ích, nhóm tiện ích đã hợp nhất, lịch sử trình duyệt, VPN/DNS).
- **Đa ngôn ngữ:** thêm 44 khoá dịch cho 66 ngôn ngữ (lỗi Booru, lý do bộ lọc, trang chia sẻ LAN, tiêu đề CSV Tủ Sách vẫn nhận tệp cũ, xuất MAL, thông báo quyền Nguồn cục bộ).
- **Phim:** mở được phim trên máy chủ bị nhà mạng chặn tên miền kể cả khi vài địa chỉ không trả lời; trình phát web giữ thanh nút cho tới khi phim chạy; trailer YouTube không còn báo "Error 153".
- **Lập chỉ mục tải xuống** chạy được với thư viện lớn và nhận ra thư mục tải kiểu Mihon; **Thống kê** từ hơn 45 giây còn khoảng 2 giây trên Galaxy Note 9 (4.377 bộ, 82.536 chương).
- **Nút không còn bị che** ở danh sách, hộp thoại và cài đặt khi màn hình nhỏ hoặc chữ lớn; tiện ích không cài được luôn được ghi lý do vào Nhật ký ứng dụng.
- **Samsung TV (Tizen 3.0+, bản xem trước):** tích hợp cầu mạng cục bộ và bộ chạy tiện ích ES5 kèm 41 nguồn phim dựng từ kho 0.1.4 (đã chạy trên TV thật UA55MU6500, Tizen 3.0; nguồn HTTP/2 như `streamc.xyz` chưa phát được trên Tizen 3.0).

**Có gì mới ở 0.7.4** (chi tiết: [YomiHub-0.7.4-changelog.md](https://github.com/YomiHub-Project/YomiHub-Project/releases/download/v0.7.4/YomiHub-0.7.4-changelog.md)):

- **Android:** mở lại app sau khi bấm Back, hoặc khi VPN còn chạy nền, không còn kẹt ở logo.
- **Bớt giật:** khoảng 40 giây đầu sau khi mở app không còn khựng; trang Cập nhật nạp dần khi cuộn nên không treo khi có nhiều chương.
- **Phim có tiếng nhưng đen hình** do cấu hình mpv đi kèm đã được sửa; cấu hình bạn tự đặt vẫn giữ nguyên.
- **Giữ đúng chỗ đang xem** khi đổi máy chủ, khi phim lỗi giữa chừng và khi tua lại về đầu phim. Phim bị ngắt giữa chừng không còn bị đánh dấu đã xem.
- **YouTube** bị ngắt sau khoảng một phút thì mở tiếp bằng trang YouTube, gần đúng giây đang xem.
- **Tải phim:** nhiều phim xem được mà tải báo lỗi nay tải được; máy chủ này hỏng thì app thử máy chủ kế tiếp. Lúc ghép phim không còn cần gấp đôi bộ nhớ.
- Các nguồn dùng `streamc.xyz` phát lại được. **RoPhim** xem được khi chọn tên miền `rophim.mobile` trong Cài đặt của tiện ích.
- **Shader** có câu hỏi giữ hay bỏ và tự tắt sau 10 giây nếu không trả lời; bộ nhiều tệp như Anime4K dùng được trên Android.
- **Android TV:** không còn treo khi mở phim (thử trên máy ảo), viền tiêu điểm rõ hơn, Back trong bảng cài đặt không thoát phim.
- **Windows:** Tor chạy được khi app nằm trong thư mục có dấu cách; thanh điều khiển luôn hiện lại sau khi tua bằng chuột.

Các bản cũ hơn: xem changelog trong [trang Releases](https://github.com/YomiHub-Project/YomiHub-Project/releases).

**YumiHub Android TV** và **YumiHub Samsung TV** chỉ tập trung vào phim/anime. Comic, Novel, Google Play Books, Booru và Tủ Sách Cá Nhân được ẩn khỏi trải nghiệm TV.

### Phạm vi tích hợp các dự án tham khảo <a name="integrations"></a>
Một liên kết xuất hiện trong mục **Thêm › Giới thiệu › Dự án GitHub đã sử dụng** không đồng nghĩa toàn bộ ứng dụng hay tính năng của dự án đó đã được đưa vào YomiHub. Phạm vi thực tế trên mã nguồn hiện tại:

| Dự án | Phạm vi thực tế trong YomiHub | Phần chưa tích hợp / Giới hạn |
| :--- | :--- | :--- |
| **Yomikiru** | Đã tích hợp một phần: phím tắt mở rộng (`A`, `D`, `Space`, `Home`, `End`) trong trình đọc truyện (*Cài đặt › Trình đọc*, mặc định tắt). | Ghép trang đôi và căn trang giữ nguyên bộ sẵn có của trình đọc YomiHub; không dùng runtime Electron/Node.js. |
| **Yomihon** | Đã tích hợp một phần: preset giãn dòng (`Gọn`, `Chuẩn`, `Thoáng`) và ước tính thời gian đọc theo từ/phút (WPM) trong trình đọc tiểu thuyết (*Cài đặt › Trình đọc tiểu thuyết*, mặc định tắt). | **Chế độ đọc dọc kiểu Nhật (Tate-gaki) chưa hỗ trợ**; không dùng giao diện web HTML riêng của Yomihon. |
| **Zenshin** | Đã tích hợp một phần: ngưỡng phần trăm hoàn thành để tự đồng bộ tracker khi xem video (mặc định `85%`, *Cài đặt › Hình trong hình (PiP)*). | Không dùng lõi torrent gắn hệ sinh thái riêng của Zenshin (YomiHub dùng engine torrent riêng). |
| **Nyora** | Mới có bộ phân tích manifest thử nghiệm (`NyoraDataBridge`) trong mã nguồn. | **Chưa dùng làm kho nguồn cài trực tiếp** do khác định dạng chỉ mục nguồn với trình nhập kho của YomiHub. |
| **Nuvio** | Đã tích hợp một phần: cử chỉ vuốt dọc hai bên trình phát (độ sáng / âm lượng), thời gian tua chạm đúp và tỉ lệ khung hình cho cửa sổ PiP. | Không dùng hệ thống tài khoản đám mây của Nuvio. |
| **Houdoku / Tiyo / Akat** | Mới liệt kê liên kết mã nguồn tham khảo trong *Dự án GitHub đã sử dụng*. | **Chưa port thành mô-đun chạy trực tiếp** trong ứng dụng. |
| **Frank Yomik** | Tích hợp dạng **client kết nối máy chủ FrankYomik tự dựng của người dùng** qua HTTP/LAN trong tính năng *Dịch ảnh*. | Không nhúng mô hình OCR/LLM nặng vào bộ cài ứng dụng; cần máy chủ của người dùng hoặc dùng bộ dịch có sẵn. |

## 🏁 Bắt đầu <a name = "getting_started"></a>
Phần này dành cho người muốn cài và dùng YomiHub. Muốn dựng từ mã nguồn, xem [Dựng và phát hành](#deployment).

### Yêu cầu hệ thống <a name="requirements"></a>
| Nền tảng | Yêu cầu |
| :--- | :--- |
| Android | Android 7.0 trở lên (bản `android6` riêng cho Android 6.0) |
| Android TV | Android TV 7.0 trở lên, điều khiển D-Pad |
| Samsung TV | Tizen 3.0 trở lên (Smart TV Samsung đời 2017+), điều khiển remote; gói `.wgt` phát hành chỉ cài trên TV có DUID trong chứng chỉ |
| Windows | Windows 10 / 11 x64 (nên có WebView2 Runtime để dùng trình duyệt tích hợp và vượt Cloudflare). **Không hỗ trợ** Windows 7/8/8.1, Windows 32-bit (x86) và Windows ARM32 (Flutter không hỗ trợ); Windows ARM64 chưa có bản nhị phân gốc – gói x64 chạy qua lớp giả lập trên Windows 11 ARM64 |

### Tải về và cài đặt <a name="download"></a>
1. Tải tệp đúng với máy của bạn trong bảng dưới. Cài đè lên bản cũ để giữ dữ liệu.
2. Nên so mã SHA-256 trước khi cài. Trên Windows:

```powershell
Get-FileHash .\YomiHub-0.7.5-windows-x64-Setup.exe -Algorithm SHA256
```

3. Mở ứng dụng, vào **Thêm › Tiện ích** để thêm kho tiện ích của bạn.

[Download — YomiHub v0.7.5](https://github.com/YomiHub-Project/YomiHub-Project/releases/latest)

Mã kiểm tra SHA-256 của từng tệp nằm trong [`SHA256SUMS-0.7.5.txt`](https://github.com/YomiHub-Project/YomiHub-Project/releases/download/v0.7.5/SHA256SUMS-0.7.5.txt). Tài liệu kỹ thuật đầy đủ: [`TECHNICAL_UPDATE_NOTES.md`](https://github.com/YomiHub-Project/YomiHub-Project/blob/main/TECHNICAL_UPDATE_NOTES.md).

| Nền tảng | Tệp tải về | Dung lượng | SHA-256 | Ghi chú |
| :--- | :--- | ---: | :--- | :--- |
| **Android 7.0+** | [YomiHub-0.7.5-arm64-v8a.apk](https://github.com/YomiHub-Project/YomiHub-Project/releases/download/v0.7.5/YomiHub-0.7.5-arm64-v8a.apk) | `179.2 MB` | `098d6f243003825ec4a1af68b52c8dff5bdc981b0089d401349c264d94910193` | Khuyên dùng (ARM 64-bit) |
| **Android 7.0+** | [YomiHub-0.7.5-armeabi-v7a.apk](https://github.com/YomiHub-Project/YomiHub-Project/releases/download/v0.7.5/YomiHub-0.7.5-armeabi-v7a.apk) | `176.6 MB` | `2224eff7c033dc7dfa32b2db6af736a7144ed839285feb023193ffd1c9356a96` | ARM 32-bit |
| **Android 7.0+** | [YomiHub-0.7.5-x86_64.apk](https://github.com/YomiHub-Project/YomiHub-Project/releases/download/v0.7.5/YomiHub-0.7.5-x86_64.apk) | `188.4 MB` | `7a739ce7c2e0af38003b112e10d01ffbf85b2b21e448256162ab4954f13c1b6c` | x86 64-bit |
| **Android 6.0** | [YomiHub-0.7.5-android6-arm64-v8a.apk](https://github.com/YomiHub-Project/YomiHub-Project/releases/download/v0.7.5/YomiHub-0.7.5-android6-arm64-v8a.apk) | `188.0 MB` | `551f1f443521fdbf760fc6a8f94b4cd888cc4faa951281798e81ecb16921c55e` | Android 6.0 ARM 64-bit |
| **Android 6.0** | [YomiHub-0.7.5-android6-armeabi-v7a.apk](https://github.com/YomiHub-Project/YomiHub-Project/releases/download/v0.7.5/YomiHub-0.7.5-android6-armeabi-v7a.apk) | `177.2 MB` | `e1b58da9bf7e488a4eb49c4a8d595bccd13c8f167d539a3a047fa4783f6f14b6` | Android 6.0 ARM 32-bit |
| **Android 6.0** | [YomiHub-0.7.5-android6-x86_64.apk](https://github.com/YomiHub-Project/YomiHub-Project/releases/download/v0.7.5/YomiHub-0.7.5-android6-x86_64.apk) | `198.2 MB` | `fb3b14f0fdb5f0ee0366343dd51a07aeeccc45c5d2510c0380a10174e9ca6f4e` | Android 6.0 x86 64-bit |
| **Android TV (`YumiHub Android TV`)** | [YumiHub-Android-TV-0.7.5-arm64-v8a.apk](https://github.com/YomiHub-Project/YomiHub-Project/releases/download/v0.7.5/YumiHub-Android-TV-0.7.5-arm64-v8a.apk) | `178.0 MB` | `68ed153aed5d4eba2315bc6460625da599dcc4a81a7d30b882805764b8e99230` | ARM 64-bit (chỉ Phim & Anime) |
| **Android TV (`YumiHub Android TV`)** | [YumiHub-Android-TV-0.7.5-armeabi-v7a.apk](https://github.com/YomiHub-Project/YomiHub-Project/releases/download/v0.7.5/YumiHub-Android-TV-0.7.5-armeabi-v7a.apk) | `175.3 MB` | `d4c4c4fbd37db4fb26e737a652f19511fa2033888dc85bed93064374dd5aec34` | ARM 32-bit (chỉ Phim & Anime) |
| **Android TV (`YumiHub Android TV`)** | [YumiHub-Android-TV-0.7.5-x86_64.apk](https://github.com/YomiHub-Project/YomiHub-Project/releases/download/v0.7.5/YumiHub-Android-TV-0.7.5-x86_64.apk) | `187.2 MB` | `e8c927dc5c520a267042cfd5902e877f9d2258f665e08e7be993cd431c18be9f` | x86 64-bit (chỉ Phim & Anime) |
| **Samsung TV (Tizen 3.0+)** | [YumiHub-SamsungTV-0.7.5.wgt](https://github.com/YomiHub-Project/YomiHub-Project/releases/download/v0.7.5/YumiHub-SamsungTV-0.7.5.wgt) | `5.3 MB` | `eb8ea733b13fea0c6fadc333c076ba89da81cb4b643d81ffc5552111ec5d2c62` | Bản xem trước (chỉ TV có DUID trong chứng chỉ; [mã nguồn tizen/](https://github.com/YomiHub-Project/YomiHub-Project/tree/main/tizen)) |
| **Samsung TV (Tizen 3.0+)** | [YumiHub-SamsungTV-0.7.5.wgt.sha256](https://github.com/YomiHub-Project/YomiHub-Project/releases/download/v0.7.5/YumiHub-SamsungTV-0.7.5.wgt.sha256) | `0.1 KB` | `64770b60a8ea161207d7ffbcb4369df44fc34722aa395b6b49a99d6fcedee00c` | Mã kiểm tra SHA-256 riêng cho gói `.wgt` |
| **Windows 10/11 x64** | [YomiHub-0.7.5-windows-x64-Setup.exe](https://github.com/YomiHub-Project/YomiHub-Project/releases/download/v0.7.5/YomiHub-0.7.5-windows-x64-Setup.exe) | `278.8 MB` | `a2e2234949b2fa86a4537e0fecd9080725e1551b8a00c7ce20736381875ebc9c` | Trình cài đặt x64 (kèm M-Extension-Server + Java + ApkBridge) |
| **Windows 10/11 x64** | [YomiHub-0.7.5-windows-x64.zip](https://github.com/YomiHub-Project/YomiHub-Project/releases/download/v0.7.5/YomiHub-0.7.5-windows-x64.zip) | `278.5 MB` | `daeac7111462e5fd6c1445b1d73aa6277bd657568ba2a3f3fff4787e6f4672a6` | Bản portable ZIP x64 (kèm M-Extension-Server + Java + ApkBridge) |
| **Windows 10/11 x64** | [YomiHub-0.7.5-windows-x64.appxbundle](https://github.com/YomiHub-Project/YomiHub-Project/releases/download/v0.7.5/YomiHub-0.7.5-windows-x64.appxbundle) | `287.1 MB` | `941958cbcbff4aae4f44be112166909fe4dc92cf842f08a0de6d4862289f66fa` | Gói AppX ký số (chạy `Install-YomiHub.bat` quyền Admin để cài `YomiHub-RootCA.cer`) |
| **Windows 10/11 x64 (AppX)** | [YomiHub-RootCA.cer](https://github.com/YomiHub-Project/YomiHub-Project/releases/download/v0.7.5/YomiHub-RootCA.cer) | `0.8 KB` | `a9bb1c0d81675c183481ea35fac290cbc907b62154d27d63a323396db8019950` | Chứng chỉ gốc cho gói `.appxbundle` |
| **Windows 10/11 x64 (AppX)** | [Install-YomiHub.bat](https://github.com/YomiHub-Project/YomiHub-Project/releases/download/v0.7.5/Install-YomiHub.bat) | `0.4 KB` | `f7c707df965d263208b9f89291d0b73b25fb7d9e4954a034d7aabb38261b5698` | Tệp chạy trình cài đặt AppX (Run as Administrator) |
| **Windows 10/11 x64 (AppX)** | [Install-YomiHub.ps1](https://github.com/YomiHub-Project/YomiHub-Project/releases/download/v0.7.5/Install-YomiHub.ps1) | `1.1 KB` | `c67098ee9227d2e344782527f0a43009bbf410f1c3100eaf9a99c6fc9c7df4bf` | Script PowerShell cài chứng chỉ & gói `.appxbundle` |
| **Kiểm tra & Ghi chú** | [SHA256SUMS-0.7.5.txt](https://github.com/YomiHub-Project/YomiHub-Project/releases/download/v0.7.5/SHA256SUMS-0.7.5.txt) | `1.7 KB` | `86d0272e24fbfd4adaf5b59dcc1b80d015893340ac171fbbe1dae64ac6973bf4` | Bảng SHA-256 chuẩn cho các tệp phát hành |
| **Kiểm tra & Ghi chú** | [YomiHub-0.7.5-changelog.md](https://github.com/YomiHub-Project/YomiHub-Project/releases/download/v0.7.5/YomiHub-0.7.5-changelog.md) | `24.6 KB` | `c981bf3f533d2ab351bf3d4a6cbdd8f15231c424541413827a554fcc8e6f6ce8` | Nhật ký thay đổi song ngữ VI + EN |

### Samsung TV (Tizen 3.0+), bản xem trước <a name="samsung-tv"></a>
- **Phạm vi:** Tizen Web App (`.wgt`, thuần ES5, chạy trên TV đời 2017+ / Tizen 3.0+) chỉ gồm **Phim & Điện ảnh**, thanh bên **Thư viện · Thông báo · Cập nhật · Duyệt · Thêm**, nhớ vị trí xem, hỗ trợ Mẫu Thư Viện / Mẫu Extension kèm công tắc Cũ/Mới, chọn chất lượng video mặc định và nhập thư viện từ tệp sao lưu `.backup` / `.backup.db` của YomiHub.
- **Tiện ích ngay trên TV (mới ở 0.7.5):** dịch vụ nền `service/bridge.js` (chạy bằng Node.js có sẵn của TV) và bộ chạy tiện ích ES5 trong Web Worker kèm **41 nguồn phim** dựng từ kho 0.1.4. Thử trên máy tính ngày 28/12/2026: 22 trong 31 nguồn không phải 18+ lấy được phim; các nguồn còn lại bị trang nguồn chặn hoặc không kết nối được. Trên TV thật UA55MU6500 (Tizen 3.0): cả 41 nguồn nạp được, kênh trực tiếp có hình và tiếng. Giới hạn hiện tại: nguồn HTTP/2 như `streamc.xyz` (NguonC, MotPhim) chưa phát được qua Node 4.4.3 của Tizen 3.0, video có tệp tiếng riêng phát không có tiếng, tập chỉ có trình phát web (`yhweb:`), `xpath` và WebView chưa hỗ trợ.
- **Điều khiển remote Samsung:** mũi tên D-pad / OK / Return, Play/Pause/Stop/tua lùi-tới, 4 phím màu **A–D** (Đỏ = Thư viện, Xanh lá = Cập nhật, Vàng = Duyệt, Xanh dương = Thêm).
- **Trạng thái & cài đặt:** hiện là **bản xem trước**, chưa có trên Samsung Apps. Gói `YumiHub-SamsungTV-0.7.5.wgt` trong Release chỉ cài được trên TV có mã DUID nằm trong chứng chỉ Samsung đã ký gói — hiện là Samsung UA55MU6500 (đời 2017, Tizen 3.0); TV khác cần ký lại gói bằng chứng chỉ có DUID của TV đó từ [`tizen/`](https://github.com/YomiHub-Project/YomiHub-Project/tree/main/tizen) qua Tizen Studio CLI và cài thử qua **Developer Mode** (`1 2 3 4 5` trong mục Apps trên TV, kết nối `sdb connect <IP>:26101`).

## 🔧 Kiểm thử <a name = "tests"></a>
Kết quả và ảnh kiểm thử của từng bản nằm trong thư mục [`tests/`](https://github.com/YomiHub-Project/YomiHub-Project/tree/main/tests).

### Kiểm thử chức năng
Các bài trong `overlay/test/` kiểm giao diện, sao lưu, nguồn phim, nhật ký và các lỗi đã sửa. Lệnh dưới đồng bộ mã vào thư mục dựng rồi chạy toàn bộ:

```powershell
.\scripts\pipeline\run_075_main.ps1 -RunSteps sync,test
```

Bản Samsung TV có bộ kiểm riêng cho cầu mạng trên TV:

```powershell
node tizen\tools\test\bridge.test.mjs
```

### Kiểm tra mã
Phân tích mã Dart trong thư mục dựng, và kiểm mã Samsung TV chỉ dùng cú pháp ES5 mà TV đời 2017 chạy được:

```powershell
flutter analyze
node tizen\tools\check_es5.mjs
```

## 🎈 Sử dụng <a name="usage"></a>
1. Tải bản phù hợp ở mục [Tải về & Cài đặt](#download), cài đè lên bản cũ để giữ nguyên dữ liệu.
2. Mở **Thêm › Tiện ích** (Extensions) và thêm kho tiện ích của bạn (có thể dán nhiều URL cùng lúc); YomiHub không kèm sẵn nội dung.
3. Duyệt nguồn, thêm truyện/phim vào **Danh Mục** trong Thư viện; bố cục Mẫu Thư Viện và Mẫu Extension mặc định bật (có thể chỉnh **Kích thước lưới** ngay trong bố cục mẫu hoặc chuyển về bố cục cũ trong **Cài đặt › Giao diện**).
4. Mở nút **Thông báo** (quả chuông) ngay dưới/sau Thư viện để xem lại mọi thông báo hệ thống mà không bị che nội dung đang đọc hoặc xem.
5. Bật/tắt nhóm tính năng (Comic, Film & Movie, Novel, Booru, Tủ Sách…) trong phần cài đặt.
6. Sao lưu: dùng nút **Sao lưu nhanh** ở Thư viện hoặc màn Sao Lưu & Đồng Bộ (tệp cục bộ, Google Drive, OneDrive, Dropbox, TeraBox, MediaFire, Telegram, Rclone, WebDAV).
7. Xem [Hướng dẫn](https://yomihub-project.github.io/Yomi-Website/guide.html) để biết chi tiết từng tính năng (bao gồm mục [Samsung TV (Tizen)](https://yomihub-project.github.io/Yomi-Website/guide.html#samsung-tv)).

## 🚀 Dựng và phát hành <a name = "deployment"></a>
Mã riêng của YomiHub nằm ở `overlay/` và được chép lên mã gốc Mangayomi trong một thư mục dựng riêng, nên không chạy `flutter run` trực tiếp ở gốc kho. Công cụ cần có, khoá ký và cách dựng từng nền tảng: [BUILDING.md](BUILDING.md).

```powershell
.\scripts\pipeline\run_075_main.ps1 -RunSteps sync,apk,tv
```

Sản phẩm nằm trong `output\0.7.5\`. Bản phát hành chính thức chỉ có ở [Releases](https://github.com/YomiHub-Project/YomiHub-Project/releases).

## ⛏️ Công nghệ <a name = "built_using"></a>
- [Flutter](https://flutter.dev/) - Giao diện và ứng dụng Android, Android TV, Windows
- [Mangayomi](https://github.com/kodjodevf/mangayomi) - Mã nền của ứng dụng
- [Isar Community](https://github.com/isar-community/isar-community) - Cơ sở dữ liệu trên máy
- [media_kit](https://github.com/media-kit/media-kit) / [mpv](https://mpv.io/) - Trình phát phim
- [Rust](https://www.rust-lang.org/) - Thư viện mạng và xử lý ảnh
- [Tizen Web App](https://developer.samsung.com/smarttv/develop) - Bản Samsung TV

## ✍️ Tác giả <a name = "authors"></a>
<a name="maintainers"></a>
- Tổ chức phát triển & bảo trì: [@YomiHub-Project](https://github.com/YomiHub-Project)
- Báo cáo sự cố và trao đổi kỹ thuật: [GitHub Issues](https://github.com/YomiHub-Project/YomiHub-Project/issues)

Xem thêm [những người đã đóng góp](https://github.com/YomiHub-Project/YomiHub-Project/contributors).

## 🎉 Ghi nhận <a name = "acknowledgement"></a>
<a name="acknowledgements"></a>
- Xây dựng trên [Mangayomi](https://github.com/kodjodevf/mangayomi) và cộng đồng tiện ích Mihon/Aniyomi/Kotatsu.
- Danh sách đầy đủ dự án GitHub và tài liệu tham khảo có trong ứng dụng: **Thêm › Giới thiệu › Dự án GitHub đã sử dụng**.
- Phụ đề từ [TheSubtitleDB](https://thesubtitledb.org): This product uses the TSDB API but is not endorsed by or affiliated with TSDB.
- Các nhà cung cấp dịch vụ tuỳ chọn (Google, Microsoft, Dropbox, Telegram, AniList, MyAnimeList…) thuộc chính sách của từng bên.

### Giấy phép <a name="license"></a>
Phát hành theo [GNU GPL v3.0](LICENSE). YomiHub không lưu trữ nội dung; mọi nội dung đến từ các tiện ích do người dùng tự thêm.

### Liên hệ và liên kết <a name="contact"></a>
<a name="links"></a>
Kênh chính thức: [GitHub Issues](https://github.com/YomiHub-Project/YomiHub-Project/issues) và tổ chức [YomiHub-Project](https://github.com/YomiHub-Project). Website: [GitHub Pages](https://yomihub-project.github.io/Yomi-Website/) · [WordPress](https://yomihubproject.wordpress.com/). Chính sách quyền riêng tư: [privacy](https://yomihub-project.github.io/Yomi-Website/privacy.html).

- [Trang chủ (GitHub Pages)](https://yomihub-project.github.io/Yomi-Website/)
- [Website WordPress (bản sao)](https://yomihubproject.wordpress.com/)
- [Tải về](https://yomihub-project.github.io/Yomi-Website/download.html)
- [Hướng dẫn](https://yomihub-project.github.io/Yomi-Website/guide.html)
- [Chính sách quyền riêng tư](https://yomihub-project.github.io/Yomi-Website/privacy.html)
- [Báo lỗi](https://github.com/YomiHub-Project/YomiHub-Project/issues)
