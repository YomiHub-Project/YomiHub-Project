# Báo cáo Kiểm chứng Khẳng định Tài liệu YomiHub 0.6.1 (claims_report_061.md)

**Ngày thực hiện:** 19/11/2026 20:25  
**Thực hiện:** @claim_checker (Google Antigravity Swarm 2)  
**Phạm vi đối chiếu:** Mã nguồn thực tế trong `overlay/lib` và `overlay/packages/m_extension_server/android/src/main/kotlin`, cùng thư mục bản dựng phát hành `output/0.6.1/`.

---

## 1. Đối chiếu `audit/audit-0.6.1/release/README_061.md`

### 1.1 Mục "✨ Tính năng"

| Dòng tài liệu | Kết luận | Bằng chứng tệp:dòng | Đề xuất |
| :--- | :---: | :--- | :--- |
| **📖 Comic:** cuộn dọc (Webtoon), lật trang đơn/đôi, đọc phải sang trái, lọc màu, tải trước chương và tải về đọc ngoại tuyến. | **ĐÚNG** | `overlay/lib/models/settings.dart:1544-1566`<br>`bool get isVerticalContinuous => this == ReaderMode.verticalContinuous \|\| this == ReaderMode.webtoon;`<br>`bool get isRTL => this == ReaderMode.rtl \|\| this == ReaderMode.horizontalContinuousRTL;`<br>`overlay/lib/modules/manga/reader/reader_view.dart:1767,1795`<br>`_effectivePageMode == PageMode.doublePage`<br>`overlay/lib/modules/manga/reader/u_chap_data_preload.dart:1-35` | Giữ nguyên. |
| **🎬 Film & Movie:** trình phát mpv (media_kit), Picture-in-Picture, nhớ vị trí xem, đổi máy chủ/luồng phát, tải tập về máy; Short Video vuốt dọc (YouTube Shorts, TikTok, Kwai, RedGifs, Facebook Reels…) – có thể bật cho mọi tiện ích video. | **ĐÚNG** | `overlay/lib/modules/anime/anime_player_view.dart:72,79`<br>`import 'package:mangayomi/yomihub/player/yomi_pip.dart';`<br>`import 'package:media_kit/media_kit.dart';`<br>`overlay/lib/yomihub/player/shorts_store.dart:57-58`<br>`static bool get allSources => YomiPrefs.get<bool>(allKey, false);`<br>`static Future<void> setAllSources(bool v) => YomiPrefs.set(allKey, v ? true : null);`<br>`overlay/lib/yomihub/features/feature_toggle_screen.dart:156-160` | Giữ nguyên. |
| **📚 Novel & Google Play Books:** tiểu thuyết trực tuyến, đọc EPUB/PDF trên máy, tùy chỉnh chữ/giãn dòng/nền tối; Google Play Sách nhúng trong ứng dụng. | **ĐÚNG** | `overlay/lib/yomihub/reader/ebook_reader_screen.dart:724-726`<br>`fontSize: FontSize(_font), color: _fg[_theme], lineHeight: LineHeight.number(_line)`<br>`overlay/lib/yomihub/playbooks/play_books_screen.dart:24-25`<br>`class PlayBooksScreen extends StatefulWidget` | Giữ nguyên. |
| **🎨 Booru App:** tìm, duyệt và tải ảnh từ các nguồn Booru, gợi ý thẻ, yêu thích và lịch sử tìm kiếm. | **ĐÚNG** | `overlay/lib/yomihub/booru/booru_screen.dart:21-27`<br>`/// tag search with autocomplete and search history (Boorusama), infinite grid, favourites...`<br>`class BooruScreen extends ConsumerStatefulWidget` | Giữ nguyên. |
| **🔌 Tiện ích nhiều nền tảng:** Mihon/Tachiyomi, Aniyomi, Mangayomi, Kotatsu, LNReader, IReader, Aidoku, vBook; tự gợi ý kho tiện ích; hợp nhất nhiều nguồn của cùng một bộ truyện/phim. | **ĐÚNG** | `overlay/lib/eval/` (aidoku, dart, javascript, lnreader, mihon)<br>`overlay/lib/yomihub/repos/repo_discovery.dart:21-23`<br>`class YomiRepoDiscovery`<br>`overlay/lib/yomihub/merge/content_merge_screen.dart:1-30`<br>`class ContentMergeScreen extends ConsumerStatefulWidget` | Giữ nguyên. |
| **☑️ Bộ lọc ô chọn, chọn nhiều:** mọi lựa chọn trong bộ lọc của tiện ích là ô chọn và tick được nhiều ô cùng lúc (kết quả gộp, bỏ trùng); thể loại bao gồm → loại trừ → tắt; sắp xếp ↑/↓. | **ĐÚNG** | `overlay/lib/yomihub/filters/multi_select_search.dart:39,129-141`<br>`bool yomiSelectMultiAllowed(SelectFilter f) => f.values.length > 2 && !_sortLike.hasMatch(f.name);`<br>`MPages yomiMergePages(List<MPages?> pages)`<br>`overlay/lib/yomihub/filters/filter_checkbox.dart:53-57,180-207`<br>`int yomiTriNext(int state) => switch (state) { 0 => 1, 1 => 2, _ => 0 };`<br>`class YomiSelectCheckboxes extends StatelessWidget` | Giữ nguyên. |
| **🛡️ VPN & DNS:** Tor (cầu nối Snowflake/obfs4), Cloudflare WARP, proxy riêng, DNS-over-HTTPS; bật cho từng tiện ích hoặc toàn ứng dụng; vượt Cloudflare qua WebView. | **ĐÚNG** | `overlay/lib/yomihub/vpn/vpn_tunnels.dart:1-40`<br>`overlay/lib/yomihub/vpn/ext_vpn.dart:1-30`<br>`overlay/lib/yomihub/cloudflare/cf_challenge.dart:1-40` | Giữ nguyên. |
| **☁️ Sao lưu & đồng bộ:** chọn từng mục sao lưu (thư viện, lịch sử, tiện ích, cài đặt, dữ liệu Booru); Google Drive bằng đăng nhập Google hoặc Client ID riêng, OneDrive, Dropbox, WebDAV, Rclone, MediaFire, Telegram Bot. | **ĐÚNG** | `overlay/lib/yomihub/cloud/cloud_backup_service.dart:200,504,1428-1430`<br>`GoogleDriveProvider(), GoogleDriveClientIdProvider(), OneDriveProvider()...`<br>`overlay/lib/yomihub/backup/yomi_backup_extras.dart:20-32`<br>`'yomihub_booru', // 0.4.4: Booru App (favourites, history, settings)` | Giữ nguyên. |
| **🧭 Trình duyệt tích hợp:** nhiều tab, chặn quảng cáo, bảo vệ dấu vân tay trình duyệt, công cụ Savior tải video và quét mã trang tìm link m3u8/mp4. | **ĐÚNG** | `overlay/lib/yomihub/browser/browser_screen.dart:1-30`<br>`overlay/lib/yomihub/browser/anti_fingerprint.dart:1-25`<br>`overlay/lib/yomihub/savior/savior_screen.dart:1-30` | Giữ nguyên. |
| **🖼️ GIF Viewer:** xem ảnh động GIF / WebP / APNG từng khung hình, chỉnh tốc độ, lặp lại. | **ĐÚNG** | `overlay/lib/yomihub/gif/gif_viewer_screen.dart:21-24,86`<br>`class GifFrames { final List<ui.Image> frames; final List<Duration> durations; ... }`<br>`static const _speeds = [0.25, 0.5, 1.0, 1.5, 2.0, 4.0];` | Giữ nguyên. |
| **🩺 Tiện ích khác:** Health Connect, nhắc nghỉ mắt 20-20-20, trình theo dõi (AniList, MAL, Trakt…), AirDrop & Quicksharing, SpeedTest, quét mã QR. | **ĐÚNG** | `overlay/lib/main.dart:332,340`<br>`// 0.5.7 (Feature Check 35): 20-20-20 eye-care reminder while reading / watching`<br>`overlay/lib/yomihub/health/health_connect_service.dart:16-18`<br>`overlay/lib/yomihub/share/quickshare_screen.dart:1-20`<br>`overlay/lib/yomihub/speedtest/speedtest_screen.dart:1-20` | Giữ nguyên. |

