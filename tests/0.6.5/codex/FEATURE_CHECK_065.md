# FEATURE_CHECK_065 – @feature_auditor (Codex) – YomiHub 0.6.5

Phạm vi: chỉ đọc mã (`overlay/lib/...`), không chạy dựng/thử. Quy ước: **Có** = mã đầy đủ, đã đọc thấy; **Một phần** = có mã nhưng thiếu ý trong yêu cầu hoặc chưa có bằng chứng chạy thật; **Chưa** = không thấy mã. Công: S ≤ 0,5 ngày, M ≈ 1–2 ngày, L ≥ 3 ngày. Không có mục nào được đánh "Có" dựa trên suy đoán; mục kiểm thử thực tế (video/ảnh/máy thật) luôn tối đa "Một phần" vì tôi không có bằng chứng chạy.

## A. Kiểm đặc biệt (theo brief)

| # | Hạng mục | TT | Bằng chứng | Còn thiếu | Công |
|---|---|---|---|---|---|
| A1 | Nút **Sao Lưu** trong Thư Viện | **Chưa** | `git grep backup` trong `overlay/lib/modules/library/**` và `overlay/lib/yomihub/library/**` không thấy nút nào (chỉ có `file_scanner.dart:828,845` bỏ qua tệp backup). Sao lưu hiện chỉ vào `data_and_storage.dart:276` → `/createBackup` | Thêm IconButton/mục menu ở `library_app_bar.dart` gọi `doBackUp` (`providers/backup.dart`) với `backupFrequencyOptionsStateProvider` + thư mục `autoBackupLocation` (`auto_backup.dart:46-112`); thêm mục cài đặt "Nút Sao Lưu" trong Sao Lưu & Khôi Phục | S–M |
| A2 | Sao lưu **lịch sử trình duyệt** (có cài đặt riêng) | Một phần | Có sao lưu: `providers/backup.dart:181` (`BrowserHistory.all()`), khôi phục `restore.dart:267-270`. Nhưng đi kèm nhóm "Lịch sử" (`list.contains(4)`, `backup.dart:176-181`), **không có công tắc riêng** | Thêm tuỳ chọn riêng trong `create_backup.dart` (mẫu `:170-205`) + `data_and_storage.dart:554-566`; tách điều kiện khỏi `contains(4)` | S |
| A3 | Sao lưu **cài đặt VPN** (cài đặt riêng) | Một phần | Hộp `yomihub_vpn` luôn nằm trong `YomiBackupExtras.boxes` (`yomi_backup_extras.dart:21-24`), luôn sao lưu; khoá nhạy cảm (`warpAccount`, `proxyPassword`, `proxyUrl`, `creds`) bị loại nếu không tick (`:36,100-101`) | Công tắc riêng "VPN" trong Sao Lưu (cùng chỗ A2); `collect()` cần cờ `backupVpn` như `backupBooru` (`:89`) | S |
| A4 | Sao lưu **kho tiện ích đã cài** | Có | `yomi_backup_extras.dart:57-62` (3 loại repo), restore gộp, bỏ trùng `:121-143` | — (chưa có công tắc riêng, luôn sao lưu) | — |
| A5 | Sao lưu **tiện ích đã cài / đã ghim** | Có | Cài: `yomi_backup_extras.dart:64-72` (`isAdded`). Ghim: trường `isPinned` nằm trong `Source.toJson` (`overlay/lib/models/source.dart:27,148,186`) nên đi theo `extensions` | Không công tắc riêng; chưa có bằng chứng restore giữ ghim (không đọc `restore.dart` hết) | S (kiểm) |
| A6 | Sao lưu **tiện ích/bộ đã hợp nhất** | Một phần | Nguồn gốc chương hợp nhất: `merge/chapter_origins.dart:12` (`mergedChapterOrigins`, nằm `yomihub_prefs`), ánh xạ ID khi restore `restore.dart:478`, `yomi_backup_extras.dart:158`. Nhóm tiện ích gộp (`extension_merge_screen`): chưa thấy khoá riêng trong `boxes` list | Xác nhận lưu `mergeGroups` thuộc box nào; thêm vào `boxes` nếu ngoài `yomihub_prefs` | S |
| A7 | Sao lưu **cách hiển thị / sắp xếp từng mục Danh Mục** | **Chưa** | `Category` chỉ có `name/pos/hide/shouldUpdate` (`overlay/lib/models/category.dart:11-18,53-62`); hiển thị/sắp xếp là toàn cục trong `Settings.displayType`, `sortLibraryManga` (`settings.dart:14,42`) – theo từng danh mục thì chưa có | Thêm trường `displayType/sort` vào `Category` (Isar, cần build_runner) hoặc lưu map `categoryId→{display,sort}` trong Hive và đưa vào backup | M |
| A8 | **Hợp nhất bộ khác nguồn** tách khỏi Hợp nhất tiện ích; cài đặt trong Cài Đặt Ứng Dụng | Một phần | Màn hình có (`merge/content_merge_screen.dart:16`, route `router.dart:273`) nhưng chỉ vào từ **bên trong** màn Hợp nhất tiện ích (`merge/extension_merge_screen.dart:150`); `settings_screen.dart:189-195` còn ghi chú "now a sub-entry" | Thêm `ListTileWidget` riêng "Hợp nhất bộ truyện/phim/tiểu thuyết" trong `settings_screen.dart` → `/contentMerge`; chuyển cài đặt (`content_merge_auto_suggest`, `:35`) ra ngoài | S |
| A9 | Đăng nhập **Microsoft/OneDrive** (2 chế độ: tài khoản / Client ID) | Một phần | Chỉ `OneDriveProvider` kiểu Client ID + device code (`cloud_backup_service.dart:542-567`, field `client_id` `:555`); không có chế độ đăng nhập sẵn | Tạo `OneDriveAccountProvider` cấu hình sẵn (Azure app của YomiHub, `--dart-define` như `google_oauth_config.dart:9-12`) + giữ Client ID; thêm vào `providers` (`:1437`) | M |
| A10 | Đăng nhập **Dropbox** (2 chế độ) | Một phần | `DropboxProvider` chỉ app key + dán mã (`:610-653`) | Như A9: thêm chế độ đăng nhập sẵn (PKCE/loopback) | M |
| A11 | Đăng nhập **TeraBox** | **Chưa** | `git grep -i terabox` chỉ trả `cloud_backup_screen.dart:257` (mô tả chia sẻ) | Provider mới theo tài liệu TeraBox Open Platform (OAuth + upload phân mảnh) | L |
| A12 | Đăng nhập **Google** (2 chế độ) | Có | `GoogleDriveProvider` (`:202-246`) và `GoogleDriveClientIdProvider` (`:510`) tách riêng; Windows loopback PKCE `:229-238`. Phụ thuộc khoá build `YH_GOOGLE_*` (`google_oauth_config.dart:9-12`) – thiếu khoá thì không đăng nhập được | Xác minh khoá tiêm lúc dựng; chưa gộp 2 lựa chọn dưới 1 mục "Google Drive" (hiện là 2 provider cùng cấp) | S |
| A13 | Icon **MediaFire / Telegram** (và OneDrive/Dropbox/TeraBox) | **Chưa** | Chỉ Google có logo (`cloud_backup_screen.dart:282-289`, `cloud/google_logo.dart`); còn lại icon chung `cloud_done/cloud_off` (`:291`). `overlay/assets` không có tệp logo dịch vụ (chỉ `app_icons/`, `trackers_icons/`) | Thêm PNG/vector vào `overlay/assets/cloud_icons/` + khai báo `pubspec.yaml`, `Image.asset` theo `provider.id` (không tải URL ngoài lúc chạy) | S |
| A14 | Thư mục mây tên **YomiHub**; số bản sao lưu mây = số bản trong cài đặt Sao Lưu & Đồng Bộ | Một phần | Tên: `_folderName='YomiHub'` (`cloud_backup_service.dart:90`), dùng ở Google/MediaFire/WebDAV/Rclone (`:351,723,833,957`); OneDrive/Dropbox dùng App Folder (`:558`). Số bản: chỉ Google có `keep` (mặc định 10, `:220,455-461`), **không nối** với cài đặt bản sao lưu trong app | Thêm cài đặt chung "Số bản sao lưu giữ lại" và áp cho mọi provider | M |
| A15 | Dấu **"đã thêm vào Danh Mục"** bị mất | Một phần | Chỉ khớp theo **tên** trong `_libraryIndex[m.name]` giới hạn `sourceId`/lang (`modules/manga/home/manga_home_screen.dart:170-185`, dùng `:938,969`); dấu vẽ ở `overlay/lib/modules/widgets/manga_image_card_widget.dart:75-98` (icon ở 93) (chỉ khi `favorite==true`) | Khớp theo `link`+`source` trước, tên chuẩn hoá sau; xử lý bộ đã hợp nhất; theo dõi stream không lọc `lang`; kiểm khi đổi tên/URL | M |
| A16 | **Đề Xuất** | Một phần | Có engine + view (`yomihub/browse/yomi_suggestions.dart:50,286`), gọi từ `modules/browse/browse_screen.dart:293`, giới hạn đồng thời `_SuggestGate` (`:612`) | Chưa có bằng chứng chạy sau sửa; kiểm lỗi cũ trong log 0.6.4 (tag lọc `_applyTag :116`) | S (kiểm) |
| A17 | **Bộ lọc mới** (sheet New Filter) | Một phần | 4 nút "Đặt Lại/Nạp Bộ Lọc/Đánh Dấu/Bộ Lọc" (`filters/filter_v2_sheet.dart:380-404`); 9 nhóm (`filter_v2_classifier.dart:5-43`); công tắc cũ/mới (`ui/ui_style.dart:137-168`, `YomiPrefs.useNewFilter` `prefs/yomi_prefs.dart:83-87`) | Sheet có **10** ô, thiếu **"Quốc Gia Phát Hành"**: `'country'` bị gộp vào Danh Mục (`filter_v2_classifier.dart:66`), enum không có mục riêng | S |
| A18 | **Logo mới** (YomiHub.png) | **Chưa** (chưa thấy) | `overlay/assets/app_icons/icon.png` chỉ có commit duy nhất `43461ac` (0.4.4, 29/10) → chưa đổi logo từ đó | Tải `Yomi-Logo/YomiHub.png`, sinh lại icon Android/Windows/splash (`yomihub_splash.png`) | S–M |

