# Báo cáo Kiểm duyệt Swarm 1 — YomiHub 0.6.3 (`REVIEW_swarm1_063.md`)

- **Người kiểm duyệt:** `@reviewer`
- **Tác tử được kiểm duyệt:** `@bookshelf_ui` (`#6`), `@adaptive_ui` (`#5`)
- **Phạm vi:** `D:\A.I Project\A.I Project - YomiHub Project\YomiHub-Project\audit\audit-0.6.3\antigravity\staging\`
- **Kết luận tổng quát:** **ĐẠT 100%** (0 lỗi chặn biên dịch/API/i18n; kèm một số lưu ý cải tiến không chặn ở cuối báo cáo).

---

## 1. Tiêu chí 1 — Kiểm tra đủ tệp & nhật ký bàn giao

### 1.1. `@bookshelf_ui` (báo `[done]` tại `#6`)
Đủ cả **7/7 tệp** theo yêu cầu trong `BRIEF_swarm1_063.md`:

| Tệp | Dòng | Kích thước (bytes) | Trạng thái |
|---|---:|---:|---|
| `staging\bookshelf\lib\yomihub\bookshelf\ui\bookshelf_home_screen.dart` | 1,528 | 59,638 | Đạt |
| `staging\bookshelf\lib\yomihub\bookshelf\ui\bookshelf_series_screen.dart` | 975 | 39,969 | Đạt |
| `staging\bookshelf\lib\yomihub\bookshelf\ui\bookshelf_scan_screen.dart` | 1,526 | 56,019 | Đạt |
| `staging\bookshelf\lib\yomihub\bookshelf\ui\bookshelf_dialogs.dart` | 1,473 | 53,264 | Đạt |
| `staging\bookshelf\INTEGRATION.md` | 78 | 8,761 | Đạt |
| `staging\bookshelf\i18n_bookshelf.json` | — (214 khóa) | 187,651 | Đạt |
| `NOTES_swarm1_bookshelf_ui.md` | 11 | 1,979 | Đạt — dòng cuối `XONG 09:48` |

### 1.2. `@adaptive_ui` (báo `[done]` tại `#5`)
Đủ cả **4/4 tệp** theo yêu cầu trong `BRIEF_swarm1_063.md`:

| Tệp | Dòng | Kích thước (bytes) | Trạng thái |
|---|---:|---:|---|
| `staging\adaptive\lib\yomihub\ui\mangayomi_v2\mv2_adaptive.dart` | 1,490 | 49,131 | Đạt |
| `staging\adaptive\INTEGRATION.md` | 243 | 15,129 | Đạt |
| `staging\adaptive\i18n_adaptive.json` | 42 (2 khóa) | 1,615 | Đạt |
| `NOTES_swarm1_adaptive_ui.md` | 6 | 1,112 | Đạt — dòng cuối `XONG 09:39` |

Các lớp chính có mặt trong `mv2_adaptive.dart`: `Mv2Adaptive`, `Mv2AdaptiveGridSpec`, `Mv2AdaptiveGrid`, `Mv2AdaptiveGridSkeleton`, `Mv2AdaptiveRail`, `Mv2AdaptiveNavShell`.

---

## 2. Tiêu chí 2 — Kiểm tra `import` & `overlay\pubspec.yaml`

- Mọi gói ngoài được import trong 5 tệp Dart staging đều có mặt trong `overlay\pubspec.yaml`:
  - `extended_image` (`^10.1.0`)
  - `file_picker` (`^12.0.0`)
  - `mobile_scanner` (`^7.0.1`)
  - `image` (`^4.10.1`)
  - `intl` (`^0.20.2`)
  - `path` (`^1.9.0`)
  - `path_provider` (`^2.1.5`)
  - `share_plus` (`^13.0.0`)
  - cùng `flutter/*` và `dart:*`.