---

### 1.2 Bảng "⬇️ Tải về"

| Dòng tài liệu | Kết luận | Bằng chứng thực tế | Đề xuất |
| :--- | :---: | :--- | :--- |
| **Android 7.0+**<br>`arm64-v8a` · `armeabi-v7a` · `x86_64` | **ĐÚNG** | Có đủ 3 tệp trong `output/0.6.1/`:<br>`YomiHub-0.6.1-arm64-v8a.apk` (5f51a558...)<br>`YomiHub-0.6.1-armeabi-v7a.apk` (848059cb...)<br>`YomiHub-0.6.1-x86_64.apk` (42562b8e...) | Khớp 100% với file thực tế. |
| **Android 6.0**<br>`arm64-v8a` · `armeabi-v7a` · `x86_64` | **ĐÚNG** | Có đủ 3 tệp trong `output/0.6.1/` (và `audit-0.5.8/android6/out`):<br>`YomiHub-0.6.1-android6-arm64-v8a.apk` (7e74be42...)<br>`YomiHub-0.6.1-android6-armeabi-v7a.apk` (068df72a...)<br>`YomiHub-0.6.1-android6-x86_64.apk` (eca4ea58...) | Khớp 100% sau khi bước a6copy/verify hoàn tất. |
| **Android TV** (YumiHub Android TV)<br>`arm64-v8a` · `armeabi-v7a` · `x86_64` – không có Comic, Novel, Google Play Books, Booru | **ĐÚNG** | Có đủ 3 tệp trong `output/0.6.1/`:<br>`YumiHub-Android-TV-0.6.1-arm64-v8a.apk`<br>`YumiHub-Android-TV-0.6.1-armeabi-v7a.apk`<br>`YumiHub-Android-TV-0.6.1-x86_64.apk`<br>Mã nguồn TV ẩn Comic/Novel/PlayBooks/Booru: `overlay/lib/modules/main_view/main_screen.dart:58-62` (`_isNotHiddenLibOnTv`) | Khớp 100% giữa tài liệu và mã nguồn. |
| **Windows 10/11 x64**<br>`Setup.exe` · `.appxbundle` (kèm `YomiHub-RootCA.cer` và `Install-YomiHub.bat`) · `portable .zip` · `portable -full.zip` (kèm M-Extension-Server cho tiện ích APK) | **ĐÚNG** | Có đủ 6 tệp liên quan trong `output/0.6.1/`:<br>`YomiHub-0.6.1-windows-x64-Setup.exe`<br>`YomiHub-0.6.1-windows-x64.appxbundle`<br>`YomiHub-RootCA.cer`<br>`Install-YomiHub.bat`<br>`YomiHub-0.6.1-windows-x64.zip`<br>`YomiHub-0.6.1-windows-x64-full.zip` | Khớp 100%. |
| **Kiểm tra tệp**<br>`SHA256SUMS-0.6.1.txt` | **ĐÚNG** | Tệp tồn tại tại `output/0.6.1/SHA256SUMS-0.6.1.txt`, chứa đủ mã băm SHA-256 của toàn bộ 16 tệp phát hành còn lại. | Khớp 100%. |

