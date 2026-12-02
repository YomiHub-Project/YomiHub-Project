# Báo cáo Rà soát Mã nguồn 0.6.6 (`code-reviewer` — Nhiệm vụ R2-2)

- **Phạm vi kiểm tra**:
  - Toàn bộ thay đổi 0.6.6 so với commit `7028da1` (`git diff 7028da1 -- overlay`, 24 tệp: `+919 / -93` dòng) kèm đọc đầy đủ ngữ cảnh các tệp liên quan.
  - Phần thay đổi mới thêm trong working tree lúc kiểm tra (`anime_player_view.dart`, `booru_api.dart`, `booru_screen.dart`, `en.json`, `yh_066_log_fixes_test.dart`).
- **Thống kê phát hiện**: **4 Cao · 6 Trung bình (TB) · 4 Thấp** (tổng **14** mục).
- **Bản vá đề xuất** (đã kiểm `git apply --check`, **exit 0**, KHÔNG áp vào `overlay/`):
  - `audit/audit-0.6.6/antigravity/patches_066/review_01_i18n_en.diff` — **exit 0**
  - `audit/audit-0.6.6/antigravity/patches_066/review_02_mes_and_ext_errors.diff` — **exit 0**
  - `audit/audit-0.6.6/antigravity/patches_066/review_03_bookshelf_photos_and_money.diff` — **exit 0**
  - `audit/audit-0.6.6/antigravity/patches_066/review_04_quick_backup_sauces_switchmap.diff` — **exit 0**

---

## Tóm tắt theo hạng mục trọng tâm

| Hạng mục | Đánh giá nhanh | Lỗi / Rủi ro nổi bật |
|---|---|---|
| `yomi_mes.dart`, `isolate_service.dart`, `yomi_suggestions.dart`, `ext_errors.dart` | Giải quyết tốt spam log `M-Extension-Server chưa chạy`, tự tải nền và `AVSub` class lỗi | **C2, C3, TB1, TB2** |
| `vbook.js` (`__vbExpandLoads`, `__vbLooseDecls`, `wrap`) | Sửa đúng lỗi `SyntaxError: invalid redefinition` khi gộp file / đè config | **T1** |
| `lnreader/service.dart` (`relPath`) | Sửa đúng lỗi `ln.hako.vnhttps//...` từ link tuyệt đối cũ | **T4** (biên nhỏ) |
| `extensions_repo_screen.dart` (`_countIdx`) | Giảm quét DB từ `O(repos × types)` xuống `O(types)` mỗi lần dựng | Không phát hiện lỗi |
| `mv2_nav_shell.dart` (`extendBody: false`, `Mv2FloatingNavScope(enabled: false)`) | Khắc phục dứt điểm thanh nổi che nút cuối ở tab Thêm / Giới thiệu | **T4** (hình ảnh khi shrink) |
| Tủ Sách (`bookshelf_*`, `yomi_backup_extras.dart`) | Bổ sung CSV `;`/VNĐ/`dd/mm`, sắp xếp, lọc & mục Đang cho mượn, sao lưu ảnh | **C4, TB3, T2** |
| i18n (`overlay/assets/yomihub_i18n/*.json`) | Thiếu 5 khóa trong `en.json` + 14 khóa mới chưa đồng bộ sang 65 tệp ngôn ngữ khác | **C1** (làm trượt `yh_049`, `yh_058`) |
| `quick_backup.dart`, `reverse_image_search.dart`, `updates_preload.dart`, `cloud_backup_*`, `vpn_service.dart`, `qr_screen.dart` | Vá nhiều lỗi thật từ 0.6.5 (`ERR_PROXY_CONNECTION_FAILED`, QR UTF-8 byte, 308 resume) | **TB4, TB5, TB6, T3** |

---

## Mức độ CAO

