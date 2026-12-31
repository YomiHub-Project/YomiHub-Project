# Yêu cầu trong Google Sheet "Project YomiHub"

Nội dung của cả 15 trang trong sheet "Project YomiHub - Final", đọc ngày 31/12/2026 theo yêu cầu của chủ dự án. Mục đích: phiên sau biết chủ dự án muốn gì mà không phải đọc lại từ đầu.

**Cách dùng**
- Sheet vẫn là bản gốc và có thể đã đổi. Khi bắt đầu một bản mới, mở lại sheet, so với tệp này, ghi dòng mới hoặc dòng đổi vào đây kèm ngày.
- Cột "Tình trạng" dựa trên lần đối chiếu mã ở 0.7.4 và 0.7.5, cộng thay đổi của 0.7.6. Chưa có lần đối chiếu lại đủ từng dòng trên mã 0.7.6. "Đã có" nghĩa là có trong mã, không có nghĩa là đã thử trên mọi máy.
- Bằng chứng từng dòng (tệp mã và số dòng): `audit/audit-0.7.4/antigravity/S/STATUS_SHEETS_074.md`, `audit/audit-0.7.5/antigravity/D_STATUS_075.md` (hai tệp này chỉ có trên máy của chủ dự án). Kết quả thử: `tests/0.7.6/RESULTS_076.md`.
- Trang "Feature Check - Short" có một tài khoản đăng nhập. **Không chép tài khoản đó, và không ghi liên kết của sheet, vào kho công khai.** Cần liên kết thì hỏi chủ dự án.

## 1. Danh sách trang
| Trang | Nội dung | Ở mục |
|---|---|---|
| Feature Check | 43 tính năng phải có và phải kiểm, cùng bảng tóm tắt 8 nhóm | 2, 3 |
| Feature Check - Short (ẩn) | Bản rút gọn 7 nhóm của trang trên, có tài khoản thử | 3 |
| YomiHub Update | Các việc bắt buộc của mỗi đợt cập nhật (dòng 2–41) | 4 |
| YomiHub Update - Tóm tắt | 31 dòng rút gọn, đánh số cũ. Cột trạng thái ghi "Chưa làm" cho tất cả vì chưa ai cập nhật: **không dùng làm tình trạng thật** | 4 |
| Mẫu Thư Viện, Mẫu Extension, New Filter | Bản vẽ bố cục | 5 |
| Filter Error, Merge, Error Display, Google Play Books Screenshot (ẩn) | Ảnh chụp lỗi và ảnh mẫu | 5 |
| Website Update Apps, Extension Repo, Website Scan - Extension Repo, Subtitles Website | Danh sách địa chỉ | 6 |

Trang "Website Extension" được nhắc ở các mục 15, 34 và 43 nhưng **không có trong sheet này**. Cần danh sách đó thì hỏi chủ dự án. Sheet "Project GitHub" (danh sách dự án tham khảo) và "Kế Hoạch App Quản Lý Tủ Sách Cá Nhân" là hai tệp riêng, chưa chép vào đây.

