# Báo Cáo Rà Soát Các Trang Tiếng Anh của ChatGPT Codex

**Thời gian thực hiện:** 21:16 – 20/11/2026  
**Phạm vi rà soát:** 3 tệp HTML tiếng Anh do ChatGPT Codex biên dịch:
1. `audit\audit-0.6.3\web\codex_i18n\en\index.html`
2. `audit\audit-0.6.3\web\codex_i18n\en\download.html`
3. `audit\audit-0.6.3\web\codex_i18n\en\guide.html`  
**Đối chiếu với:**
- Các trang tiếng Việt gốc tại `audit\audit-0.6.3\web\antigravity_i18n\site\`
- Từ điển ngôn ngữ ứng dụng: `overlay\assets\yomihub_i18n\en.json` và `overlay\lib\l10n\app_en.arb`
- Hợp đồng i18n: `audit\audit-0.6.3\web\BRIEF_web_i18n.md` và `BRIEF_web_i18n_part2.md`

---

## 1. Kết Luận Tổng Quan

- **Chất lượng bản dịch:** **RẤT TỐT (EXCELLENT)**.
  - Ngữ pháp, chính tả tiếng Anh tự nhiên, mượt mà, đúng chuẩn kỹ thuật phần mềm mã nguồn mở.
  - Toàn bộ 17 đường dẫn menu (`<p class="path">`) trong `guide.html` khớp chính xác 100% với nhãn hiển thị trong ứng dụng (`en.json` / `app_en.arb`).
  - Không có từ tiếng Việt nào bị sót (các tiêu đề cột CSV `Tên bộ,Tập,...` được giữ nguyên có chủ đích làm dữ liệu mẫu).
  - Toàn bộ đường dẫn tài nguyên tĩnh (`../assets/...`) và kịch bản (`../assets/site.js`) đã được đặt đúng cấp thư mục `en/`.
  - Toàn bộ neo liên kết (`#android`, `#android6`, `#tv`, `#windows`, `#verify`, v.v.) và các chương hướng dẫn (`cai-dat`, `lam-quen`, `tu-sach`, v.v.) khớp 100% với bản tiếng Việt, bảo đảm tính năng giữ nguyên anchor khi người dùng đổi ngôn ngữ hoạt động hoàn hảo.
- **Điểm khuyết thiếu kỹ thuật cần Claude bổ sung khi ghép:**
  - Cả 3 trang tiếng Anh của Codex đều **chưa có thành phần chuyển ngôn ngữ `.lang-switch`** trong khối `.top-actions`.
  - Cả 3 trang tiếng Anh đều **chưa có các thẻ SEO `hreflang`** và `og:locale="en_US"` trong thẻ `<head>`.

---

## 2. Bảng Rà Soát Chi Tiết

