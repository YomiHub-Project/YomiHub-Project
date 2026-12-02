## 20/11/2026 — YomiHub 0.6.3

Bản nháp cho 0.6.3+56. Xiaomi 15T đã thử APK 10:58. Ở lần dựng thứ năm, bước test kết thúc lúc 12:42 và nhật ký chuyển sang bước APK. Hai bản này có phạm vi kiểm thử khác nhau. `overlay/pubspec.yaml:5` · `audit/audit-0.6.3/notes/PROGRESS_063.md:68` · `audit/audit-0.6.3/release/main_build_status_063.txt:33` · `audit/audit-0.6.3/release/main_build_status_063.txt:34`

### 1. Feature Check

Trạng thái mô tả mức triển khai theo bảng kiểm. “Đã làm” ghi nhận chức năng trong mã, còn bằng chứng chạy trên thiết bị được ghi riêng ở mục 4. Mỗi hàng dẫn đến yêu cầu gốc và một vị trí đã đối chiếu trong mã hoặc tài liệu. `audit/audit-0.6.3/antigravity/FEATURE_CHECK_063.md:9`

| STT | Yêu cầu | Trạng thái | Bằng chứng |
|---:|---|---|---|
| 1 | Kiểm tra cập nhật, tính năng mới, tối ưu mã và tích hợp các hạng mục/dự án trong sheet `Project GitHub`. | Một phần | `overlay/lib/yomihub/integrations/yomi_integrations.dart:12` · `overlay/lib/yomihub/about/github_projects.dart:21` · `audit/audit-0.6.3/antigravity/FEATURE_CHECK_063.md:30` |
| 2 | Nâng cấp ứng dụng, tối ưu toàn bộ mã với cập nhật mới và thực hiện toàn bộ yêu cầu bắt buộc trong sheet `YomiHub Update`. | Một phần | `overlay/pubspec.yaml:5` · `overlay/lib/yomihub/bookshelf/ui/bookshelf_home_screen.dart:25` · `audit/audit-0.6.3/antigravity/FEATURE_CHECK_063.md:31` |
| 3 | Đọc file nhật ký hoạt động của ứng dụng (`logs.txt`) và khắc phục các lỗi ghi trong đó. | Một phần | `overlay/lib/yomihub/vpn/auto_tor.dart:14` · `overlay/lib/services/http/m_client.dart:1202` · `audit/audit-0.6.3/antigravity/FEATURE_CHECK_063.md:32` |
| 4 | Kiểm tra tính tương thích, độ đồng nhất và ngôn ngữ thiết kế giao diện giữa bản Android và Windows. | Đã làm | `overlay/lib/yomihub/ui/ui_style.dart:21` · `overlay/lib/yomihub/ui/mangayomi_v2/mv2_adaptive.dart:16` · `audit/audit-0.6.3/antigravity/FEATURE_CHECK_063.md:33` |
| 5 | Khả năng đồng bộ thư viện và kho tiện ích với Aniyomi, Nekoyomi, Kotatsu, IReader, Aidoku và LNReader. | Đã làm | `overlay/lib/yomihub/kotatsu/kotatsu_bridge.dart:42` · `overlay/lib/yomihub/ireader/ireader_bridge.dart:22` · `audit/audit-0.6.3/antigravity/FEATURE_CHECK_063.md:34` |
| 6 | Khả năng tương thích của các Extension Repo có sẵn theo danh sách trong sheet `Extension Repo`. | Đã làm | `overlay/lib/yomihub/repos/repo_importer.dart:26` · `overlay/lib/yomihub/repos/extensions_repo_screen.dart:33` · `audit/audit-0.6.3/antigravity/FEATURE_CHECK_063.md:35` |
| 7 | Tải xuống tiện ích ổn định, đầy đủ; bộ lọc tương thích và hoạt động ổn định với mọi tiện ích. | Một phần | `overlay/lib/yomihub/filters/filter_checkbox.dart:66` · `overlay/lib/yomihub/filters/filter_v2_classifier.dart:502` · `audit/audit-0.6.3/antigravity/FEATURE_CHECK_063.md:36` |
| 8 | Kiểm tra tương thích, lỗi kỹ thuật giao diện và độ ổn định của bộ hiệu ứng Liquid Glass. | Đã làm | `overlay/lib/yomihub/ui/liquid_glass.dart:26` · `overlay/lib/yomihub/perf/perf_watchdog.dart:32` · `audit/audit-0.6.3/antigravity/FEATURE_CHECK_063.md:37` |
| 9 | Khả năng tương thích của các tiện ích (extensions) với ứng dụng. | Một phần | `overlay/android/app/src/main/kotlin/com/kodjodevf/mangayomi/YomiKotatsu.kt:69` · `overlay/android/app/src/main/kotlin/com/kodjodevf/mangayomi/YomiIReader.kt:58` · `audit/audit-0.6.3/antigravity/FEATURE_CHECK_063.md:38` |
| 10 | Độ ổn định của Mangayomi Extension Server, Mangayomi ApkBridge và Mihon Extension Server. | Một phần | `overlay/lib/yomihub/mes/yomi_mes.dart:27` · `overlay/lib/yomihub/win/jvm_bridge.dart:26` · `audit/audit-0.6.3/antigravity/FEATURE_CHECK_063.md:39` |
| 11 | Mức độ ổn định của trình duyệt trong ứng dụng, cập nhật dựa trên nhân Chromium và Firefox (GeckoView). | Đã làm | `overlay/lib/yomihub/browser/browser_screen.dart:116` · `overlay/lib/yomihub/browser/gecko_view.dart:38` · `audit/audit-0.6.3/antigravity/FEATURE_CHECK_063.md:40` |
| 12 | Khả năng hoạt động, tính ổn định và cập nhật các tính năng VPN, DNS và AdBlock. | Đã làm | `overlay/lib/yomihub/vpn/vpn_service.dart:59` · `overlay/lib/yomihub/vpn/vpn_screen.dart:25` · `audit/audit-0.6.3/antigravity/FEATURE_CHECK_063.md:41` |
| 13 | Kiểm tra lỗi không tải được chương/hình của tiện ích Novel và Comic; kiểm tra cuộn vô hạn (infinite scrolling). | Một phần | `overlay/lib/modules/manga/reader/reader_view.dart:58` · `overlay/lib/modules/novel/novel_reader_view.dart:54` · `audit/audit-0.6.3/antigravity/FEATURE_CHECK_063.md:42` |
| 14 | Độ ổn định và kiểm tra lỗi tính năng đọc tệp ebook (EPUB/MOBI) và PDF. | Đã làm | `overlay/lib/yomihub/reader/ebook_reader_screen.dart:17` · `overlay/lib/yomihub/reader/pdf_reader_screen.dart:20` · `audit/audit-0.6.3/antigravity/FEATURE_CHECK_063.md:43` |
| 15 | Độ ổn định và kiểm tra lỗi tính năng Picture-in-Picture (PiP) đối với các tiện ích sheet `Website Extension`. | Đã làm | `overlay/lib/yomihub/player/yomi_pip.dart:14` · `overlay/lib/yomihub/integrations/nuvio_media_hub.dart:41` · `audit/audit-0.6.3/antigravity/FEATURE_CHECK_063.md:44` |
| 16 | Độ ổn định và cập nhật bộ tính năng Web Scanner. | Đã làm | `overlay/lib/yomihub/scanner/web_scanner.dart:30` · `audit/audit-0.6.3/antigravity/FEATURE_CHECK_063.md:45` |
| 17 | Kiểm tra lỗi tính năng đổi URL/tên miền và cưỡng chế đổi URL/tên miền của ứng dụng đối với tiện ích. | Đã làm | `overlay/lib/yomihub/extensions/url_override.dart:29` · `audit/audit-0.6.3/antigravity/FEATURE_CHECK_063.md:46` |
| 18 | Đối chiếu và thống nhất ngôn ngữ, cách bố trí của bộ giao diện bản Windows và Android. | Một phần | `overlay/lib/yomihub/i18n/yomi_tr.dart:12` · `overlay/lib/yomihub/ui/ui_style.dart:71` · `audit/audit-0.6.3/antigravity/FEATURE_CHECK_063.md:47` |
| 19 | Kiểm tra độ ổn định và lỗi của tính năng Cloudflare và Cloudflare Bypass. | Đã làm | `overlay/lib/yomihub/cloudflare/cf_challenge.dart:31` · `overlay/lib/yomihub/cloudflare/cf_webfetch.dart:28` · `audit/audit-0.6.3/antigravity/FEATURE_CHECK_063.md:48` |
| 20 | Kiểm tra tính năng Check For Update đối với các đường dẫn trong sheet `Website Update Apps`. | Đã làm | `overlay/lib/yomihub/update/multi_source_update.dart:18` · `overlay/lib/yomihub/update/drive_update.dart:21` · `audit/audit-0.6.3/antigravity/FEATURE_CHECK_063.md:49` |
| 21 | Quét thông tin Extension Repo từ các website trong sheet `Website Scan - Extension Repo` và tự gợi ý kho chưa có sẵn. | Đã làm | `overlay/lib/yomihub/repos/repo_discovery.dart:22` · `overlay/lib/yomihub/repos/extensions_repo_screen.dart:186` · `audit/audit-0.6.3/antigravity/FEATURE_CHECK_063.md:50` |
| 22 | Kiểm tra độ ổn định và sửa đổi tính năng Thư mục cục bộ trong mục Tải Xuống, cho phép thêm nhiều thư mục cục bộ. | Đã làm | `overlay/lib/yomihub/library/local_folders.dart:24` · `audit/audit-0.6.3/antigravity/FEATURE_CHECK_063.md:51` |
| 23 | Tối ưu giao diện loading khi mở app: logo bo tròn, hiệu ứng morph từ vuông sang tròn, giữ thời lượng 5 giây. | Đã làm | `overlay/lib/yomihub/splash/yomi_splash.dart:25` · `audit/audit-0.6.3/antigravity/FEATURE_CHECK_063.md:52` |
| 24 | Kiểm tra khả năng hoạt động và độ ổn định của AirDrop & Quick Share (điện thoại ↔ điện thoại, điện thoại ↔ PC, PC ↔ PC). | Đã làm | `overlay/lib/yomihub/share/share_screen.dart:17` · `overlay/lib/yomihub/share/lan_share.dart:32` · `audit/audit-0.6.3/antigravity/FEATURE_CHECK_063.md:53` |
| 25 | Kiểm tra khả năng hoạt động và độ ổn định của trình theo dõi (tracker). | Đã làm | `overlay/lib/yomihub/trackers/yomi_trackers.dart:19` · `overlay/lib/yomihub/trackers/mal_export.dart:18` · `audit/audit-0.6.3/antigravity/FEATURE_CHECK_063.md:54` |
| 26 | Kiểm tra tính năng Short Video & Video Short Scroll. | Đã làm | `overlay/lib/yomihub/player/yomi_shorts.dart:39` · `overlay/lib/yomihub/player/shorts_detect.dart:21` · `audit/audit-0.6.3/antigravity/FEATURE_CHECK_063.md:55` |
| 27 | Kiểm tra và biên dịch các văn bản trong ứng dụng sang mọi ngôn ngữ mà ứng dụng hỗ trợ. | Một phần | `overlay/lib/yomihub/i18n/yomi_tr.dart:20` · `overlay/lib/providers/l10n_providers.dart:13` · `audit/audit-0.6.3/antigravity/FEATURE_CHECK_063.md:56` |
| 28 | Kiểm tra, viết lại, tối ưu hóa mã, dung lượng, tốc độ xử lý và độ mượt của ứng dụng. | Đã làm | `overlay/lib/repositories/db_write_queue.dart:60` · `overlay/lib/yomihub/library/library_chapter_stats.dart:12` · `audit/audit-0.6.3/antigravity/FEATURE_CHECK_063.md:57` |
| 29 | Kiểm tra bộ tính năng Image Translation (dịch chữ trên ảnh) của ứng dụng. | Đã làm | `overlay/lib/yomihub/reader/image_translate.dart:39` · `overlay/android/app/src/main/kotlin/com/kodjodevf/mangayomi/YomiOcr.kt:29` · `audit/audit-0.6.3/antigravity/FEATURE_CHECK_063.md:58` |
| 30 | Kiểm tra các đoạn văn bản trong ứng dụng chưa được phiên dịch ra các ngôn ngữ khác và tiến hành phiên dịch. | Một phần | `overlay/lib/yomihub/i18n/yomi_tr.dart:60` · `audit/audit-0.6.3/antigravity/FEATURE_CHECK_063.md:59` |
| 31 | Đối chiếu sheet `Project GitHub` với mục Dự Án GitHub đã sử dụng và bổ sung dự án còn thiếu. | Đã làm | `overlay/lib/yomihub/about/github_projects.dart:9` · `audit/audit-0.6.3/antigravity/FEATURE_CHECK_063.md:60` |
| 32 | Kiểm tra bộ tính năng ghi lỗi vào Nhật Ký Ứng Dụng (extension lỗi, Cloudflare, tải xuống, video không tải/không thoát/không lưu vị trí, quét bộ lọc, Wi-Fi…). | Đã làm | `overlay/lib/utils/log/logger.dart:12` · `overlay/lib/yomihub/extensions/ext_errors.dart:89` · `audit/audit-0.6.3/antigravity/FEATURE_CHECK_063.md:61` |
| 33 | Kiểm tra bộ tính năng hợp nhất tiện ích (Extension Merging). | Đã làm | `overlay/lib/yomihub/extensions/builtin_extensions.dart:455` · `overlay/lib/yomihub/merge/extension_merge_screen.dart:13` · `audit/audit-0.6.3/antigravity/FEATURE_CHECK_063.md:62` |
| 34 | Kiểm tra và cập nhật lại cài đặt ngôn ngữ và NSFW của các tiện ích trong sheet `Website Extension`. | Đã làm | `overlay/lib/yomihub/extensions/builtin_extensions.dart:11` · `overlay/lib/models/settings.dart:407` · `audit/audit-0.6.3/antigravity/FEATURE_CHECK_063.md:63` |
| 35 | Kiểm tra hoạt động ổn định của bộ tính năng Health Connect tích hợp trong ứng dụng. | Đã làm | `overlay/lib/yomihub/health/health_connect_service.dart:19` · `overlay/lib/yomihub/health/health_connect_screen.dart:8` · `audit/audit-0.6.3/antigravity/FEATURE_CHECK_063.md:64` |
| 36 | Kiểm tra hoạt động ổn định và đối chiếu giao diện Google Play Books theo sheet `Google Play Books Screenshot`. | Đã làm | `overlay/lib/yomihub/playbooks/play_books_screen.dart:24` · `overlay/lib/yomihub/playbooks/playbooks_settings_screen.dart:9` · `audit/audit-0.6.3/antigravity/FEATURE_CHECK_063.md:65` |
| 37 | Kiểm tra giao diện sau khi hợp nhất bộ theo sheet `Merge`, thử nghiệm tiện ích trong `Extension Repo` và thêm ký hiệu đánh dấu bộ đã hợp nhất. | Đã làm | `overlay/lib/yomihub/merge/chapter_origins.dart:11` · `overlay/lib/yomihub/merge/content_merge_screen.dart:16` · `audit/audit-0.6.3/antigravity/FEATURE_CHECK_063.md:66` |
| 38 | Kiểm tra Hợp nhất tiện ích, cho phép tự chọn tiện ích hợp nhất và gom toàn bộ vào cài đặt Hợp Nhất Tiện Ích. | Đã làm | `overlay/lib/yomihub/merge/extension_merge_screen.dart:13` · `audit/audit-0.6.3/antigravity/FEATURE_CHECK_063.md:67` |
| 39 | Kiểm tra lỗi không lưu lại vị trí video đã xem (Resume A Video). | Đã làm | `overlay/lib/yomihub/player/resume_store.dart:17` · `overlay/lib/yomihub/player/resume_policy.dart:46` · `audit/audit-0.6.3/antigravity/FEATURE_CHECK_063.md:68` |
| 40 | Kiểm tra khả năng hoạt động đầy đủ của Booru App và tối ưu mã vá lỗi. | Đã làm | `overlay/lib/yomihub/booru/booru_screen.dart:27` · `overlay/lib/yomihub/booru/booru_store.dart:19` · `audit/audit-0.6.3/antigravity/FEATURE_CHECK_063.md:69` |
| 41 | Kiểm tra cài đặt cho phép bật/tắt các bộ tính năng và extension repo của Truyện tranh, Phim & Điện ảnh, Tiểu thuyết (và tính năng khác). | Đã làm | `overlay/lib/yomihub/features/feature_toggle_screen.dart:20` · `audit/audit-0.6.3/antigravity/FEATURE_CHECK_063.md:70` |
| 42 | Kiểm tra lỗi tính năng sao lưu bằng Telegram, tích hợp Telegram Bot Project và tham khảo Kotatsu. | Đã làm | `overlay/lib/yomihub/cloud/cloud_backup_service.dart:1034` · `overlay/lib/modules/more/data_and_storage/providers/kotatsu_backup.dart:5` · `audit/audit-0.6.3/antigravity/FEATURE_CHECK_063.md:71` |
| 43 | Kiểm tra tổng thể ứng dụng (giật lag, cập nhật mới, toàn bộ tính năng và Website Extension), quay video và chụp ảnh màn hình trong ứng dụng. | Một phần | `audit/audit-0.6.3/release/main_build_status_063.txt:33` · `audit/audit-0.6.3/notes/PROGRESS_063.md:68` · `audit/audit-0.6.3/antigravity/FEATURE_CHECK_063.md:72` |

