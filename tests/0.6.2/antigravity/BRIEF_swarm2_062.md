# [Claude (Anthropic) điều phối thay mặt Kiệt] – YomiHub 0.6.2 – /swarm 2: Ngôn ngữ

Yêu cầu chủ dự án (19/11/2026 22:43): "Quét xem các project Aniyomi, Nekoyomi, Kotatsu có hỗ trợ những ngôn ngữ nào, dịch toàn bộ ứng dụng sang các ngôn ngữ đó, sau đó tích hợp vào ứng dụng."

Gốc dự án: `D:\A.I Project\A.I Project - YomiHub Project\YomiHub-Project`. Quy tắc cứng như BRIEF_swarm1_062.md: KHÔNG sửa `overlay\`, `jobs\`, `scripts\`, `src\`, `D:\yh\`; KHÔNG commit/push; KHÔNG `ls -R`/`Get-ChildItem -Recurse` trên `D:\A.I Project`, `D:\yh`; chỉ ghi vào `audit\audit-0.6.2\antigravity\` (dữ liệu vào `staging\i18n_langs\`, ghi chú `NOTES_swarm2_<tác tử>.md`, 1 dòng/bước có giờ). Claude tích hợp vào overlay và chạy flutter.

## Hiện trạng app (đọc, không sửa)
- Chuỗi riêng YomiHub: `overlay\assets\yomihub_i18n\<mã>.json` – 18 tệp (ar, as, de, en, es, es_419, fr, hi, id, it, ja, ko, pt, pt_BR, ru, th, tr, zh), khóa = câu tiếng Việt, giá trị = bản dịch; 1.727 khóa (tệp mẫu: `en.json`). Placeholder `{p0}`, `{p1}`… phải giữ nguyên.
- Chuỗi gốc Mangayomi: `D:\yh\build\mangayomi\lib\l10n\app_<mã>.arb` (19 tệp gồm `app_vi.arb`; mẫu `app_en.arb`, ICU placeholder `{name}` và mục `@khóa` metadata).

## @lang_scout
1. Lấy danh sách ngôn ngữ được hỗ trợ của:
   - Aniyomi: `https://github.com/aniyomiorg/aniyomi` – thư mục `i18n/src/commonMain/moko-resources/` (các `values-xx` / `base`), hoặc `i18n` tương đương.
   - Nekoyomi: `https://github.com/Seguaz/Nekoyomi` (cùng cấu trúc Mihon/Aniyomi).
   - Kotatsu: `https://github.com/KotatsuApp/Kotatsu` – `app/src/main/res/values-xx/strings.xml`.
   Đọc qua web/API GitHub (raw.githubusercontent.com hoặc trang thư mục), KHÔNG clone cả repo vào ổ D.
2. `staging\i18n_langs\LANGS_REPORT.md`: bảng mã ngôn ngữ ↔ tên ↔ có ở Aniyomi/Nekoyomi/Kotatsu ↔ app đã có chưa; quy đổi mã Android (`values-b+zh+Hant`, `values-pt-rBR`, `values-in`→`id`, `values-iw`→`he`…) sang mã Flutter (`zh_Hant`, `pt_BR`, `id`, `he`…). Danh sách NGÔN NGỮ MỚI cần thêm = hợp của 3 dự án trừ 19 mã app đã có. Xếp ưu tiên theo số người dùng (vd. zh_Hant, uk, pl, nl, cs, vi đã có, fil, ms, bn, fa, he, el, hu, ro, sv, da, fi, nb, ca, bg, sr, hr, sk, sl, lt, lv, et, ka, kk, ta, te, mr, ur, my, km, lo, ne, si…).

## @translator_a, @translator_b (chia đôi danh sách ngôn ngữ mới, mỗi tác tử làm lần lượt từng ngôn ngữ theo ưu tiên)
Với MỖI ngôn ngữ mới `<mã>`:
1. `staging\i18n_langs\yomihub_i18n\<mã>.json`: ĐỦ mọi khóa của `en.json` hiện tại (1.727), dịch từ câu tiếng Việt (khóa) có đối chiếu bản tiếng Anh; giữ nguyên `{p0}`…, `\n`, tên riêng (YomiHub, Tor, VPN, Cloudflare, MangaDex…). Định dạng: JSON UTF-8, indent 2, `ensure_ascii=false`.
2. `staging\i18n_langs\l10n\app_<mã>.arb`: ĐỦ mọi khóa của `app_en.arb` (bỏ qua mục bắt đầu bằng `@`, Claude sẽ dùng metadata của app_en), `"@@locale": "<mã>"`, giữ nguyên placeholder ICU `{...}` và cú pháp plural/select.
3. Tự kiểm bằng Python `json` (không dùng ConvertFrom-Json): số khóa khớp mẫu, placeholder khớp từng khóa, không còn câu tiếng Việt chưa dịch (ngoài tên riêng). Ghi kết quả kiểm vào NOTES.
4. Ghi "XONG <mã> <giờ>" sau mỗi ngôn ngữ – Claude sẽ tích hợp dần, không cần đợi hết danh sách.
Không dừng sau 1–2 ngôn ngữ: làm hết danh sách ưu tiên; nếu hết hạn mức thì ghi rõ đã xong mã nào.

## @reviewer
Lấy mẫu 30 khóa/ngôn ngữ đối chiếu nghĩa với bản en; ghi `REVIEW_swarm2.md` (lỗi placeholder, câu chưa dịch, sai nghĩa) và yêu cầu tác tử sửa trước khi đánh dấu XONG.
