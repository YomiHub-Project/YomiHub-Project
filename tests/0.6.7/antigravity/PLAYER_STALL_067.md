# Phân tích trình phát khựng 3,8–4,2 giây — YomiHub 0.6.7 (Phần F2)

- **Ngày phân tích:** 26/11/2026
- **Nguồn nhật ký:** `audit/audit-0.6.7/input/logs_17.txt` (1.117 dòng; các sự kiện `/animePlayerView` và `[Trình phát]` xuất hiện trên bản `0.6.4 (2057)` và `0.6.5 (2058)`, thiết bị `Xiaomi 25069PTEBG, Android 16 (SDK 36)`).
- **Trạng thái mã nguồn:** Chỉ đọc (KHÔNG sửa `overlay/`). Các bản vá đề xuất lưu dạng unified diff trong `audit/audit-0.6.7/antigravity/patches_067_r3/*.diff` và đã kiểm chứng sạch bằng `git apply --check`.

---

## 1. Bằng chứng nhật ký từ `logs_17.txt`

Nhật ký ghi nhận 3 nhóm triệu chứng rõ rệt tại `/animePlayerView`: **(A) treo luồng UI 3,0–4,2 giây**, **(B) khung hình dựng (build) chậm 577–1.542 ms**, và **(C) khung hình vẽ (raster) chậm 881–932 ms**, xen kẽ các lỗi mạng `ffurl_read` / `ffurl_write` / `Failed to open`.

### 1.1. Các mốc treo luồng UI (`3.0s`, `3.8s`, `4.2s`) trên `/animePlayerView`
Đo bằng watchdog 500 ms monotonic (`YomiPerf._beat` tại `overlay/lib/yomihub/perf/perf_watchdog.dart:87-107`):

- Mốc **3,0 giây** (0.6.4, ngay sau khi rời `/AnimeLibrary` vào trình phát):
  - `logs_17.txt:335`: `[23/11/2026 09:33:45][INFO][YH 0.6.4 (2057) • Xiaomi 25069PTEBG, Android 16 (SDK 36)] [Hiệu năng] Khung hình chậm: dựng 735ms, vẽ 86ms • màn hình: /AnimeLibrary`
  - `logs_17.txt:341`: `[23/11/2026 09:34:25][WARNING][YH 0.6.4 (2057) • Xiaomi 25069PTEBG, Android 16 (SDK 36)] [Hiệu năng] Giao diện bị treo 3.0 giây (luồng UI bị chặn) • màn hình: /animePlayerView`

- Mốc **3,8 giây** (0.6.5, ~23 giây sau `/AnimeLibrary`, trước khi sao lưu tự động 30,4 MB hoàn tất lúc `12:29:16` ở `logs_17.txt:952`):
  - `logs_17.txt:945`: `[25/11/2026 12:28:05][INFO][YH 0.6.5 (2058) • Xiaomi 25069PTEBG, Android 16 (SDK 36)] [Hiệu năng] Khung hình chậm: dựng 1260ms, vẽ 152ms • màn hình: /AnimeLibrary`
  - `logs_17.txt:947`: `[25/11/2026 12:28:28][WARNING][YH 0.6.5 (2058) • Xiaomi 25069PTEBG, Android 16 (SDK 36)] [Hiệu năng] Giao diện bị treo 3.8 giây (luồng UI bị chặn) • màn hình: /animePlayerView`

- Mốc **932 ms vẽ + treo 4,2 giây** (0.6.5, xảy ra giữa phiên xem 19 phút sau, cách nhau 10 giây):
  - `logs_17.txt:954`: `[25/11/2026 12:47:26][INFO][YH 0.6.5 (2058) • Xiaomi 25069PTEBG, Android 16 (SDK 36)] [Hiệu năng] Khung hình chậm: dựng 1ms, vẽ 932ms • màn hình: /animePlayerView`
  - `logs_17.txt:955`: `[25/11/2026 12:47:36][WARNING][YH 0.6.5 (2058) • Xiaomi 25069PTEBG, Android 16 (SDK 36)] [Hiệu năng] Giao diện bị treo 4.2 giây (luồng UI bị chặn) • màn hình: /animePlayerView`

### 1.2. Khung hình dựng chậm sau khi tiếp tục phát tại 530s và khi lỗi mạng/đổi tập
- Dựng **1.542 ms** đúng 1 giây sau khi tiếp tục xem tại `530s` thành công:
  - `logs_17.txt:1019`: `[25/11/2026 22:22:39][INFO][YH 0.6.5 (2058) • Xiaomi 25069PTEBG, Android 16 (SDK 36)] [Trình phát] Đã tiếp tục xem video tại 530s thành công`
  - `logs_17.txt:1020`: `[25/11/2026 22:22:40][INFO][YH 0.6.5 (2058) • Xiaomi 25069PTEBG, Android 16 (SDK 36)] [Hiệu năng] Khung hình chậm: dựng 1542ms, vẽ 82ms • màn hình: /animePlayerView`