### 2. YomiHub Update

Bảng giữ 14 mục kế thừa. Bảng nguồn có thêm Tủ Sách Cá Nhân ở R14, nên hai mục cuối vẫn mang ký hiệu nguồn R15 và R16. `audit/audit-0.6.3/antigravity/FEATURE_CHECK_063.md:78`

| STT | Yêu cầu | Trạng thái | Bằng chứng |
|---:|---|---|---|
| 1 | **R2** · Đọc file nhật ký hoạt động, khắc phục lỗi/cảnh báo, tối ưu mã chạy mượt hơn. | Một phần | `overlay/lib/yomihub/vpn/auto_tor.dart:14` · `overlay/lib/services/http/m_client.dart:1202` · `audit/audit-0.6.3/antigravity/FEATURE_CHECK_063.md:82` |
| 2 | **R3** · Bổ sung các dự án GitHub còn thiếu vào mục `Dự Án GitHub đã sử dụng`. | Đã làm | `overlay/lib/yomihub/about/github_projects.dart:21` · `audit/audit-0.6.3/antigravity/FEATURE_CHECK_063.md:83` |
| 3 | **R4** · Quét các project & repo, chuyển mọi lựa chọn bộ lọc thành ô chọn (checkbox) và sửa lỗi Thể Loại không chọn được (như `DamCoNuong`). | Một phần | `overlay/lib/yomihub/filters/filter_checkbox.dart:88` · `overlay/lib/yomihub/filters/multi_select_search.dart:56` · `audit/audit-0.6.3/antigravity/FEATURE_CHECK_063.md:84` |
| 4 | **R5** · Tạo bộ lọc mới tương thích mọi nguồn theo thiết kế sheet `New Filter`, ép ô chọn và cho chọn Bộ lọc mới / Bộ lọc cũ trong Giao diện. | Đã làm | `overlay/lib/yomihub/filters/filter_v2_classifier.dart:5` · `overlay/lib/yomihub/filters/filter_v2_sheet.dart:20` · `audit/audit-0.6.3/antigravity/FEATURE_CHECK_063.md:85` |
| 5 | **R6** · Quét mã nguồn `Yomikiru`, `Yomihon`, `Zenshin`, `Nyora`, `Nuvio`, `Mangayomi`, `Kotatsu`, `GIF Viewer` và tích hợp vào ứng dụng. | Một phần | `overlay/lib/yomihub/gif/gif_viewer_screen.dart:63` · `overlay/lib/yomihub/integrations/yomikiru_reader_enhancer.dart:13` · `audit/audit-0.6.3/antigravity/FEATURE_CHECK_063.md:86` |
| 6 | **R7** · Quét mã nguồn `Frank Yomik`, `Browser Fingerprint`, `Anti-bot Signature Project` và tích hợp đầy đủ. | Một phần | `overlay/lib/yomihub/browser/anti_fingerprint.dart:22` · `overlay/lib/yomihub/browser/browser_screen.dart:499` · `audit/audit-0.6.3/antigravity/FEATURE_CHECK_063.md:87` |
| 7 | **R8** · Quét mã nguồn `Video Short Scroll`, kết hợp cài đặt sẵn và mở khóa Short Video cho tất cả tiện ích bên ngoài. | Đã làm | `overlay/lib/yomihub/player/yomi_shorts.dart:39` · `overlay/lib/yomihub/player/shorts_detect.dart:21` · `audit/audit-0.6.3/antigravity/FEATURE_CHECK_063.md:88` |
| 8 | **R9** · Quét `Isar libmdbx` và các dự án Aniyomi/Nekoyomi/Mangayomi/Kotatsu/Tachiyomi; tối ưu và viết lại mã phù hợp cho Android 6.0. | Một phần | `overlay/lib/repositories/db_write_queue.dart:60` · `overlay/lib/yomihub/a6/a6_native.dart:22` · `audit/audit-0.6.3/antigravity/FEATURE_CHECK_063.md:89` |
| 9 | **R10** · Quét bộ giao diện mới của Mangayomi (`v0.9.96`), tối ưu và cho chuyển đổi giữa `YomiHub Old Version` và `YomiHub New Version`. | Đã làm | `overlay/lib/yomihub/ui/ui_style.dart:21` · `overlay/lib/yomihub/ui/mangayomi_v2/mv2_theme.dart:619` · `audit/audit-0.6.3/antigravity/FEATURE_CHECK_063.md:90` |
| 10 | **R11** · Sửa các lỗi còn lại của Tạo Bản Sao Lưu / Khôi Phục; lưu lịch sử tìm kiếm & cài đặt Booru và cho chọn mục sao lưu. | Đã làm | `overlay/lib/yomihub/backup/yomi_backup_extras.dart:32` · `overlay/lib/modules/more/data_and_storage/create_backup.dart:161` · `audit/audit-0.6.3/antigravity/FEATURE_CHECK_063.md:91` |
| 11 | **R12** · Mỗi dòng trong Nhật Ký Ứng Dụng phải chú thích phiên bản app, thiết bị và hệ điều hành. | Đã làm | `overlay/lib/utils/log/logger.dart:37` · `audit/audit-0.6.3/antigravity/FEATURE_CHECK_063.md:92` |
| 12 | **R13** · Đăng nhập bằng tài khoản Google để sao lưu Google Drive kèm logo chữ G; tách riêng với tùy chọn Client ID trong cùng mục Google Drive. | Đã làm | `overlay/lib/yomihub/cloud/cloud_backup_service.dart:75` · `overlay/lib/yomihub/cloud/google_logo.dart:10` · `audit/audit-0.6.3/antigravity/FEATURE_CHECK_063.md:93` |
| 13 | **R15** · Chỉnh ReadMe (chỉ giới thiệu & tính năng + nút Download trỏ Release mới nhất); Trang Chủ & Chính Sách Quyền Riêng Tư đồng nhất thiết kế, liên kết qua lại, cập nhật link tải mới nhất. | Một phần | `docs/index.html:6` · `docs/privacy.html:75` · `audit/audit-0.6.3/antigravity/FEATURE_CHECK_063.md:95` |
| 14 | **R16** · Khắc phục lỗi ứng dụng bị treo, lag hoặc bị văng trong quá trình sử dụng. | Một phần | `overlay/lib/repositories/db_write_queue.dart:60` · `overlay/lib/yomihub/library/library_chapter_stats.dart:12` · `audit/audit-0.6.3/antigravity/FEATURE_CHECK_063.md:96` |

