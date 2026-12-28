# Tính năng & giới hạn của công cụ / ứng dụng dùng trong dự án

Tra nhanh "công cụ này làm được gì, bấm ở đâu, không làm được gì". Cách dùng chi tiết từng lệnh: 06; điều phối tác nhân: 09; mẹo phiên: 08. Cập nhật khi gặp tính năng/giới hạn mới (lần đầu viết 15/12/2026, 0.7.3).

## 1. Claude (phiên chat liên kết máy KIRITOKMN_LAP qua Claude Desktop)
| Tính năng | Làm được | Giới hạn / lưu ý |
|---|---|---|
| `device_bash` (VM Linux, thư mục gắn `$HOME/mnt/<tên>`) | Đọc/sửa tệp, grep, python, tạo job | 180 s/lệnh; quét đệ quy lớn quá chậm → job PowerShell; xoá tệp cần `device_request_delete_permission` |
| Runner job Windows (`jobs/pending`, `jobs/pending_fast`) | Mọi lệnh Windows: flutter, adb, git push, Start-Process, Get-Clipboard, chụp màn hình | Log UTF-16LE; tuần tự trong mỗi hàng |
| Computer use – chế độ nền (`computer_app_*`) | Chụp từng cửa sổ, bấm nút/ô chọn trong hộp thoại cổ điển (Setup.exe, Thông báo) | Không gõ được vào ô chat Electron (Antigravity, Copilot), không bấm vùng Flutter không có trong cây AX, không cuộn nền |
| Computer use – toàn màn hình | Gõ/dán, phím tắt, bấm thanh tác vụ, mở menu | Phải `computer_request_full_control`; mất sau khi worker khởi động lại; trình duyệt chỉ "xem" |
| Clipboard (`computer_write/read_clipboard`) | Dán brief dài vào Antigravity/Copilot; đọc câu trả lời đã Copy | Cần cờ clipboardWrite/Read khi xin quyền; tính là toàn màn hình |
| Lịch nhắc (`send_later`, `create_trigger`) | Nhắc tiến độ 1 giờ vào chính phiên | Lời nhắc gắn phiên; xoá bằng `delete_trigger` khi xong việc |
| Projects | Lưu tiến độ ngắn `claude/YomiHub <ver> progress.md` | Không thay cho PROGRESS trên máy |

## 2. Google Antigravity (ứng dụng, không phải IDE)
- `/swarm <brief>`: gõ "/swarm" → bấm gợi ý → End → Ctrl+V → gửi; tự chia worker (`@group-*`, `@verifier`, `@monitor`), có Swarm Board.
- Menu chọn mô hình (dưới ô chat) › **View Usage**: hạn mức Gemini 5 giờ + tuần, Claude/GPT 5 giờ + tuần, có giờ mở lại. Hết → banner "Insufficient AI Credits" (không bấm Purchase).
- Tin gửi khi đang chạy → "Queued Messages – Waiting on N subagent" → nút **Send now** (mũi tên) để chạy ngay.
- Mạnh: điều tra mã thư viện, i18n hàng loạt, thiết kế web, kịch bản AVD. Yếu: tự đánh "PASS" ảnh sai nhãn, điền dữ liệu mẫu giả (SHA, dung lượng).

## 3. GitHub Copilot (ứng dụng `D:\Programs\GitHub Copilot\github.exe`)
- Phiên chính ("YomiHub 0.7.3") + panel phải là phiên con/worktree; phiên con có thể bị chặn "trust repository" và không thấy `audit/`.
- Chế độ Interactive có thể chỉ đọc → giao "trả kết quả trong chat" (khối md/diff); dưới câu trả lời có **Copy response** (biểu tượng thứ 2), Info (credits, context).
- Rà mã/tài liệu nhanh (5–10 phút/lượt), bắt lỗi câu chữ phóng đại; trước đây có lúc hết "Monthly AI credits".

## 4. ChatGPT Desktop – Codex
- Không có lệnh `/swarm` thật nhưng vẫn tự chia subagent khi tin bắt đầu bằng "/swarm"; hết hạn mức "You're out of Codex and Work usage" sau ~3–25 phút.

## 5. Thiết bị & công cụ kiểm thử
- Note 9 (SM-N960N, Android 10, màn vỡ): `scripts/test/note9_ui_<ver>.ps1` (chạm theo nhãn uiautomator, cổng foreground), máy KHÔNG đặt khoá màn hình (chủ dự án nhắc lại 24/12 và 28/12/2026): tự bật bằng `input keyevent 224`, rồi vuốt ở GIỮA màn `input swipe 720 1900 720 500 250` (xem 05, mục 2). Không vuốt từ góc dưới: đó là phím tắt gọi và máy ảnh của màn chờ Samsung, từng mở nhầm màn quay số khẩn cấp và bị tưởng là có khoá. Muốn chắc: `dumpsys trust` ghi `deviceLocked=0` là không khoá.
- AVD: `OOS_Android6_API23` (android6 x86_64), `YomiHub_TV_API34` (TV armeabi-v7a, thanh bên không có trong cây AX → D-pad/tọa độ), tắt bằng `adb -s emulator-XXXX emu kill`.
- Tizen Studio 6.1 (`tizen.bat package -s yomihub`, `sdb`), Samsung UA55MU6500 cần Developer mode + DUID trong chứng chỉ.
- Windows Setup.exe tự viết: không có chế độ im lặng, hộp "thành công" riêng.

## 6. Ứng dụng khác được cấp quyền
- GitHub Desktop (xem trạng thái repo), Cốc Cốc (chỉ xem qua computer use), PowerShell/cmd/VS Code/Android Studio/File Explorer (chỉ bấm – không gõ), Cài đặt Windows (đầy đủ).
