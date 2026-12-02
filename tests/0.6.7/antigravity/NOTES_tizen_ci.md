# Nhật ký tiến độ — `@tizen_ci` (Phần E2 — Đợt 2: Đóng gói Tizen không cần chứng chỉ & phím remote)

- **Ngày thực hiện:** 26/11/2026
- **Phạm vi sở hữu:**
  - `audit/audit-0.6.7/antigravity/tizen/tools/check_es5.mjs` (tạo mới)
  - `audit/audit-0.6.7/antigravity/tizen/ci/tizen-wgt.yml` (tạo mới)
  - `audit/audit-0.6.7/antigravity/tizen/js/remote.js` (cập nhật)
  - `audit/audit-0.6.7/antigravity/tizen/js/app.js` (cập nhật)
  - `audit/audit-0.6.7/antigravity/tizen/README_tizen.md` (cập nhật)
  - `audit/audit-0.6.7/antigravity/tizen/shots/r2_*.png` (chụp mới)
  - `audit/audit-0.6.7/antigravity/NOTES_tizen_ci.md` (tệp này)

## 1. Script kiểm tra thuần ES5 (`tizen/tools/check_es5.mjs`)
- Viết bằng Node.js thuần ESM (`node:fs`, `node:path`, `node:vm`, `node:url`), không cần mạng hay `npm install`.
- Bóc comment (`//`, `/* */`), string literal (`'...'`, `"..."`) và regex literal (`/.../`) trước khi kiểm tra cú pháp để tránh báo nhầm chuỗi HTML (`class="..."`), đồng thời giữ nguyên chỉ số dòng/cột.
- Kết hợp `new vm.Script(...)` và kiểm tra ES6+: `let`, `const`, `class`, `=>`, `async`, `await`, `import`, `export`, template literal (`` ` ``), optional chaining (`?.`), nullish coalescing (`??`), spread/rest (`...`), `for..of`, default parameter, destructuring, toán tử lũy thừa (`**`).
- **Kết quả kiểm thử:**
  - `node audit/audit-0.6.7/antigravity/tizen/tools/check_es5.mjs --self-test`: **ĐẠT** (14 ca âm tính ES6+ bị từ chối, 3 ca biên ES5 hợp lệ vượt qua).
  - Thử âm tính CLI với tệp ES6+ (`const x = 1; const fn = (a = 2) => a ?? x?.y;`): **FAIL exit code 1** (báo 5 lỗi `keyword-const`, `arrow-function`, `nullish-coalescing`, `optional-chaining`).
  - `node audit/audit-0.6.7/antigravity/tizen/tools/check_es5.mjs`: **PASS exit code 0** trên toàn bộ 8 tệp `tizen/js/*.js` (`app.js`, `backup.js`, `inflate.js`, `player.js`, `remote.js`, `sample_data.js`, `splash.js`, `storage.js`), `0` lỗi.

## 2. Workflow GitHub Actions (`tizen/ci/tizen-wgt.yml`)
- Chạy trên `ubuntu-latest`, kích hoạt qua `workflow_dispatch` (nhận tùy chọn `inputs.version`), `push` và `pull_request` theo đường dẫn Tizen.
- Các bước chính:
  1. Tự xác định `tizen_dir` (`audit/audit-0.6.7/antigravity/tizen` hoặc `tizen`).
  2. Chạy `node "<tizen_dir>/tools/check_es5.mjs" "<tizen_dir>/js"`.
  3. Đọc `version` từ `config.xml` (ưu tiên `inputs.version` nếu nhập khi chạy tay), kiểm tra `config.xml`, `index.html` và `<icon src="..."/>` tồn tại.
  4. Nén `index.html`, `config.xml`, `js/`, `css/`, `assets/` (kèm `img/` nếu tồn tại) thành `YumiHub-SamsungTV-<version>-unsigned.wgt` với `config.xml` nằm ở thư mục gốc archive, tạo `YumiHub-SamsungTV-<version>-unsigned.wgt.sha256` và upload artifact.
  5. Bước ký bằng Tizen CLI **tắt sẵn** (`if: ${{ false && vars.ENABLE_TIZEN_SIGNING == 'true' }}`), ghi rõ hướng dẫn chỉ bật khi chủ dự án cấu hình secrets `TIZEN_AUTHOR_P12`, `TIZEN_AUTHOR_PASSWORD`, `TIZEN_DIST_P12`, `TIZEN_DIST_PASSWORD` và biến `ENABLE_TIZEN_SIGNING=true`; không tạo chứng chỉ, không hardcode mật khẩu.
- Kiểm tra cấu trúc YAML (145 dòng, 0 tab, có đủ `name:`, `on:`, `jobs:`): hợp lệ.

## 3. Phím Remote Samsung TV (`js/remote.js`, `js/app.js`, `README_tizen.md`)
- `tizen/js/remote.js`:
  - `registerTvKeys()` dùng `registerKeyBatch(keys)` (fallback `registerKey(keys[i])` bọc `try/catch`) cho đủ 10 phím: `MediaPlayPause` (10252), `MediaPlay` (415), `MediaPause` (19), `MediaStop` (413), `MediaRewind` (412), `MediaFastForward` (417), `ColorF0Red` (403), `ColorF1Green` (404), `ColorF2Yellow` (405), `ColorF3Blue` (406).
  - Ghi chú rõ `Return` (10009), D-pad (37–40), `Enter` (13) là phím hệ thống TV tự động gửi (không cần `registerKey`) và đã xử lý trong `onKeyDown`.
  - Bổ sung xử lý `403/404/405/406` trong `onKeyDown` gọi `handlers.onColorKey(colorName, code)`.
- `tizen/js/app.js`:
  - Bổ sung `handleColorKey(colorName, keyCode)` chuyển nhanh 4 mục thanh bên (`library` / `updates` / `browse` / `more`), đóng trình phát nếu đang mở và hiển thị gợi ý trên thanh thông báo toast.
- `tizen/README_tizen.md`:
  - Cập nhật sơ đồ thư mục (`tools/check_es5.mjs`, `ci/tizen-wgt.yml`), bảng phím remote (bao gồm `ColorF0-3` và `Media*`), hướng dẫn chạy `check_es5.mjs` và cơ chế CI `.wgt` chưa ký.

## 4. Kiểm thử Chrome Headless (`1920x1080`) & Ảnh chụp `r2_*.png`
- Phục vụ `tizen/` qua máy chủ HTTP cục bộ tạm thời bằng Node.js (đã tắt sạch cả HTTP server lẫn Chrome sau khi xong).
- Kiểm thử đơn vị `remote.js` trong `vm`: xác nhận `registerKeyBatch` nhận đủ 10 phím và nhánh fallback `registerKey` hoạt động khi `registerKeyBatch` ném lỗi.
- Kết quả chạy E2E Chrome headless (`1920x1080`, `0` lỗi console/network):
  - `r2_01_color_f0_library.png` (`425.363` B, MD5 `3e9a8913f6425121617a4dfa6377ac77`): Bấm `403` (`ColorF0Red`) → chuyển về **Thư viện Phim & Điện ảnh**, toast `Phím Đỏ (F0): Thư viện (mã 403)`.
  - `r2_02_color_f1_updates.png` (`163.427` B, MD5 `56680a7c85aac36d05471aee0385045d`): Bấm `404` (`ColorF1Green`) → chuyển sang **Cập nhật mới nhất**, toast `Phím Xanh lá (F1): Cập nhật (mã 404)`.
  - `r2_03_color_f2_browse.png` (`372.188` B, MD5 `d4237442f9d1dc79a5adea9f9f95b60b`): Bấm `405` (`ColorF2Yellow`) → chuyển sang **Duyệt Phim & Điện ảnh**, toast `Phím Vàng (F2): Duyệt (mã 405)`.
  - `r2_04_color_f3_more.png` (`142.391` B, MD5 `aab653966f6af541f9722c0dfa23679f`): Bấm `406` (`ColorF3Blue`) → chuyển sang **Thêm & Nhập sao lưu**, toast `Phím Xanh dương (F3): Thêm (mã 406)`.
  - `r2_05_player_media_playpause.png` (`450.894` B, MD5 `73fefe512c37a6754dc83691c2d0426d`): Mở phim và phát `sample_trailer.webm`, bấm `10252` (`MediaPlayPause`) → tạm dừng ở `00:04 / 00:10`, hiện OSD và huy hiệu `Đã lưu: 00:04`.
  - `r2_06_return_10009_detail.png` (`138.013` B, MD5 `9404829b13d83f494ea7339e771fc776`): Bấm `10009` (`Return`) từ trình phát → đóng trình phát và quay về trang chi tiết với nút `▶ Xem tiếp Tập 1 (00:04)`; bấm `10009` lần nữa → quay về **Thư viện**.
- Đã tự mở xem từng ảnh trong 6 ảnh `r2_*.png` bằng `read_file`: tất cả rõ nét, đúng màn hình và khác MD5.