## 2. Feature Check: 43 mục
| STT | Yêu cầu | Tình trạng |
|---|---|---|
| 1 | Kiểm tra cập nhật và tính năng mới của các dự án trong "Project GitHub", tối ưu mã rồi đưa vào ứng dụng | Một phần: Houdoku, Tiyo, Akat mới là liên kết tham khảo; chưa nâng Isar 4 |
| 2 | Làm mọi yêu cầu trong trang YomiHub Update (tất cả là bắt buộc) | Một phần, xem mục 4 |
| 3 | Đọc nhật ký hoạt động của ứng dụng và sửa lỗi ghi trong đó | Việc lặp lại mỗi bản |
| 4 | Giao diện Android và Windows tương thích, đồng nhất, cùng ngôn ngữ thiết kế | Một phần: Windows dùng thanh bên, điện thoại dùng thanh dưới |
| 5 | Đồng bộ được với kho tiện ích của Aniyomi, Nekoyomi, Kotatsu, IReader, Aidoku, LNReader | Một phần: Nyora mới đọc thử được danh sách |
| 6 | Các kho trong trang Extension Repo chạy được với ứng dụng | Một phần: kho `m2k3a` đã chết (404) |
| 7 | Tải xuống ổn định; bộ lọc chạy đủ với mọi tiện ích | Một phần: chưa thử đủ mọi loại tiện ích |
| 8 | Kiểm lỗi kỹ thuật giao diện, độ ổn định của Liquid Glass | Một phần |
| 9 | Tiện ích tương thích với ứng dụng | Một phần: tiện ích vBook mã hoá không chạy được |
| 10 | M-Extension-Server, ApkBridge, MiHon Extension Server ổn định | Đã có |
| 11 | Trình duyệt ổn định, cập nhật theo nhân Chromium và Firefox | Giới hạn: dùng WebView/WebView2 của hệ thống và GeckoView |
| 12 | VPN, DNS, AdBlock chạy ổn định, cập nhật theo Project GitHub | Một phần: chưa đo rò rỉ IP/DNS ngoài ứng dụng. 0.7.6 nâng chặn quảng cáo |
| 13 | Tiện ích Novel và Comic tải được chương, hình; cuộn vô hạn | Đã có |
| 14 | Đọc ebook và PDF ổn định | Đã có |
| 15 | Hình trong hình (PiP), kể cả với tiện ích trong "Website Extension" | Đã có; 0.7.6 thêm cho phim nhúng |
| 16 | Web Scanner ổn định, được cập nhật | Đã có |
| 17 | Đổi và cưỡng chế đổi URL, tên miền của tiện ích; đổi xong tiện ích vẫn chạy | Đã có |
| 18 | Thống nhất chữ và cách bố trí giữa Windows và Android | Một phần, như mục 4 |
| 19 | Cloudflare và Cloudflare Bypass ổn định | Một phần: CAPTCHA do người dùng tự giải |
| 20 | Check For Update chạy với các đường dẫn trong "Website Update Apps" | Đã có |
| 21 | Mở ứng dụng thì quét các trang trong "Website Scan", vào mục Extension Repo thì gợi ý kho tìm được, bỏ kho đã có sẵn | Đã có |
| 22 | Thư mục cục bộ trong Tải Xuống: ổn định, thêm được nhiều thư mục | Đã có |
| 23 | Màn hình mở ứng dụng dài 5 giây, logo bo tròn, chuyển động từ vuông thành tròn | Đã có |
| 24 | AirDrop & Quicksharing: gửi tệp giữa điện thoại với điện thoại, điện thoại với máy tính, máy tính với máy tính | Một phần: không có giao thức AirDrop thật của Apple |
| 25 | Trình theo dõi (tracker) ổn định | Đã có |
| 26 | Short Video & Video Short Scroll | Đã có |
| 27 | Dịch chữ trong ứng dụng sang mọi ngôn ngữ hỗ trợ | Đã có; một số chuỗi 0.7.6 còn tạm dùng tiếng Anh ở 42 ngôn ngữ (xem 14, mục 8.5) |
| 28 | Viết lại và tối ưu mã: dung lượng, tốc độ, độ mượt | Một phần, làm tiếp mỗi bản |
| 29 | Dịch ảnh (Image Translation) | Đã có |
| 30 | Tìm đoạn chữ chưa dịch rồi dịch | Đã có, soát lại mỗi bản |
| 31 | So "Project GitHub" với "Dự Án GitHub đã sử dụng", thiếu thì thêm | Đã có, soát lại mỗi bản |
| 32 | Mọi lỗi khi dùng phải ghi vào Nhật Ký Ứng Dụng (danh sách bên dưới) | Một phần |
| 33 | Bộ tính năng hợp nhất tiện ích | Đã có |
| 34 | Cài đặt ngôn ngữ và NSFW của tiện ích trong "Website Extension" | Đã có |
| 35 | Health Connect ổn định | Đã có |
| 36 | Google Play Books ổn định, giao diện theo ảnh mẫu | Đã có |
| 37 | Giao diện bộ đã hợp nhất theo trang Merge, thử với các kho trong "Extension Repo", có ký hiệu cho bộ đã hợp nhất | Đã có |
| 38 | Người dùng tự chọn tiện ích để hợp nhất; gom hết vào cài đặt Hợp Nhất Tiện Ích | Đã có |
| 39 | Lưu vị trí video để lần sau xem tiếp đúng chỗ (tham khảo Aniyomi, Nekoyomi, Mangayomi, Resume A Video) | Đã có |
| 40 | Booru App chạy đủ tính năng | Đã có |
| 41 | Bật/tắt từng bộ tính năng và kho của Truyện, Phim & Điện Ảnh, Tiểu Thuyết | Đã có |
| 42 | Sao lưu qua Telegram (tham khảo Telegram Bot Project, Kotatsu) | Đã có |
| 43 | Kiểm tổng thể xem có giật, lag; quay video và chụp màn hình khi kiểm | Việc lặp lại mỗi bản |

