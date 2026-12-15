<p align="center">
  <img width="160" height="160" src="https://raw.githubusercontent.com/YomiHub-Project/Yomi-Logo/main/YomiHub.png" alt="Logo YomiHub">
</p>
<h1 align="center">YomiHub</h1>
<p align="center">Đọc truyện, xem phim và quản lý tủ sách trong một ứng dụng đa nền tảng.</p>
<p align="center">
  <a href="https://github.com/YomiHub-Project/YomiHub-Project/releases/latest"><img src="https://img.shields.io/badge/Download-YomiHub_v0.7.3.1-blue?style=for-the-badge&logo=github" alt="Download YomiHub v0.7.3.1"></a>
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

**Có gì mới ở 0.7.3.1** (chi tiết: [YomiHub-0.7.3.1-changelog.md](https://github.com/YomiHub-Project/YomiHub-Project/releases/download/v0.7.3.1/YomiHub-0.7.3.1-changelog.md)):
- **Logo gốc giữ tấm nền trắng:** các icon chính (Android, Android TV, Windows `.ico`/Appx, Samsung TV, trong ứng dụng; trừ biểu tượng đơn sắc Android 13+) dựng lại từ đúng `YomiHub.png` / `YomiHub_result.ico` của [Yomi-Logo](https://github.com/YomiHub-Project/Yomi-Logo), theo bảng kích thước chuẩn. Màn chờ khởi động bo tròn dần nhưng hiện trọn logo gốc.
- **Thông báo nằm trong Hoạt động:** một mục "Hoạt động" ngay sau Thư viện với tab Thông báo · Cập nhật · Lịch sử (giao diện Mới, khi còn ít nhất 2 mục đang bật).
- **Trang tiện ích theo mẫu mới** có lại nút Cài đặt tiện ích, Mở trong trình duyệt tích hợp và nút **Short** khi tiện ích được nhận diện có Short Video.
- **Android TV:** logo ở thanh bên dùng ảnh gốc; huy hiệu Cập nhật không còn đếm chương mới của Truyện tranh/Tiểu thuyết (không có trên TV).

**Có gì mới ở 0.7.3** (chi tiết: [YomiHub-0.7.3-changelog.md](https://github.com/YomiHub-Project/YomiHub-Project/releases/download/v0.7.3/YomiHub-0.7.3-changelog.md)):

- **Sửa lỗi văng trình đọc khi chương 0 trang (`pages.isEmpty`):** hiển thị khung trống kèm nút quay lại an toàn và bảo vệ các hàm tính chỉ số trang thay vì ném `RangeError`/`Invalid argument(s): 0`.
- **Sửa lỗi `Stack Overflow` trên Windows khi dùng tiện ích JS qua Tor (RoPhim…):** thay vòng chờ Promise đệ quy của `flutter_qjs` bằng `yomiHandleJsPromise` (`Timer.periodic`, độ sâu ngăn xếp O(1)), lấy được danh sách video bình thường.
- **Nối tự động cầu HTTP/2 `/yh_h2` vào trình phát & thu hẹp danh sách host TLS:** tự động định tuyến `streamc.xyz` (MotPhim/HayChill/NguonC) và tự phát lại qua `/yh_h2` khi máy chủ HTTP/1.1 trả `403` nhưng hỗ trợ ALPN `h2`; mặc định bật kiểm chứng chỉ TLS chặt.
- **Đồng bộ dấu trang trình đọc tức thì & danh sách chương bất đồng bộ:** biểu tượng đánh dấu trên thanh công cụ cập nhật ngay khi đóng hộp *Danh sách chương* ở cả trình đọc truyện và tiểu thuyết; hộp danh sách chương nạp trạng thái bất đồng bộ.
- **Tối ưu hiệu năng & Nhật ký hoạt động:** hoãn tự sao lưu 5 phút khi đang đọc/xem, ghi JSON sao lưu theo từng đợt có nhường khung hình rồi nén trong isolate, tối ưu thống kê huy hiệu thư viện bằng `Int64List` + `.select`, tiêu thụ mức `onTrimMemory`, gom cảnh báo kho chết 404 tối đa 1 dòng/ngày kèm gợi ý tự tắt sau 7 ngày, rút gọn lỗi nguồn HTTP 500 bỏ stack native và bỏ trùng cảnh báo Cloudflare, giải bọc host ảnh qua proxy `127.0.0.1` và đặt timeout kết nối ảnh ngắn hơn.
- **Cải thiện Bộ lọc, Danh Mục, Đề Xuất, Sao lưu & Đám mây:** vá lọc lồng nhau trên Kotatsu/Aidoku/Mihon và nút Đặt Lại `FilterV2Sheet`; sửa mất dấu tích Danh Mục ở `YhSourceOverviewScreen` / `MangaHomeScreen` / `GlobalSearchResultCard` / chọn nhiều; cải thiện tìm kiếm AniList Đề Xuất & xử lý HTTP 429; hỗ trợ cắt tỉa bản cũ trên WebDAV/Rclone/MediaFire/Telegram và vá lỗi `TelegramProvider`.
- **Trình phát & trình đọc mượt hơn:** lưu vị trí xem định kỳ (3 giây/lần) bằng ghi cơ sở dữ liệu bất đồng bộ để giảm khựng hình; chương rỗng không tự nhảy sang chương kế; chế độ hai trang không lưu nhầm tiến độ; Đề Xuất chỉ nhận kết quả AniList vượt ngưỡng khớp tên.
- **Thư viện gọn hơn:** bỏ nút "Bộ lọc" ở đầu Mẫu Thư Viện vì biểu tượng lọc trên thanh trên cùng đã làm cùng việc (chuyển vàng khi đang lọc).
- **Samsung TV Tizen `0.7.3` & YumiHub Android TV:** nâng `tizen/` lên `0.7.3` (ES5 `check_es5.mjs` 12/12 đạt), bổ sung chọn **Chất lượng video mặc định** trên Tizen và lọc lịch sử theo Phim; khóa thêm các đường vào Comic/Novel/Play Books/Booru/CBZ trên bản YumiHub Android TV.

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

[Download — YomiHub v0.7.3.1](https://github.com/YomiHub-Project/YomiHub-Project/releases/latest)

Mã kiểm tra SHA-256 của từng tệp nằm trong [`SHA256SUMS-0.7.3.1.txt`](https://github.com/YomiHub-Project/YomiHub-Project/releases/download/v0.7.3.1/SHA256SUMS-0.7.3.1.txt). Tài liệu kỹ thuật đầy đủ: [`TECHNICAL_UPDATE_NOTES.md`](https://github.com/YomiHub-Project/YomiHub-Project/blob/main/TECHNICAL_UPDATE_NOTES.md).

| Nền tảng | Tệp tải về | Dung lượng | SHA-256 | Ghi chú |
| :--- | :--- | ---: | :--- | :--- |
| **Android 7.0+** | [YomiHub-0.7.3.1-arm64-v8a.apk](https://github.com/YomiHub-Project/YomiHub-Project/releases/download/v0.7.3.1/YomiHub-0.7.3.1-arm64-v8a.apk) | `179.4 MB` | `c9e9246deecb917f0b96cfba91f16330c7b37f96349c99c5a2154b04b43dc09e` | Khuyên dùng (ARM 64-bit) |
| **Android 7.0+** | [YomiHub-0.7.3.1-armeabi-v7a.apk](https://github.com/YomiHub-Project/YomiHub-Project/releases/download/v0.7.3.1/YomiHub-0.7.3.1-armeabi-v7a.apk) | `176.6 MB` | `441c125807ddf7b56985477a3f6af04f269d5225a6ab3b938e09df3a8e7b7a8f` | ARM 32-bit |
| **Android 7.0+** | [YomiHub-0.7.3.1-x86_64.apk](https://github.com/YomiHub-Project/YomiHub-Project/releases/download/v0.7.3.1/YomiHub-0.7.3.1-x86_64.apk) | `188.7 MB` | `6451a1d10f6121b3a6c06e02ef94e200850a69153d7b7690efd1d366249472ef` | x86 64-bit |
| **Android 6.0** | [YomiHub-0.7.3.1-android6-arm64-v8a.apk](https://github.com/YomiHub-Project/YomiHub-Project/releases/download/v0.7.3.1/YomiHub-0.7.3.1-android6-arm64-v8a.apk) | `188.2 MB` | `2739a063157742bbc17f1d46ebb4a94ddf36f834fbbbcc05b1629615e0f898f3` | Android 6.0 ARM 64-bit |
| **Android 6.0** | [YomiHub-0.7.3.1-android6-armeabi-v7a.apk](https://github.com/YomiHub-Project/YomiHub-Project/releases/download/v0.7.3.1/YomiHub-0.7.3.1-android6-armeabi-v7a.apk) | `177.2 MB` | `64c63ab8040998ce7561d03885e594c4a7f800e10edaa1b1b8790fb8fd0ca329` | Android 6.0 ARM 32-bit |
| **Android 6.0** | [YomiHub-0.7.3.1-android6-x86_64.apk](https://github.com/YomiHub-Project/YomiHub-Project/releases/download/v0.7.3.1/YomiHub-0.7.3.1-android6-x86_64.apk) | `198.5 MB` | `6908e5b0a24c3c3c79abd4590e21094021270403c0a14e2e0c0e796c1c7cd457` | Android 6.0 x86 64-bit |
| **Android TV (`YumiHub Android TV`)** | [YumiHub-Android-TV-0.7.3.1-arm64-v8a.apk](https://github.com/YomiHub-Project/YomiHub-Project/releases/download/v0.7.3.1/YumiHub-Android-TV-0.7.3.1-arm64-v8a.apk) | `178.2 MB` | `2623d16c68744f461fca302e5815d33e627509cb744afe5d3e159ffbd30252da` | ARM 64-bit (chỉ Phim & Anime) |
| **Android TV (`YumiHub Android TV`)** | [YumiHub-Android-TV-0.7.3.1-armeabi-v7a.apk](https://github.com/YomiHub-Project/YomiHub-Project/releases/download/v0.7.3.1/YumiHub-Android-TV-0.7.3.1-armeabi-v7a.apk) | `175.3 MB` | `317a5c1b9132e65ee86ed8c3015f9d09570a7c7110d08be8441c9a5c776f4951` | ARM 32-bit (chỉ Phim & Anime) |
| **Android TV (`YumiHub Android TV`)** | [YumiHub-Android-TV-0.7.3.1-x86_64.apk](https://github.com/YomiHub-Project/YomiHub-Project/releases/download/v0.7.3.1/YumiHub-Android-TV-0.7.3.1-x86_64.apk) | `187.5 MB` | `9d13908eca0dac85db1093418bcc2046db2bc9a41a2602cb0fe505340ff4532e` | x86 64-bit (chỉ Phim & Anime) |
| **Samsung TV (Tizen 3.0+)** | [YumiHub-SamsungTV-0.7.3.1.wgt](https://github.com/YomiHub-Project/YomiHub-Project/releases/download/v0.7.3.1/YumiHub-SamsungTV-0.7.3.1.wgt) | `1.3 MB` | `0d955df20dd4ad6f6a1a8fc2932ca71dcbbe8a7fa478a2bae859b79900ec1d3b` | Bản xem trước (chỉ TV có DUID trong chứng chỉ; [mã nguồn tizen/](https://github.com/YomiHub-Project/YomiHub-Project/tree/main/tizen)) |
| **Samsung TV (Tizen 3.0+)** | [YumiHub-SamsungTV-0.7.3.1.wgt.sha256](https://github.com/YomiHub-Project/YomiHub-Project/releases/download/v0.7.3.1/YumiHub-SamsungTV-0.7.3.1.wgt.sha256) | `0.1 KB` | `7174d495e1edc8dfe16836099a34c790017abceb926766ca93bba152c1f67580` | Mã kiểm tra SHA-256 riêng cho gói `.wgt` |
| **Windows 10/11 x64** | [YomiHub-0.7.3.1-windows-x64-Setup.exe](https://github.com/YomiHub-Project/YomiHub-Project/releases/download/v0.7.3.1/YomiHub-0.7.3.1-windows-x64-Setup.exe) | `278.4 MB` | `4802ce08d12f7c68c0417af85981d562f08754c8eec692866a51f6cfbde857c1` | Trình cài đặt x64 (kèm M-Extension-Server + Java + ApkBridge) |
| **Windows 10/11 x64** | [YomiHub-0.7.3.1-windows-x64.zip](https://github.com/YomiHub-Project/YomiHub-Project/releases/download/v0.7.3.1/YomiHub-0.7.3.1-windows-x64.zip) | `278.1 MB` | `d7052193cf5cd3ad3105208d0653e41e960406e95beb00469d3d89574b84082e` | Bản portable ZIP x64 (kèm M-Extension-Server + Java + ApkBridge) |
| **Windows 10/11 x64** | [YomiHub-0.7.3.1-windows-x64.appxbundle](https://github.com/YomiHub-Project/YomiHub-Project/releases/download/v0.7.3.1/YomiHub-0.7.3.1-windows-x64.appxbundle) | `286.6 MB` | `a280c7ec7ce394984cb9efcd4ca4299fbae5d16dfc19d5654da5d3e524d53be5` | Gói AppX ký số (chạy `Install-YomiHub.bat` quyền Admin để cài `YomiHub-RootCA.cer`) |
| **Windows 10/11 x64 (AppX)** | [YomiHub-RootCA.cer](https://github.com/YomiHub-Project/YomiHub-Project/releases/download/v0.7.3.1/YomiHub-RootCA.cer) | `0.8 KB` | `a9bb1c0d81675c183481ea35fac290cbc907b62154d27d63a323396db8019950` | Chứng chỉ gốc cho gói `.appxbundle` |
| **Windows 10/11 x64 (AppX)** | [Install-YomiHub.bat](https://github.com/YomiHub-Project/YomiHub-Project/releases/download/v0.7.3.1/Install-YomiHub.bat) | `0.4 KB` | `f7c707df965d263208b9f89291d0b73b25fb7d9e4954a034d7aabb38261b5698` | Tệp chạy trình cài đặt AppX (Run as Administrator) |
| **Windows 10/11 x64 (AppX)** | [Install-YomiHub.ps1](https://github.com/YomiHub-Project/YomiHub-Project/releases/download/v0.7.3.1/Install-YomiHub.ps1) | `1.1 KB` | `c67098ee9227d2e344782527f0a43009bbf410f1c3100eaf9a99c6fc9c7df4bf` | Script PowerShell cài chứng chỉ & gói `.appxbundle` |
| **Kiểm tra & Ghi chú** | [SHA256SUMS-0.7.3.1.txt](https://github.com/YomiHub-Project/YomiHub-Project/releases/download/v0.7.3.1/SHA256SUMS-0.7.3.1.txt) | `1.7 KB` | `06bafd3209cf940c4e95c1f58d4b0a2972a6b2a5d685980daa8f12e2b821618e` | Bảng SHA-256 chuẩn cho các tệp phát hành |
| **Kiểm tra & Ghi chú** | [YomiHub-0.7.3.1-changelog.md](https://github.com/YomiHub-Project/YomiHub-Project/releases/download/v0.7.3.1/YomiHub-0.7.3.1-changelog.md) | `4.1 KB` | `1c288e868aead16e7294a93006bfaf48a4928e46c74abfc472f7902fd2eb19c8` | Nhật ký thay đổi song ngữ VI + EN |

## 📺 Samsung TV (Tizen 3.0+) — bản xem trước <a name="samsung-tv"></a>

- **Phạm vi:** Tizen Web App (`.wgt`, thuần ES5, chạy trên TV đời 2017+ / Tizen 3.0+) chỉ gồm **Phim & Điện ảnh**, thanh bên **Thư viện · Thông báo · Cập nhật · Duyệt · Thêm**, nhớ vị trí xem, hỗ trợ Mẫu Thư Viện / Mẫu Extension kèm công tắc Cũ/Mới, chọn chất lượng video mặc định và nhập thư viện từ tệp sao lưu `.backup` / `.backup.db` của YomiHub.
- **Điều khiển remote Samsung:** mũi tên D-pad / OK / Return, Play/Pause/Stop/tua lùi-tới, 4 phím màu **A–D** (Đỏ = Thư viện, Xanh lá = Cập nhật, Vàng = Duyệt, Xanh dương = Thêm).
- **Trạng thái & cài đặt:** hiện là **bản xem trước**, chưa có trên Samsung Apps. Gói `YumiHub-SamsungTV-0.7.3.1.wgt` trong Release chỉ cài được trên TV có mã DUID nằm trong chứng chỉ Samsung đã ký gói — hiện là Samsung UA55MU6500 (đời 2017, Tizen 3.0); TV khác cần ký lại gói bằng chứng chỉ có DUID của TV đó từ [`tizen/`](https://github.com/YomiHub-Project/YomiHub-Project/tree/main/tizen) qua Tizen Studio CLI và cài thử qua **Developer Mode** (`1 2 3 4 5` trong mục Apps trên TV, kết nối `sdb connect <IP>:26101`).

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
- Các nhà cung cấp dịch vụ tuỳ chọn (Google, Microsoft, Dropbox, Telegram, AniList, MyAnimeList…) thuộc chính sách của từng bên.

## 🔗 Liên kết <a name="links"></a>

- [Trang chủ (GitHub Pages)](https://yomihub-project.github.io/Yomi-Website/)
- [Website WordPress (bản sao)](https://yomihubproject.wordpress.com/)
- [Tải về](https://yomihub-project.github.io/Yomi-Website/download.html)
- [Hướng dẫn](https://yomihub-project.github.io/Yomi-Website/guide.html)
- [Chính sách quyền riêng tư](https://yomihub-project.github.io/Yomi-Website/privacy.html)
- [Báo lỗi](https://github.com/YomiHub-Project/YomiHub-Project/issues)