### [C1] Thiếu khóa `tr()` trong `en.json` và bất đối xứng 14 khóa mới giữa `en.json` với 65 tệp ngôn ngữ khác
- **Vị trí**:
  - `overlay/assets/yomihub_i18n/en.json:2028-2042` (và toàn bộ 17+ tệp `overlay/assets/yomihub_i18n/*.json` còn lại)
  - 5 chuỗi `tr()` chưa có trong `en.json`:
    - `overlay/lib/yomihub/backup/quick_backup.dart:44` (`'Đã tải lên đám mây xong'`)
    - `overlay/lib/yomihub/backup/quick_backup.dart:45` (`'Tải lên đám mây lỗi: {p0} – xem Sao lưu đám mây'`)
    - `overlay/lib/yomihub/backup/quick_backup.dart:130` (`'Đang tải lên đám mây…'`)
    - `overlay/lib/yomihub/cloud/cloud_backup_service.dart:485` (`'không tiến triển sau nhiều lần thử lại'`)
    - `overlay/lib/yomihub/qr/qr_screen.dart:439` (`'Nội dung quá dài cho một mã QR (tối đa ~2.300 byte).'`)
  - 14 khóa mới đã thêm vào `en.json:2028-2041` (`Đã trả`, `Đang cho mượn`, `Đang cho mượn ({p0})`, `Mới cập nhật`, `Người mượn: {p0}`, `Người mượn: {p0} · Hạn trả: {p1}`, `Nhiều tập nhất`, `Tên A → Z`, `Tải gói chưa đủ ({p0}/{p1} byte) – thử lại`, `M-Extension-Server chưa cài trên Windows...`, `đang bắt đầu`, `Tiện ích APK này dùng mã Android...`, `máy chủ phát trả về dữ liệu không phải video...`, `Sắp xếp`) nhưng **chưa có trong 65/66 tệp ngôn ngữ còn lại** (gồm 17 ngôn ngữ `ar.json`..`zh.json` mà bài test bắt buộc kiểm tra đối xứng).
- **Điều kiện & tái hiện**: Chạy `flutter test test/yh_049_test.dart test/yh_058_ui_features_test.dart`.
- **Tác động**: Chắc chắn làm trượt dây chuyền dựng ở `yh_049_test.dart:187` (`every tr() text has an English translation`) và `yh_058_ui_features_test.dart:383,412` (`All 18 language translation files exist and have identical symmetric keys`, `All static tr() calls in overlay/lib exist in en.json`).
- **Đề xuất**:
  - Áp `patches_066/review_01_i18n_en.diff` để bổ sung 5 khóa còn thiếu vào `en.json`.
  - Đồng bộ dịch đầy đủ 19 khóa mới (`14 + 5`) sang ít nhất 17 tệp ngôn ngữ bắt buộc (hoặc toàn bộ 65 tệp ngôn ngữ còn lại trong `overlay/assets/yomihub_i18n/`).

---

### [C2] `YomiMes.fallbackBridge()`: race condition khi gọi song song và không xóa cache khi đổi `remoteUrl`
- **Vị trí**: `overlay/lib/yomihub/mes/yomi_mes.dart:88-91` (`setRemoteUrl`) và `overlay/lib/yomihub/mes/yomi_mes.dart:578-598` (`fallbackBridge`)
- **Điều kiện & tái hiện**:
  1. Trên Windows chưa có M-Extension-Server cục bộ nhưng người dùng đã cấu hình ApkBridge (`remoteUrl` hợp lệ và đang chạy).
  2. Mở màn hình gọi đồng thời nhiều nguồn APK (Đề Xuất, Tìm kiếm toàn cầu, Cập nhật thư viện).
  3. Lời gọi đầu tiên vào `fallbackBridge()` gán `_altCheckedAt = now; _altBridge = null;` (dòng 589–590) rồi mới `await aliveAny(u)` (tối đa 3 giây).
  4. Các lời gọi thứ 2..N đến sau 1 ms thấy `now.difference(_altCheckedAt!) < 60s` là `true` → trả ngay `_altBridge` đang là `null`, nên ném `MesUnavailableException` và kích hoạt `autoInstallWindows()` dù ApkBridge đang sống.
  5. Ngoài ra, `setRemoteUrl()` (dòng 88–91) không đặt lại `_altCheckedAt`/`_altBridge`, nên khi người dùng sửa địa chỉ ApkBridge trong Cài đặt, `fallbackBridge()` vẫn trả giá trị cũ tối đa 60 giây.
