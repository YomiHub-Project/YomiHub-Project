# YomiHub 0.6.7 · B2 · GitHub Issues đang mở

**Kết quả đối chiếu ngày 26/11/2026 (UTC+7)**. Truy vấn GitHub Search Issues với bộ lọc `repo:YomiHub-Project/YomiHub-Project is:issue is:open` trả về **1 kết quả, Issue #2**. Hai lần gọi REST API công khai lúc 21:23:48 và 21:24:55 đều dừng ở bước phân giải DNS của máy (curl 6, mã HTTP 000). Kết quả dưới đây dựa vào truy vấn GitHub Search, nên chưa xác minh được danh sách từ phản hồi REST vô danh.

- [API REST công khai](https://api.github.com/repos/YomiHub-Project/YomiHub-Project/issues?state=open&per_page=100)
- [Danh sách Issue mở](https://github.com/YomiHub-Project/YomiHub-Project/issues?q=is%3Aissue+is%3Aopen)

## #2 · Báo lỗi tiện ích: AVSub lỗi trên YomiHub nhưng chạy trên app khác (đã vá ở Extension Repo 504a9cf0) + kết quả kiểm 29 nguồn YomiHub

**Mức Trung bình cho phần việc ứng dụng còn mở.** Theo Issue, mã AVSub riêng của YomiHub đọc giao diện cũ của nguồn nên không lấy được danh sách, trong khi bản cho ứng dụng khác vẫn phát được. Bản vá ở kho tiện ích đổi sang bản nguồn dùng chung và giữ ID `920260010` để thiết bị nhận cập nhật. Issue ghi đã tải lại danh sách bằng tiện ích 0.6.7 trên Note9 và thấy bộ giải mã chạy, với phần hiển thị khung hình chưa có bằng chứng ảnh. Số liệu do Issue báo cáo: bài thử mô phỏng 15/29 nguồn YomiHub riêng và 92/94 nguồn Mangayomi/YomiHub; TruyenQQ và HiHiPhim có lỗi lần đầu rồi qua ở lần thử lại. Phần B2 chưa tái kiểm thử các số liệu này.

**Đối chiếu log/sheet.** Không tìm thấy AVSub hoặc chuỗi thống kê 7 kho thành công/1 kho lỗi trong `audit/audit-0.6.7/input/logs_17.txt`. Dòng 1105 có cảnh báo kết nối/DNS của một kho khác, chỉ liên quan đến nhóm chẩn đoán kho. Issue #2 tương ứng với Feature Check #5–7, #9 và #32 về đồng bộ, tương thích, tải tiện ích và nhật ký lỗi (`audit/audit-0.6.7/input/Project_YomiHub_masked.txt:8`, `audit/audit-0.6.7/input/Project_YomiHub_masked.txt:9`, `audit/audit-0.6.7/input/Project_YomiHub_masked.txt:10`, `audit/audit-0.6.7/input/Project_YomiHub_masked.txt:12`, `audit/audit-0.6.7/input/Project_YomiHub_masked.txt:35`).

| Việc còn lại | Bằng chứng mã nguồn | Đề xuất |
|---|---|---|
| Kiểm lại cập nhật AVSub đã cài | `overlay/lib/yomihub/extensions/builtin_extensions.dart:86` | Xác minh cùng ID nhận phiên bản mới từ kho; kiểm lấy danh sách, mở chi tiết và phát trên một bản Android và một bản Windows. Theo dõi việc vá parser ở kho tiện ích. |
| Thêm định danh nguồn và phiên bản vào nhật ký lỗi | `overlay/lib/services/isolate_service.dart:250` đã ghi tên, ngôn ngữ, engine, thông tin kho và thao tác. `overlay/lib/models/source.dart:51` có phiên bản đã cài; `overlay/lib/models/source.dart:53` có phiên bản mới nhất. | Ghi ID nguồn và phiên bản đang thực thi ở chỗ tạo thông điệp; giữ định danh kho đã làm sạch, bỏ URL có thông tin đăng nhập, query hoặc fragment. |
| Làm mới tên kho theo metadata | `overlay/lib/yomihub/extensions/builtin_extensions.dart:393` còn tên mặc định cũ; `overlay/lib/yomihub/extensions/builtin_extensions.dart:465` giữ tên qua migration. `overlay/lib/services/extension_store_service.dart:207` đọc tên từ `repo.json` ở nhánh thường; nhánh chuyển hướng có thể trả sớm tại `overlay/lib/services/extension_store_service.dart:205`. | Giữ metadata khi chuyển hướng chỉ mục; cập nhật tên cho đúng kho trên cấu hình đã lưu và giữ thứ tự/trạng thái ẩn. Dùng tên đã lưu nếu endpoint metadata tạm lỗi. |
| Chỉ rõ kho lỗi khi bấm kiểm tra cập nhật | `overlay/lib/modules/browse/browse_screen.dart:231` chỉ hiện tổng. `overlay/lib/services/fetch_item_sources.dart:38` có điều kiện bỏ ghi trùng; `overlay/lib/services/fetch_item_sources.dart:40` ghi host và kiểu ngoại lệ cho nhánh còn lại. | Giữ tổng số, lưu thêm tên/định danh kho với lý do đã chuẩn hóa như DNS, timeout, HTTP status nếu có. Kiểm tình huống một kho lỗi giữa nhiều kho thành công và nhiều kho chia sẻ cùng host. |

- [Issue #2](https://github.com/YomiHub-Project/YomiHub-Project/issues/2)
- [Bản vá AVSub được Issue dẫn](https://github.com/YomiHub-Project/YomiHub-Extension-Repo/commit/504a9cf0)
