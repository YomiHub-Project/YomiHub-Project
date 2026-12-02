# Báo cáo khảo sát ngôn ngữ (YomiHub 0.6.2 — Swarm 2 / `@lang_scout`)

> Nguồn dữ liệu: truy vấn trực tiếp GitHub API ngày 19/11/2026 (không clone repo) và đối chiếu trực tiếp `overlay/assets/yomihub_i18n/*.json` + `D:\yh\build\mangayomi\lib\l10n\app_*.arb`.

## Tổng quan nguồn dữ liệu & thống kê đối chiếu

| Nguồn kiểm tra | Đường dẫn / Endpoint GitHub API | Số thư mục / tệp thô | Số mã ngôn ngữ | Ghi chú |
|---|---|---:|---:|---|
| **Aniyomi** (`i18n`) | `https://api.github.com/repos/aniyomiorg/aniyomi/contents/i18n/src/commonMain/moko-resources` | 67 thư mục | 67 (`base` + 66) | `base` = Tiếng Anh mặc định (`en`). |
| **Aniyomi** (`i18n-aniyomi`) | `https://api.github.com/repos/aniyomiorg/aniyomi/contents/i18n-aniyomi/src/commonMain/moko-resources` | 68 thư mục | 68 (`base` + 67) | Có thêm `ur` so với `i18n`. |
| **Nekoyomi** (`i18n`) | `https://api.github.com/repos/Seguaz/Nekoyomi/contents/i18n/src/commonMain/moko-resources` | 67 thư mục | 67 (`base` + 66) | Danh sách thư mục trùng khớp 100% với Aniyomi `i18n`. |
| **Nekoyomi** (`i18n-aniyomi`) | `https://api.github.com/repos/Seguaz/Nekoyomi/contents/i18n-aniyomi/src/commonMain/moko-resources` | 68 thư mục | 68 (`base` + 67) | Danh sách thư mục trùng khớp 100% với Aniyomi `i18n-aniyomi`. |
| **Kotatsu** (`res`) | `https://api.github.com/repos/KotatsuApp/Kotatsu/contents/app/src/main/res` | 98 thư mục | 67 (`values` + 66) | Đã lọc bỏ 23 thư mục tài nguyên không phải `values*` và 8 thư mục qualifier giao diện (`values-ldrtl`, `values-night`, `values-night-v31`, `values-sw360dp`, `values-v27`, `values-v31`, `values-v33`, `values-w600dp-land`). |
| **YomiHub** (`yomihub_i18n`) | `overlay\assets\yomihub_i18n\*.json` | 18 tệp JSON | 18 + `vi` ở khóa | 1.727 khóa/tệp (`en.json`); `vi` là khóa gốc trong JSON. |
| **YomiHub** (`l10n` ARB) | `D:\yh\build\mangayomi\lib\l10n\app_*.arb` | 19 tệp ARB | 19 (gồm `vi`) | 1.004 khóa chuỗi/tệp (`app_en.arb`, chưa tính `@*` metadata). |

- **Tổng hợp giao thoa 3 dự án (Aniyomi ∪ Nekoyomi ∪ Kotatsu)**: **85 mã ngôn ngữ duy nhất** sau quy đổi mã Android → Flutter.
  - Trong 85 mã đó: **18 mã** đã có ở YomiHub; còn lại **67 mã** chưa có.
  - Trong 67 mã chưa có: **50 mã** ngôn ngữ chính/phổ biến được đưa vào danh sách dịch mới + **17 mã** phương ngữ / vùng miền / cổ / hiếm giữ lại tham khảo ở Mục 2.
- **YomiHub có riêng**: `es_419` (không có thư mục riêng trong 3 dự án nguồn) → tổng YomiHub hiện có **19 mã**.
- **Bổ sung theo `BRIEF_swarm2_062.md` & phân công Swarm 2**: thêm `sl` (Tiếng Slovenia) và `lo` (Tiếng Lào) vào nhóm ngôn ngữ phổ biến mới (`50 + 2 = 52` ngôn ngữ mới, chia đều cho `@translator_a` 26 mã và `@translator_b` 26 mã).
- **Tổng số hàng trong bảng đối chiếu**: **88 mã** (`19` đã có + `52` mới + `17` phương ngữ/hiếm).

---

## 1. Bảng đối chiếu đầy đủ (88 mã)

> Thứ tự hiển thị: (A) 19 mã YomiHub đã có → (B) 52 mã ngôn ngữ mới theo thứ tự ưu tiên 1–52 → (C) 17 mã phương ngữ/hiếm từ 3 dự án.

