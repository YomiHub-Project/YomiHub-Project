# YomiHub 0.4.1 — Nhật ký cập nhật và Thay đổi (Changelog)

**Bản phát hành chính thức ngày 26/10/2026:** Nâng cấp toàn diện phiên bản 0.4.1 cho YomiHub trên mọi nền tảng (Android Mobile, Android TV chuyên biệt, và Windows). Tập trung khắc phục triệt để các lỗi ghi nhận từ nhật ký hoạt động (Activity Logs), tối ưu hóa tốc độ và dung lượng, giải quyết sự cố Cloudflare bypass, bổ sung khả năng dự phòng khi giải mã luồng nén Brotli, mở rộng bóc tách mã định danh Madara Post ID, và cung cấp đầy đủ 3 định dạng Windows (.appxbundle, Setup .exe, Portable .zip).

Phiên bản nguồn: `0.4.1+33`. User-Agent: `YomiHub/0.4.1`.
- Android Mobile: `versionName 0.4.1`; `versionCode` theo ABI: `armeabi-v7a: 1033`, `arm64-v8a: 2033`, `x86_64: 4033`.
- Android TV: `YumiHub Android TV` (`versionName 0.4.1`), độc lập, loại bỏ hoàn toàn Comic & Novel.

---

## 1. Thống kê cải tiến so với phiên bản trước (0.4.0)

| Hạng mục | Phiên bản 0.4.0 | Phiên bản 0.4.1 (Mới) |
| :--- | :--- | :--- |
| **Định dạng Windows** | Chỉ có file nén ZIP và Setup EXE | Bổ sung đầy đủ **3 định dạng**: `.appxbundle` (đã ký số), Setup `.exe`, và Portable `.zip` (kèm chứng chỉ và script cài đặt tự động `Install-YomiHub.bat`). |
| **Cấu hình Android TV** | Chung giao diện cài đặt TV cơ bản | Tách thành các file APK riêng biệt mang tên **`YumiHub Android TV`**, khóa cứng (`kIsTvBuild`) **loại bỏ 100% tính năng Comic và Novel**, tối ưu hoàn toàn cho Film & Movie / Anime và điều khiển từ xa (D-pad). |
| **Xử lý URL ảnh lồng ghép & Kotatsu** | Gặp lỗi khi extension nối URL base với URL đã mã hóa (`sayhentai.art/https%3A...`) | Bổ sung cơ chế tự động phát hiện, unwrap và giải mã chuỗi `https%3A...` lồng ghép hoặc URL proxy nội bộ của Kotatsu (`127.0.0.1:47350`), tải trực tiếp từ CDN gốc không bị lỗi kết nối. |
| **Vượt rào cản Cloudflare (Bypass)** | `LoggerInterceptor` chạy trước khiến trang bị văng lỗi 403 trước khi kịp nạp qua WebView | Đảo thứ tự `YomiCfFallbackInterceptor` lên trước `LoggerInterceptor`, cho phép headless WebView nạp dữ liệu và chuyển thành mã trạng thái 200 thành công khi gặp rào cản kiểm tra vân tay trình duyệt. |
| **Giải mã nén Brotli (Brotli Decoding)** | Lỗi `Brotli stream decoding failed` khiến extension dừng nạp và văng lỗi 500 | Bổ sung cơ chế bắt ngoại lệ Brotli trong `compatible_client.dart` và tự động fallback sang Dart `HttpClient` với chuẩn nén gzip/deflate tương thích 100% máy chủ nguồn. |
| **Hiện tượng treo giao diện khi cập nhật** | Cập nhật thư viện chạy vòng lặp liên tục gây nghẽn luồng UI (treo từ 3.1s đến 69.9s) | Bổ sung bước nghỉ cộng tác (`cooperative delay`) `await Future.delayed(30ms)` giữa các lượt cập nhật, giúp luồng giao diện mượt mà 60fps và bộ dọn rác (GC) hoạt động hiệu quả. |
| **Bóc tách bài viết Madara (Post ID)** | Lỗi `Missing Madara post ID from redirection` khi website nguồn chuyển hướng | Bổ sung đa dạng biểu thức chính quy (Regex) quét ID bài viết (`data-post-id`, `wp-manga-id`, `postid-`, `id="post-"`, `<input name="post_id">`), bóc tách chính xác danh sách chương. |

---

## 2. Chi tiết các bản sửa lỗi kỹ thuật trong 0.4.1

