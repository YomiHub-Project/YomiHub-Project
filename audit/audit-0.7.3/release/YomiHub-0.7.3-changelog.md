# YomiHub 0.7.3 (0.7.3+10067) – Nhật ký thay đổi / Changelog

## Tiếng Việt

### Sửa lỗi
1. **Trình đọc truyện văng lặp lại** khi chương không có trang nào (lỗi `RangeError`/`Invalid argument(s): 0`/`Null check` trong log 14/12): trình đọc nay hiện khung "Không có trang" và ghi 1 dòng nhật ký.
2. **Windows – tiện ích JavaScript chạy lâu (ví dụ RoPhim qua Tor) báo `Stack Overflow` → "Danh sách video trống"**: thay vòng chờ Promise đệ quy của `flutter_qjs` bằng bộ đếm giờ không đệ quy.
3. **Luồng phim chỉ nhận HTTP/2** (ví dụ `streamc.xyz`, trả 403 với HTTP/1.1): trình phát tự chuyển qua cầu HTTP/2 cục bộ `/yh_h2`; chỉ bỏ kiểm chứng chỉ với máy chủ trong danh sách cho phép (Issue #3 mục 7).
4. Dấu trang trong trình đọc (truyện, tiểu thuyết) cập nhật ngay khi đóng hộp danh sách chương; hộp danh sách chương mở không chặn giao diện.
5. Thông báo phát sinh trước khi kho thông báo mở không còn bị mất; dải Lịch sử theo thư viện cập nhật cả khi mục ở giữa thay đổi; công tắc bố cục mẫu cập nhật ngay; trên TV, bộ lọc Thông báo tự nhận tiêu điểm.
6. Bộ lọc tiện ích: mục lồng trong nhóm (Sắp xếp, Chọn, Văn bản, nhóm con) của Mihon/Aniyomi/Kotatsu hiện đủ dạng ô chọn; sửa Thể Loại không chọn được ở các nguồn cần bấm "Reset" để nạp bộ lọc (ví dụ DamCoNuong); bổ sung bộ lọc mới (10 nhóm thẻ) và công tắc Bộ lọc cũ/mới.
7. Dấu "đã thêm vào thư viện/danh mục" hiện đúng trên trang nguồn, tìm kiếm toàn cục và hộp chọn danh mục; Đề Xuất tìm đúng hơn (tách tên phụ sau dấu `|`, chọn kết quả AniList khớp nhất, báo khi bị giới hạn 429).
8. Sao lưu & khôi phục: tôn trọng công tắc lịch sử web/VPN, khôi phục gộp giữ cách hiển thị danh mục và nhóm hợp nhất tiện ích của máy, che thêm khoá bí mật (Frank Yomik, iLovePDF, hồ sơ VPN) khi không chọn mục 8; đám mây xoá bản cũ theo số bản sao lưu đã đặt (WebDAV, Rclone, MediaFire, Telegram); Telegram Bot nhận đúng thư mục "YomiHub", tự chờ khi bị giới hạn 429. Sửa lịch sử trình duyệt không ghi được sau khi tạo bản sao lưu (đến khi mở lại app).
9. Giảm treo/giật: thống kê huy hiệu Thư viện và khung đầu Thư viện; lưu vị trí xem khi xem hết tập không chặn giao diện.
10. Nhật ký gọn hơn: kho tiện ích đã chết (ví dụ m2k3a) chỉ 1 dòng/ngày và hỏi tắt kho sau 7 ngày; "thiếu bộ nhớ" chỉ ghi khi hệ thống thật sự thiếu; lỗi nguồn (CBHentai, MangaDex "Migrate", hết giờ 90 s) còn 1 dòng hướng dẫn, không kèm stack; ảnh qua proxy cục bộ và icon Aidoku 404 không ghi lặp.
11. Android TV / Samsung TV: ẩn hết đường vào Truyện tranh, Tiểu thuyết, Play Books, Booru (kho, QR, hợp nhất, VPN, tải xuống); Tizen lên 0.7.3 + chọn chất lượng video mặc định.

12. Trình phát: lưu vị trí xem định kỳ (3 giây/lần) chuyển sang ghi cơ sở dữ liệu bất đồng bộ, giảm nguy cơ khựng hình khi đang xem. Trình đọc: chương rỗng không tự nhảy sang chương kế; chế độ hai trang không lưu nhầm tiến độ khi chỉ số trang cũ vượt biên. Đề Xuất không gán nhầm kết quả AniList không liên quan.
13. Thư viện (Mẫu Thư Viện): bỏ nút "Bộ lọc" ở đầu trang – dùng biểu tượng lọc trên thanh trên cùng (chuyển vàng khi đang lọc).
### Đã biết / Giới hạn
- Windows 7, Windows x86 và ARM 32-bit: không hỗ trợ (Flutter không dựng được); Windows 10/11 x64 (ARM64 chưa kiểm trên máy thật).

## English

### Fixes
1. Reader no longer crash-loops on chapters with zero pages (shows "No pages" and logs one line).
2. Windows: long-running JavaScript sources (e.g. RoPhim over Tor) no longer hit `Stack Overflow` → "empty video list" (non-recursive QuickJS promise polling).
3. HTTP/2-only streams (e.g. `streamc.xyz`, 403 over HTTP/1.1) now play through the local `/yh_h2` bridge; certificate checks are skipped only for allow-listed hosts (Issue #3 item 7).
4. Reader bookmark state refreshes when the chapter list closes; the chapter list opens without blocking the UI.
5. Notifications raised before the store opens are kept; per-library history strip refreshes on middle-row changes; layout switch updates immediately; TV autofocus in Notifications.
6. Extension filters: nested Sort/Select/Text/sub-groups render as checkboxes; genres that need "Reset" to load (e.g. DamCoNuong) are selectable; new 10-section filter sheet with an old/new switch.
7. In-library/category check marks shown correctly; better recommendations (alternate titles after `|`, best AniList match, 429 notice).
8. Backup & restore: browser-history/VPN switches honoured, merge restore keeps local category display and extension merge groups, more secrets masked when section 8 is off; cloud retention for WebDAV, Rclone, MediaFire, Telegram; Telegram Bot folder and 429 handling. Fixed browser history not being saved after creating a backup.
9. Less UI jank in Library (badge stats, first frame) and when finishing an episode.
10. Quieter logs: dead repos once a day with a disable prompt after 7 days; low-memory only on real pressure; one-line source errors without native stacks; no repeated proxy-image / Aidoku-icon lines.
11. Android TV / Samsung TV: every Comic/Novel/Play Books/Booru entry point hidden; Tizen 0.7.3 with default video quality.

12. Player: periodic position saves (every 3 s) now use an async database write to reduce playback stutter. Reader: empty chapters no longer jump to the next chapter; double-page mode no longer saves wrong progress from a stale page index. Recommendations no longer accept an unrelated AniList match.
13. Library template: removed the duplicate "Filter" pill at the top – use the filter icon in the top bar (turns yellow while filtering).
### Known / Limits
- Windows 7, x86 and ARM32 are not supported (Flutter); Windows 10/11 x64 (ARM64 not tested on real hardware).