| STT | Mã Flutter / YomiHub | Mã Android gốc | Tên ngôn ngữ | Aniyomi | Nekoyomi | Kotatsu | YomiHub đã có | Phân loại / Phân công |
|---:|---|---|---|---|---|---|---|---|
| 1 | `ar` | Aniyomi/Nekoyomi: `ar` / Kotatsu: `values-ar` | Tiếng Ả Rập (Arabic) | Có | Có | Có | Có (JSON + ARB) | Đã có sẵn |
| 2 | `as` | Aniyomi/Nekoyomi: `as` / Kotatsu: `values-as` | Tiếng Assam (Assamese) | Có | Có | Có | Có (JSON + ARB) | Đã có sẵn |
| 3 | `de` | Aniyomi/Nekoyomi: `de` / Kotatsu: `values-de` | Tiếng Đức (German) | Có | Có | Có | Có (JSON + ARB) | Đã có sẵn |
| 4 | `en` | Aniyomi/Nekoyomi: `base` / Kotatsu: `values` | Tiếng Anh (mặc định) (English) | Có (`base`) | Có (`base`) | Có (`values`) | Có (JSON + ARB) | Đã có sẵn |
| 5 | `es` | Aniyomi/Nekoyomi: `es` / Kotatsu: `values-es` | Tiếng Tây Ban Nha (Spanish) | Có | Có | Có | Có (JSON + ARB) | Đã có sẵn |
| 6 | `es_419` | *(Không có ở 3 repo)* | Tiếng Tây Ban Nha (Mỹ Latinh) (Spanish (Latin America)) | Không | Không | Không | Có (JSON + ARB) | Đã có (chỉ YomiHub/Mangayomi) |
| 7 | `fr` | Aniyomi/Nekoyomi: `fr` / Kotatsu: `values-fr` | Tiếng Pháp (French) | Có | Có | Có | Có (JSON + ARB) | Đã có sẵn |
| 8 | `hi` | Aniyomi/Nekoyomi: `hi` / Kotatsu: `values-hi` | Tiếng Hindi (Hindi) | Có | Có | Có | Có (JSON + ARB) | Đã có sẵn |
| 9 | `id` | Aniyomi/Nekoyomi: `in` / Kotatsu: `values-in` | Tiếng Indonesia (Indonesian) | Có | Có | Có | Có (JSON + ARB) | Đã có sẵn |
| 10 | `it` | Aniyomi/Nekoyomi: `it` / Kotatsu: `values-it` | Tiếng Ý (Italian) | Có | Có | Có | Có (JSON + ARB) | Đã có sẵn |
| 11 | `ja` | Aniyomi/Nekoyomi: `ja` / Kotatsu: `values-ja` | Tiếng Nhật (Japanese) | Có | Có | Có | Có (JSON + ARB) | Đã có sẵn |
| 12 | `ko` | Aniyomi/Nekoyomi: `ko` / Kotatsu: `values-ko` | Tiếng Hàn (Korean) | Có | Có | Có | Có (JSON + ARB) | Đã có sẵn |
| 13 | `pt` | Aniyomi/Nekoyomi: `pt` / Kotatsu: `values-pt` | Tiếng Bồ Đào Nha (Portuguese) | Có | Có | Có | Có (JSON + ARB) | Đã có sẵn |
| 14 | `pt_BR` | Aniyomi/Nekoyomi: `pt-rBR` / Kotatsu: `values-pt-rBR` | Tiếng Bồ Đào Nha (Brazil) (Portuguese (Brazil)) | Có | Có | Có | Có (JSON + ARB) | Đã có sẵn |
| 15 | `ru` | Aniyomi/Nekoyomi: `ru` / Kotatsu: `values-ru` | Tiếng Nga (Russian) | Có | Có | Có | Có (JSON + ARB) | Đã có sẵn |
| 16 | `th` | Aniyomi/Nekoyomi: `th` / Kotatsu: `values-th` | Tiếng Thái (Thai) | Có | Có | Có | Có (JSON + ARB) | Đã có sẵn |
| 17 | `tr` | Aniyomi/Nekoyomi: `tr` / Kotatsu: `values-tr` | Tiếng Thổ Nhĩ Kỳ (Turkish) | Có | Có | Có | Có (JSON + ARB) | Đã có sẵn |
| 18 | `vi` | Aniyomi/Nekoyomi: `vi` / Kotatsu: `values-vi` | Tiếng Việt (Vietnamese) | Có | Có | Có | Có (`app_vi.arb` + khóa gốc JSON) | Đã có sẵn |
| 19 | `zh` | Aniyomi/Nekoyomi: `zh-rCN` / Kotatsu: `values-zh-rCN` | Tiếng Trung (Giản thể) (Chinese (Simplified)) | Có | Có | Có | Có (JSON + ARB) | Đã có sẵn |
| 20 | `zh_Hant` | Aniyomi/Nekoyomi: `zh-rTW` / Kotatsu: `values-zh-rTW` | Tiếng Trung (Phồn thể) (Chinese (Traditional)) | Có | Có | Có | Chưa | Mới #1 → @translator_a (#1) |
| 21 | `uk` | Aniyomi/Nekoyomi: `uk` / Kotatsu: `values-uk` | Tiếng Ukraina (Ukrainian) | Có | Có | Có | Chưa | Mới #2 → @translator_b (#1) |
| 22 | `pl` | Aniyomi/Nekoyomi: `pl` / Kotatsu: `values-pl` | Tiếng Ba Lan (Polish) | Có | Có | Có | Chưa | Mới #3 → @translator_a (#2) |
| 23 | `nl` | Aniyomi/Nekoyomi: `nl` / Kotatsu: `values-nl` | Tiếng Hà Lan (Dutch) | Có | Có | Có | Chưa | Mới #4 → @translator_b (#2) |
| 24 | `cs` | Aniyomi/Nekoyomi: `cs` / Kotatsu: `values-cs` | Tiếng Séc (Czech) | Có | Có | Có | Chưa | Mới #5 → @translator_a (#3) |
| 25 | `fil` | Aniyomi/Nekoyomi: `fil` / Kotatsu: `values-fil` | Tiếng Philippines (Filipino) | Có | Có | Có | Chưa | Mới #6 → @translator_b (#3) |
| 26 | `ms` | Aniyomi/Nekoyomi: `ms` / Kotatsu: `values-ms` | Tiếng Mã Lai (Malay) | Có | Có | Có | Chưa | Mới #7 → @translator_a (#4) |
| 27 | `bn` | Aniyomi/Nekoyomi: `bn` / Kotatsu: `values-bn` | Tiếng Bengal (Bengali) | Có | Có | Có | Chưa | Mới #8 → @translator_b (#4) |
| 28 | `fa` | Aniyomi/Nekoyomi: `fa` / Kotatsu: `values-fa` | Tiếng Ba Tư (Persian) | Có | Có | Có | Chưa | Mới #9 → @translator_a (#5) |
| 29 | `he` | Aniyomi/Nekoyomi: `he` / Kotatsu: `values-iw` | Tiếng Do Thái (Hebrew) | Có | Có | Có | Chưa | Mới #10 → @translator_b (#5) |
| 30 | `el` | Aniyomi/Nekoyomi: `el` / Kotatsu: `values-el` | Tiếng Hy Lạp (Greek) | Có | Có | Có | Chưa | Mới #11 → @translator_a (#6) |
| 31 | `hu` | Aniyomi/Nekoyomi: `hu` / Kotatsu: `values-hu` | Tiếng Hungary (Hungarian) | Có | Có | Có | Chưa | Mới #12 → @translator_b (#6) |
| 32 | `ro` | Aniyomi/Nekoyomi: `ro` / Kotatsu: `values-ro` | Tiếng Romania (Romanian) | Có | Có | Có | Chưa | Mới #13 → @translator_a (#7) |
| 33 | `sv` | Aniyomi/Nekoyomi: `sv` / Kotatsu: `values-sv` | Tiếng Thụy Điển (Swedish) | Có | Có | Có | Chưa | Mới #14 → @translator_b (#7) |
| 34 | `da` | Aniyomi/Nekoyomi: `da` | Tiếng Đan Mạch (Danish) | Có | Có | Không | Chưa | Mới #15 → @translator_a (#8) |
| 35 | `fi` | Aniyomi/Nekoyomi: `fi` / Kotatsu: `values-fi` | Tiếng Phần Lan (Finnish) | Có | Có | Có | Chưa | Mới #16 → @translator_b (#8) |
| 36 | `nb` | Aniyomi/Nekoyomi: `nb-rNO` / Kotatsu: `values-nb-rNO` | Tiếng Na Uy Bokmål (Norwegian Bokmål) | Có | Có | Có | Chưa | Mới #17 → @translator_a (#9) |
| 37 | `ca` | Aniyomi/Nekoyomi: `ca` / Kotatsu: `values-ca` | Tiếng Catalan (Catalan) | Có | Có | Có | Chưa | Mới #18 → @translator_b (#9) |
| 38 | `bg` | Aniyomi/Nekoyomi: `bg` | Tiếng Bulgaria (Bulgarian) | Có | Có | Không | Chưa | Mới #19 → @translator_a (#10) |
| 39 | `sr` | Aniyomi/Nekoyomi: `sr` / Kotatsu: `values-sr` | Tiếng Serbia (Serbian) | Có | Có | Có | Chưa | Mới #20 → @translator_b (#10) |
| 40 | `hr` | Aniyomi/Nekoyomi: `hr` / Kotatsu: `values-hr` | Tiếng Croatia (Croatian) | Có | Có | Có | Chưa | Mới #21 → @translator_a (#11) |
| 41 | `sk` | Aniyomi/Nekoyomi: `sk` | Tiếng Slovakia (Slovak) | Có | Có | Không | Chưa | Mới #22 → @translator_b (#11) |
| 42 | `sl` | *(Không có ở 3 repo)* | Tiếng Slovenia (Slovenian) | Không | Không | Không | Chưa | Mới #23 → @translator_a (#12) |
| 43 | `lt` | Aniyomi/Nekoyomi: `lt` / Kotatsu: `values-lt` | Tiếng Litva (Lithuanian) | Có | Có | Có | Chưa | Mới #24 → @translator_b (#12) |
| 44 | `lv` | Aniyomi/Nekoyomi: `lv` / Kotatsu: `values-lv` | Tiếng Latvia (Latvian) | Có | Có | Có | Chưa | Mới #25 → @translator_a (#13) |
| 45 | `et` | Kotatsu: `values-et` | Tiếng Estonia (Estonian) | Không | Không | Có | Chưa | Mới #26 → @translator_b (#13) |
| 46 | `ka` | Aniyomi/Nekoyomi: `ka-rGE` | Tiếng Gruzia (Georgian) | Có | Có | Không | Chưa | Mới #27 → @translator_a (#14) |
| 47 | `kk` | Aniyomi/Nekoyomi: `kk` / Kotatsu: `values-kk` | Tiếng Kazakh (Kazakh) | Có | Có | Có | Chưa | Mới #28 → @translator_b (#14) |
| 48 | `ta` | Aniyomi/Nekoyomi: `ta` / Kotatsu: `values-ta` | Tiếng Tamil (Tamil) | Có | Có | Có | Chưa | Mới #29 → @translator_a (#15) |
| 49 | `te` | Aniyomi/Nekoyomi: `te` / Kotatsu: `values-te` | Tiếng Telugu (Telugu) | Có | Có | Có | Chưa | Mới #30 → @translator_b (#15) |
| 50 | `mr` | Aniyomi/Nekoyomi: `mr` | Tiếng Marathi (Marathi) | Có | Có | Không | Chưa | Mới #31 → @translator_a (#16) |
| 51 | `ur` | Aniyomi/Nekoyomi: `ur` | Tiếng Urdu (Urdu) | Có (`i18n-aniyomi`) | Có (`i18n-aniyomi`) | Không | Chưa | Mới #32 → @translator_b (#16) |
| 52 | `my` | Aniyomi/Nekoyomi: `my` / Kotatsu: `values-my` | Tiếng Miến Điện (Burmese) | Có | Có | Có | Chưa | Mới #33 → @translator_a (#17) |
| 53 | `km` | Aniyomi/Nekoyomi: `km` / Kotatsu: `values-km` | Tiếng Khmer (Khmer) | Có | Có | Có | Chưa | Mới #34 → @translator_b (#17) |
| 54 | `lo` | *(Không có ở 3 repo)* | Tiếng Lào (Lao) | Không | Không | Không | Chưa | Mới #35 → @translator_a (#18) |
| 55 | `ne` | Aniyomi/Nekoyomi: `ne` / Kotatsu: `values-ne` | Tiếng Nepal (Nepali) | Có | Có | Có | Chưa | Mới #36 → @translator_b (#18) |
| 56 | `si` | Kotatsu: `values-si` | Tiếng Sinhala (Sinhala) | Không | Không | Có | Chưa | Mới #37 → @translator_a (#19) |
| 57 | `ml` | Aniyomi/Nekoyomi: `ml` / Kotatsu: `values-ml` | Tiếng Malayalam (Malayalam) | Có | Có | Có | Chưa | Mới #38 → @translator_b (#19) |
| 58 | `kn` | Aniyomi/Nekoyomi: `kn` | Tiếng Kannada (Kannada) | Có | Có | Không | Chưa | Mới #39 → @translator_a (#20) |
| 59 | `gu` | Kotatsu: `values-gu` | Tiếng Gujarat (Gujarati) | Không | Không | Có | Chưa | Mới #40 → @translator_b (#20) |
| 60 | `pa` | Kotatsu: `values-pa` | Tiếng Punjab (Ấn Độ / Gurmukhi) (Punjabi) | Không | Không | Có | Chưa | Mới #41 → @translator_a (#21) |
| 61 | `or` | Kotatsu: `values-or` | Tiếng Odia (Odia / Oriya) | Không | Không | Có | Chưa | Mới #42 → @translator_b (#21) |
| 62 | `am` | Aniyomi/Nekoyomi: `am` | Tiếng Amhara (Amharic) | Có | Có | Không | Chưa | Mới #43 → @translator_a (#22) |
| 63 | `uz` | Aniyomi/Nekoyomi: `uz` | Tiếng Uzbek (Uzbek) | Có | Có | Không | Chưa | Mới #44 → @translator_b (#22) |
| 64 | `sq` | Aniyomi/Nekoyomi: `sq` | Tiếng Albania (Albanian) | Có | Có | Không | Chưa | Mới #45 → @translator_a (#23) |
| 65 | `be` | Aniyomi/Nekoyomi: `be` / Kotatsu: `values-be` | Tiếng Belarus (Belarusian) | Có | Có | Có | Chưa | Mới #46 → @translator_b (#23) |
| 66 | `eu` | Aniyomi/Nekoyomi: `eu` / Kotatsu: `values-eu` | Tiếng Basque (Basque) | Có | Có | Có | Chưa | Mới #47 → @translator_a (#24) |
| 67 | `gl` | Aniyomi/Nekoyomi: `gl` | Tiếng Galicia (Galician) | Có | Có | Không | Chưa | Mới #48 → @translator_b (#24) |
| 68 | `eo` | Aniyomi/Nekoyomi: `eo` | Quốc tế ngữ (Esperanto) | Có | Có | Không | Chưa | Mới #49 → @translator_a (#25) |
| 69 | `jv` | Aniyomi/Nekoyomi: `jv` / Kotatsu: `values-jv` | Tiếng Java (Javanese) | Có | Có | Có | Chưa | Mới #50 → @translator_b (#25) |
| 70 | `ceb` | Aniyomi/Nekoyomi: `ceb` | Tiếng Cebuano (Cebuano) | Có | Có | Không | Chưa | Mới #51 → @translator_a (#26) |
| 71 | `nn` | Aniyomi/Nekoyomi: `nn` / Kotatsu: `values-nn` | Tiếng Na Uy Nynorsk (Norwegian Nynorsk) | Có | Có | Có | Chưa | Mới #52 → @translator_b (#26) |
| 72 | `ab` | Kotatsu: `values-ab` | Tiếng Abkhaz (Abkhazian) | Không | Không | Có | Chưa | Phương ngữ / hiếm (giữ tham khảo, chưa dịch đợt này) |
| 73 | `arq` | Kotatsu: `values-arq` | Tiếng Ả Rập Algérie (Algerian Arabic) | Không | Không | Có | Chưa | Phương ngữ / hiếm (giữ tham khảo, chưa dịch đợt này) |
| 74 | `arz` | Kotatsu: `values-arz` | Tiếng Ả Rập Ai Cập (Egyptian Arabic) | Không | Không | Có | Chưa | Phương ngữ / hiếm (giữ tham khảo, chưa dịch đợt này) |
| 75 | `bci` | Kotatsu: `values-bci` | Tiếng Baoulé (Baoulé) | Không | Không | Có | Chưa | Phương ngữ / hiếm (giữ tham khảo, chưa dịch đợt này) |
| 76 | `ckb` | Kotatsu: `values-ckb` | Tiếng Trung Kurd (Central Kurdish / Sorani) | Không | Không | Có | Chưa | Phương ngữ / hiếm (giữ tham khảo, chưa dịch đợt này) |
| 77 | `cv` | Aniyomi/Nekoyomi: `cv` | Tiếng Chuvash (Chuvash) | Có | Có | Không | Chưa | Phương ngữ / hiếm (giữ tham khảo, chưa dịch đợt này) |
| 78 | `en_GB` | Kotatsu: `values-en-rGB` | Tiếng Anh Anh (English (United Kingdom)) | Không | Không | Có | Chưa | Phương ngữ / hiếm (giữ tham khảo, chưa dịch đợt này) |
| 79 | `enm` | Kotatsu: `values-enm` | Tiếng Anh Trung đại (Middle English) | Không | Không | Có | Chưa | Phương ngữ / hiếm (giữ tham khảo, chưa dịch đợt này) |
| 80 | `frp` | Kotatsu: `values-frp` | Tiếng Franco-Provençal (Arpitan / Franco-Provençal) | Không | Không | Có | Chưa | Phương ngữ / hiếm (giữ tham khảo, chưa dịch đợt này) |
| 81 | `got` | Kotatsu: `values-got` | Tiếng Goth (Gothic) | Không | Không | Có | Chưa | Phương ngữ / hiếm (giữ tham khảo, chưa dịch đợt này) |
| 82 | `lzh` | Kotatsu: `values-lzh` | Văn ngôn (Hán văn cổ) (Literary / Classical Chinese) | Không | Không | Có | Chưa | Phương ngữ / hiếm (giữ tham khảo, chưa dịch đợt này) |
| 83 | `pa_PK` | Kotatsu: `values-pa-rPK` | Tiếng Punjab (Pakistan / Shahmukhi) (Punjabi (Pakistan)) | Không | Không | Có | Chưa | Phương ngữ / hiếm (giữ tham khảo, chưa dịch đợt này) |
| 84 | `sa` | Aniyomi/Nekoyomi: `sa` | Tiếng Phạn (Sanskrit) | Có | Có | Không | Chưa | Phương ngữ / hiếm (giữ tham khảo, chưa dịch đợt này) |
| 85 | `sah` | Aniyomi/Nekoyomi: `sah` | Tiếng Sakha (Yakut) (Sakha / Yakut) | Có | Có | Không | Chưa | Phương ngữ / hiếm (giữ tham khảo, chưa dịch đợt này) |
| 86 | `sc` | Aniyomi/Nekoyomi: `sc` | Tiếng Sardinia (Sardinian) | Có | Có | Không | Chưa | Phương ngữ / hiếm (giữ tham khảo, chưa dịch đợt này) |
| 87 | `sdh` | Aniyomi/Nekoyomi: `sdh` | Tiếng Nam Kurd (Southern Kurdish) | Có | Có | Không | Chưa | Phương ngữ / hiếm (giữ tham khảo, chưa dịch đợt này) |
| 88 | `yue_Hant` | Kotatsu: `values-b+yue+Hant` | Tiếng Quảng Đông (Phồn thể) (Cantonese (Traditional)) | Không | Không | Có | Chưa | Phương ngữ / hiếm (giữ tham khảo, chưa dịch đợt này) |

