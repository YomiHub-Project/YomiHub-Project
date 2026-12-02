# Hướng dẫn tích hợp Giao diện Tủ Sách Cá Nhân (YomiHub 0.6.3)

Tài liệu này mô tả chính xác các tệp UI đã hoàn thiện trong `staging\bookshelf\`, các điểm đã được nối sẵn trong `overlay\`, và những điểm **còn cần nối** khi tích hợp vào nhánh chính.

---

## 1. Danh sách tệp UI cần chép vào `overlay\`

Chép 4 tệp Dart từ `audit\audit-0.6.3\antigravity\staging\bookshelf\lib\yomihub\bookshelf\ui\` sang `overlay\lib\yomihub\bookshelf\ui\`:

1. `bookshelf_dialogs.dart` — Widget dùng chung (`BsCoverImage`, `BsOwnershipBadge`), nén & lưu ảnh JPEG thực tế (`bsPickAndSavePhotos` dùng `file_picker` 12 `readAsBytes()` + `image` 4.10.1), xem ảnh, các hộp thoại thêm/sửa bộ & tên gọi khác (FN-23), sửa tập (giá, nơi mua, trạng thái đọc, cho mượn FN-27/28), cảnh báo mua trùng (FN-26 `"Vẫn thêm (bản thứ 2)"`), chọn hàng loạt (`1-50` FN-12), thư mục & item phụ kiện (FN-13/14/15), thêm vào Cần mua (FN-25).
2. `bookshelf_home_screen.dart` — Lớp `BookshelfHomeScreen` (route `/bookshelf`): thanh tìm nhanh tức thì (FN-01, gợi ý `"One Piece 105"`, `"jjk"`), thẻ ngang có huy hiệu theo `BsOwnership` (FN-02), 6 bộ gần đây (FN-03), `Drawer` + `SegmentedButton` mở các chế độ Tủ truyện / Tập mới nhất hiện có (FN-05) / Bản Limited / Cần mua (FN-25) / Thống kê (FN-24), lưới & danh sách kèm lọc Đang ra / Trọn bộ / Thiếu tập (FN-06), nút nổi Quét mã vạch (FN-07), menu `⋮` Nhập/Xuất CSV qua `file_picker` 12 (FN-30) & Thêm bộ mới / Thêm Cần mua.
3. `bookshelf_series_screen.dart` — Lớp `BookshelfSeriesScreen({required this.seriesId})`: đầu trang kiểu MyAnimeList nền mờ (FN-10), tên gọi khác (FN-23), tóm tắt, cảnh báo tập thiếu `gapsOf` + thêm nhanh vào Cần mua (FN-06), bộ chọn phiên bản Thường / Limited / Đặc biệt, lưới ô số tập (chạm đổi Đã mua, giữ sửa chi tiết, nút Chọn hàng loạt FN-12), thư mục phiên bản khác kèm checklist phụ kiện & ảnh thực tế (FN-13..15), sửa/xóa bộ.
4. `bookshelf_scan_screen.dart` — Lớp `BookshelfScanScreen`: `MobileScanner` (khóa định dạng `BarcodeFormat.ean13`, `BarcodeFormat.ean8`, `BarcodeFormat.upcA`), nút đèn pin & quét từ ảnh, ô nhập ISBN thủ công cho Windows/máy không camera, chế độ quét hàng loạt chống lặp 3 giây + màn duyệt cuối phiên (FN-20), luồng Luong_Hoat_Dong A (đã có → cảnh báo đỏ `"BẠN ĐÃ CÓ TẬP NÀY!"` + so sánh ảnh + hỏi bản Thường/Limited FN-21; chưa có nhưng khớp `matchSeries` → `"Thêm Tập X vào bộ Y?"` FN-19; bộ mới → `lookupIsbn` hoặc form tạo nhanh 3 trường FN-09), ghi lịch sử qua `recordScan`.

---

## 2. Trạng thái nối sẵn trong `overlay\` (đã kiểm tra)

Các phần dữ liệu và vỏ điều hướng sau **đã có sẵn** trong `overlay\`, KHÔNG cần tạo lại:

- **Lớp dữ liệu & nghiệp vụ**:
  - `overlay\lib\yomihub\bookshelf\bookshelf_models.dart`
  - `overlay\lib\yomihub\bookshelf\bookshelf_logic.dart`
  - `overlay\lib\yomihub\bookshelf\bookshelf_store.dart` (`BookshelfStore.route == '/bookshelf'`)
  - `overlay\lib\yomihub\bookshelf\bookshelf_setting_tile.dart` (`BookshelfSettingTile`, `setBookshelfEnabled(ref, on)` dùng `hideItemsStateProvider`)
- **Công tắc bật/tắt tính năng**:
  - `overlay\lib\yomihub\features\feature_toggle_screen.dart`: đã import `bookshelf_setting_tile.dart` (dòng 15) và gắn `const BookshelfSettingTile()` trong nhánh `if (!(isTv || kIsTvBuild))` (dòng 274).
- **Thanh điều hướng, thứ tự tab & thư viện**:
  - `overlay\lib\modules\main_view\main_screen.dart`: đã có mục `/bookshelf` (`Icons.shelves`, `tr('Tủ Sách')`) cho desktop (dòng 765–775), mobile (dòng 949–955), lọc TV `_isNotHiddenLibOnTv` (dòng 65), và tập `validLocations` (dòng 1342, 1450).
  - `overlay\lib\modules\more\settings\reader\providers\reader_state_provider.dart`: đã có `'/bookshelf'` trong `NavigationOrderState.items` (dòng 131) và `_checkMissingItems` chèn sau `'/booru'` (dòng 158–161).
  - `overlay\lib\modules\more\settings\appearance\appearance_screen.dart`: đã có `"/bookshelf": "Tủ Sách Cá Nhân"` trong `navigationItems` (dòng 32).
  - `overlay\lib\yomihub\library\library_hub.dart`: đã ẩn `'/bookshelf'` trên TV (dòng 115).
- **Sao lưu & khôi phục**:
  - `overlay\lib\yomihub\backup\yomi_backup_extras.dart`: đã import `bookshelf_store.dart` (dòng 12), đăng ký box `'yomihub_bookshelf'` (dòng 33), kiểm tra cờ `YomiPrefs.get<bool>('backupBookshelf', true)` (dòng 91), và gọi `BookshelfStore.instance.onRestored()` (dòng 166–168).

---

## 3. Việc Claude cần làm khi tích hợp vào `overlay\`

### 3.1. Thêm route `/bookshelf` vào `overlay\lib\router\router.dart`
Hiện `router.dart` (dòng 199–207) mới có nhánh `"playBooks"` và `"booru"` ngay trước `"trackerLibrary"`, **chưa có nhánh `"bookshelf"`**.

1. Thêm import ở đầu `overlay\lib\router\router.dart`:
```dart
import 'package:mangayomi/yomihub/bookshelf/ui/bookshelf_home_screen.dart';
```
2. Thêm nhánh mới ngay sau `"booru"` (dòng 204) và trước `"trackerLibrary"` (dòng 205), theo đúng mẫu chặn TV của `"booru"` / `"playBooks"`:
```dart
        _branch(_genericRoute(name: "booru", child: kIsTvBuild ? const _TvRemovedScreen() : const BooruScreen())),
        // YomiHub 0.6.3: Personal Bookshelf, right of Booru.
        _branch(
          _genericRoute(
            name: "bookshelf",
            child: kIsTvBuild
                ? const _TvRemovedScreen()
                : const BookshelfHomeScreen(),
          ),
        ),
        _branch(
          _genericRoute<String?>(
            name: "trackerLibrary",
```
> **Lưu ý kiểm tra nhánh**: `StatefulShellRoute` đánh chỉ số nhánh theo thứ tự danh sách `_branch(...)`. Cần đối chiếu ánh xạ route/index trong `router.dart` và `main_screen.dart` khi chèn thêm nhánh này để đảm bảo chuyển tab không lệch index (cũng như tương thích thứ tự mặc định của `NavigationOrderState` khi `'/bookshelf'` nằm sau `'/booru'`).

### 3.2. Gộp bản dịch `i18n_bookshelf.json` vào `overlay\assets\yomihub_i18n\`
- Tệp `audit\audit-0.6.3\antigravity\staging\bookshelf\i18n_bookshelf.json` chứa **214 khóa** (gồm 211 khóa UI mới từ 4 tệp Dart và 3 khóa đã dùng sẵn trong `overlay\` nhưng chưa có trong `en.json`: `"Tủ Sách"`, `"Đang bật – quản lý tủ truyện & sách, quét mã vạch ISBN, chống mua trùng tập"`, `"Đang tắt – ẩn nút Tủ Sách khỏi thanh điều hướng"`).
- Gộp toàn bộ 214 khóa vào cả 18 tệp ngôn ngữ (`ar, as, de, en, es, es_419, fr, hi, id, it, ja, ko, pt, pt_BR, ru, th, tr, zh`) trong `overlay\assets\yomihub_i18n\<lang>.json`.
- Tất cả placeholder `{p0}`, `{p1}`, `{p2}` đã được kiểm tra khớp 100% giữa khóa gốc và cả 18 ngôn ngữ.

### 3.3. Kiểm tra bổ sung lúc nối
1. **Khởi tạo store**: các màn hình UI tự gọi `BookshelfStore.instance.init()` (an toàn khi gọi lặp); nếu muốn preload sớm ở khởi động app, có thể gọi thêm trong phần khởi tạo YomiHub.
2. **Thanh điều hướng nổi (`Mv2FloatingNavScope`)**: `BookshelfHomeScreen` đã tự đọc `Mv2FloatingNavScope.enabledOf(context)` để tăng đệm đáy cho FAB Quét mã vạch và nội dung cuộn.
3. **Công tắc sao lưu (`backupBookshelf`)**: `yomi_backup_extras.dart` đã đọc `YomiPrefs.get<bool>('backupBookshelf', true)` (dòng 91); nên kiểm tra thêm `data_and_storage.dart` (chưa đọc trong phạm vi UI này) xem đã hiển thị tùy chọn bật/tắt sao lưu Tủ Sách hay chưa.
4. **Quyền camera & thư viện gói**:
   - Đã tuân thủ `overlay\pubspec.yaml`: dùng `extended_image: ^10.1.0` (`cachedNetworkImage` / `ExtendedImage.file`), `mobile_scanner: ^7.0.1`, `file_picker: ^12.0.0` (`List<PlatformFile>` + `readAsBytes()` / `saveFile()`), `image: ^4.10.1`, `share_plus: ^13.0.0`, `path_provider: ^2.1.5`.
   - Quyền `CAMERA` trên Android phục vụ `MobileScanner` (như `QrScreen`); trên Windows / thiết bị không có camera vẫn quét từ ảnh hoặc nhập ISBN tay được.
5. **Kiểm định sau khi nối vào `overlay\`**: chạy `flutter analyze` và các test hiện có (`test/yh_049_test.dart` kiểm tra khóa `tr()` khớp `en.json`, `test/yh_063_bookshelf_test.dart`, v.v.) trên bản dựng tích hợp.