- **Tác động**: Gây lỗi giả cho các nguồn APK chạy đồng thời và tải thừa gói 130 MB.
- **Diff đề xuất**: Xem `patches_066/review_02_mes_and_ext_errors.diff` (`yomi_mes.dart`: thêm single-flight `_altProbe` và xóa cache trong `setRemoteUrl`).

---

### [C3] Đánh dấu vĩnh viễn `YomiExtErrors.markSetup()` khi `MesUnavailableException` xảy ra lúc đang tự cài nền
- **Vị trí**:
  - `overlay/lib/services/isolate_service.dart:252-258`
  - `overlay/lib/yomihub/browse/yomi_suggestions.dart:225-230` (đọc tại `yomi_suggestions.dart:167`)
- **Điều kiện & tái hiện**:
  1. Trên Windows mới cài (chưa có M-Extension-Server), mở tab **Đề Xuất** hoặc thực hiện tìm kiếm có nguồn Mihon/Aniyomi.
  2. `YomiMes.dalvik()` kích hoạt `autoInstallWindows()` ở nền và ném `MesUnavailableException(..., installing: true)`.
  3. `GetIsolateService.get()` (`isolate_service.dart:255`) và `YomiSuggestionEngine.load()` (`yomi_suggestions.dart:228`) đều gọi `YomiExtErrors.markSetup(name, lang)`, đưa các nguồn APK này vào `_needsSetup` (lưu suốt phiên, chỉ xóa khi mở cài đặt từng tiện ích).
  4. Khoảng 20–60 giây sau `autoInstallWindows()` cài và bật xong M-Extension-Server, nhưng `yomi_suggestions.dart:167` (`.where((s) => !YomiExtErrors.needsSetup(s.name, s.lang) ...)`) vẫn **bỏ qua toàn bộ các nguồn APK đó cho đến khi khởi động lại app**.
- **Tác động**: Người dùng trên Windows vừa tự cài xong M-Extension-Server vẫn không thấy gợi ý từ các nguồn APK trong Đề Xuất ở phiên hiện tại.
- **Diff đề xuất**: Xem `patches_066/review_02_mes_and_ext_errors.diff` (`isolate_service.dart`, `yomi_suggestions.dart`: không gọi `markSetup` cho `MesUnavailableException`; chỉ gọi `markSlow` khi `!e.installing`).

---

### [C4] Sao lưu & khôi phục ảnh Tủ Sách (`BookshelfStore`): trùng tên tệp ảnh, bỏ qua ảnh mới khi khôi phục cùng máy, thiếu chặn `..`, và `onRestored()` không `await`
- **Vị trí**:
  - `overlay/lib/yomihub/bookshelf/bookshelf_store.dart:61-68` (`onRestored`)
  - `overlay/lib/yomihub/bookshelf/bookshelf_store.dart:94-111` (`photoFilesForBackup`)
  - `overlay/lib/yomihub/bookshelf/bookshelf_store.dart:115-144` (`restorePhotoFiles`)
  - `overlay/lib/yomihub/backup/yomi_backup_extras.dart:202-204`
