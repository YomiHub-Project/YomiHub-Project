# Rà mã YomiHub 0.7.4 – Lượt r2 – Nhóm C

- **Mốc mã:** nhánh `wip/0.7.4-may`, commit `1539482` (đã gộp vào `HEAD = 4b3400bffc1435301a6f2681a9c8463cadc3100a`).
- **Phạm vi:** `git diff db3c66f 1539482 -- overlay` (33 tệp, `+1256 / -91`).
- **Chênh lệch working tree so với `1539482`:** `git diff --stat 1539482 HEAD -- overlay` **trống**; `git diff --stat HEAD -- overlay` **trống** (số dòng trong tệp thật khớp đúng `1539482`).
- **Lưu ý rà soát:** Chỉ đọc mã và đối chiếu với 3 tệp kết quả thử (`WINDOWS_r8_r11_074.md`, `MAY_AO_074.md`, `TV_r6_074.md`). Không chạy `flutter`, `dart`, `gradle`, máy ảo hay `adb`. Không có lỗi nào được ghi là "ĐẠT" thay cho chạy thử.

## Tóm tắt số lỗi thật theo mức độ

| Mức độ | Số lượng | Mã lỗi |
|---|---:|---|
| `chặn` | 0 | — (lỗi chặn thoát trang web ở r15 thuộc commit `fa7364b` trước `1539482`; bản sửa `1539482` chưa được chạy thử thật trên Windows/Android) |
| `nên sửa` | 8 | C-01, C-02, C-03, C-04, C-05, C-06, C-07, C-08 |
| `nhỏ` | 6 | C-09, C-10, C-11, C-12, C-13, C-14 |
| **Tổng** | **14** | |

---

## 1. Trọng tâm trình phát

### [C-01] `nên sửa` — Mất hoặc nhảy lùi mốc xem khi chuyển sang `YomiWebPlayer`
- **Vị trí:**
  - `overlay/lib/modules/anime/anime_player_view.dart:726`
  - `overlay/lib/modules/anime/anime_player_view.dart:739`
  - `overlay/lib/modules/anime/anime_player_view.dart:3091-3123`
  - `overlay/lib/modules/anime/providers/anime_player_controller_provider.dart:211-226`
  - `overlay/lib/yomihub/player/web_player.dart:347-362`
- **Trạng thái đầu vào:** Đang phát trên trình phát gốc (YouTube bị ngắt hoặc máy chủ lỗi rơi về `YomiWebPlayer.pending`). DB đang giữ mốc cũ (vd. `00:30` hoặc `00:00`), còn trình phát vừa tới `01:23`.
- **Kết quả sai:**
  - `_yhOpenWebPlayer` gọi `_setCurrentPositionAsync(true).timeout(2s)` rồi chuyển ngay sang `YomiWebPlayer`.
  - `_setCurrentPositionAsync` bỏ qua ghi nếu `persistBlocker` khác `null` (`unresolved`, `resume-pending`, `resume-failed`), hoặc `saveCurrentPositionAsync` chỉ kịp ghi vào `YomiResumeStore` (bộ nhớ phụ) trong khi giao dịch Isar còn nằm trong `dbWriteQueue` (hết giờ 2 s).
  - `YomiWebPlayer._savedSec` **chỉ đọc** `chapterRepository.findByIdSync(widget.episode.id!)`, không đọc `YomiResumeStore` và không đợi `dbWriteQueue.flush()`.
  - Khi sự kiện `yhSize` tới, `_resumeOnce()` gửi `seek:${_savedSec}`: với YouTube, lệnh này **ghi đè `&t=83s` trên URL và kéo ngược người xem về mốc cũ (`00:30`)**; với nguồn `YomiWebPlayer.pending`, mở sai mốc cũ.
- **Cách tái hiện:**
  1. Có sẵn mốc cũ `00:30` cho một tập YouTube.
  2. Giữ `dbWriteQueue` bận > 2 s (hoặc đang ở trạng thái `persistBlocker != null`).
  3. Để luồng gốc phát tới `01:23` rồi bị ngắt → chuyển sang `YomiWebPlayer`.
  4. Khi video phát sự kiện `yhSize`, `_resumeOnce()` tua về `00:30`.
- **Đề xuất sửa:**
  - Truyền tham số `Duration? initialPosition` trực tiếp vào `YomiWebPlayer` khi bàn giao từ `AnimeStreamPage._yhOpenWebPlayer` (lấy `at` / `_yhCarryPosition()`).
  - Trong `YomiWebPlayer._savedSec`, ưu tiên `widget.initialPosition`, sau đó dùng `YomiResumePolicy.storedPosition(...)` kết hợp `YomiResumeStore.get(ep.id)` thay vì chỉ đọc `findByIdSync`.
  - Với URL đã có `&t=...` (YouTube), không gửi `seek:` lùi về mốc DB cũ nếu `initialPosition` không được truyền và `_savedSec` nhỏ hơn tham số `t` trên URL.

---

