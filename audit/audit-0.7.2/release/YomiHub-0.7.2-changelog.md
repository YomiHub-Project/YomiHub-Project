# Nhật ký thay đổi YomiHub 0.7.2 / YomiHub 0.7.2 Changelog

Phiên bản mục tiêu: **0.7.2** (mã dựng cơ sở `0.7.2+10066`)

---

## Tiếng Việt

### Tính năng mới

1. **Nút Thông báo tập trung (Quả chuông) & Hết thông báo che nội dung:**
   - Thêm nút **Thông báo** (biểu tượng quả chuông có huy hiệu đếm số chưa đọc) nằm ngay **dưới nút Thư viện** trên thanh điều hướng dọc (Desktop/Windows/Tablet/TV) và ngay **sau nút Thư viện** trên thanh điều hướng dưới di động (`YhNoticeBell`, `YhNotificationsScreen`, tuyến `/notifications`).
   - Toàn bộ thông báo trong ứng dụng (`botToast`, `yhToastText`, `yhShowNotification`, và `SnackBar` qua `YhScaffoldMessenger`) được gom về `YhNotificationCenter` (lưu Hive tối đa 300 mục / 7 ngày, gộp mục trùng trong 30 giây thành `×n`, lọc Tất cả / Lỗi / Cảnh báo / Thông tin, che thông tin nhạy cảm, giữ nút hành động gốc), chấm dứt tình trạng thông báo hiện đè lên phim hay nội dung đang đọc.
   - Thanh chờ tiến trình (`BotToast.showLoading`) vẫn giữ nguyên để hiển thị trạng thái đang xử lý.

2. **Bố cục mới "Mẫu Thư Viện" & "Mẫu Extension" (Mặc định + Công tắc giao diện):**
   - Áp dụng mặc định cho cả **3 kiểu giao diện** (*YomiHub Old Version*, *Shiori (0.9.95)*, *YomiHub New Version*) kèm công tắc **`Bố cục Thư viện & Tiện ích theo mẫu mới`** trong *Cài đặt › Giao diện* (`YhTemplateLayoutTile`) để chuyển lại bố cục cũ bất cứ lúc nào:
     - **Mẫu Thư Viện** (`YhLibraryTemplateHeader`): thanh *Bộ lọc* → hàng ngang *Lịch sử* (chỉ hiển thị bộ thuộc đúng loại thư viện đó: Truyện chỉ truyện, Phim chỉ phim, Tiểu thuyết chỉ tiểu thuyết) + nút `"Xem thêm →"` (mở màn Lịch sử đúng tab) → đường kẻ phân cách → hàng *Danh mục* dạng thẻ cuộn ngang bo tròn → lưới bìa của danh mục đang chọn.
     - **Mẫu Extension** (`YhSourceOverviewScreen`, tuyến `mangaHome` vs `mangaHomeFull`): thanh *Bộ lọc* (mở thẳng bảng lọc) → hàng ngang *Phổ Biến* + `"Xem thêm →"` → hàng ngang *Mới Nhất* + `"Xem thêm →"` (tự ẩn hàng *Mới Nhất* nếu tiện ích không hỗ trợ). Hỗ trợ điều hướng D-pad trên TV.

3. **Logo mới (Phương án A):**
   - Sinh lại toàn bộ **96 tệp** biểu tượng ứng dụng từ huy hiệu tròn gốc (`make_icons_072.py`):
     - **Android 8+ adaptive:** nền gradient theo màu logo (`launcher_background`) + lớp foreground huy hiệu không còn tấm trắng bo góc (`68%` khung để vừa khít vùng hiển thị 72/108 dp) + `launcher_monochrome`.
     - **Android 6/7 legacy, Splash, Android TV banner, Tizen (`117×117`), `app_icons`, README:** huy hiệu chiếm **92%** khung trên nền trong suốt.
     - **Windows:** `app_icon.ico` đủ 10 cỡ (`16`–`256`, cỡ nhỏ `≤ 48` chiếm 94%) và trọn bộ ảnh gói AppX (`Square44x44` 95–96%, `Square71x71` 92%, `Square150x150`/`Square310x310` 76%, `Wide310x150`/`SplashScreen` 80% chiều cao).

### Sửa lỗi (Việc tồn 0.7.1, Issue #3 & Nhật ký 12–14/12)

