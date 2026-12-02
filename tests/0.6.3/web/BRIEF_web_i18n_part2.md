# BRIEF i18n – phần 2 (Antigravity) – 20/11/2026 21:10

ChatGPT Codex đã HẾT hạn mức sử dụng (đến 21/11 01:16) sau khi dịch xong 3 trang:
`web\codex_i18n\en\index.html`, `download.html`, `guide.html`. Còn thiếu `en\privacy.html` và phần rà soát.
Antigravity nhận nốt 2 việc sau. Đọc lại `BRIEF_web_i18n.md` (quy tắc cứng giữ nguyên).

## Việc A – Dịch `en/privacy.html`
- Nguồn: `web\antigravity_i18n\site\privacy.html` (bản VI đã có nút VI|EN).
- Ghi ra: `web\antigravity_i18n_p2\en\privacy.html`.
- `<html lang="en">`, mọi đường dẫn assets đổi thành `../assets/...`, script `../assets/site.js`; nav giữ `index.html`, `download.html`, `guide.html`, `privacy.html` (cùng thư mục en/).
- Giữ NGUYÊN mọi `id` (vi-1…vi-5, en-policy…) và thứ tự thẻ; phần mục lục (`#vi-1`…) vẫn trỏ đúng id.
- Nội dung: dịch phần 1–5 tiếng Việt sang tiếng Anh, sát nghĩa, KHÔNG thêm/bớt cam kết pháp lý. Phần "YomiHub Privacy Policy (English)" sẵn có: giữ nguyên văn, đổi tiêu đề thành "Summary" nếu thấy trùng lặp – không xoá.
- Tên tính năng theo nhãn tiếng Anh của app (`overlay\assets\yomihub_i18n\en.json`, `overlay\lib\l10n\app_en.arb`, chỉ ĐỌC): ví dụ Tủ Sách Cá Nhân = tên trong en.json.
- Nút chuyển: `<div class="lang-switch" role="group" aria-label="Ngôn ngữ / Language"><a class="lang-opt" href="../privacy.html" hreflang="vi" lang="vi">VI</a><a class="lang-opt active" href="privacy.html" hreflang="en" lang="en" aria-current="true">EN</a></div>` đặt trong `.top-actions` trước `.btn-top`.
- `<head>`: og:locale `en_US`, 3 hreflang (vi → .../privacy.html, en → .../en/privacy.html, x-default → .../privacy.html), title/description tiếng Anh.

## Việc B – Rà soát 3 trang tiếng Anh của Codex (CHỈ ĐỌC, không sửa file Codex)
- So với bản VI tương ứng trong `web\antigravity_i18n\site\`.
- Kiểm: nhãn menu trong guide khớp en.json/app_en.arb; ngữ pháp, chính tả; câu dịch sai nghĩa; chữ Việt sót (trừ đầu cột CSV `Tên bộ,Tập,...` là CỐ Ý giữ).
- Ghi `web\antigravity_i18n_p2\REVIEW_en_pages.md`: bảng {trang, dòng/đoạn, hiện tại, đề xuất, lý do}. Nếu không có lỗi thì ghi rõ.
- Ghi thêm `web\antigravity_i18n_p2\GLOSSARY_en.md`: thuật ngữ VI → EN đã dùng.

## Kết thúc
Ghi `web\antigravity_i18n_p2\NOTES.md`, dòng cuối "XONG". Không git, không đụng docs\, overlay\ (chỉ đọc 2 file i18n), jobs\, scripts\, secrets, logs, input\*.xlsx.
