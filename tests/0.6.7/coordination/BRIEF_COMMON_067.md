# YomiHub 0.6.7 — Quy tắc chung cho mọi tác nhân (Claude điều phối thay mặt Kiệt, 26/11/2026 21:25)

Chủ dự án (Kiệt) chốt phạm vi 0.6.7 (26/11/2026 21:15):
1. **Ưu tiên số 1: bản cho Samsung TV chạy Tizen OS** (từ đời TV 2018), cùng giới hạn như "YumiHub Android TV": bỏ Comic, Novel, Google Play Books, Booru.
2. Sửa các lỗi trong nhật ký (`audit/audit-0.6.7/input/logs_17.txt`, bản 0.6.4 → 0.6.6) và các Issue mở trên GitHub `YomiHub-Project/YomiHub-Project`.
3. Các mục còn lại của sheet Feature Check / YomiHub Update: làm phần nào nhanh được, phần còn lại ghi thành lộ trình 0.6.8+.
4. Windows: chỉ Windows 10/11 (x64, ARM64 nếu dựng được) – `.appxbundle`, `Setup.exe`, portable `.zip`. Không làm Windows 7.
5. Android 6.0+, APK riêng "YumiHub Android TV". Build bằng cả dây chuyền trên máy (D:\yh) và GitHub Actions.

## Chia phần
- **Phần A – Claude**: DUY NHẤT người sửa `overlay/`, dựng, cài, kiểm thử thiết bị, phát hành GitHub.
- **Phần B – ChatGPT Codex**: phân tích log + Issues GitHub + bảng Feature Check → báo cáo `tệp:dòng` + bản vá diff (`audit/audit-0.6.7/codex/`).
- **Phần D – Google Antigravity**: nghiên cứu + bản mẫu Tizen, kiểm kho tiện ích, kế hoạch kiểm thử (`audit/audit-0.6.7/antigravity/`).

## Quy tắc cứng
1. KHÔNG triển khai toàn bộ yêu cầu 0.6.7 nếu chủ dự án đã dán vào phiên của bạn — chỉ làm phần được giao.
2. KHÔNG sửa `overlay/`, `docs/`, `README.md`, `TECHNICAL_UPDATE_NOTES.md`, `A.I Brain - Second Brain/` gốc. Bản vá = unified diff `a/overlay/...` trong thư mục của bạn, kèm kết quả `git apply --check`.
3. KHÔNG chạy `flutter`/`dart`/`gradle` trong `D:\yh` (Claude đang dùng), KHÔNG `git commit/push` repo chính, KHÔNG `ls -R`/`Get-ChildItem -Recurse` trên `D:\A.I Project`, `D:\yh`, `src/` (từng làm nghẽn ổ đĩa 1,5 giờ). Tìm mã bằng `git grep` trong `YomiHub-Project`.
4. KHÔNG mở/chép `secrets/`, `keystore-password.txt`, `*.jks`, `input/*.xlsx` gốc; không ghi mật khẩu/token/API key vào bất kỳ tệp nào. Không đăng nhập, không giải CAPTCHA, không tạo tài khoản, không mua credits/Upgrade.
5. Không xoá tệp (chuyển vào `_to_delete/`). Không ghi "ĐẠT" khi không có bằng chứng thật (log/ảnh do bạn tạo, đúng màn, đúng bản dựng). Không bịa số liệu (SHA, dung lượng, số tiện ích) – mọi con số phải đo được.
6. Tiến độ: ghi `NOTES_067.md` trong thư mục của bạn sau MỖI bước (ít nhất 5 phút/lần); xong đợt tạo `DONE_067_rN.txt`. Viết tiếng Việt, mỗi phát hiện có `tệp:dòng`.
7. Đọc trước: `A.I Brain - Second Brain/` 01, 04, 07; mục 0.6.6 và hotfix 0.6.6+60 trong `TECHNICAL_UPDATE_NOTES.md` (dòng 3999–4071).
