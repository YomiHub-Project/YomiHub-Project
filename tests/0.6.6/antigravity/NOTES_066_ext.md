# Nhật ký & Kết quả Nhiệm vụ D2 (`@ext-fixer`) — YomiHub 0.6.6

- **Repo làm việc:** `D:\A.I Project\A.I Project - Extension Repo\Kiritokmn - Extension Repo`
- **Tác tử:** `ext-fixer`
- **Hoàn thành:** 25/11/2026 21:42 (GMT+7)

## 1. Phân tích nguyên nhân gốc rễ — vBook "Anime47" (`SyntaxError: invalid redefinition of lexical identifier`)

- **Dấu vết trong `audit/audit-0.6.6/input/logs_16.txt:3193-3206`:**
  - `[Lỗi Nguồn] Extension "Anime47" (vi, engine: javascript, repo: Kiritokmn (vBook) <.../repo/plugin.json>) getPopular 1: Error: vBook: không biên dịch được search.js (SyntaxError: invalid redefinition of lexical identifier)` tại `__vbFn (<eval>:888)` / `__vbRun (<eval>:902)`.
- **Cơ chế biên dịch vBook trong YomiHub (`overlay/assets/yomihub_extensions/vbook.js:647-691`):**
  - Hàm `__vbConsts()` đọc từng khoá trong `VB_PLUGIN.config` (`sources/anime47/plugin.json:21-48`) và chèn `const <KEY> = "...";` ngay đầu hàm bao ngoài của từng script trước khi gọi `(0, eval)(...)`.
  - Với `anime47/plugin.json`, các khoá cấu hình gồm `DOMAIN`, `API_URL`, `DOMAIN_CUSTOM` → runtime chèn `const DOMAIN = ...; const API_URL = ...; const DOMAIN_CUSTOM = ...;`.
- **Lỗi trong mã nguồn plugin (`sources/anime47/src/config.js`):**
  - Trước khi sửa, dòng 9 khai báo `var API_URL = "https://animevui.com/api";`. Khi `load('config.js')` được gộp vào `home.js`, `browse.js`, `search.js`, `detail.js`, `toc.js`, `chap.js`, `track.js`, `var API_URL` nằm cùng phạm vi hàm với `const API_URL` do `__vbConsts()` sinh ra → QuickJS ném `SyntaxError: invalid redefinition of lexical identifier` (V8: `SyntaxError: Identifier 'API_URL' has already been declared`).
  - `home.js` bị lỗi âm thầm vì `_tabsSync()`/`_tabsAsync()` (`vbook.js:739-756`) bọc `try/catch`, nên `getPopular` rơi về `search.js` (`vbook.js:804`) và lộ lỗi biên dịch trên `search.js`.
  - Ngoài ra, khối `try/catch` cũ ở `sources/anime47/src/config.js:11-14` còn gán lại `BASE_URL = DOMAIN` (ghi đè `DOMAIN_CUSTOM` ở dòng 3-7) và kiểm tra nhầm `API_URL_CFG` thay vì `API_URL`.
- **Quét toàn repo (196 nguồn) bằng `vm.Script` mô phỏng `__vbConsts()` + `load()` (`scratch/check_vbook.cjs`):**
  - Trước sửa: 196 nguồn → đúng 1 nguồn lỗi là `anime47` (8 tệp: `home.js`, `search.js`, `detail.js`, `toc.js`, `chap.js`, `track.js`, `browse.js`, `config.js`).

## 2. Tệp & dòng đã sửa

- `D:\A.I Project\A.I Project - Extension Repo\Kiritokmn - Extension Repo\sources\anime47\src\config.js:1-26`:
  - Dòng 1–8: giữ đúng thứ tự ưu tiên `DOMAIN_CUSTOM` > `DOMAIN` cho `BASE_URL` (chuẩn hoá `String(...).trim()`), loại bỏ khối ghi đè thừa.
  - Dòng 9–18: đổi `var API_URL` → `var API_BASE` (đọc từ `API_URL` do `plugin.json` config / `__vbConsts()` / `__cfg()` cung cấp, fallback `API_URL_CFG` hoặc `"https://animevui.com/api"`), không khai báo lại hay gán đè lên `const API_URL`.
  - Dòng 20–22: `requestApiJson(endpoint, opt)` dùng `API_BASE + endpoint`.
- `D:\A.I Project\A.I Project - Extension Repo\Kiritokmn - Extension Repo\sources\anime47\plugin.json:5`:
  - Tăng `"version": 7` → `"version": 8`.
- **Đầu ra build sinh tự động từ `node tools/build/build-all.mjs`:**
  - `repo/vbook/anime47.zip` (32.037 → 32.171 bytes)
  - `repo/plugin.json:143` (`"version": 8`)
  - `repo/mangayomi/anime47.js`
  - `repo/aniyomi/sources.json:144` (`"version": "14.2008"`)

## 3. Trạng thái AVSub (vBook) — CLOUDFLARE

- Ghi nhận theo `audit/audit-0.6.6/input/logs_16.txt:3015-3028`:
  - `AVSub – AnimeVietsub` (vBook, `sources/avsubanimevietsub/src/config.js:88-90`) gặp thách thức Cloudflare (`403` / `CLOUDFLARE: Trang AnimeVietsub yêu cầu xác minh. Mở nguồn bằng WebView trong ứng dụng để tiếp tục.` tại `fetchWithDomainFallback`).
  - Chỉ ghi nhận trạng thái theo quy tắc, **không** thực hiện vượt Cloudflare.

## 4. Kết quả build, kiểm thử & commit cục bộ

- `node tools/build/build-all.mjs` (tại `Kiritokmn - Extension Repo`): thoát 0 — `yomihub: 29 sources, replaced 24 vBook-converted entries`, `built 196/196 sources`.
- Quét toàn bộ 196 nguồn với `vm.Script` mô phỏng `__vbConsts()` + `load()`: `Checked 196 sources. Errors: 0`.
- Kiểm thử biên dịch trực tiếp từng script bên trong `repo/vbook/anime47.zip` bằng đúng `__vbTranspile` + `const` config của `overlay/assets/yomihub_extensions/vbook.js`:
  - `search.js` (`execute: function`, `async: true`) — OK
  - `toc.js` (`execute: function`, `async: true`) — OK
  - `browse.js` (`execute: function`, `async: true`) — OK
  - `track.js` (`execute: function`, `async: true`) — OK
  - `chap.js` (`execute: function`, `async: false`) — OK
  - `home.js` (`execute: function`, `async: false`) — OK
  - `detail.js` (`execute: function`, `async: true`) — OK
- `node .build/test/anime47.mjs`: `PASS anime47 popular✓ search✓ detail✓ chapters✓ videos✓` (thoát 0).
- **Commit cục bộ** (KHÔNG `git push`):
  - Branch `main` (`## main...origin/main [ahead 1]`)
  - Commit hash: `8cfe2bef62c0a92edc226f128f69b556c99a550e` (`8cfe2be`)
  - Thông điệp: `fix(anime47): avoid API_URL lexical redeclaration in vBook runtime (v8)`
  - Gồm 6 tệp: `sources/anime47/src/config.js`, `sources/anime47/plugin.json`, `repo/vbook/anime47.zip`, `repo/plugin.json`, `repo/mangayomi/anime47.js`, `repo/aniyomi/sources.json`.
- Không sửa `overlay/`, `docs/`, `README.md`, `TECHNICAL_UPDATE_NOTES.md`, `A.I Brain - Second Brain/` trong `YomiHub-Project`; không chạy `flutter`/`dart`/`gradle`; không `git push`.
