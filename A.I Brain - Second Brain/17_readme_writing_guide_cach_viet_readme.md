# Cách viết README của YomiHub

README là trang người dùng đọc đầu tiên, không phải nhật ký kỹ thuật. Khung lấy theo mẫu gốc ở mục 1; nội dung lấy từ README bản gần nhất, chỉ sửa phần thay đổi. Viết lần đầu 23/12/2026, đổi khung 28/12/2026.

## 1. Mẫu gốc và thứ tự mục (chủ dự án yêu cầu 28/12/2026)
**README của YomiHub phải viết theo mẫu gốc "Standard":** https://github.com/race2infinity/The-Documentation-Compendium/blob/master/en/README_TEMPLATES/Standard.md. Đọc lại mẫu trước mỗi lần đổi khung.

Giữ đúng thứ tự và biểu tượng của mẫu, tiêu đề dịch sang tiếng Việt:

| Mẫu gốc | Trong README YomiHub | Mục con của YomiHub |
|---|---|---|
| Logo 200px căn giữa, tên `h3`, huy hiệu, `---`, câu mô tả | giữ nguyên bố cục; logo gốc có nền trắng từ `Yomi-Logo` | |
| 📝 Table of Contents | Mục lục | |
| 🧐 About `about` | Giới thiệu | Tính năng `features`, Có gì mới `moi`, Phạm vi tích hợp `integrations` |
| 🏁 Getting Started `getting_started` | Bắt đầu | Yêu cầu hệ thống `requirements` (Prerequisites), Tải về và cài đặt `download` (Installing), Samsung TV `samsung-tv` |
| 🔧 Running the tests `tests` | Kiểm thử | Kiểm thử chức năng, Kiểm tra mã |
| 🎈 Usage `usage` | Sử dụng | |
| 🚀 Deployment `deployment` | Dựng và phát hành | |
| ⛏️ Built Using `built_using` | Công nghệ | |
| TODO, Contributing | tệp riêng `TODO.md`, `CONTRIBUTING.md` ở gốc kho | |
| ✍️ Authors `authors` | Tác giả | giữ anchor cũ `maintainers` |
| 🎉 Acknowledgements `acknowledgement` | Ghi nhận | Giấy phép `license`, Liên hệ và liên kết `contact`, `links` |

Trang web và README cũ có thể trỏ vào anchor cũ (`features`, `download`, `samsung-tv`…): giữ lại, đổi tên là hỏng liên kết.

Cách làm: soạn nội dung trong bản nháp, chạy `scripts/release/make_readme_standard.py <nháp> audit/audit-<ver>/release/README_<ver>.md audit/audit-<ver>/release` để xếp theo mẫu và sinh `TODO.md`, `CONTRIBUTING.md`; sau đó mới điền dung lượng và SHA-256. Không sửa tay tệp đã sinh. Khi đăng, chép cả 3 tệp lên gốc kho.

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
