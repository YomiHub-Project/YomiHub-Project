# Tri thức dự án YomiHub

Những điều cần biết để hiểu dự án trước khi đụng vào mã: sản phẩm là gì, giới hạn nào là thật, quyết định nào đã chốt. Kiến trúc mã ở 01, bài học lỗi ở 04, quy tắc ở 07. Tệp này viết lần đầu ngày 23/12/2026 (0.7.4).

## 1. Sản phẩm
| Tên gói | Nền tảng | Phạm vi |
|---|---|---|
| YomiHub | Android 7.0+, Android 6.0 (APK `android6` riêng), Windows 10/11 x64 | Đầy đủ: Truyện, Phim, Tiểu thuyết, Google Play Books, Booru, Tủ Sách |
| YomiHub Android TV | Android TV 7.0+ | Chỉ phim/anime. Không có Comic, Novel, Google Play Books, Booru, Ebook & PDF, Tủ Sách |
| YomiHub Samsung TV | Tizen 3.0+ (TV đời 2017+), web app `.wgt` viết ES5 | Chỉ phim/anime, mã riêng ở `tizen/`, không dùng mã Flutter |

Tên trên TV là **YomiHub**, giống mọi bản khác (chủ dự án chốt 31/12/2026; bản 0.7.6 trở về trước ghi nhầm "YumiHub"). Mã nội bộ `yomihubTV1.YumiHubTV`, khóa `yumihub_tv_*` và biến `Yumi*` giữ nguyên, đổi là mất dữ liệu người dùng. Ứng dụng không kèm sẵn nội dung: người dùng tự thêm kho tiện ích.

## 2. Quyết định của chủ dự án còn hiệu lực
- Windows chỉ dựng **10/11 x64** (chốt lại 23/12/2026). Windows 7/8, x86, ARM ghi là giới hạn trong README.
- Bản TV khoá cứng phần không phải phim. Riêng APK điện thoại chạy trên TV **giữ** công tắc "Anime-only TV layout", vì máy có thể bị nhận nhầm là TV. Không áp bản vá `c4_runtime_tv_hide.patch`.
- Logo là ảnh gốc của chủ dự án, giữ tấm nền trắng. Không vẽ lại, không xoá nền.
- Mọi lựa chọn trong bộ lọc tiện ích là ô chọn.
- "Mẫu Thư Viện" và "Mẫu Extension" bật mặc định ở cả 3 kiểu giao diện, có công tắc về bố cục cũ.
- 0.7.4: không dùng GitHub Copilot; Google Antigravity chỉ điều khiển qua cửa sổ ứng dụng, không qua dòng lệnh.

## 3. Giới hạn thật, không phải việc bỏ sót
| Việc | Vì sao chưa làm được |
|---|---|
| Đăng nhập OneDrive/Dropbox/TeraBox không cần Client ID | Chờ nhà cung cấp duyệt ứng dụng của chủ dự án |
| Tiện ích vBook mã hóa | Tác giả mã hóa để chỉ chạy trong ứng dụng vBook |
| CAPTCHA của Cloudflare | Người dùng tự giải trong WebView; ứng dụng không vượt hộ |
| AirDrop thật | Giao thức riêng của Apple; YomiHub chỉ có chia sẻ qua mạng LAN |
| Một số nguồn trên Android 6 | TLS của hệ điều hành quá cũ |
| Samsung TV chưa có trên Samsung Apps | `.wgt` chỉ cài được trên TV có DUID trong chứng chỉ ký |
| Giao diện Mangayomi 0.9.96 nguyên khối | Cần Flutter 3.50 |

## 4. Dữ liệu và luồng nền
- **Isar** giữ truyện, chương, lịch sử, cập nhật, nguồn. **Hive** (`yomihub_prefs`…) giữ cài đặt riêng của YomiHub.
- Isar chỉ có một khoá ghi cho mọi isolate. `writeTxnSync` trên luồng giao diện sẽ đứng chờ nếu isolate khác đang ghi; dùng `isar.writeTxnQ`.
- `watch()` của Isar đọc lại **toàn bộ** kết quả sau mỗi lần ghi. Danh sách lớn cần gộp thay đổi (`yhCoalescedWatch`) hoặc đọc theo cửa sổ.
- Không truy vấn CSDL trong `build()`.
- Tiện ích gồm nhiều loại (Mangayomi JS/Dart, Mihon/Aniyomi APK, Kotatsu, vBook, LNReader, IReader, Aidoku), mỗi loại một bộ chạy trong `lib/eval/`. Lỗi của một nguồn thường nằm ở trang web nguồn: thử nguồn khác cùng loại trước khi sửa bộ chạy.

## 5. Chữ và ngôn ngữ
- Chuỗi mới dùng `tr('…')` với khoá là câu tiếng Việt, và phải có trong **mọi** tệp `overlay/assets/yomihub_i18n/*.json` (66 tệp ngày 23/12/2026; con số 18 trong tệp 01 là của 0.5.9).
- Giữ nguyên tham số `{p0}`, `{p1}` trong bản dịch.