### [C-02] `nên sửa` — Chạy đua trong `_yhOpenWebPlayer` với `_goBackToDetail`, `popUntil` và các timer/subscription chưa huỷ
- **Vị trí:**
  - `overlay/lib/modules/anime/anime_player_view.dart:716-739`
  - `overlay/lib/modules/anime/anime_player_view.dart:1199-1245`
  - `overlay/lib/modules/anime/anime_player_view.dart:1260, 1593` (`_yhStallPoll`)
  - `overlay/lib/modules/anime/anime_player_view.dart:2092-2106` (`_yhSaveTimer`, `_yhPauseSub`)
  - `overlay/lib/modules/anime/anime_player_view.dart:2943-2954` (`dispose`)
  - `overlay/lib/modules/anime/anime_player_view.dart:3042-3086` (`_persistOnDisposeAsync`)
- **Trạng thái đầu vào:** `_yhOpenWebPlayer` bắt đầu chạy và đang `await` tối đa 5 s (`_setCurrentPositionAsync` 2 s + `_player.stop()` 3 s).
- **Kết quả sai:**
  1. `_yhOpenWebPlayer` chỉ huỷ `_yhStallTimer`, **không huỷ** `_yhSaveTimer`, `_yhPauseSub`, `_yhStallPoll`. Khi `_player.stop()` phát `playing = false`, `_yhPauseSub` gọi thêm một lần `_setCurrentPositionAsync(true)` đồng thời; khi `_player.stop()` phát `position = Duration.zero`, `_unifiedPositionHandler` gán `_currentPosition.value = Duration.zero` và (nếu `_yhLastPlayed > 1m` và `!_yhRestartAsked`) kích hoạt nhầm `YomiResumePolicy.fellBack`, ghi log sai và đặt `_yhUnmetTarget = _yhLastPlayed`.
  2. `_yhOpenWebPlayer` không kiểm tra `_routeExitInProgress`. Nếu người dùng bấm Back trong lúc `_player.stop()` đang chạy, `_yhOpenWebPlayer` có thể thay thế route thành `YomiWebPlayer` ngay trước khi `_goBackToDetail()` chạy tới `Navigator.pop(context)` (`anime_player_view.dart:1245`), đóng mất trình phát web vừa mở.
  3. `Navigator.of(context).popUntil((r) => r == route || r.isFirst)` (`anime_player_view.dart:736`) sẽ đóng mọi route đang nằm trên `route`; nếu `route` không còn khớp (hiếm nhưng có thể khi stack đã đổi), nó đóng tuột về `r.isFirst`.
  4. Khi `widget.onWebPlayer(servers)` thay `AnimeStreamPage` bằng `YomiWebPlayer`, `AnimeStreamPage.dispose()` chạy `_persistOnDisposeAsync(...)` song song với `YomiWebPlayer` đang khởi tạo, gây ghi chồng `History` / `dbWriteQueue.flush()`.
- **Cách tái hiện:**
  1. Mở phim YouTube > 1 phút, để bị ngắt luồng ở `01:23`.
  2. Ngay khi hiện toast `"Chuyển sang trình phát web của trang"`, bấm Back hoặc mở hộp cài đặt / chờ `_player.stop()` hoàn tất.
  3. Quan sát log: có thể xuất hiện dòng `"Video quay về 00:00 khi đang ở 01:23"` khi dừng player, hoặc màn hình web vừa dựng bị `Navigator.pop` đóng ngay.
- **Đề xuất sửa:**
  - Ngay đầu `_yhOpenWebPlayer` (sau `_yhLeaving = true`): kiểm tra `if (_routeExitInProgress) return;`, và huỷ luôn `_yhStallPoll?.cancel()`, `_yhSaveTimer?.cancel()`, `_yhPauseSub?.cancel()`, `_yhBufSub?.cancel()`, `_yhErrSub?.cancel()`.
  - Trong `_unifiedPositionHandler`, thêm `if (_yhLeaving) return;` ở đầu hàm để sự kiện từ `_player.stop()` không ghi đè `_currentPosition` hay kích hoạt `fellBack`.
  - Trong `_goBackToDetail()`, kiểm tra tương tự (hoặc dùng chung cờ rời màn hình với `_yhLeaving`).
  - Trước khi gọi `popUntil`, kiểm tra `route.isActive` (chỉ pop nếu `route` còn nằm trong stack hiện tại) và tránh để `dispose()` gọi lại `saveCurrentPositionAsync`/`setHistoryUpdate` khi `_yhLeaving` đã lưu xong trước lúc bàn giao.

---

### [C-03] `nên sửa` — `fellBack()` nhận nhầm thao tác tua tay về phút đầu là "video tự quay về đầu"
- **Vị trí:**
  - `overlay/lib/modules/anime/anime_player_view.dart:1342-1356`
  - `overlay/lib/modules/anime/anime_player_view.dart:3701-3705`
  - `overlay/lib/yomihub/player/resume_policy.dart:117-151`
  - `overlay/lib/yomihub/player/resume_policy.dart:213-220`