---

## 2. Quy tắc quy đổi mã Android → Flutter & giải thích các mã phương ngữ / hiếm

### 2.1. Quy tắc quy đổi mã Android (`moko-resources` / `res/values-*`) → Flutter (`yomihub_i18n` & `l10n/*.arb`)

| Mã Android gốc | Mã Flutter / YomiHub | Quy tắc & giải thích |
|---|---|---|
| `base` (Moko) / `values` (Android `res`) | `en` | Thư mục gốc mặc định (tiếng Anh) trong Aniyomi/Nekoyomi (`base`) và Kotatsu (`values`) ánh xạ sang `en` (`en.json`, `app_en.arb`). |
| `zh-rCN` / `values-zh-rCN` | `zh` | Tiếng Trung Giản thể: YomiHub đang chuẩn hóa tên tệp là `zh.json` và `app_zh.arb` (tránh thay đổi khóa hiện có). |
| `zh-rTW` / `values-zh-rTW` / `values-b+zh+Hant` | `zh_Hant` | Tiếng Trung Phồn thể: trong 3 repo hiện tại đều đặt là `zh-rTW` / `values-zh-rTW`, còn chuẩn Android BCP-47 (API 21+) dùng `values-b+zh+Hant` (bỏ `b+`, đổi `+` thành `_`). Trong Flutter (`flutter gen-l10n` và `yomihub_i18n`) dùng `zh_Hant` (`Locale.fromSubtags(languageCode: 'zh', scriptCode: 'Hant')`). |
| `pt-rBR` / `values-pt-rBR` | `pt_BR` | Quy tắc vùng truyền thống của Android `-r<REGION>`: bỏ `-r` và thay `-` bằng `_` → `pt_BR` (`Locale('pt', 'BR')`). Tương tự `values-en-rGB` → `en_GB`, `values-pa-rPK` → `pa_PK`. |
| `in` / `values-in` | `id` | Mã ISO 639-1 cũ của Java/Android (`in` — Indonesian) được cả Aniyomi, Nekoyomi và Kotatsu dùng; Flutter/BCP-47 chuẩn mới dùng `id` (YomiHub đã có `id.json` & `app_id.arb`). |
| `iw` / `values-iw` | `he` | Mã ISO 639-1 cũ của Java/Android (`iw` — Hebrew) xuất hiện ở Kotatsu `values-iw` (trong khi Aniyomi/Nekoyomi đã dùng `he`); Flutter/BCP-47 dùng `he`. Lưu ý khi gọi Google Translate (`clients5.google.com`) dùng `tl=iw`. |
| `nb-rNO` / `values-nb-rNO` | `nb` | Tiếng Na Uy Bokmål: lược bỏ hậu tố quốc gia `-rNO` thành `nb` để khớp chuẩn Flutter `GlobalMaterialLocalizations` (hỗ trợ `nb`, không cần ràng buộc quốc gia `NO`). |
| `ka-rGE` | `ka` | Tiếng Georgia (Gruzia): lược bỏ hậu tố quốc gia `-rGE` thành `ka` để khớp chuẩn Flutter `GlobalMaterialLocalizations`. |
| `values-b+yue+Hant` | `yue_Hant` | Cú pháp BCP-47 Android (`b+<ngôn_ngữ>+<hệ_chữ>`): bỏ tiền tố `b+`, đổi `+` thành `_` → `yue_Hant` (`Locale.fromSubtags(languageCode: 'yue', scriptCode: 'Hant')`). |
| `fil`, `jv`, `nn` (lưu ý API dịch máy) | `fil`, `jv`, `nn` | Giữ nguyên mã chuẩn ISO trong Flutter (`fil`, `jv`, `nn`), nhưng lưu ý endpoint dịch `clients5.google.com` dùng `tl=tl` cho `fil`, `tl=jw` cho `jv` và `tl=no` cho `nb`/`nn`. |