- **Điều kiện & tái hiện**:
  1. **Trùng `_baseName`**: Hai bộ truyện hoặc vật phẩm trỏ tới hai ảnh ở thư mục khác nhau nhưng cùng tên (vd. `.../a/cover.jpg` và `.../b/cover.jpg`). Dòng 100 (`if (name.isEmpty || out.containsKey(name)) continue;`) **bỏ qua không sao lưu ảnh thứ hai**, và khi khôi phục (dòng 131–139) cả hai bộ cùng trỏ vào `moved['cover.jpg']` (ảnh bộ 1 đè sang bộ 2).
  2. **Không cập nhật ảnh trên cùng máy**: Dòng 128 (`if (!await File(dest).exists()) await File(dest).writeAsBytes(...)`) bỏ qua ghi tệp nếu tên tệp đã tồn tại trong `yomihub_bookshelf/photos/`, làm ảnh bị thay đổi/hỏng trên máy cũ không được khôi phục lại từ bản sao lưu.
  3. **Khóa `.` / `..`**: Dòng 125 không chặn `name == '.' || name == '..'`. Nếu map đầu vào có key `..`, `p.join(dir.path, '..')` trỏ ra thư mục cha và `writeAsBytes` ném lỗi làm hủy cả vòng lặp khôi phục ảnh.
  4. **Race `unawaited` trong `onRestored()`**: Khi `_box == null`, `onRestored()` chạy `unawaited(init().then((_) => restorePhotoFiles()))` và `YomiBackupExtras.restore()` không chờ (`await`) xong trước khi trả về. Nếu người dùng mở Tủ Sách / sửa dữ liệu ngay sau khi khôi phục xong, `restorePhotoFiles()` đang chạy nền có thể ghi đè `_series`/`_folders`.
- **Tác động**: Mất ảnh hoặc hiển thị sai ảnh của bộ khác sau sao lưu/khôi phục; khôi phục trên cùng thiết bị không cập nhật ảnh cũ.
- **Diff đề xuất**: Xem `patches_066/review_03_bookshelf_photos_and_money.diff` (`bookshelf_store.dart`, `yomi_backup_extras.dart`).

---

## Mức độ TRUNG BÌNH (TB)

### [TB1] `installWindows()` và `autoInstallWindows()` xung đột callback tiến độ & khởi động lại kép JVM khi mở Cài đặt
- **Vị trí**: `overlay/lib/yomihub/mes/yomi_mes.dart:366-373,564` và `overlay/lib/yomihub/mes/mes_section.dart:91-106`
- **Điều kiện & tái hiện**:
  1. Khi `autoInstallWindows()` đang tải gói 130 MB ở nền (`_installing != null`), người dùng vào *Cài đặt › Duyệt › M-Extension-Server* và bấm **Cài tự động** (`mes_section.dart:91`).
  2. `installWindows` trả về `_installing` đang chạy và **bỏ qua callback `progress` của `mes_section.dart`**, khiến thanh tiến trình ở Cài đặt đứng yên tại `0%` / `"Đang tìm bản mới nhất…"` suốt quá trình tải.
  3. Lúc tải xong, `mes_section.dart:105` gọi `MExtensionServerPlatform(ref).startServer(force: true)` (`ensure()`) đồng thời với `autoInstallWindows()` dòng 564 gọi `ensure(restart: true)` — nếu `mes_section` vừa khởi động JVM xong thì `ensure(restart: true)` lập tức giết và bật lại JVM lần 2.
- **Tác động**: Giao diện Cài đặt treo trạng thái 0%, khởi động JVM thừa.
- **Diff đề xuất**: Xem `patches_066/review_02_mes_and_ext_errors.diff` (`yomi_mes.dart`: danh sách `_installListeners` và `final url = _base ?? await ensure();`).

---

### [TB2] `needsAndroidRuntime()` và `YomiExtErrors._incompatible` bỏ sót `NoClassDefFoundError` / `ClassNotFoundException` và các gói `android.*` khác
- **Vị trí**:
  - `overlay/lib/yomihub/mes/yomi_mes.dart:604-616`
  - `overlay/lib/yomihub/extensions/ext_errors.dart:154-164`