**Mục 32, các lỗi phải có trong nhật ký:** tiện ích không tải được nội dung; giải Cloudflare thất bại; giải xong mà tiện ích vẫn không tải được; tải xuống hỏng; video không tải được; video không thoát được; trình phát không lưu đúng vị trí; quét bộ lọc không chạy; không vào được cài đặt Wi-Fi của máy. Danh sách này không giới hạn.

**Mục 43, cách kiểm:** thử mọi tính năng và mọi tiện ích; việc kiểm, quay và chụp phải đúng tính năng, đúng cài đặt và làm ngay trong ứng dụng.

## 3. Tám nhóm trong bảng tóm tắt
| Nhóm | Mục | Dự án tham khảo được nêu tên |
|---|---|---|
| Lõi, tối ưu | 1, 2, 28, 31, 41 | Isar libmdbx, hybridclr, onnxruntime; Aniyomi, Nekoyomi, Mangayomi, Kotatsu, Tachiyomi, MiHon, Aidoku, Anikku, Miyomi, Tachimanga, Zenbu, LNReader, vBook, IReader, LeechText, Yomikiru, Yomihon, Zenshin, Nyora, Nuvio, Houdoku, Tiyo, Akat, Frank Yomik; MicroG, ReVanced Manager |
| Kho tiện ích, bộ lọc, máy chủ | 5, 6, 7, 9, 10, 17, 21, 34 | M-Extension-Server, ApkBridge, mangayomi-server, mihon-proxy; kho Keiyoshi, Kavita, Suwayomi, Kareadita, Yuzono |
| Trình duyệt, mạng, bảo mật | 11, 12, 16, 19 | Chromium, Firefox, Cốc Cốc, Donut Browser, fingerprintjs, creepjs, botasaurus, altcha; AdBlock, uBlock Origin, uBlock, AdGuard, Tampermonkey; Tor, Cloudflare WARP, Hola, OpenVPN, WireGuard, SoftEther, AdGuard VPN, Urban, Hotspot Shield, Windscribe, NetSetMan, LibreSpeed; CloudScraper, CloakBrowser; SiteCheck, Waymap; devtools-detector |
| Trình đọc và trình phát | 13, 14, 15, 26, 36, 39 | react-pageflip, booklet, pagecurl; Sigil, Calibre, FBReader, Foxit, PDF24, iLovePDF; GifView; VLC, NewPipe, Picture-in-Picture API; ShortStream, scrolly-video; m3u8_StreamSniper, media-extractor; resumeAVideo, videojs-resume |
| Giao diện, ngôn ngữ | 4, 8, 18, 23, 27, 29, 30 | Giao diện mới của Mangayomi, liquid-glass, Yomi-Logo; pix2pix, sherpa-onnx, Frank Yomik |
| Tải xuống, chia sẻ, sao lưu | 20, 22, 24, 42 | Rclone, GAM, Cyberduck, onedrive, driftsync, DropboxSyncer, TeraBox API, MediaFire, FreeFileSync, python-telegram-bot; opendrop, quickshare, rquickshare; ytDownloader; PeaZip, 7zip, ZipXtract |
| Tiện ích, hợp nhất, theo dõi | 25, 33, 35, 37, 38, 40 | AniList, Kitsu, MALSync, Simkl, Trakt, MangaUpdates, Shikimori, Bangumi, AnymeX, AniSync, Tankobun, Rokku, Health Connect; BooruHub, Boorusama, boorusphere, danbooru; Personal-Bookshelf; gridstack.js; Google Lens, SauceNAO; mã QR/mã vạch; Âm Lịch |
| Nhật ký lỗi, kiểm thử | 3, 32, 43 | Log và mã đối chiếu từ Aniyomi, Nekoyomi, Mangayomi, Kotatsu, MiHon, Tachiyomi |