**R14 bổ sung — Tủ Sách Cá Nhân (Một phần).** Bản đầu đã có quản lý bộ, tập thiếu, tìm không dấu và tùy chọn hiển thị. Theo bảng chi tiết, 16/30 chức năng đã có, 11/30 làm một phần và 3/30 chưa có. `audit/audit-0.6.3/antigravity/FEATURE_CHECK_063.md:21` · `audit/audit-0.6.3/antigravity/FEATURE_CHECK_063.md:94` · `audit/audit-0.6.3/notes/PROGRESS_063.md:68`

### 3. Lỗi và phạm vi sửa

Bảng phân tích log 12 gom 31 nhóm từ nhiều phiên bản, gồm 71 lỗi và 695 cảnh báo. Riêng 0.6.2 có 89 cảnh báo, 0 lỗi. Lượt thử Xiaomi với 0.6.3 là quan sát riêng. `audit/audit-0.6.3/antigravity/LOG_COVERAGE_063.md:144` · `audit/audit-0.6.3/notes/PROGRESS_063.md:68`

- **Kết nối và ảnh bìa.** Auto-Tor xử lý một số lỗi TLS/DNS khi Tor sẵn sàng. Với ảnh nhận HTML, mã ghi nhớ máy chủ cho lần sau, lần tải đầu vẫn có thể hỏng. HTTP 403/503 từ CDN và nguồn hết thời gian chờ còn cần theo dõi. `audit/audit-0.6.3/antigravity/LOG_COVERAGE_063.md:121` · `audit/audit-0.6.3/antigravity/LOG_COVERAGE_063.md:123` · `audit/audit-0.6.3/antigravity/LOG_COVERAGE_063.md:125`
- **LNReader.** Worker nhận bản chụp VPN và Auto-Tor khi xử lý yêu cầu. Bổ sung này xử lý thiếu trạng thái nêu trong log. `audit/audit-0.6.3/antigravity/LOG_COVERAGE_063.md:151` · `overlay/lib/services/isolate_service.dart:145` · `overlay/lib/services/isolate_service.dart:397`
- **Trang Cập nhật.** Trang dùng dữ liệu truyện nạp trước, chỉ truy vấn đồng bộ những ID chưa có trong bộ nhớ đệm. Chưa có phép đo lại thời gian dựng khung trên Xiaomi với APK lần năm. `overlay/lib/modules/updates/updates_screen.dart:208` · `overlay/lib/modules/updates/updates_screen.dart:221` · `audit/audit-0.6.3/notes/PROGRESS_063.md:71`
- **Nhật ký.** Ứng dụng hạ lỗi mạng Đề Xuất xuống INFO và bỏ qua lỗi tải logo thường gặp. Đây là thay đổi cách ghi nhật ký, nguồn ảnh có thể vẫn lỗi. `audit/audit-0.6.3/notes/PROGRESS_063.md:66` · `overlay/lib/main.dart:133` · `audit/audit-0.6.3/antigravity/LOG_COVERAGE_063.md:126`
- **Thể Loại.** Trạng thái ba lựa chọn trong nhóm từng bị đọc thành tiêu đề. Bản sửa xử lý cả chuyển đổi mới và bộ lọc đã lưu trong Isar. Có ba ca kiểm thử, cần thử chọn và lọc thực tế trên APK lần năm. `audit/audit-0.6.3/notes/PROGRESS_063.md:66` · `audit/audit-0.6.3/notes/PROGRESS_063.md:71`
- **Tiện ích ngoài ứng dụng.** Tiến độ ghi Hako Novel, FikFap, Phimmoi đã sửa cục bộ và ba ca Node đạt, Anime47 đã chỉnh truy vấn thể loại. AVSub còn lỗi DNS. Các thay đổi này thuộc kho tiện ích riêng. `audit/audit-0.6.3/notes/PROGRESS_063.md:67`

