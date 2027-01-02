# Mẹo sử dụng phiên làm việc với AI (Claude)

## Bắt đầu / tiếp tục phiên
- Phiên mới: đưa cho Claude tệp log mới + 2 tệp Excel, câu lệnh "kiểm tra phiên trước làm tới đâu và tiếp tục". Claude đọc Second Brain, ghi chú kỹ thuật, `main_build_status`, `jobs/done`, NOTES của Antigravity để dựng lại trạng thái.
- Gắn thư mục máy cho phiên (Add folder): `D:\A.I Project`, `...YomiHub Project`, `yh`, `GitHub`, `Claude outputs`.

## Quyền
- Quyền điều khiển máy (computer use) hết hạn sau ~30 phút không dùng hoặc khi app desktop cập nhật → nói "xin cấp lại đầy đủ quyền" để Claude xin lại (Antigravity, Cốc Cốc, VS Code, Android Studio, File Explorer, YomiHub, clipboard, phím hệ thống). IDE/Explorer chỉ được cấp mức bấm.
- Trình duyệt tích hợp có hồ sơ đăng nhập riêng; trang chặn bot (APKPure) → dùng Cốc Cốc qua computer use. Khi cần đăng nhập: bấm Ctrl+Shift+B để hiện khung trình duyệt rồi tự đăng nhập.
- Đăng công khai: trả lời bằng câu xác nhận rõ (vd. "Phát hành v0.5.9 lên GitHub Release và đẩy Kiritokmn Extension Repo") – câu chung chung có thể bị bộ phân loại an toàn chặn.

## Hạn mức & thời gian
- Nhiều tác nhân song song làm cạn hạn mức nhanh (7 tác nhân hết hạn mức 5 giờ trong ~1 giờ) → tối đa 2–3; giao bớt cho Antigravity.
- Chờ bản dựng/tải lên dài: dùng lịch hẹn tự kiểm tra (send_later) thay vì hỏi liên tục; chủ dự án có thể yêu cầu nhịp (vd. Claude 10 phút, Antigravity 40 giây).
- Lịch hẹn gắn máy: đổi được giờ/tên/bật-tắt, KHÔNG đổi được nội dung lời nhắc từ chat. Tắt lịch khi xong.
- Lệnh chờ dài (sleep) bị ngắt khi chủ dự án nhắn – không hỏng gì, Claude kiểm tra lại trạng thái.
- Ngắt (interrupt) lệnh của Claude cũng dừng tác nhân nền; sau đó cần kiểm tra lại.

## Cách giao việc hiệu quả
- Một tin nhắn = một mục tiêu rõ ("Phát hành…", "Đưa link vào About…", "Tắt nhắc hẹn").
- Muốn thấy quá trình: yêu cầu làm trực tiếp trong chat, mỗi bước 1 câu; mở `PROGRESS_*.md`/`NOTES_*.md` trong VS Code.
- Muốn lưu thường xuyên: bật autosave (3 phút) – nhớ dừng bằng `jobs/STOP_AUTOSAVE`.
- Cuối đợt: yêu cầu "cập nhật kiến thức" → Claude cập nhật ghi chú kỹ thuật + Second Brain + push.

## Bổ sung 19/11/2026
- Chờ bản dựng dài: Claude đặt lịch tự kiểm tra (`send_later`) 25–30 phút/lần và kết thúc lượt chat; chủ dự án có thể bấm chạy lịch sớm (lịch chạy tay vẫn còn giờ cũ → có thể nhận thêm một lần nhắc trùng – chỉ cần kiểm nhanh rồi bỏ qua).
- Quyền computer use hết hạn sau 30 phút không dùng → xin lại (`computer_resolve_access` + `computer_request_access`) trước khi gửi /swarm tiếp; nếu chủ dự án ngắt lúc đang hỏi quyền thì hỏi lại.
- Đổi yêu cầu khi đang dựng (vd. bộ lọc ô chọn 12:39): sửa mã + test nhanh trước, rồi mới dừng bản dựng cũ và dựng lại toàn bộ – tránh dựng 2 lần.
- Sắp xếp tệp trên máy + GitHub: chuyển bằng `git mv` trong job Windows (VM không xóa được tệp/khóa git), sửa đường dẫn bằng Python, kiểm parse + chạy thử một bước dây chuyền + khởi động lại runner, rồi mới commit/push. `git add -A -- <đường dẫn>` lỗi cả lệnh nếu một đường dẫn không còn tồn tại → kiểm số tệp đã stage trước khi commit.

## Bổ sung 15/12/2026 (0.7.3)
- Khi worker phiên Claude khởi động lại (thông báo "worker process was restarted"), quyền computer use vẫn còn nhưng **cờ clipboard và toàn màn hình mất** → xin lại `computer_request_access` (clipboardWrite/Read) và `computer_request_full_control` trước khi dán /swarm.
- Yêu cầu quyền đang chờ mà chủ dự án gửi tin mới/ngắt → yêu cầu bị huỷ ("not completed"), không phải bị từ chối → xin lại khi cần.
- Lời nhắc `send_later` đã nổ trước khi xoá vẫn có thể giao vào phiên sau đó – đọc ReadNotifications, nếu việc đã xong thì chỉ ghi nhận, không đặt lại.
- Ô chat Electron (Antigravity, Copilot) không gõ được ở chế độ nền → `app_release` rồi dùng công cụ toàn màn hình (bấm biểu tượng thanh tác vụ, bấm ô nhập, Ctrl+V, kiểm ảnh trước khi gửi).
- **Gõ qua clipboard có thể dán nhầm (28/12/2026):** chủ dự án sao chép tin nhắn đúng lúc Claude gõ vào Copilot, nên ô nhập nhận tin của chủ dự án. Luôn chụp ô nhập và đọc lại TRƯỚC khi gửi, không gộp gõ và gửi vào một lượt.

## Bổ sung 01/01/2027 (0.7.7): nhận việc khi phiên trước dừng vì hết hạn mức
1. Phiên cũ còn ghi không: giờ sửa của tệp `.jsonl` mới nhất trong `~/.claude/projects/…`, tiến trình `claude.exe`, tệp mới nhất trong `overlay/`, `jobs/`, `logs/`.
2. Git: `git fetch`, nhánh `wip/<ver>`, lệch `origin`, tệp chưa commit, stash, worktree. Không hoàn tác thứ chưa commit; đọc `git diff` để hiểu phiên trước đang sửa gì.
3. Đọc mục "LÀM TIẾP TỪ ĐÂY" cuối `PROGRESS_<ver>.md`, `REQUEST_<ver>.md`, `TEST_PLAN`, SUMMARY mới nhất của từng tác nhân, cuối `logs/autosave_<ver>.txt` và `watchdog_<ver>.txt`.
4. Phân tích và chạy lại kiểm thử các tệp sửa dở rồi mới sửa tiếp hay dựng.
- **Quyền điều khiển máy:** xin gộp một lần cả ứng dụng, clipboard, phím hệ thống, rồi xin toàn màn hình. Phiên khởi động lại thì mất hết, phải xin lại; không ai bấm trong thời hạn thì hộp xin quyền tự đóng (không phải bị từ chối).
- VS Code, Antigravity IDE, Android Studio, cmd, PowerShell, File Explorer chỉ được bấm chuột, không gõ phím: chạy lệnh trực tiếp bằng công cụ dòng lệnh. Chrome chỉ xem được: thao tác web bằng Claude in Chrome.
- **Mỗi dự án chỉ giữ một lịch nhắc giờ.** Trước khi đặt, hỏi bên điều phối đã có lịch chưa; trùng thì xoá lịch của phiên.
