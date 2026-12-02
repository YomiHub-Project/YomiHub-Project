# YomiHub 0.6.3 so với v0.6.2
Ngày đối chiếu 20/11/2026. Mốc so sánh là nội dung đang có trong `overlay`; số APK lấy trực tiếp từ thư mục đầu ra tại thời điểm đo.

| Chỉ tiêu | Kết quả | Căn cứ |
|---|---:|---|
| Tệp thêm / sửa / xóa | 14 / 47 / 0 (61 tệp) | `git diff --name-status v0.6.2 -- overlay` |
| Dòng thêm / xóa | +13.333 / −51 | `git diff --shortstat v0.6.2 -- overlay` |
| Nhóm tính năng và nội dung mới | 6 (4 tính năng ứng dụng, 2 cập nhật danh mục và dịch thuật) | `audit/audit-0.6.3/release/YomiHub-0.6.3-changelog.md:12` |
| Nhóm sửa lỗi và cải tiến | 7 trong phần mô tả chi tiết, gồm 4 nhóm khắc phục hành vi và 3 nhóm cải tiến | Xem từng dòng bên dưới. |
| Tệp test mới / ca khai báo | 4 / 19 (auto-Tor 3, Tủ sách 11, TriState 3, isolate VPN 2) | `git diff --name-status v0.6.2 -- overlay/test`; `Get-ChildItem overlay/test/yh_063*.dart \| Select-String '^\s*(test\|testWidgets)\('` |
| Bước test của lần dựng thứ 5 | Mã thoát 0 lúc 12:42; tệp trạng thái không liệt kê từng ca | `audit/audit-0.6.3/release/main_build_status_063.txt:33` |

## Các hạng mục thay đổi

Mỗi hàng tương ứng một hạng mục trong ghi chú phát hành, kể cả khi có nhiều thay đổi con.

| Loại | Nội dung | Căn cứ |
|---|---|---|
| Tính năng | Tủ sách cá nhân cho sách giấy | `audit/audit-0.6.3/release/YomiHub-0.6.3-changelog.md:28` |
| Tính năng | Tự chuyển yêu cầu mạng qua Tor | `audit/audit-0.6.3/release/YomiHub-0.6.3-changelog.md:35` |
| Tính năng | Bố cục thích ứng cho tablet, TV và Windows | `audit/audit-0.6.3/release/YomiHub-0.6.3-changelog.md:40` |
| Tính năng | Nhãn hợp nhất và bộ chọn nguồn trên danh sách chương | `audit/audit-0.6.3/release/YomiHub-0.6.3-changelog.md:44` |
| Nội dung | Bổ sung liên kết trong danh mục Dự án GitHub | `audit/audit-0.6.3/release/YomiHub-0.6.3-changelog.md:17` |
| Nội dung | Bổ sung chuỗi dịch trong 18 tệp ngôn ngữ | `audit/audit-0.6.3/release/YomiHub-0.6.3-changelog.md:18` |
| Lỗi 1 | Tor báo kẹt giả khi ứng dụng treo nền | `audit/audit-0.6.3/release/YomiHub-0.6.3-changelog.md:54` |
| Lỗi 2 | Ảnh bìa nhận HTML chặn thay cho dữ liệu ảnh | `audit/audit-0.6.3/release/YomiHub-0.6.3-changelog.md:57` |
| Lỗi 3 | Bộ lọc Thể Loại thành tiêu đề, kể cả dữ liệu đã lưu | `audit/audit-0.6.3/release/YomiHub-0.6.3-changelog.md:63`; `git diff v0.6.2 -- overlay/lib/services/fetch_sources_list.dart` |
| Lỗi 4 | Worker LNReader thiếu trạng thái VPN/Tor | `audit/audit-0.6.3/release/YomiHub-0.6.3-changelog.md:66` |
| Cải tiến 1 | Hướng dẫn khi nguồn lỗi rõ hơn | `audit/audit-0.6.3/release/YomiHub-0.6.3-changelog.md:60` |
| Cải tiến 2 | Nạp truyện bất đồng bộ trên trang Cập nhật | `audit/audit-0.6.3/release/YomiHub-0.6.3-changelog.md:69` |
| Cải tiến 3 | Giảm nhiễu nhật ký Đề Xuất và ảnh biểu tượng nguồn | `audit/audit-0.6.3/release/YomiHub-0.6.3-changelog.md:71` |