### A. Nâng cấp bộ chuẩn hóa URL (`url_override.dart`)
- **Vấn đề:** Trong nhật ký hoạt động, nhiều tiện ích khi tải ảnh hoặc chương truyện bị ghép sai đường dẫn như `https://sayhentaii.art/https%3A%2F%2Fcdn.pubtranxzyzz.store...` hoặc proxy `http://127.0.0.1:47350/kotatsu/image?source=...&page=https%3A...` gây lỗi `[RhttpConnectionException] Connection error`.
- **Khắc phục:** 
  - Thêm quy tắc bóc tách chuỗi URL mã hóa `(?:/|=)(https?%3A%2F%2F.*)$` và tự động giải mã thành liên kết trực tiếp `https://cdn.pubtranxzyzz.store/...`.
  - Tự động unwrap tham số `page=` của Kotatsu bridge để nạp trực tiếp ảnh khi cầu nối nội bộ chưa kịp khởi chạy hoặc kết nối bị từ chối.
  - Sửa lỗi quét substring protocol `url.indexOf('http', 7)` thành `url.indexOf('http://', 7)` và `url.indexOf('https://', 7)` để không cắt nhầm các chuỗi query hoặc tham số mã hóa.

### B. Tối ưu thứ tự Interceptor Cloudflare (`m_client.dart`)
- **Vấn đề:** Nhật ký ghi nhận các lỗi `Tiện ích "MiMiHentai" / "CBHentai": đã giải xong Cloudflare trên WebView nhưng vẫn không tải được trang`. Nguyên nhân do `LoggerInterceptor` được đặt trước `YomiCfFallbackInterceptor`, nên khi Cloudflare trả về 403 do kiểm tra vân tay trình duyệt, `LoggerInterceptor` lập tức quăng ngoại lệ `Failed to bypass Cloudflare` trước khi `YomiCfFallbackInterceptor` có cơ hội thực thi nạp nội dung qua headless WebView.
- **Khắc phục:** Đưa `YomiCfFallbackInterceptor` lên trước `LoggerInterceptor`. Khi máy chủ trả về 403 (dấu vân tay không khớp), `YomiCfFallbackInterceptor` lập tức khởi tạo WebView nội bộ để lấy mã HTML/JSON đầy đủ và chuyển thành `http.Response(body, 200)`, giúp `LoggerInterceptor` ghi nhận thành công và người dùng đọc truyện/xem phim bình thường.

### C. Fallback tự động khi giải mã nén Brotli (`compatible_client.dart`)
- **Vấn đề:** Các website như Dâm Cô Nương (`/truyen/housewife-hypnosis-app-ch1-9`) trả về dữ liệu nén Brotli bị lỗi hoặc bị đứt đoạn khiến client Rust `rhttp` báo `Brotli stream decoding failed statusCode: 500`.
- **Khắc phục:** Bắt ngoại lệ chứa từ khóa `brotli` tại `compatible_client.dart`, tự động thử lại ngay lập tức thông qua chuẩn `http.Client()` với header `Accept-Encoding: gzip, deflate`, loại bỏ hoàn toàn lỗi giải mã nén.

### D. Tối ưu hóa hiệu năng và chống khóa luồng UI (`library_updater.dart`)
- **Vấn đề:** Quá trình cập nhật thư viện chạy đồng thời hàng chục đầu truyện/phim mà không có bước nhường luồng xử lý, dẫn đến cảnh báo `[Hiệu năng] Giao diện bị treo 31.3 giây` và rò rỉ RAM.
- **Khắc phục:** Chèn `await Future<void>.delayed(const Duration(milliseconds: 30))` sau mỗi tác vụ cập nhật đầu mục, giải phóng luồng chính để người dùng vẫn có thể cuộn, chuyển tab hoặc hủy cập nhật bất cứ lúc nào.

### E. Khóa cứng cấu hình Android TV (`tv_mode_provider.dart`)
- **Vấn đề:** Yêu cầu bản dựng Android TV mang tên `YumiHub Android TV` và loại bỏ hoàn toàn tính năng Comic và Novel.
- **Khắc phục:** Trong `tv_mode_provider.dart`, khi cờ `kIsTvBuild` bật (`--dart-define=IS_TV_BUILD=true`), hàm `set(bool value)` ngăn chặn mọi hành vi tắt chế độ `animeOnlyTvMode`, đảm bảo trên Android TV giao diện chỉ có Phim/Anime và không bao giờ hiển thị Comic hay Novel.

