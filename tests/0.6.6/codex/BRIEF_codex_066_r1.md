# ChatGPT Codex — Phần B, đợt 1 (0.6.6) — đọc `coordination/BRIEF_COMMON_066.md` trước

## B1. Độ phủ nhật ký → `codex/LOG_COVERAGE_066.md`
Từ `input/logs_16.txt`, CHỈ các dòng bản 0.6.4 (57) và 0.6.5 (58) (từ dòng ~2328). Với mỗi nhóm lỗi/cảnh báo: số lần, ví dụ dòng log, `tệp:dòng` mã liên quan trong `overlay/lib/**` (hoặc `src/` nếu là mã gốc Mangayomi), nguyên nhân gốc, cách sửa đề xuất, mức (Cao/TB/Thấp), "lỗi app" hay "lỗi nguồn ngoài (trang chết/403)". Nhóm bắt buộc có:
- MES chưa cài trên Windows (`yomi_mes.dart:430`, `mihon/service.dart:433`) — vì sao không tự cài/tự chuyển ApkBridge.
- `VerifyError: Bad type on operand stack` + `class x2 cannot be cast to class d0` (CBHentai, Manga Ball, DamCoNuong – Keiyoushi) và `android.app.ActivityThread` (AVSub mihon) trên Windows.
- vBook `search.js` "invalid redefinition of lexical identifier" (Anime47, plugin.json).
- Hako lnreader ghép URL `ln.hako.vnhttps//docln.sbs` (dòng 3330).
- "Failed to recognize file format" (trình phát), `Cannot create the InAppWebView instance`, Stack Overflow `async*` (đã sửa 0.6.5? xác nhận bằng mã).
- Danbooru Cloudflare: WebView qua proxy 127.0.0.1:10809 còn tiện ích đi thẳng; TimeoutException 40 s.
- Treo UI 5,3 s / 11,9 s ở `/browseS` khi thêm kho; khung chậm 1–1,8 s `/backupSync`.
- Tor kẹt Snowflake (bootstrap 14%); ảnh 403/503 hinhgg/nhattruyen (Referer?).
- Thêm kho `YomiHub-Project/Kiritokmn---Extension-Repo/.../index.min.json` báo "0 tiện ích".

## B2. ApkBridge & MES → `codex/MES_APKBRIDGE_066.md` + `codex/patches_066/*.diff`
Đọc `overlay/lib/yomihub/mes/**`, `overlay/lib/eval/mihon/**`, phần ApkBridge (grep `ApkBridge`, `apkbridge`), cài đặt "M-Extension-Server" trong màn Duyệt. Mô tả luồng Android / Windows: tải, cài, khởi chạy, kiểm sống (health), cổng, Java, tự khởi động lại, chuyển sang ApkBridge. Liệt kê mọi điểm hỏng + bản vá diff (chưa biên dịch, `git apply --check` exit 0), đặc biệt: (a) tiện ích Mihon gọi khi MES chưa cài → tự cài nền 1 lần / tự dùng ApkBridge nếu có / thông báo 1 lần thay vì mỗi tiện ích một lỗi; (b) VerifyError → cờ JVM hiện có `-XX:-BytecodeVerificationRemote` có được truyền đúng không, cần `-Xverify:none`/`-noverify` hay chuyển đổi dex2jar khác; (c) `android.app.ActivityThread` → stub thiếu trên JVM desktop.
Đề xuất test cho mỗi bản vá (tên tệp `overlay/test/yh_066_*.dart`, có thể viết sẵn dạng diff).

Xong đợt: `codex/DONE_066_r1.txt`. Nếu hết hạn mức: ghi ngay trạng thái vào NOTES_066.md.