4. **Khắc phục các việc tồn từ 0.7.1 trên trình phát:**
   - **Tự thử lại lần mở phim đầu qua proxy cục bộ:** khi `mpv` gặp lỗi mở URL proxy nội bộ (`127.0.0.1/yh_hls`, `/yh_seg`, `/yh_h2`), trình phát tự thử lại 1 lần sau `1,2 s` (`_yhRetryLocalProxyOnce`). Khi đã thử hết máy chủ hoặc thất bại hoàn toàn, `YhPlayerOpenState.failed` ẩn vòng quay đệm và hiện khung `YhPlayerOpenFailedView` với nút **Thử lại** / **Đổi máy chủ**.
   - **Video MP4/WebM trực tiếp qua DNS-over-HTTPS:** bổ sung `YomiPlayerNet.viaDohIfBlocked` để chuyển hướng các luồng phát trực tiếp (không phải HLS) trên tên miền bị DNS nhà mạng chặn qua `/yh_seg` dùng IP DoH và chuyển tiếp HTTP `Range`.

5. **Xử lý Issue #3 (8 hạng mục):**
   - **#1 (`RangeError -1` danh sách chương), #3 (Shorts `ref` sau unmount), #5 (`yomihub_bridge` Windows):** đã kiểm tra lại mã nguồn; các cơ chế chặn (`computeChapterListJumpOffset` clamp, `_cachedProxy`, `yomihub_bin\bridge`) đã có sẵn và hoạt động ổn định.
   - **#2 (Lỗi `Null check` / `TypeError` tại `/mangaHome`):** khi Android khôi phục màn hình sau khi đóng tiến trình và làm mất `extra` của route, `router.dart` bắt thêm `TypeError` ở cả 3 nhánh dựng trang, ghi 1 dòng log và hiển thị màn quay lại an toàn.
   - **#4 (Luồng `data:application/x-mpegURL;base64,...`):** mở rộng hỗ trợ giải mã tệp tạm `.m3u8` và dọn tệp tạm cho cả **Mini Player** (`YomiMiniPlayer`), **Short Video** (`YomiShorts`), **Booru Video** (`BooruViewer`), và **Tải xuống** (`M3u8Downloader`, `download_provider`).
   - **#6 (Kho Suwayomi `Invalid repository index` lặp):** gộp cảnh báo kho sai định dạng về tối đa 1 dòng tóm tắt mỗi phiên (`YomiDeadRepos`), tránh đếm trùng hoặc tải lại dự phòng lặp.
   - **#7 (Luồng chỉ nhận HTTP/2 báo `403` với HTTP/1.1):** bổ sung cầu chuyển tiếp cục bộ HTTP/1.1 → HTTP/2 `/yh_h2` (`YomiHttp2Proxy`, định tuyến tại `m_client.dart`).
   - **#8 ("Cập nhật tất cả" bỏ sót tiện ích khi hết giờ):** bổ sung `YomiExtensionUpdateAll` tự thử lại tối đa 2 lần (giãn cách `2s` / `4s`) với mục bị `TimeoutException`, không làm gián đoạn các tiện ích còn lại và báo tổng số thành công/thất bại.

6. **Sửa các lỗi từ nhật ký hoạt động 12–14/12 (Nhóm L1–L6):**
   - **L1 (Khựng luồng UI ở `/animePlayerView` & sao lưu):** chuyển các thao tác đọc/lưu phụ trong sao lưu & trình phát sang bất đồng bộ (`persistPositionAsync`, `YomiBackupExtras`, `backup.dart`, `file_scanner.dart`, repository async), đồng thời giữ nguyên đường ghi đồng bộ khi `save: true` để bảo toàn tính năng xem tiếp.
   - **L2 (Khung đầu Thư viện chậm):** tính toán thống kê huy hiệu thư viện trên isolate/bất đồng bộ (`LibraryChapterStats.buildAsync`, `library_badge_stats.dart`, `library_filter_provider.dart`).
   - **L3 (Ghi nhầm thiếu bộ nhớ khi RAM còn lớn):** điều chỉnh `MainActivity.kt` (`onTrimMemory`) và `YomiPerf` (`perf_watchdog.dart`) chỉ báo thiếu bộ nhớ ở mức nghiêm trọng (`RUNNING_LOW`/`CRITICAL`/`COMPLETE`), còn `UI_HIDDEN`/`BACKGROUND`/`MODERATE` chỉ dọn nhẹ cache ảnh.
   - **L4 (Kho chết 404 lặp mỗi lần mở app):** gom mọi kho hỏng trong phiên thành 1 dòng tóm tắt (`YomiDeadRepos.logGoneSummaryOnce`) và loại bỏ nguồn hỏng cũ khỏi danh sách gợi ý/tự động (`extensions_repo_screen.dart`, `repo_discovery.dart`).
   - **L5 (Cảnh báo lặp tiện ích vBook mã hóa):** lưu trạng thái đã báo theo `(kho, tên, phiên bản)` để chỉ cảnh báo 1 lần (`VBookBridge.markEncrypted`, `fetch_sources_list.dart`).
   - **L6 (Spam log lỗi 404 icon tiện ích):** nhận diện lỗi tải icon trang trí (`isCosmeticIconFailure` trong `cached_network.dart`) để bỏ qua ghi log lặp.

