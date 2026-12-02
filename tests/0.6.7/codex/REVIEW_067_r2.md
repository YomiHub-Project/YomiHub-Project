
# YomiHub 0.6.7 · G4 · Kiểm chứng Phần G, đợt 2

Rà độc lập trên cây làm việc ngày 26/11/2026, HEAD `edf3cc9`. Các lệnh dưới đây chỉ đọc nguồn hoặc kiểm trong bộ nhớ. Kết quả áp dụng diff là kiểm ngữ cảnh.

| Hạng mục | Lệnh hoặc phép kiểm đã thực hiện | Kết quả |
|---|---|---|
| Phạm vi G1 | `git -c core.safecrlf=false diff --name-only 065d314 -- overlay` và `git ls-files --others --exclude-standard -- overlay` | 80 tệp theo dõi đã đổi, gồm 66 locale; 7 tệp overlay chưa theo dõi. Khớp báo cáo G1. |
| Vị trí G1 | PowerShell đếm dòng trực tiếp từ tệp được dẫn và yêu cầu dòng tham chiếu có nội dung | 40/40 lượt, 39 vị trí duy nhất. Đã chỉnh một tham chiếu từ dòng trống sang chữ ký tại `overlay/lib/services/fetch_item_sources.dart:85` rồi chạy lại. Đã đối chiếu trực tiếp nhóm tìm kiếm, mạch ngắt ảnh, đổi tên kho và đọc ảnh cục bộ. |
| Bản vá G1 | `git -c core.safecrlf=false apply --check -- <tệp diff>` | 5/5 mã thoát 0. Kiểm cả 5 diff G1 cùng lúc cũng trả 0. |
| Vị trí và bản vá G2 | Cùng phép kiểm tham chiếu PowerShell; `git apply --check` và `git apply --stat` | 134/134 vị trí có nội dung. Diff trả mã 0, 66 tệp, thêm 132 và bỏ 132 dòng. |
| JSON G2 | Node.js tái dựng các hunk trong bộ nhớ và chạy `JSON.parse` trên JSON gốc và đề xuất | 66/66 tệp, 132/132 giá trị mới hợp lệ; thứ tự khóa và các giá trị khác giữ nguyên. Mỗi biến theo đúng tập và xuất hiện một lần; 66/66 mẫu dài có `+{p3}`. |
| Đọc mẫu bản dịch | Xem các cặp khóa mới trong `patches_067_r2/G2_repo_refresh_i18n.diff` | Đã đọc mẫu `ja`, `ko`, `th`, `zh`, `zh_Hant`, `en`, `vi`, `ar`, `fa`, `he`. Đơn vị đếm tiếng Nhật và Trung đứng ngay sau số lỗi; mẫu dài giữ ngữ cảnh số kho còn lại. Kiểm hiển thị RTL vẫn cần ứng dụng thật. |
| Kiểm tương thích giữa các diff | `git -c core.safecrlf=false apply --check -- <cả 6 diff>` | Mã thoát 0, gồm hai diff G1 cùng chạm trình tải ảnh và diff 66 locale G2. Các diff được giữ ở dạng đề xuất. |


## Bản nháp CI và phần còn lại

- Dùng Node.js và `js-yaml` đọc `audit/audit-0.6.7/codex/ci/android-build.yml`. Kết quả có một trigger `workflow_dispatch`, quyền `contents: read`, môi trường ký riêng, hai biến thể `mobile` và `tv`, và 10 bước. Cả 10 giá trị biến `YH_*` của bước ký đều là tham chiếu `secrets.*` cùng tên. Phạm vi upload chỉ gồm các mẫu tệp APK và SHA-256.
- Kiểm bằng `git ls-tree HEAD -- <tệp>` thấy nền mặc định có Android settings, lockfile, Rust manifest và AAR torrent. Overlay cung cấp lockfile, MES và OpenVPN AAR. `Test-Path` xác nhận SDK local có đúng thư mục `android-37.0` và NDK `28.2.13676358`. Ba offset ABI ở workflow khớp `scripts/build/build_067_android.ps1:96`, `scripts/build/build_067_android.ps1:97` và `scripts/build/build_067_android.ps1:99`.
- Đối chiếu `CI_PLAN_068.md`: 42/42 vị trí tệp:dòng có nội dung. Kế hoạch ghi phạm vi engine vá, Android 6 và Windows MES/JRE, điều kiện ký và xác minh artifact. Mốc 45–90 phút là ước lượng. Bản nháp yêu cầu phiên bản 0.6.8 và build number lớn hơn 61; thử tương thích AGP/SDK trên runner sạch vẫn là hạng mục nghiệm thu.
- Đã thử `bash --noprofile --norc -n` trên từng khối Bash. MSYS bị Windows sandbox chặn tại `NtCreateDirectoryObject` với mã `0xC0000022`. Phép thử này chưa xác nhận bằng Bash thật.


- Chạy kiểm cú pháp độc lập bằng Tree-sitter Bash thông qua Node.js và Python `ast.parse` qua stdin. Cả 5/5 khối Bash có cây cú pháp không báo lỗi, và 3/3 heredoc Python parse thành công. Kiểm cú pháp không chứng minh các dependency tải được, APK ký được hoặc workflow chạy được trên GitHub.

## Kiểm dữ liệu và giới hạn kết quả

PowerShell quét 12 tệp gồm các báo cáo đợt 2, YAML, sáu diff và nhật ký tiến độ. Bộ dò kiểm tiền tố token, khóa riêng, Bearer/JWT, URL kèm thông tin xác thực, query nhạy cảm, gán giá trị nhạy cảm và tên hiển thị cũ bị cấm. Kết quả 0 cảnh báo. Phép quét chỉ báo vị trí và loại nếu có, không xuất giá trị khớp.

Đợt này hoàn tất kiểm chứng tĩnh. Chưa chạy build, workflow, ứng dụng hoặc thiết bị; các kịch bản G1, hiển thị RTL G2 và sản phẩm chạy trên runner G3 vẫn chờ kiểm chứng thực tế.


## Kiểm lại trên cây đang được cập nhật

Ở HEAD `edf3cc9`, cây làm việc đã đổi sau lượt kiểm đầu. `git apply --reverse --check` trả mã 0 cho G1_01, G1_03, G1_04 và G2, xác nhận nội dung các diff này đã hiện diện. G1_02 trả mã 1 theo cả hai chiều; đọc `overlay/lib/yomihub/extensions/builtin_extensions.dart:494`, `overlay/lib/yomihub/extensions/builtin_extensions.dart:498`, `overlay/lib/yomihub/extensions/builtin_extensions.dart:508`, `overlay/lib/yomihub/extensions/builtin_extensions.dart:514` và `overlay/lib/yomihub/extensions/builtin_extensions.dart:536` cho thấy logic đổi tên và khóa di trú mới đã hiện diện dưới dạng tương đương.

Diff G1_05 đã được cập nhật theo cây làm việc. `git -c core.safecrlf=false apply --check -- <G1_05>` trả mã 0. `git apply --stat` báo 2 tệp, 75 dòng thêm và 41 dòng bỏ. Diff vẫn là đề xuất. Quét lại 13 tệp đợt 2, gồm cả dấu hoàn tất, trả 0 cảnh báo.