- **0 lần sử dụng `cached_network_image`** hoặc bất kỳ gói nào vắng mặt trong `overlay\pubspec.yaml`.
- Mọi `import 'package:mangayomi/...'` và import tương đối đều trỏ đúng tới các tệp có thật trong `overlay\lib\` hoặc tệp cùng gói trong `staging\`.

---

## 3. Tiêu chí 3 — Kiểm tra API `BookshelfStore` / Models / Logic

Đối chiếu toàn bộ lời gọi với `overlay\lib\yomihub\bookshelf\bookshelf_store.dart`, `bookshelf_models.dart`, `bookshelf_logic.dart` và `bookshelf_setting_tile.dart`:
- `BookshelfStore.instance.*`: đúng tên getter/method, tham số bắt buộc/tùy chọn và kiểu trả về (`stats()`, `maxRecent`, v.v.).
- Các model `BsSeries`, `BsVolume`, `BsFolder`, `BsItem`, `BsWish`, `BsScan`, `BsOwnership`, `BsHit`, `BsLookup`: đúng tên lớp, trường, enum/giá trị và chữ ký constructor.
- Các hàm `bs*` (`newId` / logic helper `bs*`, `fmt`, v.v.): khớp hoàn toàn với `bookshelf_logic.dart`.

---

## 4. Tiêu chí 4 — Kiểm tra API gói ngoài (`file_picker` 12 & `mobile_scanner` 7)

### 4.1. `file_picker` 12 (tham chiếu `file_picker-12.3.0\lib\src\file_picker.dart` & `gif_viewer_screen.dart`)
- `FilePicker.pickFiles(...)` trả về `Future<List<PlatformFile>>`: mã nguồn dùng `.isEmpty`, `.first`, `await file.readAsBytes()` — **không** truy cập `.files` (API cũ) và **không** dùng `withData`.
- `FilePicker.saveFile(fileName:, bytes:, mimeType:, type:, allowedExtensions:, dialogTitle:)` khớp chữ ký trong `file_picker.dart` (dòng 225–253).
- *(Lưu ý nhẹ, không chặn)*: `bookshelf_dialogs.dart` dòng 75 truyền `allowMultiple` vào `FilePicker.pickFiles(...)` — tham số này mang `@Deprecated` trong `file_picker` 12.3.0 (nên dùng `FilePicker.pickFile` cho chọn 1 tệp nếu muốn triệt tiêu cảnh báo analyzer ở đợt dọn sau).

### 4.2. `mobile_scanner` 7 (tham chiếu `mobile_scanner-7.4.2\lib\src\*.dart` & `qr_screen.dart`)
- `MobileScannerController(formats: const [BarcodeFormat.ean13, BarcodeFormat.ean8, BarcodeFormat.upcA], detectionSpeed: DetectionSpeed.normal)` và các lời gọi `analyzeImage`, `toggleTorch`, `start`, `stop`, `dispose` khớp `mobile_scanner_controller.dart`.
- `MobileScanner(controller:, onDetect:, errorBuilder: (ctx, e) => ... e.errorCode.name)` khớp chữ ký `errorBuilder` 2 tham số của `mobile_scanner.dart`.

---

## 5. Tiêu chí 5 — Kiểm tra `@adaptive_ui` với mã nguồn thực tế trong `overlay\`

- Đối chiếu `mv2_adaptive.dart` và `staging\adaptive\INTEGRATION.md` với `main_screen.dart`, `ui_style.dart`, `mv2_manga_card.dart`, `mv2_nav_shell.dart`, `mv2_section_header.dart`, `mv2_theme.dart`, `library_hub.dart` và `library_gridview_widget.dart`:
  - Khớp chính xác tên lớp, biến, phương thức và các mốc dòng nền trước tích hợp (bao gồm `main_screen.dart` dòng 532–605 và `library_gridview_widget.dart` dòng 54–100).
- Ghi nhận hiện trạng: `overlay\lib\modules\main_view\main_screen.dart` và `overlay\lib\modules\library\widgets\library_gridview_widget.dart` hiện chưa được áp dụng các bản vá trong `staging\adaptive\INTEGRATION.md` (giữ đúng ranh giới staging của `/swarm 1`).

---

## 6. Tiêu chí 6 — Kiểm tra i18n & gộp `staging\i18n_swarm1.json`

> **Lưu ý công cụ:** Máy hiện không cài Python (`python` / `python3` trỏ tới alias Microsoft Store, `py` không tồn tại), do đó việc phân tích, đối chiếu và gộp JSON được thực hiện bằng **Node.js v24.19.0** (`JSON.parse` / `JSON.stringify` chuẩn UTF-8 phân biệt hoa-thường RFC 8259 — không dùng `ConvertFrom-Json` của PowerShell).

- **Chuỗi `tr(...)` trong 5 tệp Dart staging:**
  - Tổng cộng **300** lời gọi `tr(...)` trên 5 tệp Dart (**231 khóa duy nhất**); `nonLiteralTr`: **0** (100% là đúng 1 string literal, không nối chuỗi trong `tr()`).
  - Phân bổ theo 300 lượt gọi `tr(...)`: **43** lượt dùng khóa đã có trong `HEAD:overlay/assets/yomihub_i18n/en.json`, **255** lượt nằm trong `i18n_bookshelf.json`, **2** lượt nằm trong `i18n_adaptive.json` (**0** khóa thiếu).
- **Đối chiếu từng tệp JSON đầu vào với `HEAD:overlay/assets/yomihub_i18n/en.json` (1,727 khóa):**
  - `i18n_bookshelf.json`: **214 khóa** (211 khóa từ 4 tệp UI mới + 3 khóa hiện có trong `bookshelf_setting_tile.dart` & `main_screen.dart`: `"Tủ Sách"`, `"Đang bật – quản lý tủ truyện & sách, quét mã vạch ISBN, chống mua trùng tập"`, `"Đang tắt – ẩn nút Tủ Sách khỏi thanh điều hướng"`). Trùng với `HEAD en.json`: **0 khóa**.
  - `i18n_adaptive.json`: **2 khóa** (`"Thu gọn thanh bên"`, `"Mở rộng thanh bên"`). Trùng với `HEAD en.json`: **0 khóa**. Trùng giữa bookshelf và adaptive: **0 khóa**.
- **Gộp & xác minh `audit\audit-0.6.3\antigravity\staging\i18n_swarm1.json`:**
  - Tổng khóa sau gộp: **216 khóa**, kích thước **189,263 bytes**.
  - Đọc lại và xác minh bằng `JSON.parse`:
    - `issuesCount: 0`
    - Mỗi khóa có **đủ 18 mã ngôn ngữ** (`ar, as, de, en, es, es_419, fr, hi, id, it, ja, ko, pt, pt_BR, ru, th, tr, zh`).
    - Không có giá trị rỗng hoặc khác kiểu chuỗi; khớp **100%** placeholder `{p0}...` giữa khóa và cả 18 bản dịch.

---

## 7. Tiêu chí 7 — Kiểm tra tệp lạ & hiện trạng kho mã nguồn

- Trong `audit\audit-0.6.3\antigravity\`: chỉ có các tệp hợp lệ của swarm 1 (`BRIEF_swarm1_063.md`, `NOTES_swarm1_adaptive_ui.md`, `NOTES_swarm1_bookshelf_ui.md`, `NOTES_swarm1_reviewer.md`, `REVIEW_swarm1_063.md`, `staging\i18n_swarm1.json`, `staging\adaptive\...`, `staging\bookshelf\...`), cùng `BRIEF_swarm2_063.md` (5,041 bytes) mới được điều phối viên tạo thêm cho Swarm 2. Thư mục tạm `antigravity\lib` từng thấy lúc 09:40:19 đã được dọn trước khi `@bookshelf_ui` báo `[done]`.
- Ghi nhận thay đổi do điều phối viên bên ngoài (`Claude`) thực hiện trong `overlay\` (không phải do `@reviewer` sửa):
  - Đã chép 5 tệp Dart từ staging vào `overlay\` (mã băm SHA-256 trùng khớp giữa staging và `overlay\`) và gắn tuyến `/bookshelf` trong `overlay\lib\router\router.dart` (dòng 206–207).
  - Đã chạy `jobs\done\f063_t03_bsui.ps1` lúc 09:46:21: `jobs\done\f063_t03_bsui.log` ghi nhận `### ANALYZE EXIT 0` (`14 issues found.`, 0 lỗi biên dịch). *(Lưu ý: lần phân tích này chưa bao gồm việc nối `mv2_adaptive.dart` vào `main_screen.dart` và `library_gridview_widget.dart`.)*
  - Đã gộp các khóa i18n vào `overlay\assets\yomihub_i18n\*.json` lúc 09:50:20 (`en.json` tăng từ 1,727 lên 1,955 khóa).