### 4. Kiểm thử, thiết bị và công cụ

Dây chuyền lần đầu dừng ở sync với mã 99. Lần hai hoàn tất APK, sau đó dừng để sửa tiếp. Lần ba dừng cho TriState, lần bốn dừng để bổ sung tự sửa dữ liệu đã lưu. Lần năm sync thành công, test trả 0 sau 5 phút. Mốc cuối quan sát trong tệp trạng thái là bắt đầu APK lúc 12:42:28. `audit/audit-0.6.3/release/main_build_status_063.txt:4` · `audit/audit-0.6.3/release/main_build_status_063.txt:14` · `audit/audit-0.6.3/release/main_build_status_063.txt:19` · `audit/audit-0.6.3/release/main_build_status_063.txt:28` · `audit/audit-0.6.3/release/main_build_status_063.txt:34`

| Tệp test 0.6.3 | Số khai báo test | Bằng chứng |
|---|---:|---|
| yh_063_autotor_test.dart | 3 | `overlay/test/yh_063_autotor_test.dart:11` |
| yh_063_bookshelf_test.dart | 11 | `overlay/test/yh_063_bookshelf_test.dart:15` |
| yh_063_filter_genre_tristate_test.dart | 3 | `overlay/test/yh_063_filter_genre_tristate_test.dart:9` |
| yh_063_isolate_vpn_test.dart | 2 | `overlay/test/yh_063_isolate_vpn_test.dart:11` |