- **Trạng thái đầu vào:** Đang xem một tập dài (vd. 20 phút) ở `10:00` (`_hasResumeTargetCompleted = true`, `_yhLastPlayed = 10:00`). Người xem kéo thanh tua hoặc nhấn lùi về `00:20` trên Windows hoặc điện thoại.
- **Kết quả sai:**
  - `_yhRestartAsked` chỉ được đặt `true` ở nút `onRestart` của giao diện TV (`anime_player_view.dart:3702`), **không** được đặt khi tua tay trên desktop/mobile.
  - `YomiResumePolicy.fellBack(last: 10:00, position: 00:20, total: 20:00)` trả `true` → gán `_yhUnmetTarget = 10:00`.
  - Trong toàn bộ phút đầu (`00:00–00:59`), `persistBlocker()` trả `'resume-failed'`: thoát ở `00:30` **không lưu** mốc `00:30` (mở lại quay về `10:00`), và đổi máy chủ/chất lượng bị `carryOver()` kéo ngược về `10:00`.
  - `_yhUnmetTarget` không bị xoá khi người xem chủ động tua trên desktop/mobile, nên nếu sau đó họ quay lại `00:00–00:59` một lần nữa, trạng thái `'resume-failed'` lại bật.
- **Cách tái hiện:**
  1. Mở phim dài > 5 phút trên Windows hoặc Android thường, tua tới `10:00` và xem vài giây.
  2. Kéo thanh tua về `00:20`.
  3. Xem tới `00:30`, tạm dừng và thoát (hoặc đổi chất lượng/máy chủ).
  4. Mở lại tập phim → nhảy về `10:00` thay vì `00:30`, và log có dòng `"Video quay về 00:20 khi đang ở 10:00"`.
- **Đề xuất sửa:**
  - Đánh dấu cờ "người dùng chủ động tua" (vd. `_yhUserSeeked` / `_yhRestartAsked = true` và `_yhUnmetTarget = Duration.zero`) ở mọi điểm seek chủ động: `_seekTo`, `CustomSeekBar.onSeekEnd`, mobile seekbar, và `onRestart`.
  - Chỉ coi là `fellBack` khi **không** có seek của người dùng trong vài giây gần nhất (và không xoá nhầm khi người dùng quay về đầu).
  - Xoá `_yhUnmetTarget` khi vị trí phát ổn định vượt qua `01:00` (cùng rule với `restartedInstead`).

---

### [C-04] `nên sửa` — Bộ đếm tĩnh toàn cục `YomiChunkProxy.refusals` gây chuyển web nhầm và bỏ lưu mốc cuối tập
- **Vị trí:**
  - `overlay/lib/yomihub/net/chunk_proxy.dart:30`, `overlay/lib/yomihub/net/chunk_proxy.dart:184`
  - `overlay/lib/modules/anime/anime_player_view.dart:665`, `668` (`_yhRefusalsAtOpen`, `_yhStreamRefused`)
  - `overlay/lib/modules/anime/anime_player_view.dart:1281-1285` (`_yhCheckStall`)
  - `overlay/lib/modules/anime/anime_player_view.dart:3037-3040` (`_yhFalseEnd`), `3123`
- **Trạng thái đầu vào:** `YomiChunkProxy.refusals` là biến `static int` dùng chung toàn tiến trình. Một kết nối cũ (hoặc luồng khác qua proxy chunk) tăng `refusals` sau khi trình phát hiện tại đã mở (`_yhRefusalsAtOpen`).
- **Kết quả sai:**
  1. Ở `_yhCheckStall()`: trên YouTube, chỉ cần hình đứng **1,5 giây** (mạng chậm sau khi tua), `_yhStall.stalled.value && _yhStreamRefused` thành `true` và app **chuyển ngay sang trình phát web** dù luồng hiện tại chưa bị từ chối.
  2. Ở `_yhFalseEnd`: khi người xem thật sự xem tới phút cuối (vd. `23:30/24:00`) rồi thoát, `_yhFalseEnd` thành `true`, làm `_persistOnDisposeAsync` và `_setCurrentPositionAsync` (`line 3123`) **bỏ qua việc lưu vị trí cuối** (và không đánh dấu đã xem).
- **Cách tái hiện:**
  1. Đang mở tập YouTube A, một yêu cầu `googlevideo.com` cũ/song song qua `YomiChunkProxy` bị HTTP 403/416 (tăng `YomiChunkProxy.refusals`).
  2. Kéo tua xa làm hình đứng > 1,5 s → `_yhCheckStall()` gọi `_yhStreamCutOff`, văng sang trang web; hoặc xem đến phút cuối rồi thoát → không lưu mốc.
- **Đề xuất sửa:**
  - Theo dõi refusal **theo URL / videoId hoặc phiên phát** (vd. map `refusalsByKey` hoặc truyền token phiên qua query string của `/yh_chunk` rồi kiểm tra theo phiên của `AnimeStreamPage`), thay vì một bộ đếm `static int` toàn cục.

