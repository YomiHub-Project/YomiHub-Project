# Tính năng của ứng dụng YomiHub

Danh sách này lập ngày 28/12/2026 từ mã nguồn 0.7.5 (`overlay/lib`, `tizen/`), theo yêu cầu của chủ dự án. Tệp 13 nói về **công cụ làm việc**; tệp này nói về **chính ứng dụng**. Giới hạn chi tiết và quyết định đã chốt nằm ở 14.

**Cách dùng:** trước khi kết luận "chưa có tính năng X", tìm ở đây rồi mở đúng thư mục mã. Có tên trong danh sách nghĩa là mã đã có; nó **không** có nghĩa là đã kiểm trên mọi máy. Kết quả kiểm thử từng bản nằm ở `audit/audit-<bản>/` và `TECHNICAL_UPDATE_NOTES.md`.

**Cột TV:** ✓ = có trên YomiHub Android TV, ✗ = bị ẩn trên TV. Samsung TV là mã riêng, xem mục 14.

## 1. Thư viện và điều hướng
| Tính năng | Mở ở đâu | Mã | TV |
|---|---|---|---|
| Thư viện Comic, Film & Movie, Novel: danh mục, tìm, lọc, sắp xếp | Thanh điều hướng | `modules/library` | Chỉ Film |
| Mẫu Thư Viện: dải Lịch sử, hàng bìa theo danh mục, chỉnh **Kích thước lưới**, công tắc về bố cục cũ | Thư viện; Cài đặt › Giao diện | `yomihub/library/library_template.dart` | ✓ |
| Giữ vị trí cuộn từng danh mục (0.7.5) | Tự động | `yhLibraryVerticalKey`, `yhLibraryStripKey` | ✓ |
| Nút Sao lưu nhanh | Thư viện | `yomihub/backup/quick_backup.dart` | ✓ |
| Lịch sử, Cập nhật, Lịch phát hành, Thống kê, Danh mục | Thanh điều hướng, Thêm | `modules/history`, `updates`, `calendar`, `more/statistics`, `more/categories` | ✓ |
| Thư viện theo dịch vụ theo dõi | Thanh điều hướng | `modules/tracker_library` | ✓ |
| Trung tâm Thông báo (quả chuông) | Ngay sau Thư viện | `yomihub/notify/notification_center.dart` | ✓ |
| Nguồn cục bộ: nhiều thư mục, quét lại, kéo xuống làm mới, báo thiếu quyền kèm nút cấp quyền | Duyệt › Nguồn cục bộ; Cài đặt › Tải xuống | `yomihub/library/local_*` | ✓ |
| Nhận chương/tập đã tải từ app khác (Mangayomi, Mihon/Tachiyomi, Aniyomi, Nekoyomi, Komikku, Kotatsu, LNReader) | Cài đặt › Tải xuống | `yomihub/library/foreign_downloads.dart` | ✓ |
| Hợp nhất các bộ trùng, tách lại | Thêm, Cài đặt | `yomihub/merge/content_merge_screen.dart` | ✓ |
| Chuyển nguồn một bộ hoặc hàng loạt | Chi tiết bộ; Thêm | `modules/mass_migration` | ✓ |
| Sắp xếp và ẩn/hiện mục điều hướng | Cài đặt › Giao diện | `custom_navigation_settings.dart` | ✓ |

## 2. Tiện ích và duyệt nguồn
| Tính năng | Mã |
|---|---|
| Bộ chạy tiện ích: Mangayomi (Dart, JavaScript), Mihon/Aniyomi (APK), LNReader, Aidoku; cầu nối Kotatsu, vBook, IReader | `eval/`, `yomihub/kotatsu`, `vbook`, `ireader` |
| Kho tiện ích: thêm nhiều URL cùng lúc, kho đề xuất, tìm kho chết (404), tự cập nhật mỗi ngày | `yomihub/repos` |
| Mẫu Extension: Phổ biến / Mới nhất / Bộ lọc / Cài đặt, chỉnh kích thước lưới | `yomihub/browse/source_overview.dart` |
| Cập nhật tất cả tiện ích | `yomihub/extensions/extension_update_all.dart` |
| **Ghi vào Nhật ký ứng dụng khi tiện ích không cài hoặc không cập nhật được** (0.7.5, quy tắc ở 07) | `yomihub/extensions/ext_install_log.dart` |
| Đổi URL, thêm URL phụ, cưỡng chế đổi URL của nguồn | `yomihub/extensions/url_override.dart` |
| Hợp nhất tiện ích, tách nhóm | `yomihub/extensions/merge_screen.dart`, `yomihub/merge` |
| Tìm kiếm toàn cục, đề xuất, bộ liên quan, thứ tự xem | `modules/browse/global_search`, `yomihub/browse`, `modules/manga/detail` |
| Bộ lọc cũ và **Bộ lọc mới** (10 nhóm, ô chọn 2 hoặc 3 trạng thái tuỳ loại lọc, riêng lọc chữ là ô nhập), lưu bộ lọc, ẩn mục đã xem / đã có / không bìa, loại từ khoá | `yomihub/filters` |
| M-Extension-Server + ApkBridge để chạy tiện ích APK trên Windows; cài tự động, tìm trong LAN | `yomihub/mes`, `services/m_extension_server.dart` |
| Kiểm tra tệp APK tiện ích; tạo và sửa mã tiện ích trong app | `yomihub/apk`, `modules/browse/extension/edit_code.dart` |