19 khai báo trong bốn tệp theo lệnh `Select-String -Path overlay/test/yh_063_*.dart -Pattern '^\s*test\('`. Tệp trạng thái ghi kết quả chung của bước test. Tiến độ cũng ghi kết quả analyze và kiểm thử trước đó. `audit/audit-0.6.3/release/main_build_status_063.txt:33` · `audit/audit-0.6.3/notes/PROGRESS_063.md:66`

Xiaomi 15T qua Phone Link, APK 10:58. Tiến độ xác nhận thêm bộ, xem tập thiếu, tìm không dấu, tải DamCoNuong, hiển thị công tắc Tor, chip nhóm hợp nhất, Booru và nhật ký tại thời điểm thử. Việc thấy công tắc chưa xác nhận tuyến mạng thực tế. `audit/audit-0.6.3/notes/PROGRESS_063.md:68`

Ảnh trong `audit/audit-0.6.3/evidence/xiaomi/` theo lệnh `Get-ChildItem audit/audit-0.6.3/evidence/xiaomi -Name`. Tủ sách có x01–x04, Thể Loại có x05, công tắc Tor có x06, nhật ký có x07–x08, hợp nhất có x09.

### 5. Phạm vi mã thay đổi

`git diff --stat v0.6.2 -- overlay` → 61 files changed, 13333 insertions(+), 51 deletions(-). Bảng xếp theo tổng dòng thêm và xóa từ `git diff --numstat v0.6.2 -- overlay`. Git chỉ tính tệp đã theo dõi.