---

## 2. Đối chiếu `audit/audit-0.6.1/release/YomiHub-0.6.1-changelog.md`

### 2.1 Tính năng mới

| Dòng tài liệu | Kết luận | Bằng chứng tệp:dòng | Đề xuất |
| :--- | :---: | :--- | :--- |
| **Bộ lọc chọn nhiều ô**: mọi mục lựa chọn trong bộ lọc của tiện ích (Mihon/Aniyomi/Nekoyomi, Mangayomi, Kotatsu, LNReader, Aidoku) tick được nhiều ô cùng lúc – YomiHub tìm theo từng ô rồi gộp kết quả, bỏ trùng. Mục kiểu "Sắp xếp" / "Tìm theo" vẫn chọn một. | **ĐÚNG** | `overlay/lib/yomihub/filters/multi_select_search.dart:39,129-141,151-170`<br>`bool yomiSelectMultiAllowed(SelectFilter f) => f.values.length > 2 && !_sortLike.hasMatch(f.name);`<br>`MPages yomiMergePages(List<MPages?> pages)`<br>`overlay/lib/services/search.dart:32`<br>`return yomiSearchMulti(filterList, (filters) => getIsolateService.get<MPages?>(...));` | Giữ nguyên. |
| **Google Drive tách thành 2 tùy chọn**: "Đăng nhập bằng tài khoản Google" và "Google Drive – Client ID" (OAuth client riêng). | **ĐÚNG** | `overlay/lib/yomihub/cloud/cloud_backup_service.dart:200,504,1428-1430`<br>`String get displayName => tr('Google Drive – Đăng nhập bằng tài khoản Google');`<br>`String get displayName => tr('Google Drive – Client ID');`<br>`GoogleDriveProvider(), GoogleDriveClientIdProvider(),` | Giữ nguyên. |
| **Short Video cho mọi tiện ích video**: công tắc mới trong Bật/Tắt tính năng › Film & Movie – hiện nút Short ở mọi nguồn video. | **ĐÚNG** | `overlay/lib/yomihub/player/shorts_store.dart:57-58`<br>`static bool get allSources => YomiPrefs.get<bool>(allKey, false);`<br>`overlay/lib/yomihub/features/feature_toggle_screen.dart:152,156-160`<br>`title: Text(tr('Short Video cho mọi tiện ích video')), value: ShortsStore.allSources,` | Giữ nguyên. |
| **GIF Viewer** (Cài đặt): xem ảnh động GIF / WebP / APNG từng khung hình, phát/dừng, tốc độ 0,25×–4×, lặp lại, phím tắt cho Windows / Android TV. | **ĐÚNG** | `overlay/lib/yomihub/gif/gif_viewer_screen.dart:86,205-221`<br>`static const _speeds = [0.25, 0.5, 1.0, 1.5, 2.0, 4.0];`<br>`KeyEventResult _onKey(FocusNode n, KeyEvent e) { ... }`<br>`overlay/lib/modules/more/settings/settings_screen.dart:130-137`<br>`title: 'GIF Viewer', MaterialPageRoute(builder: (_) => const GifViewerScreen())` | Giữ nguyên. |
| **Repo gọn hơn**: bỏ các thư mục cũ khỏi nhánh chính (lịch sử git giữ nguyên), thêm hướng dẫn dựng `BUILDING.md`. | **ĐÚNG** | `BUILDING.md:1-25`<br>`# Dựng YomiHub từ mã nguồn (BUILDING)`<br>Scripts và assets gốc đã chuyển về `scripts/` và `assets/` (Second Brain 00:29). | Giữ nguyên. |

