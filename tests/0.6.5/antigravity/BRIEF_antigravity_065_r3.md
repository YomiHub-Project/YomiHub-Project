# Antigravity — YomiHub 0.6.5, đợt 3 (giao lúc 00:50 25/11/2026)
Cảm ơn: i18n_new (65×28) và i18n_new2 (65×8) đã đạt, Claude sẽ gộp.

## Việc
1. **Bản tiếng Anh của docs**: đọc 4 trang VI mà Codex soạn trong `audit/audit-0.6.5/release/docs_065/` (khi có `codex/DONE_r3.txt`, hoặc dùng bản hiện có nếu Codex chưa xong thì làm sau cùng) → viết bản EN tương ứng (`*_en.md`/`*_en.html` theo đúng cấu trúc Codex dùng), giữ nguyên link, mã, tên tính năng.
2. **Kế hoạch kiểm thử thiết bị** `antigravity/DEVICE_TEST_PLAN_065.md`: Note 9 (Android 10, APK arm64), AVD Android 6.0 (APK android6), AVD Android TV (APK TV, phải KHÔNG có Comic/Novel/Google Play Books/Booru), Windows 10/11 x64 (Setup.exe, .appxbundle, portable). Mỗi mục: bước làm, kết quả mong đợi, tên ảnh/video cần chụp (`evidence/<nền tảng>/<mã>.png|mp4`). Bao gồm các tính năng mới 0.6.5: Tìm ảnh (Google Lens/SauceNAO) trong menu ảnh của trình đọc, nút Sao lưu nhanh ở Thư viện, sao lưu Lịch sử trình duyệt & VPN/DNS, đám mây Google Drive/OneDrive/Dropbox (biểu tượng mới), bộ lọc "Quốc Gia Phát Hành", QR thêm mã vạch EAN/UPC/Code128/Code39/DataMatrix, logo mới, thêm nhiều kho tiện ích một lần (dán nhiều URL), tự chuyển kho cũ kiritokmn1403 → YomiHub-Project, trang Cập nhật không còn Stack Overflow trên Windows, VPN Tor không tự tắt ở lần lỗi đầu.
3. Vai **device_tester** chỉ bắt đầu chạy thiết bị khi có tệp `antigravity/GO_DEVICE.txt` (Claude tạo sau khi dựng xong).

## Quy tắc chung (bắt buộc)
- KHÔNG sửa `overlay/`, `docs/`, `src/`, các thư mục build; chỉ ghi vào thư mục của mình trong `audit/audit-0.6.5/<tác nhân>/` (và `audit/audit-0.6.5/release/docs_065/` nếu được giao).
- KHÔNG đưa mật khẩu, token, Client Secret, keystore, `secrets/`, tài khoản trong sheet vào bất kỳ tệp nào.
- KHÔNG xoá tệp; tệp bỏ đi thì chuyển vào `_to_delete/`.
- KHÔNG ls -R / tìm đệ quy trên `D:\A.I Project`, `D:\yh`, `src\`.
- Không ghi "ĐẠT" nếu chưa có bằng chứng (lệnh đã chạy, dòng code, ảnh).
- **Mỗi 5 phút** ghi tiến độ vào `NOTES_r3.md` (thời gian, đã xong, đang làm, còn lại).
- Khi xong toàn bộ: tạo tệp `DONE_r3.txt` (1 dòng tóm tắt + danh sách tệp kết quả).
- Trả lời và viết bằng tiếng Việt (trừ bản tiếng Anh được yêu cầu).