- Chuỗi lỗi `ffurl_read` / `ffurl_write` / DNS trên Tập 3 (kèm sự kiện thiếu RAM 11.1 GB):
  - `logs_17.txt:1023`: `[25/11/2026 22:25:03][ERROR][YH 0.6.5 (2058) • Xiaomi 25069PTEBG, Android 16 (SDK 36)] [Trình phát] Lỗi video không tải được – tập "Tập 3": tcp: ffurl_read returned 0xffffff92`
  - `logs_17.txt:1024`: `[25/11/2026 22:33:24][ERROR][YH 0.6.5 (2058) • Xiaomi 25069PTEBG, Android 16 (SDK 36)] [Trình phát] Lỗi video không tải được – tập "Tập 3": tcp: ffurl_write returned 0xffffff99`
  - `logs_17.txt:1026`: `[25/11/2026 22:33:54][ERROR][YH 0.6.5 (2058) • Xiaomi 25069PTEBG, Android 16 (SDK 36)] [Trình phát] Lỗi video không tải được – tập "Tập 3": tcp: Failed to resolve hostname cdn7.nonprofitimgs.asia: No address associated with hostname`

- Lỗi `Failed to open` trên Tập 4 và các khung hình chậm kế tiếp (`dựng 577ms`, `dựng 724ms`, `vẽ 881ms`):
  - `logs_17.txt:1028`: `[25/11/2026 22:41:48][ERROR][YH 0.6.5 (2058) • Xiaomi 25069PTEBG, Android 16 (SDK 36)] [Trình phát] Lỗi video không tải được – tập "Tập 4": Failed to open https://pl.vlogphim.net/file/343c97d2f475e6ca9bedd32617cf520e?expires=1795626000&signature=c0b0222df0e02d2f87a495d700fd34515fb4527c88c1d621d7e497c492f50c93.`
  - `logs_17.txt:1030`: `[25/11/2026 22:42:00][INFO][YH 0.6.5 (2058) • Xiaomi 25069PTEBG, Android 16 (SDK 36)] [Hiệu năng] Khung hình chậm: dựng 577ms, vẽ 184ms • màn hình: /animePlayerView`
  - `logs_17.txt:1034`: `[25/11/2026 23:09:27][INFO][YH 0.6.5 (2058) • Xiaomi 25069PTEBG, Android 16 (SDK 36)] [Hiệu năng] Khung hình chậm: dựng 0ms, vẽ 881ms • màn hình: /animePlayerView`

*(Lưu ý phụ: ở `logs_17.txt:1032` cũng có thêm `Khung hình chậm: dựng 724ms, vẽ 74ms • màn hình: /animePlayerView`; đồng thời tại `logs_17.txt:1025` có `[Hiệu năng] Hệ thống báo thiếu bộ nhớ (RAM máy 11.1 GB) – đã giải phóng: đã dọn bộ nhớ Java (GC), không còn bộ đệm nào khác` ngay cùng giây với `ffurl_write`.)*

---

## 2. Xếp hạng giả thuyết nguyên nhân gốc (theo mức độ ảnh hưởng & độ tin cậy)

| Hạng | Nguyên nhân gốc | Mức độ ảnh hưởng | Độ tin cậy | Triệu chứng log khớp trực tiếp |
|---|---|---|---|---|
| **1** | Gọi FFI `libmpv` **đồng bộ trên UI isolate** (`getProperty('seekable')` tối đa 12 lần sau `open()`, `setProperty`, `mpv_terminate_destroy`, `mpv_initialize`, `queryDecoders`) | **Rất cao** | **Rất cao** | Treo luồng UI **3.0s / 3.8s / 4.2s** (`logs_17.txt:341, 947, 955`) khi `mpv` đang giữ lock lúc mở/tải/đóng mạng (`network-timeout=5s`) |
| **2** | Dựng lại UI điều khiển di động tính `getChapterListForReading()` (`IsarLinks.toList()` + RegExp) **4 lần mỗi `setState`** | **Cao** | **Rất cao** | Khung hình dựng chậm **1.542 ms** (`1020` ngay sau resume `1019`), **577–724 ms** (`1030, 1032`) khi `buffering`/controls rebuild |
| **3** | Ghi `subfont.ttf` **6,24 MB** mỗi lần mở player + lưu tiến độ 3 giây/lần bắn **3 giao dịch Isar** (kèm tranh chấp `dbWriteQueue` với auto-backup) + `writeAsBytesSync` | **Trung bình – Cao** | **Cao** | Treo **3.8s** (`947`) ngay trước auto-backup 30,4 MB (`952`) + giật lúc mở/thoát/lỗi |
| **4** | Chuỗi `await _player.stop()` thừa trước `_openMedia` (`_player.open` đã tự gọi `stop`) phát 14 sự kiện reset + không `await` khi đổi quality TV | **Trung bình** | **Cao** | Khựng & tháo/gắn lại `Texture` khi đổi máy chủ / chất lượng hoặc sau `Failed to open` |
| **5** | Áp lực GPU Raster (`ImageReader`/Impeller Android 16, `AnimatedOpacity` + gradient + shadow phụ đề, `trimMemory` khi `onTrimMemory`) | **Trung bình** | **Trung bình – Cao** | Khung hình vẽ chậm **881–932 ms** (`954, 1034`) khi `dựng = 0–1 ms` |
| **6** | Tác nhân phụ: HLS ad-filter (`chunk_proxy.dart`) & `AppLogger` flush | **Thấp** | **Cao** | An toàn nhờ timeout 25s + redirect `302` (`chunk_proxy.dart:339-375`) và microtask queue (`logger.dart:284-300`); không phải nguyên nhân chính của mốc 3,8–4,2s |

