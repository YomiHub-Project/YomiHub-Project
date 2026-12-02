# Kiểm duyệt nội dung web 0.6.3

**ĐẠT về nội dung bàn giao.** Điều kiện Git toàn cây trong brief **KHÔNG ĐẠT** do thư mục chưa theo dõi có sẵn trước khi soạn nội dung.

| Hạng mục | Kết quả và cách kiểm |
|---|---|
| Hợp đồng HTML | ĐẠT. Trình phân tích bằng Node đọc guide_sections.html, đối chiếu với thứ tự trong BRIEF_web_codex.md. Có đủ 17 section.chapter, mỗi id xuất hiện một lần. Mỗi chương có tiêu đề với biểu tượng ẩn đối với trình đọc màn hình, phần giới thiệu, từ khóa không dấu và danh sách. 15 chương bắt buộc có đường đi; mỗi bước đường đi ở một span. Không gặp thẻ ngoài danh sách, thẻ đóng sai hoặc nội dung khung trang. |
| Trình tự và câu chữ | ĐẠT. Đã đọc 13 danh sách bước theo mạch thao tác. Các lựa chọn độc lập nằm trong phần mẹo. Phần hỏi đáp có sáu cặp tiêu đề và đoạn trả lời. Kiểm bản ghép sau khi sửa tên tệp cài cho Windows và phạm vi của công tắc VPN (NOTES_reviewer.md). |
| Tên menu và nút | ĐẠT. SOURCES_guide.md có 17 mục theo id. Tất cả 63 dòng hướng dẫn chứa đường đi hoặc nhãn in đậm đều có hàng đối chiếu đúng số dòng. Tài liệu còn dẫn chứng theo từng nhóm thao tác và nêu rõ nguồn ngoài ứng dụng đối với trình cài hệ thống (SOURCES_guide.md:3). |
| Nguồn và Trang Chủ | ĐẠT. Đã kiểm 457 lượt dẫn dạng tệp:dòng trong SOURCES_guide.md và HOMEPAGE_FIXES.md bằng Node, tất cả trỏ đến tệp có thật và số dòng nằm trong giới hạn. HOMEPAGE_FIXES.md đề xuất 12 mục, gồm sửa mô tả Web Scanner và phân biệt công dụng của Savior. |
| Dữ liệu nhạy cảm | ĐẠT trong phạm vi quét. Trên bản hướng dẫn và hai tài liệu đối chiếu, không thấy mẫu tiền tố khóa OAuth hoặc giá trị gán trực tiếp cho trường mật khẩu, token hay bí mật ứng dụng. |
| Phạm vi ghi và Git | Cả hai lần chạy git --no-optional-locks status --short đều hiện duy nhất ?? src/mangayomi-0.9.96/. Không có mục mới xuất hiện trong trạng thái giữa hai mốc. Điều kiện nguyên văn yêu cầu không có tệp mới ngoài web/codex chưa đạt do mục này đã tồn tại lúc bắt đầu. |

Đây là kiểm duyệt nội dung tĩnh của phần hướng dẫn để ghép vào trang. Bằng chứng kiểm nằm trong NOTES_reviewer.md và SOURCES_guide.md.
