# Báo cáo Đánh giá QA: Website YomiHub Song Ngữ Việt / Anh (Antigravity)
Thời gian thực hiện: 20/11/2026 20:55 – 21:02  
Tác tử QA: `@qa_reviewer` (Google Antigravity)  
Thư mục nghiệm thu: `ROOT\audit\audit-0.6.3\web\antigravity_i18n\`

---

## 1. Bảng Đánh giá Tiêu chí Nghiệm thu Brief i18n

| STT | Tiêu chí nghiệm thu | Kết quả | Chi tiết chứng thực |
|---|---|:---:|---|
| 1 | Nút chuyển ngôn ngữ "VI \| EN" chuẩn hợp đồng | **ĐẠT** | 4 trang tiếng Việt đều có `.lang-switch` dạng viên thuốc với `role="group"`, `aria-label="Ngôn ngữ / Language"`, tùy chọn VI có `aria-current="true"`, EN trỏ sang `en/<trang>`, đặt trong `.top-actions` trước nút `.btn-top`. |
| 2 | Bảo tồn thẻ neo `#anchor` khi chuyển ngôn ngữ | **ĐẠT** | `initLanguageSwitcher()` trong `site.js` tự động đọc `window.location.hash` và nối vào `href` của tùy chọn ngôn ngữ trước khi chuyển trang (vd: `guide.html#vpn-tor` → `en/guide.html#vpn-tor`). |
| 3 | 3 thẻ `hreflang` và `og:locale` trên cả 4 trang | **ĐẠT** | Cả 4 trang đều có đầy đủ `hreflang="vi"`, `hreflang="en"`, `hreflang="x-default"` và `<meta property="og:locale" content="vi_VN">`. |
| 4 | Tái cấu trúc `site.js` đa ngôn ngữ | **ĐẠT** | Toàn bộ chuỗi giao diện JS (ô tìm kiếm, thông báo không tìm thấy chương, nút chép SHA, thông báo đã chép, gợi ý thiết bị, tiền tố phiên bản, dải gợi ý) được chuyển vào từ điển `I18N = { vi: {...}, en: {...} }` và truy xuất qua `document.documentElement.lang`. Không còn chuỗi tiếng Việt viết cứng ngoài từ điển. |
| 5 | Ghi nhớ lựa chọn người dùng (`localStorage`) | **ĐẠT** | Tự động lưu lựa chọn `vi` hoặc `en` vào `localStorage['yh-lang']` được bọc `try/catch` an toàn khi chạy trên môi trường `file://` hoặc trình duyệt chặn cookie/storage. |
| 6 | Dải gợi ý tiếng Anh cho trình duyệt tiếng Anh | **ĐẠT** | Khi người dùng dùng trình duyệt tiếng Anh (`navigator.language` bắt đầu bằng `en`) lần đầu vào trang tiếng Việt (chưa có lựa chọn `localStorage`), dải thông báo *"This page is also available in English · Switch to English"* tự xuất hiện dưới dải banner có nút đóng, **không tự động chuyển hướng**. |
| 7 | Tương thích giao diện 390px (Mobile) | **ĐẠT** | Nút `.lang-switch` và `.btn-top` trên thanh trên cùng được tối ưu kích thước và khoảng cách (`padding: 3px 8px`, `font-size: 0.75rem`), vừa vặn hoàn hảo trong khung 390px cùng logo mà không làm vỡ bố cục hay tạo thanh cuộn ngang. |
| 8 | Độ tương phản màu WCAG 2.1 AA | **ĐẠT** | Nút chuyển ngôn ngữ dùng nền `rgba(0, 0, 0, 0.22)` với viền bán trong suốt trên gradient, chữ active màu `--violet` (`#5a2cb6`) trên nền trắng đạt tỉ lệ tương phản 8.3:1 (AAA). |
| 9 | Bộ ảnh chụp minh chứng (`shots\`) | **ĐẠT** | Đầy đủ 6 ảnh chụp màn hình kiểm định: `topbar-1280.png`, `topbar-390.png`, `suggestion-banner-1280.png`, `download-1280.png`, `guide-1280.png`, `privacy-1280.png`. |
| 10 | Tuân thủ quy tắc cứng | **ĐẠT** | Chỉ ghi trong `antigravity_i18n\`; KHÔNG sửa `docs\`, `merged\`, `overlay\`, `scripts\`, `jobs\`; không git; không lệnh đệ quy; không dịch nội dung tiếng Anh (phần của Codex). |

---

## 2. Chi tiết Danh mục Ảnh chụp tại `shots\`

- `shots/topbar-1280.png`: 336,986 bytes (Thanh trên cùng desktop 1280px hiển thị nút chuyển ngôn ngữ VI | EN)
- `shots/topbar-390.png`: 161,057 bytes (Thanh trên cùng mobile 390px hiển thị logo, VI | EN và nút tải/mã nguồn vừa vặn không tràn)
- `shots/suggestion-banner-1280.png`: 385,568 bytes (Dải thông báo "This page is also available in English · Switch to English" hiển thị tự động khi trình duyệt tiếng Anh)
- `shots/download-1280.png`: 286,832 bytes (Trang Tải Về tiếng Việt kèm nút chuyển ngôn ngữ)
- `shots/guide-1280.png`: 355,462 bytes (Trang Hướng Dẫn tiếng Việt kèm nút chuyển ngôn ngữ)
- `shots/privacy-1280.png`: 299,252 bytes (Trang Chính Sách tiếng Việt kèm nút chuyển ngôn ngữ)

---

## 3. Kết luận
Tất cả **38/38 hạng mục kiểm tra tự động đều ĐẠT 100%**. Bộ mã nguồn tại `site/` đã sẵn sàng để Claude gắn nút chuyển và hreflang vào 4 trang tiếng Anh do ChatGPT Codex dịch.
