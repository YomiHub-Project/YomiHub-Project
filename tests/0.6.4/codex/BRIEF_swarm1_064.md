# BRIEF /swarm 1 – YomiHub 0.6.4 – ChatGPT Codex (Phần C: Phân tích log, Feature Check, Dự án GitHub)
[Claude (Anthropic) điều phối thay mặt Kiệt – chủ dự án đã yêu cầu chia việc 21/11/2026 16:52]

Gốc dự án: `D:\A.I Project\A.I Project - YomiHub Project\YomiHub-Project`. Đọc trước: `A.I Brain - Second Brain\00_*.md`, `01_*.md`, `07_*.md`, `AGENTS.md`, mục 0.6.3 của `TECHNICAL_UPDATE_NOTES.md`.
Đầu vào: `audit\audit-0.6.4\input\logs_13.txt`, `audit\audit-0.6.4\input\input_064_masked.json` (KHÔNG mở `*.xlsx`).
Mã ứng dụng: `overlay\lib\` (Dart), `overlay\android\app\src\main\kotlin\` (Kotlin). So sánh với tag `v0.6.3`.

## Tác tử
1. **@log_analyst** → `audit\audit-0.6.4\codex\LOG_COVERAGE_064.md`: nhóm mọi ERROR/WARNING của logs_13 (77 ERROR, ~900 WARNING); mỗi nhóm: số lần, mẫu dòng, phân loại (lỗi mã app / lỗi tiện ích / mạng-trang chết / người dùng chưa cập nhật), **tệp:dòng** trong overlay gây ra hoặc ghi lỗi, nguyên nhân gốc, đề xuất sửa cụ thể. Ưu tiên: FlutterError `bool` → `double?` (6) và Null check (2) (xem bài học 0.6.2 trong Second Brain 04 – có còn chỗ nào ExpansionTile + Scrollable chung PageStorage?), Isar "Illegal argument in isolate message: object is unsendable" ở `updateMangaDetail @ /manga-reader` (13), MiMi "abstract method" khi tải chương, "đã giải xong Cloudflare nhưng vẫn không tải được" (CBHentai/LxManga/Kagane/danbooru), Kiểm tra cập nhật thất bại khi qua Tor (5), Tor không kết nối cả 3 cầu nối, Google Drive (Mihon) "Collection contains no element", trình phát `ffurl_read` / `Failed to open`, ảnh bìa lỗi lặp lại (i.hinhgg.com, i.hinhhinh.com, nhattruyensss.com, uploads.mangadex.org, hentaicb.help – thiếu Referer?), cảnh báo APK android6 chạy trên Android 16.
2. **@feature_auditor** → `audit\audit-0.6.4\codex\FEATURE_CHECK_064.md`: bảng 43 mục sheet Feature Check + 16 mục sheet YomiHub Update; mỗi mục: trạng thái (Đã có / Một phần / Chưa có), bằng chứng `tệp:dòng` (grep), phần còn thiếu cụ thể cần làm cho 0.6.4. Đặc biệt: bộ lọc mới/cũ (sheet New Filter) + chọn trong cài đặt Giao Diện; Hợp nhất trong Cài Đặt Ứng Dụng; sao lưu có lịch sử tìm kiếm + cài đặt Booru + chọn mục; nhãn phiên bản/thiết bị trong nhật ký; Google Sign-In + tách Client ID; Tủ Sách (đối chiếu sheet tusach::Tinh_Nang_Chi_Tiet, liệt kê FN chưa có); giao diện Old/New không bị thanh hệ thống che; Isar libmdbx; Frank Yomik / Browser Fingerprint / Anti-bot; Video Short Scroll.
3. **@projects_diff** → `audit\audit-0.6.4\codex\GITHUB_PROJECTS_DIFF_064.md`: đối chiếu sheet `github::Project GitHub` (~690 dòng) với danh sách trong `overlay\lib\yomihub\about\github_projects.dart`; liệt kê dự án còn thiếu (tên, link, nhóm), **đánh dấu loại công cụ tấn công** (hack Wi-Fi, WPS, AMSI bypass, cracking…) để KHÔNG thêm. Kèm đoạn Dart sẵn sàng dán (cùng định dạng tệp) cho các dự án hợp lệ còn thiếu.
4. **@reviewer** → `audit\audit-0.6.4\codex\REVIEW_swarm1_064.md`: kiểm ngẫu nhiên ≥ 10 `tệp:dòng` của 3 báo cáo (đúng tệp, đúng dòng), không lộ secret/tài khoản, không ghi ngoài thư mục codex.

## Quy tắc cứng
- CHỈ ghi vào `audit\audit-0.6.4\codex\`. Git chỉ đọc (log/diff/show/grep). KHÔNG chạy flutter/dart/gradle (Claude đang sửa và dựng).
- KHÔNG mở `secrets\`, `*.jks`, `keystore-password.txt`, `input\*.xlsx`, `jobs\done\*.log`.
- KHÔNG `ls -R`/`Get-ChildItem -Recurse` trên `D:\A.I Project`, `D:\yh`, `src\` (dùng `git grep`/`rg` giới hạn `overlay\`).
- Ghi `audit\audit-0.6.4\codex\NOTES_swarm1_064.md` từ đầu, mỗi bước 1 dòng; xong mỗi báo cáo ghi "XONG <tên>".
