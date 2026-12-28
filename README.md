<p align="center">
  <img width="160" height="160" src="https://raw.githubusercontent.com/YomiHub-Project/Yomi-Logo/main/YomiHub.png" alt="Logo YomiHub">
</p>
<h1 align="center">YomiHub</h1>
<p align="center">Đọc truyện, xem phim và quản lý tủ sách trong một ứng dụng đa nền tảng.</p>
<p align="center">
  <a href="https://github.com/YomiHub-Project/YomiHub-Project/releases/latest"><img src="https://img.shields.io/badge/Download-YomiHub_v0.7.4-blue?style=for-the-badge&logo=github" alt="Download YomiHub v0.7.4"></a>
  <a href="LICENSE"><img src="https://img.shields.io/badge/License-GPLv3-green?style=for-the-badge" alt="License GNU GPL v3.0"></a>
</p>

## 📝 Mục lục

- [Giới thiệu](#about)
- [Tính năng](#features)
- [Phạm vi tích hợp dự án tham khảo](#integrations)
- [Tải về & Cài đặt (Install)](#download)
- [Samsung TV (Tizen 3.0+) — bản xem trước](#samsung-tv)
- [Yêu cầu hệ thống](#requirements)
- [Sử dụng (Usage)](#usage)
- [Lộ trình](#roadmap)
- [Nhóm duy trì (Maintainers)](#maintainers)
- [Đóng góp (Contributing)](#contributing)
- [Giấy phép (License)](#license)
- [Liên hệ](#contact)
- [Lời cảm ơn](#acknowledgements)
- [Liên kết](#links)

## 🧐 Giới thiệu <a name="about"></a>

YomiHub tập hợp trình đọc truyện tranh, trình phát phim/anime, trình đọc sách (tiểu thuyết, EPUB, PDF) và các công cụ quản lý bộ sưu tập trên Android, Android TV, Samsung TV (Tizen) và Windows 10/11. Bạn có thể bật hoặc tắt từng nhóm tính năng phù hợp với nhu cầu sử dụng.

## ✨ Tính năng <a name="features"></a>

- **Comic:** trình đọc truyện tranh trong ứng dụng, hỗ trợ lật trang, tự xử lý an toàn khi chương trả về 0 trang và đồng bộ dấu trang ngay khi đóng hộp danh sách chương.
- **Film & Movie:** trình phát phim và anime (`libmpv` / `ExoPlayer`), hỗ trợ giao diện điều khiển D-pad trên TV, cầu HTTP/2 `/yh_h2` (ví dụ `streamc.xyz`) và định tuyến DNS-over-HTTPS (`/yh_seg`).
- **Novel và sách trên máy:** trình đọc tiểu thuyết (có đọc to TTS và dịch), trình đọc EPUB/MOBI và PDF.
- **Google Play Books:** màn hình Google Play Sách tích hợp.
- **Booru:** màn hình duyệt ảnh Booru và phần cài đặt riêng.
- **Tủ Sách Cá Nhân:** quản lý bộ sưu tập sách, quét mã (QR, EAN-13, EAN-8, UPC-A, UPC-E, Code 128, Code 39, DataMatrix), nhập và xuất CSV.
- **Thông báo tập trung (Quả chuông):** nút Thông báo đặt ngay dưới/sau Thư viện, gom toàn bộ thông báo và cảnh báo vào trung tâm thông báo (`YhNotificationCenter`) để không che nội dung đang đọc hoặc xem.
- **Bố cục Mẫu Thư Viện & Mẫu Extension:** bật mặc định trên cả 3 kiểu giao diện (*Old*, *Shiori*, *New Version*) kèm công tắc chuyển về bố cục cũ trong *Cài đặt › Giao diện*, và hỗ trợ *Bộ lọc mới* dạng ô chọn 3 trạng thái.
- **Sao lưu & Đồng bộ:** sao lưu cục bộ có tùy chọn từng mục, nút **Sao lưu nhanh** ở Thư viện và giao diện sao lưu đám mây (Google Drive, OneDrive, Dropbox, TeraBox, MediaFire, Telegram Bot, Rclone, WebDAV); Google Drive, OneDrive, Dropbox, TeraBox có 2 tùy chọn kết nối (đăng nhập tài khoản hoặc Client ID riêng); tự cắt tỉa bản cũ theo "Số bản sao lưu giữ lại".
- **Trình duyệt tích hợp & Mạng:** mở trang web trong ứng dụng, chặn quảng cáo (AdBlock), vượt Cloudflare qua WebView và cấu hình VPN/DNS (Tor, WARP, WireGuard, OpenVPN, VPN Gate, Xray, DoH).
- **Tùy chỉnh & Plugin tính năng:** bật/tắt nhóm tính năng trong phần cài đặt; 7 gói plugin tính năng (Bộ lọc, Truyện tranh, Phim, Tiểu thuyết, Booru, Tủ Sách, VPN — TV hiển thị 3 plugin Phim/Bộ lọc/VPN) tải và cập nhật dữ liệu từ repo riêng.
- **Tiện ích khác:** tạo/quét mã QR và mã vạch, tìm ảnh (Google Lens, SauceNAO), widget Android, chia sẻ mạng LAN (AirDrop & Quicksharing), Health Connect, tìm phụ đề và nhật ký ứng dụng `YomiHub-log.txt`.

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

**Có gì mới ở 0.7.3.1** (chi tiết: [YomiHub-0.7.3.1-changelog.md](https://github.com/YomiHub-Project/YomiHub-Project/releases/download/v0.7.3.1/YomiHub-0.7.3.1-changelog.md)):
- **Logo gốc giữ tấm nền trắng:** các icon chính (Android, Android TV, Windows `.ico`/Appx, Samsung TV, trong ứng dụng; trừ biểu tượng đơn sắc Android 13+) dựng lại từ đúng `YomiHub.png` / `YomiHub_result.ico` của [Yomi-Logo](https://github.com/YomiHub-Project/Yomi-Logo), theo bảng kích thước chuẩn. Màn chờ khởi động bo tròn dần nhưng hiện trọn logo gốc.
- **Thông báo nằm trong Hoạt động:** một mục "Hoạt động" ngay sau Thư viện với tab Thông báo · Cập nhật · Lịch sử (giao diện Mới, khi còn ít nhất 2 mục đang bật).
- **Trang tiện ích theo mẫu mới** có lại nút Cài đặt tiện ích, Mở trong trình duyệt tích hợp và nút **Short** khi tiện ích được nhận diện có Short Video.
- **Android TV:** logo ở thanh bên dùng ảnh gốc; huy hiệu Cập nhật không còn đếm chương mới của Truyện tranh/Tiểu thuyết (không có trên TV).

Các bản cũ hơn: xem changelog trong [trang Releases](https://github.com/YomiHub-Project/YomiHub-Project/releases).

**YumiHub Android TV** và **YumiHub Samsung TV** chỉ tập trung vào phim/anime. Comic, Novel, Google Play Books, Booru và Tủ Sách Cá Nhân được ẩn khỏi trải nghiệm TV.

## 🧩 Phạm vi tích hợp các dự án tham khảo <a name="integrations"></a>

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

## ⬇️ Tải về & Cài đặt (Install) <a name="download"></a>

[Download — YomiHub v0.7.4](https://github.com/YomiHub-Project/YomiHub-Project/releases/latest)

Mã kiểm tra SHA-256 của từng tệp nằm trong [`SHA256SUMS-0.7.4.txt`](https://github.com/YomiHub-Project/YomiHub-Project/releases/download/v0.7.4/SHA256SUMS-0.7.4.txt). Tài liệu kỹ thuật đầy đủ: [`TECHNICAL_UPDATE_NOTES.md`](https://github.com/YomiHub-Project/YomiHub-Project/blob/main/TECHNICAL_UPDATE_NOTES.md).

| Nền tảng | Tệp tải về | Dung lượng | SHA-256 | Ghi chú |
| :--- | :--- | ---: | :--- | :--- |
| **Android 7.0+** | [YomiHub-0.7.4-arm64-v8a.apk](https://github.com/YomiHub-Project/YomiHub-Project/releases/download/v0.7.4/YomiHub-0.7.4-arm64-v8a.apk) | `179.1 MB` | `d7a4d4d3daf7351f7852eb11d9e0fa839e0a17c22310268b13c26b67922edd6f` | Khuyên dùng (ARM 64-bit) |
| **Android 7.0+** | [YomiHub-0.7.4-armeabi-v7a.apk](https://github.com/YomiHub-Project/YomiHub-Project/releases/download/v0.7.4/YomiHub-0.7.4-armeabi-v7a.apk) | `176.5 MB` | `0d9c62abb7c996c7882965698fed0ba711e9b9020a5317db4fa1cb8f9bc5192a` | ARM 32-bit |
| **Android 7.0+** | [YomiHub-0.7.4-x86_64.apk](https://github.com/YomiHub-Project/YomiHub-Project/releases/download/v0.7.4/YomiHub-0.7.4-x86_64.apk) | `188.3 MB` | `2465a801d12934542107132943cfe7407839c941bee16c9efa6da2efa477e02d` | x86 64-bit |
| **Android 6.0** | [YomiHub-0.7.4-android6-arm64-v8a.apk](https://github.com/YomiHub-Project/YomiHub-Project/releases/download/v0.7.4/YomiHub-0.7.4-android6-arm64-v8a.apk) | `187.9 MB` | `c62eea3f9f0bf28575c284d2ca4f5c25dc5d4522fb8fd92c29b57e7f14c303db` | Android 6.0 ARM 64-bit |
| **Android 6.0** | [YomiHub-0.7.4-android6-armeabi-v7a.apk](https://github.com/YomiHub-Project/YomiHub-Project/releases/download/v0.7.4/YomiHub-0.7.4-android6-armeabi-v7a.apk) | `177.1 MB` | `bad7dadab955049d1f3c111a3a21c72f7def81eb623d888fb5b2da4b96fc8428` | Android 6.0 ARM 32-bit |
| **Android 6.0** | [YomiHub-0.7.4-android6-x86_64.apk](https://github.com/YomiHub-Project/YomiHub-Project/releases/download/v0.7.4/YomiHub-0.7.4-android6-x86_64.apk) | `198.1 MB` | `d57205f37f88ecd8adfb5a83c17f09a755b849eeee27df94015eb15245fc29f8` | Android 6.0 x86 64-bit |
| **Android TV (`YumiHub Android TV`)** | [YumiHub-Android-TV-0.7.4-arm64-v8a.apk](https://github.com/YomiHub-Project/YomiHub-Project/releases/download/v0.7.4/YumiHub-Android-TV-0.7.4-arm64-v8a.apk) | `177.9 MB` | `ed7c9d8cc7540d31d0a1b37f5c184b08d9c4c5f47e2d70c3d46473f4e7a462b9` | ARM 64-bit (chỉ Phim & Anime) |
| **Android TV (`YumiHub Android TV`)** | [YumiHub-Android-TV-0.7.4-armeabi-v7a.apk](https://github.com/YomiHub-Project/YomiHub-Project/releases/download/v0.7.4/YumiHub-Android-TV-0.7.4-armeabi-v7a.apk) | `175.2 MB` | `0a400fead65b5a8ab5d60ccc71975949b29f685896885e26c450381347c91fef` | ARM 32-bit (chỉ Phim & Anime) |
| **Android TV (`YumiHub Android TV`)** | [YumiHub-Android-TV-0.7.4-x86_64.apk](https://github.com/YomiHub-Project/YomiHub-Project/releases/download/v0.7.4/YumiHub-Android-TV-0.7.4-x86_64.apk) | `187.1 MB` | `d7fe2f0645ec21ffb255380bf292eb59b600e78e4ba443dcc3e026c6a21642a4` | x86 64-bit (chỉ Phim & Anime) |
| **Samsung TV (Tizen 3.0+)** | [YumiHub-SamsungTV-0.7.4.wgt](https://github.com/YomiHub-Project/YomiHub-Project/releases/download/v0.7.4/YumiHub-SamsungTV-0.7.4.wgt) | `1.3 MB` | `5455fa50ddda597ed1ef49684431f12a0f5f61642af54c4de31a4a602605c4b0` | Bản xem trước (chỉ TV có DUID trong chứng chỉ; [mã nguồn tizen/](https://github.com/YomiHub-Project/YomiHub-Project/tree/main/tizen)) |
| **Samsung TV (Tizen 3.0+)** | [YumiHub-SamsungTV-0.7.4.wgt.sha256](https://github.com/YomiHub-Project/YomiHub-Project/releases/download/v0.7.4/YumiHub-SamsungTV-0.7.4.wgt.sha256) | `0.1 KB` | `bfaf171d803562cb53d3a7fd72cfd7b4404dc3c61cf0fe2fa87a2d016cb61912` | Mã kiểm tra SHA-256 riêng cho gói `.wgt` |
| **Windows 10/11 x64** | [YomiHub-0.7.4-windows-x64-Setup.exe](https://github.com/YomiHub-Project/YomiHub-Project/releases/download/v0.7.4/YomiHub-0.7.4-windows-x64-Setup.exe) | `278.7 MB` | `1360881e7b8f74096086b061666ed61352fb8d2af1dadb269704b1aeb73b9606` | Trình cài đặt x64 (kèm M-Extension-Server + Java + ApkBridge) |
| **Windows 10/11 x64** | [YomiHub-0.7.4-windows-x64.zip](https://github.com/YomiHub-Project/YomiHub-Project/releases/download/v0.7.4/YomiHub-0.7.4-windows-x64.zip) | `278.4 MB` | `c1892adf82e3486d138e0771b9c62ee42f89fdd1c92bff161adcbd47f72bf53a` | Bản portable ZIP x64 (kèm M-Extension-Server + Java + ApkBridge) |
| **Windows 10/11 x64** | [YomiHub-0.7.4-windows-x64.appxbundle](https://github.com/YomiHub-Project/YomiHub-Project/releases/download/v0.7.4/YomiHub-0.7.4-windows-x64.appxbundle) | `286.9 MB` | `fd723d8a78eee77752f219489d313f1e64428623fbed790d9e2b7895a6a627ab` | Gói AppX ký số (chạy `Install-YomiHub.bat` quyền Admin để cài `YomiHub-RootCA.cer`) |
| **Windows 10/11 x64 (AppX)** | [YomiHub-RootCA.cer](https://github.com/YomiHub-Project/YomiHub-Project/releases/download/v0.7.4/YomiHub-RootCA.cer) | `0.8 KB` | `a9bb1c0d81675c183481ea35fac290cbc907b62154d27d63a323396db8019950` | Chứng chỉ gốc cho gói `.appxbundle` |
| **Windows 10/11 x64 (AppX)** | [Install-YomiHub.bat](https://github.com/YomiHub-Project/YomiHub-Project/releases/download/v0.7.4/Install-YomiHub.bat) | `0.4 KB` | `f7c707df965d263208b9f89291d0b73b25fb7d9e4954a034d7aabb38261b5698` | Tệp chạy trình cài đặt AppX (Run as Administrator) |
| **Windows 10/11 x64 (AppX)** | [Install-YomiHub.ps1](https://github.com/YomiHub-Project/YomiHub-Project/releases/download/v0.7.4/Install-YomiHub.ps1) | `1.1 KB` | `c67098ee9227d2e344782527f0a43009bbf410f1c3100eaf9a99c6fc9c7df4bf` | Script PowerShell cài chứng chỉ & gói `.appxbundle` |
| **Kiểm tra & Ghi chú** | [SHA256SUMS-0.7.4.txt](https://github.com/YomiHub-Project/YomiHub-Project/releases/download/v0.7.4/SHA256SUMS-0.7.4.txt) | `1.7 KB` | `95669caa062540acbb3db7ae1491ac0c53e7bac95c642318bd224e2e37c1d57c` | Bảng SHA-256 chuẩn cho các tệp phát hành |
| **Kiểm tra & Ghi chú** | [YomiHub-0.7.4-changelog.md](https://github.com/YomiHub-Project/YomiHub-Project/releases/download/v0.7.4/YomiHub-0.7.4-changelog.md) | `11.9 KB` | `84d4a890259b26abab8952269acc4480e0759e7605a3f89953b0422c29313a90` | Nhật ký thay đổi song ngữ VI + EN |

## 📺 Samsung TV (Tizen 3.0+) — bản xem trước <a name="samsung-tv"></a>

- **Phạm vi:** Tizen Web App (`.wgt`, thuần ES5, chạy trên TV đời 2017+ / Tizen 3.0+) chỉ gồm **Phim & Điện ảnh**, thanh bên **Thư viện · Thông báo · Cập nhật · Duyệt · Thêm**, nhớ vị trí xem, hỗ trợ Mẫu Thư Viện / Mẫu Extension kèm công tắc Cũ/Mới, chọn chất lượng video mặc định và nhập thư viện từ tệp sao lưu `.backup` / `.backup.db` của YomiHub.
- **Điều khiển remote Samsung:** mũi tên D-pad / OK / Return, Play/Pause/Stop/tua lùi-tới, 4 phím màu **A–D** (Đỏ = Thư viện, Xanh lá = Cập nhật, Vàng = Duyệt, Xanh dương = Thêm).
- **Trạng thái & cài đặt:** hiện là **bản xem trước**, chưa có trên Samsung Apps. Gói `YumiHub-SamsungTV-0.7.4.wgt` trong Release chỉ cài được trên TV có mã DUID nằm trong chứng chỉ Samsung đã ký gói — hiện là Samsung UA55MU6500 (đời 2017, Tizen 3.0); TV khác cần ký lại gói bằng chứng chỉ có DUID của TV đó từ [`tizen/`](https://github.com/YomiHub-Project/YomiHub-Project/tree/main/tizen) qua Tizen Studio CLI và cài thử qua **Developer Mode** (`1 2 3 4 5` trong mục Apps trên TV, kết nối `sdb connect <IP>:26101`).

## 📋 Yêu cầu hệ thống <a name="requirements"></a>

| Nền tảng | Yêu cầu |
| :--- | :--- |
| Android | Android 7.0 trở lên (bản `android6` riêng cho Android 6.0) |
| Android TV | Android TV 7.0 trở lên, điều khiển D-Pad |
| Samsung TV | Tizen 3.0 trở lên (Smart TV Samsung đời 2017+), điều khiển remote; gói `.wgt` phát hành chỉ cài trên TV có DUID trong chứng chỉ |
| Windows | Windows 10 / 11 x64 (nên có WebView2 Runtime để dùng trình duyệt tích hợp và vượt Cloudflare). **Không hỗ trợ** Windows 7/8/8.1, Windows 32-bit (x86) và Windows ARM32 (Flutter không hỗ trợ); Windows ARM64 chưa có bản nhị phân gốc – gói x64 chạy qua lớp giả lập trên Windows 11 ARM64 |

## 🎈 Sử dụng (Usage) <a name="usage"></a>

1. Tải bản phù hợp ở mục [Tải về & Cài đặt](#download), cài đè lên bản cũ để giữ nguyên dữ liệu.
2. Mở **Thêm › Tiện ích** (Extensions) và thêm kho tiện ích của bạn (có thể dán nhiều URL cùng lúc); YomiHub không kèm sẵn nội dung.
3. Duyệt nguồn, thêm truyện/phim vào **Danh Mục** trong Thư viện; bố cục Mẫu Thư Viện và Mẫu Extension mặc định bật (có thể chuyển về bố cục cũ trong **Cài đặt › Giao diện**).
4. Mở nút **Thông báo** (quả chuông) ngay dưới/sau Thư viện để xem lại mọi thông báo hệ thống mà không bị che nội dung đang đọc hoặc xem.
5. Bật/tắt nhóm tính năng (Comic, Film & Movie, Novel, Booru, Tủ Sách…) trong phần cài đặt.
6. Sao lưu: dùng nút **Sao lưu nhanh** ở Thư viện hoặc màn Sao Lưu & Đồng Bộ (tệp cục bộ, Google Drive, OneDrive, Dropbox, TeraBox, MediaFire, Telegram, Rclone, WebDAV).
7. Xem [Hướng dẫn](https://yomihub-project.github.io/Yomi-Website/guide.html) để biết chi tiết từng tính năng (bao gồm mục [Samsung TV (Tizen)](https://yomihub-project.github.io/Yomi-Website/guide.html#samsung-tv)).

## 🛣️ Lộ trình <a name="roadmap"></a>

Các hạng mục còn mở cho các phiên bản tiếp theo:

- [ ] Ứng dụng phụ thuộc trực tiếp vào 7 package plugin (hiện mã vẫn dựng từ mã nguồn chính; dữ liệu plugin đã tải/cập nhật được).
- [ ] Đăng nhập Microsoft/Dropbox/TeraBox bằng tài khoản không cần Client ID: chờ đăng ký ứng dụng của nhà phát triển (Azure, Dropbox production, TeraBox Open Platform).
- [ ] Đưa YumiHub Samsung TV lên Samsung Apps (hiện gói `.wgt` chỉ cài được trên TV có DUID trong chứng chỉ).
- [ ] Windows ARM64 gốc (Flutter/Isar/`libmpv`/JRE chưa có bản nhị phân ARM64 gốc; gói x64 chạy qua giả lập trên Windows 11 ARM64).
- [ ] Android 6: một số nguồn vẫn bị giới hạn TLS.
- [ ] Giao diện Mangayomi v0.9.96 nguyên khối (cần Flutter 3.50) và nâng Isar 4.
- [ ] Yomihon đọc dọc (Tate-gaki), Nyora làm kho nguồn.

Đề xuất mới: mở [Issue](https://github.com/YomiHub-Project/YomiHub-Project/issues).

## 👤 Nhóm duy trì (Maintainers) <a name="maintainers"></a>

- Tổ chức phát triển & bảo trì: [@YomiHub-Project](https://github.com/YomiHub-Project)
- Báo cáo sự cố và trao đổi kỹ thuật: [GitHub Issues](https://github.com/YomiHub-Project/YomiHub-Project/issues)

## 🤝 Đóng góp (Contributing) <a name="contributing"></a>

Báo lỗi và góp ý qua [GitHub Issues](https://github.com/YomiHub-Project/YomiHub-Project/issues): ghi phiên bản (dòng `[YH …]` trong nhật ký), nền tảng, các bước tái hiện; **che** `api_key`, token, mật khẩu trước khi đính kèm log. Muốn gửi mã: fork, tạo nhánh, mở Pull Request; hướng dẫn dựng trong [BUILDING.md](BUILDING.md).

## 📜 Giấy phép (License) <a name="license"></a>

Phát hành theo [GNU GPL v3.0](LICENSE). YomiHub không lưu trữ nội dung; mọi nội dung đến từ các tiện ích do người dùng tự thêm.

## 📬 Liên hệ <a name="contact"></a>

Kênh chính thức: [GitHub Issues](https://github.com/YomiHub-Project/YomiHub-Project/issues) và tổ chức [YomiHub-Project](https://github.com/YomiHub-Project). Website: [GitHub Pages](https://yomihub-project.github.io/Yomi-Website/) · [WordPress](https://yomihubproject.wordpress.com/). Chính sách quyền riêng tư: [privacy](https://yomihub-project.github.io/Yomi-Website/privacy.html).

## 🙏 Lời cảm ơn <a name="acknowledgements"></a>

- Xây dựng trên [Mangayomi](https://github.com/kodjodevf/mangayomi) và cộng đồng tiện ích Mihon/Aniyomi/Kotatsu.
- Danh sách đầy đủ dự án GitHub và tài liệu tham khảo có trong ứng dụng: **Thêm › Giới thiệu › Dự án GitHub đã sử dụng**.
- Phụ đề từ [TheSubtitleDB](https://thesubtitledb.org): This product uses the TSDB API but is not endorsed by or affiliated with TSDB.
- Các nhà cung cấp dịch vụ tuỳ chọn (Google, Microsoft, Dropbox, Telegram, AniList, MyAnimeList…) thuộc chính sách của từng bên.

## 🔗 Liên kết <a name="links"></a>

- [Trang chủ (GitHub Pages)](https://yomihub-project.github.io/Yomi-Website/)
- [Website WordPress (bản sao)](https://yomihubproject.wordpress.com/)
- [Tải về](https://yomihub-project.github.io/Yomi-Website/download.html)
- [Hướng dẫn](https://yomihub-project.github.io/Yomi-Website/guide.html)
- [Chính sách quyền riêng tư](https://yomihub-project.github.io/Yomi-Website/privacy.html)
- [Báo lỗi](https://github.com/YomiHub-Project/YomiHub-Project/issues)