7. **Rà soát mã 0.7.2 & sửa thêm:**
   - Thanh điều hướng dưới/thanh dọc không còn biến mất khi mở **Thông báo** trong giao diện Cũ/Shiori; chỉ số mục điều hướng luôn khớp (không còn chọn nhầm mục hay lỗi khi bật Shiori).
   - Hàng **Lịch sử** trong Mẫu Thư Viện đọc dữ liệu bất đồng bộ (không khựng khi chuyển tab), trên TV tự cuộn theo D-pad.
   - Trung tâm thông báo: không mất thông báo cũ khi mở app, nút hành động chỉ đánh dấu đúng thông báo đó đã đọc.
   - Mở bộ lọc của Mẫu Extension ổn định hơn; cầu `/yh_h2` viết lại playlist theo địa chỉ sau chuyển hướng; nhận diện `.m3u8` theo đường dẫn (không nhầm với tham số).
   - **Hộp danh sách chương trong trình đọc** hiển thị đúng đánh dấu/đã đọc vừa đổi trong cùng phiên, và bấm đánh dấu trong hộp không còn ghi đè trang đang đọc cũ (việc tồn 0.7.1).
   - Kho tiện ích sai định dạng và kho chết dùng chung 1 dòng tóm tắt mỗi phiên.

8. **Ngôn ngữ:** 26 chuỗi mới được dịch đủ cho 65 ngôn ngữ (66/66 tệp).

### Nền tảng & Đóng gói

- **Android 7.0+:** 3 APK tách ABI (`arm64-v8a`, `armeabi-v7a`, `x86_64`), mã `versionCode` cơ sở `10066` (`12066`, `11066`, `14066`).
- **Android 6.0:** 3 APK riêng `android6-*` (`12066`, `11066`, `14066`).
- **YumiHub Android TV:** 3 APK chỉ gồm Phim & Điện ảnh (ẩn Truyện tranh, Tiểu thuyết, Google Play Books, Booru, Tủ Sách Cá Nhân).
- **Samsung TV Tizen (2017+ / Tizen 3.0+):** gói `.wgt` thuần ES5 nâng lên `0.7.2` (`check_es5.mjs` đạt 12/12 tệp), đồng bộ nút Thông báo dưới Thư viện, bố cục Mẫu Thư Viện / Mẫu Extension kèm công tắc Cũ/Mới và icon `117×117` Phương án A.
- **Windows 10/11:** phát hành 3 gói x64 (`Setup.exe`, portable `.zip`, `.appxbundle` kèm `YomiHub-RootCA.cer` và `Install-YomiHub.bat/.ps1`) + thử nghiệm khả năng tương thích Windows 11 ARM64 (chạy gói x64 qua giả lập). **Không hỗ trợ** Windows 7/8/8.1, Windows x86 (32-bit) và Windows ARM32 (Flutter không hỗ trợ).

### Đã biết

- **Windows ARM64:** chưa có bản dựng nhị phân ARM64 gốc cho Flutter/Isar/libmpv/JRE; trên Windows 11 ARM64 chạy gói x64 qua lớp mô phỏng x64 của hệ điều hành.
- **Gói `.appxbundle` trên Windows:** bắt buộc chạy `Install-YomiHub.bat` với quyền Quản trị viên (Administrator) để cài chứng chỉ gốc `YomiHub-RootCA.cer` trước khi cài đặt.
- **Samsung TV `.wgt`:** bản xem trước phát hành chỉ cài được trên TV có DUID nằm trong chứng chỉ ký gói; TV khác cần tự ký lại từ mã nguồn `tizen/`.

---

## English

### What’s New