---

## 3. Phân tích chi tiết từng nguyên nhân & vị trí mã nguồn

### Hạng 1 — Gọi FFI `libmpv` đồng bộ trên Flutter UI isolate (nguyên nhân chính của mốc treo 3,0–4,2s)

1. **`_querySeekable()` gọi `mpv_get_property_string` đồng bộ tối đa 12 lần ngay khi stream đang mở:**
   - Tại `overlay/lib/modules/anime/anime_player_view.dart:1474-1483`, `_querySeekable()` gọi `p.getProperty('seekable')`.
   - Trong `media_kit` (`real.dart:1252-1276`), `NativePlayer.getProperty()` gọi **trực tiếp `mpv.mpv_get_property_string(ctx, name.cast())` trên UI isolate** (không dùng bất đồng bộ).
   - Tại `overlay/lib/modules/anime/anime_player_view.dart:1488-1525` (`_yhCoordinateResume`), được gọi từ `_openMedia` (`1635`), `durationStream` (`531`), và `playingStream` (`1650`), hàm này gọi `_querySeekable()` **1 lần trước vòng lặp (`1503`), tối đa 10 lần trong vòng lặp 500 ms (`1507-1520`), và 1 lần sau vòng lặp (`1524`)**.
   - Đúng lúc `open()` vừa gửi `loadlist`/`playlist-pos`, thread lõi của `libmpv` đang thực hiện `avformat_open_input` / bắt tay TCP/TLS / đọc manifest HLS / `ffurl_read` (với `network-timeout = 5` trong `real.dart:2397`) hoặc đang xử lý `seek` (`hr-seek=yes` tại `real.dart:2405`). Khi `libmpv` giữ lock lõi, `mpv_get_property_string` **chặn cứng UI isolate** cho tới khi I/O hoặc timeout 5s nhả lock — tạo các cú treo 3,0–4,2 giây (nằm ngay dưới ngưỡng `network-timeout = 5s`).
   - Đáng chú ý, chính dự án đã ghi chú trong `overlay/lib/modules/anime/utils/mpv_track_snapshot.dart:6-7`: *"Never queries the mpv core synchronously from the Flutter isolate"* và đã chuyển `aid`, `sid`, `alang`, `current-tracks/*` sang `observeProperties`, nhưng **`'seekable'` lại bị bỏ sót**.

2. **`setProperty` & `mpv_set_property` đồng bộ trong `anime_player_view.dart` và `player_net.dart`:**
   - Trong `media_kit` (`real.dart:1220-1243`), `NativePlayer.setProperty()` cũng gọi **đồng bộ** `mpv.mpv_set_property_string(ctx, ...)`, khác với `_setPropertyDouble`/`_setPropertyString` nội bộ (vốn dùng `mpv_set_property_async` khi `async = true`, `real.dart:2553-2568`).
   - Các điểm gọi trực tiếp trên UI isolate:
     - `overlay/lib/yomihub/player/player_net.dart:58` (`YomiPlayerNet.apply`: `setProperty('http-proxy', proxy)` ngay trước `_player.open`, tức mỗi lần mở tập hoặc đổi server).
     - `overlay/lib/modules/anime/anime_player_view.dart:2316-2323` (`_loadAndroidFont`: 2 lần `setProperty` cho `sub-fonts-dir` và `sub-font`).
     - `overlay/lib/modules/anime/anime_player_view.dart:1231` (`initState`: `setProperty('user-data/current-anime/intro-length', ...)`).
     - `overlay/lib/modules/anime/anime_player_view.dart:1691` (`_yhVideoWatchdog`: `setProperty('hwdec', next)`).
     - `overlay/lib/modules/anime/anime_player_view.dart:344-388` (`_applySubtitleSettingsToMpv`), `1154`/`1176` (`mpv.mpv_set_property`), `645..856` (`_handleMpvNodeEvents`).
     - `overlay/lib/modules/anime/widgets/tv_player_settings_panel.dart:265` (`_native.setProperty('hwdec', ...)`).

