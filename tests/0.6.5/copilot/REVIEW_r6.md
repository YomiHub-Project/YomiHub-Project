# REVIEW_r6 — thay đổi mới của Claude (đợt 6, 25/11/2026) [review]

Chỉ đọc mã (không chạy dart/flutter) → mọi kết luận về hành vi là **suy luận từ mã**, chưa có bằng chứng chạy.

## 1. Bộ lọc Quốc Gia — `overlay/lib/yomihub/filters/filter_v2_classifier.dart`

Cơ chế: `_kOriginValues` (519-527), `_optionLabels` (529-539), `_looksLikeOrigin` (541-548: bỏ nhãn all/any, cần ≥2 nhãn, `hits>=2 && hits*2>=labels`), nhánh trong `classify` (≈566-572: chỉ chạy khi tên không khớp / khớp Danh Mục / Khác).

| # | Mức | Vị trí | Vấn đề |
|---|---|---|---|
| R1 | **Trung bình** | 520, 548 | `'comic','comics'` nằm trong tập quốc gia nhưng cũng là **loại** truyện. Bộ lọc tên "Type" gồm `Manga / Comic / Webtoon` (hits=2/3) hoặc `Comic / Comics / Novel` → bị xếp **Quốc Gia** thay vì Danh Mục. Test 3 (yh_062…test.dart:375-383) chỉ qua vì có 4 nhãn pha loãng. Đề xuất: bỏ `comic`, `comics` khỏi tập (hoặc chỉ tính khi có ≥1 giá trị quốc gia thật: japan/korea/china/…). |
| R2 | **Trung bình** | 522, 541-548 | Mã ngôn ngữ `'ja','ko','zh'` (và `japanese/korean/chinese`) cũng là **ngôn ngữ dịch/gốc**. Bộ lọc không tên nhận diện được (`byName==null`) mà giá trị là `English/Japanese/Korean/Chinese` hoặc `en/ja/ko/zh` → 3/4 → thành Quốc Gia (đúng ra Dịch Thuật). Đề xuất: nếu nhãn chứa `english/en/vietnamese` cùng mã ngôn ngữ ⇒ không xếp country; hoặc để nhánh chỉ chạy khi `byName` là category/other (không áp cho `null`). |
| R3 | **Thấp–TB** | 524-525 | `'my'`, `'han'`, `'trung'`, `'mỹ'`: `_normalize` (347-357) **không bỏ dấu** nên `my` ≠ `mỹ` (hai mục riêng, đúng), nhưng `my` là mã ngôn ngữ Myanmar/“my” ngắn dễ trùng; `han`/`trung` là từ ngắn trong nhãn thể loại tiếng Việt ("Trung" = "trung bình"/"Trung cổ"?). Rủi ro chỉ khi ≥2 nhãn cùng trúng và chiếm ≥½ → thấp. Đề xuất: bỏ `my`, `han`, `trung` dạng trần (giữ `trung quốc`, `hàn quốc`), thêm test phủ định. |
| R4 | **Thấp** | 520 | Chuỗi `'manhuа'` có ký tự **Cyrillic `а`** (U+0430) ở cuối — mục này không bao giờ khớp `manhua` Latin. Xoá hoặc sửa thành `'manhua'` (đã có, nên chỉ cần xoá). |
| R5 | Thấp | 546 | Danh sách bỏ "tất cả" chỉ gồm `all/tất cả/tat ca/any`; thiếu `none`, `không`, `other/khác`, `mặc định`. "Khác"/"Other" làm tăng mẫu số ⇒ chỉ làm khó nhận diện (an toàn, không sai). |
| R6 | Thấp | ≈566-570 | Điều kiện chạy khi `byName == category`: "Category: Manga/Manhwa/Manhua" bị chuyển sang Quốc Gia — mong muốn theo yêu cầu, nhưng ghi rõ trong changelog. Tập thiếu `us/usa/america/france/uk/thai/th/id/en` (mới chỉ Á + "Âu Mỹ") → nguồn có "Western" không vào. Không lỗi. |
| R7 | Thấp | 536-537 | `GroupFilter` → `_nameOf(c)` gồm cả `HeaderFilter`/`SeparatorFilter` con (tên có thể rỗng đã bị lọc `isNotEmpty`; header có chữ làm tăng mẫu số). Nên bỏ qua con không phải `CheckBox/TriState`. |