## 6. Repo liên quan (tổ chức `YomiHub-Project`)
- `YomiHub-Project`: mã chính và Release. `Yomi-Website`: trang giới thiệu, tải về, hướng dẫn. `Yomi-Logo`: ảnh gốc.
- 7 repo plugin tính năng: Bộ lọc, Truyện tranh, Phim, Tiểu thuyết, Booru, Tủ Sách, Yomi-VPN. Ứng dụng vẫn dựng từ mã chính.
- `Yomi-VPN` nay cũng là ứng dụng riêng: khi đồng bộ plugin chỉ được động vào `source/` và `SOURCE_MAP.md`.

## 7. Tìm yêu cầu ở đâu
1. Yêu cầu trực tiếp của chủ dự án trong phiên.
2. Hai Google Sheet: "Feature Check" (tính năng cần có) và "YomiHub Update" (việc mỗi bản). Nội dung đã chép đủ kèm tình trạng ở tệp 19.
3. GitHub Issues, thường kèm nhật ký ứng dụng.
4. Mục bàn giao mới nhất trong 11 và mục 1 của `TECHNICAL_UPDATE_NOTES.md`.

Trước khi kết luận "chưa có", hãy xem danh sách tính năng ở 18 rồi tìm trong mã: nhiều dòng trong sheet đã làm từ bản trước.

## 8. Tri thức kỹ thuật bền vững từ 0.7.6 (31/12/2026)

### 8.1. Trạng thái kho nguồn tham khảo (kiểm trực tiếp 31/12/2026)
- **Đã chết (`HTTP 404`, không dựa vào upstream nữa):** `kodjodevf/mangayomi`, `kodjodevf/M-Extension-Server`, `kodjodevf/m_extension_server`, `tachiyomiorg/tachiyomi` (và `eyeo/adblockpluscore`). Trong `github_projects.dart` (từ r3 `R.patch`): các liên kết Mangayomi chuyển về `https://mangayomi.org/`, `M-Extension-Server` chuyển sang `https://github.com/1Selxo/M-Extension-Server`.
- **Đã lưu trữ (`ARCHIVED` — chỉ đọc tham khảo, không kỳ vọng cập nhật):** `xgi/houdoku`, `xgi/tiyo`, `uBlock-LLC/uBlock`, `KotatsuApp/Kotatsu` (lưu trữ 11/2025).
- **Kho tiếp nối / đang hoạt động đáng theo dõi:** `1Selxo/M-Extension-Server` (fork MES), `yomihon/yomihon` (`Apache-2.0`, liên kết GitHub gốc của Yomihon ngoài `miyomi.app`), `meesam4687/zenbu` (`Apache-2.0`, Flutter/Dart, cùng cầu nối Mangayomi & HLS loopback proxy), `Kotatsu-Redo/Kotatsu-Redo` (tiếp nối Kotatsu), `mihonapp/mihon` (tiếp nối Tachiyomi), `NuvioMedia/NuvioMobile` (`GPL-3.0`, chỉ học kiến trúc HLS/watchdog/PiP), `Aidoku/Aidoku` (`GPL-3.0`, mẫu gộp challenge Cloudflare theo host).
- **Cấm chép mã (bản quyền / đóng nguồn):** `drewk312/VantaMusic` (`All Rights Reserved`); `Darkrai9x/vbook-extensions`, `kychitoge/vbook-ext`, `widget-js/widgets`, `AdguardTeam/AdGuardForAndroid` (thiếu SPDX / `NONE`); app chính `vBook` và `Tachimanga` (mã nguồn đóng).

### 8.2. Nghỉ tăng dần Cloudflare (`CfBackoff.foreground` vs `CfBackoff.instance`)
- `overlay/lib/yomihub/cloudflare/cf_backoff.dart` tách **hai** bộ theo dõi riêng (thuần Dart, **không** tự vượt hay giải CAPTCHA):
  - `CfBackoff.instance`: thang `1 → 2 → 5 → 10 → 30 phút` cho các tác vụ nền (`LibraryUpdater`, tải ảnh bìa im lặng, v.v.) để tránh spam log/request (`CBHentai`, `b-cdn.net`).
  - `CfBackoff.foreground`: thang cố định `1 phút` cho thao tác người dùng đang trực tiếp xem/kiểm tra — tránh việc một ảnh bìa bị từ chối ở nền làm khoá oan người dùng tới 30 phút.
- `CfBackoff.clearBoth(key)` xoá cả hai bộ khi người dùng xác minh xong hoặc thử lại thủ công; `CfBackoff.isChallengeError(error)` chỉ khớp dấu hiệu challenge thật (`cloudflare|turnstile|cf_clearance|cf-mitigated|failed to bypass`), không coi mọi lỗi `403` đơn lẻ (có thể của riêng 1 bộ) là chặn Cloudflare toàn host.