- **Điều kiện & tái hiện**:
  1. `yomi_mes.dart:612` chỉ kiểm `RegExp(r'^\s*android\.(app|content|webkit|os)\.').hasMatch(error)` (neo đầu chuỗi `^`). Nếu M-Extension-Server trả `{"error": "java.lang.NoClassDefFoundError: android/app/ActivityThread"}` hoặc `"ClassNotFoundException: android.webkit.CookieManager"` hoặc thiếu `android.net.*` / `android.util.*` / `android.graphics.*` / `android.text.*`, `needsAndroidRuntime` trả `false` → **không chuyển sang ApkBridge**.
  2. Tương tự `ext_errors.dart:161` yêu cầu `^\s*android\.(app|content|webkit|os)\.[a-z0-9_$.]+\s*$` chiếm trọn cả dòng và thiếu `classnotfoundexception`, nên thông báo dạng `ClassNotFoundException: android.app.ActivityThread` hay có hậu tố trên cùng dòng vẫn bị ghi `ERROR` kèm stack trace.
- **Tác động**: Một số tiện ích APK không tự fallback sang ApkBridge hoặc gây nhiễu log `ERROR`.
- **Diff đề xuất**: Xem `patches_066/review_02_mes_and_ext_errors.diff`.

---

### [TB3] `bsParseMoney()` tính sai gấp 100 lần với số có cả dấu phân tách hàng nghìn và 2 chữ số thập phân
- **Vị trí**: `overlay/lib/yomihub/bookshelf/bookshelf_logic.dart:249-258`
- **Điều kiện & tái hiện**:
  - Nhập hoặc nạp từ CSV giá dạng `"120.000,50"` hoặc `"1,250.50"`.
  - Chuỗi sau lọc là `"120.000,50"` không khớp `^\d{1,3}([.,]\d{3})+$` (nhóm cuối chỉ có 2 chữ số) và cũng không khớp `^(\d+)[.,](\d{1,2})$` (phần nguyên có dấu `.`), nên rơi xuống dòng 257 `s.replaceAll(RegExp(r'[.,]'), '')` → trả về **`12000050.0`** (gấp 100 lần!).
- **Tác động**: Sai lệch giá tập sách và tổng chi tiêu trong tab Thống kê.
- **Diff đề xuất**: Xem `patches_066/review_03_bookshelf_photos_and_money.diff` (`bookshelf_logic.dart`).

---

### [TB4] `YomiQuickBackup._reportCloudResult()` gắn listener sau khi `doBackUp` đã khởi chạy `uploadInBackground`
- **Vị trí**:
  - `overlay/lib/yomihub/backup/quick_backup.dart:37-51,100-126`
  - `overlay/lib/modules/more/data_and_storage/providers/backup.dart:68`
- **Điều kiện & tái hiện**:
  1. `doBackUp()` (`backup.dart:68`) gọi `unawaited(CloudBackupService.instance.uploadInBackground(zipPath))` trước khi `doBackUpProvider` kết thúc.
  2. `YomiQuickBackup.run()` đợi `doBackUpProvider`, rồi tiếp tục `await pruneOldBackups(dir.path)` và `await cloud.load()` **trước khi** gọi `_reportCloudResult(cloud)` để gắn listener lên `cloud.lastResults`.
  3. Nếu `uploadInBackground` kết thúc hoặc lỗi nhanh (mất mạng / 401) trong lúc `pruneOldBackups` chạy, `lastResults.value` đã gán trước khi gắn listener.
- **Tác động**: Mất thông báo toast kết quả tải lên đám mây và rò rỉ một listener vĩnh viễn trên singleton `CloudBackupService.instance.lastResults` cho tới lần tải sau.
- **Diff đề xuất**: Xem `patches_066/review_04_quick_backup_sauces_switchmap.diff` (`quick_backup.dart`).

---

