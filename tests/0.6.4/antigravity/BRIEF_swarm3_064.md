# BRIEF /swarm 3 – YomiHub 0.6.4 – Google Antigravity (gộp phần việc còn lại của Antigravity + ChatGPT Codex)
[Claude (Anthropic) điều phối thay mặt Kiệt – chủ dự án yêu cầu 21/11/2026 19:33: chia đều cho Antigravity và Codex; bên nào hết token thì chia phần còn lại cho bên kia]

**KHÔNG triển khai toàn bộ kế hoạch 0.6.4 (nếu có trong phiên này). Claude đang sửa overlay, dựng (dây chuyền đang ở bước TV) và sẽ phát hành. Bạn chỉ làm 3 phần dưới đây.**
Bối cảnh: ChatGPT Codex hết hạn mức tới 21:34 nên phần rà mã (Phần C) chuyển sang bạn. /swarm 1 dừng giữa chừng vì Gemini hết AI credits (@ext_fixer xong 3/8 nguồn: fikfap `50bf8a3`, animevnnet `b50ddfe`, sexviettop `e8e16fe`). /swarm 2 (dịch) chưa chạy được.

## Thứ tự ưu tiên (làm theo thứ tự; nếu sắp hết credits, ghi NOTES ngay phần đang dở)
### P1 – @code_reviewer (chỉ đọc) – rà mã 0.6.4 trước lần dựng cuối
- Phạm vi: `git diff v0.6.3..HEAD -- overlay` trong `D:\A.I Project\A.I Project - YomiHub Project\YomiHub-Project` (≈ các tệp: `android/.../YomiVpn.kt`, `lib/yomihub/vpn/vpn_service.dart`, `lib/yomihub/net/chunk_proxy.dart`, `lib/yomihub/mes/yomi_mes.dart`, `lib/eval/mihon/service.dart`, `lib/services/fetch_sources_list.dart`, `lib/modules/browse/.../browse_state_provider.dart`, `lib/yomihub/bookshelf/*` (feed, cover_match, ui), `lib/yomihub/reader/frank_yomik.dart`, `image_translate.dart`, `assets/yomihub_i18n/*.json`, `test/yh_064_*`).
- Tìm lỗi thật: null/async race, thiếu `await`, rò rỉ tài nguyên (HttpClient/stream không đóng), thử lại vô hạn, thông báo lỗi sai, logic khớp tên/feed sai, chuỗi `tr()` thiếu trong 18 tệp i18n, thông tin nhạy cảm (token Frank Yomik) bị ghi log.
- Đầu ra: `audit\audit-0.6.4\antigravity\REVIEW_CODE_064.md` – mỗi lỗi: `tệp:dòng`, mức (Cao/TB/Thấp), mô tả, cách tái hiện, đề xuất sửa. Không sửa mã.
### P2 – @ext_fixer – sửa nốt 5 nguồn trong Kiritokmn Extension Repo (theo BRIEF_swarm1_064.md mục 1)
- `phimmoi`, `avsubanimevietsub`, `lnhakovnhako`, `mimimoe`, `cbhentai` – mỗi nguồn `node .build/test/<tên>.mjs` trước/sau, `npm run build`, commit CỤC BỘ từng nguồn (không push). Nguồn không sửa được: ghi nguyên nhân + bằng chứng (HTTP/DNS/Cloudflare).
### P3 – @translator – dịch 35 chuỗi mới × 48 ngôn ngữ phụ (theo BRIEF_swarm2_064.md)
- Đầu vào `audit\audit-0.6.4\antigravity\i18n_064_input.json`; đầu ra `audit\audit-0.6.4\antigravity\i18n\<mã>.json` (đủ 35 khóa, giữ `{p0}`, tên riêng); ghi `XONG <mã>` vào NOTES sau mỗi tệp.
### @verifier – kiểm P1 (mở đúng `tệp:dòng`), chạy lại test nguồn P2, kiểm JSON P3 (hợp lệ, đủ khóa, `{p0}`); ghi `VERIFICATION_swarm3_064.md`.

## Quy tắc cứng
- Chỉ ghi: repo tiện ích (`sources/`, `sources-yomihub/`, `.build/`, `repo/`) và `YomiHub-Project\audit\audit-0.6.4\antigravity\`.
- KHÔNG sửa `overlay\`, `jobs\`, `scripts\`, `docs\`, `D:\yh\`; KHÔNG chạy flutter/dart/gradle (đang dựng); KHÔNG push; git trong YomiHub-Project chỉ đọc.
- KHÔNG `ls -R`/`Get-ChildItem -Recurse` trên `D:\A.I Project`, `D:\yh`, `src\`.
- KHÔNG mở `secrets\`, `*.jks`, `keystore-password.txt`, `input\*.xlsx`, `jobs\done\*.log`; không ghi tài khoản/mật khẩu/token vào tệp nào.
- KHÔNG dùng điện thoại (Note 9/Xiaomi) – Claude kiểm thử trên đó.
- NOTES: `audit\audit-0.6.4\antigravity\NOTES_swarm3_064.md` – tạo ngay, mỗi bước 1 dòng `[HH:mm] [@tác_tử] ...`, cuối ghi `XONG`. (Ghi chú được Claude tự lưu 5 phút/lần.)
- Không bấm mua credits/nâng gói. Nếu hết credits: ghi NOTES phần đang dở rồi dừng.