---

### [C-05] `nên sửa` — `playQuietly()` trong `web_player.dart` ghi đè thao tác tạm dừng của người dùng
- **Vị trí:** `overlay/lib/yomihub/player/web_player.dart:171-183`, `192`, `263`
- **Trạng thái đầu vào:** Trình duyệt từ chối autoplay có tiếng nên script gọi `playQuietly(v)`. Trong khoảng 0–550 ms sau khi `v.play()` (muted) resolve, người dùng bấm nút Pause trên trình phát web.
- **Kết quả sai:**
  - Listener `pause` (`line 263`) đặt `userPaused = true`, nhưng **không** xoá `v` khỏi `WeakSet quiet`.
  - Sau 400 ms, callback đặt `v.muted = false`. Sau 150 ms tiếp theo, thấy `v.paused == true`, callback **đặt `userPaused = false`**, tắt tiếng lại và **gọi `v.play()` ép phát tiếp**, chống lại thao tác của người dùng.
- **Cách tái hiện:**
  1. Mở `YomiWebPlayer` ở môi trường cần `playQuietly` (auto-play có tiếng bị từ chối).
  2. Ngay khi video bắt đầu chạy (trong vòng 0,5 s), bấm Pause.
  3. Sau ~0,55 s, video tự chạy lại ở trạng thái tắt tiếng.
- **Đề xuất sửa:**
  - Trong listener `pause` (`line 263`), nếu `e.isTrusted && e.target` là `<video>` thì gọi `quiet.delete(e.target)` (và trong callback `setTimeout` của `playQuietly`, kiểm tra `if (!quiet.has(v) || userPaused) return;` ở cả hai `setTimeout`).

---

### [C-11] `nhỏ` — `backOff()` có thể kéo ngược người xem nếu họ chủ động tua tiến ngay sau khi khôi phục mốc xem
- **Vị trí:**
  - `overlay/lib/modules/anime/anime_player_view.dart:2205-2222`
  - `overlay/lib/yomihub/player/resume_policy.dart:189-200`
- **Trạng thái đầu vào:** `_yhResumeTo` vừa gửi lệnh seek đầu tiên tới `target = 10:00` (`tries == 1`, `backedOff == false`). Ngay trong 1–2 giây sau, người xem chủ động tua tiến tới `10:30` (chênh `+30s <= landSlack 60s`).
- **Kết quả sai:** `over = 30s`, `over - sinceSeek ≈ 29s > 3s` → `backOff()` trả `9:28` và `_yhResumeTo` tua ngược người xem về `9:28` (lùi ~1 phút so với chỗ họ vừa tua).
- **Cách tái hiện:** Mở tập có mốc cũ `10:00`, ngay khi trình phát vừa nhảy tới `10:00` (chưa hết 3 s xác nhận), kéo thanh tua sang `10:30` → bị giật lùi về `9:28`.
- **Đề xuất sửa:** Chỉ cho phép `backOff()` khi không có thao tác tua thủ công từ người dùng sau `baselineAt` (và có thể thu hẹp điều kiện `over` hoặc bỏ qua khi `advancing` chỉ do sự kiện nhảy tức thời từ người dùng).

---

### [C-12] `nhỏ` — `YhStallWatch.update()` giữ vòng quay thêm 1 nhịp và cộng dồn thời gian đứng cũ khi hết đứng bằng bước nhảy > 3 s
- **Vị trí:** `overlay/lib/yomihub/player/stall_watch.dart:31-42`
- **Trạng thái đầu vào:** Video đang bị đánh dấu `stalled.value = true` (đứng từ `t = 0`). Khi hết đứng (vd. trình phát nhảy qua đoạn đệm/HLS segment > 3 s, hoặc phát tốc độ cao > 6x), `position` nhảy từ `10s` lên `14s`.
- **Kết quả sai:** `jumped` là `true` và `stalled.value` là `true` nên `update()` return `null`, **giữ vòng quay** và giữ `_since = t0` (không ghi log hết đứng ngay, và vòng quay còn hiện thêm ít nhất 1 nhịp 500 ms tới khi `position` nhích tiếp < 3 s). Thời gian `stood` in ra log về sau cũng bị cộng dồn từ lần đứng trước.
- **Cách tái hiện:** Cho `YhStallWatch.update` đứng ở `10s` quá 1,5 s rồi đưa `position = 14s` ở nhịp kế tiếp → `stalled.value` vẫn là `true`.
- **Đề xuất sửa:** Giữ nhánh `jumped && stalled.value` cho tua khi đang đứng bằng cách reset `_since = now` khi cần đo lại từng đợt đứng, hoặc chỉ bỏ qua đúng 1 nhịp đầu sau lệnh `seek` thực sự từ trình phát thay vì mọi chênh lệch `> 3s`.

---