### [TB5] `_SauceThumbState` thiếu `didUpdateWidget` và `Key` — ảnh thu nhỏ bị kẹt kết quả cũ khi tìm lại SauceNAO
- **Vị trí**: `overlay/lib/yomihub/search/reverse_image_search.dart:217-220,251-285`
- **Điều kiện & tái hiện**:
  1. Mở sheet Tìm kiếm bằng hình ảnh, bấm **Tìm bằng SauceNAO** lần 1 → hiển thị danh sách `_SauceThumb` ở vị trí 0..N.
  2. Nhập/sửa API key rồi bấm **Tìm bằng SauceNAO** lần 2 trong cùng sheet.
  3. Vì `_SauceThumb` không có `Key` và `_SauceThumbState` không cài `didUpdateWidget`, Flutter tái sử dụng State cũ mà không gọi lại `_load()`.
- **Tác động**: Kết quả mới hiển thị ảnh thumbnail của kết quả tìm kiếm cũ.
- **Diff đề xuất**: Xem `patches_066/review_04_quick_backup_sauces_switchmap.diff` (`reverse_image_search.dart`).

---

### [TB6] `yomiSwitchMap()` không bao giờ đóng stream nếu inner stream đóng đồng bộ trong `.listen()`
- **Vị trí**: `overlay/lib/yomihub/perf/updates_preload.dart:102-122`
- **Điều kiện & tái hiện**:
  1. `map(v)` trả về một stream đóng đồng bộ ngay trong lúc `.listen(...)` (vd. `Stream.empty()`, `Stream.value(x)`, hoặc `StreamController(sync: true)` đã đóng).
  2. Callback `onDone` chạy đồng bộ gán `inner = null;` **trước** khi dòng 112 thực thi `inner = sub;`, làm `inner` bị ghi đè thành subscription đã đóng.
  3. Khi `source` hoàn tất (`outer.onDone`), `if (inner == null)` là `false` nên `c.close()` không bao giờ được gọi.
- **Tác động**: Bất kỳ caller nào chờ kết thúc stream (`await for`, `.toList()`) trên inner stream đồng bộ sẽ treo vô hạn.
- **Diff đề xuất**: Xem `patches_066/review_04_quick_backup_sauces_switchmap.diff` (`updates_preload.dart`).

---

## Mức độ THẤP

### [T1] `vbook.js`: `__vbLooseDecls` đổi cả `let`/`const` trong thân hàm / template literal và bỏ qua destructuring; `__vbExpandLoads` dùng chung `seen` cho `load()` lồng trong hàm
- **Vị trí**: `overlay/assets/yomihub_extensions/vbook.js:665-681,703-715`
- **Điều kiện & tái hiện**:
  - `__vbLooseDecls`: `code.replace(/^(\s*)(?:const|let)(\s+[A-Za-z_$])/gm, "$1var$2")` khớp mọi dòng có thụt lề, nên khi fallback do trùng tên cấp đỉnh, các `let` trong vòng lặp `for`/`while` hoặc trong template literal nhiều dòng cũng bị đổi thành `var` (có thể gây rò biến closure khi dùng với callback async); đồng thời `const { a } = ...` hoặc `let [x] = ...` không được đổi sang `var`.
  - `__vbExpandLoads`: `seen` là một map dùng chung toàn bộ cây mở rộng; nếu hai hàm khác nhau cùng gọi `load('helper.js')` **bên trong thân hàm** (block scope cục bộ), hàm thứ hai nhận chuỗi rỗng `""`.
- **Tác động**: Thấp (đa số plugin vBook gọi `load()` ở cấp đỉnh và không destructuring trùng tên).
- **Hướng xử lý đề xuất**: Chỉ đổi `const`/`let` ở cấp đỉnh (dòng không thụt lề hoặc sau khi kiểm tra không nằm trong template literal) và hỗ trợ thêm `const|let\s+[\{\[]`.