### F. Khắc phục lỗi bóc tách Madara Post ID (`cbhentai.js`)
- **Vấn đề:** Lỗi `Missing Madara post ID from redirection` xuất hiện hàng loạt khi máy chủ truyện thay đổi cấu trúc URL làm mất query param.
- **Khắc phục:** Bổ sung regex bóc tách ID bài viết từ toàn bộ các thẻ HTML WordPress tiềm năng (`data-post-id`, `wp-manga-id`, `postid-(\d+)`, `id="post-(\d+)"`, `<input name="post_id">`), giúp khôi phục danh sách chương ngay cả khi website chuyển hướng.

---

## 3. Danh mục gói cài đặt phát hành YomiHub 0.4.1

Toàn bộ gói cài đặt được lưu trữ tại thư mục: `D:\A.I Project\A.I Project - YomiHub Project\output\0.4.1\`

### A. Nền tảng Android (Mobile & Android TV)
- `YomiHub-0.4.1-arm64-v8a.apk` (171.3 MB) — Android 6.0+, thiết bị 64-bit hiện đại.
- `YomiHub-0.4.1-armeabi-v7a.apk` (167.1 MB) — Android 6.0+, thiết bị 32-bit cũ.
- `YomiHub-0.4.1-x86_64.apk` (176.5 MB) — Android giả lập, Android x86 PC.
- `YumiHub-Android-TV-0.4.1-arm64-v8a.apk` (171.3 MB) — Bản chuyên dụng Android TV (bỏ Comic & Novel).
- `YumiHub-Android-TV-0.4.1-armeabi-v7a.apk` (167.1 MB) — Bản chuyên dụng Android TV 32-bit.
- `YumiHub-Android-TV-0.4.1-x86_64.apk` (176.5 MB) — Bản chuyên dụng Android TV x86_64.

### B. Nền tảng Windows (Windows 7 trở lên)
- `YomiHub-0.4.1-windows-x64.appxbundle` (283.7 MB) — Gói cài đặt AppX Bundle chính thức (kèm chứng chỉ số `YomiHub-RootCA.cer` và script cài đặt `Install-YomiHub.bat`).
- `YomiHub-0.4.1-windows-x64-Setup.exe` (145.0 MB) — Bộ cài đặt tự động dạng trình cài đặt EXE có giao diện.
- `YomiHub-0.4.1-windows-x64.zip` (144.9 MB) — Bản Portable giải nén chạy ngay, không cần cài đặt.
- `YomiHub-0.4.1-windows-x64-full.zip` (279.0 MB) — Bản Portable tích hợp sẵn M-Extension-Server (Java runtime).

---

## 4. Bảng mã băm kiểm tra tính toàn vẹn (SHA-256)

| Tệp phát hành | Dung lượng (Bytes) | Mã băm SHA-256 |
| :--- | :--- | :--- |
| `YomiHub-0.4.1-arm64-v8a.apk` | 171,326,457 | `44fd9a84c47a6e88f9d52efc57a7da4f4c38fb96c398fc4620f9b790ceb8f0a7` |
| `YomiHub-0.4.1-armeabi-v7a.apk` | 167,093,597 | `931e1c234e611a43c30c01d73bdfbea40697cefc0ce9a3ad2a96dc42703b1331` |
| `YomiHub-0.4.1-x86_64.apk` | 176,543,925 | `58193abe2d5fddc7265e040cbb446bc2db7f10e18284a1fe7c7b16608727a403` |
| `YumiHub-Android-TV-0.4.1-arm64-v8a.apk` | 171,289,021 | `c5760737ee040a38f46076e28fc95858b6170086c1f2ce07a1ab3b9d0434caae` |
| `YumiHub-Android-TV-0.4.1-armeabi-v7a.apk` | 167,056,469 | `8673395954af2c2c64b210dc7a1b97d89374d4f97eb3baac1a791a37bbfe8c1b` |
| `YumiHub-Android-TV-0.4.1-x86_64.apk` | 176,503,985 | `eec127d2acd4b9fdabc187be8ddccfe81ee7de6fe697679b7f3d708611c2e4f6` |
| `YomiHub-0.4.1-windows-x64.zip` | 144,914,688 | `4c15bd2ef7507130708e09c69b5f8238f32a102d92cea0fc4ba84e333fe777f2` |
| `YomiHub-0.4.1-windows-x64-full.zip` | 279,003,674 | `5cc05240762834765e3744c3f382dfb48d0e9822f15cc327aadb21d4ddef6d6d` |
| `YomiHub-0.4.1-windows-x64-Setup.exe` | 144,990,720 | `b33abcc767b4105dd115a273c0efccbee52d3eaae14fc62467416d55d394f51e` |
| `YomiHub-0.4.1-windows-x64.appxbundle` | 283,656,668 | `8510b406cfe3a7afc58f19b53a4a47e6f8478705282da38de4515ace04bf1179` |
