# BRIEF – Website YomiHub song ngữ Việt / Anh (4 trang) – Antigravity /swarm 6 + Codex /swarm 4
[Claude (Anthropic) điều phối thay mặt Kiệt – 20/11/2026 20:55]
ROOT = `D:\A.I Project\A.I Project - YomiHub Project\YomiHub-Project`. Quy tắc cứng chung vẫn theo `audit\audit-0.6.3\web\BRIEF_web_063.md` + Second Brain `07` mục 22–26.

## Yêu cầu chủ dự án
Thêm tính năng **chuyển đổi ngôn ngữ giữa tiếng Việt và tiếng Anh** cho cả 4 trang (Trang Chủ, Tải Về, Hướng Dẫn, Chính Sách). Chia việc cho ChatGPT Desktop (Codex) và Google Antigravity.

## Bản gốc (đang chạy trên GitHub Pages) – CHỈ ĐỌC
`ROOT\docs\index.html`, `download.html`, `guide.html`, `privacy.html`, `docs\assets\site.css`, `docs\assets\site.js`.

## Kiến trúc đã chốt (Claude)
- **Trang tiếng Việt giữ nguyên URL** ở gốc: `index.html`, `download.html`, `guide.html`, `privacy.html` (privacy.html đã khai báo Google OAuth – không đổi).
- **Trang tiếng Anh** là bản tĩnh riêng trong thư mục `en/`: `en/index.html`, `en/download.html`, `en/guide.html`, `en/privacy.html` (`<html lang="en">`, tài nguyên dùng `../assets/...`, liên kết nội bộ trỏ trang `en/` tương ứng).
- **Nút chuyển ngôn ngữ** trên thanh trên cùng của MỌI trang, liên kết sang trang tương ứng của ngôn ngữ kia, **giữ nguyên `#anchor`** (vd. đang ở `guide.html#vpn-tor` → `en/guide.html#vpn-tor`). Id các chương/nhóm/mục (`cai-dat`, `vpn-tor`, `android`, `moi`…) GIỮ NGUYÊN ở bản tiếng Anh để anchor khớp.
- Ghi nhớ lựa chọn trong `localStorage['yh-lang']` (bọc try/catch). Lần đầu vào trang tiếng Việt mà `navigator.language` bắt đầu bằng `en` và chưa có lựa chọn → hiện một dải nhỏ dưới menu "This page is also available in English · [Switch to English]" (có nút đóng), **không tự chuyển hướng**.
- `<head>` mỗi trang: `<link rel="alternate" hreflang="vi" href="https://kiritokmn1403.github.io/YomiHub-Project/<trang>">`, `hreflang="en"` → `.../en/<trang>`, `hreflang="x-default"` → bản tiếng Việt; `og:locale` vi_VN / en_US.

### Hợp đồng đánh dấu nút chuyển (cả hai bên dùng đúng)
```html
<div class="lang-switch" role="group" aria-label="Ngôn ngữ / Language">
  <a class="lang-opt active" href="guide.html" hreflang="vi" lang="vi" aria-current="true">VI</a>
  <a class="lang-opt" href="en/guide.html" hreflang="en" lang="en">EN</a>
</div>
```
Đặt trong `.top-actions`, TRƯỚC nút `.btn-top`. Trên trang `en/…`: EN `active`, VI trỏ `../<trang>`.

## Chia việc
| Ai | Làm gì | Ghi vào |
|---|---|---|
| **Google Antigravity** | (1) CSS nút chuyển ngôn ngữ (viên thuốc 2 lựa chọn trên dải banner, tương phản AA, vừa 390px cùng nút `.btn-top` – trên mobile có thể rút `.btn-top` thành biểu tượng); (2) `site.js` đa ngôn ngữ: mọi chuỗi giao diện JS (ô tìm kiếm, "Không có chương nào khớp…", "Mục lục", "Chép"/"Đã chép!", "Gợi ý cho bạn", "Phiên bản …", dải gợi ý tiếng Anh) lấy theo `document.documentElement.lang` từ một từ điển `{vi:{…}, en:{…}}`; ghi nhớ lựa chọn + dải gợi ý; (3) 4 trang tiếng Việt (chép từ `docs\`) có thêm nút chuyển + thẻ hreflang; (4) ảnh chụp | `ROOT\audit\audit-0.6.3\web\antigravity_i18n\site\` (4 trang VI + `assets\site.css`, `assets\site.js`) |
| **ChatGPT Codex** | Dịch đủ nội dung 4 trang sang tiếng Anh thành 4 tệp `en\*.html` hoàn chỉnh (giữ nguyên cấu trúc HTML, class, id, `data-pat`, `data-sha`, link tải; chỉ dịch chữ, `title`, `alt`, `aria-label`, meta description/og). **Tên menu/nút trong Hướng Dẫn phải dùng đúng chữ tiếng Anh mà ứng dụng hiển thị**: tra `overlay\assets\yomihub_i18n\en.json` (khóa tiếng Việt → bản dịch tiếng Anh) và `overlay\lib\l10n\app_en.arb` (nhãn gốc Mangayomi); chữ không có trong tệp dịch → giữ nguyên tên tiếng Việt kèm nghĩa trong ngoặc. Lập `GLOSSARY_en.md` (VI → EN, nguồn `tệp:dòng`). `en\privacy.html`: dùng NGUYÊN VĂN phần English hiện có của `docs\privacy.html` cho các mục tương ứng, dịch phần còn thiếu, giữ nghĩa pháp lý chặt chẽ | `ROOT\audit\audit-0.6.3\web\codex_i18n\en\` + `GLOSSARY_en.md`, `CHECK_en.md` |
| **Claude** | Ghép (gắn nút chuyển + hreflang của Antigravity vào 4 trang EN của Codex), kiểm, xem trước, đẩy `docs\` + `docs\en\` | – |

## Tiêu chí ĐẠT
- Antigravity: 4 trang VI có nút chuyển đúng hợp đồng + 3 thẻ hreflang; `site.js` không còn chuỗi giao diện tiếng Việt viết cứng ngoài từ điển; trang mở bằng `file://` không lỗi JS; 390px không tràn; `REVIEW_i18n_antigravity.md` + ảnh `shots\` (top bar 1280 + 390, dải gợi ý tiếng Anh).
- Codex: 4 tệp `en\*.html`, mỗi tệp cùng số `section`, cùng tập id, cùng số link `releases/download/` (download: 18) với bản VI; không còn câu tiếng Việt ngoài tên giữ nguyên có chú thích; `CHECK_en.md` (bảng so sánh số id/link/section VI vs EN cho 4 trang, đếm câu tiếng Việt sót bằng regex dấu tiếng Việt); `REVIEW_i18n_codex.md`.
- Cả hai: chỉ ghi trong thư mục được giao; không git ghi; không lộ secret; NOTES_<tên>.md kết thúc "XONG HH:MM".