### [T2] Các trường hợp biên nhỏ trong Tủ Sách (CSV & ngày đến hạn)
- **Vị trí**:
  - `overlay/lib/yomihub/bookshelf/bookshelf_logic.dart:228-245` (`bsDetectCsvDelimiter`): nếu tệp CSV có dòng đầu tiên trống (`\r\nTên;Tập...`), vòng lặp dừng ở `\r`/`\n` đầu tiên với bộ đếm `0` và chọn `,` làm cho CSV `;` bị tách sai.
  - `overlay/lib/yomihub/bookshelf/bookshelf_logic.dart:264` (`bsParseDate`): `DateTime.tryParse('2026-02-31')` của Dart tự tràn thành `2026-03-03` thay vì `null` (nhánh `dd/mm/yyyy` đã kiểm `out.month == mo`, nhánh ISO chưa kiểm).
  - `overlay/lib/yomihub/bookshelf/bookshelf_home_screen.dart:1596-1597`: `l.volume.loanDue! < DateTime.now().millisecondsSinceEpoch` tô đỏ "quá hạn" ngay từ `00:00:01` của chính ngày hạn trả (vì `loanDue` lưu mốc `00:00:00` của ngày đó).
  - `overlay/lib/yomihub/bookshelf/bookshelf_store.dart:703`: `seriesOnly` yêu cầu `r.length >= 9`, khiến CSV viết tay tối giản (vd. `Tên bộ;Tập;NXB` với ô Tập trống) bị tính `skipped++`.
- **Tác động**: Thấp, chỉ xảy ra ở dữ liệu nhập biên.

### [T3] Xử lý lỗi biên ở `cloud_backup_service.dart` và `cloud_backup_screen.dart`
- **Vị trí**:
  - `overlay/lib/yomihub/cloud/cloud_backup_service.dart:483`: `int.parse(range.split('-').last)` sẽ ném `FormatException` nếu header `Range` của HTTP 308 không đúng chuẩn `bytes=0-N` (nên dùng `int.tryParse(...) ?? -1`).
  - `overlay/lib/yomihub/cloud/cloud_backup_screen.dart:236-239`: `await file.delete()` nằm sau `await performRestore(...)` mà không bọc `try ... finally`, nên nếu `performRestore` ném lỗi thì tệp tạm chỉ được dọn sau 24 giờ bởi `tempDir()`.
- **Tác động**: Thấp.

### [T4] Ghi nhận biên nhỏ ở `lnreader/service.dart` và `mv2_nav_shell.dart`
- **Vị trí**:
  - `overlay/lib/eval/lnreader/service.dart:65-72` (`relPath`): xử lý chuẩn với `http(s)://...` (giải quyết triệt để lỗi `ln.hako.vnhttps//...`); nếu URL cũ lưu ở dạng protocol-relative (`//docln.sbs/truyen/...`) thì giữ nguyên không cắt host (trường hợp rất hiếm).
  - `overlay/lib/yomihub/ui/mangayomi_v2/mv2_nav_shell.dart:339-357`: đặt `extendBody: false` và `Mv2FloatingNavScope(enabled: false)` đã khắc phục lỗi che nút cuối ở màn Thêm/Giới thiệu và rút đệm đáy dư ở `bookshelf_home_screen.dart:196-197,297`. Lưu ý nhỏ: khi `_navShrink` thu nhỏ thanh nổi theo tỉ lệ `0.86` bằng `Transform.scale`, kích thước bố cục của `bottomNavigationBar` giữ nguyên nên xuất hiện khoảng trống nhỏ phía trên thanh thu nhỏ khi đang cuộn xuống.

---

## Kiểm chứng `git apply --check`

Thực hiện tại `D:\A.I Project\A.I Project - YomiHub Project\YomiHub-Project` (chỉ kiểm tra, không áp vào `overlay/`):
- `review_01_i18n_en.diff`: **EXIT 0**
- `review_02_mes_and_ext_errors.diff`: **EXIT 0**
- `review_03_bookshelf_photos_and_money.diff`: **EXIT 0**
- `review_04_quick_backup_sauces_switchmap.diff`: **EXIT 0**