## 3. Đọc truyện tranh (TV: ✗)
- 7 chế độ: dọc, trái sang phải, phải sang trái, dọc liên tục, webtoon, ngang liên tục, ngang liên tục phải sang trái.
- Trang đôi tự động, tách trang rộng, xoay vừa màn hình, cắt viền, thu phóng, lề webtoon, nền, tự cuộn, nạp trước trang.
- Vùng chạm lật trang, đảo vùng chạm, phím tắt mở rộng kiểu Yomikiru, hiệu ứng lật trang.
- Bộ lọc màu (độ sáng, tương phản, thang xám, đảo màu), chớp màn hình khi sang trang.
- Dấu trang, danh sách chương, đánh dấu chương trùng đã đọc, đặt ảnh làm bìa, lưu, chia sẻ, **tìm ảnh** (Google Lens, SauceNAO).
- **Dịch ảnh**: bộ máy có sẵn hoặc máy chủ Frank Yomik của người dùng.
- Mã: `modules/manga/reader`, `yomihub/reader`, `yomihub/integrations`, `yomihub/search`.

## 4. Xem phim và anime (TV: ✓)
- Trình phát `libmpv`/`media_kit`; trang phát riêng cho nguồn chỉ có trình phát web (kể cả YouTube).
- Chọn máy chủ, chất lượng mặc định, tự chuyển máy chủ khi tải quá lâu, giữ vị trí khi đổi máy chủ, xem tiếp chỗ dở.
- Phụ đề: nạp tệp, tìm trực tuyến (TheSubtitleDB API v1, Wyzie), độ trễ, tốc độ, kiểu chữ, libass. Âm thanh: ngôn ngữ ưu tiên, số kênh, giữ cao độ.
- AniSkip, bỏ qua mở đầu, SponsorBlock, tốc độ phát, tỉ lệ khung hình, tua chạm đúp, vuốt chỉnh độ sáng và âm lượng.
- Giải mã phần cứng, gpu-next, khử dải màu, cấu hình mpv, **shader** có câu hỏi giữ hay bỏ, nút tuỳ chỉnh (kể cả nhập từ `mangayomi://add-button`).
- PiP hệ thống (Android 8+), cửa sổ thu nhỏ trong app, **Short Video** cho mọi nguồn phim.
- Phát torrent qua `services/torrent_server.dart`; cầu HTTP/2 cho máy chủ chỉ nhận HTTP/2.
- Trình phát dành cho TV điều khiển bằng D-pad, có công tắc.
- Mã: `modules/anime`, `yomihub/player`, `yomihub/net`.
- Máy chủ web và máy chủ thường dùng chung một màn hình phát (0.7.6): thanh tiến trình ở dưới, cùng nút và cài đặt; danh sách chất lượng gồm cả hai loại, đổi qua lại giữ vị trí. Nút Tải lại, Xem trang gốc (ẩn trên TV). Mã: `yomihub/player/web_engine.dart`, `web_player.dart`, `web_subtitles.dart`.
- Khi mở máy chủ web, trang bị giấu: chỉ có vòng xoay của trình phát cho tới khi phim sẵn sàng. Trang cần người bấm (xác minh, đăng nhập) hoặc quá 15 giây thì hiện dòng nhắc và nút Xem trang gốc.
- Giới hạn của máy chủ web: âm lượng tối đa 100 %; shader thay bằng bộ lọc làm nét; nút Lua, chương phim và đổi bộ giải mã không có; phụ đề mà trang tự vẽ bằng HTML không tách ra được.

## 5. Tiểu thuyết, Ebook và PDF (TV: ✗)
- Novel: chủ đề, phông, cỡ chữ, giãn dòng (preset Gọn/Chuẩn/Thoáng), căn lề, một hoặc hai trang, cuộn vô hạn, tự cuộn, **đọc to (TTS)**, dịch chương và song ngữ, thời gian đọc ước tính.
- Ebook: EPUB, AZW3, MOBI, AZW, PRC, FB2, TXT, HTML; mục lục, dấu trang, tìm trong sách.
- PDF: nhảy trang, công cụ iLovePDF (cần khoá của người dùng).
- Mã: `modules/novel`, `yomihub/reader`, `yomihub/ebook`.

