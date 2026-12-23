# Cách viết README của YomiHub

README là trang người dùng đọc đầu tiên, không phải nhật ký kỹ thuật. Dùng README của bản gần nhất làm khung, chỉ sửa phần thay đổi. Viết lần đầu 23/12/2026 theo README 0.7.3.1.

## 1. Thứ tự mục (giữ nguyên cả anchor)
Logo và tên → Mục lục → Giới thiệu `about` → Tính năng `features` (kèm "Có gì mới ở <ver>") → Phạm vi tích hợp `integrations` → Tải về & Cài đặt `download` → Samsung TV `samsung-tv` → Yêu cầu hệ thống `requirements` → Sử dụng `usage` → Lộ trình `roadmap` → Nhóm duy trì `maintainers` → Đóng góp `contributing` → Giấy phép `license` → Liên hệ `contact` → Lời cảm ơn `acknowledgements` → Liên kết `links`.

Trang web và README cũ có thể trỏ vào các anchor này: đổi tên là làm hỏng liên kết.

## 2. Viết phần "Có gì mới"
- Nêu điều người dùng nhận thấy trước, tên lớp hoặc tệp chỉ thêm khi thật cần.
  - Nên: "Mở trang Cập nhật không còn đứng khi có hàng nghìn dòng."
  - Không nên: "Refactor `updateTabCache` theo `ItemType`."
- Mỗi gạch đầu dòng một thay đổi, tối đa 2 câu.
- Chỉ giữ bản mới nhất và bản ngay trước; bản cũ hơn trỏ sang changelog của Release.
- Không dùng "hoàn hảo", "triệt để", "100 %". Sửa một phần thì ghi là một phần.

## 3. Kiểm trước khi đăng
1. Mỗi tính năng nêu ra phải tìm thấy trong `overlay/lib` hoặc `tizen/`. Lần rà 0.7.3 đã bắt được 5 câu sai trong README và 6 câu sai trong changelog.
2. Tính năng chỉ có ở một nền tảng thì ghi rõ nền tảng.
3. Dự án tham khảo: ghi "một phần" và phần chưa tích hợp. Có liên kết không có nghĩa là đã tích hợp.
4. Giới hạn (Windows 7/8, x86, ARM; DUID của Samsung TV; TLS Android 6) luôn có mặt.
5. Ảnh minh hoạ không có bìa 18+, nội dung có bản quyền, tài khoản.

## 4. Bảng tải về
- Cột: Nền tảng, Tệp tải về, Dung lượng, SHA-256, Ghi chú. Thứ tự: Android 7+, Android 6, Android TV, Samsung TV, Windows, tệp kiểm tra và changelog.
- Liên kết từng tệp: `https://github.com/YomiHub-Project/YomiHub-Project/releases/download/v<ver>/<tên tệp>`. Nút Download chung trỏ `releases/latest`.
- Dung lượng và SHA-256 điền bằng `scripts/release/fill_readme_<ver>.py` từ tệp thật. **Không gõ tay**, không để giá trị mẫu.

## 5. Sau khi phát hành
- Đăng README sau khi Release đã công khai, để liên kết không bị 404.
- Tìm số phiên bản cũ còn sót: chỉ được còn trong mục "Có gì mới" của bản trước.
- Thử từng liên kết tải về, so SHA-256 trong README với `SHA256SUMS-<ver>.txt`.
- Cập nhật cùng lúc trang Tải về của `Yomi-Website` và tệp 16.
