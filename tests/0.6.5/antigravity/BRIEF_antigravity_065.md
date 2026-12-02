# /swarm – Google Antigravity – YomiHub 0.6.5 (đọc kèm BRIEF_common_065.md)
Thư mục ghi: `audit\audit-0.6.5\antigravity\` (+ phạm vi repo tiện ích ở phần @ext_fixer).

## @translator_a, @translator_b → `antigravity\i18n\<mã>.json`
- Đầu vào: `antigravity\i18n_065_input.json` (228 khóa: khóa = chuỗi tiếng Việt, giá trị = bản tiếng Anh) và danh sách 48 mã ngôn ngữ trong `antigravity\i18n_065_langs.txt`.
- Mỗi ngôn ngữ 1 tệp JSON `{ "<khóa VI giữ nguyên>": "<bản dịch>" }`, đủ 228 khóa, giữ nguyên `{p0}`, `{p1}`, `\n`, tên riêng (YomiHub, Tor, Cloudflare, Booru, Google Drive…). `zh_Hant` = Phồn thể, `sr` = chữ Kirin, `fil` = Filipino.
- Chia đôi danh sách (a: 24 mã đầu, b: 24 mã sau). Ghi "XONG <mã>" vào `NOTES_i18n.md` sau từng ngôn ngữ.

## @ext_fixer (repo tiện ích)
- Repo: `D:\A.I Project\A.I Project - Extension Repo\Kiritokmn - Extension Repo` (được sửa `sources\`, chạy `node .build/test/<nguồn>.mjs`, `npm run build`, **commit cục bộ, KHÔNG push**).
- Việc: (1) log 14: YomiHub thêm kho `https://raw.githubusercontent.com/YomiHub-Project/Kiritokmn---Extension-Repo/main/repo/mangayomi/{anime,manga,novel}.json` thất bại và `.../repo/index.json`, `index.min.json` "chưa xác minh" → kiểm HTTP thật các URL này và URL cũ `kiritokmn1403/...`; nếu repo đã chuyển sang tổ chức YomiHub-Project, cho biết đúng đường dẫn tệp index hiện có (ghi `REPO_URLS_065.md`, không sửa remote git). (2) Nguồn lỗi trong log: Anime47 (`engine javascript`, WARNING), AVSub – AnimeVietsub (Cloudflare `animevietsub.bid`), chạy test từng nguồn, sửa nếu lỗi do mã nguồn (không giải Cloudflare/CAPTCHA thay người).

## @device_tester (chạy SAU khi Claude báo có APK 0.6.5 – chờ tệp `antigravity\GO_DEVICE.txt`)
- Bỏ qua cho tới khi có tệp GO_DEVICE.txt.

## @verifier
- Kiểm JSON hợp lệ, đủ khóa, đủ placeholder cho 48 tệp; ghi `VERIFY_065.md`.
