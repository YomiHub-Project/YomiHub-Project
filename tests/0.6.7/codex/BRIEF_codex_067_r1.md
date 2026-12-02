# ChatGPT Codex — Phần B, đợt 1 (0.6.7) — đọc `audit/audit-0.6.7/coordination/BRIEF_COMMON_067.md` trước

Tác tử gợi ý: @log_analyst, @issues_reader, @feature_auditor, @reviewer. Chỉ ghi vào `audit/audit-0.6.7/codex/`. Git chỉ đọc.

## B1. @log_analyst → `codex/LOG_COVERAGE_067.md`
Nguồn: `audit/audit-0.6.7/input/logs_17.txt` (Xiaomi Android 16, bản 0.6.4 (2057) → 0.6.5 (2058) → 0.6.6 (2059); lọc theo nhãn `[YH x.y.z (build)]`) và nhật ký Windows `C:\Users\nguye\Documents\YomiHub\logs.txt` (CHỈ ĐỌC, chỉ dòng 0.6.5/0.6.6; không chép nguyên văn dòng có URL đăng nhập/khoá).
Với mỗi nhóm: số lần, dòng log mẫu, `tệp:dòng` mã liên quan trong `overlay/lib/**`, nguyên nhân gốc, cách sửa, mức (Cao/TB/Thấp), "lỗi app" hay "lỗi nguồn ngoài". Nhóm bắt buộc:
- Khung hình chậm 0,6–2,4 s: `/MangaLibrary` (mở app), `/backupSync` (2,4 s xem trước bản sao lưu), `/mangaReaderView` (1,9 s), `/browse`, `/more`, `/animePlayerView` (vẽ 932 ms).
- Giao diện treo 2,7–4,2 s: `/animePlayerView` (×3), `/MangaLibrary` lúc chọn bản cập nhật (log 915).
- Tor làm app thoát khi đang khởi động (log 349–350) + Tor 90 s dừng 50 %.
- Ảnh lỗi thử lại không giãn: `cdn.donmai.us` 239 lần/phút (log 948), `i.hinhgg.com` 27–67 lần/phút, `sayhentai.cx` 69 lần/phút → cần bộ nhớ "host đang hỏng" + backoff.
- Tìm kiếm toàn cục (log 575–897): hơn 100 tiện ích cùng lúc, mỗi cái chờ 90 s; tên miền Kotatsu chết lặp lại → giới hạn song song, bỏ qua host đã biết là chết trong phiên.
- Kiểm tra cập nhật còn gọi `api.github.com/repos/kiritokmn1403/...` làm nguồn chính (log 391, 413, 426) – sheet "Website Update Apps" yêu cầu `YomiHub-Project/YomiHub-Project` là chính.
- Aidoku "Hitomi" `SearchFailed` kèm stack (log 733), CBHentai "Captcha Failed … code 300010/300030" (chỉ ghi nhận, không vượt captcha), `runZonedGuarded` TimeoutException 90 s (log 174–196).
- Đồng bộ Google Drive "Connection closed while receiving data" (log 491); Microsoft "chưa có cấu hình đăng nhập" (log 938).
- Danbooru 403 sau khi giải Cloudflare (log 940), trình phát "ffurl_read/ffurl_write", "Failed to resolve hostname" (log 1023–1028) – có ghi vị trí xem trước khi lỗi không.
- Trên Windows: mọi lỗi MES/ApkBridge còn lại sau hotfix 0.6.6+60.

## B2. @issues_reader → `codex/ISSUES_067.md`
Đọc Issue MỞ của `https://github.com/YomiHub-Project/YomiHub-Project/issues` (API công khai không token: [DA-AN] -s "https://api.github.com/repos/YomiHub-Project/YomiHub-Project/issues?state=open&per_page=100"`, giãn ≥ 70 s giữa các lần gọi). Với mỗi Issue: số, tiêu đề, tóm tắt, đã có trong log/sheet chưa, `tệp:dòng` liên quan, cách sửa đề xuất, mức. Nếu không có Issue mở: ghi rõ "0 Issue mở" kèm thời điểm gọi API.

## B3. @feature_auditor → `codex/FEATURE_CHECK_067.md`
Bảng 43 mục sheet "Feature Check" + 31 dòng sheet "YomiHub Update" (`audit/audit-0.6.7/input/Project_YomiHub_masked.txt`): trạng thái **Có / Một phần / Chưa** kèm bằng chứng `git grep` (`tệp:dòng`), việc còn thiếu, ước lượng công (giờ). Đánh dấu mục làm được trong 0.6.7 (≤ 2 giờ, không cần tài khoản/khoá của chủ dự án) và mục để 0.6.8+. Đối chiếu với `audit/audit-0.6.6/codex/` nếu có bảng cũ.

## B4. @reviewer
Kiểm mọi `tệp:dòng` của B1–B3 tồn tại thật; không có bí mật; không ghi ngoài `codex/`.

Bản vá đề xuất (nếu có) → `codex/patches_067/*.diff` + `git apply --check`. Xong đợt: `codex/DONE_067_r1.txt`. Hết hạn mức: ghi ngay trạng thái vào `NOTES_067.md`.