Bảng này còn hai yêu cầu chung: **toàn bộ ứng dụng phải là ứng dụng Native**, và mã phải chạy được trên Android 6.0. Trước khi lấy mã của một dự án, xem bản quyền và tình trạng kho ở 14 (mục 8.1).

## 4. YomiHub Update: việc bắt buộc
Số trong cột đầu là số dòng của sheet ngày 31/12/2026. Dòng 21 được thêm sau, nên các bảng đối chiếu 0.7.4 và 0.7.5 dùng số nhỏ hơn 1 kể từ dòng 22 (ví dụ `R26` ở đó là dòng 27 ở đây). Nhiều dòng mở đầu bằng "quét mã nguồn của các bộ project…"; danh sách dự án đã gom ở mục 3.

| Dòng | Yêu cầu | Tình trạng |
|---|---|---|
| 2 | Đọc nhật ký, sửa lỗi và cảnh báo, làm ứng dụng mượt hơn | Việc lặp lại mỗi bản |
| 3 | Thêm dự án còn thiếu vào "Dự Án GitHub đã sử dụng" | Đã có, soát lại mỗi bản |
| 4 | Bộ lọc: mọi lựa chọn là ô chọn, bấm được (lỗi mẫu: Thể Loại của DamCoNuong); Danh Mục phải đánh dấu bộ đã thêm; sửa Đề Xuất; làm bộ lọc mới theo trang New Filter, chọn cũ/mới trong Giao Diện; đưa mã lên `YomiHub-Plugin-Filter` kèm hướng dẫn tích hợp cho tiện ích | Một phần: đã có hai bộ lọc; plugin chưa tách hẳn |
| 5 | Sửa lỗi ApkBridge và M-Extension Server; đưa đủ MiHon Proxy Server, ApkBridge, M-Extension Server vào **mọi** bộ cài | Đã có |
| 6 | Tích hợp tính năng của Yomikiru, Yomihon, Zenshin, Nyora, Nuvio, Mangayomi, Kotatsu, Tampermonkey, GIF Viewer | Một phần: Yomihon thiếu đọc dọc kiểu Nhật; Nyora mới thử nghiệm |
| 7 | Tách hẳn Truyện Tranh ra `YomiHub-Plugin-Comic-Manga`; tải và cập nhật trong Cài Đặt Bật/Tắt Tính Năng | Một phần: mã đã có ở kho plugin, ứng dụng vẫn dựng từ mã chính |
| 8 | Tách hẳn Phim & Truyền Hình ra `YomiHub-Plugin-Film-Anime`, cách tải như dòng 7 | Như dòng 7 |
| 9 | Tách hẳn Tiểu Thuyết ra `YomiHub-Plugin-Novel-Light-Novel`, cách tải như dòng 7 | Như dòng 7 |
| 10 | Sửa Lịch Sử: hiển thị, sắp xếp và bộ lọc đang sai | Đã có |
| 11 | Tách hẳn Booru ra `YomiHub-Plugin-Booru`, cách tải như dòng 7 | Như dòng 7 |
| 12 | Tách hẳn VPN ra `Yomi-VPN`; tải và cập nhật trong cài đặt VPN & DNS | Như dòng 7 |
| 13 | Nút Thông báo hình quả chuông ngay dưới Thư Viện; mọi thông báo gom về đó, không hiện chỗ khác; gộp Hoạt Động vào Thông Báo | Đã có |
| 14 | Làm lại giao diện Thư Viện và Extension theo hai bản mẫu; đổi được kích thước lưới; không nút nào bị che | Đã có |
| 15 | Tủ Sách Cá Nhân: nút đặt cạnh Booru App ở màn hình chính, bật/tắt được, theo file kế hoạch riêng; tách ra `YomiHub-Plugin-Paper-Bookcase` | Một phần: tính năng đã có, plugin như dòng 7 |
| 16 | Kèm sẵn toàn bộ `YomiHub-Extension-Repo`, bỏ các nguồn 18+ | Đã có |
| 17 | Tích hợp Frank Yomik, Browser Fingerprint, Anti-bot Signature, Houdoku, Tiyo, Akat | Một phần: ba dự án cuối mới là liên kết; Frank Yomik cần máy chủ của người dùng |
| 18 | Sửa lỗi không xem được video trên Windows | 0.7.6: phim AVSub đã phát được trên Windows; chưa thử mọi nguồn |
| 19 | Mở Short Video cho mọi tiện ích ngoài có hỗ trợ | Đã có |
| 20 | Tích hợp DevTools Project và Widget Project | Đã có |
| 21 | Phát video WebView ngay trong trình phát của ứng dụng; sửa lỗi cũ của trình phát; mọi video đều tải xuống được | Làm ở 0.7.6, còn giới hạn (xem 18 mục 4 và Issues của kho tiện ích) |
| 22 | Hiệu ứng lật trang trong cài đặt trình đọc truyện và tiểu thuyết | Đã có |
| 23 | Google Lens và SauceNAO trong tìm kiếm bằng hình ảnh | Đã có |
| 24 | Tạo và quét mã QR, mã vạch | Đã có |
| 25 | Isar libmdbx; viết lại mã cho Android 6.0 | Một phần: có bản Android 6; chưa nâng Isar 4 (chủ dự án cho để sau) |
| 26 | Giao diện mới của Mangayomi, đổi qua lại giữa YomiHub Old Version và New Version; không mục nào bị che hay đè như ảnh Error Display | Một phần: để sau việc thay nguyên giao diện 0.9.96 |
| 27 | Sửa lỗi sao lưu và khôi phục; chọn được mục cần sao lưu (danh sách bên dưới); nút Sao Lưu trong Thư Viện, bấm là chạy theo cài đặt sẵn | Đã có |
| 28 | Mỗi lần ghi nhật ký kèm phiên bản ứng dụng, thiết bị và hệ điều hành | Đã có |
| 29 | Đưa lại Hợp Nhất Các Bộ khác nguồn, tách khỏi Hợp Nhất Tiện Ích, đặt trong Cài Đặt Ứng Dụng | Đã có |
| 30 | Ứng dụng tự đóng khi cập nhật để bộ cài chạy ổn định | Đã có |
| 31 | Google Drive: đăng nhập bằng tài khoản Google, tách với cách dùng Client ID; bấm vào Google Drive mới hiện hai lựa chọn; biểu tượng Google | Đã có |
| 32 | Microsoft OneDrive: như dòng 31, biểu tượng Microsoft | Một phần: chờ Microsoft duyệt ứng dụng |
| 33 | Dropbox: như dòng 31, biểu tượng Dropbox | Một phần: chờ Dropbox duyệt |
| 34 | TeraBox: đăng nhập bằng tài khoản, biểu tượng TeraBox | Một phần: chờ TeraBox duyệt |
| 35 | Đổi biểu tượng MediaFire theo ảnh trong sheet | Đã có |
| 36 | Đổi biểu tượng Telegram Bot theo ảnh trong sheet | Đã có |
| 37 | Số bản sao lưu trên đám mây bằng số đặt trong Sao Lưu & Đồng Bộ; thư mục mặc định tên `YomiHub` | Đã có |
| 38 | Logo mới lấy từ kho `Yomi-Logo` (`YomiHub_result.ico`, `YomiHub.png`), kích thước theo sheet riêng, **không đổi thiết kế gốc** | Đã có |
| 39 | README theo mẫu Standard.md, chỉ giới thiệu ứng dụng và tính năng, nút Download mở Release mới nhất; Trang Chủ và Chính Sách Quyền Riêng Tư cùng thiết kế, có liên kết qua lại, link tải mới nhất; **không nhắc Kiritokmn Extension Repo** trong README và web | Làm lại mỗi bản (xem 17) |
| 40 | Tên tệp nhật ký bắt đầu bằng `YomiHub-log` | Đã có |
| 41 | Sửa treo, lag, văng | Một phần, làm tiếp mỗi bản |