## B. Sheet Feature Check (43 mục)

| # | Yêu cầu (tóm tắt) | TT | Bằng chứng | Còn thiếu | Công |
|---|---|---|---|---|---|
| 1 | Cập nhật/tính năng mới theo Project GitHub | Một phần | Danh sách dự án: `yomihub/about/github_projects.dart`; tích hợp: `yomihub/integrations/*` | Houdoku/Tiyo/Akat, SauceNAO, Widget Project không có trong `overlay/lib` (xem C7, C9, C11) | L |
| 2 | Toàn bộ sheet YomiHub Update bắt buộc | Một phần | Xem mục C (28) | Xem C | L |
| 3 | Đọc nhật ký, sửa lỗi | Một phần | Việc của @log_analyst | Xem `LOG_COVERAGE_065.md` | M |
| 4 | Đồng nhất UI Android/Windows | Một phần | `ui/ui_style.dart:23-117`, `ui/mangayomi_v2/mv2_adaptive.dart` | Không có bằng chứng chạy trên 2 nền tảng | M |
| 5 | Đồng bộ repo Aniyomi/Nekoyomi/Kotatsu/IReader/Aidoku/LNReader | Một phần | `repos/repo_importer.dart`, `ireader/ireader_bridge.dart`, `kotatsu/kotatsu_bridge.dart`, `eval/aidoku/*`, `backup/lnreader_backup.dart` | Lỗi thêm kho `anime.json` (log) chưa kiểm | M |
| 6 | Tương thích repo trong sheet Extension Repo | Một phần | `repos/extensions_repo_screen.dart` | Chưa có bảng kết quả từng repo (14 URL) | M |
| 7 | Tải extension ổn định; bộ lọc tương thích | Một phần | `filters/filter_loader.dart`, `filter_checkbox.dart:1-40` | Chưa xác minh chạy | M |
| 8 | Liquid Glass | Một phần | `ui/liquid_glass.dart` | Không có kiểm thử | S |
| 9 | Tương thích extension | Một phần | — | Cần chạy thử | M |
| 10 | M-Extension-Server/ApkBridge/MiHon | Một phần | `win/jvm_bridge.dart`, `overlay/packages/m_extension_server`, `apk/*` | Lỗi CBHentai putfield (log) | M |
| 11 | Trình duyệt Chromium/Firefox | Một phần | `browser/browser_screen.dart`, `browser/gecko_view.dart`, `browser/webview_safe.dart` | Lỗi "Cannot create InAppWebView" (Windows) | M |
| 12 | VPN, DNS, AdBlock | Một phần | `vpn/*`, `browser/adblock.dart` | Tor fallback Android 16 (log) | M |
| 13 | Lỗi tải chương/ảnh; cuộn vô hạn | Một phần | `filters/latest_emulation.dart`; reader gốc | Chưa kiểm cuộn vô hạn | M |
| 14 | Ebook & PDF | Một phần | `reader/ebook_reader_screen.dart`, `pdf_reader_screen.dart`, `ebook/mobi_to_epub.dart` | Chưa kiểm | S |
| 15 | PiP | Một phần | `player/yomi_pip.dart` | Chưa kiểm cho sheet Website Extension | S |
| 16 | Web Scanner | Một phần | `scanner/web_scanner.dart` | Chưa kiểm | S |
| 17 | Đổi/cưỡng chế URL, tên miền | Có (mã) | `extensions/url_override.dart:29-68` (map `{from,to,force}`) | Chưa kiểm sau khi đổi | S |
| 18 | Thống nhất ngôn ngữ/bố cục Windows–Android | Một phần | `ui/system_insets.dart`, `ui_style.dart` | Chưa kiểm | M |
| 19 | Cloudflare/Bypass | Một phần | `cloudflare/*`, `cloudscraper/*` | Danbooru giải xong vẫn chặn (log) | M |
| 20 | Check For Update theo link Drive/MediaFire/GitHub | Có (mã) | `update/drive_update.dart`, `update/multi_source_update.dart` | Chưa kiểm 8 URL phụ | S |
| 21 | Quét repo từ web khi mở app, gợi ý, bỏ trùng | Có (mã) | `main.dart:329` (`dailyScan` sau 20 s), `repos/repo_discovery.dart:62-76` (đã gồm `mikkiio.github.io/repos` :64 và `kotatsu-multi-parsers` :70), `extensions_repo_screen.dart:180-190,428` | Đối chiếu đủ 14 URL sheet Extension Repo với `sites` (đã bỏ nhận định "thiếu mikkiio/kotatsu") | S |
| 22 | Thư mục cục bộ nhiều thư mục | Có (mã) | `library/local_folders.dart:18-33` | Chưa kiểm | S |
| 23 | Splash 5 s, logo bo tròn, vuông→tròn | Có (mã) | `splash/yomi_splash.dart:30` (5000 ms), `:38-40,248-266` (morph) | Chưa có video; logo gốc chưa đổi (A18) | S |
| 24 | AirDrop/Quick Share | Một phần | `share/lan_share.dart`, `share/bluetooth_share.dart`, `share/share_screen.dart` | Chưa kiểm 3 chiều | M |
| 25 | Tracker | Một phần | `trackers/*` | Chưa kiểm | S |
| 26 | Short Video/Scroll | Một phần | `player/yomi_shorts.dart`, `shorts_detect.dart:87-143`, công tắc `features/feature_toggle_screen.dart:157` | Chưa kiểm | S |
| 27 | Dịch văn bản UI mọi ngôn ngữ | Một phần | `overlay/assets/yomihub_i18n/*.json`, `i18n/yomi_tr.dart` | Cần so khoá thiếu từng ngôn ngữ | M |
| 28 | Tối ưu mã/dung lượng/mượt | Một phần | `perf/perf_watchdog.dart`, `perf/updates_preload.dart`; sao lưu theo lô `backup.dart:~140` | Khung hình chậm `/backupSync` 2,4 s, `/MangaLibrary` 1,7 s (log) | L |
| 29 | Image Translation | Một phần | `reader/image_translate.dart`, `reader/frank_yomik.dart` | Chưa kiểm | S |
| 30 | Chuỗi chưa dịch | Một phần | Như 27 | — | M |
| 31 | Đối chiếu Project GitHub | Một phần | `about/github_projects.dart` | Houdoku/Tiyo/Akat/SauceNAO/Widget… chưa có; so sánh đầy đủ cần quét 24 nhóm trong `Project_GitHub.txt` | M |
| 32 | Ghi lỗi vào Nhật Ký ứng dụng | Một phần | `utils/log/logger.dart` (ghi mọi ERROR/WARN `:~130`), `yomihub/ui/app_log_screen.dart`, `extensions/ext_errors.dart:10-43` | Chưa kiểm từng kịch bản (CF thành công vẫn lỗi; video không thoát; Wi‑Fi settings) | M |
| 33 | Hợp nhất tiện ích | Có (mã) | `extensions/merge_screen.dart`, `merge/extension_merge_screen.dart` | Chưa kiểm | S |
| 34 | Ngôn ngữ/NSFW extension trong Website Extension | Một phần | `extensions/builtin_extensions.dart` | Chưa có sheet "Website Extension" trong input | M |
| 35 | Health Connect | Có (mã) | `health/health_connect_service.dart`, `health_connect_screen.dart` | Chưa kiểm | S |
| 36 | Google Play Books | Một phần | `playbooks/play_books_screen.dart`, `playbooks_settings_screen.dart` | Sheet ảnh chuẩn không có trong input | M |
| 37 | Kiểm giao diện hợp nhất; ký hiệu bộ đã hợp nhất | Một phần | Biểu tượng `Icons.call_merge_rounded` ở `manga_detail_view.dart:167,199`, `manga_info_header.dart:75`, `library_entry_utils.dart:237` | Chưa thấy ký hiệu trên lưới Browse/Thư viện | S |
| 38 | Cài đặt Hợp nhất tiện ích tự chọn | Có (mã) | `source_management_tiles.dart:93-110`, `settings_screen.dart:190-195` | Xem A8 | S |
| 39 | Lưu vị trí video | Có (mã) | `player/resume_store.dart`, `resume_policy.dart:28-46`, `anime_player_view.dart:1288,1450,1583` | Chưa kiểm thực tế | S |
| 40 | Booru App | Có (mã) | `booru/*` (api, store, viewer, settings) | Danbooru bị chặn (log) | M |
| 41 | Bật/tắt Truyện–Phim–Tiểu thuyết + repo | Có (mã) | `features/feature_toggle_screen.dart:70-173` | — | S |
| 42 | Telegram backup | Có (mã) | `cloud_backup_service.dart:1034-1265` (getMe, tự lấy chat id, webhook, giới hạn) | Chưa dùng đầy đủ "Telegram Bot Project"; chưa kiểm | M |
| 43 | Kiểm tổng thể + quay video/ảnh | **Chưa** | Không có thư mục bằng chứng thật cho từng tính năng | Cần chạy máy thật | L |