**Diff đề xuất (R1+R4):**
```diff
-  'manga', 'manhwa', 'manhua', 'manhuа', 'manhwa/webtoon', 'comic', 'comics',
+  'manga', 'manhwa', 'manhua', 'manhwa/webtoon',
```

**Test nên thêm** (cuối `yh_062_filter_v2_classifier_test.dart`, sau dòng 383):
1. `Type: Manga / Comic / Webtoon` → `isNot(country)` (R1).
2. `Select (tên rỗng) English/Japanese/Korean/Chinese` → `isNot(country)` (R2).
3. `Group "Loại"`: `Truyện tranh / Trung bình / Hàn` → `isNot(country)` (R3).
4. `Type: Manhwa / Manhua` chỉ 2 nhãn → `country` (biên `labels>=2`).
5. `Select "Quốc gia"` có `Tất cả, Nhật, Hàn` → vẫn `country` (qua tên, không phụ thuộc tập giá trị).
6. `Type` toàn `Manga, Manhwa, Manhua, Novel, Light Novel, Doujinshi` (3/6, đúng ngưỡng ½) → ghi rõ hành vi mong muốn (hiện: country).

## 2. Logo glyph — `overlay/lib/utils/constant.dart:18-24`, `assets/app_icons/icon-glyph.png`

Dùng `git grep appIconAssets` trong `overlay/`. Mọi chỗ dùng `appIconAssets[2]` **đều có `color:`** (tô màu) — **không phát hiện chỗ nào vẽ không tô**:
- `lib/modules/main_view/main_screen.dart:1569-1572` (`color: accent`)
- `lib/modules/more/about/about_screen.dart:46-49`, `lib/modules/more/more_screen.dart:53-56` (đen/trắng theo theme)
- `lib/modules/onboarding/onboarding_screen.dart:564-568`
- `lib/modules/widgets/loading_icon.dart:20-21` (`onSurface`)
- `lib/yomihub/ui/mangayomi_v2/mv2_adaptive.dart:725-728`, `mv2_nav_shell.dart:533-536` (`accent`)

Các chỗ dùng chỉ số 0/1 (không đổi): `eval/model/m_bridge.dart:927-928`, `providers/backup.dart:77`, `restore.dart:239`, `widgets/unified_restore.dart:667`. Không còn tham chiếu trực tiếp chuỗi `icon-glyph`/`app_icons/` ngoài `constant.dart` và `pubspec.yaml:176` (khai báo cả thư mục, nên glyph được đóng gói) .
- **R8 (Thấp)**: tương lai ai dùng `appIconAssets[2]` mà quên `color:` sẽ ra glyph trắng/ nền trắng; comment ở `constant.dart:21-22` đã cảnh báo — đủ. Có thể thêm test grep `appIconAssets\[2\]` (+ `color:` trong 8 dòng sau) nếu muốn khoá.
- Chưa kiểm tệp ảnh (không xem pixel); chưa có ảnh chụp thiết bị trong phạm vi việc này.

## 3. `redactSecrets` — `overlay/lib/utils/log/logger.dart:120-127, 135`