**Dòng 27, các mục phải sao lưu được:** lịch sử tìm kiếm và cài đặt Booru; kho tiện ích đã thêm; tiện ích đã cài, đã ghim, đã hợp nhất; bộ đã hợp nhất; cách hiển thị và sắp xếp từng Danh Mục; lịch sử trình duyệt web; cài đặt VPN. Lịch sử web và VPN có công tắc riêng.

**Tài liệu sheet chỉ định cho đăng nhập đám mây:**
- Google: `developers.google.com/identity/sign-in/web/sign-in`, `developer.android.com/identity/authorization`, `developers.google.com/identity/protocols/oauth2/native-app`
- Microsoft: `learn.microsoft.com/en-us/entra/identity-platform/v2-oauth2-auth-code-flow`, `learn.microsoft.com/en-us/plugins/plugin-authentication-oauth`, `learn.microsoft.com/en-us/azure/api-management/api-management-howto-protect-backend-with-aad`
- Dropbox: `docs.dropboxapi.com/dropbox-api/docs/get-started/welcome`, `…/docs/oauth`, `…/docs/auth-types`, `www.dropbox.com/developers/paper-api-alpha`
- TeraBox: `www.terabox.com/integrations/docs/vietnamese`

## 5. Các trang chỉ có hình
**Mẫu Thư Viện** (1 bản vẽ). Hai khối xếp dọc, cách nhau bằng đường kẻ:
1. "Lịch sử" bên trái, "→ Xem thêm" bên phải; dưới là một hàng bìa cuộn ngang.
2. Một dãy nút Danh mục, cuối dãy là "→ Xem thêm"; dưới là một hàng bìa cuộn ngang.

