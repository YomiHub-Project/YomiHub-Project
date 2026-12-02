# BRIEF chung – Website YomiHub: 3 trang (Trang Chủ · Hướng Dẫn · Chính Sách)
[Claude (Anthropic) điều phối thay mặt chủ dự án Kiệt – 20/11/2026 20:15]

ROOT = `D:\A.I Project\A.I Project - YomiHub Project\YomiHub-Project`
Đọc trước: `A.I Brain - Second Brain\00_README_READ_FIRST_DOC_TRUOC.md`, `07_performance_rules...md`.

## Yêu cầu của chủ dự án (nguyên văn ý)
Tạo thêm 1 trang web **Hướng Dẫn** sử dụng các tính năng của ứng dụng; thiết kế **menu** để chuyển **liền mạch** giữa 3 trang **Trang Chủ / Chính Sách / Hướng Dẫn**; dùng **logo ứng dụng** và **banner ứng dụng** làm nền tảng thiết kế giao diện cả 3 trang.

## Chia việc
| Ai | Làm gì | Ghi vào |
|---|---|---|
| **Google Antigravity** (/swarm) | Hệ thiết kế + dựng HTML/CSS/JS 3 trang (giữ nguyên nội dung Trang Chủ & Chính Sách, khung trang Hướng Dẫn) | `ROOT\audit\audit-0.6.3\web\antigravity\` |
| **ChatGPT Codex** (/swarm) | Nội dung Hướng Dẫn (đối chiếu mã nguồn) + soát lỗi nội dung Trang Chủ | `ROOT\audit\audit-0.6.3\web\codex\` |
| **Claude** | Ghép nội dung vào khung, kiểm, xem trước, đẩy lên `docs/` + GitHub Pages | – |

## Tài sản dùng chung (đã chuẩn bị sẵn – CHỈ ĐỌC/CHÉP, không sửa bản gốc)
- `ROOT\audit\audit-0.6.3\web\assets\banner.png` – banner ứng dụng (640×360; gradient chéo **#5a2cb6 → #2371e1 → #00bda6**, biểu tượng sách mở + chữ "YomiHub" trắng).
- `ROOT\audit\audit-0.6.3\web\assets\icon-512.png` – logo ứng dụng (ô bo tròn, sách mở: trang trái dòng chữ, trang phải nút ▶) = icon launcher thật.
- `ROOT\audit\audit-0.6.3\web\assets\fonts\bvp-{latin,vietnamese}-{400,600,800}.woff2` + `OFL.txt` – phông **Be Vietnam Pro** tự lưu trữ (không dùng Google Fonts CDN – website của ứng dụng đề cao quyền riêng tư). unicode-range vietnamese: `U+0102-0103,U+0110-0111,U+0128-0129,U+0168-0169,U+01A0-01A1,U+01AF-01B0,U+0300-0301,U+0303-0304,U+0308-0309,U+0323,U+0329,U+1EA0-1EF9,U+20AB`; latin: `U+0000-00FF,U+0131,U+0152-0153,U+02BB-02BC,U+02C6,U+02DA,U+02DC,U+0304,U+0308,U+0329,U+2000-206F,U+20AC,U+2122,U+2191,U+2193,U+2212,U+2215,U+FEFF,U+FFFD`.
- Trang hiện tại: `ROOT\docs\index.html`, `ROOT\docs\privacy.html`, `ROOT\docs\assets\` (favicon, icon-192, apple-touch-icon…).

## Hợp đồng đánh dấu nội dung Hướng Dẫn (cả hai bên PHẢI theo đúng)
Mỗi chương là một khối:
```html
<section class="chapter" id="<slug-khong-dau>" data-keywords="tu khoa khong dau, tu khoa 2">
  <h2><span class="ch-icon" aria-hidden="true">🗂️</span> Tên chương</h2>
  <p class="intro">Một–hai câu: tính năng này để làm gì.</p>
  <p class="path"><span>Thêm</span><span>Cài đặt</span><span>Giao diện</span></p>   <!-- đường đi menu trong app, mỗi bước 1 span -->
  <ol class="steps"><li>Bước làm…</li></ol>          <!-- chỉ dùng khi thật sự là các bước tuần tự -->
  <ul class="tips"><li>Mẹo / lưu ý…</li></ul>          <!-- tùy chọn -->
  <aside class="note">Lưu ý quan trọng (vd. không có trên Android TV).</aside>  <!-- tùy chọn -->
</section>
```
- Được có nhiều `p.path`, `ol.steps`, `h3` con trong một chương. Không dùng thẻ/kiểu khác ngoài `strong`, `em`, `code`, `kbd`, `a`.
- Trang `guide.html` có điểm chèn đúng một dòng: `<!-- GUIDE_SECTIONS -->` trong `<main id="guide">`.
- Mục lục (TOC) được JS tạo tự động từ `section.chapter > h2`; ô tìm kiếm lọc chương theo chữ trong chương + `data-keywords` (so khớp không dấu).

## Quy tắc cứng cho mọi tác nhân
1. Chỉ ghi vào thư mục được giao ở bảng trên. KHÔNG sửa `docs\`, `overlay\`, `scripts\`, `jobs\`, `src\`, `D:\yh\`, README, TECHNICAL_UPDATE_NOTES.
2. KHÔNG dùng git để ghi (commit/push/checkout/reset). KHÔNG chạy flutter/dart/gradle.
3. KHÔNG mở `jobs\done\*.log`, `secrets\`, `logs\`, `*.jks`, `audit\*\input\*.xlsx`; không chép mật khẩu/token/Client Secret.
4. KHÔNG liệt kê đệ quy `D:\A.I Project`, `D:\yh`, `src\`.
5. Ghi `NOTES_<tên>.md` trong thư mục của mình từ đầu, 1 dòng sau mỗi bước, kết thúc `XONG HH:MM`.
6. Tiếng Việt có dấu, câu ngắn, giọng hướng dẫn trung tính (không quảng cáo, không "tuyệt vời", không emoji trong câu chữ – emoji chỉ ở `.ch-icon`).