| Tệp | Thêm | Xóa | Tổng |
|---|---:|---:|---:|
| overlay/lib/yomihub/bookshelf/ui/bookshelf_home_screen.dart | 1528 | 0 | 1528 |
| overlay/lib/yomihub/bookshelf/ui/bookshelf_scan_screen.dart | 1526 | 0 | 1526 |
| overlay/lib/yomihub/ui/mangayomi_v2/mv2_adaptive.dart | 1490 | 0 | 1490 |
| overlay/lib/yomihub/bookshelf/ui/bookshelf_dialogs.dart | 1473 | 0 | 1473 |
| overlay/lib/yomihub/bookshelf/ui/bookshelf_series_screen.dart | 975 | 0 | 975 |
| overlay/lib/yomihub/bookshelf/bookshelf_store.dart | 565 | 0 | 565 |
| overlay/lib/yomihub/bookshelf/bookshelf_models.dart | 313 | 0 | 313 |
| overlay/lib/yomihub/bookshelf/bookshelf_logic.dart | 256 | 0 | 256 |
| overlay/assets/yomihub_i18n/ar.json | 229 | 1 | 230 |
| overlay/assets/yomihub_i18n/as.json | 229 | 1 | 230 |
| overlay/assets/yomihub_i18n/de.json | 229 | 1 | 230 |
| overlay/assets/yomihub_i18n/en.json | 229 | 1 | 230 |
| overlay/assets/yomihub_i18n/es_419.json | 229 | 1 | 230 |
| overlay/assets/yomihub_i18n/es.json | 229 | 1 | 230 |
| overlay/assets/yomihub_i18n/fr.json | 229 | 1 | 230 |

