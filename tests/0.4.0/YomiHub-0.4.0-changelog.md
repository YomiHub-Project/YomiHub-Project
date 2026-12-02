# YomiHub 0.4.0

**Bản phát hành chính thức cập nhật ngày 26/10/2026:** Nâng cấp toàn diện phiên bản 0.4.0 với các bản sửa lỗi hệ thống quan trọng, xử lý triệt để các lỗi Crash/Null safety, chuẩn hóa đường dẫn mạng cho toàn bộ tiện ích mở rộng (Extensions), tối ưu hóa trải nghiệm đọc và phát video, cùng các gói cài đặt hoàn chỉnh cho Windows và Android (bao gồm cả bản chuyên dụng cho Android TV).

Phiên bản nguồn: `0.4.0+32`. Android: `versionName 0.4.0`; `versionCode` theo ABI: `armeabi-v7a: 1032`, `arm64-v8a: 2032`, `x86_64: 4032`.

---

## 1. Các cải tiến và sửa lỗi chi tiết

### Sửa lỗi Crash do Null Check Operator (`Null check operator used on a null value`)
- **Nguyên nhân:** Khi duyệt thư viện hoặc hiển thị danh sách truyện/phim với dữ liệu thiếu hoặc đang đồng bộ, các trường `entry.name!` và `entry.source!` bị ép kiểu không an toàn (`!`), gây lỗi văng ứng dụng `/MangaLibrary: Null check operator used on a null value`. Tương tự, nút tiếp tục đọc (`continue_reader_button.dart`) bị văng khi `entry.id == null` hoặc danh sách chương trống nhưng vẫn gọi `.first`.
- **Khắc phục:**
  - Thay thế toàn bộ toán tử non-null assertion bằng toán tử null-safe fallback `entry.name ?? ''` và `entry.source ?? ''` trong `library_gridview_widget.dart`.
  - Thêm điều kiện kiểm tra bảo vệ `if (entry.id == null) return;` và kiểm tra `entry.chapters.isNotEmpty` trước khi truy cập phần tử đầu tiên.
  - Bảo vệ màu chữ `textTheme.bodySmall?.color` trong `library_app_bar.dart` và `library_body.dart` để tránh lỗi null typography trên một số theme hệ thống.

### Chuẩn hóa URL mạng và xử lý URL tương đối trong Extensions (`relative URL without a base`)
- **Nguyên nhân:** Một số extension Dart và JavaScript trả về đường dẫn tương đối (ví dụ `/manga/detail/123` hoặc `images/ch1/01.jpg`), thiếu dấu gạch chéo sau tên miền (như `mimihentai.net24403`), lặp giao thức `https://https://`, hoặc thiếu scheme. Khi gọi qua thư viện `rhttp` (Rust `reqwest`), hệ thống bị crash với ngoại lệ `[RhttpUnknownException] relative URL without a base`.
- **Khắc phục:**
  - Xây dựng bộ chuẩn hóa đường dẫn `YomiUrlOverride.sanitizeUrl(rawUrl, {baseUrl, headers})`:
    - Tự động tách và chèn dấu gạch chéo cho tên miền bị nối liền với số định danh (như `domain.net12345` -> `domain.net/12345`).
    - Khử trùng lặp giao thức kép (ví dụ `https://https://` -> `https://`).
    - Bù đắp giao thức cho URL dạng protocol-relative (`//domain.com/...` -> `https://domain.com/...`).
    - Tự động gắn kết `baseUrl` từ `Source`, header `Referer`, hoặc header `Host` khi gặp đường dẫn tương đối bắt đầu bằng `/` hoặc tên tệp.
  - Tích hợp bộ chuẩn hóa vào toàn bộ các tầng mạng:
    - `HttpBridge` (`eval/dart/bridge/http.dart`) và `DartService` (`eval/dart/service.dart`).
    - `MClientWrapper` (`services/http/m_client.dart`).
    - Rust client `CompatibleClient` (`services/http/rhttp/src/client/compatible_client.dart`).
    - Trình thông dịch JavaScript `eval/javascript/http.dart`.

