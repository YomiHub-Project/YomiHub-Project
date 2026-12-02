# NOTES — `/swarm 2` `@doc_writer` (YomiHub 0.6.3)

## Nhật ký từng bước
- 09:58 Đọc `BRIEF_swarm2_063.md`, toàn bộ `A.I Brain - Second Brain/` (00–12), `AGENTS.md`, `TECHNICAL_UPDATE_NOTES.md`, `README.md`, `audit\audit-0.6.2\release\YomiHub-0.6.2-changelog.md`, danh sách tệp phát hành `output\0.6.2\` và `overlay\pubspec.yaml` (`0.6.3+56`).
- 10:02 Kiểm chứng toàn bộ 9 nhóm thay đổi 0.6.3 và các tính năng hiện có của `README.md` bằng grep/đọc mã nguồn thật trong `overlay\lib\` và `overlay\android\`.
- 10:03 Hoàn thành `staging\docs\README_063.md` chuẩn The Documentation Compendium với đầy đủ 18 link tải `v0.6.3`, không còn link `0.6.2`.
- 10:04 Hoàn thành `staging\docs\YomiHub-0.6.3-changelog.md` (song ngữ VI/EN, mục So với 0.6.2, đủ 9 nhóm thay đổi, 18 link phát hành `v0.6.3`, không có `<<placeholder>>` hay bằng chứng grep nội bộ) và tự rà soát lại cả hai tệp.

## Bằng chứng grep / kiểm chứng mã nguồn (`overlay\`)

### A. 9 nhóm thay đổi YomiHub 0.6.3
1. **Tủ Sách Cá Nhân (mới, không có trên Android TV):**
   - Mô hình, logic, kho lưu trữ & UI: `overlay\lib\yomihub\bookshelf\bookshelf_models.dart` (`BsSeries`, `BsVolume`, `BsEdition`, `BsFolder`, `BsItem`, `BsWish`, `BsScan`, `BsOwnership`, `BsHit`, `BsLookup`), `bookshelf_logic.dart` (`bsNormalize`, `bsParseQuery`, `bsGaps`, `bsParseCsv`, `bsCsvEscape`), `bookshelf_store.dart` (`BookshelfStore.boxName = 'yomihub_bookshelf'`, `route = '/bookshelf'`, `search`, `latestList`, `shoppingList`, `stats`, `addVolume` chống mua trùng, `lookupIsbn` tra `googleapis.com/books/v1/volumes` & `openlibrary.org/api/books`, `exportCsv`/`importCsv`), `ui\bookshelf_home_screen.dart` (`BookshelfHomeScreen`, `_BsTab`: `home/shelf/latest/limited/shopping/stats`, gợi ý `"One Piece 105"` / `"jjk"`), `ui\bookshelf_scan_screen.dart` (`BookshelfScanScreen`, `mobile_scanner`), `ui\bookshelf_series_screen.dart` (`BookshelfSeriesScreen`, thư mục Limited/Artbook/Goods, phụ kiện Postcard/Poster/Standee/Nguyên Seal & ảnh thực tế), `ui\bookshelf_dialogs.dart`.
   - Điều hướng & bật/tắt & loại bỏ trên TV: `overlay\lib\router\router.dart:206-207` (`name: "bookshelf"`, `kIsTvBuild ? const _TvRemovedScreen() : const BookshelfHomeScreen()`), `overlay\lib\modules\main_view\main_screen.dart:66,781-783,966-972` (tab `/bookshelf` đặt cạnh `/booru`, ẩn khi `isTv || kIsTvBuild`), `overlay\lib\yomihub\bookshelf\bookshelf_setting_tile.dart:17-43` (`BookshelfSettingTile`), `overlay\lib\yomihub\features\feature_toggle_screen.dart:254,274` (`if (!(isTv || kIsTvBuild)) ... BookshelfSettingTile()`).
   - Sao lưu cùng app: `overlay\lib\yomihub\backup\yomi_backup_extras.dart:33,91,166-167` (`'yomihub_bookshelf'`, khóa `backupBookshelf`, `BookshelfStore.instance.onRestored()`), `overlay\lib\modules\more\data_and_storage\create_backup.dart:196-201`, `data_and_storage.dart:563-566`.
2. **Tự chuyển qua Tor khi trang bị chặn (`YomiAutoTor`):**
   - `overlay\lib\yomihub\vpn\auto_tor.dart:14-81` (`YomiAutoTor`, `prefKey = 'autoTorOnBlock'`, `looksBlocked`, `remember`, `torProxy`).
   - `overlay\lib\services\http\m_client.dart:128,155,1202-1249` (`YomiAutoTorClient`).
   - Tiện ích APK (Dart + Kotlin): `overlay\lib\eval\mihon\service.dart:415-423,476` (`YomiMes.setJvmAutoTor`), `overlay\android\app\src\main\kotlin\com\kodjodevf\mangayomi\YomiVpn.kt:97,141-143,585-626` (`YomiAutoTorSelector`).
   - Công tắc cài đặt: `overlay\lib\yomihub\vpn\vpn_screen.dart:353-360` (`Tự chuyển qua Tor khi trang bị chặn`).
3. **Tor không tính thời gian treo nền là "kẹt":**
   - `overlay\lib\yomihub\vpn\tor_fallback.dart:104-140` (`TorStallTracker.pauseGap`), gọi tại `overlay\lib\yomihub\vpn\vpn_service.dart:262-266` (`pauseGap: torWatchInterval * 6`).
4. **Ảnh bìa trả về trang HTML → lần sau tải qua Tor:**
   - `overlay\lib\modules\widgets\custom_extended_image_provider.dart:542-554,610` (`<html` / `<!doctype` → `YomiAutoTor.remember(resolved.host, 'trang HTML thay vì ảnh')`, đi qua `MClient.init`).
5. **Dấu hợp nhất + chọn nguồn / tiện ích trên danh sách chương:**
   - `overlay\lib\modules\manga\detail\manga_detail_view.dart:147-236` (`_mergedMark` hiển thị `Đã hợp nhất · {p0} nguồn`, `DropdownButtonFormField` chọn `Nguồn đọc` và `Đọc từ tiện ích trong bộ hợp nhất`).
6. **Giao diện `"YomiHub New Version"` thích ứng tablet / TV / Windows:**
   - `overlay\lib\yomihub\ui\mangayomi_v2\mv2_adaptive.dart:16,58-82,86,245,426-620` (`Mv2Adaptive`, `shouldUseRail` cho `width >= 600` / desktop / TV, `Mv2AdaptiveGrid`, `Mv2AdaptiveRail` thu gọn/mở rộng được, `FocusTraversalGroup`, `focusRingColor` cho D-pad TV).
   - Tích hợp vỏ chính: `overlay\lib\modules\main_view\main_screen.dart:538,560-572` (`Mv2AdaptiveNavShell`, lưu `mv2RailExpanded`).
7. **Gợi ý lỗi thân thiện (`YomiExtErrors.hint`):**
   - `overlay\lib\yomihub\extensions\ext_errors.dart:100-113` (`sourceerror: json parse error`, `headless browser is not available`, `certificate_verify_failed` / `unable to get local issuer certificate`, `tls handshake eof` / `connection terminated during handshake` / `connection closed` / `connectionaborted`).
8. **+46 liên kết Dự án GitHub còn thiếu:**
   - `overlay\lib\yomihub\about\github_projects.dart:1727-1797` (đếm chính xác `46` URL bổ sung 0.6.3 thuộc 6 nhóm `Tính Năng Khác`, `Office Suite`, `Cloud`, `A.I Chatbot`, `Dex Mode`, `Booru Project`; tổng `781` URL trong `yomiGithubProjects`).
9. **Bản dịch +228 chuỗi × 18 ngôn ngữ cốt lõi:**
   - `audit\audit-0.6.3\notes\i18n_063_claude.json` (`16` khóa) + `audit\audit-0.6.3\antigravity\staging\i18n_swarm1.json` (`216` khóa) → hợp nhất `228` khóa mới vào 18 tệp cốt lõi (`ar, as, de, en, es, es_419, fr, hi, id, it, ja, ko, pt, pt_BR, ru, th, tr, zh`) trong `overlay\assets\yomihub_i18n\*.json`, mỗi tệp cốt lõi đạt chính xác `1.955` khóa (`1.727 + 228`); tổng thư mục `yomihub_i18n\` có `66` tệp `.json` (+ tiếng Việt mặc định trong `yomi_tr.dart` = `67` ngôn ngữ), cùng `67` tệp `app_*.arb` trong `overlay\lib\l10n\`.

### B. Tính năng hiện có giữ lại trong `README_063.md`
- **Comic:** `overlay\lib\modules\manga\reader\reader_view.dart:270-505` (`ReaderMode`, cuộn dọc/Webtoon, lật trang, `isRTL`), `overlay\lib\modules\manga\reader\widgets\color_filter_widget.dart`.
- **Film & Movie & Short Video:** `overlay\lib\modules\anime\anime_player_view.dart:2,28-44` (`media_kit`, `tv_player_controls.dart`), `overlay\lib\yomihub\player\yomi_pip.dart:14,79` (PiP), `resume_store.dart:17`, `yomi_shorts.dart:39` & `shorts_detect.dart:14-74` (YouTube, TikTok, Kwai, RedGifs, Facebook Reels…).
- **Novel & Google Play Books:** `overlay\lib\yomihub\reader\reader_hub_screen.dart:15-38`, `ebook_reader_screen.dart`, `pdf_reader_screen.dart`, `overlay\lib\yomihub\playbooks\play_books_screen.dart:24` (bị chặn trên TV tại `router.dart:203`).
- **Booru App:** `overlay\lib\yomihub\booru\booru_screen.dart:23-91`, `booru_store.dart` (bị chặn trên TV tại `router.dart:205`).
- **Tiện ích nhiều nền tảng & Kho & Hợp nhất:** `overlay\lib\eval\lib.dart:14-19` (`mihon`, `lnreader`, `aidoku`), `overlay\lib\eval\mihon\service.dart:30`, `overlay\lib\yomihub\vbook\vbook_bridge.dart`, `overlay\lib\yomihub\kotatsu\kotatsu_bridge.dart:42`, `overlay\lib\yomihub\ireader\ireader_bridge.dart:22`, `overlay\lib\yomihub\repos\repo_discovery.dart:22`, `overlay\lib\yomihub\merge\content_merge_screen.dart:16`, `extension_merge_screen.dart`.
- **Bộ lọc mới (`New Filter`) & chọn nhiều ô:** `overlay\lib\yomihub\filters\filter_v2_classifier.dart:34-42`, `filter_v2_sheet.dart:11`, `multi_select_search.dart`, `filter_checkbox.dart`.
- **Giao diện 3 chế độ:** `overlay\lib\yomihub\ui\ui_style.dart:21,71-100` (`YomiUiStyle.classic` / `modern` / `mangayomiV2` – YomiHub Old Version / Shiori (0.9.95) / YomiHub New Version).
- **67 ngôn ngữ giao diện:** `overlay\lib\yomihub\i18n\yomi_tr.dart:20-29` (`66` ngôn ngữ trong `languages` + tiếng Việt), `overlay\assets\yomihub_i18n\*.json` (`66` tệp), `overlay\lib\l10n\app_*.arb` (`67` tệp).
- **VPN & DNS:** `overlay\lib\yomihub\vpn\vpn_screen.dart:287-371` (Tor Snowflake/obfs4/meek, Cloudflare WARP, OpenVPN, WireGuard, proxy riêng, DoH, phạm vi từng tiện ích/toàn ứng dụng), `dns_section.dart`.
- **Sao lưu & đồng bộ đám mây:** `overlay\lib\yomihub\cloud\cloud_backup_service.dart:210,542,610,702,791,901,1034` (Google Drive đăng nhập Google & Client ID riêng, OneDrive, Dropbox, WebDAV, Rclone, MediaFire, Telegram Bot), `yomi_backup_extras.dart` (chọn mục sao lưu).
- **Trình duyệt tích hợp & Savior:** `overlay\lib\yomihub\browser\browser_screen.dart:116`, `adblock.dart`, `anti_fingerprint.dart`, `overlay\lib\yomihub\savior\savior.dart:38,58,135` (quét m3u8/mp4).
- **GIF Viewer:** `overlay\lib\yomihub\gif\gif_viewer_screen.dart:13,63,109,258` (GIF / WebP / APNG).
- **Tiện ích khác:** `overlay\lib\yomihub\health\health_connect_screen.dart:8,207` (Health Connect & 20-20-20), `overlay\lib\yomihub\trackers\yomi_trackers.dart:12-509` (AniList, MAL, Trakt, MangaUpdates, Shikimori, Bangumi…), `overlay\lib\yomihub\share\share_screen.dart:17,155,252` (AirDrop & Quicksharing), `overlay\lib\yomihub\speedtest\speedtest_screen.dart:11`, `overlay\lib\yomihub\qr\qr_screen.dart:30`.

XONG 10:04
