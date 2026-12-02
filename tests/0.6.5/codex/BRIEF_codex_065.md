# /swarm – ChatGPT Codex – YomiHub 0.6.5 (đọc kèm BRIEF_common_065.md)
Thư mục ghi: `audit\audit-0.6.5\codex\`. Chỉ đọc mã, không sửa.

## @log_analyst → `LOG_COVERAGE_065.md`
- Đọc `input\logs_14.txt` + `input\logs_15.txt`. CHỈ xét dòng có nhãn `[YH 0.6.4 (...)]` (bản cũ đã sửa).
- Gom nhóm ERROR/WARNING (bỏ cảnh báo ảnh CDN lặp "Không tải được ảnh từ…" trừ khi là lỗi mã). Với mỗi nhóm: số lần, nền tảng (Windows/Android), ví dụ 1 dòng, **nguyên nhân trong mã (tệp:dòng)**, cách sửa đề xuất, mức (Cao/TB/Thấp), hay là lỗi phía trang/người dùng.
- Bắt buộc phân tích kỹ: (1) `PlatformDispatcher error: Stack Overflow` trên Windows 23/11 08:58 và 09:03 (chuỗi `Future._propagateToListeners`/`_SuspendState._createAsyncStarCallback` → tìm `async*`/`yield*` hoặc Stream đệ quy, xem việc người dùng làm ngay trước trong log); (2) `Cannot create the InAppWebView instance!` (Windows); (3) CBHentai `Bad type on operand stack in putfield` (Windows, M-Extension-Server); (4) thêm kho `https://raw.githubusercontent.com/YomiHub-Project/Kiritokmn---Extension-Repo/main/repo/mangayomi/anime.json` thất bại; (5) "Failed to recognize file format" + `yh_hls` Failed to open; (6) Danbooru Cloudflare giải xong vẫn bị chặn; (7) Tor "đã làm ứng dụng thoát ở lần mở trước" (Android 16); (8) Khung hình chậm `/backupSync` 2,4 s, `/MangaLibrary` 1,7 s.

## @feature_auditor → `FEATURE_CHECK_065.md`
- Bảng 43 mục sheet Feature Check + 28 mục sheet YomiHub Update: mỗi mục → trạng thái mã hiện tại (Có/Một phần/Chưa), bằng chứng `tệp:dòng`, phần còn thiếu cụ thể, ước lượng công (S/M/L).
- Đặc biệt kiểm: nút Sao Lưu trong Thư Viện; sao lưu lịch sử trình duyệt, cài đặt VPN, kho/tiện ích đã cài/ghim/hợp nhất, hiển thị/sắp xếp Danh Mục; Hợp nhất bộ khác nguồn (tách khỏi Hợp nhất tiện ích); đăng nhập Microsoft/Dropbox/TeraBox; icon MediaFire/Telegram; thư mục mây "YomiHub"; dấu "đã thêm vào Danh Mục" bị mất; Đề Xuất; bộ lọc mới (sheet New Filter); logo mới.

## @reviewer
- Kiểm `tệp:dòng` của 2 báo cáo trên là đúng; ghi `REVIEW_065.md`.
