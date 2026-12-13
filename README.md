<p align="center">
  <img width="160" height="160" src="https://raw.githubusercontent.com/YomiHub-Project/Yomi-Logo/main/YomiHub.png" alt="Logo YomiHub">
</p>
<h3 align="center">YomiHub</h3>
<p align="center">Đọc truyện, xem phim và quản lý tủ sách trong một ứng dụng.</p>
<p align="center"><a href="https://github.com/YomiHub-Project/YomiHub-Project/releases/latest"><img src="https://img.shields.io/badge/Download-YomiHub_v0.7.1-blue?style=for-the-badge&logo=github" alt="Download YomiHub v0.7.1"></a></p>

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

**Có gì mới ở 0.7.1** (chi tiết: [YomiHub-0.7.1-changelog.md](https://github.com/YomiHub-Project/YomiHub-Project/releases/download/v0.7.1/YomiHub-0.7.1-changelog.md)):

- **Sửa toàn diện màn Lịch Sử:** sắp xếp chuẩn mới → cũ ở cả Lưới và Danh sách, chuẩn hoá ngày (mili-giây/giây/ISO) chống lỗi ngày rỗng, giữ lại mục có chương đã xoá (`(chương/tập không còn)`) và mở rộng tìm kiếm theo bộ/chương/nguồn **không phân biệt dấu tiếng Việt**.
- **Tự vượt chặn DNS nhà mạng khi xem phim (mới):** tự phát hiện tên miền phim bị DNS nhà mạng chặn, phân giải qua **DNS-over-HTTPS** và tải playlist + đoạn video HLS qua proxy nội bộ trên Android, Android TV và Windows.
- **Thông báo rõ khi mở chương nguồn chưa bật / chẩn đoán lỗi phát / HLS `data:base64`:** báo tên nguồn tắt thay vì im lặng, chẩn đoán lỗi HTTP 403/HTML/DNS trên trình phát và giải mã luồng `data:...;base64`.
- **Khôi phục sao lưu theo lô & hiệu năng:** chia lô nhường khung hình khi khôi phục, sửa sập chế độ "Thay thế" và mất liên kết bộ/tệp tạm trình phát, sửa `RangeError -1` danh sách chương, `Marquee` và lùi luỹ tiến host ảnh lỗi.
- **Android TV, Samsung TV & Đa ngôn ngữ 66/66:** ẩn thêm 8 điểm non-anime trên Android TV; Samsung TV Tizen `0.7.1` thuần ES5 cải thiện nhập sao lưu và kho phim thật; cả **66/66** ngôn ngữ đủ 2179/2179 chuỗi.
- **Đóng gói Windows & `versionCode` Android:** khôi phục `yomihub_bridge` Gradle `installDist`, đủ 52 ảnh AppX, nâng mã `versionCode` cơ sở `10065` (`arm64` 12065, `armeabi-v7a` 11065, `x86_64` 14065) vượt mốc `4064` trên APKPure.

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

[Download — YomiHub v0.7.1](https://github.com/YomiHub-Project/YomiHub-Project/releases/latest)

Mã kiểm tra SHA-256 của từng tệp nằm trong [`SHA256SUMS-0.7.1.txt`](https://github.com/YomiHub-Project/YomiHub-Project/releases/download/v0.7.1/SHA256SUMS-0.7.1.txt). Tài liệu kỹ thuật đầy đủ: [`TECHNICAL_UPDATE_NOTES.md`](https://github.com/YomiHub-Project/YomiHub-Project/blob/main/TECHNICAL_UPDATE_NOTES.md).

| Nền tảng | Tệp tải về | Dung lượng | SHA-256 | Ghi chú |
| :--- | :--- | ---: | :--- | :--- |
| **Android 7.0+** | [YomiHub-0.7.1-arm64-v8a.apk](https://github.com/YomiHub-Project/YomiHub-Project/releases/download/v0.7.1/YomiHub-0.7.1-arm64-v8a.apk) | 177,5 MB | `996713f89e6a051014ba10bb7dd211dded79ed793af08908e42505c531a05a28` | Khuyên dùng (ARM 64-bit) |
| **Android 7.0+** | [YomiHub-0.7.1-armeabi-v7a.apk](https://github.com/YomiHub-Project/YomiHub-Project/releases/download/v0.7.1/YomiHub-0.7.1-armeabi-v7a.apk) | 174,7 MB | `2957eabcc31b39cd984cf0374e843e7dabb5c01d80af28f680bdbc2fa6884673` | ARM 32-bit |
| **Android 7.0+** | [YomiHub-0.7.1-x86_64.apk](https://github.com/YomiHub-Project/YomiHub-Project/releases/download/v0.7.1/YomiHub-0.7.1-x86_64.apk) | 186,8 MB | `8923333ac3293ca62a84b1bb9e86d9783f39cf7d336b331cef425e951f7debf8` | x86 64-bit |
| **Android 6.0** | [YomiHub-0.7.1-android6-arm64-v8a.apk](https://github.com/YomiHub-Project/YomiHub-Project/releases/download/v0.7.1/YomiHub-0.7.1-android6-arm64-v8a.apk) | 186,3 MB | `349e82338d5ba7acc4b65ecca93e3703eb782a0a07c1583028ff282923a5fa64` | Android 6.0 ARM 64-bit |
| **Android 6.0** | [YomiHub-0.7.1-android6-armeabi-v7a.apk](https://github.com/YomiHub-Project/YomiHub-Project/releases/download/v0.7.1/YomiHub-0.7.1-android6-armeabi-v7a.apk) | 175,3 MB | `cc1266c0f5dc26c3e13d1ef116d48fd8337d04958b278a22e68082d49e2ef15a` | Android 6.0 ARM 32-bit |
| **Android 6.0** | [YomiHub-0.7.1-android6-x86_64.apk](https://github.com/YomiHub-Project/YomiHub-Project/releases/download/v0.7.1/YomiHub-0.7.1-android6-x86_64.apk) | 196,5 MB | `277bfdce87c26ce4f64b59ae6ee21d8efbc6c477bad0e897b90c8fd86aba330b` | Android 6.0 x86 64-bit |
| **Android TV (`YumiHub Android TV`)** | [YumiHub-Android-TV-0.7.1-arm64-v8a.apk](https://github.com/YomiHub-Project/YomiHub-Project/releases/download/v0.7.1/YumiHub-Android-TV-0.7.1-arm64-v8a.apk) | 176,9 MB | `6c31b6f178ee647267edc21a9b27ca0dec0a6c7c8fd70a3a69faa5fac61b1c11` | ARM 64-bit (chỉ Phim & Anime) |
| **Android TV (`YumiHub Android TV`)** | [YumiHub-Android-TV-0.7.1-armeabi-v7a.apk](https://github.com/YomiHub-Project/YomiHub-Project/releases/download/v0.7.1/YumiHub-Android-TV-0.7.1-armeabi-v7a.apk) | 174,1 MB | `3e8c5fc580a6c165f09995aca5fd49bfefba7e520d81ecea4778f2c927ae4068` | ARM 32-bit (chỉ Phim & Anime) |
| **Android TV (`YumiHub Android TV`)** | [YumiHub-Android-TV-0.7.1-x86_64.apk](https://github.com/YomiHub-Project/YomiHub-Project/releases/download/v0.7.1/YumiHub-Android-TV-0.7.1-x86_64.apk) | 186,3 MB | `5bac107571bfa16358ae8b6a8dca4707155c59e12d4c9973a032f46469eaf5e4` | x86 64-bit (chỉ Phim & Anime) |
| **Samsung TV (Tizen 3.0+)** | [YumiHub-SamsungTV-0.7.1.wgt](https://github.com/YomiHub-Project/YomiHub-Project/releases/download/v0.7.1/YumiHub-SamsungTV-0.7.1.wgt) | 1,1 MB | `5c68ea39baa5e8eacd6f0a7f6921c374b02cc152332fbdbd27d5446987818bb2` | Bản xem trước (chỉ TV có DUID trong chứng chỉ; [mã nguồn tizen/](https://github.com/YomiHub-Project/YomiHub-Project/tree/main/tizen)) |
| **Samsung TV (Tizen 3.0+)** | [YumiHub-SamsungTV-0.7.1.wgt.sha256](https://github.com/YomiHub-Project/YomiHub-Project/releases/download/v0.7.1/YumiHub-SamsungTV-0.7.1.wgt.sha256) | 95 B | `b08a4aa5ade3a17097813d944b6357a73e18f1b712c9ce0b54592439fd501a5c` | Mã kiểm tra SHA-256 riêng cho gói `.wgt` |
| **Windows 10/11 x64** | [YomiHub-0.7.1-windows-x64-Setup.exe](https://github.com/YomiHub-Project/YomiHub-Project/releases/download/v0.7.1/YomiHub-0.7.1-windows-x64-Setup.exe) | 276,7 MB | `02e6b995bcdf3f2f6e6918469bcd675cde6e5100606449f9680e087e96d924fb` | Trình cài đặt x64 (kèm M-Extension-Server + Java) |
| **Windows 10/11 x64** | [YomiHub-0.7.1-windows-x64.zip](https://github.com/YomiHub-Project/YomiHub-Project/releases/download/v0.7.1/YomiHub-0.7.1-windows-x64.zip) | 276,4 MB | `dcbaafd27fac98f9c57ecf41d04fe8bd82bd4bed5300d0d6d9806f2006fbfb71` | Bản portable ZIP x64 (kèm M-Extension-Server + Java) |
| **Windows 10/11 x64** | [YomiHub-0.7.1-windows-x64.appxbundle](https://github.com/YomiHub-Project/YomiHub-Project/releases/download/v0.7.1/YomiHub-0.7.1-windows-x64.appxbundle) | 286,0 MB | `afcdc6d97972f40223c22034a0716dec069cb2636cd8c94690babede6e3e30dd` | Gói AppX ký số (cần cài `YomiHub-RootCA.cer` bằng Admin) |
| **Windows 10/11 x64 (AppX)** | [YomiHub-RootCA.cer](https://github.com/YomiHub-Project/YomiHub-Project/releases/download/v0.7.1/YomiHub-RootCA.cer) | 822 B | `a9bb1c0d81675c183481ea35fac290cbc907b62154d27d63a323396db8019950` | Chứng chỉ gốc cho gói `.appxbundle` |
| **Windows 10/11 x64 (AppX)** | [Install-YomiHub.bat](https://github.com/YomiHub-Project/YomiHub-Project/releases/download/v0.7.1/Install-YomiHub.bat) | 458 B | `f7c707df965d263208b9f89291d0b73b25fb7d9e4954a034d7aabb38261b5698` | Tệp chạy trình cài đặt AppX (Run as Administrator) |
| **Windows 10/11 x64 (AppX)** | [Install-YomiHub.ps1](https://github.com/YomiHub-Project/YomiHub-Project/releases/download/v0.7.1/Install-YomiHub.ps1) | 1,1 KB | `c67098ee9227d2e344782527f0a43009bbf410f1c3100eaf9a99c6fc9c7df4bf` | Script PowerShell cài chứng chỉ & gói `.appxbundle` |
| **Kiểm tra & Ghi chú** | [SHA256SUMS-0.7.1.txt](https://github.com/YomiHub-Project/YomiHub-Project/releases/download/v0.7.1/SHA256SUMS-0.7.1.txt) | 1,7 KB | `d9d2ad51eb4bc731ed2e7944d2dd9c01c9da280ec9fc06b4bbe7fd793df15ca6` | Bảng SHA-256 chuẩn cho các tệp phát hành |
| **Kiểm tra & Ghi chú** | [YomiHub-0.7.1-changelog.md](https://github.com/YomiHub-Project/YomiHub-Project/releases/download/v0.7.1/YomiHub-0.7.1-changelog.md) | 16,1 KB | `305b49455cca6087e6a5512fa41cb6c1309ba822cfa2ab0c2092efbebc86e9db` | Nhật ký thay đổi song ngữ VI + EN |

## 📺 Samsung TV (Tizen 3.0+) — bản xem trước <a name="samsung-tv"></a>

- **Phạm vi:** Tizen Web App (`.wgt`, thuần ES5, chạy trên TV đời 2017+ (Tizen 3.0), đã kiểm thật trên UA55MU6500) chỉ gồm **Phim & Điện ảnh**, thanh bên **Thư viện · Cập nhật · Duyệt · Thêm**, nhớ vị trí xem, nhập thư viện từ tệp sao lưu `.backup` / `.backup.db` của YomiHub.
- **Điều khiển remote Samsung:** mũi tên D-pad / OK / Return, Play/Pause/Stop/tua lùi-tới, 4 phím màu **A–D** (Đỏ = Thư viện, Xanh lá = Cập nhật, Vàng = Duyệt, Xanh dương = Thêm).
- **Trạng thái & cài đặt:** hiện là **bản xem trước**, chưa có trên Samsung Apps. Gói `YumiHub-SamsungTV-0.7.1.wgt` trong Release chỉ cài được trên TV có mã DUID nằm trong chứng chỉ Samsung đã ký gói — hiện là Samsung UA55MU6500 (đời 2017, Tizen 3.0); TV khác cần ký lại gói bằng chứng chỉ có DUID của TV đó. Mã nguồn đặt tại [`tizen/`](https://github.com/YomiHub-Project/YomiHub-Project/tree/main/tizen); tự đóng gói, ký bằng chứng chỉ Samsung qua Tizen Studio CLI và cài thử qua **Developer Mode** (`1 2 3 4 5` trong mục Apps trên TV, kết nối `sdb connect <IP>:26101`).

## 📋 Yêu cầu hệ thống <a name="requirements"></a>

| Nền tảng | Yêu cầu |
| :--- | :--- |
| Android | Android 7.0 trở lên (bản `android6` riêng cho Android 6.0) |
| Android TV | Android TV 7.0 trở lên, điều khiển D-Pad |
| Samsung TV | Tizen 3.0 trở lên (Smart TV Samsung đời 2017+), điều khiển remote; gói `.wgt` phát hành chỉ cài trên TV có DUID trong chứng chỉ |
| Windows | Windows 10 / 11 x64 (nên có WebView2 Runtime để dùng trình duyệt tích hợp và vượt Cloudflare). **Không hỗ trợ** Windows 7/8/8.1 và Windows 32-bit (x86); Windows ARM64 chưa có bản gốc – gói x64 chạy qua giả lập trên Windows 11 ARM |

## 🎈 Sử dụng <a name="usage"></a>

1. Tải bản phù hợp ở mục [Tải về](#download), cài đè lên bản cũ để giữ nguyên dữ liệu.
2. Mở **Thêm › Tiện ích** (Extensions) và thêm kho tiện ích của bạn (có thể dán nhiều URL cùng lúc); YomiHub không kèm sẵn nội dung.
3. Duyệt nguồn, thêm truyện/phim vào **Danh Mục** trong Thư viện; mục đã thêm có dấu nhận biết ở cả dạng lưới và danh sách.
4. Bật/tắt nhóm tính năng (Comic, Film & Movie, Novel, Booru, Tủ Sách…) trong phần cài đặt.
5. Sao lưu: dùng nút **Sao lưu nhanh** ở Thư viện hoặc màn Sao Lưu & Đồng Bộ (tệp cục bộ, Google Drive, OneDrive, Dropbox, Telegram).
6. Xem [Hướng dẫn](https://yomihub-project.github.io/Yomi-Website/guide.html) để biết chi tiết từng tính năng (bao gồm mục [Samsung TV (Tizen)](https://yomihub-project.github.io/Yomi-Website/guide.html#samsung-tv)).

## 🛣️ Lộ trình <a name="roadmap"></a>

Các hạng mục đã biết, chưa hoàn tất ở 0.7.1:

- [ ] Ứng dụng phụ thuộc trực tiếp vào 7 package plugin (hiện mã vẫn dựng từ mã nguồn chính; dữ liệu plugin đã tải/cập nhật được).
- [ ] Đăng nhập Microsoft/Dropbox/TeraBox bằng tài khoản không cần Client ID: chờ đăng ký ứng dụng của nhà phát triển (Azure, Dropbox production, TeraBox Open Platform).
- [ ] Đưa YumiHub Samsung TV lên Samsung Apps (hiện gói `.wgt` chỉ cài được trên TV có DUID trong chứng chỉ).
- [ ] Windows ARM64 gốc (Flutter hiện chưa dựng chéo được; bản x64 chạy qua giả lập trên Windows 11 ARM).
- [ ] Android 6: một số nguồn vẫn bị giới hạn TLS.
- [ ] Giao diện Mangayomi v0.9.96 nguyên khối (cần Flutter 3.50) và nâng Isar 4.
- [ ] Yomihon đọc dọc (Tate-gaki), Nyora làm kho nguồn.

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