### 6. Còn mở

- Kiểm Thể Loại DamCoNuong, Hako qua Tor và trang Cập nhật trên Xiaomi với APK lần năm. Note 9 từng mất kết nối ADB. Còn kiểm Android 6, TV và Windows. `audit/audit-0.6.3/notes/PROGRESS_063.md:71` · `audit/audit-0.6.3/notes/PROGRESS_063.md:36` · `audit/audit-0.6.3/notes/PROGRESS_063.md:47`
- Kiểm tra đường tải ảnh/CDN còn trả lỗi, các nguồn chậm và tên miền AVSub. `audit/audit-0.6.3/antigravity/LOG_COVERAGE_063.md:170` · `audit/audit-0.6.3/notes/PROGRESS_063.md:67`
- Chờ kết quả đóng gói và xác minh trước khi ghi trạng thái phát hành hoặc kết luận đủ mọi nền tảng. `audit/audit-0.6.3/release/main_build_status_063.txt:34` · `audit/audit-0.6.3/notes/PROGRESS_063.md:72`

Công cụ đối chiếu cho bản nháp gồm PowerShell (Get-Content, Get-ChildItem, Select-String) và Git (diff --stat, diff --numstat). Kết quả thực thi ứng dụng dẫn từ nhật ký có sẵn.
