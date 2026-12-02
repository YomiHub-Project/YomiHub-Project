# BRIEF /swarm 2 – YomiHub 0.6.4 – Google Antigravity (dịch 35 chuỗi mới × 48 ngôn ngữ phụ)
[Claude (Anthropic) điều phối thay mặt Kiệt]

Đầu vào: `YomiHub-Project\audit\audit-0.6.4\antigravity\i18n_064_input.json`
- `keys_vi_to_en`: khóa tiếng Việt (giữ NGUYÊN làm khóa) → bản tiếng Anh tham khảo.
- `languages`: 48 mã ngôn ngữ cần dịch (am, be, bg, bn, ca, cs, … – đúng tên tệp `overlay\assets\yomihub_i18n\<mã>.json`).

## Tác tử
- **@translator_a**: 24 ngôn ngữ đầu của danh sách; **@translator_b**: 24 ngôn ngữ sau.
  Mỗi ngôn ngữ ghi MỘT tệp `YomiHub-Project\audit\audit-0.6.4\antigravity\i18n\<mã>.json` dạng `{ "<khóa tiếng Việt>": "<bản dịch>" }` đủ 35 khóa; xong mỗi tệp ghi dòng `XONG <mã>` vào NOTES.
  Giữ nguyên `{p0}`, tên riêng (Tor, YomiHub, Frank Yomik, RSS, OCR, Artbook, ColorWalk, DataBook, Fanbook, Webtoon), dấu "…", "–". Văn phong ngắn như nhãn giao diện ứng dụng.
- **@reviewer**: kiểm mỗi tệp: JSON hợp lệ, đủ 35 khóa, khóa trùng khớp tuyệt đối với đầu vào, số `{p0}` khớp, không còn câu tiếng Anh/Việt bị bỏ sót (trừ tên riêng); ghi `REVIEW_i18n_064.md`.

## Quy tắc cứng
- CHỈ ghi `YomiHub-Project\audit\audit-0.6.4\antigravity\` (thư mục `i18n\`, NOTES, REVIEW). KHÔNG sửa `overlay\` (Claude gộp), `jobs\`, `scripts\`, `D:\yh\`; KHÔNG chạy flutter/gradle (đang dựng); KHÔNG push; KHÔNG `ls -R`.
- NOTES: `NOTES_swarm2_064.md`, mỗi bước 1 dòng, cuối ghi XONG.