**Mẫu Extension** (2 bản vẽ). Thanh trên có "Bộ lọc" bên trái, "Cài Đặt" sát mép phải. Dưới là khối "Phổ Biến" rồi khối "Mới Nhất", mỗi khối có "→ Xem thêm" và một hàng bìa cuộn ngang. Bản vẽ thứ hai thêm nút "Short" cạnh "Bộ lọc", dùng cho tiện ích có Short Video.

**New Filter** (bảng ô). Hàng nút: Đặt Lại, Nạp Bộ Lọc, Đánh Dấu, Bộ Lọc. Dưới là các ô theo thứ tự: Sắp Xếp, Tình Trạng, Danh Mục, Phân Loại Nội Dung, Quốc Gia Phát Hành, Năm Phát Hành, Tìm Theo, Đánh Giá, Bản Dịch, Thể Loại. Lựa chọn trong mỗi ô lấy từ tiện ích. Mã: `overlay/lib/yomihub/filters/filter_v2_classifier.dart`, `filter_v2_sheet.dart`.

**Filter Error** (1 ảnh). Bộ lọc của DamCoNuong: nhóm Thể loại chỉ hiện tên, không có ô chọn nên không bấm được, trong khi dòng "Đang tải toàn bộ bộ lọc của tiện ích…" vẫn chạy.