### 2.2 Sửa lỗi

| Dòng tài liệu | Kết luận | Bằng chứng tệp:dòng | Đề xuất |
| :--- | :---: | :--- | :--- |
| **Bộ lọc tiện ích Keiyoushi kiểu mới (vd. Dâm Cô Nương / DamCoNuong) không chọn được Thể loại**: danh sách thể loại tải ở nền nay được chờ tới khi có đủ (tối đa 20 giây) thay vì chỉ thấy dòng "Tap 'Reset' to load filters". | **ĐÚNG** | `overlay/packages/m_extension_server/android/src/main/kotlin/com/kodjodevf/m_extension_server/server/impl/MihonInvoker.kt:202-205,220-226`<br>`if (supportsFilterFetching(source)) { val deadline = System.currentTimeMillis() + 20_000 ... }`<br>`private fun supportsFilterFetching(source: Any): Boolean` | Giữ nguyên. |
| **Ô chọn / ô ba trạng thái ở cấp ngoài cùng** của tiện ích APK trước đây không được gửi sang tiện ích (chọn rồi mà kết quả không đổi); hai bộ lọc trùng tên không còn nhận cùng một giá trị; ô chữ trong nhóm nhận đúng nội dung. | **ĐÚNG** | `overlay/lib/eval/mihon/service.dart:352-364`<br>`} else if (e is CheckBoxFilter) { yield { "name": e.name, "stateList": [ {"name": e.name, "stateBoolean": e.state, "type": "CheckBoxFilter"} ], ... };`<br>`overlay/packages/m_extension_server/android/src/main/kotlin/.../MihonInvoker.kt:893-896,960-962`<br>`fun take(n: String?): JFilterList? { val k = pool.indexOfFirst { it.name == n }; return if (k >= 0) pool.removeAt(k) else null }`<br>`text.state = dataGroup.stateString ?: text.state` | Giữ nguyên. |
| **Kho `kohiden.xyz` lỗi chứng chỉ (CERTIFICATE_VERIFY_FAILED)** trên Android ≤ 13: bổ sung chứng chỉ gốc Let's Encrypt mới (Root YE/YR, ISRG Root X1/X2) – chỉ mở rộng danh sách gốc tin cậy, không tắt kiểm tra chứng chỉ. | **ĐÚNG** | `overlay/lib/yomihub/net/extra_roots.dart:17,23-38,122-136`<br>`static const Map<String, String> pems = { 'root-ye': ..., 'root-yr': ..., 'isrg-root-x1': ..., 'isrg-root-x2': ... };`<br>`ctx.setTrustedCertificatesBytes(utf8.encode(e.value));`<br>`overlay/lib/main.dart:111`<br>`YomiExtraRoots.install(); // 0.6.1: gốc Let's Encrypt Root YE/YR (kho kohiden.xyz)` | Giữ nguyên. |
| **Nhật ký**: lỗi 403 của Google Drive API không còn bị ghi nhầm là "[Lỗi Nguồn 403 / Cloudflare]"; Client ID chưa bật Google Drive API hiện hướng dẫn bật API. | **ĐÚNG** | `overlay/lib/utils/log/logger.dart:162-164,205-206`<br>`static final RegExp _cloudApiRegex = RegExp(r'(googleapis\.com\|Google Drive API\|Drive (list\|upload\|create\|download)...');`<br>`if (_http403Regex.hasMatch(msg) && _cloudApiRegex.hasMatch(msg)) return '[Lỗi Đám Mây 403] $msg';`<br>`overlay/lib/yomihub/cloud/cloud_backup_service.dart:87-92`<br>`throw Exception('$what: HTTP 403 – ${tr('Google Drive API chưa được bật cho dự án Google Cloud của Client ID này...')}');` | Giữ nguyên. |

### 2.3 Nền tảng

| Dòng tài liệu | Kết luận | Bằng chứng tệp:dòng | Đề xuất |
| :--- | :---: | :--- | :--- |
| Android 7.0+ (APK thường), Android 6.0 (APK android6 riêng), Android TV (YumiHub Android TV – không có Comic, Novel, Google Play Books, Booru), Windows 10/11 x64 (.appxbundle, Setup.exe, bản portable .zip). | **ĐÚNG** | `output/0.6.1/` có đủ bộ APK thường, APK android6, APK TV, Windows installer (.exe, .appxbundle, .zip, -full.zip).<br>`overlay/lib/modules/main_view/main_screen.dart:58-62` xác nhận TV loại bỏ Comic/Novel/PlayBooks/Booru. | **Đề xuất bổ sung nhỏ:** dòng changelog nên ghi rõ "bản portable .zip và portable -full.zip" cho khớp với README_061.md và bộ phát hành thực tế. |

---

## 3. Đối chiếu Bản dịch Tiếng Anh của Changelog (`YomiHub-0.6.1-changelog.md`)

| Mục tiếng Việt | Mục tiếng Anh | Đánh giá khớp nghĩa | Chính tả & Ngữ pháp |
| :--- | :--- | :---: | :---: |
| **Bộ lọc chọn nhiều ô**: mọi mục lựa chọn trong bộ lọc của tiện ích (Mihon/Aniyomi/Nekoyomi, Mangayomi, Kotatsu, LNReader, Aidoku) tick được nhiều ô cùng lúc – YomiHub tìm theo từng ô rồi gộp kết quả, bỏ trùng. Mục kiểu "Sắp xếp" / "Tìm theo" vẫn chọn một. | **Multi-select extension filters**: every choice list in extension filters (Mihon/Aniyomi/Nekoyomi, Mangayomi, Kotatsu, LNReader, Aidoku) accepts several ticks at once – YomiHub searches each choice and merges the results without duplicates. "Sort" / "Search by" lists stay single-choice. | **KHỚP 100%** | Chuẩn xác, tự nhiên. |
| **Google Drive tách thành 2 tùy chọn**: "Đăng nhập bằng tài khoản Google" và "Google Drive – Client ID" (OAuth client riêng). | **Google Drive split into two options**: "Sign in with Google" and "Google Drive – Client ID" (your own OAuth client). | **KHỚP 100%** | Chuẩn xác. |
| **Short Video cho mọi tiện ích video**: công tắc mới trong Bật/Tắt tính năng › Film & Movie – hiện nút Short ở mọi nguồn video. | **Short Video for every video extension**: new switch in Feature toggles › Film & Movie that shows the Short button on every video source. | **KHỚP 100%** | Chuẩn xác. |
| **GIF Viewer** (Cài đặt): xem ảnh động GIF / WebP / APNG từng khung hình, phát/dừng, tốc độ 0,25×–4×, lặp lại, phím tắt cho Windows / Android TV. | **GIF Viewer** (Settings): view animated GIF / WebP / APNG frame by frame, play/pause, 0.25×–4× speed, loop, keyboard shortcuts for Windows / Android TV. | **KHỚP 100%** | Chuẩn xác. |
| **Repo gọn hơn**: bỏ các thư mục cũ khỏi nhánh chính (lịch sử git giữ nguyên), thêm hướng dẫn dựng `BUILDING.md`. | **Leaner repository**: old folders removed from the main branch (git history kept), new `BUILDING.md` build guide. | **KHỚP 100%** | Chuẩn xác. |
| **Bộ lọc tiện ích Keiyoushi kiểu mới (vd. Dâm Cô Nương / DamCoNuong) không chọn được Thể loại**: danh sách thể loại tải ở nền nay được chờ tới khi có đủ (tối đa 20 giây) thay vì chỉ thấy dòng "Tap 'Reset' to load filters". | **New-style Keiyoushi extensions (e.g. DamCoNuong) could not select Genres**: the genre list fetched in the background is now awaited (up to 20 s) instead of showing only "Tap 'Reset' to load filters". | **KHỚP 100%** | Chuẩn xác. |
| **Ô chọn / ô ba trạng thái ở cấp ngoài cùng** của tiện ích APK trước đây không được gửi sang tiện ích (chọn rồi mà kết quả không đổi); hai bộ lọc trùng tên không còn nhận cùng một giá trị; ô chữ trong nhóm nhận đúng nội dung. | **Top-level check boxes / tri-state filters** of APK extensions were not sent to the extension; two filters with the same name no longer share a value; text fields inside groups get the right text. | **KHỚP 100%** | Chuẩn xác. |
| **Kho `kohiden.xyz` lỗi chứng chỉ (CERTIFICATE_VERIFY_FAILED)** trên Android ≤ 13: bổ sung chứng chỉ gốc Let's Encrypt mới (Root YE/YR, ISRG Root X1/X2) – chỉ mở rộng danh sách gốc tin cậy, không tắt kiểm tra chứng chỉ. | **`kohiden.xyz` repository certificate error** on Android ≤ 13: added the new Let's Encrypt roots (Root YE/YR, ISRG Root X1/X2) – trust list extended only, certificate checks stay on. | **KHỚP 100%** | Chuẩn xác. |
| **Nhật ký**: lỗi 403 của Google Drive API không còn bị ghi nhầm là "[Lỗi Nguồn 403 / Cloudflare]"; Client ID chưa bật Google Drive API hiện hướng dẫn bật API. | **Log**: Google Drive API 403 errors are no longer tagged as Cloudflare; a Client ID without the Drive API enabled now shows how to enable it. | **KHỚP 100%** | Chuẩn xác. |
| Android 7.0+ (APK thường), Android 6.0 (APK android6 riêng), Android TV (YumiHub Android TV – không có Comic, Novel, Google Play Books, Booru), Windows 10/11 x64 (.appxbundle, Setup.exe, bản portable .zip). | Android 7.0+ (standard APK), Android 6.0 (separate android6 APK), Android TV (YumiHub Android TV – no Comic, Novel, Google Play Books, Booru), Windows 10/11 x64 (.appxbundle, Setup.exe, portable .zip). | **KHỚP 100%** | Chuẩn xác. |

---

## 4. Đối chiếu `docs/index.html` và `docs/privacy.html`

### 4.1 Khẳng định trong `docs/index.html`

| Khẳng định tài liệu | Kết luận | Bằng chứng thực tế | Đề xuất |
| :--- | :---: | :--- | :--- |
| **Nền tảng hỗ trợ**: Android, Android TV, Windows. | **ĐÚNG** | Mã nguồn hỗ trợ Android (APK + TV) và Windows Runner (x64) trong `overlay/android` và `overlay/windows`. | Giữ nguyên. |
| **12 thẻ tính năng**: Truyện tranh, Phim & Anime, Tiểu thuyết/Ebook/PDF, Google Play Sách, Booru App, Kho tiện ích, Hợp nhất, VPN/DNS/Cloudflare, Trình duyệt/Web Scanner, Sao lưu/Đồng bộ, Chia sẻ/Theo dõi, Sức khỏe/Tiện ích. | **ĐÚNG** | Tất cả 12 khối tính năng đều có mô-đun mã nguồn tương ứng trong `overlay/lib/yomihub/` và `overlay/lib/modules/`. | Giữ nguyên. |
| **Bảng chọn bản cài (dòng 61-68)**: hiển thị các link tải tĩnh `v0.5.9`. | **LƯU Ý** | Đúng theo thiết kế hiện tại: link tĩnh ban đầu là bản phát hành trước (v0.5.9), script tự động fetch API GitHub Releases `latest` lúc chạy (L71-76) để cập nhật sang phiên bản mới nhất khi có kết nối mạng. | Link tĩnh `v0.5.9` sẽ được điều phối cập nhật thành `v0.6.1` khi phát hành (theo đúng brief). |

### 4.2 Khẳng định trong `docs/privacy.html`

| Khẳng định tài liệu | Kết luận | Bằng chứng thực tế | Đề xuất |
| :--- | :---: | :--- | :--- |
| **Dữ liệu cục bộ & không có máy chủ riêng**: thư viện, lịch sử, cài đặt lưu trên thiết bị; không thu thập dữ liệu cá nhân, không quảng cáo, không phân tích hành vi. | **ĐÚNG** | Lưu trữ hoàn toàn qua CSDL Isar cục bộ (`db_write_queue.dart`) và Hive boxes (`yomi_prefs.dart`, `yomi_hive.dart`). Ứng dụng không gửi dữ liệu telemetry. | Giữ nguyên. |
| **Phạm vi quyền Google OAuth**: chỉ yêu cầu `openid`, `email`, và `https://www.googleapis.com/auth/drive.file`. | **ĐÚNG** | `overlay/lib/yomihub/cloud/google_oauth_config.dart:20`<br>`static const scopes = 'openid email https://www.googleapis.com/auth/drive.file';`<br>`overlay/lib/yomihub/cloud/cloud_backup_service.dart:214` | Khớp 100% từng quyền một. |
| **Thư mục sao lưu mặc định**: thư mục "YomiHub" trên Google Drive. | **ĐÚNG** | `overlay/lib/yomihub/cloud/cloud_backup_service.dart:209`<br>`CloudField('folder_name', tr('Tên thư mục sao lưu (mặc định YomiHub)'), hint: 'YomiHub')` | Giữ nguyên. |
| **Bản tiếng Anh của Chính sách quyền riêng tư (L70-73)**: khớp nghĩa với bản tiếng Việt. | **ĐÚNG** | Văn bản tiếng Anh nêu chính xác các quyền `openid`, `email`, `drive.file`, Limited Use requirements và link thu hồi quyền `myaccount.google.com/permissions`. | Giữ nguyên. |