| Trang | Vị trí (Dòng/Khối) | Hiện trạng (Codex) | Đề xuất chỉnh sửa | Lý do |
| :--- | :--- | :--- | :--- | :--- |
| **Cả 3 trang** (`index`, `download`, `guide`) | Thẻ `<head>` | Thiếu `hreflang` và `og:locale` | Thêm vào `<head>`:<br>`<meta property="og:locale" content="en_US">`<br>`<link rel="alternate" hreflang="vi" href="https://kiritokmn1403.github.io/YomiHub-Project/<trang>">`<br>`<link rel="alternate" hreflang="en" href="https://kiritokmn1403.github.io/YomiHub-Project/en/<trang>">`<br>`<link rel="alternate" hreflang="x-default" href="https://kiritokmn1403.github.io/YomiHub-Project/<trang>">` | Chuẩn SEO quốc tế theo `BRIEF_web_i18n.md` để công cụ tìm kiếm và trình duyệt nhận diện liên kết song ngữ. |
| **Cả 3 trang** (`index`, `download`, `guide`) | Khối `.top-actions` | Chỉ có nút `<a class="btn-top" ...>` | Bổ sung nút chuyển ngôn ngữ trước `.btn-top`:<br>`<div class="lang-switch" role="group" aria-label="Ngôn ngữ / Language">`<br>`  <a class="lang-opt" href="../<trang>" hreflang="vi" lang="vi">VI</a>`<br>`  <a class="lang-opt active" href="<trang>" hreflang="en" lang="en" aria-current="true">EN</a>`<br>`</div>` | Hợp đồng giao diện song ngữ bắt buộc trên thanh banner trên cùng để người dùng chuyển ngược về tiếng Việt. |
| `index.html` | Thẻ `<title>` | `<title>YomiHub – Comics, movies, novels and your personal bookshelf</title>` | **ĐẠT** (Giữ nguyên) | Tiêu đề dịch chuẩn, súc tích và truyền tải trọn vẹn tinh thần ứng dụng. |
| `index.html` | Dòng 86 (Whats New link) | `<a class="btn btn-secondary" style="..." href="download.html">View downloads</a>` | **ĐẠT** (Giữ nguyên) | Trỏ chuẩn xác về `download.html`, không trỏ trực tiếp vào GitHub release. |
| `download.html` | Selector 4 nút | `<nav class="quick-selector">` với 4 liên kết `#android`, `#android6`, `#tv`, `#windows` | **ĐẠT** (Giữ nguyên) | Khớp chuẩn ID các nhóm tải bên dưới, văn phong mô tả ngắn gọn, dễ hiểu. |
| `download.html` | Nút copy SHA-256 | Đầy đủ `data-sha`, `data-copy`, class `btn-copy` và thẻ `code.dl-sha` | **ĐẠT** (Giữ nguyên) | Tương thích 100% với `site.js` (từ điển `I18N.en` sẽ tự động hiển thị chữ "Copied!" khi bấm). |
| `download.html` | Tự cập nhật link | Thẻ chứa `id="ver"` và 18 thẻ tải có `data-pat` | **ĐẠT** (Giữ nguyên) | Đảm bảo tính năng tự động cập nhật URL tải theo GitHub Releases API của `site.js`. |
| `guide.html` | Mục lục & Tìm kiếm | Input search `placeholder="Search the guide…"`, danh sách `#toc-list` và `#toc-list-mobile` | **ĐẠT** (Giữ nguyên) | Khớp chính xác với cấu trúc DOM để `site.js` render động mục lục 17 chương và bộ lọc tìm kiếm. |
| `guide.html` | 17 chương hướng dẫn | Đầy đủ 17 thẻ `<section class="chapter" id="...">` | **ĐẠT** (Giữ nguyên) | ID giữ nguyên dạng không dấu (`cai-dat`, `tu-sach`, `vpn-tor`...), bảo đảm chuyển đổi ngôn ngữ giữ nguyên `#anchor` mượt mà. |
| `guide.html` | 17 Menu paths | Các nhãn `More`, `Settings`, `Appearance`, `Browse`, `Sources`, `Bookshelf`, `VPN & DNS`... | **ĐẠT** (Giữ nguyên) | Khớp 100% với nhãn tiếng Anh trong `en.json` và `app_en.arb`. |
| `guide.html` | Chữ tiếng Việt sót | Không phát hiện sót từ tiếng Việt | **ĐẠT** | Chỉ có dòng tiêu đề cột CSV mẫu `Tên bộ,Tập,Bản,Ghi chú,...` là cố ý giữ để hướng dẫn người dùng nhập đúng định dạng tệp CSV. |

---

## 3. Đánh Giá Tương Thích Với `en/privacy.html` (Do Antigravity thực hiện)

Trang `web\antigravity_i18n_p2\en\privacy.html` do Antigravity biên dịch đã hoàn toàn đồng bộ với phong cách và quy chuẩn của 3 trang Codex:
- Dùng thanh điều hướng 4 mấu: `Home`, `Downloads`, `Guide`, `Privacy` (với `Privacy` mang class `active`).
- Đã trang bị sẵn cụm `.lang-switch` dạng viên thuốc với `VI` trỏ về `../privacy.html` và `EN` mang `active`.
- Đã trang bị đầy đủ thẻ `og:locale="en_US"` và 3 thẻ `hreflang` chuẩn SEO.
- Giữ nguyên toàn bộ 6 định danh thẻ (`vi-1`..`vi-5`, `en-policy`) phục vụ neo trang chính xác.
- Bảo đảm đầy đủ và trung thực mọi cam kết pháp lý về bảo mật, xử lý dữ liệu trên thiết bị, Google Drive và tra cứu ISBN.