1. **Central Notification Bell & End of Playback-Blocking Toasts:**
   - Added a **Notifications** bell destination (`YhNoticeBell`, `YhNotificationsScreen`, route `/notifications`) placed **right below Library** on the vertical navigation rail (Desktop/Windows/Tablet/TV) and **right after Library** on mobile bottom navigation.
   - Consolidated in-app notices (`botToast`, `yhToastText`, `yhShowNotification`, and `SnackBar` via `YhScaffoldMessenger`) into `YhNotificationCenter` (Hive-backed up to 300 items / 7 days, 30s deduplication with `×n` counter, All/Error/Warning/Info filters, sensitive-data redaction, original action dispatch), preventing toasts from covering videos or reading content.
   - Progress loading indicators (`BotToast.showLoading`) remain visible for active tasks.

2. **New "Library Template" & "Extension Template" Layouts (Default + Appearance Toggle):**
   - Enabled by default across all **3 UI styles** (*YomiHub Old Version*, *Shiori (0.9.95)*, *YomiHub New Version*) with a **`Bố cục Thư viện & Tiện ích theo mẫu mới`** switch in *Settings › Appearance* (`YhTemplateLayoutTile`) to revert to the classic layout anytime:
     - **Library Template** (`YhLibraryTemplateHeader`): *Filter* bar → horizontal *History* row (scoped strictly to each library type: Comic, Film, or Novel) + `"See more →"` (opens History on the matching tab) → divider → scrollable rounded *Category* pills → selected category cover grid.
     - **Extension Template** (`YhSourceOverviewScreen`, `mangaHome` vs `mangaHomeFull`): *Filter* bar → horizontal *Popular* row + `"See more →"` → horizontal *Latest* row + `"See more →"` (omits *Latest* when unsupported by the source). Full TV D-pad support.

3. **New App Logo (Option A):**
   - Regenerated all **96 icon/splash/banner assets** from the circular badge (`make_icons_072.py`):
     - **Android 8+ adaptive:** logo-matched gradient background (`launcher_background`), borderless badge foreground (`68%` inside 108 dp for 72 dp safe zone), and `launcher_monochrome`.
     - **Android 6/7 legacy, Splash, Android TV banner, Tizen (`117×117`), `app_icons`, README:** `92%` circular badge fill on a transparent background.
     - **Windows:** 10-size `app_icon.ico` (`16`–`256`) and complete AppX asset set (`Square44x44`, `Square71x71`, `Square150x150`/`310x310`, `Wide310x150`/`SplashScreen`).

### Bug Fixes (0.7.1 Carry-overs, Issue #3 & Dec 12–14 Activity Logs)

4. **0.7.1 Player Carry-over Fixes:**
   - **Auto-retry first local-proxy stream open:** when `mpv` fails opening a local proxy URL (`127.0.0.1/yh_hls`, `/yh_seg`, `/yh_h2`), the player automatically retries once after `1.2 s` (`_yhRetryLocalProxyOnce`). If all servers fail, `YhPlayerOpenState.failed` hides the loading spinner and shows `YhPlayerOpenFailedView` (*Retry* / *Switch server*).
   - **Direct MP4/WebM over DNS-over-HTTPS:** `YomiPlayerNet.viaDohIfBlocked` routes non-HLS direct video URLs on ISP DNS-blocked domains through `/yh_seg` using DoH-resolved IPs with HTTP `Range` forwarding.

5. **Issue #3 (8 Items):**
   - **#1 (`RangeError -1` chapter list), #3 (Shorts `ref` after dispose), #5 (`yomihub_bridge` on Windows):** audited against code; existing guards (`computeChapterListJumpOffset` clamp, `_cachedProxy`, `yomihub_bin\bridge`) verified intact.
   - **#2 (`Null check` / `TypeError` on `/mangaHome`):** caught `TypeError` in all 3 route builders in `router.dart` when Android restores a killed process without route `extra`, showing a safe fallback screen + single log line.
   - **#4 (`data:application/x-mpegURL;base64,...` streams):** extended temp `.m3u8` materialization and cleanup to **Mini Player** (`YomiMiniPlayer`), **Short Video** (`YomiShorts`), **Booru Video** (`BooruViewer`), and **Downloads** (`M3u8Downloader`, `download_provider`).
   - **#6 (Repeated Suwayomi `Invalid repository index`):** collapsed invalid repo logs to at most 1 summary line per session (`YomiDeadRepos`) without double-counting or duplicate fallback fetches.
   - **#7 (HTTP/2-only streams returning `403` to HTTP/1.1):** added local HTTP/1.1 → HTTP/2 bridge `/yh_h2` (`YomiHttp2Proxy`, wired in `m_client.dart`).
   - **#8 ("Update all" skipping timed-out extensions):** added `YomiExtensionUpdateAll` with up to 2 timeout retries (`2s` / `4s` backoff), continuing remaining extensions and reporting final succeeded/failed counts.