## Bản địa hóa và liên kết

| Đơn vị đếm | v0.6.2 | 0.6.3 | Chênh lệch |
|---|---:|---:|---:|
| Số tệp JSON trong yomihub_i18n | 66 | 66 | 0 |
| Khóa cấp đầu mỗi tệp trong 18 tệp cập nhật, gồm en.json | 1.727 | 1.955 | +228 |
| Khóa cấp đầu mỗi tệp trong 48 tệp còn lại | 1.727 | 1.727 | 0 |
| Tổng lượt khóa trong 66 tệp | 113.982 | 118.086 | +4.104 |
| Lượt URL HTTP(S) khai báo trong danh mục | 938 | 984 | +46 |
| URL phân biệt theo chuỗi nguyên văn | 696 | 698 | +2 |
| Lượt URL có hostname đúng bằng github.com | 781 | 781 | 0 |
| URL phân biệt có hostname đúng bằng github.com | 571 | 571 | 0 |
| Mục YomiGhProject khai báo | 544 | 550 | +6 |

Đã dùng Node.js đọc từng tệp từ `overlay/assets/yomihub_i18n/*.json` bằng `Object.keys(JSON.parse(...))`, đối chiếu bản gốc bằng `git show v0.6.2:overlay/assets/yomihub_i18n/en.json` và cùng lệnh cho từng tên tệp. Cả 18 bộ khóa cập nhật đều thêm 228, xóa 0. Các mã ngôn ngữ là ar, as, de, en, es, es_419, fr, hi, id, it, ja, ko, pt, pt_BR, ru, th, tr và zh. Số tệp ở đây chỉ tính thư mục JSON nêu trên.

Đã dùng `git show v0.6.2:overlay/lib/yomihub/about/github_projects.dart` và đọc danh mục hiện tại từ `overlay/lib/yomihub/about/github_projects.dart:21` đến dấu kết danh sách; bỏ dòng chú thích, đếm chuỗi URL HTTP(S) trong dấu nháy, dùng Set để loại trùng và URL.hostname để phân tên miền. Các mục bổ sung bắt đầu tại `overlay/lib/yomihub/about/github_projects.dart:1727`.

## Kích thước APK

Đơn vị byte. Đã dùng `Get-ChildItem 'output/0.6.2/*.apk','output/0.6.3/*.apk'` và thuộc tính Length. Ghép theo dòng sản phẩm và ABI. Dấu «—» nghĩa là chưa thấy tệp tương ứng khi đo. Số đo của 0.6.3 mô tả tệp hiện hữu; trạng thái ở `audit/audit-0.6.3/release/main_build_status_063.txt:34` chỉ ghi bắt đầu bước APK của lần dựng thứ 5.

| Biến thể / ABI | v0.6.2 | 0.6.3 | Chênh lệch |
|---|---:|---:|---:|
| Điện thoại / arm64-v8a | 182.119.429 | 182.386.497 | +267.068 |
| Điện thoại / armeabi-v7a | 179.143.883 | 179.420.635 | +276.752 |
| Điện thoại / x86_64 | 191.878.810 | 192.149.138 | +270.328 |
| Android 6 / arm64-v8a | 191.344.218 | — | — |
| Android 6 / armeabi-v7a | 179.788.373 | — | — |
| Android 6 / x86_64 | 202.089.205 | — | — |
| TV / arm64-v8a | 181.888.109 | — | — |
| TV / armeabi-v7a | 178.897.215 | — | — |
| TV / x86_64 | 191.657.498 | — | — |