3. **Các điểm đồng bộ thuộc bản thân gói `media_kit` (nằm ngoài `overlay/`, ở `pub-cache`):**
   - `NativePlayer.dispose` (`real.dart:105-107`): hẹn `Future.delayed(const Duration(seconds: 5), () => mpv.mpv_terminate_destroy(ctx))` **trên UI isolate**. Nếu người dùng thoát tập vừa gặp lỗi `ffurl_read`/`Failed to open` (hoặc chuyển tập liên tục qua `pushToNewEpisode`), 5 giây sau `mpv_terminate_destroy` có thể chặn UI isolate khi join thread ffmpeg/demuxer (khớp mốc `logs_17.txt:947` 23s sau `/AnimeLibrary` khi đóng/mở lại player, và `955`).
   - `InitializerNativeCallable.create` (`initializer_native_callable.dart:41-49`): chạy `mpv_create()` + `mpv_initialize()` đồng bộ trên UI isolate khi `AnimeStreamPage` khởi tạo `_player` (`anime_player_view.dart:394`).
   - `queryDecoders(handle)` (`query_decoders.dart:31`): gọi `mpv_get_property('decoder-list')` đồng bộ một lần ở `AndroidVideoController.create` (`android_video_controller/real.dart:163`).

---

### Hạng 2 — `mobilePrimaryButtonBar` tính lại `getChapterListForReading()` 4 lần mỗi `setState` (nguyên nhân chính của khung dựng 1.542 ms)

1. Tại `overlay/lib/modules/anime/widgets/mobile.dart:1113-1123`:
   ```dart
   bool hasPrevEpisode =
       streamController.getEpisodeIndex().$1 + 1 !=
       streamController.getEpisodesLength(streamController.getEpisodeIndex().$2);
   bool hasNextEpisode = streamController.getEpisodeIndex().$1 != 0;
   ```
   Mỗi lần `MobileControllerWidget.build()` chạy (`mobile.dart:616`, khi `mount == true` và chưa khóa màn hình), nó gọi `getEpisodeIndex()` **3 lần** + `getEpisodesLength()` **1 lần**.
2. Theo chuỗi gọi:
   - `AnimeStreamController.getEpisodeIndex()` / `getEpisodesLength()` (`overlay/lib/modules/anime/providers/anime_player_controller_provider.dart:48, 56`)
   - → `ChapterControllerMixin._chapterIndexWithOffset()` / `getChaptersLength()` (`overlay/lib/modules/manga/reader/mixins/chapter_controller_mixin.dart:55-92`)
   - → `MangaExtensions.getChapterListForReading()` (`overlay/lib/utils/extensions/manga_extensions.dart:246-265`)
   - → `getFilteredChapters()` (`overlay/lib/utils/extensions/manga_extensions.dart:114-182`).
3. Mỗi cuộc gọi `getChapterListForReading()` đều:
   - Nạp đồng bộ toàn bộ `chapters.toList()` từ `IsarLinks<Chapter>` (`manga_extensions.dart:142`).
   - Chạy `_chapterSortKeys()` (gọi `ChapterRecognition().rawSeasonAndNumber()` với nhiều `RegExp` trên từng tập) **2 lần** (`143` và `248`), sắp xếp lại toàn bộ danh sách (`149-153`), và truy vấn Isar `downloadRepository.getDownloadedIdsAmong` (`158`) nếu có lọc tải xuống, hoặc `ChapterOrigins.pickForReading` (`253`) nếu là bộ gộp.
   - Do đó **1 khung hình build của `MobileControllerWidget` lặp lại 4 lần `chapters.toList()` + 8 lần `_chapterSortKeys()` trên UI thread**!
4. `MobileControllerWidget` gọi `setState` đúng vào các thời điểm người dùng thấy giật:
   - Khi `player.stream.buffering` đổi (`mobile.dart:121-131` — chính là lúc mở video, lúc seek resume tại `530s` ở `logs_17.txt:1019` → 1 giây sau nổ `dựng 1542ms` ở `logs_17.txt:1020`, hoặc khi đổi server).
   - Khi chạm `onTap` (`mobile.dart:215-238`), kéo tua ngang `onHorizontalDragUpdate` (`mobile.dart:278` — mỗi frame kéo!), chạm `CustomSeekBar` (`mobile.dart:635, 652`).
