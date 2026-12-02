# pending_065 – sửa sau khi đã sync 0.6.4 (quy tắc 21)
- `lib/eval/mihon/service.dart`: REVIEW_CODE_064 #1 (thử lại qua Tor vẫn hết giờ → thông báo tiếng Việt).
- `lib/yomihub/net/chunk_proxy.dart`: #3 (cảnh báo HLS fallback logOnce theo host).
Chép vào `overlay/lib/...` khi bắt đầu 0.6.5, chạy `dart analyze` + `yh_064_log_fixes`.
- `i18n_secondary/*.json` (48 ngôn ngữ phụ × 35 khóa 0.6.4, Antigravity /swarm 4, Claude kiểm 20:58): chủ dự án 21:01 quyết định gộp ở 0.6.5 (không dựng lại 0.6.4). Gộp vào `overlay/assets/yomihub_i18n/<mã>.json` bằng script như i18n_merge_064.py.
- Tủ Sách FN-16 (kiểm Windows 21:15): nguồn mặc định **AMAK** `https://amak.vn/book_cat/sach-moi/` báo "HTTP 404" trong app dù trang mở được bằng trình duyệt (WebFetch 21:16: trang Sách Mới tải được nhưng thẻ sản phẩm chỉ có tên tác giả + giá) → 0.6.5: thử chấp nhận thân trang khi 404 có nội dung / đổi User-Agent / đổi sang trang sản phẩm có tên sách; hoặc đổi địa chỉ mặc định.
- `lib/yomihub/reader/image_translate.dart`: Frank Yomik "Chế độ xử lý" – DropdownButton ở `trailing` với chữ dài ép tiêu đề thành 1 chữ/dòng trên điện thoại (ảnh Antigravity S4_frank_yomik_ket_noi.png, Note 9) → chuyển xuống `subtitle` + `isExpanded` + ellipsis. Hàng "Ngôn ngữ trong ảnh" cũng hơi chật – xem lại cùng lúc.
