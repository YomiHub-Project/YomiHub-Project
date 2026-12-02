# Bản vá cho 0.6.6 — REVIEW_r3 còn lại (V2, V3, V4, V8–V14)

**Không áp vào `overlay/`** (bản dựng 0.6.5 đang chạy). Mọi diff là unified diff so với `overlay/` hiện tại, đường dẫn `a/overlay/lib/...` — áp từ gốc dự án bằng `git apply audit/audit-0.6.5/copilot/patches_066/<tệp>.diff`.
**Chưa biên dịch, chưa chạy `flutter analyze`/test** (quy tắc brief). Chỉ có kiểm `git apply` (bên dưới). Chuỗi `tr()` mới chưa có bản dịch EN.

## Kết quả tự kiểm `git apply --check` (chạy 25/11/2026 ~07:00, từ gốc dự án, trên overlay thật — không áp thật)

| Tệp | Mục | Tệp bị sửa | `--check` trên overlay hiện tại |
|---|---|---|---|
| V2.diff | V2 | search/reverse_image_search.dart | exit 0 |
| V3.diff | V3 | backup/quick_backup.dart | exit 0 |
| V4.diff | V4 | backup/quick_backup.dart | **cần V3 trước** (tăng dần trên V3); áp tuần tự: exit 0 |
| V8.diff | V8 | cloud/cloud_backup_service.dart | exit 0 |
| V9.diff | V9 | cloud/cloud_backup_service.dart | exit 0 |
| V10.diff | V10 | cloud/cloud_backup_screen.dart + service (tempDir) | exit 0 |
| V11.diff | V11 | cloud/cloud_backup_service.dart | **cần V9 trước** (tăng dần); áp tuần tự: exit 0 |
| V12.diff | V12 | perf/updates_preload.dart | exit 0 |
| V13.diff | V13 | perf/updates_preload.dart | exit 0 |
| V14.diff | V14 | qr/qr_screen.dart | exit 0 |
| **ALL_066.diff** | tất cả | 6 tệp | exit 0 (một lần áp gộp, khuyên dùng) |

- Áp tuần tự `V2,V3,V4,V8,V9,V10,V11,V12,V13,V14` trên bản sao sạch (thư mục `_work/seq`, repo git tạm): cả 10 đều `--check` và áp exit 0; `git diff` tổng = ALL_066.diff.
- V4 và V11 khi áp **riêng** lên overlay hiện tại sẽ lỗi (ngữ cảnh chồng với V3/V9) — đã ghi ở trên; áp ALL hoặc đúng thứ tự.
- `git status --short overlay` ở gốc dự án: không có thay đổi (overlay không bị đụng).

## Nội dung từng bản vá

