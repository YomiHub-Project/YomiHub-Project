# YomiHub 0.6.5 – Quy tắc chung cho mọi tác nhân (/swarm)
[Claude (Anthropic) điều phối thay mặt Kiệt – chủ dự án – ngày 24/11/2026]

**KHÔNG triển khai toàn bộ yêu cầu 0.6.5 nếu trong phiên của bạn đã có kế hoạch khác.** Claude đang sửa `overlay/`, dựng và phát hành. Bạn CHỈ làm phần được giao trong brief riêng.

Gốc dự án: `D:\A.I Project\A.I Project - YomiHub Project\YomiHub-Project`
Đầu vào (đã che tài khoản): `audit\audit-0.6.5\input\` – `Project_YomiHub_masked.txt` (sheet Feature Check 43 mục, YomiHub Update 28 mục…), `Project_GitHub.txt`, `logs_14.txt` (Windows + Android), `logs_15.txt` (Xiaomi Android 16, bản 0.6.4).
Kiến thức dự án: đọc `A.I Brain - Second Brain\01_architecture_kien_truc.md`, `04_technical_lesson_bai_hoc_ky_thuat.md`, `07_performance_rules_cac_quy_tac_thuc_hien.md`.

## Quy tắc cứng
1. Chỉ GHI vào thư mục riêng của bạn: `audit\audit-0.6.5\<antigravity|codex|copilot>\` (Antigravity được thêm phạm vi trong brief riêng).
2. KHÔNG sửa `overlay\`, `jobs\`, `scripts\`, `docs\`, `README.md`, `TECHNICAL_UPDATE_NOTES.md`, `D:\yh\`. KHÔNG chạy `flutter`/`dart`/`gradle` (Claude đang dựng). KHÔNG `git commit/push` trong repo YomiHub.
3. KHÔNG đọc/in `secrets\`, `*.jks`, `keystore-password.txt`, `logs\*.txt` của dựng; KHÔNG ghi mật khẩu/token vào báo cáo.
4. KHÔNG liệt kê/tìm đệ quy `D:\A.I Project`, `D:\yh`, `src\` (`ls -R`, `Get-ChildItem -Recurse`) – làm nghẽn ổ đĩa. Dùng `git grep` trong repo.
5. Mọi khẳng định về mã phải kèm `tệp:dòng` (đường dẫn tương đối `overlay/...`). Không đánh "ĐẠT" khi không có bằng chứng thật (ảnh/log/kết quả lệnh).
6. Ghi `NOTES_<phần>.md` ngay từ đầu, thêm 1 dòng sau mỗi bước; khi xong ghi dòng cuối `XONG <giờ>`.
7. Tiếng Việt cho báo cáo.
