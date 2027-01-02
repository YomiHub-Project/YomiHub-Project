<p align="center">
  <a href="https://github.com/YomiHub-Project/YomiHub-Project" rel="noopener">
 <img width=200px height=200px src="https://raw.githubusercontent.com/YomiHub-Project/Yomi-Logo/main/YomiHub.png" alt="Logo YomiHub"></a>
</p>

<h3 align="center">YomiHub</h3>

<div align="center">

  [![Status](https://img.shields.io/badge/status-active-success.svg)](https://github.com/YomiHub-Project/YomiHub-Project/releases)
  [![Download](https://img.shields.io/badge/download-v0.7.7-blue.svg)](https://github.com/YomiHub-Project/YomiHub-Project/releases/latest)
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
- **Film & Movie:** một trình phát thống nhất (`AnimeStreamPage`) cho cả máy chủ thường (`libmpv`) và máy chủ web (`yhweb:` qua `YomiWebEngine`) với thanh tiến trình nằm dưới, đổi máy chủ hai chiều giữ vị trí xem, giấu trang web khi đang mở cho tới khi phim sẵn sàng (quảng cáo YouTube lúc chờ tắt tiếng và tự bấm "Bỏ qua"), phụ đề ngoài (SRT/VTT/ASS), chế độ *Xem trang gốc* / *Quay lại trình phát*, tự đóng hộp "xem tiếp" kiểu AVSub, Hình trong hình (PiP trên Android 12+ và Windows cho cả video/khung nhúng), tải xuống hỗ trợ HLS (fMP4, byte-range, tiếng tách riêng) và DASH chọn mức nét cao nhất (`selectM3u8VariantUrl`) kèm kiểm tra dung lượng trống, nạp sẵn `libmpv-2.dll` ở luồng nền trên Windows (`mpv_warm.dart`), giao diện D-pad trên TV, cầu HTTP/2 `/yh_h2` và DNS-over-HTTPS (`/yh_seg`).
- **Novel và sách trên máy:** trình đọc tiểu thuyết (có đọc to TTS và dịch), trình đọc EPUB/MOBI và PDF.
- **Google Play Books:** màn hình Google Play Sách tích hợp.
- **Booru:** màn hình duyệt ảnh Booru và phần cài đặt riêng.
- **Tủ Sách Cá Nhân:** quản lý bộ sưu tập sách, quét mã vạch sách (EAN-13, EAN-8, UPC-A), nhập và xuất CSV.
- **Thông báo tập trung (Quả chuông):** nút Thông báo đặt ngay dưới/sau Thư viện, gom thông báo và cảnh báo vào trung tâm thông báo (`YhNotificationCenter`) để không che nội dung đang đọc hoặc xem.
- **Bố cục Mẫu Thư Viện & Mẫu Extension:** bật mặc định trên cả 3 kiểu giao diện (*Old*, *Shiori*, *New Version*) kèm nút chỉnh kích thước lưới ngay trong bố cục mẫu, công tắc chuyển về bố cục cũ trong *Cài đặt › Giao diện*, và hỗ trợ *Bộ lọc mới* dạng ô chọn (chọn, loại trừ hoặc bỏ qua khi nguồn hỗ trợ).
- **Sao lưu & Đồng bộ:** sao lưu cục bộ có tùy chọn từng mục (6 công tắc dữ liệu YomiHub), nút **Sao lưu nhanh** ở Thư viện, khôi phục kiểu *Thay thế* giữ Lịch sử của cả bộ ngoài Thư viện, giao diện sao lưu đám mây (Google Drive, OneDrive, Dropbox, TeraBox, MediaFire, Telegram Bot, Rclone, WebDAV); Google Drive, OneDrive, Dropbox, TeraBox có 2 tùy chọn kết nối (đăng nhập tài khoản hoặc Client ID riêng); tự cắt tỉa bản cũ theo "Số bản sao lưu giữ lại".
- **Trình duyệt tích hợp & Mạng:** mở trang web trong ứng dụng, chặn quảng cáo (AdBlock/uBlock/ABPVN, hỗ trợ luật cho phép `@@||host^` và bảo vệ luồng video, áp dụng cho cả trình phát web và khung phim nhúng), nghỉ tăng dần khi gặp Cloudflare (ứng dụng không tự vượt Cloudflare/CAPTCHA) và cấu hình VPN/DNS (Tor, WARP, WireGuard, OpenVPN, VPN Gate, Xray, DoH).
- **Tùy chỉnh & Plugin tính năng:** bật/tắt nhóm tính năng trong phần cài đặt; 7 gói plugin tính năng (Bộ lọc, Truyện tranh, Phim, Tiểu thuyết, Booru, Tủ Sách, VPN — TV hiển thị 3 plugin Phim/Bộ lọc/VPN) tải và cập nhật dữ liệu từ repo riêng; đồng bộ với kho tiện ích YomiHub **`0.1.6.2`**.
- **Tiện ích khác:** tạo/quét mã QR và mã vạch, tìm ảnh (Google Lens, SauceNAO), widget Android, chia sẻ mạng LAN (AirDrop & Quicksharing), Health Connect, tìm phụ đề (TheSubtitleDB API v1, Wyzie) và nhật ký ứng dụng `YomiHub-log.txt`.

### Có gì mới <a name="moi"></a>
**Có gì mới ở 0.7.7** (bản dựng `0.7.7+10072`, chi tiết: [YomiHub-0.7.7-changelog.md](https://github.com/YomiHub-Project/YomiHub-Project/releases/download/v0.7.7/YomiHub-0.7.7-changelog.md)):

- **Tải được phim chỉ có trong trang web để xem khi không có mạng,** kể cả nguồn AVSub. Phim có khoá bản quyền (DRM) không tải được, và ứng dụng nói rõ lý do.
- **Tải đúng bản đang xem:** đúng máy chủ, đúng tiếng và phụ đề đang chọn.
- **Không lưu nhầm quảng cáo thay cho phim.** Khi phim trên trang bị thiếu đoạn, ứng dụng báo thiếu từ giây nào và không lưu tệp hỏng.
- **Bấm tải rồi rời ứng dụng:** ứng dụng tự làm lại khi bạn quay về.
- **Nguồn HihiSex (18+)** không còn hiện ảnh nhiễu 00:01, phim phát ngay (Issue 11).
- **Nút WebView mở đúng trang phim,** kể cả khi bấm lúc trang phim chưa tải xong và với phim hợp nhất từ nhiều nguồn.
- **Android TV:** bấm phím lùi một lần là thoát phim đang phát; phim trong trang web hiện đủ khung hình, trước đây mất phần dưới.
- **Chữ dọc kiểu Nhật cho tiểu thuyết:** cột từ phải sang trái, có furigana, dùng ở chế độ cuộn.
- **Kệ "Tiếp tục" ở đầu Thư viện** (tắt được). Nhãn "Trong thư viện" không còn che tối ảnh bìa. Chạm thể loại để lọc theo nguồn.
- **Màn Cập nhật gộp** nhiều tập mới của cùng một bộ trong ngày thành một dòng.
- **Cuộn mượt hơn** ở màn chi tiết, Thư viện, Lịch sử và Cập nhật. Đo trên Galaxy Note 9 với bản thử, màn chi tiết của bộ có 233 chương, máy nằm ngang: còn 1,3 đến 1,7% khung hình chậm.
- **Windows:** thêm bảng phím tắt trong trình đọc, tiểu thuyết và trình phát.
- **Phim chỉ có trong trang web phát bằng trình phát của TV,** không còn trang web và quảng cáo của trang. Lần mở đầu có thể chờ tới khoảng một phút.

**Có gì mới ở 0.7.6** (bản dựng `0.7.6+10071`, chi tiết: [YomiHub-0.7.6-changelog.md](https://github.com/YomiHub-Project/YomiHub-Project/releases/download/v0.7.6/YomiHub-0.7.6-changelog.md)):

- Một trình phát cho cả máy chủ web và máy chủ thường.
- Giấu trang web khi đang mở phim.
- Phát phim trong trang web bằng trình phát gốc.
- Chặn quảng cáo AdBlock trong trình phát web.
- Hình trong hình (PiP) cho phim nhúng.
- Tải xuống chọn đúng mức nét và mở rộng định dạng.
- Mạng trình phát, chuyển tập và ổn định.
- Tiện ích, kho tiện ích `0.1.6.2` và nguồn.
- Sao lưu và ổ đĩa trên Windows.
- Android 6, Android TV và đa ngôn ngữ.

Các bản cũ hơn: xem changelog trong [trang Releases](https://github.com/YomiHub-Project/YomiHub-Project/releases).

**YomiHub Android TV** và **YomiHub Samsung TV** chỉ tập trung vào phim/anime. Comic, Novel, Google Play Books, Booru và Tủ Sách Cá Nhân được ẩn khỏi trải nghiệm TV.

### Phạm vi tích hợp các dự án tham khảo <a name="integrations"></a>
Một liên kết xuất hiện trong mục **Thêm › Giới thiệu › Dự án GitHub đã sử dụng** không đồng nghĩa toàn bộ ứng dụng hay tính năng của dự án đó đã được đưa vào YomiHub. Phạm vi thực tế trên mã nguồn hiện tại:

| Dự án | Phạm vi thực tế trong YomiHub | Phần chưa tích hợp / Giới hạn |
| :--- | :--- | :--- |
| **Yomikiru** | Đã tích hợp một phần: phím tắt mở rộng (`A`, `D`, `Space`, `Home`, `End`) trong trình đọc truyện (*Cài đặt › Trình đọc*, mặc định tắt). | Ghép trang đôi và căn trang giữ nguyên bộ sẵn có của trình đọc YomiHub; không dùng runtime Electron/Node.js. |
| **Yomihon** (`miyomi.app/software/yomihon`, `yomihon/yomihon`) | Đã tích hợp một phần: preset giãn dòng (`Gọn`, `Chuẩn`, `Thoáng`) và ước tính thời gian đọc theo từ/phút (WPM) trong trình đọc tiểu thuyết (*Cài đặt › Trình đọc tiểu thuyết*, mặc định tắt). | **Chế độ đọc dọc kiểu Nhật (Tate-gaki) chưa hỗ trợ**; không dùng giao diện web HTML riêng của Yomihon. |
| **Zenshin** | Đã tích hợp một phần: ngưỡng phần trăm hoàn thành để tự đồng bộ tracker khi xem video (mặc định `85%`, *Cài đặt › Hình trong hình (PiP)*). | Không dùng lõi torrent gắn hệ sinh thái riêng của Zenshin (YomiHub dùng engine torrent riêng). |
| **Nyora** | Mới có bộ phân tích manifest thử nghiệm (`NyoraDataBridge`) trong mã nguồn. | **Chưa dùng làm kho nguồn cài trực tiếp** do khác định dạng chỉ mục nguồn với trình nhập kho của YomiHub. |
| **Nuvio** | Đã tích hợp một phần: cử chỉ vuốt dọc hai bên trình phát (độ sáng / âm lượng), thời gian tua chạm đúp và tỉ lệ khung hình cho cửa sổ PiP. | Không dùng hệ thống tài khoản đám mây của Nuvio. |
| **Houdoku / Tiyo / Akat** | Mới liệt kê liên kết mã nguồn tham khảo trong *Dự án GitHub đã sử dụng*. `xgi/houdoku` và `xgi/tiyo` đã được đánh dấu **đã lưu trữ (`ARCHIVED`)**. | **Chưa port thành mô-đun chạy trực tiếp** trong ứng dụng. |
| **Frank Yomik** | Tích hợp dạng **client kết nối máy chủ FrankYomik tự dựng của người dùng** qua HTTP/LAN trong tính năng *Dịch ảnh*. | Không nhúng mô hình OCR/LLM nặng vào bộ cài ứng dụng; cần máy chủ của người dùng hoặc dùng bộ dịch có sẵn. |
| **Tiện ích PiP (`GoogleChromeLabs/picture-in-picture-chrome-extension`, `PiPifier`, `PiPer`, `Firefox`)** | Đã tham khảo cơ chế chọn thẻ `<video>` lớn nhất trong trang (gồm shadow DOM và khung nhúng) để viết lại bằng mã của YomiHub cho `YomiWebEngine` và PiP (0.7.6). | Không nhúng trực tiếp tiện ích trình duyệt gốc hay sao chép mã GPL. |
| **Webview Video Player (nhóm mới 0.7.6)** | Mới liệt kê tham khảo trong *Dự án GitHub đã sử dụng*: `Rubikal/awesome-video-webview`, `yh-luo/webviewtube`, `cprcrack/VideoEnabledWebView`, `hxh19950701/WebViewTvLive`, `sampotts/plyr`, `DIYgod/DPlayer`, `zhihu/griffith`, `bytedance/xgplayer`. | **Chưa port thành mô-đun chạy trực tiếp**. `WebViewTvLive` không khai báo giấy phép SPDX nên không sao chép mã; `Plyr` đã ngừng phát triển tính năng (chỉ nhận vá bảo mật). |
| **Kotatsu-Redo / VLC for Android / Mihon (bổ sung 0.7.6)** | Mới liệt kê tham khảo bản tiếp nối đang hoạt động (`Kotatsu-Redo/Kotatsu-Redo` thay `KotatsuApp/*` đã lưu trữ từ 11/2025; `mihonapp/mihon` thay `tachiyomiorg` trả HTTP 404; `videolan/vlc-android` tham khảo phát video). | Không thay thế lõi trình đọc hay trình phát `libmpv` sẵn có của YomiHub. |
| **Cập nhật liên kết nền tảng (0.7.6)** | `Mangayomi` và `Mangayomi Extensions` trỏ sang `https://mangayomi.org/`; `M-Extension-Server` trỏ sang bản tiếp nối `https://github.com/1Selxo/M-Extension-Server`; `uBlock-LLC/uBlock` được đánh dấu **đã lưu trữ (`ARCHIVED`)** (bản chính là `gorhill/uBlock`). | Chỉ cập nhật liên kết còn hoạt động và ghi rõ trạng thái lưu trữ; không đổi mã nền ứng dụng trong 0.7.6. |

## 🏁 Bắt đầu <a name = "getting_started"></a>
Phần này dành cho người muốn cài và dùng YomiHub. Muốn dựng từ mã nguồn, xem [Dựng và phát hành](#deployment).

### Yêu cầu hệ thống <a name="requirements"></a>
| Nền tảng | Yêu cầu |
| :--- | :--- |
| Android | Android 7.0 trở lên (bản `android6` riêng cho Android 6.0) |
| Android TV | Android TV 7.0 trở lên, điều khiển D-Pad |
| Samsung TV | Tizen 3.0 trở lên (Smart TV Samsung đời 2017+), điều khiển remote; gói `.wgt` phát hành chỉ cài trên TV có DUID trong chứng chỉ |
| Windows | Windows 10 / 11 x64 (nên có WebView2 Runtime để dùng trình duyệt tích hợp, trình phát web và vượt Cloudflare). **Không hỗ trợ** Windows 7/8/8.1, Windows 32-bit (x86) và Windows ARM32 (Flutter không hỗ trợ); Windows ARM64 chưa có bản nhị phân gốc – gói x64 chạy qua lớp giả lập trên Windows 11 ARM64. |

### Tải về và cài đặt <a name="download"></a>
1. Tải tệp đúng với máy của bạn trong bảng dưới. Cài đè lên bản cũ để giữ dữ liệu.
2. Nên so mã SHA-256 trước khi cài. Trên Windows:

```powershell
Get-FileHash .\YomiHub-0.7.7-windows-x64-Setup.exe -Algorithm SHA256
```

3. Mở ứng dụng, vào **Thêm › Tiện ích** để thêm kho tiện ích của bạn.

[Download — YomiHub v0.7.7](https://github.com/YomiHub-Project/YomiHub-Project/releases/latest)

Mã kiểm tra SHA-256 của từng tệp nằm trong [`SHA256SUMS-0.7.7.txt`](https://github.com/YomiHub-Project/YomiHub-Project/releases/download/v0.7.7/SHA256SUMS-0.7.7.txt). Tài liệu kỹ thuật đầy đủ: [`TECHNICAL_UPDATE_NOTES.md`](https://github.com/YomiHub-Project/YomiHub-Project/blob/main/TECHNICAL_UPDATE_NOTES.md).

> **Trạng thái bản phát hành 0.7.7:** đã phát hành; dung lượng và SHA-256 bên dưới lấy từ chính tệp đã đăng.  

| Nền tảng | Tệp tải về | Dung lượng | SHA-256 | Ghi chú |
| :--- | :--- | ---: | :--- | :--- |
| **Android 7.0+** | [YomiHub-0.7.7-arm64-v8a.apk](https://github.com/YomiHub-Project/YomiHub-Project/releases/download/v0.7.7/YomiHub-0.7.7-arm64-v8a.apk) | `176.9 MB` | `9ad8c0ae147b7b5340727bdc5fad9abf29463135874754ec9fd1910d52fb4c0c` | Khuyên dùng (ARM 64-bit) |
| **Android 7.0+** | [YomiHub-0.7.7-armeabi-v7a.apk](https://github.com/YomiHub-Project/YomiHub-Project/releases/download/v0.7.7/YomiHub-0.7.7-armeabi-v7a.apk) | `174.4 MB` | `6727279a565e9fdb605eb5f859d703cbe1c8b8f7e9617033a60ce61829bb6609` | ARM 32-bit |
| **Android 7.0+** | [YomiHub-0.7.7-x86_64.apk](https://github.com/YomiHub-Project/YomiHub-Project/releases/download/v0.7.7/YomiHub-0.7.7-x86_64.apk) | `186.2 MB` | `63eb3fd2fabf00a629d8b21b6311184225ed611e2a5bdc76547e1d9f5870e7d7` | x86 64-bit |
| **Android 6.0** | [YomiHub-0.7.7-android6-arm64-v8a.apk](https://github.com/YomiHub-Project/YomiHub-Project/releases/download/v0.7.7/YomiHub-0.7.7-android6-arm64-v8a.apk) | `188.4 MB` | `61deb92c1f46c59fec55904909d9ddb9f47c770454c91fed0df5f753c67f25db` | Android 6.0 ARM 64-bit |
| **Android 6.0** | [YomiHub-0.7.7-android6-armeabi-v7a.apk](https://github.com/YomiHub-Project/YomiHub-Project/releases/download/v0.7.7/YomiHub-0.7.7-android6-armeabi-v7a.apk) | `177.7 MB` | `4268599d84962fb3787e915822d80706dd12b092a0dc7c40c6964e997e1ed4b7` | Android 6.0 ARM 32-bit |
| **Android 6.0** | [YomiHub-0.7.7-android6-x86_64.apk](https://github.com/YomiHub-Project/YomiHub-Project/releases/download/v0.7.7/YomiHub-0.7.7-android6-x86_64.apk) | `198.6 MB` | `5e4b642e4cf4c287d5690d8f002c3243e0c841fd883514bac1db18e5eb320c91` | Android 6.0 x86 64-bit |
| **Android TV (`YomiHub Android TV`)** | [YomiHub-Android-TV-0.7.7-arm64-v8a.apk](https://github.com/YomiHub-Project/YomiHub-Project/releases/download/v0.7.7/YomiHub-Android-TV-0.7.7-arm64-v8a.apk) | `175.7 MB` | `402b5a6878f7bb8e5c47b9da84c3a38e576256b2e64a7bf209dcfba215277db3` | ARM 64-bit (chỉ Phim & Anime) |
| **Android TV (`YomiHub Android TV`)** | [YomiHub-Android-TV-0.7.7-armeabi-v7a.apk](https://github.com/YomiHub-Project/YomiHub-Project/releases/download/v0.7.7/YomiHub-Android-TV-0.7.7-armeabi-v7a.apk) | `173.1 MB` | `613add856b27f8ec34d749c23320146d28f13674936d219b31d23428cf07c332` | ARM 32-bit (chỉ Phim & Anime) |
| **Android TV (`YomiHub Android TV`)** | [YomiHub-Android-TV-0.7.7-x86_64.apk](https://github.com/YomiHub-Project/YomiHub-Project/releases/download/v0.7.7/YomiHub-Android-TV-0.7.7-x86_64.apk) | `185.0 MB` | `b0152712a339c0d1cbed67f4e1510f3d81496e2df5d2e94fa285e6c948fb7a1f` | x86 64-bit (chỉ Phim & Anime) |
| **Samsung TV (Tizen 3.0+)** | [YomiHub-SamsungTV-0.7.7.wgt](https://github.com/YomiHub-Project/YomiHub-Project/releases/download/v0.7.7/YomiHub-SamsungTV-0.7.7.wgt) | `5.3 MB` | `d340cb77cded2c3dc8d909a210d471357b9293fa00a2cc05dff72595460bc33b` | Bản xem trước (chỉ TV có DUID trong chứng chỉ; [mã nguồn tizen/](https://github.com/YomiHub-Project/YomiHub-Project/tree/main/tizen)) |
| **Samsung TV (Tizen 3.0+)** | [YomiHub-SamsungTV-0.7.7.wgt.sha256](https://github.com/YomiHub-Project/YomiHub-Project/releases/download/v0.7.7/YomiHub-SamsungTV-0.7.7.wgt.sha256) | `0.1 KB` | `8c3dc8f872f7f6e15cefb8f14266770eedebdd9ea1fd72c8c42c30ea845dd94c` | Mã kiểm tra SHA-256 riêng cho gói `.wgt` |
| **Windows 10/11 x64** | [YomiHub-0.7.7-windows-x64-Setup.exe](https://github.com/YomiHub-Project/YomiHub-Project/releases/download/v0.7.7/YomiHub-0.7.7-windows-x64-Setup.exe) | `263.9 MB` | `4802f6ffbda6f8748a71758247a7078a7553838e062e5ad0bcd9077295a8fb5f` | Trình cài đặt x64 (kèm M-Extension-Server + Java + ApkBridge) |
| **Windows 10/11 x64** | [YomiHub-0.7.7-windows-x64.zip](https://github.com/YomiHub-Project/YomiHub-Project/releases/download/v0.7.7/YomiHub-0.7.7-windows-x64.zip) | `263.6 MB` | `5fd323b37b7ebab8e537b76cc9360825ff2f28d3c100cf2b4be33baec92da1a9` | Bản portable ZIP x64 (kèm M-Extension-Server + Java + ApkBridge) |
| **Windows 10/11 x64** | [YomiHub-0.7.7-windows-x64.appxbundle](https://github.com/YomiHub-Project/YomiHub-Project/releases/download/v0.7.7/YomiHub-0.7.7-windows-x64.appxbundle) | `272.1 MB` | `32e9ff4b56f5ca4415b836836a45a27a18b615172bd93926fef316d93eb3c8fe` | Gói AppX ký số (chạy `Install-YomiHub.bat` quyền Admin để cài `YomiHub-RootCA.cer`) |
| **Windows 10/11 x64 (AppX)** | [YomiHub-RootCA.cer](https://github.com/YomiHub-Project/YomiHub-Project/releases/download/v0.7.7/YomiHub-RootCA.cer) | `0.8 KB` | `a9bb1c0d81675c183481ea35fac290cbc907b62154d27d63a323396db8019950` | Chứng chỉ gốc cho gói `.appxbundle` |
| **Windows 10/11 x64 (AppX)** | [Install-YomiHub.bat](https://github.com/YomiHub-Project/YomiHub-Project/releases/download/v0.7.7/Install-YomiHub.bat) | `0.4 KB` | `f7c707df965d263208b9f89291d0b73b25fb7d9e4954a034d7aabb38261b5698` | Tệp chạy trình cài đặt AppX (Run as Administrator) |
| **Windows 10/11 x64 (AppX)** | [Install-YomiHub.ps1](https://github.com/YomiHub-Project/YomiHub-Project/releases/download/v0.7.7/Install-YomiHub.ps1) | `1.1 KB` | `c67098ee9227d2e344782527f0a43009bbf410f1c3100eaf9a99c6fc9c7df4bf` | Script PowerShell cài chứng chỉ & gói `.appxbundle` |
| **Kiểm tra & Ghi chú** | [SHA256SUMS-0.7.7.txt](https://github.com/YomiHub-Project/YomiHub-Project/releases/download/v0.7.7/SHA256SUMS-0.7.7.txt) | `1.7 KB` | `3ea6fa21fac217e9e04b862809cbc31ba23da02f1c1f5b842851315f760cefea` | Bảng SHA-256 chuẩn cho các tệp phát hành |
| **Kiểm tra & Ghi chú** | [YomiHub-0.7.7-changelog.md](https://github.com/YomiHub-Project/YomiHub-Project/releases/download/v0.7.7/YomiHub-0.7.7-changelog.md) | `13.9 KB` | `5606c03339fa5c07bb5493c43f5a31acbdbaaf8a272be4ebf6985906fdc47512` | Nhật ký thay đổi song ngữ VI + EN |

### Samsung TV (Tizen 3.0+), bản xem trước <a name="samsung-tv"></a>
- **Phạm vi:** Tizen Web App (`.wgt`, thuần ES5, chạy trên TV đời 2017+ / Tizen 3.0+) chỉ gồm **Phim & Điện ảnh**, thanh bên **Thư viện · Thông báo · Cập nhật · Duyệt · Thêm**, nhớ vị trí xem, hỗ trợ Mẫu Thư Viện / Mẫu Extension kèm công tắc Cũ/Mới, chọn chất lượng video mặc định và nhập thư viện từ tệp sao lưu `.backup` / `.backup.db` của YomiHub.
- **Tiện ích ngay trên TV (từ 0.7.5):** dịch vụ nền `service/bridge.js` (chạy bằng Node.js có sẵn của TV) và bộ chạy tiện ích ES5 trong Web Worker kèm **41 nguồn phim** dựng từ kho 0.1.6.2. Phim có tiếng tách riêng và HLS fMP4 (H.264 + AAC) phát ngay trong trình phát của ứng dụng. Ở đợt thử 0.7.5 (28/12/2026) trên máy tính: 22 trong 31 nguồn không phải 18+ lấy được phim; trên TV thật UA55MU6500 (Tizen 3.0): cả 41 nguồn nạp được, kênh trực tiếp có hình và tiếng. Giới hạn hiện tại: máy chủ chỉ nhận HTTP/2 như `streamc.xyz` chưa phát được qua Node 4.4.3 của Tizen 3.0, YouTube từ chối phần sau của phim (HTTP 403), tập chỉ có trình phát web (`yhweb:`), `xpath` và WebView chưa hỗ trợ. Trạng thái kiểm thử bản `0.7.6`: xem mục [Kiểm thử](#tests).
- **Điều khiển remote Samsung:** mũi tên D-pad / OK / Return, Play/Pause/Stop/tua lùi-tới, 4 phím màu **A–D** (Đỏ = Thư viện, Xanh lá = Cập nhật, Vàng = Duyệt, Xanh dương = Thêm).
- **Trạng thái & cài đặt:** hiện là **bản xem trước**, chưa có trên Samsung Apps. Gói `YomiHub-SamsungTV-0.7.7.wgt` trong Release chỉ cài được trên TV có mã DUID nằm trong chứng chỉ Samsung đã ký gói — hiện là Samsung UA55MU6500 (đời 2017, Tizen 3.0); TV khác cần ký lại gói bằng chứng chỉ có DUID của TV đó từ [`tizen/`](https://github.com/YomiHub-Project/YomiHub-Project/tree/main/tizen) qua Tizen Studio CLI và cài thử qua **Developer Mode** (`1 2 3 4 5` trong mục Apps trên TV, kết nối `sdb connect <IP>:26101`).

## 🔧 Kiểm thử <a name = "tests"></a>
Kết quả và ảnh kiểm thử của từng bản nằm trong thư mục [`tests/`](https://github.com/YomiHub-Project/YomiHub-Project/tree/main/tests).

### Trạng thái kiểm thử bản 0.7.7
- Phân tích tĩnh và kiểm thử đơn vị: `flutter analyze` không có lỗi (35 gợi ý); 1.932 kiểm thử đạt, 2 bỏ qua. 4 kiểm thử cũ chưa theo kịp mã mới đã được cập nhật, chạy lại riêng thì đạt.
- Android: Galaxy Note 9 (Android 10): cài đè giữ thư viện; tải phim AVSub từ trình phát web rồi xem và tua khi ngắt mạng, có phụ đề tiếng Việt. Máy ảo Android 14: tải phim AVSub từ trình phát web, xem và tua khi ngắt mạng đạt. Máy ảo Android 6: nâng cấp từ 0.7.6 giữ thư viện, đọc truyện và phim trên máy đạt. Máy ảo Android 10 với WebView đời 2019: phim đã tải xem được khi không có mạng; phim AVSub trong trang web không phát và không tải được, ứng dụng báo cần cập nhật WebView.
- Android TV: Máy ảo Android TV 14: cài đè giữ lịch sử; phim AVSub trong trình phát web đầy khung, phim đã tải xem và tua được khi ngắt mạng, lùi một lần là thoát phim. Chưa thử trên Android TV thật.
- Windows: Windows 11 x64: bản portable xem và tua phim AVSub trong trình phát web, tải về rồi phát từ tệp đã tải; Setup.exe nâng cấp một bản chép của 0.7.6, đủ tệp và không còn tệp cũ; nội dung gói AppX khớp bản portable. Chưa thử ngắt mạng khi xem trên Windows, chưa cài trực tiếp tệp `.appxbundle`, chưa thử Windows 10 và Windows ARM64.
- Samsung TV: TV thật UA55MU6500 (Tizen 3.0): cài đè giữ dữ liệu; 3 tập AVSub, 1 phim PhimTV, 1 phim HotPhim và 1 phim RoPhim phát bằng trình phát của TV. Một tập AVSub phải mở lần thứ hai mới chạy. Hình, tiếng và phụ đề được xem trực tiếp với 1 tập AVSub.
- Thời gian dựng: điện thoại 27 phút, Android TV 32 phút, Android 6 46 phút, Windows 10 phút, đóng gói Windows 9 phút.
- Chi tiết: `tests/0.7.7/TEST_PLAN_077.md`.

### Kiểm thử chức năng
Các bài trong `overlay/test/` kiểm giao diện, sao lưu, nguồn phim, trình phát chung, chọn mức nét HLS, phụ đề ngoài, AdBlock, nhật ký và các lỗi đã sửa. Lệnh dưới đồng bộ mã vào thư mục dựng rồi chạy toàn bộ:

```powershell
.\scripts\pipeline\run_077_main.ps1 -RunSteps sync,test
```

Bản Samsung TV có bộ kiểm riêng cho cầu mạng trên TV:

```powershell
node tizen\tools\test\bridge.test.mjs
```

### Kiểm tra mã
Phân tích mã Dart trong thư mục dựng, và kiểm mã Samsung TV chỉ dùng cú pháp ES5 mà TV đời 2017 chạy được:

```powershell
flutter analyze
node tizen\tools\check_es5.mjs tizen\js tizen\service tizen\ext
```

## 🎈 Sử dụng <a name="usage"></a>
1. Tải bản phù hợp ở mục [Tải về & Cài đặt](#download), cài đè lên bản cũ để giữ nguyên dữ liệu.
2. Mở **Thêm › Tiện ích** (Extensions) và thêm kho tiện ích của bạn (có thể dán nhiều URL cùng lúc; tương thích kho tiện ích YomiHub **`0.1.6.2`**); YomiHub không kèm sẵn nội dung.
3. Duyệt nguồn, thêm truyện/phim vào **Danh Mục** trong Thư viện; bố cục Mẫu Thư Viện và Mẫu Extension mặc định bật (có thể chỉnh **Kích thước lưới** ngay trong bố cục mẫu hoặc chuyển về bố cục cũ trong **Cài đặt › Giao diện**).
4. Khi xem phim, có thể chuyển qua lại giữa máy chủ thường và máy chủ web ngay trong danh sách chất lượng; dùng nút **Xem trang gốc** / **Quay lại trình phát** khi trang web cần thao tác trực tiếp.
5. Mở nút **Thông báo** (quả chuông) ngay dưới/sau Thư viện để xem lại mọi thông báo hệ thống mà không bị che nội dung đang đọc hoặc xem.
6. Bật/tắt nhóm tính năng (Comic, Film & Movie, Novel, Booru, Tủ Sách…) trong phần cài đặt.
7. Sao lưu: dùng nút **Sao lưu nhanh** ở Thư viện hoặc màn Sao Lưu & Đồng Bộ (tệp cục bộ, Google Drive, OneDrive, Dropbox, TeraBox, MediaFire, Telegram, Rclone, WebDAV).
8. Xem [Hướng dẫn](https://yomihub-project.github.io/Yomi-Website/guide.html) để biết chi tiết từng tính năng (bao gồm mục [Samsung TV (Tizen)](https://yomihub-project.github.io/Yomi-Website/guide.html#samsung-tv)).

## 🚀 Dựng và phát hành <a name = "deployment"></a>
Mã riêng của YomiHub nằm ở `overlay/` và được chép lên mã gốc Mangayomi trong một thư mục dựng riêng, nên không chạy `flutter run` trực tiếp ở gốc kho. Công cụ cần có, khoá ký và cách dựng từng nền tảng: [BUILDING.md](BUILDING.md).

```powershell
.\scripts\pipeline\run_077_main.ps1 -RunSteps sync,apk,tv
```

Sản phẩm nằm trong `output\0.7.7\`. Bản phát hành chính thức chỉ có ở [Releases](https://github.com/YomiHub-Project/YomiHub-Project/releases). Thời gian dựng bản 0.7.7: điện thoại 27 phút, Android TV 32 phút, Android 6 46 phút, Windows 10 phút, đóng gói Windows 9 phút.

## ⛏️ Công nghệ <a name = "built_using"></a>
- [Flutter](https://flutter.dev/) - Giao diện và ứng dụng Android, Android TV, Windows
- [Mangayomi](https://mangayomi.org/) - Mã nền của ứng dụng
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
- Xây dựng trên [Mangayomi](https://mangayomi.org/) và cộng đồng tiện ích Mihon/Aniyomi/Kotatsu-Redo.
- Danh sách đầy đủ dự án GitHub và tài liệu tham khảo (bao gồm nhóm *Webview Video Player*, *Hình trong hình (PiP)*, `Kotatsu-Redo`, `VLC for Android`, `Mihon`, `1Selxo/M-Extension-Server`, `yomihon/yomihon` bổ sung/cập nhật ở 0.7.6) có trong ứng dụng: **Thêm › Giới thiệu › Dự án GitHub đã sử dụng**.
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
