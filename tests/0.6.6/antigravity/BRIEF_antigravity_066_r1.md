# Google Antigravity — Phần D, đợt 1 (0.6.6) — đọc `audit/audit-0.6.6/coordination/BRIEF_COMMON_066.md` trước

Tác tử gợi ý: @repo_checker, @ext_fixer, @test_planner, @verifier.

## D1. @repo_checker → `antigravity/REPO_COMPAT_066.md`
- 14 URL sheet "Extension Repo" + 13 trang sheet "Website Scan" (danh sách trong `audit/audit-0.6.6/input/Project_YomiHub_masked.txt`). Với mỗi kho: HTTP, định dạng (Mihon index.min.json / .pb / Mangayomi / LNReader / IReader / Aidoku / Kotatsu), số tiện ích, ghi chú. So với `audit/audit-0.6.4/antigravity/REPO_COMPAT_064.md` (nếu có): cái gì mới chết/mới sống.
- Riêng kho của dự án `https://raw.githubusercontent.com/YomiHub-Project/Kiritokmn---Extension-Repo/main/repo/index.min.json` và `index.json`, `plugin.json`: log app báo "0 tiện ích" – kiểm định dạng thật.
## D2. @ext_fixer (repo tiện ích `D:\A.I Project\A.I Project - Extension Repo\Kiritokmn - Extension Repo`, commit cục bộ, KHÔNG push)
- vBook "Anime47" (plugin.json): app báo `search.js` "SyntaxError: invalid redefinition of lexical identifier" → tìm biến `let/const/class` khai báo trùng giữa các tệp script của plugin; sửa trong plugin + chạy `node .build/test/*.mjs` nếu có. Ghi kết quả.
- AVSub (vBook) báo CLOUDFLARE: chỉ ghi nhận, không vượt Cloudflare.
## D3. @test_planner → `antigravity/DEVICE_TEST_PLAN_066.md`
Kịch bản kiểm ỔN ĐỊNH (mở – thao tác – kết quả mong đợi – ảnh cần chụp) cho: AVD Android TV (không có Comic/Novel/Play Books/Booru/Tủ Sách), AVD Android 6, Windows portable/Setup/appx: mở app, màn chờ 5 s, Duyệt + bộ lọc ô chọn, trình đọc, trình phát + nhớ vị trí, Tủ Sách, Sao lưu nhanh, VPN & DNS, Cloudflare WebView, nhật ký ứng dụng (tiền tố YomiHub-log). CHỈ lập kế hoạch – KHÔNG chạy adb/AVD cho tới khi có `antigravity/GO_DEVICE_066.txt`.

Tiến độ `antigravity/NOTES_066.md` 5 phút/lần; xong `antigravity/DONE_066_r1.txt`.