### Khắc phục lỗi Resume Video và tối ưu hóa lưu vị trí xem
- **Nguyên nhân:** Khi mở video đang xem dở, trình phát MPV khởi tạo và phát sự kiện vị trí đệm `00:00.000` đến `00:00.400` trước khi tải xong metadata. Lắng nghe vị trí này vô tình ghi đè vị trí đang xem dở (ví dụ `00:41.400` bị đè thành `00:00.400`). Ngoài ra, khi thoát trình phát hoặc tạm dừng, tác vụ lưu vị trí bất đồng bộ có thể bị hủy bởi Flutter navigation pop.
- **Khắc phục:**
  - Trong `anime_player_view.dart`, bổ sung cờ `_isResuming` và bộ kiểm tra bảo vệ tại `_setCurrentPosition` và `_setCurrentAudSub`, ngăn không cho vị trí đệm ban đầu (< 1s) ghi đè vị trí mục tiêu.
  - Cập nhật hàm `doSeek(bool force)` để tự động thử lại lệnh seek khi MPV báo cáo duration hợp lệ hoặc bắt đầu phát.
  - Trong `anime_player_controller_provider.dart`, chuyển lệnh lưu chương khi tạm dừng hoặc đóng trình phát (`save == true`) sang `chapterRepository.saveSync(ep)`, đảm bảo vị trí xem được ghi ngay lập tức vào cơ sở dữ liệu Isar.

### Đồng bộ bố cục hiển thị tab Lịch sử Thư viện
- **Nguyên nhân:** Tab Lịch sử trong màn hình Thư viện (`library_screen.dart`) hiển thị dạng lưới nhưng không đồng bộ cài đặt hiển thị của người dùng (chế độ Lưới Thoải Mái - Comfortable Grid vs Lưới Thu Gọn - Compact Grid).
- **Khắc phục:** Truyền thuộc tính `isComfortableGrid` từ cấu hình thư viện sang `HistoryTab`, đảm bảo khoảng đệm và thông tin hiển thị của thẻ lịch sử đồng nhất với các danh mục khác.

### Tối ưu hóa hiệu năng màn hình Hợp nhất nội dung (Content Merge)
- **Nguyên nhân:** Khi quét và gom cụm các bộ truyện trùng lặp trong thư viện có quy mô lớn, việc lặp qua toàn bộ danh sách manga trên giao diện chính gây hiện tượng giật/đơ UI (micro-stutter).
- **Khắc phục:**
  - Tối ưu hóa hàm `_loadMergedMangas` bằng cách đọc trực tiếp danh sách `mergedMangaIds` từ `YomiPrefs`.
  - Bổ sung bước giải phóng luồng giao diện cộng tác `await Future<void>.delayed(Duration.zero)` trong các vòng lặp phân cụm, loại bỏ hoàn toàn hiện tượng đóng băng màn hình.

---

## 2. Kiểm thử và Xác minh Chất lượng