- **V2** — Hình thu nhỏ SauceNAO tải qua `IOClient(yomiDartHttpClient())` (cùng đường VPN/Tor với lúc tải lên) bằng widget `_SauceThumb` + `Image.memory`, thay `Image.network`. Mở link kết quả bằng `Uri.tryParse`, chỉ http/https.
- **V3** — `YomiQuickBackup.run` lấy `ProviderContainer` (`ProviderScope.containerOf`) ngay đầu hàm, trước mọi `await`; `targetDirectory` đổi chữ ký sang nhận `ProviderContainer` (chỉ `quick_backup.dart` gọi — đã `git grep`).
- **V4** *(sau V3)* — Nếu có dịch vụ đám mây bật tự động: toast "Đã sao lưu… Đang tải lên đám mây…", rồi toast kết quả thật (thành công / tên dịch vụ lỗi) khi `lastResults` đổi (người nghe một lần, tĩnh, không dùng `ref`). Không đụng `backup.dart`. Hạn chế: nếu một lần tải lên khác (tự động) hoàn tất trước, toast có thể phản ánh lần đó.
- **V8** — Drive 308 không có `Range` → gửi lại từ 0 (không phải `end`); 3 lần 308 không tiến triển liên tiếp → báo lỗi (hết vòng lặp vô hạn).
- **V9** — `_safeName()` (`p.basename` sau đổi `\`→`/`) cho mọi `download`: Drive, OneDrive, Dropbox, WebDAV, rclone, MediaFire, Telegram (7 chỗ; review chỉ nêu 5).
- **V10** — `_uploadNow` xóa tệp tạm trong `finally`; `_restore` xóa tệp tải về sau `performRestore`; `tempDir()` dọn tệp > 1 ngày một lần mỗi lần chạy. Cố ý **không** xóa ngay sau "Gửi sang ứng dụng khác" (ứng dụng nhận có thể chưa đọc xong tệp) — chỉ dọn theo tuổi.
- **V11** *(sau V9)* — `_client` thành `_TimeoutClient` (3 phút đến khi có header phản hồi, áp cho mọi `_client.*` và `_send`) + `pr.upload(...).timeout(20 phút)` trong `uploadInBackground`. Không sửa từng điểm gọi.
- **V12** — `yomiSwitchMap`: `onDone` (đóng khi nguồn và inner đều xong), `map` ném đồng bộ → `c.addError`, `old.cancel()` bắt lỗi, `onCancel` dùng `try/finally`, inner mới tạo khi đang pause được pause ngay.
- **V13** — Số thế hệ `_cacheGen`: chỉ lần `preloadUpdateChapters` mới nhất mới ghi `kUpdateMangaCache`.
- **V14** — Giới hạn QR theo byte UTF-8 `> 2331` (v40-M) thay cho `length > 2900`; thêm `import 'dart:convert'`; đổi thông báo thành "~2.300 byte".

## Đề xuất test (chưa viết/chạy)

1. **V8**: giả lập `http.Client` trả 308 không `Range` → phải gửi lại `Content-Range: bytes 0-…`; 3 lần liên tiếp → ném lỗi. (Cần tách `_client` có thể tiêm, hoặc test trên máy chủ giả cục bộ.)
2. **V9**: `_safeName('../x.backup')`, `'..\\x'`, `'a/b/c.backup'`, `''`, `'..'` → `x.backup`, `x`, `c.backup`, `yomihub_download.backup` ×2 (nên đưa ra hàm công khai `@visibleForTesting`).
3. **V12** (thêm vào `test/yh_065_log_fixes_test.dart`): (a) nguồn đóng → luồng đóng sau khi inner cuối xong; (b) `map` ném → `listen(onError)` nhận lỗi, luồng sống tiếp; (c) pause trong lúc đổi inner → không có sự kiện tới khi resume; (d) hai test sẵn có vẫn đạt (5000 sự kiện đồng bộ).
4. **V13**: hai lần gọi chồng, lần cũ chậm → `kUpdateMangaCache` giữ dữ liệu lần mới.
5. **V14**: chuỗi 2332 byte ASCII và 1200 ký tự tiếng Việt (>2331 byte) → hiện thông báo thay vì `QrImageView`.
6. **V3/V4**: widget test — bấm Sao lưu rồi dispose màn hình Thư viện giữa chừng → không ném `Cannot use "ref" after the widget was disposed`; toast đám mây hiện đúng.
7. **V2/V10/V11**: kiểm tay (bật VPN → thumbnail không lộ IP; tạo/tải lên/khôi phục → `yomihub_cloud` trống; rút mạng giữa lúc tải lên → hết 3 phút/20 phút báo lỗi, dịch vụ sau vẫn chạy).

## Điểm cần người duyệt lưu ý

- V3: `ProviderScope.containerOf(context, listen: false)` cần `context` còn gắn ở đầu `run` (đúng, nút vừa bấm).
- V11: timeout 3 phút áp lên `send` của PUT từng chunk Drive; kết nối rất chậm (chunk lớn) có thể cần nới.
- V12: `Stream.value` đồng bộ + nguồn `sync:true` được giữ; chưa chạy test thật — **chưa chạy thử**.
- Các mục `n*` (nhỏ) của REVIEW_r3 không thuộc phạm vi đợt này.
- `_work/` chứa bản gốc/bản sửa/repo git tạm để tạo diff (không xóa vì quy tắc; có thể chuyển vào `_to_delete/`). `_work/mkdiff.ps1` là script tạo diff.


## V15 — WebView2 Windows: lỗi ERR_PROXY_CONNECTION_FAILED (đợt 6, thêm 25/11)

- **Tệp**: `V15_webview_proxy.diff` (2 tệp: `overlay/lib/main.dart`, `overlay/lib/yomihub/vpn/vpn_service.dart`; +32/−1).
- **Nguyên nhân**: `windowsWebViewProxyArg()` (`vpn_service.dart:394-403`) chỉ xét *cài đặt* (scope WebView/trình duyệt + có dịch vụ bật), không xét dịch vụ đã chạy chưa; `main.dart:385-392` đặt `--proxy-server=http://127.0.0.1:<httpPort>` khi tạo WebView2 lúc khởi động (trước khi Xray/Tor kịp chạy, và không đổi được sau đó). Cổng đóng → mọi trang báo ERR_PROXY_CONNECTION_FAILED.
- **Sửa**: hàm mới `windowsWebViewProxyArgIfReady()` thử kết nối TCP tới `127.0.0.1:<httpPort>` (chờ tối đa 8 giây, mỗi 0,5 giây); chỉ khi cổng nhận kết nối mới trả đối số proxy, nếu không → `null` (mở trực tiếp) + ghi log cảnh báo. `main.dart` gọi hàm mới. `webViewProxyAtStart = null` nên `webViewNeedsRestart` (`vpn_service.dart:406`) vẫn đúng → màn hình VPN (`vpn_screen.dart:210`) hiện gợi ý khởi động lại để dùng proxy.
- **Kiểm**: `git apply --check` chạy ở gốc repo và trong `overlay/` → exit 0 (25/11/2026). Chưa chạy dart/flutter (quy tắc) nên **chưa biên dịch/chạy thử**.
- **Lưu ý**: khởi động chậm tối đa 8 giây khi bật VPN cho WebView mà dịch vụ không lên; cổng mở không đảm bảo Xray đã có outbound hoạt động (chỉ chống lỗi cổng đóng). Cách tạo diff: `_work/v15/{a,b}`.
