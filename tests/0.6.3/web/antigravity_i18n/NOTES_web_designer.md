# Ghi chép Web Designer – YomiHub Đa Ngôn Ngữ (i18n VI / EN)
Bắt đầu: 20/11/2026 20:55

- 20:55 | Khởi tạo thư mục antigravity_i18n/site, sao chép toàn bộ từ docs/ (4 trang + assets đầy đủ)
- 20:56 | Soạn thảo CSS cho nút chuyển ngôn ngữ .lang-switch và dải gợi ý tiếng Anh .lang-suggestion-banner trong site.css
- 20:57 | Tái cấu trúc site.js sang đa ngôn ngữ (từ điển {vi, en}), ghi nhớ lựa chọn localStorage, dải gợi ý tiếng Anh khi navigator.language bắt đầu bằng en, giữ nguyên hash anchor khi chuyển ngôn ngữ
- 20:58 | Cập nhật 4 trang tiếng Việt (index, download, guide, privacy) với nút chuyển ngôn ngữ VI | EN trong .top-actions và 3 thẻ hreflang (vi, en, x-default) + og:locale trong head