5. Ngoài ra, `AnimeStreamPage.hasNextEpisode` (`anime_player_view.dart:536`) cũng gọi lại `getChapterListForReading()` trong `_videoPlayer` mỗi lần `AnimeStreamPage.setState` chạy (ví dụ từ `_syncActiveAudioTrackFromMpv` ở `1973`, `_syncActiveSubtitleTrackFromMpv` ở `2108`, `_initAniSkip` ở `2344`).

---

### Hạng 3 — I/O đồng bộ & bão giao dịch Isar trong lúc phát, đổi server, sao lưu nền

1. **Đọc/ghi `subfont.ttf` 6,24 MB mỗi lần mở player (`overlay/lib/modules/anime/anime_player_view.dart:2304-2326`):**
   - Trong `initState()` (`1286-1289`), `_loadAndroidFont()` luôn gọi `rootBundle.load('assets/fonts/subfont.ttf')` (kích thước đo được **6.244.952 byte ≈ 6,24 MB**) và `fontFile.writeAsBytes(bytes)` ghi đè lên bộ nhớ trong **ngay cả khi tệp đã tồn tại**, tạo áp lực cấp phát bộ nhớ và I/O ngay trước `_openMedia`.
2. **Bão giao dịch Isar 3 giây/lần + khi gặp lỗi (`anime_player_view.dart:1640-1642, 2223-2227, 2440-2469`):**
   - Mỗi 3 giây (`_yhSaveTimer`), `_setCurrentPosition(true)` gọi **cả**:
     - `_streamController.setCurrentPosition(...)` (`anime_player_controller_provider.dart:87-156`): gọi `chapterRepository.findByIdSync` (`116`) + `chapterRepository.save` (`isar.writeTxnSyncSafe` tại `chapter_repository.dart:114-117` — giao dịch ghi đồng bộ trên UI isolate!).
     - `_streamController.setHistoryUpdate(elapsedSeconds: 0)` (`chapter_controller_mixin.dart:103-143`): gọi `mangaRepository.save(m)` (`writeTxnQ` tại `manga_repository.dart:356-361`) + `historyRepository.isEmptyForManga` & `findFirstByMangaId` (2 truy vấn đọc sync tại `history_repository.dart:17-21`) + `historyRepository.save(history)` (`writeTxnSyncSafe` + `history.chapter.saveSync()` tại `history_repository.dart:118-122`).
   - Tức **mỗi 3 giây**, trình phát tạo **3 giao dịch ghi Isar riêng rẽ** (2 giao dịch `writeTxnSyncSafe` thực thi đồng bộ trên UI isolate) + **3 truy vấn đọc sync**. Trong bản 0.6.7 vừa thêm (`anime_player_view.dart:2223-2227`), mỗi lỗi `mpv` trong `_reportPlaybackError` cũng gọi `_setCurrentPosition(true)` ngay trước khi đổi server.
   - Khi **sao lưu tự động (`checkAndBackup` ở `auto_backup.dart:70-117`, `writeMangayomiBackupZip` ở `backup.dart:136-263`)** chạy nền 5 phút/lần (`main_screen.dart:214-217`), nó đọc toàn bộ ~88k chương (`chapterRepository.getAllAsync()`) và convert JSON đồng bộ cho `manga`/`categories`/`tracks`/`customButtons`/`YomiBackupExtras` trên UI isolate — trùng khớp với thời điểm treo `3.8s` lúc `12:28:28` (`logs_17.txt:947`) ngay trước log sao lưu `30.4 MB` lúc `12:29:16` (`logs_17.txt:952`).
3. **Ghi ảnh chụp màn hình đồng bộ (`anime_player_view.dart:4047`):**
   - `file.writeAsBytesSync(imageBytes!);` chạy đồng bộ trên UI isolate trong hàm `async`.
4. **Đọc Isar sync khi mở/tạo button (`anime_player_view.dart:99, 891`):**
   - `chapterRepository.getById(widget.episodeId)` và `customButtonRepository.getAllSortedByPos()` chạy đồng bộ trên UI isolate.

---

### Hạng 4 — `stop()` kép và chuỗi `await`/race khi đổi máy chủ hoặc chất lượng

1. **Gọi `_player.stop()` thừa trước `_openMedia` (`anime_player_view.dart:1433-1435, 2506-2508, 2857-2866, 3090-3091`):**
   - Trong `media_kit` (`real.dart:172-175`), `NativePlayer.open()` **đã tự gọi `await stop(open: true, synchronized: false)`** trước khi nạp media mới.
   - Việc gọi thêm `_player.stop()` (mặc định `notify: true` tại `real.dart:242`) trước `_openMedia`:
     1) Gửi thêm 3 lệnh mpv (`stop`, `playlist-clear`, `playlist-play-index none`) qua `NativePlayer.lock` (`real.dart:256-263`).
     2) Phát đồng loạt **14 sự kiện stream reset** (`playing=false`, `width=null`, `height=null`, `tracks=empty`, `track=empty`, `subtitle=['','']` tại `real.dart:275-345`), khiến `VideoState` (`video_texture.dart:333-355`) unmount `Texture` rồi mount lại ngay sau đó khi `open()` hoàn tất, và `MobileControllerWidget` / `CustomSeekBar` / các pill đều rebuild 2 nhịp liên tiếp.