### [C-13] `nhỏ` — `Runtime.evaluate` kèm `userGesture: true` trên Windows chỉ tới khung ngoài cùng (top frame)
- **Vị trí:** `overlay/lib/yomihub/player/web_player.dart:393-406`, `244`, `253`
- **Trạng thái đầu vào:** Windows (`WebView2`), nguồn web nhúng `<video>` bên trong `<iframe>` khác tên miền (không phải YouTube).
- **Kết quả sai:** `callDevToolsProtocolMethod('Runtime.evaluate', {'expression': js, 'userGesture': true})` chỉ cấp ngữ cảnh tương tác người dùng cho top frame; lệnh chuyển tiếp qua `postMessage` (`forward({ yh: 'cmd', c })`) sang iframe không giữ `userGesture`, nên iframe vẫn có thể tự tắt tiếng hoặc không tự phát. (YouTube watch page đặt `<video>` ở top frame nên không bị ảnh hưởng.)
- **Cách tái hiện:** Mở máy chủ `yhweb:` dùng iframe khác nguồn trên Windows → video có thể chạy im lặng hoặc dừng chờ bấm.
- **Đề xuất sửa:** Chấp nhận làm giới hạn đã biết cho iframe khác nguồn, hoặc dùng CDP `Runtime.evaluate` với `contextId` của execution context tương ứng nếu cần hỗ trợ tự bật tiếng trong iframe.

---

## 2. Trọng tâm tải xuống

### [C-06] `nên sửa` — Danh sách phát master HLS qua cầu nội bộ phân giải đường dẫn biến thể tương đối vào `127.0.0.1`
- **Vị trí:** `overlay/lib/services/download_manager/m3u8/m3u8_downloader.dart:414-435` (đặc biệt dòng `421-428`)
- **Trạng thái đầu vào:** `m3u8Url` là URL cầu nội bộ (vd. `http://127.0.0.1:PORT/yh_hls?u=https://cdn.example/master.m3u8&h=...`) và nội dung trả về là **master playlist** có dòng biến thể **tương đối** (vd. `720p/index.m3u8`).
- **Kết quả sai:** `YomiPlayerNet.originOf(playlistUri.toString())` chỉ được gọi **sau khi** `variantUrl == null` (dòng 423–428, tức là ở media playlist cuối cùng), **không** được gọi trước `selectM3u8VariantUrl(playlistUri.toString(), body)` (dòng 422). Kết quả: `resolveM3u8Reference` ghép `720p/index.m3u8` vào `http://127.0.0.1:PORT/` → tải lỗi `http://127.0.0.1:PORT/720p/index.m3u8`. (Test `yh_074_film_download_test.dart` chỉ thử media playlist nên bỏ sót ca master playlist.)
- **Cách tái hiện:** Gọi `M3u8Downloader.segmentsForTest()` với URL `http://127.0.0.1:1/yh_hls?u=<master>&h=` trả về `#EXTM3U\n#EXT-X-STREAM-INF:BANDWIDTH=1000000\n720p/index.m3u8` → lần gọi tiếp theo đi tới `http://127.0.0.1:1/720p/index.m3u8`.
- **Đề xuất sửa:** Dùng `final base = playlistUri.scheme.startsWith('http') ? YomiPlayerNet.originOf(playlistUri.toString()) : playlistUri;` trước khi gọi `selectM3u8VariantUrl(base.toString(), body)` (và trả về `(base, body)` khi `variantUrl == null`).

---

### [C-07] `nên sửa` — Chuyển máy chủ dự phòng khi tải HLS để lại thư mục `.tmp_hls_<hash>` mồ côi trên đĩa và nhảy lùi thanh tiến độ
- **Vị trí:**
  - `overlay/lib/modules/manga/download/providers/download_provider.dart:151`, `179-185`, `224`, `327-341`, `551-567`
  - `overlay/lib/services/download_manager/m3u8/m3u8_downloader.dart:168-171`
- **Trạng thái đầu vào:** Một tập phim có ≥ 2 máy chủ HLS. Máy chủ 1 tải được nhiều đoạn (vd. 90/100 đoạn) vào `.tmp_hls_<hash1>/` rồi hỏng (mất đoạn 91 hoặc lỗi merge). Vòng lặp `for` chuyển sang máy chủ 2 (`.tmp_hls_<hash2>/`).
- **Kết quả sai:**
  1. `m3u8_downloader.dart` chỉ xoá `tempDir` khi tải thành công (để giữ khả năng resume cho lần thử lại). Khi `download_provider.dart` chuyển sang máy chủ 2 với `m3u8Url` khác, `m3u8TempDirectoryName('${chapter.id}:$m3u8Url')` tạo thư mục băm khác; `.tmp_hls_<hash1>/` (hàng chục–trăm MB tệp `.ts`) **không bao giờ được dọn**, kể cả sau khi máy chủ 2 tải xong. `deleteEmptyAnimeEpisodeDirectory()` (`line 179`) chỉ xoá thư mục rỗng và kiểm tra `chapterDirectory` chứ không kiểm tra các `.tmp_hls_*` ở `mangaMainDirectory`.
  2. `lastPersistedPercent` (`line 224`) dùng chung cho mọi máy chủ trong vòng lặp → khi sang máy chủ 2, tiến độ nhảy lùi từ `90%` về `0%`.