6. **Dec 12–14 Log Fixes (L1–L6):**
   - **L1 (UI thread stalls in `/animePlayerView` & backup):** moved auxiliary player/backup persistence off the UI thread (`persistPositionAsync`, `YomiBackupExtras`, `backup.dart`, `file_scanner.dart`, async repositories) while preserving synchronous `save: true` writes for resume accuracy.
   - **L2 (Slow initial Library/Browse frames):** moved library badge statistics off the UI critical path (`LibraryChapterStats.buildAsync`, `library_badge_stats.dart`, `library_filter_provider.dart`).
   - **L3 (False low-memory reports on high-RAM devices):** updated `MainActivity.kt` (`onTrimMemory`) and `YomiPerf` (`perf_watchdog.dart`) so non-critical trims (`UI_HIDDEN`/`BACKGROUND`/`MODERATE`) trim image caches quietly instead of logging low-memory errors.
   - **L4 (Repeated 404 dead-repo logs on startup):** collapsed session dead-repo warnings into a single summary (`YomiDeadRepos.logGoneSummaryOnce`) and pruned dead default repos (`extensions_repo_screen.dart`, `repo_discovery.dart`).
   - **L5 (Repeated encrypted vBook warnings):** persisted encrypted status per `(repo, name, version)` to warn only once (`VBookBridge.markEncrypted`, `fetch_sources_list.dart`).
   - **L6 (Cosmetic extension icon 404 log spam):** suppressed repeated INFO logs for cosmetic icon load failures (`isCosmeticIconFailure` in `cached_network.dart`).

7. **0.7.2 Code Review Follow-ups:**
   - Bottom bar / navigation rail no longer disappears on **Notifications** in Classic/Shiori styles; navigation indices always stay aligned.
   - The Library Template **History** row loads asynchronously (no stutter on tab switches) and follows D-pad focus on TV.
   - Notification center keeps older notices on startup; an action button marks only that notice as read.
   - More reliable Extension Template filter opening; `/yh_h2` rewrites playlists against the post-redirect URL; `.m3u8` detection uses the path, not the query.
   - **Reader chapter list dialog** now shows bookmark/read changes made in the same session, and bookmarking from the dialog no longer overwrites a newer reading position (0.7.1 carry-over).
   - Invalid-format and dead repositories share one summary log line per session.

8. **Languages:** all 26 new strings translated for 65 languages (66/66 files).

### Platforms & Packaging

- **Android 7.0+:** 3 split-ABI APKs (`arm64-v8a`, `armeabi-v7a`, `x86_64`), base `versionCode` `10066` (`12066`, `11066`, `14066`).
- **Android 6.0:** 3 dedicated `android6-*` APKs (`12066`, `11066`, `14066`).
- **YumiHub Android TV:** 3 Film & Anime-only APKs (Comics, Novels, Google Play Books, Booru, Personal Bookshelf removed).
- **Samsung TV Tizen (2017+ / Tizen 3.0+):** pure-ES5 `.wgt` updated to `0.7.2` (`check_es5.mjs` 12/12 passed), Notification bell below Library, Library/Extension template layouts + toggle, and `117×117` Option A icon.
- **Windows 10/11:** x64 `Setup.exe`, portable `.zip`, `.appxbundle` (+ `YomiHub-RootCA.cer` & `Install-YomiHub.bat/.ps1`), plus Windows 11 ARM64 x64-emulation testing/limitation notes. **Windows 7/8/8.1, 32-bit x86, and ARM32 are unsupported** (Flutter does not support them).

### Known Issues

- **Windows ARM64:** no native ARM64 binaries are available for Flutter/Isar/`libmpv`/JRE; runs x64 builds under Windows 11 ARM64 emulation. Windows 7/8/8.1, 32-bit x86, and ARM32 are unsupported.
- **Windows `.appxbundle` installation:** requires running `Install-YomiHub.bat` as Administrator to trust `YomiHub-RootCA.cer`.
- **Samsung TV `.wgt`:** preview builds only install on TVs whose DUID is included in the signing certificate; other TVs must re-sign `tizen/`.