2. **Không `await` trong TV quality switch (`anime_player_view.dart:2857-2866, 3090-3091`):**
   - `_player.stop(); _openMedia(...);` chạy song song không `await`, tranh chấp `NativePlayer.lock` và thậm chí ở `_tvQualityOptions` (`2857`) còn gọi `_player.stop()` cả khi `widget.isLocal` trước `setVideoTrack`.
3. **Khóa `NativePlayer.lock` dùng chung toàn cục (`real.dart:2701`):**
   - `static final Lock lock = Lock()` khiến mọi thao tác `open`/`stop`/`seek`/`play`/`pause` chờ nối đuôi nhau nếu lệnh trước chưa nhả khóa.
4. **Chuỗi mở sau `open()` (`anime_player_view.dart:1605-1652`):**
   - Tuần tự `await YomiPlayerNet.apply(...)` → `await _player.open(...)` → kích hoạt đồng thời `_yhCoordinateResume`, `_syncActiveAudioTrackFromMpv`, `_syncActiveSubtitleTrackFromMpv`, `_audioWatchdog`, `_yhVideoWatchdog`.
   - Trong `_yhInitAutoSwitch` (`1373-1388`), nếu server lỗi phát nhiều thông báo (`ffurl_read` rồi `Failed to open`), `_yhSwitching` giữ cờ khóa 4 giây (`1442`), đủ để tránh đổi server kép trong 4s, nhưng nếu nguồn treo >4s rồi mới báo lỗi lần 2 thì sẽ tiếp tục chuyển server (tăng tải rebuild/re-open).

---

### Hạng 5 — Khung hình vẽ (raster) chậm 881–932 ms & áp lực bộ nhớ

- Tại `logs_17.txt:954` (`dựng 1ms, vẽ 932ms`) và `1034` (`dựng 0ms, vẽ 881ms`), thời gian build Dart gần như bằng 0 nhưng GPU/RenderThread mất ~0,9 giây cho 1 khung hình.
- Các yếu tố góp phần đã thấy trong mã:
  1. Trên Android > 10 (như thiết bị Xiaomi Android 16 SDK 36 trong log), `MainActivity.kt:34-47` (`yhUseLegacyVideoTextures`) giữ mặc định **Impeller + `ImageReader`/`HardwareBuffer`**. Khi `Video` (`video_texture.dart:491-528`) tạo/resize `Texture` (`AndroidVideoController` gọi `VideoOutputManager.SetSurfaceSize` và chuyển `vo=null` ↔ `vo=gpu` tại `android_video_controller/real.dart:59-71, 106-120`), hoặc khi `libmpv` giải mã phần cứng `mediacodec` tranh buffer với Flutter RenderThread, raster thread bị stall chờ fence GPU.
  2. Lớp phủ điều khiển (`mobile.dart:418-466, 709-726`; `desktop.dart:481-524, 632-652`; `subtitle_view.dart:128-149`) vẽ 2 gradient scrim toàn màn hình, `CircularProgressIndicator` động trong `TweenAnimationBuilder`, và 4 `Shadow(blurRadius: 1.4)` cho phụ đề không-libass.
  3. Tại `anime_player_view.dart:3736`, `_videoPlayer()` gọi `_resize(fit)` đăng ký `await WidgetsBinding.instance.endOfFrame` để gọi `_key.currentState?.update(...)`, kích hoạt thêm 1 lượt cập nhật `VideoViewParameters` sau frame đầu tiên.
  4. Sự kiện hệ thống thiếu RAM (`logs_17.txt:959, 1025, 1035`) gọi `YomiPerf.trim` (`perf_watchdog.dart:169-199`) dọn `imageCache` và gọi `MethodChannel('com.yomihub/tools', 'trimMemory')` đúng lúc đang phát video.

---

### Hạng 6 — Proxy HLS & Logger (đã kiểm, rủi ro thấp)

- `YomiHlsAdFilter` (`overlay/lib/yomihub/net/chunk_proxy.dart:156-378`): chạy trên loopback HTTP server (`dart:io`), đọc playlist có `.timeout(const Duration(seconds: 25))` (`339`) và fallback `302 Found` về URL gốc khi lỗi (`342-345, 370-371`). Không chạy trên thread chặn UI isolate, dù khi playlist quá lớn việc `filterPlaylist` parse chuỗi đồng bộ trên isolate chính có thể tốn vài ms (không phải nguyên nhân treo 3,8–4,2s).
- `AppLogger` (`overlay/lib/utils/log/logger.dart:150-186, 284-300`): xếp dòng log vào `_queue` rồi flush bất đồng bộ qua `scheduleMicrotask`, không dùng `writeAsStringSync`.

