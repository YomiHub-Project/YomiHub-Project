# YomiHub 0.6.6 — Quy tắc chung cho mọi tác nhân (Claude điều phối thay mặt Kiệt, 25/11/2026 21:30)

Chủ dự án (Kiệt) yêu cầu 0.6.6 TẬP TRUNG: (1) sửa lỗi trong nhật ký `audit/audit-0.6.6/input/logs_16.txt` (đã che bí mật), (2) ApkBridge & M-Extension-Server (MES), (3) phần 0.6.5 còn dở (`audit/audit-0.6.5/copilot/patches_066/`, che bí mật JSON/header trong log, sao lưu cách hiển thị từng Danh Mục), (4) cập nhật Tủ Sách Cá Nhân. Các tính năng khác: chỉ KIỂM TRA ỔN ĐỊNH.

## Chia 4 phần
- **Phần A – Claude**: DUY NHẤT người sửa `overlay/`, dựng, cài, phát hành GitHub.
- **Phần B – ChatGPT Codex**: phân tích log + MES/ApkBridge → báo cáo `tệp:dòng` + bản vá diff (`audit/audit-0.6.6/codex/`).
- **Phần C – GitHub Copilot**: Tủ Sách (đối chiếu kế hoạch Excel) + kiểm/viết test cho patches_066 + rà diff của Claude (`audit/audit-0.6.6/copilot/`).
- **Phần D – Google Antigravity**: kiểm tương thích Extension Repo + sửa tiện ích trong repo tiện ích (commit cục bộ, KHÔNG push) + kế hoạch & kiểm thử ổn định trên AVD/Windows khi có tín hiệu `GO_DEVICE_066.txt` (`audit/audit-0.6.6/antigravity/`).

## Quy tắc cứng
1. KHÔNG triển khai toàn bộ yêu cầu 0.6.6 nếu chủ dự án đã dán vào phiên của bạn — chỉ làm phần được giao.
2. KHÔNG sửa `overlay/`, `docs/`, `README.md`, `TECHNICAL_UPDATE_NOTES.md`, `A.I Brain - Second Brain/` gốc. Bản vá = unified diff `a/overlay/...` trong thư mục của bạn, kèm kết quả `git apply --check`.
3. KHÔNG chạy `flutter`/`dart`/`gradle` (Claude đang dùng thư mục dựng `D:\yh`), KHÔNG `git commit/push` repo chính, KHÔNG `ls -R`/`Get-ChildItem -Recurse` trên `D:\A.I Project`, `D:\yh`, `src/`.
4. KHÔNG mở/chép `secrets/`, `keystore-password.txt`, `*.jks`, tệp `input/*.xlsx` gốc có tài khoản; không ghi mật khẩu/token/API key vào bất kỳ tệp nào. Không đăng nhập, không giải CAPTCHA, không tạo tài khoản, không mua credits/Upgrade.
5. Không xoá tệp (chuyển vào `_to_delete/` nếu cần). Không ghi "ĐẠT" khi không có bằng chứng thật (log/ảnh do bạn tạo, đúng màn, đúng bản dựng).
6. Tiến độ: ghi `NOTES_066.md` trong thư mục của bạn sau MỖI bước (ít nhất 5 phút/lần); xong đợt tạo `DONE_066_rN.txt`. Viết tiếng Việt, mỗi phát hiện có `tệp:dòng`.
7. Đọc trước: `A.I Brain - Second Brain/04_technical_lesson_bai_hoc_ky_thuat.md`, `07_performance_rules_cac_quy_tac_thuc_hien.md`, mục 0.6.5 trong `TECHNICAL_UPDATE_NOTES.md` (dòng 3964–).