**Merge** (1 ảnh trang chi tiết truyện). Chủ dự án khoanh khoảng trống giữa hàng "Đề xuất / Liên quan" và dòng "N chương", ghi: "Thêm cài đặt chọn nguồn để đọc sau khi hợp nhất vào khu vực này". Mã liên quan: `overlay/lib/yomihub/merge/chapter_origins.dart`, `modules/manga/detail`.

**Error Display** (1 ảnh). Màn Thêm với Liquid Glass: thanh điều hướng nổi bị vẽ hai lớp lệch nhau và nằm sát, che mục Cài đặt. Đây là mẫu lỗi không được để lặp lại.

**Google Play Books Screenshot** (21 ảnh ứng dụng Play Sách, nền tối). Ảnh có thư viện cá nhân của chủ dự án nên không đưa lên kho công khai; bố cục cần theo:
- Thanh tìm kiếm trên cùng kèm ảnh đại diện. Thanh dưới 4 mục: Trang chủ, Thư viện, Danh sách yêu thích, Cửa hàng.
- **Trang chủ:** hàng sách đang đọc có "Đã hoàn tất N%"; hai thẻ Sách điện tử và Sách nói; các hàng gợi ý cuộn ngang (bán chạy, mới phát hành…), mỗi hàng có mũi tên xem thêm; cuối trang là Khám phá Play Sách.
- **Thư viện:** 4 thẻ Sách của bạn, Giá sách, Loạt sách, Sắp có.
  - Sách của bạn: nút lọc, Gần đây, Định dạng, Trạng thái; mỗi dòng có bìa, tên, tác giả, phần trăm đã đọc, dấu đã tải. Chọn nhiều cuốn thì hiện bảng dưới: Thêm vào kệ sách, Xoá cuốn sách đã tải xuống, Đánh dấu là đã đọc xong.
  - Giá sách: tên kệ và số cuốn, nút nổi Tạo mới; ô đặt tên tối đa 50 ký tự.
  - Loạt sách và Sắp có: có hình và câu giải thích khi trống. Sắp có lọc theo Trạng thái (Tất cả, Có thể đặt hàng trước, Đã đặt hàng trước, Đã đăng ký) và Giá (thanh kéo), có nút Xoá tất cả và Áp dụng.
- **Danh sách yêu thích:** 2 thẻ Danh sách yêu thích và Mới duyệt xem gần đây. Sắp xếp theo Mới thêm gần đây, Giá, Tên sách, Tác giả. Bộ lọc đầy đủ gồm Sắp xếp, Định dạng, Giá, Giảm giá, Chia sẻ với gia đình, Ngôn ngữ, Tuổi, Điểm xếp hạng.

## 6. Danh sách địa chỉ
### 6.1. Website Update Apps (nguồn cho Check For Update)
- **Chính:** `github.com/YomiHub-Project/YomiHub-Project`, trang `/releases` của kho đó, và tệp 16 trong thư mục này trên nhánh `main`.
- **Phụ:** `github.com/kiritokmn1403/YomiHub-Project` và `/releases`; 3 thư mục Google Drive; 3 thư mục MediaFire (YomiHub, Alpha, Beta). Mã thư mục nằm trong `overlay/lib/yomihub/update/multi_source_update.dart`.