- **Cách tái hiện:** Tải một tập có 2 máy chủ m3u8; để máy chủ 1 tải dở vài đoạn rồi lỗi; để máy chủ 2 tải xong. Kiểm tra thư mục anime → vẫn còn `.tmp_hls_<hash1>/` chứa các tệp `.ts` cũ.
- **Đề xuất sửa:** Khi vòng lặp `m3u8Downloaders` thành công ở máy chủ `i` (hoặc khi chuyển từ máy chủ `i` sang `i+1` mà không còn ý định resume máy chủ `i`), xoá `tempDir` của các máy chủ đã thất bại trước đó (`Directory(failedTempDir).delete(recursive: true)`). Đồng thời reset `lastPersistedPercent = -1` trước mỗi máy chủ mới trong vòng lặp.

---

### [C-09] `nhỏ` — `_routeSegments()` thăm dò HTTP/2 tuần tự trước khi tải, có thể làm treo pha lấy danh sách đoạn lâu và lặp lại mã hoá URL
- **Vị trí:** `overlay/lib/services/download_manager/m3u8/m3u8_downloader.dart:363-387`
- **Trạng thái đầu vào:** Playlist HLS chứa đoạn video từ nhiều host khác nhau (lên tới 6 host được thăm dò).
- **Kết quả sai:**
  - Vòng lặp gọi `await YomiPlayerNet.checkNeedsHttp2On403(ts.url, headers: headers)` **tuần tự** với timeout mặc định 6 s cho mỗi host (có thể tới `6 × 6s = 36s`, hoặc gấp đôi nếu trả 403 trên HTTP/1.1) trước khi bắt đầu tải bất kỳ đoạn nào — kể cả với host bình thường trả 200.
  - Khi `routed[host]! == true`, vòng lặp còn gọi lại `await YomiPlayerNet.resolveNetworkStreamUrl(ts.url, headers)` cho từng đoạn (vd. 500–2000 đoạn) dù cùng một host (mỗi lần đều JSON-encode/base64 headers và kiểm tra `ipsIfBlocked`).
- **Cách tái hiện:** Tải playlist có 4–6 tên miền CDN chậm phản hồi hoặc chặn HTTP/1.1 → bước `_getTsList()` đứng chờ hàng chục giây trước khi hiện tiến độ `0/N`.
- **Đề xuất sửa:** Chạy thăm dò song song bằng `Future.wait` (hoặc chỉ thăm dò khi thực sự gặp 403 trong `_downloadSegment` thay vì chặn trước toàn bộ playlist). Khi đã xác định host cần định tuyến qua bridge, lưu loại route cho host đó thay vì gọi `ipsIfBlocked` lặp lại cho từng segment.

---

### [C-10] `nhỏ` — Kiểm tra playlist m3u8 bằng `!response.body.contains('#EXT')` quá lỏng
- **Vị trí:** `overlay/lib/services/download_manager/m3u8/m3u8_downloader.dart:408`
- **Trạng thái đầu vào:** Máy chủ trả HTTP 200 với trang lỗi/trang chặn HTML, CSS hoặc JS vô tình chứa chuỗi `#EXT` (vd. comment/CSS).
- **Kết quả sai:** Vượt qua kiểm tra `contains('#EXT')` và được đưa vào `_parseTsList()`, biến các dòng HTML thành URL đoạn video giả thay vì báo lỗi sớm như `chunk_proxy.dart:590` (vốn dùng `!body.trimLeft().startsWith('#EXTM3U')`).
- **Cách tái hiện:** Trả HTTP 200 với nội dung `<html>/* #EXT */ blocked</html>` → không ném `M3u8DownloaderException` tại `_getM3u8Body`.
- **Đề xuất sửa:** Đổi sang `if (!response.body.trimLeft().startsWith('#EXTM3U'))` để khớp với `YomiHlsAdFilter.handle` (`chunk_proxy.dart:590`).

---

### [C-14] `nhỏ` — `_stripImageHeader()` chỉ đọc 64 KB đầu và có khả năng khớp nhầm nhỏ trên ảnh lỗi thật
- **Vị trí:** `overlay/lib/services/download_manager/download_isolate_pool.dart:724-758`, `813`
- **Trạng thái đầu vào:**
  1. Đoạn TS nguỵ trang bằng PNG/JPEG/GIF có phần đầu ảnh lớn hơn 64 KB.
  2. Hoặc máy chủ trả HTTP 200 kèm ảnh lỗi PNG/JPEG/GIF thật (không phải TS).