### 2.2. Lưu ý tương thích Flutter 3.47.6 khi tích hợp 52 ngôn ngữ mới

Kiểm tra trực tiếp `D:\yh\tools\flutter\packages\flutter_localizations\lib\src\l10n\generated_{material,cupertino,date}_localizations.dart`:
- **48/52 ngôn ngữ mới** đã được Flutter 3.47.6 hỗ trợ sẵn trong cả `GlobalMaterialLocalizations` (118 ngôn ngữ), `GlobalCupertinoLocalizations` (117 ngôn ngữ) và `intl` `dateSymbols` (141 ngôn ngữ) — bao gồm `zh_Hant`, `fil`, `he`, `nb`, `or`, `pa`, `as`, v.v.
- **4/52 ngôn ngữ CHƯA có sẵn** trong `GlobalMaterialLocalizations`, `GlobalCupertinoLocalizations` và `dateSymbols` của Flutter 3.47.6: **`eo`**, **`ceb`**, **`jv`**, **`nn`** (nằm ở cuối danh sách #49–#52). Khi Claude tích hợp vào `overlay/`, cần thêm fallback `LocalizationsDelegate<MaterialLocalizations>` & `LocalizationsDelegate<CupertinoLocalizations>` (ví dụ `nn` → `nb`/`no`, `jv` → `id`/`en`, `eo`/`ceb` → `en`) để tránh lỗi runtime `AssertionError` từ `MaterialApp`.
- **Tích hợp `YomiTr` và màn Cài đặt › Giao diện**:
  - `overlay/lib/yomihub/i18n/yomi_tr.dart`: `YomiTr.use(String languageCode, [String? country])` hiện chỉ ghép `${languageCode}_$country`, cần xử lý thêm `scriptCode` để nhận đúng `zh_Hant`; danh sách `YomiTr.languages`, `YomiTr.terms` và `YomiTr.sectionSettings` cần mở rộng từ 18 lên đủ ngôn ngữ mới.
  - `D:\yh\build\mangayomi\lib\utils\language.dart` (`languagesMap` được gọi bởi `appearance_screen.dart` qua `completeLanguageName(locale.toLanguageTag())`): hiện chưa có khóa `zh-hant`, `nb`, `nn`, `or` — cần bổ sung tên hiển thị bản địa để không rơi về mã in hoa như `ZH-HANT`.

### 2.3. Giải thích 17 mã phương ngữ / vùng miền / cổ / ít phổ biến

Trong 85 mã từ hợp của 3 dự án, **17 mã** dưới đây là phương ngữ địa phương, biến thể vùng phụ, ngôn ngữ cổ/lịch sử hoặc ngôn ngữ quá ít người dùng phổ thông nên chưa đưa vào đợt dịch 52 ngôn ngữ chính:

| STT | Mã Android gốc | Mã Flutter | Tên ngôn ngữ | Nguồn repo | Giải thích chi tiết & lý do chưa dịch đợt này |
|---:|---|---|---|---|---|
| 1 | `values-ab` | `ab` | Tiếng Abkhaz (Abkhazian) | Kotatsu | ISO 639-1 `ab`, ngôn ngữ vùng Abkhazia / Kavkaz (Kotatsu). Số người dùng ứng dụng rất nhỏ, chưa có hỗ trợ chuẩn trong Flutter `GlobalMaterialLocalizations`. |
| 2 | `values-arq` | `arq` | Tiếng Ả Rập Algérie (Algerian Arabic) | Kotatsu | ISO 639-3 `arq`, phương ngữ nói tại Algérie (Kotatsu). YomiHub đã có tiếng Ả Rập chuẩn `ar`; không có trong `GlobalMaterialLocalizations`. |
| 3 | `values-arz` | `arz` | Tiếng Ả Rập Ai Cập (Egyptian Arabic) | Kotatsu | ISO 639-3 `arz`, phương ngữ nói tại Ai Cập (Kotatsu). YomiHub đã có `ar`; không có trong `GlobalMaterialLocalizations`. |
| 4 | `values-bci` | `bci` | Tiếng Baoulé (Baoulé) | Kotatsu | ISO 639-3 `bci`, ngôn ngữ dân tộc tại Bờ Biển Ngà (Kotatsu). Thiếu dữ liệu dịch máy phổ thông và không có trong `GlobalMaterialLocalizations`. |
| 5 | `values-ckb` | `ckb` | Tiếng Trung Kurd (Central Kurdish / Sorani) | Kotatsu | ISO 639-3 `ckb`, biến thể chữ Ả Rập (RTL) tại Iraq/Iran (Kotatsu). Có thể cân nhắc đợt sau nếu cần thêm nhóm tiếng Kurd. |
| 6 | `cv` | `cv` | Tiếng Chuvash (Chuvash) | Aniyomi, Nekoyomi | ISO 639-1 `cv`, ngôn ngữ Turk tại Cộng hòa Chuvashia, Nga (Aniyomi & Nekoyomi). Không có trong `GlobalMaterialLocalizations`. |
| 7 | `values-en-rGB` | `en_GB` | Tiếng Anh Anh (English (United Kingdom)) | Kotatsu | Biến thể chính tả Anh–Anh từ Android `values-en-rGB` (Kotatsu). YomiHub đã có `en` dùng chung toàn cầu, không cần nhân đôi 2.731 chuỗi ngay đợt này. |
| 8 | `values-enm` | `enm` | Tiếng Anh Trung đại (Middle English) | Kotatsu | ISO 639-3 `enm`, tiếng Anh lịch sử giai đoạn ~1150–1500 (Kotatsu). Ngôn ngữ cổ/vui trong cộng đồng dịch, không dùng cho UI thực tế. |
| 9 | `values-frp` | `frp` | Tiếng Franco-Provençal (Arpitan / Franco-Provençal) | Kotatsu | ISO 639-3 `frp`, ngôn ngữ vùng Đông Pháp / Tây Thụy Sĩ / Tây Bắc Ý (Kotatsu). Rất ít người dùng thực tế, không có trong `GlobalMaterialLocalizations`. |
| 10 | `values-got` | `got` | Tiếng Goth (Gothic) | Kotatsu | ISO 639-2/3 `got`, ngôn ngữ German Đông cổ đã tuyệt chủng (Kotatsu). Chỉ mang tính sưu tầm/cộng đồng. |
| 11 | `values-lzh` | `lzh` | Văn ngôn (Hán văn cổ) (Literary / Classical Chinese) | Kotatsu | ISO 639-3 `lzh`, văn viết Hán cổ điển (Kotatsu). Khác với tiếng Trung hiện đại (`zh`, `zh_Hant`) mà YomiHub ưu tiên. |
| 12 | `values-pa-rPK` | `pa_PK` | Tiếng Punjab (Pakistan / Shahmukhi) (Punjabi (Pakistan)) | Kotatsu | Biến thể chữ Ba Tư–Ả Rập (Shahmukhi, RTL) từ `values-pa-rPK` (Kotatsu). Đợt này ưu tiên `pa` chuẩn chữ Gurmukhi (Ấn Độ); nếu bổ sung sau nên dùng `pa_Arab` hoặc `pa_PK` kèm font/RTL. |
| 13 | `sa` | `sa` | Tiếng Phạn (Sanskrit) | Aniyomi, Nekoyomi | ISO 639-1 `sa`, ngôn ngữ cổ điển Ấn Độ (Aniyomi & Nekoyomi). Không có trong `GlobalMaterialLocalizations`. |
| 14 | `sah` | `sah` | Tiếng Sakha (Yakut) (Sakha / Yakut) | Aniyomi, Nekoyomi | ISO 639-2/3 `sah`, ngôn ngữ Turk tại Cộng hòa Sakha (Yakutia), Nga (Aniyomi & Nekoyomi). Không có trong `GlobalMaterialLocalizations`. |
| 15 | `sc` | `sc` | Tiếng Sardinia (Sardinian) | Aniyomi, Nekoyomi | ISO 639-1 `sc`, ngôn ngữ Rôman trên đảo Sardinia, Ý (Aniyomi & Nekoyomi). Không có trong `GlobalMaterialLocalizations`. |
| 16 | `sdh` | `sdh` | Tiếng Nam Kurd (Southern Kurdish) | Aniyomi, Nekoyomi | ISO 639-3 `sdh`, phương ngữ Kurd nói tại Tây Iran / Đông Iraq (Aniyomi & Nekoyomi). Thiếu dữ liệu dịch máy và không có trong `GlobalMaterialLocalizations`. |
| 17 | `values-b+yue+Hant` | `yue_Hant` | Tiếng Quảng Đông (Phồn thể) (Cantonese (Traditional)) | Kotatsu | Mã Android BCP-47 `values-b+yue+Hant` (Kotatsu). Đợt này ưu tiên `zh_Hant` (Tiếng Trung Phồn thể chuẩn); có thể bổ sung `yue_Hant` sau nếu cần bản khẩu ngữ Quảng Đông riêng. |

---

## 3. Danh sách 52 ngôn ngữ mới xếp theo ưu tiên (khớp phân công `@translator_a` & `@translator_b`)

> Xếp hạng ưu tiên kết hợp quy mô người dùng thực tế của ứng dụng đọc truyện/anime (Đông Á, Đông/Tây Âu, Đông Nam Á, Trung Đông, Nam Á) và mức độ hỗ trợ sẵn của Flutter `GlobalMaterialLocalizations` (4 mã cuối #49–#52 là nhóm cần delegate fallback). Phân công xen kẽ chẵn/lẻ giữa `@translator_a` (26 mã) và `@translator_b` (26 mã) khớp 100% với thông báo #12 và #13.

| Ưu tiên | Mã Flutter | Tên ngôn ngữ | Phân công | Vị trí trong lô | Tham số dịch (`tl`) | Có ở Aniyomi/Nekoyomi | Có ở Kotatsu | Ghi chú |
|---:|---|---|---|---:|---|---|---|---|
| 1 | `zh_Hant` | Tiếng Trung (Phồn thể) (Chinese (Traditional)) | @translator_a | #1 | `zh-TW` | Có | Có | Android dùng `zh-rTW`; Flutter dùng script `Hant` (`zh_Hant`). |
| 2 | `uk` | Tiếng Ukraina (Ukrainian) | @translator_b | #1 | `uk` | Có | Có | — |
| 3 | `pl` | Tiếng Ba Lan (Polish) | @translator_a | #2 | `pl` | Có | Có | — |
| 4 | `nl` | Tiếng Hà Lan (Dutch) | @translator_b | #2 | `nl` | Có | Có | — |
| 5 | `cs` | Tiếng Séc (Czech) | @translator_a | #3 | `cs` | Có | Có | — |
| 6 | `fil` | Tiếng Philippines (Filipino) | @translator_b | #3 | `tl` | Có | Có | Dịch máy dùng `tl=tl`. |
| 7 | `ms` | Tiếng Mã Lai (Malay) | @translator_a | #4 | `ms` | Có | Có | — |
| 8 | `bn` | Tiếng Bengal (Bengali) | @translator_b | #4 | `bn` | Có | Có | — |
| 9 | `fa` | Tiếng Ba Tư (Persian) | @translator_a | #5 | `fa` | Có | Có | Kế thừa khóa ARB có sẵn từ `src\mangayomi-0.9.96\lib\l10n\app_fa.arb` (1.376 khóa), bổ sung khóa còn thiếu theo `app_en.arb`. |
| 10 | `he` | Tiếng Do Thái (Hebrew) | @translator_b | #5 | `iw` | Có | Có | Kotatsu dùng `values-iw`, Aniyomi/Nekoyomi dùng `he`; dịch máy dùng `tl=iw`. |
| 11 | `el` | Tiếng Hy Lạp (Greek) | @translator_a | #6 | `el` | Có | Có | — |
| 12 | `hu` | Tiếng Hungary (Hungarian) | @translator_b | #6 | `hu` | Có | Có | — |
| 13 | `ro` | Tiếng Romania (Romanian) | @translator_a | #7 | `ro` | Có | Có | — |
| 14 | `sv` | Tiếng Thụy Điển (Swedish) | @translator_b | #7 | `sv` | Có | Có | — |
| 15 | `da` | Tiếng Đan Mạch (Danish) | @translator_a | #8 | `da` | Có | Không | — |
| 16 | `fi` | Tiếng Phần Lan (Finnish) | @translator_b | #8 | `fi` | Có | Có | — |
| 17 | `nb` | Tiếng Na Uy Bokmål (Norwegian Bokmål) | @translator_a | #9 | `no` | Có | Có | Quy đổi từ `nb-rNO`; dịch máy dùng `tl=no`. |
| 18 | `ca` | Tiếng Catalan (Catalan) | @translator_b | #9 | `ca` | Có | Có | — |
| 19 | `bg` | Tiếng Bulgaria (Bulgarian) | @translator_a | #10 | `bg` | Có | Không | — |
| 20 | `sr` | Tiếng Serbia (Serbian) | @translator_b | #10 | `sr` | Có | Có | — |
| 21 | `hr` | Tiếng Croatia (Croatian) | @translator_a | #11 | `hr` | Có | Có | — |
| 22 | `sk` | Tiếng Slovakia (Slovak) | @translator_b | #11 | `sk` | Có | Không | — |
| 23 | `sl` | Tiếng Slovenia (Slovenian) | @translator_a | #12 | `sl` | Không | Không | Mã bổ sung theo `BRIEF_swarm2_062.md` & phân công #12 (không có thư mục ở 3 repo gốc). |
| 24 | `lt` | Tiếng Litva (Lithuanian) | @translator_b | #12 | `lt` | Có | Có | — |
| 25 | `lv` | Tiếng Latvia (Latvian) | @translator_a | #13 | `lv` | Có | Có | — |
| 26 | `et` | Tiếng Estonia (Estonian) | @translator_b | #13 | `et` | Không | Có | — |
| 27 | `ka` | Tiếng Gruzia (Georgian) | @translator_a | #14 | `ka` | Có | Không | Quy đổi từ `ka-rGE`. |
| 28 | `kk` | Tiếng Kazakh (Kazakh) | @translator_b | #14 | `kk` | Có | Có | — |
| 29 | `ta` | Tiếng Tamil (Tamil) | @translator_a | #15 | `ta` | Có | Có | — |
| 30 | `te` | Tiếng Telugu (Telugu) | @translator_b | #15 | `te` | Có | Có | — |
| 31 | `mr` | Tiếng Marathi (Marathi) | @translator_a | #16 | `mr` | Có | Không | — |
| 32 | `ur` | Tiếng Urdu (Urdu) | @translator_b | #16 | `ur` | Có (`i18n-aniyomi`) | Không | Chỉ nằm trong `i18n-aniyomi` (không có trong `i18n` hay Kotatsu). |
| 33 | `my` | Tiếng Miến Điện (Burmese) | @translator_a | #17 | `my` | Có | Có | — |
| 34 | `km` | Tiếng Khmer (Khmer) | @translator_b | #17 | `km` | Có | Có | — |
| 35 | `lo` | Tiếng Lào (Lao) | @translator_a | #18 | `lo` | Không | Không | Mã bổ sung theo `BRIEF_swarm2_062.md` & phân công #12 (không có thư mục ở 3 repo gốc). |
| 36 | `ne` | Tiếng Nepal (Nepali) | @translator_b | #18 | `ne` | Có | Có | — |
| 37 | `si` | Tiếng Sinhala (Sinhala) | @translator_a | #19 | `si` | Không | Có | — |
| 38 | `ml` | Tiếng Malayalam (Malayalam) | @translator_b | #19 | `ml` | Có | Có | — |
| 39 | `kn` | Tiếng Kannada (Kannada) | @translator_a | #20 | `kn` | Có | Không | — |
| 40 | `gu` | Tiếng Gujarat (Gujarati) | @translator_b | #20 | `gu` | Không | Có | — |
| 41 | `pa` | Tiếng Punjab (Ấn Độ / Gurmukhi) (Punjabi) | @translator_a | #21 | `pa` | Không | Có | Chữ Gurmukhi (khác với `values-pa-rPK` chữ Shahmukhi). |
| 42 | `or` | Tiếng Odia (Odia / Oriya) | @translator_b | #21 | `or` | Không | Có | — |
| 43 | `am` | Tiếng Amhara (Amharic) | @translator_a | #22 | `am` | Có | Không | — |
| 44 | `uz` | Tiếng Uzbek (Uzbek) | @translator_b | #22 | `uz` | Có | Không | — |
| 45 | `sq` | Tiếng Albania (Albanian) | @translator_a | #23 | `sq` | Có | Không | — |
| 46 | `be` | Tiếng Belarus (Belarusian) | @translator_b | #23 | `be` | Có | Có | — |
| 47 | `eu` | Tiếng Basque (Basque) | @translator_a | #24 | `eu` | Có | Có | — |
| 48 | `gl` | Tiếng Galicia (Galician) | @translator_b | #24 | `gl` | Có | Không | — |
| 49 | `eo` | Quốc tế ngữ (Esperanto) | @translator_a | #25 | `eo` | Có | Không | Cần fallback Material/Cupertino delegate khi tích hợp Flutter. |
| 50 | `jv` | Tiếng Java (Javanese) | @translator_b | #25 | `jw` | Có | Có | Dịch máy dùng `tl=jw`; cần fallback Material/Cupertino delegate khi tích hợp Flutter. |
| 51 | `ceb` | Tiếng Cebuano (Cebuano) | @translator_a | #26 | `ceb` | Có | Không | Cần fallback Material/Cupertino delegate khi tích hợp Flutter. |
| 52 | `nn` | Tiếng Na Uy Nynorsk (Norwegian Nynorsk) | @translator_b | #26 | `no` | Có | Có | Dịch máy dùng `tl=no` + đối chiếu đặc thù Nynorsk; cần fallback Material/Cupertino delegate khi tích hợp Flutter. |

### Đối chiếu nhanh theo từng dịch giả

- **`@translator_a` (26 mã)**: 1:`zh_Hant`(tl=zh-TW), 2:`pl`(tl=pl), 3:`cs`(tl=cs), 4:`ms`(tl=ms), 5:`fa`(tl=fa), 6:`el`(tl=el), 7:`ro`(tl=ro), 8:`da`(tl=da), 9:`nb`(tl=no), 10:`bg`(tl=bg), 11:`hr`(tl=hr), 12:`sl`(tl=sl), 13:`lv`(tl=lv), 14:`ka`(tl=ka), 15:`ta`(tl=ta), 16:`mr`(tl=mr), 17:`my`(tl=my), 18:`lo`(tl=lo), 19:`si`(tl=si), 20:`kn`(tl=kn), 21:`pa`(tl=pa), 22:`am`(tl=am), 23:`sq`(tl=sq), 24:`eu`(tl=eu), 25:`eo`(tl=eo), 26:`ceb`(tl=ceb).
- **`@translator_b` (26 mã)**: 1:`uk`(tl=uk), 2:`nl`(tl=nl), 3:`fil`(tl=tl), 4:`bn`(tl=bn), 5:`he`(tl=iw), 6:`hu`(tl=hu), 7:`sv`(tl=sv), 8:`fi`(tl=fi), 9:`ca`(tl=ca), 10:`sr`(tl=sr), 11:`sk`(tl=sk), 12:`lt`(tl=lt), 13:`et`(tl=et), 14:`kk`(tl=kk), 15:`te`(tl=te), 16:`ur`(tl=ur), 17:`km`(tl=km), 18:`ne`(tl=ne), 19:`ml`(tl=ml), 20:`gu`(tl=gu), 21:`or`(tl=or), 22:`uz`(tl=uz), 23:`be`(tl=be), 24:`gl`(tl=gl), 25:`jv`(tl=jw), 26:`nn`(tl=no).