### 8.3. Lỗ hổng truststore `PKIX` trên M-Extension-Server Windows (Java 21)
- `YomiExtraRoots` chỉ mở rộng `SecurityContext.defaultContext` của **Dart**, không tác động tới tiến trình JVM (OpenJDK 21) của M-Extension-Server trên Windows (`overlay/lib/yomihub/mes/yomi_mes.dart`).
- Cách sửa an toàn đã áp trong `_winTrustArgs(dataDir)` (`yomi_mes.dart:363-412`): chép `jre/lib/security/cacerts` sang `dataDir/cacerts-yh1-<length>` (mỗi JRE tạo 1 lần), dùng `keytool.exe -importcert` nhập thêm `root-ye` và `root-yr` từ `YomiExtraRoots.pems` (tạo tệp đánh dấu `.none` nếu JRE đã có sẵn), rồi truyền `-Djavax.net.ssl.trustStore=<shortPath>`. Tuyệt đối **không** dùng `X509TrustManager` bỏ qua xác thực TLS. Kèm `scripts/build/strip_mes_jar.py` cắt bớt thành phần không dùng trong JAR.

### 8.4. Kiến trúc trình phát chung `yhweb:` và ràng buộc ES5 cho Chromium 44
- Từ `0.7.6`, máy chủ thường và máy chủ web (`yhweb:`) dùng chung một màn `AnimeStreamPage`: `YomiWebEngine extends PlatformPlayer implements NativePlayer` (`overlay/lib/yomihub/player/web_engine.dart`) dùng `noSuchMethod` để nuốt lệnh chỉ có ở `mpv`, `YomiWebVideoController` thay lớp khung hình gốc, và `YomiWebSurface` (`web_player.dart`) giữ cố định dưới các lớp nút (`IgnorePointer` khi `web.showsFilm`).
- `overlay/lib/yomihub/player/web_subtitles.dart` là bộ đọc SRT/WebVTT/ASS thuần Dart (chạy qua `compute`, áp dụng đúng quy ước `mpv`: `t_cue = (position - delay) / speed`).
- **Ràng buộc bắt buộc cho mọi JS tiêm vào WebView (`_frameScript`, `watchResumeDialog()`):** WebView hệ thống trên Android 6.0 là **Chromium 44** — bắt buộc viết **ES5 thuần** (`var`, `function`, không `let`/`const`, arrow function, `for..of`, `.find`, `.includes`, template literal, spread `...`), và luôn rẽ nhánh khi `v.play()` không trả `Promise` (dùng `setTimeout(..., 350)` kiểm `v.paused`).

### 8.5. Quy trình đa ngôn ngữ `i18n_076*.json` (66 tệp, không có `vi.json`)
- Thư mục `overlay/assets/yomihub_i18n/` có **66 tệp JSON** và **không có `vi.json`** (tiếng Việt là chuỗi nguồn trong `tr('...')` — không thêm khoá `"vi"` vào JSON gom bản dịch).
- Các đợt tác nhân xuất bản dịch ra tệp tạm trong `OUT` để Claude kiểm rồi gộp (không tự sửa trực tiếp 66 JSON):
  - `i18n_076.json`: 66 × 20 = 1.320 mục (từ r1 C/D + r2).
  - `i18n_076_r3.json`: 66 × 8 chuỗi `scopeNote` (**24 ngôn ngữ dịch bản địa, 42 ngôn ngữ tạm fallback tiếng Anh** — cần rà soát bản địa khi hoàn thiện).
  - `i18n_076_r4.json`: 66 × 4 = 264 mục cho trình phát chung.
  - Chuẩn kiểm: khớp 66/66 stem, giữ nguyên placeholder (`{n}`, `{p0}`), UTF-8 không BOM, LF, không ký tự `U+00AD`.

### 8.6. Quy trình bản vá Antigravity `/swarm` (`OUT/patches/*.patch`)
- Đầu ra mã của Antigravity đặt tách biệt tại `audit/audit-<ver>/antigravity/patches/*.patch` (UTF-8 không BOM, LF), đảm bảo tệp rời nhau giữa các nhóm song song và không chạm tệp cấm mà Claude đang sửa.
- Tác nhân Antigravity trong quy trình này **chỉ đọc/tạo patch** — không chạy `flutter`/`dart`/`gradle`/`adb`/máy ảo, không `git commit`/`push`/`apply`, không sửa trực tiếp `overlay/` hay `A.I Brain - Second Brain/`. Do đó mọi kiểm thử runtime/biên dịch phải được Claude chạy sau khi `git apply --check` / áp patch.
- Tài liệu nháp và báo cáo rà soát (`N_REVIEW_*`, `O_REVIEW_*`, `Y_REVIEW_*`, `Z_SETTINGS_PARITY_*`, `C6_BRAIN_DRAFT_*`) dùng dấu `<<CHO_CLAUDE: ...>>` cho số liệu chưa đo; không bao giờ ghi `"Đạt"` khi chưa chạy thực tế.
