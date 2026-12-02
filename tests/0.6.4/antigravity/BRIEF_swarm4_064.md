# BRIEF /swarm 4 – YomiHub 0.6.4 – Google Antigravity
[Claude (Anthropic) điều phối thay mặt Kiệt – chủ dự án 21/11 19:55: bỏ ChatGPT Codex, phần việc của Codex chia cho Antigravity + Claude]

**KHÔNG triển khai toàn bộ kế hoạch 0.6.4. Claude đang dựng/kiểm thử/phát hành và đã tự rà mã (REVIEW_CODE_064_claude.md). Bạn chỉ làm P2 + P3 trong `BRIEF_swarm3_064.md` (bỏ P1).**

- **P2 @ext_fixer**: 5 nguồn còn lại trong Kiritokmn Extension Repo – `phimmoi`, `avsubanimevietsub`, `lnhakovnhako`, `mimimoe`, `cbhentai`; mỗi nguồn `node .build/test/<tên>.mjs` trước/sau, `npm run build`, commit CỤC BỘ (không push). Không sửa được → ghi nguyên nhân + bằng chứng.
- **P3 @translator_a / @translator_b**: 35 chuỗi × 48 ngôn ngữ phụ theo `BRIEF_swarm2_064.md` (đầu vào `i18n_064_input.json`, đầu ra `i18n\<mã>.json`, ghi `XONG <mã>`).
- **@verifier**: chạy lại test P2, kiểm JSON P3 (hợp lệ, đủ 35 khóa, `{p0}`); ghi `VERIFICATION_swarm4_064.md`.

Quy tắc cứng: như BRIEF_swarm3_064.md (chỉ ghi repo tiện ích + `audit\audit-0.6.4\antigravity\`; không sửa overlay/jobs/scripts/docs/D:\yh; không flutter/gradle; không push; không ls -R; không mở secrets/xlsx; không dùng điện thoại; không mua credits). NOTES: `NOTES_swarm4_064.md`, mỗi bước 1 dòng `[HH:mm] [@tác_tử] …`, cuối `XONG` (Claude tự lưu ghi chú 5 phút/lần).