Regex `_secretParam` (121-124) che `api_key|apikey|access_token|refresh_token|token|password|passwd|login|client_secret|auth|sig` dạng `tên=giá trị`; gọi đầu `log()` (135) trước `classifyMessage` và cắt 16000 ký tự. Test: `test/yh_065_log_fixes_test.dart:173-186`.
- **R9 (Trung bình)**: chỉ che dạng query `k=v`. **Không che**: JSON `"api_key":"[DA-AN]"`/`"password":"[DA-AN]"`, header `Authorization: Bearer …`, `Cookie:`/`Set-Cookie:`, `key=`, `secret=[DA-AN], `session=`/`sid=`, userinfo `https://user:pass@host`. Log lỗi HTTP có thể in header/JSON → lộ. Đề xuất thêm:
```dart
static final RegExp _secretHeader = RegExp(
  r'((?:authorization|cookie|set-cookie|x-api-key)\s*[:=]\s*)[^\r\n]+', caseSensitive: false);
static final RegExp _secretJson = RegExp(
  r'''("(?:api[_-]?key|access_token|refresh_token|token|password|client_secret|secret)"\s*:\s*")[^"]*''', caseSensitive: false);
static final RegExp _userInfo = RegExp(r'(://[^/\s:@]+:)[^@\s/]+@');
```
- **R10 (Thấp)**: không có `\b` đầu từ nên `foo_token=` cũng bị che (tốt), nhưng `login=` che cả tham số vô hại; `sig` quá ngắn, có thể che `…sig=` lành tính (chấp nhận).
- **R11 (Thấp)**: `log()` che `message` nhưng `formatLine`/crash_reports ghi `error`/stack ở chỗ khác (nếu có) có thể không qua `redactSecrets` — cần kiểm `git grep crash_reports` ngoài phạm vi đã đọc.
- Test thêm: `"password":"[DA-AN]"`, `Authorization: Bearer xyz`, `https://u:p@h/` → không chứa giá trị; và chuỗi không có bí mật giữ nguyên.

## 4. Sao lưu — `overlay/lib/yomihub/backup/yomi_backup_extras.dart`

- `_runtimeKeys` (48) lọc khi **xuất** (117) và khi **khôi phục** (188) — đúng cả hai chiều. **R12 (Thấp)**: khoá chỉ nằm trong tập này; nếu có thêm khoá runtime (vd cờ crash guard khác) phải thêm tay.
- Khôi phục repo (143-166): `known` đã migrate (148-150), `nu = migrateUrl` (154), bỏ qua rỗng/trùng (155), gán lại `jsonUrl`/`website` (158-161) — logic đúng; trường hợp `jsonUrl == null` → `nu=''` → bị bỏ qua (có chủ ý). **R13 (Thấp)**: `r.website!` chỉ migrate khi không null (159) — ổn. Không thấy lỗi.
- `overlay/lib/yomihub/cloud/cloud_backup_screen.dart:61-70` (`_makeBackup`): loại mục `8` (nhạy cảm) cho tệp rời máy — đúng ý. **R14 (đã xác minh, không lỗi)**: `overlay/lib/modules/more/data_and_storage/providers/backup.dart:224-227` gọi `collect(... includeSensitive: list.contains(8))` nên bỏ mục 8 khỏi `list` là đủ loại khoá nhạy cảm; `yomi_backup_extras.dart:114,118` áp dụng.
- `overlay/lib/modules/more/data_and_storage/providers/storage_usage.dart:62-70, 88-102`: `Isolate.run(() => _yomiDirSizeSync(path))` — đối số chỉ là `String` (an toàn để gửi isolate), hàm top-level (88) đúng yêu cầu; lỗi bị nuốt → 0. **R15 (Thấp)**: `build()` (16-19) gọi lại mỗi lần rebuild provider → mỗi lần quét đệ quy; chấp nhận. Dòng trống thừa 71 trước `}` (thẩm mỹ).

## Tóm tắt
Không có lỗi chặn phát hành. Nên sửa trước khi dựng lại (rẻ): **R1, R4** (xoá `comic/comics/manhuа`), cân nhắc **R2**, và **R9** là cải tiến bảo mật (0.6.6 nếu muốn).
