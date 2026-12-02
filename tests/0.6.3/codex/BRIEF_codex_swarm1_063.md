# BRIEF – ChatGPT Codex /swarm 1 – YomiHub 0.6.3
[Claude (Anthropic) điều phối thay mặt chủ dự án Kiệt – 20/11/2026 13:20]

Gốc dự án: `D:\A.I Project\A.I Project - YomiHub Project\YomiHub-Project` (gọi tắt là ROOT).
Trước khi làm, đọc: `A.I Brain - Second Brain\00_README_READ_FIRST_DOC_TRUOC.md`, `07_performance_rules...md`, `AGENTS.md`, `audit\audit-0.6.3\notes\PROGRESS_063.md`.

## QUY TẮC CỨNG (vi phạm = hủy kết quả)
1. Chỉ GHI vào `ROOT\audit\audit-0.6.3\codex\` (tạo nếu chưa có). KHÔNG sửa `overlay\`, `scripts\`, `jobs\`, `docs\`, `src\`, `D:\yh\`, `TECHNICAL_UPDATE_NOTES.md`, `README.md`.
2. Git chỉ dùng lệnh ĐỌC: `git log`, `git diff`, `git show`, `git status`. KHÔNG commit, push, checkout, stash, reset.
3. KHÔNG chạy `flutter`, `dart`, `gradle` hay script dựng: bản dựng 0.6.3 đang chạy trên máy này.
4. KHÔNG mở `jobs\done\*.log`, `secrets\`, `logs\`, `*.jks`, `keystore-password.txt`, `audit\audit-0.6.3\input\*.xlsx` (có thông tin đăng nhập và secret). KHÔNG chép mật khẩu, token, Client ID/Secret vào bất kỳ tệp nào.
5. KHÔNG liệt kê đệ quy `D:\A.I Project`, `D:\yh`, `src\` (`ls -R`, `Get-ChildItem -Recurse`, `dir /s`) vì làm nghẽn ổ đĩa. Chỉ đọc theo đường dẫn cụ thể và giới hạn trong `overlay\lib`, `overlay\test`.
6. Mỗi tác tử ghi `codex\NOTES_<tên>.md` ngay từ đầu, thêm 1 dòng sau mỗi bước (giờ + việc), và kết thúc bằng dòng `XONG HH:MM`.
7. Viết tiếng Việt có dấu. Mọi khẳng định phải kèm `tệp:dòng` hoặc lệnh đã chạy.

## Phạm vi so sánh
Mã 0.6.3 = `overlay\` hiện tại (so với tag `v0.6.2`): `git diff v0.6.2 -- overlay`.

## @code_reviewer → `codex\REVIEW_CODE_063.md`
Rà lỗi logic, crash và rò tài nguyên trong các tệp đổi ở 0.6.3. Ưu tiên theo thứ tự:
- `overlay\lib\yomihub\bookshelf\*.dart` và `bookshelf\ui\*.dart`: trùng tập, ISBN, CSV nhập/xuất, null, setState sau dispose.
- `overlay\lib\yomihub\vpn\auto_tor.dart`, `overlay\lib\services\http\m_client.dart` (YomiAutoTorClient: thử lại 1 lần, không lặp vô hạn, stream body đã tiêu thụ), `vpn_service.dart`, `tor_fallback.dart`.
- `overlay\android\...\YomiVpn.kt` (YomiAutoTorSelector: an toàn luồng, khi Tor tắt).
- Phần sửa bộ lọc Thể Loại TriState và tự sửa bộ lọc đã lưu (tìm theo `git diff v0.6.2 -- overlay | grep -n -i tristate`).
- LNReader isolate nhận trạng thái VPN; trang Cập nhật nạp bất đồng bộ.

Mỗi phát hiện ghi: mức (Nghiêm trọng / Trung bình / Nhẹ), `tệp:dòng`, mô tả, cách tái hiện, gợi ý sửa (đoạn mã ngắn). Không bịa: nếu không chắc thì ghi "Cần kiểm".

## @notes_writer → `codex\TUN_063_DRAFT.md`
Bản nháp mục "20/11/2026 — YomiHub 0.6.3" cho `TECHNICAL_UPDATE_NOTES.md`, theo mẫu mục "19/11/2026 — YomiHub 0.6.1" và mục 0.6.2 có sẵn trong tệp đó (chỉ đọc). Nội dung gồm:
1. Bảng **Feature Check 43 mục** và **YomiHub Update 14 mục**: STT, yêu cầu tóm tắt, trạng thái (Đã làm / Một phần / Chưa / Không áp dụng), bằng chứng (`tệp:dòng`, test, ảnh trong `audit\audit-0.6.3\evidence\`). Dùng `audit\audit-0.6.3\antigravity\FEATURE_CHECK_063.md` và `LOG_COVERAGE_063.md` làm nguồn, rồi kiểm lại bằng grep.
2. Lỗi phát hiện và đã sửa (theo log 12 và theo kiểm thử Xiaomi).
3. Số dòng thay đổi: `git diff --stat v0.6.2 -- overlay` (tổng và top 15 tệp).
4. Công cụ đã dùng; kết quả test (lấy từ `audit\audit-0.6.3\release\main_build_status_063.txt` và tên các test `overlay\test\yh_063_*`).
5. Mục "Còn mở".

## @stats → `codex\STATS_063_VS_062.md`
Thống kê 0.6.3 so với 0.6.2:
- Số tính năng mới, số lỗi đã sửa (liệt kê từng dòng), số tệp mới hoặc đổi, số dòng +/−.
- Số test 0.6.3 mới.
- Số khóa i18n (đếm khóa trong `overlay\assets\yomihub_i18n\*.json` của 0.6.3; với 0.6.2 dùng `git show v0.6.2:overlay/assets/yomihub_i18n/en.json`).
- Số liên kết "Dự án GitHub".
- Kích thước APK: `output\0.6.2\*` so với `output\0.6.3\*` (chỉ đọc kích thước tệp).
Trình bày thành bảng ngắn gọn.

## @reviewer → `codex\REVIEW_SWARM1_CODEX.md`
Kiểm 3 báo cáo trên:
- Mỗi `tệp:dòng` có tồn tại không.
- Có chuỗi nào giống secret không (grep `GOCSPX|password|token=[DA-AN]
- Có tệp nào bị ghi ngoài `codex\` không (`git status --short`).

Chấm ĐẠT hoặc KHÔNG ĐẠT theo từng báo cáo, kèm lý do.

## Tiêu chí ĐẠT (đo được)
- Có đủ 4 tệp kết quả + 4 tệp NOTES, mỗi NOTES kết thúc bằng `XONG`.
- REVIEW_CODE có ít nhất 8 mục đã kiểm (kể cả mục kết luận "không lỗi" kèm lý do).
- TUN_063_DRAFT có đủ 43 + 14 dòng trạng thái.
- `git status --short` chỉ cho thấy tệp mới trong `audit\audit-0.6.3\codex\`.
