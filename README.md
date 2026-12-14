<p align="center">
  <img width="160" height="160" src="https://raw.githubusercontent.com/YomiHub-Project/Yomi-Logo/main/YomiHub.png" alt="Logo YomiHub">
</p>
<h3 align="center">YomiHub</h3>
<p align="center">Đọc truyện, xem phim và quản lý tủ sách trong một ứng dụng.</p>
<p align="center"><a href="https://github.com/YomiHub-Project/YomiHub-Project/releases/latest"><img src="https://img.shields.io/badge/Download-YomiHub_v0.7.2-blue?style=for-the-badge&logo=github" alt="Download YomiHub v0.7.2"></a></p>

## 📝 Mục lục

- [Giới thiệu](#about)
- [Tính năng](#features)
- [Phạm vi tích hợp dự án tham khảo](#integrations)
- [Tải về](#download)
- [Samsung TV (Tizen 3.0+) — bản xem trước](#samsung-tv)
- [Yêu cầu hệ thống](#requirements)
- [Sử dụng](#usage)
- [Lộ trình](#roadmap)
- [Đóng góp](#contributing)
- [Giấy phép](#license)
- [Liên hệ](#contact)
- [Lời cảm ơn](#acknowledgements)
- [Liên kết](#links)

## 🧐 Giới thiệu <a name="about"></a>

YomiHub tập hợp trình đọc truyện tranh, trình phát phim/anime, trình đọc sách và các công cụ quản lý bộ sưu tập. Bạn có thể chọn các nhóm tính năng phù hợp với nhu cầu sử dụng.

## ✨ Tính năng <a name="features"></a>

- **Comic:** trình đọc truyện tranh trong ứng dụng.
- **Film & Movie:** trình phát phim và anime, có giao diện điều khiển dành cho TV.
- **Novel và sách trên máy:** trình đọc tiểu thuyết, EPUB và PDF.
- **Google Play Books:** màn hình Google Play Sách tích hợp.
- **Booru:** màn hình duyệt ảnh Booru và phần cài đặt riêng.
- **Tủ Sách Cá Nhân:** quản lý bộ sưu tập sách, quét mã (QR, EAN-13, EAN-8, UPC-A, UPC-E, Code 128, Code 39, DataMatrix), nhập và xuất CSV.
- **Sao lưu:** giao diện sao lưu đám mây (Google Drive, OneDrive, Dropbox, TeraBox, MediaFire, Telegram); Google Drive, OneDrive, Dropbox, TeraBox có 2 cách: đăng nhập tài khoản hoặc cấu hình Client ID riêng; tự dọn bản cũ theo "Số bản sao lưu giữ lại". Khả năng kết nối phụ thuộc cấu hình dịch vụ và nền tảng.
- **Trình duyệt tích hợp:** mở trang web trong ứng dụng và quản lý tùy chọn chặn quảng cáo.
- **Tùy chỉnh:** bật/tắt các nhóm tính năng và nguồn mở rộng từ phần cài đặt.
- **Plugin tính năng:** 7 bộ tính năng (Bộ lọc, Truyện tranh, Phim, Tiểu thuyết, Booru, Tủ Sách, VPN) có repo riêng; ứng dụng tự tải/cập nhật dữ liệu plugin.
- **Tiện ích khác:** tạo/quét mã QR và mã vạch, tìm ảnh (Google Lens, SauceNAO), widget Android, hiệu ứng lật trang, tìm phụ đề.

**Có gì mới ở 0.7.2** (chi tiết: [YomiHub-0.7.2-changelog.md](https://github.com/YomiHub-Project/YomiHub-Project/releases/download/v0.7.2/YomiHub-0.7.2-changelog.md)):

- **Nút Thông báo tập trung (Quả chuông):** đặt ngay dưới *Thư viện* (thanh dọc) và ngay sau *Thư viện* (thanh dưới di động), gom toàn bộ `botToast` / `yhToastText` / `yhShowNotification` / `SnackBar` qua `YhScaffoldMessenger` vào `YhNotificationCenter` (lưu Hive tối đa 300 mục / 7 ngày, gộp trùng 30 giây `×n`, lọc Tất cả/Lỗi/Cảnh báo/Thông tin, che bí mật, giữ nút hành động gốc), chấm dứt thông báo che phim và nội dung đọc (thanh chờ tiến trình `BotToast.showLoading` vẫn giữ).
- **Bố cục mới "Mẫu Thư Viện" & "Mẫu Extension":** áp mặc định cho cả 3 kiểu giao diện (*YomiHub Old Version*, *Shiori (0.9.95)*, *YomiHub New Version*) kèm công tắc chuyển về bố cục cũ trong *Cài đặt › Giao diện*; hàng Lịch sử tách riêng theo từng thư viện; trên Android TV trang Phim mặc định giữ *TV home (beta)* (tắt để dùng Mẫu Thư Viện).
- **Logo Phương án A (96 tệp):** huy hiệu tròn không tấm trắng trên nền gradient (`launcher_background`, foreground 68%, `launcher_monochrome`) cho Android 8+ adaptive; huy hiệu chiếm 92% nền trong suốt cho Android 6/7 legacy, Splash, Android TV banner, Tizen (`117×117`), `app_icons`, README; `app_icon.ico` đủ 10 cỡ và bộ ảnh AppX.
- **Trình phát & Vượt chặn mạng:** tự thử lại 1 lần sau 1,2 s khi mở qua proxy cục bộ (`127.0.0.1/yh_hls`, `/yh_seg`, `/yh_h2`), ẩn vòng quay và hiện khung *Thử lại / Đổi máy chủ* khi thất bại; định tuyến MP4/WebM trực tiếp qua DNS-over-HTTPS (`/yh_seg`); bổ sung nền tảng cầu proxy HTTP/2 (`/yh_h2`, sẽ nối vào trình phát ở 0.7.3).
- **Issue #3, Nhật ký 12–14/12 (L1–L6) & Rà soát mã:** bắt `TypeError` khôi phục `/mangaHome`, giải mã `data:...;base64` trên Mini Player / Short Video / Booru / Downloader, tự thử lại khi *Cập nhật tất cả* hết giờ, gom cảnh báo kho chết / Suwayomi / vBook mã hóa / icon 404, tối ưu bất đồng bộ trình phát & thống kê huy hiệu thư viện trên isolate, lọc `onTrimMemory`, làm mới đánh dấu/đã đọc trong hộp *Danh sách chương* cùng phiên, và dịch đủ 26 chuỗi mới cho 65 ngôn ngữ (66/66 tệp).
- **Samsung TV Tizen `0.7.2` (thuần ES5):** đạt `check_es5.mjs` 12/12 tệp, đồng bộ nút Thông báo dưới Thư viện, bố cục Mẫu Thư Viện / Mẫu Extension kèm công tắc Cũ/Mới và icon `117×117` Phương án A.

**YumiHub Android TV** và **YumiHub Samsung TV** tập trung vào phim/anime. Theo phạm vi bản TV, Comic, Novel, Google Play Books, Booru và Tủ Sách Cá Nhân không nằm trong trải nghiệm này.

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

## ⬇️ Tải về <a name="download"></a>

[Download — YomiHub v0.7.2](https://github.com/YomiHub-Project/YomiHub-Project/releases/latest)

Mã kiểm tra SHA-256 của từng tệp nằm trong [`SHA256SUMS-0.7.2.txt`](https://github.com/YomiHub-Project/YomiHub-Project/releases/download/v0.7.2/SHA256SUMS-0.7.2.txt). Tài liệu kỹ thuật đầy đủ: [`TECHNICAL_UPDATE_NOTES.md`](https://github.com/YomiHub-Project/YomiHub-Project/blob/main/TECHNICAL_UPDATE_NOTES.md).

| Nền tảng | Tệp tải về | Dung lượng | SHA-256 | Ghi chú |
| :--- | :--- | ---: | :--- | :--- |
| **Android 7.0+** | [YomiHub-0.7.2-arm64-v8a.apk](https://github.com/YomiHub-Project/YomiHub-Project/releases/download/v0.7.2/YomiHub-0.7.2-arm64-v8a.apk) | `179,3 MB` | `1e327e238892ab566d5f8ad2ef9d378dab6a9a1a701a9066dc1da43ea8ca5404` | Khuyên dùng (ARM 64-bit) |
| **Android 7.0+** | [YomiHub-0.7.2-armeabi-v7a.apk](https://github.com/YomiHub-Project/YomiHub-Project/releases/download/v0.7.2/YomiHub-0.7.2-armeabi-v7a.apk) | `176,5 MB` | `8ed0db27e105af786f78adb5861490248cc6f773ee58d4d79dffdf2b44160b07` | ARM 32-bit |
| **Android 7.0+** | [YomiHub-0.7.2-x86_64.apk](https://github.com/YomiHub-Project/YomiHub-Project/releases/download/v0.7.2/YomiHub-0.7.2-x86_64.apk) | `188,6 MB` | `8d07d4b015b9ab67339c49724d22b3e6a83dbd92e39df35867fbfcd3e387b1f1` | x86 64-bit |
| **Android 6.0** | [YomiHub-0.7.2-android6-arm64-v8a.apk](https://github.com/YomiHub-Project/YomiHub-Project/releases/download/v0.7.2/YomiHub-0.7.2-android6-arm64-v8a.apk) | `188,1 MB` | `bef8ba3b74708b5d1480c3df2737156614ee09577f2bc61a3d2722620ff71b74` | Android 6.0 ARM 64-bit |
| **Android 6.0** | [YomiHub-0.7.2-android6-armeabi-v7a.apk](https://github.com/YomiHub-Project/YomiHub-Project/releases/download/v0.7.2/YomiHub-0.7.2-android6-armeabi-v7a.apk) | `177,1 MB` | `e54e877d8cedb106cd5b5c025469ec6fb1a4f0ee58762e684d788620c678aaa8` | Android 6.0 ARM 32-bit |
| **Android 6.0** | [YomiHub-0.7.2-android6-x86_64.apk](https://github.com/YomiHub-Project/YomiHub-Project/releases/download/v0.7.2/YomiHub-0.7.2-android6-x86_64.apk) | `198,3 MB` | `6e2a012104c535577eac773d1b6480e0b10fda3463544b8a51bde9fe4a4afef5` | Android 6.0 x86 64-bit |
| **Android TV (`YumiHub Android TV`)** | [YumiHub-Android-TV-0.7.2-arm64-v8a.apk](https://github.com/YomiHub-Project/YomiHub-Project/releases/download/v0.7.2/YumiHub-Android-TV-0.7.2-arm64-v8a.apk) | `178,7 MB` | `080f56f56cda2fc824f1c1bc44d73e6487e40c73280eb4c492982ecb3925fd34` | ARM 64-bit (chỉ Phim & Anime) |
| **Android TV (`YumiHub Android TV`)** | [YumiHub-Android-TV-0.7.2-armeabi-v7a.apk](https://github.com/YomiHub-Project/YomiHub-Project/releases/download/v0.7.2/YumiHub-Android-TV-0.7.2-armeabi-v7a.apk) | `175,9 MB` | `045fff74a4139dcf1c1a9a8f689022b6684ab9e203802935264aff45e3b682a5` | ARM 32-bit (chỉ Phim & Anime) |
| **Android TV (`YumiHub Android TV`)** | [YumiHub-Android-TV-0.7.2-x86_64.apk](https://github.com/YomiHub-Project/YomiHub-Project/releases/download/v0.7.2/YumiHub-Android-TV-0.7.2-x86_64.apk) | `188,1 MB` | `8e9fa65401e759c3920b9e5f5277e1a85c1dc1ee604944ec4133d228a16ee0b0` | x86 64-bit (chỉ Phim & Anime) |
| **Samsung TV (Tizen 3.0+)** | [YumiHub-SamsungTV-0.7.2.wgt](https://github.com/YomiHub-Project/YomiHub-Project/releases/download/v0.7.2/YumiHub-SamsungTV-0.7.2.wgt) | `1,2 MB` | `7eafadfa132a0459fd27fe17a4fd2cdedc275703493d2c994f3872fb27bf78e2` | Bản xem trước (chỉ TV có DUID trong chứng chỉ; [mã nguồn tizen/](https://github.com/YomiHub-Project/YomiHub-Project/tree/main/tizen)) |
| **Samsung TV (Tizen 3.0+)** | [YumiHub-SamsungTV-0.7.2.wgt.sha256](https://github.com/YomiHub-Project/YomiHub-Project/releases/download/v0.7.2/YumiHub-SamsungTV-0.7.2.wgt.sha256) | `95 B` | `826ede7b3232cecf10bfd512e91e30d08a4ce51dd4f679d7d75235a1707fe753` | Mã kiểm tra SHA-256 riêng cho gói `.wgt` |
| **Windows 10/11 x64** | [YomiHub-0.7.2-windows-x64-Setup.exe](https://github.com/YomiHub-Project/YomiHub-Project/releases/download/v0.7.2/YomiHub-0.7.2-windows-x64-Setup.exe) | `278,1 MB` | `76b7201ede36561a024f0449a4d0e2cd82456596a52676d18157354ca500066c` | Trình cài đặt x64 (kèm M-Extension-Server + Java) |
| **Windows 10/11 x64** | [YomiHub-0.7.2-windows-x64.zip](https://github.com/YomiHub-Project/YomiHub-Project/releases/download/v0.7.2/YomiHub-0.7.2-windows-x64.zip) | `277,9 MB` | `bf2d46222ab16fd98a7ad12d9c19d73419c0af25f4ded8495e6536b2ce2d21d7` | Bản portable ZIP x64 (kèm M-Extension-Server + Java) |
| **Windows 10/11 x64** | [YomiHub-0.7.2-windows-x64.appxbundle](https://github.com/YomiHub-Project/YomiHub-Project/releases/download/v0.7.2/YomiHub-0.7.2-windows-x64.appxbundle) | `289,6 MB` | `b156e80a312c51095db503da0855bac71c55efc420bb64936d0898f62ad49f1d` | Gói AppX ký số (cần chạy `Install-YomiHub.bat` quyền Admin để cài `YomiHub-RootCA.cer`) |
| **Windows 10/11 x64 (AppX)** | [YomiHub-RootCA.cer](https://github.com/YomiHub-Project/YomiHub-Project/releases/download/v0.7.2/YomiHub-RootCA.cer) | `822 B` | `a9bb1c0d81675c183481ea35fac290cbc907b62154d27d63a323396db8019950` | Chứng chỉ gốc cho gói `.appxbundle` |
| **Windows 10/11 x64 (AppX)** | [Install-YomiHub.bat](https://github.com/YomiHub-Project/YomiHub-Project/releases/download/v0.7.2/Install-YomiHub.bat) | `458 B` | `f7c707df965d263208b9f89291d0b73b25fb7d9e4954a034d7aabb38261b5698` | Tệp chạy trình cài đặt AppX (Run as Administrator) |
| **Windows 10/11 x64 (AppX)** | [Install-YomiHub.ps1](https://github.com/YomiHub-Project/YomiHub-Project/releases/download/v0.7.2/Install-YomiHub.ps1) | `1,1 KB` | `c67098ee9227d2e344782527f0a43009bbf410f1c3100eaf9a99c6fc9c7df4bf` | Script PowerShell cài chứng chỉ & gói `.appxbundle` |
| **Kiểm tra & Ghi chú** | [SHA256SUMS-0.7.2.txt](https://github.com/YomiHub-Project/YomiHub-Project/releases/download/v0.7.2/SHA256SUMS-0.7.2.txt) | `1,6 KB` | `65779d42ef5f830ded4e258905833bb319310beb9cc0e8a81f5943eb06483d0a` | Bảng SHA-256 chuẩn cho các tệp phát hành |
| **Kiểm tra & Ghi chú** | [YomiHub-0.7.2-changelog.md](https://github.com/YomiHub-Project/YomiHub-Project/releases/download/v0.7.2/YomiHub-0.7.2-changelog.md) | `21,4 KB` | `92a373544a62e0f7c2d77d902e36a991e19919c1a6ea92627345c27f2f447a05` | Nhật ký thay đổi song ngữ VI + EN |

## 📺 Samsung TV (Tizen 3.0+) — bản xem trước <a name="samsung-tv"></a>

- **Phạm vi:** Tizen Web App (`.wgt`, thuần ES5, chạy trên TV đời 2017+ (Tizen 3.0), đã kiểm thật trên UA55MU6500) chỉ gồm **Phim & Điện ảnh**, thanh bên **Thư viện · Thông báo · Cập nhật · Duyệt · Thêm**, nhớ vị trí xem, hỗ trợ Mẫu Thư Viện / Mẫu Extension kèm công tắc Cũ/Mới và nhập thư viện từ tệp sao lưu `.backup` / `.backup.db` của YomiHub.
- **Điều khiển remote Samsung:** mũi tên D-pad / OK / Return, Play/Pause/Stop/tua lùi-tới, 4 phím màu **A–D** (Đỏ = Thư viện, Xanh lá = Cập nhật, Vàng = Duyệt, Xanh dương = Thêm).
- **Trạng thái & cài đặt:** hiện là **bản xem trước**, chưa có trên Samsung Apps. Gói `YumiHub-SamsungTV-0.7.2.wgt` trong Release chỉ cài được trên TV có mã DUID nằm trong chứng chỉ Samsung đã ký gói — hiện là Samsung UA55MU6500 (đời 2017, Tizen 3.0); TV khác cần ký lại gói bằng chứng chỉ có DUID của TV đó. Mã nguồn đặt tại [`tizen/`](https://github.com/YomiHub-Project/YomiHub-Project/tree/main/tizen); tự đóng gói, ký bằng chứng chỉ Samsung qua Tizen Studio CLI và cài thử qua **Developer Mode** (`1 2 3 4 5` trong mục Apps trên TV, kết nối `sdb connect <IP>:26101`).

## 📋 Yêu cầu hệ thống <a name="requirements"></a>

| Nền tảng | Yêu cầu |
| :--- | :--- |
| Android | Android 7.0 trở lên (bản `android6` riêng cho Android 6.0) |
| Android TV | Android TV 7.0 trở lên, điều khiển D-Pad |
| Samsung TV | Tizen 3.0 trở lên (Smart TV Samsung đời 2017+), điều khiển remote; gói `.wgt` phát hành chỉ cài trên TV có DUID trong chứng chỉ |
| Windows | Windows 10 / 11 x64 (nên có WebView2 Runtime để dùng trình duyệt tích hợp và vượt Cloudflare). **Không hỗ trợ** Windows 7/8/8.1, Windows 32-bit (x86) và Windows ARM32 (Flutter không hỗ trợ); Windows ARM64 chưa có bản nhị phân gốc – gói x64 chạy qua lớp giả lập trên Windows 11 ARM64 (chưa kiểm thử trên máy ARM64 thật) |

## 🎈 Sử dụng <a name="usage"></a>

1. Tải bản phù hợp ở mục [Tải về](#download), cài đè lên bản cũ để giữ nguyên dữ liệu.
2. Mở **Thêm › Tiện ích** (Extensions) và thêm kho tiện ích của bạn (có thể dán nhiều URL cùng lúc); YomiHub không kèm sẵn nội dung.
3. Duyệt nguồn, thêm truyện/phim vào **Danh Mục** trong Thư viện; bố cục Mẫu Thư Viện và Mẫu Extension mặc định bật (có thể chuyển về bố cục cũ trong **Cài đặt › Giao diện**).
4. Mở nút **Thông báo** (quả chuông) ngay dưới/sau Thư viện để xem lại mọi thông báo hệ thống mà không bị che nội dung đang đọc hoặc xem.
5. Bật/tắt nhóm tính năng (Comic, Film & Movie, Novel, Booru, Tủ Sách…) trong phần cài đặt.
6. Sao lưu: dùng nút **Sao lưu nhanh** ở Thư viện hoặc màn Sao Lưu & Đồng Bộ (tệp cục bộ, Google Drive, OneDrive, Dropbox, TeraBox, MediaFire, Telegram).
7. Xem [Hướng dẫn](https://yomihub-project.github.io/Yomi-Website/guide.html) để biết chi tiết từng tính năng (bao gồm mục [Samsung TV (Tizen)](https://yomihub-project.github.io/Yomi-Website/guide.html#samsung-tv)).

## 🛣️ Lộ trình <a name="roadmap"></a>

Các hạng mục đã biết, chưa hoàn tất ở 0.7.2:

- [ ] Ứng dụng phụ thuộc trực tiếp vào 7 package plugin (hiện mã vẫn dựng từ mã nguồn chính; dữ liệu plugin đã tải/cập nhật được).
- [ ] Đăng nhập Microsoft/Dropbox/TeraBox bằng tài khoản không cần Client ID: chờ đăng ký ứng dụng của nhà phát triển (Azure, Dropbox production, TeraBox Open Platform).
- [ ] Đưa YumiHub Samsung TV lên Samsung Apps (hiện gói `.wgt` chỉ cài được trên TV có DUID trong chứng chỉ).
- [ ] Windows ARM64 gốc (Flutter/Isar/`libmpv`/JRE chưa có bản nhị phân ARM64 gốc; gói x64 chạy qua giả lập trên Windows 11 ARM64).
- [ ] Cầu HTTP/2 `/yh_h2`: nối tự động vào trình phát và thu hẹp kiểm chứng chỉ TLS theo danh sách máy chủ ở 0.7.3.
- [ ] Windows: nguồn phim tự chuyển qua Tor (ví dụ RoPhim) có thể báo "Danh sách video trống" (nhật ký ghi `Stack Overflow`) – đang điều tra cho 0.7.3.
- [ ] Android 6: một số nguồn vẫn bị giới hạn TLS.
- [ ] Giao diện Mangayomi v0.9.96 nguyên khối (cần Flutter 3.50) và nâng Isar 4.
- [ ] Yomihon đọc dọc (Tate-gaki), Nyora làm kho nguồn; cập nhật ngay biểu tượng đánh dấu trên thanh trên cùng của trình đọc khi đánh dấu chương *đang đọc* từ hộp danh sách chương (hiện cập nhật khi mở lại chương).

Đề xuất mới: mở [Issue](https://github.com/YomiHub-Project/YomiHub-Project/issues).

## 🤝 Đóng góp <a name="contributing"></a>

Báo lỗi và góp ý qua [GitHub Issues](https://github.com/YomiHub-Project/YomiHub-Project/issues): ghi phiên bản (dòng `[YH …]` trong nhật ký), nền tảng, các bước tái hiện; **che** `api_key`, token, mật khẩu trước khi đính kèm log. Muốn gửi mã: fork, tạo nhánh, mở Pull Request; hướng dẫn dựng trong [BUILDING.md](BUILDING.md).

## 📜 Giấy phép <a name="license"></a>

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