## 6. Nhóm chỉ có trên điện thoại và Windows (TV: ✗)
| Tính năng | Nội dung | Mã |
|---|---|---|
| Google Play Books | Trang chủ, Thư viện, Yêu thích, Cửa hàng; chế độ trình đọc máy tính | `yomihub/playbooks` |
| Booru | 10 trang có sẵn, thêm trang riêng, yêu thích, thẻ bị chặn, API key, công tắc nội dung 18+, tải xuống | `yomihub/booru` |
| Tủ Sách Cá Nhân | Bộ, tập, thư mục, ấn phẩm; cần mua; người mượn; giá và nơi mua; quét ISBN từng mã hoặc hàng loạt; nhận diện bìa bằng ảnh; tin sách mới; nhập/xuất CSV | `yomihub/bookshelf` |

## 7. Trình duyệt, Cloudflare và chặn quảng cáo (TV: ✓)
- Trình duyệt nhiều tab, lịch sử, mở tab nền, chọn nhân trình duyệt, chống dấu vân tay.
- **Savior**: bắt link video/nhạc/m3u8 của trang, tải bằng link. **Web Scanner**: xem mã và script của trang.
- AdBlock theo danh sách tên miền, lọc quảng cáo trong luồng HLS, dọn trang kiểu Tampermonkey, userscript.
- Cloudflare: WebView tích hợp, CloakBrowser, FlareSolverr/Byparr của người dùng. CAPTCHA do người dùng tự giải.
- Mã: `yomihub/browser`, `savior`, `scanner`, `cloudflare`, `cloudscraper`.

## 8. Mạng, VPN và DNS (TV: ✓)
- Loại kết nối: Tor (cầu nối, đổi danh tính, kill switch, tự chuyển qua Tor khi bị chặn), Cloudflare WARP, WireGuard, OpenVPN, SoftEther/VPN Gate, Xray, proxy HTTP(S)/SOCKS5, AdGuard VPN, Urban VPN. Mỗi lúc chỉ bật một dịch vụ.
- Phạm vi: chỉ YomiHub, ứng dụng đã chọn, hoặc toàn thiết bị; chọn riêng tiện ích và nguồn Booru.
- DNS-over-HTTPS nhiều nhà cung cấp (Cloudflare, Google, AdGuard, Quad9, ControlD, Mullvad…) và DNS thường.
- SpeedTest (LibreSpeed), Cài Đặt Wifi (mật khẩu đã lưu, hồ sơ NetSetMan, ping).
- Mã: `yomihub/vpn`, `services/http`, `yomihub/speedtest`, `yomihub/wifi`.

## 9. Sao lưu và đồng bộ (TV: ✓)
- Sao lưu cục bộ theo lịch, mã hoá, mức nén, số bản giữ lại; 6 công tắc riêng: Booru, Tủ Sách, kho tiện ích, nhóm tiện ích hợp nhất, lịch sử trình duyệt, VPN & DNS.
- Khôi phục: giữ dữ liệu cũ hoặc thay thế; nhận bản sao lưu của app khác; hoàn tác thay đổi gần nhất.
- Đám mây: Google Drive, OneDrive, Dropbox, TeraBox, MediaFire, Telegram Bot, Rclone, WebDAV. Đăng nhập một chạm của OneDrive, Dropbox và TeraBox còn chờ nhà cung cấp duyệt (xem 14).
- Đồng bộ tiến độ qua máy chủ đồng bộ.
- Mã: `modules/more/data_and_storage`, `yomihub/backup`, `yomihub/cloud`, `services/sync`.

## 10. Tải xuống (TV: ✓)
- Hàng đợi, tải song song, độ trễ, chỉ khi có Wi-Fi, lưu CBZ, xoá sau khi đọc, thư mục tải tuỳ chọn, lập chỉ mục tải xuống (nhận cả thư mục tải của Mihon/Aniyomi `downloads/<nguồn>/<bộ>/`; báo và cho chọn lại khi ổ đĩa đổi chữ cái).
- Tải phim HLS/MP4, thử máy chủ kế tiếp khi lỗi. Mã: `services/download_manager`, `modules/more/settings/downloads`.
- Phim chỉ phát được trong trang web của máy chủ (0.7.7): ứng dụng mở trang ẩn và ghi lại phim khi trang phát, rồi ghép thành `.mp4`. Không tải phim DRM, phim trực tiếp, YouTube; chưa ghép được WebM. Mã: `yomihub/player/web_capture.dart`, `yomihub/video/capture_arrange.dart`. **Chưa thử trên thiết bị thật.**

