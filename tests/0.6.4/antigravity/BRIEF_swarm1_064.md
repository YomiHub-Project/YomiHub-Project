# BRIEF /swarm 1 – YomiHub 0.6.4 – Google Antigravity (Phần B: Kho tiện ích & tương thích)
[Claude (Anthropic) điều phối thay mặt Kiệt – chủ dự án đã yêu cầu chia việc 21/11/2026 16:52]

## Bắt buộc đọc trước
`D:\A.I Project\A.I Project - Extension Repo\Kiritokmn - Extension Repo\A.I Brain - Second Brain\` (00→hết) và `D:\A.I Project\A.I Project - YomiHub Project\YomiHub-Project\A.I Brain - Second Brain\07_*.md` (quy tắc).

## Đầu vào
- Log người dùng: `YomiHub-Project\audit\audit-0.6.4\input\logs_13.txt` (YH 0.6.3, Xiaomi Android 16).
- Yêu cầu đã che tài khoản: `YomiHub-Project\audit\audit-0.6.4\input\input_064_masked.json` (khóa `yomihub::Extension Repo`, `yomihub::Website Scan - Extension Repo`, `yomihub::Website Update Apps`).

## Tác tử & việc (ghi một dòng vào NOTES sau MỖI bước)
1. **@ext_fixer** – trong repo tiện ích (`sources/<tên>/`), sửa các lỗi log_13, mỗi nguồn chạy `node .build/test/<tên>.mjs` (popular, search, detail, chapters/videos) trước và sau khi sửa:
   - `fikfap` – getDetail HTTP lỗi (Error: FikFap: HTTP N); cập nhật thư viện thất bại.
   - `animevnnet` (AnimeVN) – getVideoList lỗi.
   - `sexviettop` – getVideoList lỗi.
   - `phimmoi` – "không ..." khi cập nhật thư viện (mạng/tên miền).
   - `avsubanimevietsub` – RhttpConnectionException / DNS bị chặn: tìm tên miền còn sống (thử qua DoH Cloudflare/Google), thêm danh sách tên miền dự phòng.
   - `lnhakovnhako` – log vẫn báo "Headless browser is not available" ở getPopular: kiểm bản trong repo (commit edf2fbd) đã bỏ headless chưa; nếu rồi thì ghi "người dùng chưa cập nhật tiện ích" + bằng chứng.
   - `mimimoe` (MiMi) – tải chương lỗi "Failed to load chapter pages: abstract method": kiểm getPageList.
   - `cbhentai` (bản JS của repo, nếu nguồn trong log là Keiyoushi thì chỉ ghi nhận).
   Commit CỤC BỘ từng nguồn (không push), message tiếng Việt không dấu.
2. **@repo_checker** – kiểm từng URL trong sheet Extension Repo + Website Scan + Website Update Apps bằng Node `fetch` (timeout 20 s): mã HTTP, đúng định dạng index (json mảng/đối tượng), số tiện ích, loại hệ (Mihon/Aniyomi, Mangayomi, Kotatsu, IReader, Aidoku, LNReader, Kareadita). Thêm 2 kho người dùng đã thêm báo 404 trên Windows: `MiraiEnoki/anymex_extensions`, `Schnitzel5/sugoi-modules`, và `kohiden.xyz` (lỗi chứng chỉ). Kết quả: `YomiHub-Project\audit\audit-0.6.4\antigravity\REPO_COMPAT_064.md` (bảng + đề xuất URL thay thế nếu có).
3. **@verifier** – chạy lại test của mọi nguồn @ext_fixer đã sửa, mở diff từng commit, xác nhận không lộ tài khoản/secret; ghi `VERIFICATION_swarm1_064.md`.

## Tiêu chí ĐẠT (đo được)
- Mỗi nguồn: dán đầu ra test trước/sau (rút gọn) vào NOTES; nguồn nào không sửa được phải nêu nguyên nhân (HTTP, Cloudflare, tên miền chết) kèm bằng chứng.
- REPO_COMPAT_064.md đủ mọi URL của 3 sheet + 3 kho lỗi.
- KHÔNG dừng trước khi xử lý hết danh sách nguồn ở mục 1.

## Quy tắc cứng
- Chỉ ghi trong repo tiện ích (sources/, .build/, repo/ khi `npm run build`) và `YomiHub-Project\audit\audit-0.6.4\antigravity\`.
- KHÔNG sửa `YomiHub-Project\overlay\`, `jobs\`, `scripts\`, `D:\yh\`; KHÔNG push; KHÔNG chạy flutter/gradle.
- KHÔNG `ls -R`/`Get-ChildItem -Recurse` trên `D:\A.I Project`, `D:\yh`, `src\`.
- KHÔNG mở `secrets\`, `*.jks`, `keystore-password.txt`, `input\*.xlsx`; không ghi tài khoản/mật khẩu vào bất kỳ tệp nào.
- KHÔNG dùng điện thoại Note 9 (Claude đang kiểm thử trên đó).
- NOTES: `YomiHub-Project\audit\audit-0.6.4\antigravity\NOTES_swarm1_064.md` – tạo ngay từ đầu, mỗi bước 1 dòng; cuối ghi "XONG".
