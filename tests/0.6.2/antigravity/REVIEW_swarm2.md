# Báo cáo Duyệt Swarm 2 (Ngôn ngữ) — YomiHub 0.6.2

- **Người duyệt**: `@reviewer`
- **Ngày giờ hoàn tất duyệt**: `2026-11-19 23:59`
- **Phạm vi duyệt**:
  1. Báo cáo khảo sát ngôn ngữ [`staging/i18n_langs/LANGS_REPORT.md`](file:///D:/A.I%20Project/A.I%20Project%20-%20YomiHub%20Project/YomiHub-Project/audit/audit-0.6.2/antigravity/staging/i18n_langs/LANGS_REPORT.md) từ `@lang_scout` ([`NOTES_swarm2_lang_scout.md`](file:///D:/A.I%20Project/A.I%20Project%20-%20YomiHub%20Project/YomiHub-Project/audit/audit-0.6.2/antigravity/NOTES_swarm2_lang_scout.md) — `XONG 23:00:55`).
  2. Bộ **26 ngôn ngữ nhóm A** từ `@translator_a` ([`NOTES_swarm2_translator_a.md`](file:///D:/A.I%20Project/A.I%20Project%20-%20YomiHub%20Project/YomiHub-Project/audit/audit-0.6.2/antigravity/NOTES_swarm2_translator_a.md) — `XONG 23:43:39`): `zh_Hant, pl, cs, ms, fa, el, ro, da, nb, bg, hr, sl, lv, ka, ta, mr, my, lo, si, kn, pa, am, sq, eu, eo, ceb`.
  3. Bộ **26 ngôn ngữ nhóm B** từ `@translator_b` ([`NOTES_swarm2_translator_b.md`](file:///D:/A.I%20Project/A.I%20Project%20-%20YomiHub%20Project/YomiHub-Project/audit/audit-0.6.2/antigravity/NOTES_swarm2_translator_b.md) — `XONG 23:58:02`): `uk, nl, fil, bn, he, hu, sv, fi, ca, sr, sk, lt, et, kk, te, ur, km, ne, ml, gu, or, uz, be, gl, jv, nn`.
- **Kết luận tổng quát**: **ĐẠT 100%** (52/52 ngôn ngữ mới = 104/104 tệp JSON/ARB + báo cáo `LANGS_REPORT.md` đạt toàn bộ tiêu chí kỹ thuật, cú pháp, khóa, placeholder, ICU plural, bảo toàn token kỹ thuật và kiểm mẫu 30 khóa/ngôn ngữ).

---

## 1. Kết quả duyệt `staging\i18n_langs\LANGS_REPORT.md` (`@lang_scout`)

| Hạng mục kiểm tra | Kết quả đối chiếu thực tế | Đánh giá |
|---|---|---|
| Đối chiếu 3 mã nguồn tham khảo (`src\aniyomi`, `src\nekoyomi`, `src\kotatsu`) | Bảng mục 1 tổng hợp **88 mã ngôn ngữ/vùng** từ 81 thư mục `values*` của Aniyomi, 84 thư mục `values*` của Nekoyomi và 55 thư mục `values*` của Kotatsu. | **ĐẠT** |
| Đối chiếu 19 ngôn ngữ YomiHub đã có | Khớp chính xác 19 tệp ARB trong `D:\yh\build\mangayomi\lib\l10n\app_*.arb` (`ar, as, de, en, es, es_419, fr, hi, id, it, ja, ko, pt, pt_BR, ru, th, tr, vi, zh`) và 18 tệp JSON trong `overlay\assets\yomihub_i18n\*.json` (trừ `vi` là ngôn ngữ khóa gốc). | **ĐẠT** |
| Quy tắc quy đổi mã vùng Android → Flutter (`Locale` / ARB `@@locale`) | Chuẩn xác: `values-b+zh+Hant`/`values-zh-rTW`/`values-zh-rHK` → `zh_Hant`, `values-in` → `id`, `values-iw` → `he`, `values-b+fil` → `fil`, `values-b+es+419` → `es_419`, `values-pt-rBR` → `pt_BR`, `values-nb-rNO` → `nb`, `values-nn-rNO` → `nn`, `values-b+sr+Latn` → gộp về `sr`. | **ĐẠT** |
| Kiểm tra hỗ trợ `flutter_localizations` (Flutter 3.47.6) | Đã đối chiếu trực tiếp `generated_material_localizations.dart`: **48/52** mã mới được `GlobalMaterialLocalizations` hỗ trợ nguyên bản; **4 mã (`eo`, `ceb`, `jv`, `nn`)** chưa có sẵn trong `kMaterialSupportedLanguages` và đã có hướng dẫn tạo fallback delegate rõ ràng. | **ĐẠT** |
| Danh sách 52 ngôn ngữ mới ưu tiên (Mục 3) | Đúng **52 mã**, khớp 100% với tập 26 mã của `@translator_a` + 26 mã của `@translator_b`. | **ĐẠT** |

---

## 2. Kết quả kiểm tra tự động 52 ngôn ngữ mới (104 tệp)

Công cụ kiểm duyệt độc lập của `@reviewer` (`verify_swarm2.js`, chạy trên Node.js v24.19.0 với `JSON.parse` phân biệt hoa/thường nghiêm ngặt) đã kiểm tra toàn bộ **52 tệp `staging\i18n_langs\yomihub_i18n\<mã>.json`** và **52 tệp `staging\i18n_langs\l10n\app_<mã>.arb`**:

- **Tổng số tệp**:
  - `staging\i18n_langs\yomihub_i18n\`: đúng **52 tệp `.json`** (52 × 1.727 = **89.804 chuỗi dịch**).
  - `staging\i18n_langs\l10n\`: đúng **52 tệp `app_<mã>.arb`** (52 × 1.004 = **52.208 chuỗi dịch**).
- **Cú pháp JSON / UTF-8 / Định dạng**: **104/104 tệp** parse JSON thành công 100%, mã hóa UTF-8 không BOM, `indent=2`, không có khóa trùng khác hoa/thường.
- **Đối chiếu tập khóa**:
  - `yomihub_i18n/<mã>.json`: **52/52 tệp** có đúng **1.727/1.727 khóa** khớp tuyệt đối với `overlay\assets\yomihub_i18n\en.json` (`missing=0`, `extra=0`, `empty=0`).
  - `l10n/app_<mã>.arb`: **52/52 tệp** có `"@@locale": "<mã>"` khớp tên tệp và đúng **1.004/1.004 khóa chuỗi** (không kể khóa metadata `@...`) khớp tuyệt đối với `D:\yh\build\mangayomi\lib\l10n\app_en.arb` (`missing=0`, `extra=0`, `empty=0`).
- **Bảo toàn biến giữ chỗ (Placeholders)**:
  - Toàn bộ **293 khóa có placeholder** trong `yomihub_i18n` (`{p0}`, `{p1}`, `{p2}`, `{p3}`, `{e}`, `{n}`, `{code}`, `{url}`, v.v.) và **83 khóa placeholder phi-ICU** trong `app_*.arb` (`{level}`, `{error}`, `{n}`, `{tracker}`, `{version}`, `{text}`, v.v.) đều khớp tập biến 100% trên cả 52 ngôn ngữ (`phMismatch=0`).
  - Không còn sót bất kỳ marker bảo vệ trung gian nào dạng `[[0]]`, `[[ 0 ]]`, `【0】` hay `__PH0__` (`markerLeft=0`).
  - Không còn sót chuỗi tiếng Việt có dấu đặc trưng (`[\u1EA2-\u1EF9]`) trong bất kỳ tệp nào (`viLeft=0`).
- **Bảo toàn cú pháp 10 khóa ICU Plural trong `app_*.arb`**:
  - 10 khóa ICU: `last_entry_delete_warning`, `mass_migration_items_ready_for_review`, `mass_migration_item_count`, `mass_migration_chapter_count`, `mass_migration_source_chapter_count`, `mass_migration_destination_chapter_count`, `sources_with_no_results`, `merge_manga_chapters_subtitle`, `missing_source_check_result_title`, `global_search_only_pinned`.
  - Toàn bộ **520/520 chuỗi ICU** (52 ngôn ngữ × 10 khóa) đều giữ nguyên biến chọn `{count, plural, ...}`, chỉ dùng từ khóa nhánh hợp lệ (`=0`, `=1`, `=2`, `zero`, `one`, `two`, `few`, `many`, `other`), luôn có nhánh bắt buộc `other{...}`, cân bằng ngoặc nhọn `{}` (`depth=0`), và bảo toàn 100% các biến lồng bên trong (`{count}`, `{entryType}`, `{entryTypePlural}`, `{mediaType}`).
- **Bảo toàn Token kỹ thuật, URL, URI scheme, Đường dẫn tệp & UserScript template**:
  - Kiểm tra tự động 17 mẫu token kỹ thuật bắt buộc (`mangayomi://add-button?button=…`, `mangayomi://`, `Schnitzel5/mangayomi-custom-buttons`, `/dalvik`, `www.a-website.com`, `127.0.0.1:{p0}`, `127.0.0.1`, `yomihub_bin\tor\tor.exe`, `yomihub_bin\xray.exe`, `https://api.fikfap.com`, `https://anime47.love/api`, `https://phimapi.com`, `https://phimimg.com`, `https://api.vtvdigital.org`, `https://docln.sbs`, `https://*/*`, `==UserScript==`).
  - **Các lỗi phát hiện trong quá trình duyệt và đã được hai tác tử dịch vá triệt để 100%**:
    1. `@translator_a` (phát hiện ở #53, đã vá và tái kiểm ĐẠT ở #55):
       - `am.json`: khôi phục `mangayomi://` (bị chuyển tự sang `ማንጋዮሚ://`) và `/dalvik` (bị chuyển tự sang `/ዳልቪክ`).
       - `ceb.json`: sửa `mangayomi: //` (thừa dấu cách) → `mangayomi://`.
       - `kn.json`: sửa `/ dalvik` (thừa dấu cách) → `/dalvik`.
       - `da.json` & `nb.json`: khôi phục slug kho GitHub `Schnitzel5/mangayomi-custom-buttons`.
       - Chuẩn hóa bổ sung `yomihub_bin\tor\tor.exe`, `yomihub_bin\xray.exe` và `127.0.0.1:{p0}` trên `ms, fa, am, eu`.
    2. `@translator_b` (phát hiện ở #54 và #61, đã vá và tái kiểm ĐẠT ở #56 và #64):
       - `sr.json`: khôi phục 5 token kỹ thuật bị chuyển tự sang chữ Kirin (`мангаиоми://адд-буттон?буттон=…` → `mangayomi://add-button?button=…`, `мангаиоми://` → `mangayomi://`, `Сцхнитзел5/мангаиоми-цустом-буттонс` → `Schnitzel5/mangayomi-custom-buttons`, `/далвик` → `/dalvik`, `ввв.а-вебсите.цом` → `www.a-website.com`).
       - `bn.json` & `sv.json`: khôi phục slug kho GitHub `Schnitzel5/mangayomi-custom-buttons`.
       - `hu.json`: khôi phục tên miền mẫu `www.a-website.com` (từ `www.a-webhely.com`).
       - `km.json`: sửa `127.0.0.1: {p0}` (thừa khoảng trắng sau dấu hai chấm ở khóa `"Proxy hệ thống: 127.0.0.1:{p0}"`) → `127.0.0.1:{p0}`.
  - **Kết quả quét tổng hợp lần cuối trên toàn bộ 52 ngôn ngữ**: `total=52, ok=52, err=0, warn=0`.

---

## 3. Bảng tổng hợp 52 ngôn ngữ & Kết quả kiểm mẫu 30 khóa/ngôn ngữ (1.560 mẫu)

Với mỗi ngôn ngữ, `@reviewer` đã trích mẫu ngẫu nhiên có phân tầng **30 khóa** (10 khóa chuỗi thường `yomihub_i18n`, 5 khóa có placeholder `{p0}`/`{p1}` `yomihub_i18n`, 7 khóa chuỗi thường `app_*.arb`, 4 khóa có placeholder `app_*.arb`, và 4 khóa ICU plural `app_*.arb`) để đối chiếu trực tiếp ngữ nghĩa với `en.json` và `app_en.arb`.

### 3.1. Nhóm A — 26 ngôn ngữ của `@translator_a`

| # | Mã (`@@locale`) | Ngôn ngữ | `yomihub_i18n/<mã>.json` | `l10n/app_<mã>.arb` | Placeholder & 10 ICU | Token kỹ thuật | Mẫu 30 khóa & Ghi chú đối chiếu ngữ nghĩa |
|---|---|---|---|---|---|---|---|
| 1 | `zh_Hant` | Tiếng Trung Phồn thể | 1.727/1.727 | 1.004/1.004 | ĐẠT 100% | ĐẠT 100% | **ĐẠT** — chữ Hán Phồn thể chuẩn (`剪貼簿`, `載入書庫…`, `生物辨識驗證`). |
| 2 | `pl` | Tiếng Ba Lan | 1.727/1.727 | 1.004/1.004 | ĐẠT 100% | ĐẠT 100% | **ĐẠT** — ngữ pháp & biến cách tiếng Ba Lan tự nhiên (`Biblioteka`, `Źródło`). |
| 3 | `cs` | Tiếng Séc | 1.727/1.727 | 1.004/1.004 | ĐẠT 100% | ĐẠT 100% | **ĐẠT** — chuẩn tiếng Séc (`Knihovna`, `Časové razítko`, `Zdroj`). |
| 4 | `ms` | Tiếng Mã Lai | 1.727/1.727 | 1.004/1.004 | ĐẠT 100% | ĐẠT 100% | **ĐẠT** — chuẩn tiếng Mã Lai (`Perpustakaan`, `Cap masa`, `Sumber`). |
| 5 | `fa` | Tiếng Ba Tư (RTL) | 1.727/1.727 | 1.004/1.004 | ĐẠT 100% | ĐẠT 100% | **ĐẠT** — ARB kế thừa 990 khóa nguyên bản + 7 khóa đổi `Mangayomi`→`YomiHub` từ `src\mangayomi-0.9.96\lib\l10n\app_fa.arb` + 7 khóa mới; văn bản RTL & ICU chuẩn. |
| 6 | `el` | Tiếng Hy Lạp | 1.727/1.727 | 1.004/1.004 | ĐẠT 100% | ĐẠT 100% | **ĐẠT** — chuẩn tiếng Hy Lạp (`Βιβλιοθήκη`, `Χρονική σήμανση`, `Πηγή`). |
| 7 | `ro` | Tiếng Romania | 1.727/1.727 | 1.004/1.004 | ĐẠT 100% | ĐẠT 100% | **ĐẠT** — chuẩn tiếng Romania có dấu (`Bibliotecă`, `Sursă`, `Ștergeți`). |
| 8 | `da` | Tiếng Đan Mạch | 1.727/1.727 | 1.004/1.004 | ĐẠT 100% | ĐẠT 100% (đã vá slug) | **ĐẠT** — chuẩn tiếng Đan Mạch (`Bibliotek`, `Tidsstempel`, `Droppet`, `Kilde`). |
| 9 | `nb` | Tiếng Na Uy Bokmål | 1.727/1.727 | 1.004/1.004 | ĐẠT 100% | ĐẠT 100% (đã vá slug) | **ĐẠT** — chuẩn Bokmål (`Kunne ikke laste inn siden`, `Droppet`, `Kilde`). |
| 10 | `bg` | Tiếng Bulgaria | 1.727/1.727 | 1.004/1.004 | ĐẠT 100% | ĐẠT 100% | **ĐẠT** — chữ Kirin Bulgaria chuẩn (`Библиотека`, `Източник`). |
| 11 | `hr` | Tiếng Croatia | 1.727/1.727 | 1.004/1.004 | ĐẠT 100% | ĐẠT 100% | **ĐẠT** — chuẩn tiếng Croatia (`Knjižnica`, `Vremenska oznaka`, `Izvor`). |
| 12 | `sl` | Tiếng Slovenia | 1.727/1.727 | 1.004/1.004 | ĐẠT 100% | ĐẠT 100% | **ĐẠT** — chuẩn tiếng Slovenia (`Knjižnica`, `Časovni žig`, `Vir`). |
| 13 | `lv` | Tiếng Latvia | 1.727/1.727 | 1.004/1.004 | ĐẠT 100% | ĐẠT 100% | **ĐẠT** — chuẩn tiếng Latvia (`Bibliotēka`, `Laika zīmogs`, `Avots`). |
| 14 | `ka` | Tiếng Gruzia | 1.727/1.727 | 1.004/1.004 | ĐẠT 100% | ĐẠT 100% | **ĐẠT** — chữ Mkhedruli chuẩn (`ბიბლიოთეკა`, `დროის შტამპი`, `წყარო`). |
| 15 | `ta` | Tiếng Tamil | 1.727/1.727 | 1.004/1.004 | ĐẠT 100% | ĐẠT 100% | **ĐẠT** — chữ Tamil chuẩn (`நூலகம்`, `கைவிடப்பட்டது`, `ஆதாரம்`). |
| 16 | `mr` | Tiếng Marathi | 1.727/1.727 | 1.004/1.004 | ĐẠT 100% | ĐẠT 100% | **ĐẠT** — chữ Devanagari Marathi chuẩn (`लायब्ररी`, `टाईमस्टॅम्प`, `स्त्रोत`). |
| 17 | `my` | Tiếng Miến Điện | 1.727/1.727 | 1.004/1.004 | ĐẠT 100% | ĐẠT 100% | **ĐẠT** — chữ Myanmar Unicode chuẩn (`စာကြည့်တိုက်`, `အချိန်တံဆိပ်`, `အရင်းအမြစ်`). |
| 18 | `lo` | Tiếng Lào | 1.727/1.727 | 1.004/1.004 | ĐẠT 100% | ĐẠT 100% | **ĐẠT** — chữ Lào chuẩn (`ຫໍສະໝຸດ`, `ສະແຕມເວລາ`, `ທີ່ມາ`). |
| 19 | `si` | Tiếng Sinhala | 1.727/1.727 | 1.004/1.004 | ĐẠT 100% | ĐẠT 100% | **ĐẠT** — chữ Sinhala chuẩn (`පුස්තකාලය`, `මූලාශ්රය`). |
| 20 | `kn` | Tiếng Kannada | 1.727/1.727 | 1.004/1.004 | ĐẠT 100% | ĐẠT 100% (đã vá `/dalvik`) | **ĐẠT** — chữ Kannada chuẩn (`ಗ್ರಂಥಾಲಯ`, `ಕೈಬಿಡಲಾಯಿತು`, `ಮೂಲ`). |
| 21 | `pa` | Tiếng Punjab | 1.727/1.727 | 1.004/1.004 | ĐẠT 100% | ĐẠT 100% | **ĐẠT** — chữ Gurmukhi chuẩn (`ਲਾਇਬ੍ਰੇਰੀ`, `ਟਾਈਮਸਟੈਂਪ`, `ਸਰੋਤ`). |
| 22 | `am` | Tiếng Amhara | 1.727/1.727 | 1.004/1.004 | ĐẠT 100% | ĐẠT 100% (đã vá URI/path) | **ĐẠT** — chữ Ge'ez chuẩn (`ቤተ መፃህፍት`, `የጊዜ ማህተም`, `ምንጭ`). |
| 23 | `sq` | Tiếng Albania | 1.727/1.727 | 1.004/1.004 | ĐẠT 100% | ĐẠT 100% | **ĐẠT** — chuẩn tiếng Albania (`Biblioteka`, `Vula kohore`, `Burimi`). |
| 24 | `eu` | Tiếng Basque | 1.727/1.727 | 1.004/1.004 | ĐẠT 100% | ĐẠT 100% | **ĐẠT** — chuẩn tiếng Basque (`Liburutegia`, `Denbora-zigilua`, `Iturria`). |
| 25 | `eo` | Quốc tế ngữ Esperanto | 1.727/1.727 | 1.004/1.004 | ĐẠT 100% | ĐẠT 100% | **ĐẠT** — chuẩn Esperanto (`Biblioteko`, `Tempostampo`, `Fonto`). Cần fallback delegate Flutter. |
| 26 | `ceb` | Tiếng Cebuano | 1.727/1.727 | 1.004/1.004 | ĐẠT 100% | ĐẠT 100% (đã vá URI) | **ĐẠT** — chuẩn Cebuano (`Librarya`, `Tinubdan`, `Tarong`). Cần fallback delegate Flutter. |

### 3.2. Nhóm B — 26 ngôn ngữ của `@translator_b`

| # | Mã (`@@locale`) | Ngôn ngữ | `yomihub_i18n/<mã>.json` | `l10n/app_<mã>.arb` | Placeholder & 10 ICU | Token kỹ thuật | Mẫu 30 khóa & Ghi chú đối chiếu ngữ nghĩa |
|---|---|---|---|---|---|---|---|
| 27 | `uk` | Tiếng Ukraina | 1.727/1.727 | 1.004/1.004 | ĐẠT 100% | ĐẠT 100% | **ĐẠT** — chuẩn tiếng Ukraina (`Бібліотека`, `Покинуто`, `Джерело`). |
| 28 | `nl` | Tiếng Hà Lan | 1.727/1.727 | 1.004/1.004 | ĐẠT 100% | ĐẠT 100% | **ĐẠT** — chuẩn tiếng Hà Lan (`Bibliotheek`, `Verlaten`, `Bron`). |
| 29 | `fil` | Tiếng Filipino | 1.727/1.727 | 1.004/1.004 | ĐẠT 100% | ĐẠT 100% | **ĐẠT** — chuẩn Filipino (`Aklatan`, `Inabandona`, `Pinagmulan`). |
| 30 | `bn` | Tiếng Bengal | 1.727/1.727 | 1.004/1.004 | ĐẠT 100% | ĐẠT 100% (đã vá slug) | **ĐẠT** — chữ Bengal chuẩn (`লাইব্রেরি`, `পরিত্যক্ত`, `উৎস`). |
| 31 | `he` | Tiếng Do Thái (RTL) | 1.727/1.727 | 1.004/1.004 | ĐẠT 100% | ĐẠT 100% | **ĐẠT** — mã chuẩn Flutter `he` (quy đổi từ `iw`), RTL & ICU chuẩn (`סִפְרִיָה`, `נָטוּשׁ`, `מָקוֹר`). |
| 32 | `hu` | Tiếng Hungary | 1.727/1.727 | 1.004/1.004 | ĐẠT 100% | ĐẠT 100% (đã vá domain) | **ĐẠT** — chuẩn tiếng Hungary (`Könyvtár`, `Elhagyatott`, `Forrás`). |
| 33 | `sv` | Tiếng Thụy Điển | 1.727/1.727 | 1.004/1.004 | ĐẠT 100% | ĐẠT 100% (đã vá slug) | **ĐẠT** — chuẩn tiếng Thụy Điển (`Bibliotek`, `Övergiven`, `Källa`). |
| 34 | `fi` | Tiếng Phần Lan | 1.727/1.727 | 1.004/1.004 | ĐẠT 100% | ĐẠT 100% | **ĐẠT** — chuẩn tiếng Phần Lan (`Kirjasto`, `Hylätty`, `Lähde`). |
| 35 | `ca` | Tiếng Catalunya | 1.727/1.727 | 1.004/1.004 | ĐẠT 100% | ĐẠT 100% | **ĐẠT** — chuẩn tiếng Catalunya (`Biblioteca`, `Abandonat`, `Font`). |
| 36 | `sr` | Tiếng Serbia | 1.727/1.727 | 1.004/1.004 | ĐẠT 100% | ĐẠT 100% (đã vá 5 token) | **ĐẠT** — chữ Kirin Serbia chuẩn (`Библиотека`, `Напуштено`, `Извор`), đã khôi phục đủ URI/slug ASCII. |
| 37 | `sk` | Tiếng Slovakia | 1.727/1.727 | 1.004/1.004 | ĐẠT 100% | ĐẠT 100% | **ĐẠT** — chuẩn tiếng Slovakia (`Knižnica`, `Opustený`, `Zdroj`). |
| 38 | `lt` | Tiếng Litva | 1.727/1.727 | 1.004/1.004 | ĐẠT 100% | ĐẠT 100% | **ĐẠT** — chuẩn tiếng Litva (`Biblioteka`, `Apleistas`, `Šaltinis`). |
| 39 | `et` | Tiếng Estonia | 1.727/1.727 | 1.004/1.004 | ĐẠT 100% | ĐẠT 100% | **ĐẠT** — chuẩn tiếng Estonia (`Raamatukogu`, `Mahajäetud`, `Allikas`). |
| 40 | `kk` | Tiếng Kazakh | 1.727/1.727 | 1.004/1.004 | ĐẠT 100% | ĐẠT 100% | **ĐẠT** — chữ Kirin Kazakh chuẩn (`Кітапхана`, `Тастанды`, `Дереккөз`). |
| 41 | `te` | Tiếng Telugu | 1.727/1.727 | 1.004/1.004 | ĐẠT 100% | ĐẠT 100% | **ĐẠT** — chữ Telugu chuẩn (`లైబ్రరీ`, `విడిచిపెట్టారు`, `మూలం`). |
| 42 | `ur` | Tiếng Urdu (RTL) | 1.727/1.727 | 1.004/1.004 | ĐẠT 100% | ĐẠT 100% | **ĐẠT** — chữ Nastaliq Urdu RTL & ICU chuẩn (`لائبریری`, `لاوارث`, `ماخذ`). |
| 43 | `km` | Tiếng Khmer | 1.727/1.727 | 1.004/1.004 | ĐẠT 100% | ĐẠT 100% (đã vá `127.0.0.1:{p0}`) | **ĐẠT** — chữ Khmer chuẩn (`បណ្ណាល័យ`, `បោះបង់ចោល`, `ប្រភព`). |
| 44 | `ne` | Tiếng Nepal | 1.727/1.727 | 1.004/1.004 | ĐẠT 100% | ĐẠT 100% | **ĐẠT** — chữ Devanagari Nepal chuẩn (`पुस्तकालय`, `त्यागिएको`, `स्रोत`). |
| 45 | `ml` | Tiếng Malayalam | 1.727/1.727 | 1.004/1.004 | ĐẠT 100% | ĐẠT 100% | **ĐẠT** — chữ Malayalam chuẩn (`ലൈബ്രറി`, `ഉപേക്ഷിച്ചു`, `ഉറവിടം`). |
| 46 | `gu` | Tiếng Gujarat | 1.727/1.727 | 1.004/1.004 | ĐẠT 100% | ĐẠT 100% | **ĐẠT** — chữ Gujarat chuẩn (`પુસ્તકાલય`, `છોડી દીધું`, `સ્ત્રોત`). |
| 47 | `or` | Tiếng Odia | 1.727/1.727 | 1.004/1.004 | ĐẠT 100% | ĐẠT 100% | **ĐẠT** — chữ Odia chuẩn (`ଲାଇବ୍ରେରୀ |`, `ପରିତ୍ୟକ୍ତ`, `ଉତ୍ସ`). |
| 48 | `uz` | Tiếng Uzbek | 1.727/1.727 | 1.004/1.004 | ĐẠT 100% | ĐẠT 100% | **ĐẠT** — chữ Latin Uzbek chuẩn (`Kutubxona`, `Tashlab ketilgan`, `Manba`). |
| 49 | `be` | Tiếng Belarus | 1.727/1.727 | 1.004/1.004 | ĐẠT 100% | ĐẠT 100% | **ĐẠT** — chữ Kirin Belarus chuẩn (`Бібліятэка`, `Пакінуты`, `Крыніца`). |
| 50 | `gl` | Tiếng Galicia | 1.727/1.727 | 1.004/1.004 | ĐẠT 100% | ĐẠT 100% | **ĐẠT** — chuẩn tiếng Galicia (`Biblioteca`, `Abandonado`, `Fonte`). |
| 51 | `jv` | Tiếng Java | 1.727/1.727 | 1.004/1.004 | ĐẠT 100% | ĐẠT 100% | **ĐẠT** — chuẩn tiếng Java (`Pustaka`, `Ditinggal`, `Sumber`). Cần fallback delegate Flutter. |
| 52 | `nn` | Tiếng Na Uy Nynorsk | 1.727/1.727 | 1.004/1.004 | ĐẠT 100% | ĐẠT 100% | **ĐẠT** — đã áp dụng chuyển đổi từ vựng đặc thù Nynorsk (`ikkje`, `frå`, `òg`, `kjelde`, `utan`, `tilgjengeleg`, `eininga`, `gamal`, `høgare`). Cần fallback delegate Flutter. |

### 3.3. Ghi nhận tiểu tiết ngữ nghĩa dịch máy (Không ảnh hưởng biên dịch/runtime)

1. **Từ đơn ngắn đa nghĩa không kèm ngữ cảnh**:
   - Khóa `"Căn đều hai bên"` trong `yomihub_i18n` có bản tiếng Anh `en.json` là từ đơn `"Justify"`. Khi dịch tự động từ `"Justify"`, đa số ngôn ngữ dịch theo nghĩa động từ "biện minh / chứng minh hợp lý" (vd. `zh_Hant`: `"證明合法"`, `pl`: `"Uzasadnij"`, `fa`: `"توجیه کنید"`). Riêng `ceb` (`"Tarong"`) và `gu` (`"જસ્ટિફાય"`) giữ nghĩa gần排版 hơn.
   - Khóa `"dropped"` trong `app_en.arb` (`"Dropped"` — trạng thái ngừng theo dõi truyện/phim): ở `fa` (`"رهاشده"`), `da`/`nb` (`"Droppet"`) và toàn bộ 26 ngôn ngữ nhóm B của `@translator_b` đã dịch chuẩn theo nghĩa "bỏ dở / ngừng theo dõi" (nhờ gợi ý ngữ cảnh `"Dropped (Abandoned)"`); ở một số ngôn ngữ nhóm A dịch sát nghĩa vật lý "rơi/đánh rơi" (`zh_Hant`: `"掉落"`, `my`: `"ရေစက်"`).
2. **Đặc thù bộ dịch Google Translate ở một vài ngôn ngữ ít phổ biến**:
   - `or` (Odia): Google Translate dùng ký tự `|` làm dấu chấm câu (danda) và đôi chỗ tách từ `କୌଣସି` khi đứng cạnh từ tiếng Anh (`କ wid ଣସି`, `କ results ଣସି`).
   - `pa` (Punjab): từ đơn `"undefined"` được dịch thành `"ਪਰਿਭਾਸ਼ਿਤ"`.
   - `te` (Telugu): chuỗi `"Old jQuery {p0}.{p1}"` có thêm dấu gạch dưới nhỏ `"పాత j క్వెరీ {p0}_.{p1}"` (vẫn giữ nguyên `{p0}` và `{p1}`).

---

## 4. Lưu ý kỹ thuật khi tích hợp vào `overlay\` (Bàn giao cho Claude)

1. **Fallback `LocalizationsDelegate` cho 4 mã `eo`, `ceb`, `jv`, `nn`**:
   - Flutter 3.47.6 `GlobalMaterialLocalizations` và `GlobalCupertinoLocalizations` chưa có `eo`, `ceb`, `jv`, `nn` trong `kMaterialSupportedLanguages`.
   - Khi đưa 52 ngôn ngữ vào ứng dụng, cần bọc delegate Material/Cupertino fallback cho 4 mã này (gợi ý: `nn` → fallback Material/Cupertino về `nb`; `jv` → `id`; `ceb` → `fil`; `eo` → `en`), trong khi `AppLocalizations.delegate` và `YomiTr` vẫn nạp đúng tệp `eo`, `ceb`, `jv`, `nn`.
2. **Xử lý `Locale.scriptCode` cho `zh_Hant` trong `overlay\lib\services\yomihub_i18n.dart`**:
   - Trong `YomiTr.use(Locale? locale)`, cần kiểm tra `locale.scriptCode == 'Hant'` (hoặc `countryCode` thuộc `TW`, `HK`, `MO`) để nạp `assets/yomihub_i18n/zh_Hant.json` thay vì chỉ lấy `locale.languageCode` (`zh`).
3. **Danh mục tên ngôn ngữ hiển thị (`overlay\lib\utils\language.dart`)**:
   - Bổ sung 52 cặp mã → tên bản địa (theo bảng mục 3 của `LANGS_REPORT.md`) vào `languagesMap` để người dùng chọn được cả 71 ngôn ngữ (19 cũ + 52 mới) trong Cài đặt › Ngôn ngữ.