## C. Sheet YomiHub Update (28 mục, theo thứ tự trong sheet)

| # | Yêu cầu (tóm tắt) | TT | Bằng chứng | Còn thiếu | Công |
|---|---|---|---|---|---|
| 1 | Đọc nhật ký, sửa lỗi/cảnh báo, tối ưu | Một phần | Xem LOG_COVERAGE | Xem LOG_COVERAGE | M |
| 2 | Bổ sung dự án GitHub còn thiếu | Một phần | `about/github_projects.dart` | Houdoku/Tiyo/Akat/SauceNAO… | S |
| 3 | Mọi mục bộ lọc là ô chọn; Thể Loại DamCoNuong; dấu Danh Mục; Đề Xuất | Một phần | `filters/filter_checkbox.dart:1-40` (Select/Sort/TriState→checkbox), `genre_filter.dart`, `filter_sheet.dart:533`; dấu A15; Đề Xuất A16 | Dấu Danh Mục chưa chắc (A15) | M |
| 4 | Bộ lọc mới tương thích mọi nguồn, chọn cũ/mới | Một phần | Xem A17 | Thiếu ô Quốc Gia | S |
| 5 | Yomikiru, Yomihon, Zenshin, Nyora, Nuvio, Mangayomi, Kotatsu, Tampermonkey, GIF Viewer | Có (mã, chưa kiểm) | `integrations/yomikiru_reader_enhancer.dart`, `yomihon_novel_enhancer.dart`, `zenshin_anime_tracker.dart`, `nyora_data_bridge.dart`, `nuvio_media_hub.dart`, `gif/gif_viewer_screen.dart`, `browser/userscripts_screen.dart` | Chưa kiểm hiệu quả | M |
| 6 | Booru Project | Có (mã) | `booru/booru_api.dart`, `booru_screen.dart`, `booru_viewer.dart` | — | S |
| 7 | Frank Yomik, Browser Fingerprint, Anti-bot, Houdoku, Tiyo, Akat | Một phần | Có: `reader/frank_yomik.dart`, `browser/anti_fingerprint.dart`, `cloudflare/cf_identity.dart`. **Không có** Houdoku/Tiyo/Akat (`git grep -i houdoku|tiyo|akat -- overlay/lib` rỗng) | Tích hợp (hoặc ghi lý do bỏ) Houdoku/Tiyo/Akat | L |
| 8 | Video Short Scroll, mở Short cho mọi extension | Có (mã) | `player/yomi_shorts.dart`, `features/feature_toggle_screen.dart:157-158` ("mọi tiện ích video") | Chưa kiểm | S |
| 9 | DevTools Project + Widget Project | Một phần | DevTools: chỉ chống phát hiện DevTools (`player/web_player.dart:617-629`); **không có** DevTools tích hợp, **không có** widget (`git grep -i HomeWidget|AppWidget` rỗng) | Công cụ DevTools (console/network) trong trình duyệt; widget màn hình chính Android | L |
| 10 | Hiệu ứng lật trang trong trình đọc | **Chưa** | Không thấy `pageCurl/pageFlip` trong `modules/manga/reader` hay `novel` (khớp chỉ ở tệp proto sinh sẵn) | Thêm hiệu ứng lật (react-pageflip/pagecurl) vào cài đặt đọc truyện + tiểu thuyết | L |
| 11 | Google Lens + SauceNAO (tìm bằng hình) | **Chưa** | `git grep -i saucenao` rỗng; "Lens" chỉ trong `github_projects.dart` | Tìm ảnh ngược (Google Lens URL, SauceNAO API) trong màn Image Translation/Booru | M |
| 12 | QR & Barcode | Có (mã) | `qr/qr_screen.dart`, router, dùng ở `share_screen.dart`, `bookshelf_scan_screen.dart` | Chưa kiểm | S |
| 13 | Isar/libmdbx + Android 6.0 | Một phần | Bản chính `minSdk=24` (`overlay/android/app/build.gradle:31`); bản thử API 23 riêng `build.gradle.android6-attempt:31`; `a6/a6_native.dart`, `a6/a6_notice.dart:14-35` (APK A6 riêng) | Bản Android 6 chưa ổn/ chưa phát hành chung; libmdbx chỉ nhắc trong `providers/storage_provider.dart` | L |
| 14 | Giao diện Mangayomi mới, chuyển cũ/mới, không bị che | Một phần | `ui/mangayomi_v2/*`, `ui/ui_style.dart:23-117` (YomiUiStyle) | Không có bằng chứng ảnh "Error Display" đã hết lỗi | M |
| 15 | Sao lưu/khôi phục: sửa lỗi, Booru, các cài đặt liệt kê, nút trong Thư Viện | Một phần | Booru+Tủ Sách có công tắc (`create_backup.dart:170-205`); repo/tiện ích/hộp YomiHub có; A1–A7 | Thiếu: nút Thư Viện (A1), công tắc VPN/lịch sử trình duyệt (A2,A3), hiển thị/sắp xếp Danh Mục (A7) | M |
| 16 | Nhật ký: ghi phiên bản app, thiết bị, HĐH | Có | `utils/log/logger.dart:29-45` (`[YH 0.5.9 (2052) • Xiaomi…, Android 16 (SDK 36)]`), tag gắn khi init `:98-103` | — | — |
| 17 | Hợp nhất bộ khác nguồn riêng | Một phần | Xem A8 | Xem A8 | S |
| 18 | Đăng nhập Google → Drive (2 lựa chọn, icon Google) | Có (mã) | A12; `cloud/google_logo.dart`, `cloud_backup_screen.dart:282-289` | Gộp dưới 1 mục; xác minh khoá dựng | S |
| 19 | Microsoft → OneDrive (2 lựa chọn, icon) | Một phần | A9, A13 | Xem A9, A13 | M |
| 20 | Dropbox (2 lựa chọn, icon) | Một phần | A10, A13 | Xem A10, A13 | M |
| 21 | TeraBox (đăng nhập, icon) | **Chưa** | A11 | Xem A11 | L |
| 22 | Icon MediaFire | **Chưa** | A13 | — | S |
| 23 | Icon Telegram Bot | **Chưa** | A13 | — | S |
| 24 | Số bản mây = cài đặt; thư mục YomiHub | Một phần | A14 | Xem A14 | M |
| 25 | Tủ Sách Cá Nhân (cạnh Booru, bật/tắt, theo Excel) | Có (mã) | Nút cạnh Booru `modules/main_view/main_screen.dart:781-789,966-970,1359,1467`; route `router.dart:207`; công tắc `features/feature_toggle_screen.dart:15` (`bookshelf_setting_tile.dart`); sao lưu `yomi_backup_extras.dart:33,91`; màn `bookshelf/ui/*` | File Excel "Kế Hoạch App Quản Lý Tủ Sách Cá Nhân" không có trong input → không đối chiếu được | S (đối chiếu) |
| 26 | Logo mới | **Chưa** | A18 | — | S–M |
| 27 | README GitHub theo mẫu, trang chủ/chính sách đồng nhất | Chưa kiểm | Ngoài phạm vi `overlay/lib`; theo quy tắc không đọc README/docs | Cần @reviewer/Claude kiểm | M |
| 28 | Treo, lag, văng | Một phần | `perf/perf_watchdog.dart` (khởi tạo `main.dart:2`), `Isolate.run` khi sao lưu (`backup.dart:~250`) | Stack Overflow Windows 23/11 và Tor Android 16 (xem LOG_COVERAGE) | L |