---

## 4. Bản vá đề xuất dạng unified diff (`patches_067_r3/`, KHÔNG áp vào `overlay/`)

Tất cả 4 bản vá dưới đây chỉ nhắm tới `overlay/`, tách vùng chỉnh sửa để **từng tệp và cả 4 tệp gộp lại đều áp sạch** lên cây mã 0.6.7 hiện tại:

1. **`patches_067_r3/01_observe_seekable_no_sync_ffi.diff`** (Xử lý Hạng 1 — phần `overlay/`):
   - Thêm `'seekable'` vào `MpvTrackSnapshot.properties` và hỗ trợ `MPV_FORMAT_FLAG` trong `MpvTrackSnapshot.accept()` (`overlay/lib/modules/anime/utils/mpv_track_snapshot.dart`).
   - Đổi `_querySeekable` và `_yhCoordinateResume` (`overlay/lib/modules/anime/anime_player_view.dart:1474-1526`) sang đọc snapshot `_nativeTracks['seekable']` (0 lệnh FFI đồng bộ trong vòng lặp 10 bước), chỉ fallback tối đa 1 lần sau khi chờ nếu snapshot vẫn rỗng.
2. **`patches_067_r3/02_cache_episode_nav_mobile_controls.diff`** (Xử lý Hạng 2):
   - Cache chỉ số chương/tập `(index, isInFilterList)` và độ dài danh sách đã lọc theo `chapter.id` trong `ChapterControllerMixin` (`overlay/lib/modules/manga/reader/mixins/chapter_controller_mixin.dart`).
   - Lưu `final epIdx = streamController.getEpisodeIndex();` một lần trong `mobilePrimaryButtonBar` (`overlay/lib/modules/anime/widgets/mobile.dart:1120-1123`) thay vì gọi lại 3–4 lần mỗi frame rebuild.
3. **`patches_067_r3/03_skip_redundant_font_write_and_db_churn.diff`** (Xử lý Hạng 3):
   - Chỉ nạp và ghi `subfont.ttf` (6,24 MB) trong `_loadAndroidFont()` khi tệp chưa tồn tại hoặc rỗng (`anime_player_view.dart:2309-2316`).
   - Thêm cờ `updateHistory` cho `_setCurrentPosition`: timer định kỳ 3 giây chỉ gọi `setHistoryUpdate` ở lần lưu đầu tiên (`!_yhHistorySaved`) thay vì ghi lại `Manga` + `History` 20 lần/phút; tạm dừng/lỗi/đổi nguồn/thoát vẫn cập nhật đầy đủ (`anime_player_view.dart:1640-1645, 2443-2485`).
   - Đổi `file.writeAsBytesSync(imageBytes!)` sang `await file.writeAsBytes(imageBytes!)` (`anime_player_view.dart:4063`).
4. **`patches_067_r3/04_dedup_stop_before_open_on_switch.diff`** (Xử lý Hạng 4):
   - Tạo helper `_switchRemoteSource(VideoPrefs prefs, Duration? resume)` và bỏ `_player.stop()` dư thừa trước `_openMedia` tại `_yhNextServer`, `_videoQualityWidget`, `_tvQualityOptions`, `_buildTvQualityOptions`, đồng thời dùng `unawaited(...)` nhất quán cho nhánh TV thay vì gọi bất đồng bộ không kiểm soát.

### Kết quả kiểm chứng `git apply --check` (chỉ đọc, 26/11/2026)
- `01_observe_seekable_no_sync_ffi.diff`: `EXIT: 0`
- `02_cache_episode_nav_mobile_controls.diff`: `EXIT: 0`
- `03_skip_redundant_font_write_and_db_churn.diff`: `EXIT: 0`
- `04_dedup_stop_before_open_on_switch.diff`: `EXIT: 0`
- Áp cả 4 tệp cùng lúc (`git apply --check 01..04`): `EXIT: 0`

### Đề xuất bổ sung ngoài `overlay/` (gói `media_kit` / theo dõi 0.6.8+)
- Nếu sau khi áp 4 bản vá trên vẫn còn treo > 2,5s khi đóng/mở player gặp server chết (`ffurl_read` / `Failed to open`), cần vá thêm ở fork `media_kit`:
  1. Đổi `NativePlayer.getProperty` và `NativePlayer.setProperty` (`real.dart:1220-1276`) sang dùng `mpv_set_property_async` / isolate hoặc `observeProperty` thay vì gọi đồng bộ `mpv_get_property_string` / `mpv_set_property_string` trên UI isolate.
  2. Chuyển `mpv.mpv_terminate_destroy(ctx)` (`real.dart:105-107`) khỏi UI isolate (chạy qua `Isolate.run` hoặc worker thread C) để thoát trình phát không làm đơ giao diện 5 giây sau khi đóng player.