- **Kết quả sai:**
  1. Đầu ảnh > 64 KB → `disguisedTsOffset` trả `0`, giữ nguyên header ảnh, ghép vào tệp `.mp4` hỏng mà vẫn báo hoàn tất.
  2. Ảnh lỗi thật → `disguisedTsOffset` thường trả `0` và tệp ảnh vẫn được đổi tên thành `TS_N.ts` rồi ghép vào `.mp4` (lỗi có từ trước ở bước tải đoạn); ngoài ra quét 64 KB tìm 3 byte `0x47` cách nhau 188 byte có xác suất dương tính giả nhỏ (~0,4% trên dữ liệu ngẫu nhiên 64 KB).
- **Cách tái hiện:** Truyền một tệp có header PNG 70 KB + gói MPEG-TS hợp lệ vào `_stripImageHeader` → `offset == 0`, không cắt header.
- **Đề xuất sửa:** Khi `starts(...)` khớp header ảnh, có thể tăng giới hạn đọc (vd. 256 KB) hoặc kiểm tra thêm 4–5 byte đồng bộ `0x47` liên tiếp cách 188 byte để giảm dương tính giả.

---

## 3. Trọng tâm cầu mạng nội bộ

### [C-08] `nên sửa` — `_fetchPlaylist()` kiểm tra `last` trước khi đợi 25 s (tổng ~30,5 s) và thử lại 3 lần cả lỗi 4xx vĩnh viễn trước khi xét HTTP/2
- **Vị trí:** `overlay/lib/yomihub/net/chunk_proxy.dart:304-322`, `578-587`
- **Trạng thái đầu vào:** Host bị chặn DNS (`retry: true`).
  - Trường hợp A: lần tải đầu treo tới hết `timeout(25s)`.
  - Trường hợp B: host trả HTTP `403` (vd. máy chủ chỉ hỗ trợ HTTP/2) hoặc `404`/`410`.
- **Kết quả sai:**
  - **Trường hợp A:** Ở `attempt = 1`, `last` được tính **trước** `_fetchWithStatus` (khi `spent.elapsed ≈ 0 ≤ 12s`) nên `last = false`. Khi `_fetchWithStatus` ném `TimeoutException` ở giây 25, `catch` thấy `last == false` nên ngủ 500 ms rồi chạy thêm `attempt = 2` với `max(5, 25 - 25) = 5s` → tổng chờ **~30,5 s**, vượt trần 25 s cũ.
  - **Trường hợp B:** `_fetchWithStatus` trả `(body: null, status: 403)` cho mọi `statusCode >= 400`. Do `r.body == null` và `last == false`, `_fetchPlaylist` ngủ 500 ms + 1000 ms và gửi lại đủ 3 lần dù là 403/404 vĩnh viễn; riêng 403 trên host HTTP/2-only bị chậm thêm ~1,5 s mới tới nhánh kiểm tra HTTP/2 ở dòng 579.
- **Cách tái hiện:**
  - Trường hợp A: chặn phản hồi HTTP trên host `film.blocked` trong test tương tự `yh_074_blocked_playlist_test.dart` → mất ~30,5 s mới trả 502.
  - Trường hợp B: trả `403` trên `film.blocked` (đã có trong `yh_074_blocked_playlist_test.dart:58-63` — test hiện khẳng định `asked == 3` cho `403`).
- **Đề xuất sửa:**
  - Kiểm tra lại `spent.elapsed > const Duration(seconds: 12)` (hoặc `e is TimeoutException`) trong `catch` trước khi retry.
  - Không retry các mã 4xx vĩnh viễn (`401`, `403`, `404`, `410`) khi cần rẽ nhánh sớm sang HTTP/2 hoặc báo lỗi; chỉ retry lỗi mạng/timeout/5xx/429.

---

## 4. Các tệp còn lại trong diff 33 tệp

Tất cả các tệp sau đã được đọc phần diff (và ngữ cảnh liên quan) — **không có lỗi thật mới** do diff `db3c66f..1539482` gây ra:

| Tệp | Ghi chú rà soát |
|---|---|
| `overlay/android/app/src/main/AndroidManifest.xml` | **Không có lỗi thật** trong mã; thêm `host="success"`, `host="oauth-callback"`, `host=""` và `priority="-1"` cho bộ lọc catch-all của `CallbackActivity`. Cần xác nhận khi chạy thật trên Android 14 cả 2 luồng: `mangayomi://add-repo` và đăng nhập Trakt/Simkl (`mangayomi://` không host). |
| `overlay/lib/eval/javascript/utils.dart` | **Không có lỗi thật mới** (việc đọc `args[0]` không kiểm tra kiểu/độ dài là mẫu cũ sẵn có ngay dòng 42). |
| `overlay/lib/modules/anime/widgets/custom_seekbar.dart` | **Không có lỗi thật**; bỏ gọi `widget.onHoverChanged?.call(false)` trong `dispose()` giải quyết đúng lỗi gọi `setState` của widget cha khi đang gỡ cây. |
| `overlay/lib/modules/anime/widgets/desktop.dart` | **Không có lỗi thật**; reset `_hoveringSeekbar = false` trong `_unmountHiddenControls()` và huỷ/kiểm `_timer` ở `onSeekEnd`. |
| `overlay/lib/modules/manga/download/providers/download_gate.dart` | **Không có lỗi thật**; `shortDownloadError()` tách đúng nguyên nhân trong cùng và cắt dấu `)` dư. |
| `overlay/lib/modules/more/settings/player/player_advanced_screen.dart` | **Không có lỗi thật**; bỏ qua `requestPermission` trên TV và kiểm tra `dir == null`. |
| `overlay/lib/providers/storage_provider.dart` | **Không có lỗi thật** ở `pickMpvDirectory()` (lưu ý: `getMpvDirectory()` vẫn gọi `createDirectorySafely(dbDir)` ở dòng 156 trước khi kiểm tra `sharedWritable` — hành vi có sẵn từ trước). |
| `overlay/lib/services/get_video_list.dart` | **Không có lỗi thật**; chỉ đo thời gian và ghi log khi danh sách rỗng. |
| `overlay/lib/services/http/m_client.dart` | **Không có lỗi thật**; `directConnectTimeout` (15 s) / `proxyConnectTimeout` (60 s) và điều kiện `hasTotalTimeout` (mặc định an toàn `true` khi `_settings == null`) khớp với `rhttp.ClientSettings.timeout` và `TimeoutSettings.timeout`. |
| `overlay/lib/yomihub/extensions/url_override.dart` | **Không có lỗi thật**; thêm `rophim.mobile` lên đầu và siết regex `([0-9]+(?:[/?#].*)?)$` để không chèn `/` vào `s34.cc3t.net`. |
| `overlay/lib/yomihub/player/player_net.dart` | **Không có lỗi thật** ở `originOf()`; vấn đề độ trễ thăm dò nằm ở nơi gọi tuần tự (`m3u8_downloader.dart`, đã ghi ở C-09). |
| `overlay/lib/yomihub/player/player_open_state.dart` | **Không có lỗi thật** ở `clearWhilePlaying()`. |
| `overlay/lib/yomihub/player/yomi_mini_player.dart` | **Không có lỗi thật**; `(_pos ?? pos) + d.delta` cộng dồn đúng mọi `onPanUpdate`, `clamp` hai tầng an toàn khi màn hình nhỏ hơn cửa sổ nổi. |
| `overlay/lib/yomihub/share/share_link.dart` | **Không có lỗi thật**; regex 11 ký tự chỉ áp dụng khi `host` của `base` thuộc `youtube.com`. |
| `overlay/lib/yomihub/vpn/auto_tor.dart` | **Không có lỗi thật**; `connectTimedOut` chỉ bật khi `!hasTotalTimeout`. |
| `overlay/lib/yomihub/vpn/win/win_vpn.dart` | **Không có lỗi thật**; `WinProc.start` nhận `workingDirectory: p.dirname(_torExe)` khớp với `pluggable_transports\lyrebird.exe`, và kiểm tra `Managed proxy` + `failed at launch` thoát sớm đúng. |
| `overlay/test/yh_063_autotor_test.dart` | **Không có lỗi thật.** |
| `overlay/test/yh_074_blocked_playlist_test.dart` | **Không có lỗi thật** (lưu ý ca `403` đang assert `asked == 3`, sẽ cần cập nhật nếu sửa C-08). |
| `overlay/test/yh_074_cut_off_stream_test.dart` | **Không có lỗi thật** (test đếm regex `YomiWebPlayer(` trong mã nguồn dễ gãy khi tái cấu trúc, không phải lỗi runtime). |
| `overlay/test/yh_074_fell_back_test.dart` | **Không có lỗi thật** (thiếu ca tua tay về phút đầu như C-03). |
| `overlay/test/yh_074_film_download_test.dart` | **Không có lỗi thật** (chỉ kiểm media playlist qua bridge, chưa kiểm master playlist như C-06). |
| `overlay/test/yh_074_late_error_test.dart` | **Không có lỗi thật.** |
| `overlay/test/yh_074_mpv_folder_test.dart` | **Không có lỗi thật.** |
| `overlay/test/yh_074_seekbar_hover_test.dart` | **Không có lỗi thật.** |
| `overlay/test/yh_074_stall_watch_test.dart` | **Không có lỗi thật.** |

## 5. Chưa kiểm được trong lượt chỉ đọc
- Hành vi thực tế của commit `1539482` trên Windows và Android (chuyển YouTube sang `YomiWebPlayer` bên trong route của `AnimePlayerView` rồi bấm Back, xem có hết lỗi mất thanh điều hướng và kẹt ở Lịch sử như r15 không).
- Bộ lọc `AndroidManifest.xml` (`host=""` và `priority="-1"`) khi mở thật liên kết `mangayomi://add-repo` và callback OAuth Trakt/Simkl trên Android 14 (và Android 6).
- `Runtime.evaluate` với `userGesture: true` trên WebView2 của Windows khi nghe tiếng thật (báo cáo r15 ghi rõ chưa nghe được tiếng thật).