---

## 8. Ghi nhận không chặn cho pha tích hợp / tinh chỉnh sau

1. `bookshelf_dialogs.dart` (dòng 16–29 & 61): các chip gợi ý `kBsCommonPublishers` (`'NXB Kim Đồng'`, `'NXB Trẻ'`), `kBsCommonPlaces` (`'Nhà sách'`) và hậu tố `'$formatted đ'` là chuỗi thuần chưa bọc `tr()`.
2. `bookshelf_dialogs.dart` (dòng 75): tham số `allowMultiple` trong `FilePicker.pickFiles` đã bị đánh dấu `@Deprecated` ở `file_picker` 12.3.0.
3. `bookshelf_scan_screen.dart`:
   - `_enqueueBatch` (dòng 1014–1019) ghi log `BsScan(result: matched != null ? 'added' : 'skipped')` trước khi `_commitBatchSelections()` thực sự lưu.
   - `allowExtraCopy` ở bước rà soát hàng loạt (dòng 1173) kiểm tra `e.ownedVolume?.edition == ed` dựa trên `owned.first` (ngầm giả định tối đa 1 bản đã sở hữu trước đó cho mỗi ISBN).
   - `_hasCamera` tắt quét mã vạch từ tệp ảnh trên Windows (khác với màn hình QR có dùng `zxing2`).
4. Khi áp dụng tích hợp đầy đủ ngoài phạm vi `/swarm 1`: thực hiện các bước nối `mv2_adaptive.dart` theo `staging\adaptive\INTEGRATION.md` và đối chiếu phần UI `backupBookshelf` trong `data_and_storage.dart` (cùng `yomi_backup_extras.dart` dòng 91) như ghi chú ở `staging\bookshelf\INTEGRATION.md`.