---

## 5. Phương pháp đo trước / sau khi sửa & kịch bản tái hiện

### 5.1. Chỉ số cần đo (Trước vs. Sau bản vá)
1. **`FrameTiming` trên `/animePlayerView`** (từ `SchedulerBinding.instance.addTimingsCallback` / `YomiPerf._onTimings` ở `perf_watchdog.dart:112-141` hoặc Flutter DevTools Performance Timeline):
   - Ghi nhận **p50, p95, max** của `buildDuration` và `rasterDuration` (ms) trong 3 kịch bản: mở video, chạm hiện/ẩn control + kéo tua, và đổi máy chủ.
   - Đếm số khung hình vượt ngưỡng **16,6 ms** (60 fps), **100 ms**, và **700 ms** (`[Hiệu năng] Khung hình chậm`).
   - Mục tiêu sau sửa: `buildDuration` max khi chạm control / resume seek giảm từ `1.542 ms` xuống `< 50 ms`; 0 khung > `700 ms` do rebuild control.
2. **UI Stall Watchdog (`YomiPerf._beat` tại `perf_watchdog.dart:87-107`):**
   - Trong bản phát hành hiện tại chỉ log khi `gap >= 2500 ms` (`Giao diện bị treo X.X giây`). Khi đo benchmark nội bộ (profile/debug build), hạ tạm ngưỡng đo xuống `250 ms` và `500 ms` để bắt cả các cú khựng nhỏ trước khi chạm 2,5s.
   - Mục tiêu sau sửa: `0` sự kiện `gap >= 2500 ms` và `0` sự kiện `gap >= 500 ms` trong quá trình mở video, resume, và đổi máy chủ.
3. **Độ trễ đổi máy chủ (Server Switch Latency):**
   - Đo bằng `Stopwatch` gắn tại điểm người dùng bấm chọn server (hoặc thời điểm `_yhNextServer` bắt đầu khi lỗi `ffurl_read`/`Failed to open`) cho tới 3 mốc:
     - `T1`: hoàn tất `_openMedia` (`_player.open` xong).
     - `T2`: nhận `width > 0 && height > 0` / frame đầu tiên hiển thị.
     - `T3`: `_yhCoordinateResume` hoàn tất tua lại vị trí cũ.
   - Đồng thời theo dõi độ trễ giữa các tick `YomiPerf._beat` suốt khoảng `T0 → T3` để xác nhận UI thread **không bị chặn** trong lúc chờ mạng `T0 → T2`.

### 5.2. Kịch bản tái hiện trên thiết bị thật
1. **Android 16 (Xiaomi / máy chính trong `logs_17.txt`) & Samsung Galaxy Note 9 (Android 10, Exynos 9810 / Mali-G72):**
   - **Ca 1 (Rebuild control + Resume seek):** Mở bộ anime nhiều tập (≥ 100 tập, hoặc bộ gộp nhiều nguồn) có mốc xem dở ở giữa tập (ví dụ `08:50`). Khi vừa resume thành công, chạm màn hình bật/tắt controls liên tục và kéo thanh tua ngang trong 30 giây. Quan sát `buildDuration` và `YomiHub-log.txt`.
   - **Ca 2 (Đổi server & server chết):** Dùng tập có ≥ 3 server (hoặc giả lập 1 server bị chặn DNS/timeout trả `ffurl_read` / `Failed to open`). Kích hoạt đổi server thủ công liên tiếp và tự động đổi server khi lỗi; kiểm tra có xuất hiện `Giao diện bị treo` sau 0–5 giây (lúc `open` + `_yhCoordinateResume` + `dispose` cũ) hay không.
   - **Ca 3 (Mở lại nhanh + Auto-backup):** Đặt mốc sao lưu tự động sắp tới hạn, mở `/animePlayerView` ở chế độ `libass = true`, thoát ra vào lại 5 lần liên tiếp; kiểm tra `dbWriteQueue` không bị tắc và `YomiPerf` không báo treo `>= 2.5s`.
2. **Windows 10/11 (x64):**
   - Chạy cùng Ca 1 & Ca 2 trong bản `profile` (hoặc release có bật log) bằng chuột + bàn phím (di chuột bật/tắt thanh điều khiển, đổi chất lượng qua menu popup góc dưới, bấm Next/Prev). Xác nhận không có treo UI khi `NativePlayer.open()` đóng nguồn cũ và `dispose()` giải phóng player trên Windows (`250ms` delay tại `anime_player_view.dart:2400`).
