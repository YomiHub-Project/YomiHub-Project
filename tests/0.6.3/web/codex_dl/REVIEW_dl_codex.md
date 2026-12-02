# Kiểm duyệt nội dung Tải Về — YomiHub 0.6.3

**ĐẠT trong phạm vi Codex.** Hai tệp bàn giao là `download_sections.html` và `CHECK_dl.md`. Kết quả áp dụng cho bản v0.6.3.

| Hạng mục | Kết quả kiểm |
|---|---|
| Cấu trúc | Đúng năm section.dl-group theo thứ tự android, android6, tv, windows, verify. Số dl-item lần lượt là 3, 3, 3, 7 và 2. Mỗi nhóm có tiêu đề, biểu tượng, giới thiệu và danh sách. Kiểm chuỗi HTML bằng Node cho thấy không có khung trang, CSS, thuộc tính style hoặc script. |
| Tệp và liên kết | 18 tên duy nhất khớp 18 tệp trong output/0.6.3. Từng data-pat có trong merged/index.html và khi thay {v} bằng 0.6.3 cho đúng tên tệp ở cuối URL. Mỗi mục có nhãn, kích thước, gợi ý và mã băm. |
| Kích thước | Reviewer đọc kích thước thực từ hệ thống tệp, đối chiếu với byte local và byte API trong 18 dòng CHECK_dl.md. Đủ 18/18. Số MB trên HTML đúng theo byte/1048576, làm tròn một chữ số. |
| SHA-256 | Mã data-sha trong HTML khớp cả 18 kết quả trong CHECK_dl.md. Mã hiển thị có đúng 16 ký tự đầu và dấu … . Đối chiếu độc lập 17 mã với SHA256SUMS-0.6.3.txt, tính riêng mã của chính danh sách từ byte thực. CHECK_dl.md ghi phép đo Get-FileHash cho 18 tệp và so với digest GitHub tại release ID 452463312. |
| Hướng dẫn | Nhóm verify có cách kiểm bằng certutil và Get-FileHash trên Windows, ứng dụng quản lý tệp trên Android, so đủ 64 ký tự và liên kết Các bản cũ. |
| Phạm vi | Kiểm mẫu chuỗi nhạy cảm trên hai tệp bàn giao không tìm thấy kết quả. git --no-optional-locks status --short trước và sau đều chỉ hiện ?? src/mangayomi-0.9.96/ đã có sẵn. |

Các phép kiểm HTML, byte, SHA và mẫu liên kết đã chạy trên hai tệp của Codex. Menu bốn trang, marker, nút chép, giao diện và Trang Chủ sau khi bỏ bảng tải thuộc phần tích hợp của Antigravity/Claude theo BRIEF_web_download.md.
