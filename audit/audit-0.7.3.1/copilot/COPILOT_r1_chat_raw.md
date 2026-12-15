# Copilot r1 0.7.3.1 (Copy response) 

## C1 — Rà mã 0.7.3.1

| Tệp:dòng | Mức | Vấn đề | Đề xuất |
|---|---|---|---|
| `scripts/packaging/make_appxbundle_0731.ps1:32–72`; `scripts/media/make_icons_0731.py:199–205` | Vừa | Script Appx tự tạo lại ảnh phủ 100% cạnh ngắn, không dùng bộ ảnh đã tạo theo tỷ lệ 76–96%. Vì vậy ảnh trong gói có thể khác bộ asset theo bảng kích thước. | Sao chép các asset Appx đã sinh thay vì dựng lại. |
| `scripts/build/tizen_pack_0731.ps1:8,15–26` | Vừa | Không kiểm tra mã thoát của kiểm tra ES5 hoặc lệnh đóng gói; thiếu WGT chỉ in thông báo rồi tiếp tục. Dòng `### EXIT 0` không chứng minh thành công. | Kiểm tra `$LASTEXITCODE`; `throw` nếu kiểm tra, đóng gói hoặc tạo WGT thất bại. |
| `scripts/release/release_0731.ps1:27–34` | Vừa | Nếu WGT được thay bằng tệp khác nhưng bảng SHA đã có tên WGT, mã không cập nhật hash. | Tính lại và thay dòng hash WGT sau mọi lần sao chép. |
| `scripts/release/release_0731.ps1:74–80,114–119` | Vừa | Tệp Release cùng tên và cùng kích thước được bỏ qua; kiểm tra cuối cũng chỉ so kích thước. Nội dung khác nhưng cùng kích thước có thể lọt. | So SHA-256 với asset tải về hoặc digest đáng tin cậy trước khi bỏ qua và xác nhận. |
| `overlay/lib/modules/main_view/main_screen.dart:1597–1616` | Thấp | Khi `/updates` bị ẩn nhưng nhóm còn Thông báo và Lịch sử, huy hiệu vẫn cộng cập nhật chưa đọc. | Chỉ cộng cập nhật nếu `/updates` hiển thị. |
| `overlay/lib/yomihub/browse/source_overview.dart:108–127,143–146,219–229`; `manga_home_screen.dart:455–467` | Thấp | Sau khi vào bố cục cũ bật/tắt ép Short rồi quay lại, màn tổng quan không chủ động làm mới chip. Filter cũng được lưu `late final`, không tính lại khi Source đổi. **Chưa kiểm runtime**; trường hợp filter cần tiện ích tương ứng để tái hiện. | Làm mới trạng thái khi trở về và tính lại filter khi nguồn thay đổi. |
| `overlay/lib/yomihub/library/library_hub.dart:139–146` | Thấp | Nếu dữ liệu cài đặt đã khôi phục/chỉnh tay chứa `/notifications` trong danh sách ẩn, nhánh không có nhóm vẫn chèn chuông. Chưa thấy cách tạo trạng thái này qua UI thông thường. | Kiểm tra `_hidden(kNoticesNav, hidden)` trước khi chèn chuông riêng. |
| `scripts/build/build_0731.ps1:10,296` | Thấp | Comment còn ghi build `52` và nhầm `0.7.3.1` là build-name ba thành phần; lệnh thực tế dùng `0.7.3+10068` tại dòng 244–251, 297. | Sửa comment cho khớp lệnh; giữ tên test `yh_073_*`. |

`Runner.rc` và `pubspec.yaml` khai báo lần lượt chuỗi Windows `0.7.3.1+10068` và `0.7.3+10068` như brief. Các nhận định trên là rà tĩnh, không phải kết quả chạy ứng dụng hay kiểm thử.

## C2 — README và changelog

| Tệp:dòng | Mức | Vấn đề | Đề xuất |
|---|---|---|---|
| `release/YomiHub-0.7.3.1-changelog.md:7,18`; `release/README_0731.md:49` | Thấp | Mô tả như luôn có đủ ba tab. Nhóm chỉ hình thành khi còn ít nhất hai thành viên; TV và giao diện Cũ không dùng nhóm (`library_hub.dart:76–95`). | VI: “Trong giao diện Mới, Thông báo được gộp vào Hoạt động khi còn ít nhất hai mục hiển thị.” EN: “In Modern layout, Notifications joins Activity when at least two members are visible.” |
| `release/YomiHub-0.7.3.1-changelog.md:8,19`; `release/README_0731.md:50` | Thấp | Nút Cài đặt và mở trình duyệt chỉ hiện cho nguồn không cục bộ; trình duyệt là màn hình tích hợp (`source_overview.dart:129–139,186–199`). | VI: “Với nguồn không cục bộ: Cài đặt và mở trang nguồn trong trình duyệt tích hợp; Short hiện khi nguồn được nhận diện là hỗ trợ.” EN: “For non-local sources: Settings and the built-in browser; Short appears when support is detected.” |
| `release/README_0731.md:48` | Thấp | “Mọi icon” từ hai ảnh gốc quá rộng: biểu tượng đơn sắc Android lấy thêm từ `icon-glyph.png` nếu có (`make_icons_0731.py:79–80,152–153`). | VI: “Các biến thể logo chính dùng hai ảnh gốc; biểu tượng đơn sắc Android dùng `icon-glyph.png` nếu có.” EN: “Main logo variants use the two original images; Android’s monochrome icon uses `icon-glyph.png` when available.” |

**Giới hạn:** Chưa xác minh nguồn ảnh đầu vào của lần dựng phát hành hay chạy kiểm thử; mã và tài liệu có thể thay đổi đồng thời. Không sửa tệp, build, test, commit hoặc push.

DONE C1 C2