# DOCS_065_CHANGES — docs_065 (Copilot r4 kiểm tra, 25/11/2026 02:30)

Thư mục: `audit/audit-0.6.5/release/docs_065/`. Nguồn gốc: `docs/` (chỉ đọc, không sửa). Codex (r3) đã tạo 8 HTML; Copilot (r4) kiểm lại, chép và sửa `assets/site.js`.

## 1. Kiểm tra (lệnh: tìm chuỗi trong 8 HTML + `en/*.html` + `assets/site.js`)
| Kiểm | Kết quả |
|---|---|
| Còn `kiritokmn1403` (kể cả `.github.io`) trong 8 tệp HTML + 4 tệp `en/*.html` | **0 chỗ** (so với bản gốc `docs/download.html:14,17-19,41,94…` còn nhiều) |
| Pages mới | `https://yomihub-project.github.io/YomiHub-Project/` — dùng ở `og:image` và 3 thẻ `hreflang` (dòng 14, 17–19 mọi tệp) |
| Repo mới | `https://github.com/YomiHub-Project/YomiHub-Project` (`download*.html:41,339,342`; `guide*.html:291,294`; `index*.html:309,312`; `privacy*.html:103,127,130`) |
| Link Release v0.6.5 | `index.html:71`, `index_en.html:71` → `.../releases/tag/v0.6.5`; 18 asset `download*.html:94–283` + `SHA256SUMS` (302) + changelog (313) → `.../releases/download/v0.6.5/<tệp>` |
| Link v0.6.4 còn lại | Chỉ `index.html:94`, `index_en.html:94` (lịch sử "0.6.4", chủ ý giữ — trỏ `.../tag/v0.6.4` của repo mới) |
| `download*.html:49` | Ghi "bản bàn giao, cần xác nhận tệp trên GitHub Releases" — **phải xoá dòng chữ này khi phát hành** |
| Tên asset | 18 tên theo mẫu 0.6.4 (`YomiHub-0.6.5-*`, `YumiHub-Android-TV-0.6.5-*`, `YomiHub-RootCA.cer`, `Install-YomiHub.bat/.ps1`); **chưa xác minh với Release thật** (không có `gh release view` trong phạm vi) |
| Nút chép SHA-256 / dung lượng | Codex đã bỏ giá trị cũ của 0.6.4 và khoá nút chép đến khi có hash (NOTES_r3_docs.md) |

## 2. Thay đổi do Copilot r4
1. **Tạo `assets/site.js`** = bản chép `docs/assets/site.js` (chỉ đọc) rồi sửa 2 dòng (bản gốc ghi đè link về repo cũ lúc chạy):
   - dòng 369: `repos/kiritokmn1403/YomiHub-Project/releases/latest` → `repos/YomiHub-Project/YomiHub-Project/releases/latest`
   - dòng 382: `https://github.com/kiritokmn1403/YomiHub-Project/releases/download/${tag}/…` → `https://github.com/YomiHub-Project/YomiHub-Project/releases/download/${tag}/…`
   - Kiểm: `Select-String kiritokmn1403 assets/site.js` → 0 kết quả. Logic không đổi (chỉ thay link nếu tên asset có trong `releases/latest`; lỗi API thì giữ link tĩnh).
2. Không sửa HTML (đã đạt yêu cầu).

## 3. Còn tồn / lưu ý
- `docs_065/*_en.html` và `docs_065/en/*.html` **trùng nội dung** (cùng kích thước: download 24 446, guide 27 051, index 18 511, privacy 10 818). Khi phát hành: chỉ giữ bản `en/` (cấu trúc Pages gốc `docs/en/…`), hoặc dùng `*_en` rồi đổi tên; không đẩy cả hai.
- Cần chép cả `docs/assets/*` còn lại (css, favicon, icon…) — HTML trỏ `assets/site.css`, `assets/favicon.ico`… (`download.html:8-11,24`); phần release/docs_065 chỉ mang `site.js` đã sửa. Khi đẩy lên Pages, **ghi đè `docs/assets/site.js` bằng bản này** (nếu không, link tải sẽ bị chuyển về repo cũ).
- `privacy.html:117` (trang tiếng Việt) có đoạn tiếng Anh — **có sẵn trong bản gốc** `docs/privacy.html:117`, không phải lỗi mới; nên dịch nếu có thời gian.
- Nhất quán với README: link Release/Pages cùng URL như `codex/README_065_draft.md`.
- Tệp hoặc nội dung chính sách (privacy) chưa đối chiếu với mã về tính năng mới 0.6.5 (sao lưu Lịch sử trình duyệt/VPN, đám mây, tìm ảnh ngược gửi ảnh tới Google Lens/SauceNAO) → **đề xuất bổ sung** mục "dịch vụ bên thứ ba" vào `privacy*.html:117` (SauceNAO/Google Lens/OneDrive/Dropbox).

## r5 — chốt docs_065 (Copilot, 25/11/2026 06:55)
1. Bỏ chữ "bản bàn giao, cần xác nhận…" ở `release/docs_065/download.html:49` → "Phiên bản 0.6.5 – tải trực tiếp từ GitHub Releases". Bản EN (`en/download.html:49`, `download_en.html:49`: "release draft, pending asset verification…") → "Version 0.6.5 – download directly from GitHub Releases".
2. Dòng 87 cả 3 tệp: ghi chú `DOWNLOAD_SECTIONS (… ChatGPT Codex, dự kiến …; chờ đối chiếu asset)` → `DOWNLOAD_SECTIONS (Release v0.6.5)`.
3. Kiểm link (PowerShell, regex `https://github.com/YomiHub-Project/YomiHub-Project/releases/download/v0.6.5/<tên>`): mỗi tệp `download.html`, `en/download.html`, `download_en.html` có đúng 18 link, 0 sai tên, 0 thiếu so với danh sách tên trong brief r5 (dòng 18–19 của kiểm: 0 link sai tiền tố). Đối chiếu với `output/0.6.5`: 15/18 tệp có mặt; **3 tệp `YomiHub-0.6.5-android6-{arm64-v8a,armeabi-v7a,x86_64}.apk` chưa có trong output lúc kiểm** (bản dựng đang chạy; tên đặt theo brief/build_065_android.ps1:336) — cần kiểm lại sau khi dựng xong.
4. Chưa làm (ngoài phạm vi, nêu để người điều phối quyết): các ô "Pending verification"/"Pending SHA-256" (`download.html:95–318`) và câu `download.html:298` ("hashes and sizes … pending verification") vẫn còn; SHA có thể điền từ `SHA256SUMS-0.6.5.txt` sau khi dựng xong android6. Chưa kiểm HTTP các URL (Release chưa đăng).
