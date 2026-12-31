<p align="center">
  <a href="https://github.com/YomiHub-Project/YomiHub-Project" rel="noopener">
 <img width=200px height=200px src="https://raw.githubusercontent.com/YomiHub-Project/Yomi-Logo/main/YomiHub.png" alt="Logo YomiHub"></a>
</p>

<h3 align="center">YomiHub</h3>

<div align="center">

  [![Status](https://img.shields.io/badge/status-active-success.svg)](https://github.com/YomiHub-Project/YomiHub-Project/releases)
  [![Download](https://img.shields.io/badge/download-v0.7.6-blue.svg)](https://github.com/YomiHub-Project/YomiHub-Project/releases/latest)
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
**Có gì mới ở 0.7.6** (bản dựng `0.7.6+10071`, chi tiết: [YomiHub-0.7.6-changelog.md](https://github.com/YomiHub-Project/YomiHub-Project/releases/download/v0.7.6/YomiHub-0.7.6-changelog.md)):

- **Một trình phát cho cả máy chủ web và máy chủ thường:** máy chủ web (`yhweb:`) chạy ngay trong `AnimeStreamPage` qua `YomiWebEngine` với thanh tiến trình nằm dưới và cùng bộ cài đặt (tốc độ, tỉ lệ khung, âm thanh, phụ đề trang và phụ đề ngoài SRT/VTT/ASS, thống kê, chụp hình, PiP). Đổi qua lại giữa hai loại máy chủ ngay trong danh sách chất lượng mà giữ nguyên vị trí xem, chuyển *Xem trang gốc* / *Quay lại trình phát* và tự đóng hộp "xem tiếp" kiểu AVSub; đồng thời sửa lỗi mở phim web đầu phiên trước khi trình phát báo máy chủ và giúp phim AVSub xem dở hiện hình ngay khi trang tự nhảy tới mốc cũ (`openServer(resumeAt:)`).
- **Giấu trang web khi đang mở phim:** khi mở máy chủ web, bạn chỉ thấy vòng xoay trên nền đen cho tới khi phim chạy sẵn sàng và tới chỗ xem tiếp (`YomiWebEngine.ready`); quảng cáo YouTube chạy lúc đó được tắt tiếng và tự bấm "Bỏ qua" khi trang cho phép, không tính là trang chậm. Khi quá thời gian, gặp ô xác minh hoặc quảng cáo kẹt quá 60 giây mới hiện dòng nhắc mở trang gốc; trang đứt giữa tập không còn bị tính là đã xem xong (trừ YouTube).
- **Phát phim trong trang web bằng trình phát gốc:** với nguồn chỉ trả về trang web, ứng dụng tìm địa chỉ phim mà trang đang tải để mở bằng trình phát gốc (`web_stream.dart`); nếu không mở được thì xem ngay trong trang với khung phim phóng đầy cửa sổ. Không áp dụng cho YouTube; phim có DRM bị từ chối kèm giải thích.
- **Chặn quảng cáo AdBlock trong trình phát web:** nạp sẵn đầy đủ danh sách AdBlock, uBlock Origin, ABPVN và kịch bản Tampermonkey kể cả trong khung phim nhúng. Hỗ trợ luật cho phép `@@||host^` và bảo vệ luồng video khỏi chặn nhầm.
- **Hình trong hình (PiP) cho phim nhúng:** hỗ trợ PiP trên Android 12+ (`setAutoEnterEnabled`, `setSeamlessResizeEnabled`) và trên Windows bằng cách chọn video lớn nhất trong trang, kể cả video nằm trong khung nhúng; trên Windows cũng hỗ trợ xin bật lại tiếng khi phim nhúng tự tắt tiếng lúc mở.
- **Tải xuống chọn đúng mức nét và mở rộng định dạng:** sửa `selectM3u8VariantUrl` để chọn mức nét cao nhất thay vì mức cuối danh sách (trước đây có phim tải mức mờ nhất hoặc chỉ có tiếng), kèm đổi tên và dọn mảnh cũ để phim tải dở không trộn hai mức. Hỗ trợ thêm HLS (fMP4 kèm kiểm biên hộp `tfhd`/`tfdt`/`trun`, byte-range, tiếng tách riêng) và DASH, ghép fMP4 bằng Dart, kiểm dung lượng trống (dừng sớm dưới 200 MB), giải phóng bộ nhớ luồng tải nền và cập nhật kịp thời dấu "đã tải" trên bìa Thư viện.
- **Mạng trình phát, chuyển tập và ổn định:** DNS-over-HTTPS hỏi song song A/AAAA và đua tới hết bắt tay TLS; proxy hủy yêu cầu quá giờ, giới hạn playlist 4 MB và không thử lại mã 401/403/404/410/451. Không còn nhảy tập khi máy chủ báo hết sớm (`neverReached`), chuẩn bị trước máy chủ tập kế, nạp sẵn `libmpv-2.dll` ở luồng nền trên Windows (`mpv_warm.dart`), sửa kẹt màn hình ngang khi bấm Back lúc đổi trình phát, nhận diện YouTube theo tên miền thật và tự chuyển sang trang khi luồng dài bị ngắt.
- **Tiện ích, kho tiện ích `0.1.6.2` và nguồn:** hết vòng lặp cài lại Bato.to (trả giá trị mặc định khi tùy chọn JS trống), mỗi bản cập nhật hỏng chỉ thử một lần và hạ lỗi vBook mã hoá xuống cảnh báo. Làm mới 4 kho song song, nguồn bị Cloudflare chặn nghỉ tăng dần (1, 2, 5, 10, 30 phút, không tự vượt Cloudflare/CAPTCHA), APK trên Windows dùng kho chứng chỉ của ứng dụng để sửa lỗi PKIX; tương thích kho tiện ích YomiHub **`0.1.6.2`**.
- **Sao lưu và ổ đĩa trên Windows:** khôi phục kiểu *Thay thế* giữ Lịch sử của cả bộ ngoài Thư viện, còn màn Sao lưu và đồng bộ mở mượt hơn nhờ nạp lười và kiểm thư mục bất đồng bộ. Trên Windows, lập chỉ mục tải xuống chịu được ổ rời chưa sẵn sàng (`errno 21`), thư mục kết thúc bằng dấu chấm và đường dẫn dài (`\\?\`); vị trí xem dở ghi lại khi tệp tạm bị khoá (`errno 5`).
- **Android 6, Android TV và đa ngôn ngữ:** kịch bản trình phát web có đường lui ES5 cho WebView Chromium 44 trên Android 6 (Chromium mới vẫn dùng `Proxy`); phim trên máy thiếu quyền bộ nhớ báo rõ thay vì màn đen 00:00. Trên Android TV: dải nhắc cấp quyền dùng được bằng điều khiển D-pad và có nút Bỏ qua, bổ sung nút Tải lại / Phát bằng trình phát ứng dụng, hộp tốc độ cuộn được và cắt gọn tên phim dài; thêm 6 chuỗi dịch cho 66 ngôn ngữ cùng nhóm dự án tham khảo 0.7.6.
- **Giới hạn và lưu ý phát hành:** trang khoá riêng từng đoạn phim (như AnimeVietsub) xem được trong trang nhưng không tải xuống được; ứng dụng không phá khoá và không mở phim DRM. Một số tình huống biên hiếm gặp (như xử lý clip ngắn cần luồng thật để đo) vẫn đang được theo dõi. Xem trạng thái kiểm thử tại [Kiểm thử](#tests).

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
- **Samsung TV (Tizen 3.0+, bản xem trước):** tích hợp cầu mạng cục bộ và bộ chạy tiện ích ES5 kèm 41 nguồn phim dựng từ kho 0.1.6.2 (đã chạy trên TV thật UA55MU6500, Tizen 3.0; nguồn HTTP/2 như `streamc.xyz` chưa phát được trên Tizen 3.0).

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
Get-FileHash .\YomiHub-0.7.6-windows-x64-Setup.exe -Algorithm SHA256
```

3. Mở ứng dụng, vào **Thêm › Tiện ích** để thêm kho tiện ích của bạn.

[Download — YomiHub v0.7.6](https://github.com/YomiHub-Project/YomiHub-Project/releases/latest)

Mã kiểm tra SHA-256 của từng tệp nằm trong [`SHA256SUMS-0.7.6.txt`](https://github.com/YomiHub-Project/YomiHub-Project/releases/download/v0.7.6/SHA256SUMS-0.7.6.txt). Tài liệu kỹ thuật đầy đủ: [`TECHNICAL_UPDATE_NOTES.md`](https://github.com/YomiHub-Project/YomiHub-Project/blob/main/TECHNICAL_UPDATE_NOTES.md).

> **Trạng thái bản phát hành 0.7.6:** đã phát hành; dung lượng và SHA-256 bên dưới lấy từ chính tệp đã đăng.  

| Nền tảng | Tệp tải về | Dung lượng | SHA-256 | Ghi chú |
| :--- | :--- | ---: | :--- | :--- |
| **Android 7.0+** | [YomiHub-0.7.6-arm64-v8a.apk](https://github.com/YomiHub-Project/YomiHub-Project/releases/download/v0.7.6/YomiHub-0.7.6-arm64-v8a.apk) | `176.8 MB` | `d974bd14c871b0e3bb946a2c7733e63213e6ca044f1eaeedaf944272c48b5b57` | Khuyên dùng (ARM 64-bit) |
| **Android 7.0+** | [YomiHub-0.7.6-armeabi-v7a.apk](https://github.com/YomiHub-Project/YomiHub-Project/releases/download/v0.7.6/YomiHub-0.7.6-armeabi-v7a.apk) | `174.2 MB` | `bf1971f5bf49f8655ac977286c10b6418e20c091947f11b8c3c6ed9d1a704804` | ARM 32-bit |
| **Android 7.0+** | [YomiHub-0.7.6-x86_64.apk](https://github.com/YomiHub-Project/YomiHub-Project/releases/download/v0.7.6/YomiHub-0.7.6-x86_64.apk) | `186.0 MB` | `eac39033e1df1520c499036bc51fc6e59c17c572727451a9e14577d8a6d5aa9e` | x86 64-bit |
| **Android 6.0** | [YomiHub-0.7.6-android6-arm64-v8a.apk](https://github.com/YomiHub-Project/YomiHub-Project/releases/download/v0.7.6/YomiHub-0.7.6-android6-arm64-v8a.apk) | `188.2 MB` | `f8c7acff1f65a9eb989dc2fecb206b73ab427c5fa6377ddf27bff3dc964a47d4` | Android 6.0 ARM 64-bit |
| **Android 6.0** | [YomiHub-0.7.6-android6-armeabi-v7a.apk](https://github.com/YomiHub-Project/YomiHub-Project/releases/download/v0.7.6/YomiHub-0.7.6-android6-armeabi-v7a.apk) | `177.5 MB` | `19ba4e657e90e6261c9966ece1141f3fe9614fb5e7afab3dd7fb1937a2729510` | Android 6.0 ARM 32-bit |
| **Android 6.0** | [YomiHub-0.7.6-android6-x86_64.apk](https://github.com/YomiHub-Project/YomiHub-Project/releases/download/v0.7.6/YomiHub-0.7.6-android6-x86_64.apk) | `198.4 MB` | `1e6fd80f9e465360603a85f81549b7c4376ac5fdea1ffbdebcba047c92079514` | Android 6.0 x86 64-bit |
| **Android TV (`YomiHub Android TV`)** | [YomiHub-Android-TV-0.7.6-arm64-v8a.apk](https://github.com/YomiHub-Project/YomiHub-Project/releases/download/v0.7.6/YomiHub-Android-TV-0.7.6-arm64-v8a.apk) | `175.6 MB` | `f4c997797aba27a90a9c2417dfdafbecfea39869c1ace24f21be2acbc1be4807` | ARM 64-bit (chỉ Phim & Anime) |
| **Android TV (`YomiHub Android TV`)** | [YomiHub-Android-TV-0.7.6-armeabi-v7a.apk](https://github.com/YomiHub-Project/YomiHub-Project/releases/download/v0.7.6/YomiHub-Android-TV-0.7.6-armeabi-v7a.apk) | `172.9 MB` | `c872b95283e10c32e44063a1cc6bbc709a6164c128fed075af602e364f9998dd` | ARM 32-bit (chỉ Phim & Anime) |
| **Android TV (`YomiHub Android TV`)** | [YomiHub-Android-TV-0.7.6-x86_64.apk](https://github.com/YomiHub-Project/YomiHub-Project/releases/download/v0.7.6/YomiHub-Android-TV-0.7.6-x86_64.apk) | `184.8 MB` | `2216510cf74421bdf935e97e784a08e6dfc1855a99ffb1a836fe7c5ba83f322a` | x86 64-bit (chỉ Phim & Anime) |
| **Samsung TV (Tizen 3.0+)** | [YomiHub-SamsungTV-0.7.6.wgt](https://github.com/YomiHub-Project/YomiHub-Project/releases/download/v0.7.6/YomiHub-SamsungTV-0.7.6.wgt) | `4.1 MB` | `b0df947715361e04ce22573efd8d2390ebf6318bd5cbc92ac2c8929e51e13830` | Bản xem trước (chỉ TV có DUID trong chứng chỉ; [mã nguồn tizen/](https://github.com/YomiHub-Project/YomiHub-Project/tree/main/tizen)) |
| **Samsung TV (Tizen 3.0+)** | [YomiHub-SamsungTV-0.7.6.wgt.sha256](https://github.com/YomiHub-Project/YomiHub-Project/releases/download/v0.7.6/YomiHub-SamsungTV-0.7.6.wgt.sha256) | `0.1 KB` | `7f0aa14cd0b31d76e551c9fc7a80372b2cafde531fc8e8780a5c59a1e7f3b50e` | Mã kiểm tra SHA-256 riêng cho gói `.wgt` |
| **Windows 10/11 x64** | [YomiHub-0.7.6-windows-x64-Setup.exe](https://github.com/YomiHub-Project/YomiHub-Project/releases/download/v0.7.6/YomiHub-0.7.6-windows-x64-Setup.exe) | `263.7 MB` | `562c0771bd6da4b279ff9d4744f44e2584f160a0449739337bfc82ec7dc9ce08` | Trình cài đặt x64 (kèm M-Extension-Server + Java + ApkBridge) |
| **Windows 10/11 x64** | [YomiHub-0.7.6-windows-x64.zip](https://github.com/YomiHub-Project/YomiHub-Project/releases/download/v0.7.6/YomiHub-0.7.6-windows-x64.zip) | `263.4 MB` | `2a74e8cbe612f5229ad5b31e32680f86cda4f265689148603c83bd22938968aa` | Bản portable ZIP x64 (kèm M-Extension-Server + Java + ApkBridge) |
| **Windows 10/11 x64** | [YomiHub-0.7.6-windows-x64.appxbundle](https://github.com/YomiHub-Project/YomiHub-Project/releases/download/v0.7.6/YomiHub-0.7.6-windows-x64.appxbundle) | `271.9 MB` | `ba0c83fd120d4eed8663e851ac6ab72382df66907da25efd05796096caff5eac` | Gói AppX ký số (chạy `Install-YomiHub.bat` quyền Admin để cài `YomiHub-RootCA.cer`) |
| **Windows 10/11 x64 (AppX)** | [YomiHub-RootCA.cer](https://github.com/YomiHub-Project/YomiHub-Project/releases/download/v0.7.6/YomiHub-RootCA.cer) | `0.8 KB` | `a9bb1c0d81675c183481ea35fac290cbc907b62154d27d63a323396db8019950` | Chứng chỉ gốc cho gói `.appxbundle` |
| **Windows 10/11 x64 (AppX)** | [Install-YomiHub.bat](https://github.com/YomiHub-Project/YomiHub-Project/releases/download/v0.7.6/Install-YomiHub.bat) | `0.5 KB` | `3ee4e2fe03b30a841c15a1b6c22ffcc10fb19baa8041c00c67c22a5210bafd0b` | Tệp chạy trình cài đặt AppX (Run as Administrator) |
| **Windows 10/11 x64 (AppX)** | [Install-YomiHub.ps1](https://github.com/YomiHub-Project/YomiHub-Project/releases/download/v0.7.6/Install-YomiHub.ps1) | `1.1 KB` | `7a46e1b7d8074c05cfb6ce5ad72b7632198474ad52e3a22299f20d581a73e7ee` | Script PowerShell cài chứng chỉ & gói `.appxbundle` |
| **Kiểm tra & Ghi chú** | [SHA256SUMS-0.7.6.txt](https://github.com/YomiHub-Project/YomiHub-Project/releases/download/v0.7.6/SHA256SUMS-0.7.6.txt) | `1.7 KB` | `7dfea04ebf6911d7c3e2ae2bfcfd2c1e8c8581d24755fa26fbe62fe6de64ed3e` | Bảng SHA-256 chuẩn cho các tệp phát hành |
| **Kiểm tra & Ghi chú** | [YomiHub-0.7.6-changelog.md](https://github.com/YomiHub-Project/YomiHub-Project/releases/download/v0.7.6/YomiHub-0.7.6-changelog.md) | `16.9 KB` | `8cf578091fd6861a6bdfeada31bb69fa75b5e2e5234957ae8374e808b687f965` | Nhật ký thay đổi song ngữ VI + EN |

### Samsung TV (Tizen 3.0+), bản xem trước <a name="samsung-tv"></a>
- **Phạm vi:** Tizen Web App (`.wgt`, thuần ES5, chạy trên TV đời 2017+ / Tizen 3.0+) chỉ gồm **Phim & Điện ảnh**, thanh bên **Thư viện · Thông báo · Cập nhật · Duyệt · Thêm**, nhớ vị trí xem, hỗ trợ Mẫu Thư Viện / Mẫu Extension kèm công tắc Cũ/Mới, chọn chất lượng video mặc định và nhập thư viện từ tệp sao lưu `.backup` / `.backup.db` của YomiHub.
- **Tiện ích ngay trên TV (từ 0.7.5):** dịch vụ nền `service/bridge.js` (chạy bằng Node.js có sẵn của TV) và bộ chạy tiện ích ES5 trong Web Worker kèm **41 nguồn phim** dựng từ kho 0.1.6.2. Phim có tiếng tách riêng và HLS fMP4 (H.264 + AAC) phát ngay trong trình phát của ứng dụng. Ở đợt thử 0.7.5 (28/12/2026) trên máy tính: 22 trong 31 nguồn không phải 18+ lấy được phim; trên TV thật UA55MU6500 (Tizen 3.0): cả 41 nguồn nạp được, kênh trực tiếp có hình và tiếng. Giới hạn hiện tại: máy chủ chỉ nhận HTTP/2 như `streamc.xyz` chưa phát được qua Node 4.4.3 của Tizen 3.0, YouTube từ chối phần sau của phim (HTTP 403), tập chỉ có trình phát web (`yhweb:`), `xpath` và WebView chưa hỗ trợ. Trạng thái kiểm thử bản `0.7.6`: xem mục [Kiểm thử](#tests).
- **Điều khiển remote Samsung:** mũi tên D-pad / OK / Return, Play/Pause/Stop/tua lùi-tới, 4 phím màu **A–D** (Đỏ = Thư viện, Xanh lá = Cập nhật, Vàng = Duyệt, Xanh dương = Thêm).
- **Trạng thái & cài đặt:** hiện là **bản xem trước**, chưa có trên Samsung Apps. Gói `YomiHub-SamsungTV-0.7.6.wgt` trong Release chỉ cài được trên TV có mã DUID nằm trong chứng chỉ Samsung đã ký gói — hiện là Samsung UA55MU6500 (đời 2017, Tizen 3.0); TV khác cần ký lại gói bằng chứng chỉ có DUID của TV đó từ [`tizen/`](https://github.com/YomiHub-Project/YomiHub-Project/tree/main/tizen) qua Tizen Studio CLI và cài thử qua **Developer Mode** (`1 2 3 4 5` trong mục Apps trên TV, kết nối `sdb connect <IP>:26101`).

## 🔧 Kiểm thử <a name = "tests"></a>
Kết quả và ảnh kiểm thử của từng bản nằm trong thư mục [`tests/`](https://github.com/YomiHub-Project/YomiHub-Project/tree/main/tests).

### Trạng thái kiểm thử bản 0.7.6
- Phân tích tĩnh (`flutter analyze`) và kiểm thử đơn vị (bao gồm 18 tệp `overlay/test/yh_076_*_test.dart`): `flutter analyze` không có lỗi; 1730 test đạt, 2 bỏ qua; 1 test đo tốc độ chặn quảng cáo vượt ngưỡng khi máy bận, chạy riêng thì đạt.
- Android (điện thoại & máy ảo, Android 6.0): Galaxy Note 9 (Android 10): cài đè giữ thư viện, phim AVSub và Anime47 (sau khi đăng nhập) phát bằng trình phát của ứng dụng, thanh điều khiển hiện đủ 3 giây với bút và chuột. Máy ảo Android 14: ba bộ AVSub, hình trong hình, tua và tốc độ đạt trên bản dựng trước; trên bản cuối, máy chủ video đòi máy ảo xác minh Cloudflare nên phim AVSub không lên hình. Máy ảo Android 6: nâng cấp từ 0.7.5, đọc truyện và phim trên máy đạt. Giới hạn: với WebView gốc đời 2015 của Android 6, phim web phải mở bằng nút "Xem trang gốc" và điều khiển ngay trong trang.
- Android TV: máy ảo Android 14: nâng cấp giữ dữ liệu; phát, tạm dừng, tua, xem tiếp, bảng cài đặt và tốc độ dùng được bằng điều khiển từ xa. Chưa thử trên TV thật.
- Windows 10/11 x64: Windows 11 x64: bản portable và nội dung gói AppX mở được; Setup.exe nâng cấp 0.7.5 lên 0.7.6 giữ thư viện và dọn tệp cũ còn sót, phim AVSub phát bằng trình phát của ứng dụng. Chưa thử cài trực tiếp tệp `.appxbundle`; chưa thử trên Windows 10 và Windows ARM64.
- Samsung TV (Tizen 3.0+): thử trên TV thật UA55MU6500: cài đè giữ dữ liệu, 41/41 nguồn nạp được, phát, tua, tạm dừng đạt; cầu mạng 20/20. Một số tập vẫn chưa có bản tiếng Việt mở được. Chi tiết: `tests/0.7.6/RESULTS_076.md`.
- Gói Android TV đăng lại ngày 01/01/2027 chỉ đổi tên hiển thị thành YomiHub; đã kiểm tên, phiên bản và chữ ký, chưa thử lại trên máy ảo.

### Kiểm thử chức năng
Các bài trong `overlay/test/` kiểm giao diện, sao lưu, nguồn phim, trình phát chung, chọn mức nét HLS, phụ đề ngoài, AdBlock, nhật ký và các lỗi đã sửa. Lệnh dưới đồng bộ mã vào thư mục dựng rồi chạy toàn bộ:

```powershell
.\scripts\pipeline\run_076_main.ps1 -RunSteps sync,test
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
.\scripts\pipeline\run_076_main.ps1 -RunSteps sync,apk,tv
```

Sản phẩm nằm trong `output\0.7.6\`. Bản phát hành chính thức chỉ có ở [Releases](https://github.com/YomiHub-Project/YomiHub-Project/releases). Thời gian dựng bản 0.7.6: điện thoại 35 phút, Android TV 40 phút, Android 6 40 phút, Windows 7 phút, đóng gói Windows 21 phút.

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