## D. Tổng hợp

- Khoảng trống lớn nhất (**Chưa**): nút Sao Lưu Thư Viện (A1), TeraBox (A11), icon dịch vụ (A13), logo mới (A18), lật trang (C10), SauceNAO/Google Lens (C11), Houdoku/Tiyo/Akat, Widget/DevTools thật (C7, C9), sắp xếp/hiển thị theo từng Danh Mục (A7).
- Sửa nhanh (S): A1/A2/A3 (công tắc + nút), A8 (mục cài đặt Hợp nhất nội dung), A13, ô "Quốc Gia" (A17).
- Giới hạn: không chạy ứng dụng nên không có mục "Có" nào đồng nghĩa "đã hoạt động"; "Có (mã)" nghĩa là mã đầy đủ tại dòng nêu.


## Đính chính 0.6.5 r3 (Copilot r4, 25/11/2026 — theo REVIEW_065.md R2, R5, R6)
- **R2** Nhận định `web_player.dart` là nơi "duy nhất" thiếu `webViewEnvironment` là sai: còn `yomihub/browser/browser_screen.dart:492`; overlay đã sửa cả hai (`web_player.dart:433`, `browser_screen.dart:496`).
- **R5** A15: đường dẫn đầy đủ `overlay/lib/modules/widgets/manga_image_card_widget.dart:75-98` (`libraryManga!.favorite!` ở 75 và 79; icon `collections_bookmark_outlined` ở 93); cơ chế "mất dấu" vẫn đúng (`manga_home_screen.dart:168-185`).
- **R6** B#21: `repo_discovery.dart:64` (mikkiio) và `:70` (Kotatsu multi-parsers) ĐÃ có; `sites` bắt đầu dòng 62. Đã xoá "Còn thiếu".
- **R3/R4** xem phần Đính chính trong `LOG_COVERAGE_065.md`.
- Dòng nhỏ: A14 thư mục `YomiHub` ở `cloud_backup_service.dart:353`; OneDrive/Dropbox App Folder bằng chứng `:551`; A4 `yomi_backup_extras.dart:59-63`, A5 `:65-72`; C25 `feature_toggle_screen.dart:15` chỉ là `import`. "Có" = mã tồn tại, **không** = đã chạy thử.
- Update 27 (README): `README_065_draft.md` nay đủ Giới thiệu, Tính năng, Tải về, Yêu cầu hệ thống, Sử dụng, Lộ trình, Đóng góp, Giấy phép, Liên hệ, Lời cảm ơn, Liên kết ⇒ **Có (bản nháp, chờ phát hành)**; docs_065 xem `DOCS_065_CHANGES.md`.