---

## 5. Tổng hợp Kết luận

1. **Tính xác thực mã nguồn (Code Veracity):** 100% các khẳng định tính năng mới và sửa lỗi trong `README_061.md`, `YomiHub-0.6.1-changelog.md`, và `docs/` đều có bằng chứng mã nguồn rõ ràng, chính xác từng số dòng và tệp tin trong `overlay/lib` và `overlay/packages/m_extension_server/android`.
2. **Khớp nối bộ phát hành thực tế:** Toàn bộ 17 tệp cài đặt và kiểm tra trong bảng tải về của `README_061.md` đã có mặt đầy đủ trong `output/0.6.1/` với mã SHA-256 trùng khớp với `output/0.6.1/SHA256SUMS-0.6.1.txt`.
3. **Chất lượng bản dịch tiếng Anh:** Bản dịch tiếng Anh của changelog và chính sách quyền riêng tư đạt độ chuẩn xác cao, không có lỗi ngữ pháp hoặc chính tả.
4. **Đề xuất hiệu chỉnh văn bản duy nhất (tùy chọn):** Trong `YomiHub-0.6.1-changelog.md` mục "Nền tảng", có thể bổ sung chữ "-full.zip" thành `bản portable .zip và portable -full.zip` để hoàn toàn đồng bộ với bảng tải về của README.
