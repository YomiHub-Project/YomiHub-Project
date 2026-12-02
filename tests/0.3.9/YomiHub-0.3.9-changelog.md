# YomiHub 0.3.9

**Bộ cài cập nhật ngày 26/10/2026:** Windows ZIP/Setup và ba APK Android chứa sửa dấu trang EPUB, snapshot trạng thái track và bảo vệ lưu vị trí trước khi mở video. Đã đóng gói và kiểm chứng tệp theo phạm vi rút gọn. **Resume video vẫn lỗi trên máy giả lập; chưa hoàn tất toàn bộ trình phát.**

Phiên bản nguồn: 0.3.9+31. Android: versionName 0.3.9; versionCode theo ABI: armeabi-v7a 1031, arm64-v8a 2031, x86_64 4031.

## Thay đổi

- Tối ưu tìm bộ trùng tên; phân biệt loại nội dung và tên Unicode.
- Giữ nguồn gốc của chương khi hợp nhất, đọc/phát, tách và khôi phục sao lưu; thêm bộ lọc nguồn ở trang chi tiết.
- Sửa hợp nhất tiện ích làm thay đổi nhầm nguồn thư viện và nhóm bị chồng lấn.
- Sửa các tình huống ghi đè vị trí xem khi mở/dừng video, đổi chất lượng hoặc server; giữ tiến độ ở đoạn cuối video.
- Nhận trạng thái âm thanh/phụ đề bằng sự kiện mpv thay vì truy vấn đồng bộ; sao chép dữ liệu trước khi bộ nhớ sự kiện được tái sử dụng. Bỏ lưu tiến độ ở giai đoạn chưa mở media. Các sửa này chưa giải quyết hết lỗi resume thực tế.
- Sửa nhận diện bản cập nhật Drive, lọc bộ cài theo nền tảng và báo lỗi kết nối.
- Sửa đọc index tiện ích, chuyển hướng, fallback legacy và IReader trên Windows.
- Cập nhật bốn địa chỉ website mặc định, giữ địa chỉ người dùng tự đặt.
- Sửa tên thẻ bị ẩn trong lưới Lịch sử; bổ sung nút quay lại EPUB, đọc tên chương từ mục lục EPUB 3 và sửa đường dẫn NCX tương đối.
- Làm mới danh sách dấu trang EPUB ngay sau khi lưu, không cần đóng/mở lại sách.
- Sửa thông báo hợp nhất che màn hình lâu; sửa nhãn lối tắt Android bị lỗi dấu.
- Bổ sung bản dịch còn thiếu ở 18 bộ ngôn ngữ; rà soát placeholder và một số thuật ngữ. Bản dịch máy chưa được người bản ngữ kiểm tra đầy đủ.
- Bổ sung danh mục dự án tham khảo; không đồng nghĩa mọi dự án đã được tích hợp.
- Sửa báo thành công sai ở Health Connect và kiểm tra ranh giới tên miền Play Books.

## Bằng chứng và giới hạn

438/438 kiểm thử toàn bộ đạt trên mã sau sửa giao diện và dấu trang. Phân tích toàn bộ lib: 0 lỗi, còn 157 cảnh báo và 49 góp ý tại mốc phân tích đã ghi. Windows và Android ba ABI đã dựng/đóng gói lại; APK có chữ ký hợp lệ, cùng signer với 0.3.8. Kiểm thử quét mạng không chứng nhận từng website đều hoạt động.

Chưa chứng nhận mọi extension, tài khoản tracker/Play Books, chia sẻ hai thiết bị, PiP, TV và dịch vụ mạng. Health Connect chưa có bằng chứng tích hợp native hoàn chỉnh. AppX chưa được phát hành trong đợt này.

Kiểm tra chọn lọc sau sửa trình phát: 9/9 đạt; phân tích hai tệp sửa 0 lỗi, 0 cảnh báo, 1 góp ý định dạng có sẵn. Không chạy lại toàn bộ 438 test ở mốc này.

**Lỗi còn biết:** trên Android emulator, giải mã mặc định có thể kẹt ở 00:00; cấu hình phần mềm phát được video và phụ đề. APK cuối đã xác nhận tạm dừng và nút Back hoạt động; nhận định cũ về mọi nút không phản hồi đã được đính chính do controls tự ẩn trước lúc lấy XML. Thoát video tại 00:41.400 rồi mở lại vẫn chạy từ đầu, dù ẩn danh tắt. Chưa xác minh trên điện thoại thật, chưa kiểm tra nghe âm thanh vì emulator tắt đầu ra loa. Trình phát Windows chưa được kiểm chứng tương tác đầy đủ.

**Bắt buộc đọc `TECHNICAL_UPDATE_NOTES.md` tại gốc dự án trước mỗi lần cập nhật.** Danh sách trạng thái từng yêu cầu nằm trong `audit-0.3.9/FEATURE_CHECK_STATUS.md`.