- **Kiểm thử tự động (Unit & Regression Tests):**
  - Tạo mới bộ kiểm thử hồi quy `test/yh_040_test.dart` gồm 8 bài test chuyên sâu:
    - `testNullSafeNameAndSource`: Kiểm tra an toàn khi `name` hoặc `source` null.
    - `testContinueButtonNullIdAndEmptyChapters`: Kiểm tra an toàn nút tiếp tục đọc khi ID null hoặc danh sách chương trống.
    - `testMissingSlashSanitization`: Kiểm tra tự động sửa tên miền dính liền số.
    - `testDoubleProtocolSanitization`: Kiểm tra khử trùng lặp `https://https://`.
    - `testRelativeUrlResolutionWithBase`: Kiểm tra gắn kết URL tương đối với base URL.
    - `testProtocolRelativeUrlResolution`: Kiểm tra gắn `https:` cho URL bắt đầu bằng `//`.
    - `testMergeOptimizationDirectIds`: Kiểm tra đọc ID hợp nhất trực tiếp từ Preferences.
    - `testMangaConstruction`: Kiểm tra khởi tạo mô hình `Manga` với `sourceId`.
  - Toàn bộ các bộ kiểm thử tự động của dự án đều vượt qua 100%:
    - `yh_040_test.dart`: 8/8 PASSED.
    - `yh_039_test.dart`: 7/7 PASSED.
    - `yh_039_merge_test.dart`: 5/5 PASSED.
    - `yh_039_player_test.dart`: 5/5 PASSED.
    - `yh_039_epub_test.dart`: 3/3 PASSED.
    - `yh_039_mpv_snapshot_test.dart`: 5/5 PASSED.
    - `yh_039_repositories_test.dart`: 2/2 PASSED.
    - `yh_repos_test.dart`: PASSED.
  - Tổng cộng tất cả các bài kiểm thử: **Đạt 100% (Exit Code 0)**.

- **Biên dịch và đóng gói phát hành:**
  - Windows x64: Biên dịch thành công bản nén ZIP (`YomiHub-0.4.0-windows-x64.zip`), bản đầy đủ (`YomiHub-0.4.0-windows-x64-full.zip`), và trình cài đặt đồ họa EXE tích hợp (`YomiHub-0.4.0-windows-x64-Setup.exe`).
  - Android Mobile: Biên dịch và ký số thành công 3 gói Split APK (`arm64-v8a`, `armeabi-v7a`, `x86_64`).
  - Android TV: Biên dịch và ký số thành công 3 gói Split APK chuyên dụng (`arm64-v8a`, `armeabi-v7a`, `x86_64`) với cờ TV tối ưu hóa.

---

## 3. Danh mục tệp phát hành và Mã băm (Checksums)

Xem chi tiết trong tệp `checksums_0.4.0.csv` và `SHA256SUMS-0.4.0.txt`.

| Tệp phát hành | Dung lượng (Bytes) | SHA-256 |
| :--- | :--- | :--- |
| `YomiHub-0.4.0-arm64-v8a.apk` | 171,325,561 | `7163b4c4eb2d83f8711c1ae32597b1b47d39bab3bac37218ae8de0dafbb52010` |
| `YomiHub-0.4.0-armeabi-v7a.apk` | 167,093,361 | `f5de39bc4cf5b8999a242304d2540ebc1e8cd172f5a14b54a2dc387a91a92ae9` |
| `YomiHub-0.4.0-x86_64.apk` | 176,543,609 | `a1b49ace02836bf43b3c927d7349e204272700884013149aa213aedf61603466` |
| `YumiHub-Android-TV-0.4.0-arm64-v8a.apk` | 171,290,801 | `e0ff9de24fe5408455a36cbbfc1fe73fe232e515b93e9bf7f9b50a7e1de1be6d` |
| `YumiHub-Android-TV-0.4.0-armeabi-v7a.apk` | 167,056,749 | `3f79769527d12feb128af0d99bba9f29ecdc4fb63038411be67a1ae2760e9edd` |
| `YumiHub-Android-TV-0.4.0-x86_64.apk` | 176,503,109 | `d09ac3245142723081fac21be98981fac2c9a837728b7267d59988189a760fd2` |
| `YomiHub-0.4.0-windows-x64.zip` | 144,914,685 | `74abefe6a75fc4980b7f16ecd3bca653c4c0a00475aef4f2cb00a83bd5a55493` |
| `YomiHub-0.4.0-windows-x64-full.zip` | 279,003,671 | `9137cbd230608faeda5bc4eff7a7d0d3a19fa929a3e0b23edeb32e9227832e39` |
| `YomiHub-0.4.0-windows-x64-Setup.exe` | 144,990,720 | `55b5ad171b772a1744bd0e4a181b66e8c270316a7d11b9ad3062759a470352b6` |