### 6.2. Extension Repo (kho dùng để thử tương thích)
| Kho | Địa chỉ | Ghi chú |
|---|---|---|
| Aidoku Community | `https://aidoku-community.github.io/sources/index.min.json` | Trong danh sách gợi ý của ứng dụng |
| Kavita | `https://raw.githubusercontent.com/Kareadita/tach-extension/repo/index.min.json` | Trong danh sách gợi ý |
| IReader | `https://raw.githubusercontent.com/IReaderorg/IReader-extensions/repov2/index.min.json` | Trong danh sách gợi ý |
| m2k3a (3 tệp: `index.json`, `anime_index.json`, `novel_index.json`) | `https://raw.githubusercontent.com/m2k3a/mangayomi-extensions/main/` | Đã chết (404), ứng dụng loại khỏi gợi ý từ 0.7.2 |
| LNReader | `https://raw.githubusercontent.com/LNReader/lnreader-plugins/plugins/v3.0.0/.dist/plugins.min.json` | Trong danh sách gợi ý |
| Yūzōnō | `https://raw.githubusercontent.com/yuzono/anime-repo/repo/index.min.json` | Trong danh sách gợi ý |
| Kegareta Sauces | `https://raw.githubusercontent.com/gato404/kegareta-sauces/main/index.json` | Trong danh sách gợi ý |
| FelipeGFA | `https://raw.githubusercontent.com/FelipeGFA/extensoes/repo/index.min.json` | Trong danh sách gợi ý |
| Keiyoushi | `https://raw.githubusercontent.com/keiyoushi/extensions/repo/index.pb` | Trong danh sách gợi ý, định dạng `.pb` |
| Kotatsu Multi Parsers | `https://github.com/Shebyyy/kotatsu-multi-parsers` | Trang được quét, xem 6.3 |
| IReader (trang kho) | `https://github.com/IReaderorg/IReader-extensions`, `https://p.codekk.com/detail/Android/IReaderorg/IReader-extensions` | Trang được quét, xem 6.3 |

### 6.3. Website Scan - Extension Repo (trang để quét tìm kho)
Đủ 13 trang trong sheet đều đã có trong `overlay/lib/yomihub/repos/repo_discovery.dart`:
`wotaku.wiki`, `miyomi.app`, `bio.link/iitachiyomi`, `mikkiio.github.io/repos/`, `tachiyomitips.com/tachiyomi-extension-repo/`, `observeroftime.frama.io/tachiyomi-extensions/`, `everythingmoe.com/post/aniyomirepo.html`, `x.noz.one`, `github.com/Shebyyy/kotatsu-multi-parsers`, `lnreader.app/plugins`, `github.com/IReaderorg/IReader-extensions`, `vbookext.me/sources`, `p.codekk.com/detail/Android/IReaderorg/IReader-extensions`.

### 6.4. Subtitles Website (trang phụ đề)
| Trang | Trong ứng dụng |
|---|---|
| `thesubtitledb.org`, `subtitlecat.com`, `addic7ed.com`, `moviesubtitles.org` | Tìm thẳng trong ứng dụng (`overlay/lib/services/fetch_subtitles.dart`) |
| `subsource.net`, `subtitlefinder.com`, `dl.opensubtitles.org/en/search/sublanguageid-all`, `opensubtitles.org/vi`, `cleansubtitle.com/tools/subtitle-downloader`, `subtitlely.com/subtitles`, `sub-scene.com` | Có liên kết mở trang (`overlay/lib/modules/anime/widgets/search_subtitles.dart`) |

## 7. Việc còn lại rút ra từ sheet
1. Đối chiếu lại đủ 43 mục Feature Check và 40 dòng YomiHub Update trên mã 0.7.6.
2. Tách hẳn 7 plugin khỏi ứng dụng (dòng 4, 7–9, 11, 12, 15). Chủ dự án đã cho để sau ở 0.7.5 và 0.7.6.
3. Isar 4 (dòng 25) và giao diện Mangayomi 0.9.96 nguyên khối (dòng 26), cũng đã cho để sau.
4. OneDrive, Dropbox, TeraBox: chờ nhà cung cấp duyệt (dòng 32–34).
5. Yomihon đọc dọc, Nyora, Houdoku, Tiyo, Akat (dòng 6, 17).
6. Gửi tệp giữa hai máy thật, đo rò rỉ IP/DNS (mục 12, 24).