## 11. Dịch vụ theo dõi
MyAnimeList, AniList, Kitsu, Simkl, Trakt.tv, Shikimori, Bangumi, MangaUpdates, Kavita, Suwayomi. Tự cập nhật tiến độ, nhảy tới chương đang đọc, hàng đợi khi mất mạng, xuất danh sách MAL (XML). Mã: `services/trackers`, `yomihub/trackers`.

## 12. Giao diện và ngôn ngữ
- Ba kiểu: YomiHub Old Version, Shiori (0.9.95), YomiHub New Version (v2). Liquid Glass, chủ đề, nền đen tuyền, phông, tỉ lệ giao diện.
- 66 tệp ngôn ngữ cho phần YomiHub (`assets/yomihub_i18n`). Mã: `yomihub/ui`, `yomihub/i18n`.

## 13. Tiện ích khác
| Tính năng | Mã |
|---|---|
| Bật/tắt từng nhóm tính năng; 7 plugin dữ liệu (TV thấy 3: Phim, Bộ lọc, VPN) | `yomihub/features`, `yomihub/plugins` |
| Mã QR và mã vạch: quét bằng camera hoặc từ ảnh, tạo, lưu PNG | `yomihub/qr` |
| AirDrop & Quicksharing: gửi/nhận tệp qua Wi-Fi, Quick Share, Bluetooth (không phải AirDrop thật của Apple) | `yomihub/share` |
| GIF Viewer (GIF, WebP, APNG) | `yomihub/gif` |
| Health Connect, nhắc nghỉ mắt 20-20-20 | `yomihub/health` |
| microG, widget màn hình chính Android, Discord RPC | `yomihub/microg`, `yomihub/widget` |
| Khoá ứng dụng | `modules/more/settings/security` |
| Nhật ký ứng dụng `YomiHub-log.txt`, báo cáo lỗi | `yomihub/ui/app_log_screen.dart`, `services/crash_*` |
| Cập nhật ứng dụng, tự chọn đúng APK theo máy | `yomihub/update` |
| Chẩn đoán Windows: thành phần thiếu, chế độ GPU khi cửa sổ trắng | `yomihub/win` |
| Dự án GitHub đã sử dụng (Thêm › Giới thiệu) | `yomihub/about` |

## 14. YomiHub Samsung TV (Tizen, mã riêng `tizen/`, bản xem trước)
- Thanh bên: Thư viện, Thông báo, Cập nhật, Duyệt, Thêm; có Tìm kiếm toàn cục và Lịch sử xem.
- Mẫu mới/cũ, kích thước lưới, 3 chủ đề, cỡ chữ TV, bộ lọc ô chọn, giao diện đa ngôn ngữ.
- Trình phát: chất lượng, máy chủ dự phòng, phụ đề .srt/.vtt và đồng bộ phụ đề, tỉ lệ khung hình, bỏ qua intro, tự sang tập, xem tiếp.
- Dịch vụ nền `service/bridge.js` và bộ chạy tiện ích ES5 với 41 nguồn (10 nguồn 18+ ẩn mặc định). Rời trang thì huỷ yêu cầu đang chạy (0.7.5).
- Nhập thư viện từ `.backup`, sao lưu nhanh, cầu nối LAN, kiểm tra bản mới, nhật ký.
- Phim có tiếng tách riêng và HLS fMP4 phát bằng MediaSource (`tizen/js/mse.js`): BiliBili, BLVietsub, đoạn đầu của YouTube. Chỉ H.264 + AAC.
- Tập mà nguồn tiếng Việt không đưa được luồng: tự tìm đúng tập đó ở nơi khác, chỉ nhận bản tiếng Việt (tạm thời, `findSpare` trong `ext_ui.js`).
- Máy chủ im lặng 20 giây thì đổi máy chủ hoặc báo lỗi.
- Chưa có so với Android TV: WebView, `xpath`, tập chỉ có trình phát web, nguồn chỉ nhận HTTP/2, VPN. Mới thử trên một TV thật (UA55MU6500, Tizen 3.0).

## 15. Quy tắc giữ tệp này đúng
1. Thêm, đổi hoặc bỏ một tính năng thì sửa dòng tương ứng **trong cùng đợt cập nhật**, trước khi phát hành.
2. Lấy tên theo đúng chữ trong ứng dụng để tìm được bằng `tr('…')`.
3. Tính năng chỉ có một phần thì ghi rõ thiếu gì; không ghi "đã có" khi mới chỉ có liên kết hoặc mã thử nghiệm (Nyora, Houdoku, Tiyo, Akat đang ở mức đó, xem bảng tích hợp trong README).
