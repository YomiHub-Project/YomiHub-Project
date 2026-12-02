# Báo cáo kiểm chứng độc lập Phần F đợt 3 — YomiHub 0.6.7 (`REVIEW_067_r3.md`)

- **Người kiểm chứng:** `@verifier`
- **Thời điểm kiểm chứng:** 26/11/2026 22:57–23:10 (GMT+7)
- **Phạm vi:** Kiểm chứng độc lập toàn bộ sản phẩm F1 (`@web_writer`) và F2 (`@player_profiler`) theo `BRIEF_COMMON_067.md`, `BRIEF_antigravity_067_r3.md` và chỉ thị `#24`.

---

## Tổng kết kết quả: **7/7 HẠNG MỤC ĐẠT**

| Hạng mục | Phạm vi kiểm tra | Kết luận | Tóm tắt bằng chứng kiểm chứng độc lập |
|---|---|---|---|
| **1. Phạm vi `YomiHub-Project`** | `git status -sb`, `patches_067_r3/` | **ĐẠT** | Antigravity không sửa tệp nào trong `overlay/`; 4 bản vá `.diff` chỉ lưu trong `patches_067_r3/`, không áp. |
| **2. Phạm vi `Yomi-Website`** | `git status -sb`, SHA-256 tệp khóa | **ĐẠT** | Chỉ sửa đúng 6 tệp HTML (`index`, `download`, `guide` VI+EN); `privacy.html`, `en/privacy.html`, `site.css`, `site.js`, `wp-export/`, `tools/` nguyên vẹn 100%. |
| **3. Link `v0.6.7`, `data-pat`, README** | `download.html`, `en/download.html`, `README_067_draft.md` | **ĐẠT** | Khớp 100% bảng gói `YomiHub-0.6.7-changelog.md`, 18 `data-pat` chuẩn, 0 SHA-256 giả, có khối Samsung TV & link WordPress. |
| **4. Quét bí mật & chuỗi cấm** | Toàn bộ tệp F1 + F2 | **ĐẠT** | `0` mật khẩu/token/secret (`NO_SECRETS_FOUND`); `0` chuỗi `"Kiritokmn Extension Repo"` (`NO_KIRITOKMN_FOUND`). |
| **5. Hợp lệ HTML & neo `#samsung-tv`** | 6 tệp HTML `Yomi-Website` | **ĐẠT** | Cân bằng thẻ mở/đóng `6/6` (`0` lỗi), `0` trùng `id`, `id="samsung-tv"` khớp giữa `guide.html` và `en/guide.html`. |
| **6. Ảnh chụp website `web_shots/r3_*.png`** | 8 ảnh PNG (`1366x900` & `390x844`) | **ĐẠT** | Đã mở xem 8/8 ảnh bằng `read_file`, 8 MD5 khác nhau, ảnh thật rõ nét; khối Samsung TV mới không đè chữ. |
| **7. Phân tích F2 & `git apply --check`** | `PLAYER_STALL_067.md`, 4 tệp `.diff` | **ĐẠT** | Trích log `<= 3` dòng/chỗ khớp `logs_17.txt`, `tệp:dòng` khớp mã nguồn, có phương pháp đo; `git apply --check` từng tệp và gộp 4/4 đều `EXIT=0`. |

---

## Chi tiết kiểm chứng từng hạng mục

### 1. Kiểm tra `git status -sb` trên `YomiHub-Project`
- Không có bất kỳ tệp nào trong `overlay/` bị Antigravity sửa ở Đợt 3; các thay đổi trong `overlay/` thuộc phần của Claude (dây chuyền 0.6.7) và Phần E1 đã nghiệm thu ở Đợt 2.
- Toàn bộ sản phẩm F1/F2 trên `YomiHub-Project` nằm gọn trong `audit/audit-0.6.7/antigravity/` (`README_067_draft.md`, `NOTES_web_writer.md`, `web_shots/r3_*.png`, `PLAYER_STALL_067.md`, `NOTES_player_profiler.md`, `patches_067_r3/*.diff`).

### 2. Kiểm tra `git status -sb` & tệp khóa trên `Yomi-Website`
- `git -C "d:\A.I Project\A.I Project - YomiHub Project\Yomi-Website" status -sb`: chỉ đúng 6 tệp được sửa:
  - `M download.html`, `M en/download.html`, `M guide.html`, `M en/guide.html`, `M index.html`, `M en/index.html`
- Đối chiếu SHA-256 đầu/cuối Đợt 3 các tệp khóa:
  - `privacy.html`: `B916CD6E8610` (không đổi)
  - `en/privacy.html`: `313C6D59BA0D` (không đổi)
  - `assets/site.css`: `9EACD3308756` (không đổi)
  - `assets/site.js`: `C6701BBEFB01` (không đổi)
  - `wp-export/`, `tools/`: không có tệp nào bị sửa hay thêm mới.

### 3. Đối chiếu liên kết `v0.6.7`, `data-pat` và `README_067_draft.md`
- **`download.html` & `en/download.html`:** Kiểm tra đủ **18/18** thẻ `<a data-pat="...">` đều trỏ `releases/download/v0.6.7/...` và giữ nguyên mẫu `{v}` cho các tệp theo phiên bản (`YomiHub-{v}-arm64-v8a.apk`, `YumiHub-Android-TV-{v}-*.apk`, `YumiHub-SamsungTV-{v}.wgt`, `YomiHub-{v}-windows-x64-*.{exe,appxbundle,zip}`, `SHA256SUMS-{v}.txt`, `YomiHub-{v}-changelog.md`, cùng 3 tệp phụ cố định `YomiHub-RootCA.cer`, `Install-YomiHub.bat`, `Install-YomiHub.ps1`), khớp 100% bảng gói trong `audit/audit-0.6.7/release/YomiHub-0.6.7-changelog.md`.
- **Không bịa SHA-256 giả:** `0` chuỗi hex 64 ký tự xuất hiện trong cả 6 tệp HTML và `README_067_draft.md` (giữ trạng thái chờ xác minh `Chờ SHA-256 v0.6.7`).
- **Khối Samsung TV (Tizen 4.0+) — bản xem trước:** Có trên cả `download.html` / `en/download.html` (`#samsung-tv`), `guide.html` / `en/guide.html` (`#samsung-tv`), và `README_067_draft.md` (`#samsung-tv`), nêu rõ chưa có gói ký sẵn, link mã nguồn `https://github.com/YomiHub-Project/YomiHub-Project/tree/main/tizen`, tên gói `YumiHub-SamsungTV-0.6.7.wgt` và cài qua Developer Mode.
- **`README_067_draft.md`:** Có badge `v0.6.7`, **19** liên kết `releases/download/v0.6.7/...`, mục **Có gì mới ở 0.6.7**, mục Samsung TV (Tizen 4.0+), giữ nguyên link GitHub Pages và bổ sung link WordPress `https://yomihubproject.wordpress.com/`.

### 4. Quét bí mật & chuỗi `"Kiritokmn Extension Repo"`
- Chạy `Select-String` trên toàn bộ 6 tệp HTML `Yomi-Website`, `README_067_draft.md`, `NOTES_web_writer.md`, `PLAYER_STALL_067.md`, `NOTES_player_profiler.md` và 4 tệp `.diff`:
  - Bí mật/token/keystore/mật khẩu: [DA-AN] (`0` kết quả).
  - Chuỗi `"Kiritokmn Extension Repo"`: **`NO_KIRITOKMN_FOUND`** (`0` kết quả).

### 5. Kiểm tra hợp lệ HTML (`Yomi-Website`)
- Kiểm tra bằng script Node.js trên cả 6 tệp HTML:
  - `index.html`: `tag_stack=0`, `dupIds=0`.
  - `en/index.html`: `tag_stack=0`, `dupIds=0`.
  - `download.html`: `HTML_NON_SVG_STACK=0`, `dupIds=0`, `samsung_tv_id=true`.
  - `en/download.html`: `HTML_NON_SVG_STACK=0`, `dupIds=0`, `samsung_tv_id=true`.
  - `guide.html`: `tag_stack=0`, `dupIds=0`, `samsung_tv_id=true`.
  - `en/guide.html`: `tag_stack=0`, `dupIds=0`, `samsung_tv_id=true`.

### 6. Kiểm tra trực quan 8 ảnh `audit/audit-0.6.7/antigravity/web_shots/r3_*.png`
Đã tự mở xem toàn bộ 8 ảnh bằng `read_file` và kiểm tra MD5 không trùng:
1. `r3_01_index_desktop.png` (`488,095` B, MD5 `55A7F7BF18E3B886DDB30C6399FB53E8`): Trang chủ VI 1366×900, hiển thị đúng `Bản 0.6.7` và mục `Có gì mới trong 0.6.7`.
2. `r3_02_index_mobile.png` (`224,102` B, MD5 `F90799D5B7BE99841DF4BE729812C36B`): Trang chủ VI 390×844, bố cục gọn, không tràn ngang.
3. `r3_03_download_desktop.png` (`289,598` B, MD5 `DE41DEC622575E46D419D466D8C66E51`): Trang tải về VI 1366×900, có thẻ chọn nhanh thứ 4 `Samsung TV (Tizen)`.
4. `r3_04_download_mobile.png` (`118,379` B, MD5 `0F3296C8E6100863A6C6F503D64DEB9B`): Trang tải về VI 390×844, thẻ nền trắng xếp dọc sạch sẽ *(hiển thị `0.6.6` do `site.js` gọi live GitHub API `releases/latest` hiện còn là `v0.6.6`)*.
5. `r3_05_guide_desktop.png` (`197,547` B, MD5 `3DAEFA2C0A22D1A5CD3F6D8E85194B9D`): Trang hướng dẫn VI 1366×900, hiển thị chương `Samsung TV (Tizen)` cùng mục lục bên trái.
6. `r3_06_guide_mobile.png` (`60,824` B, MD5 `D6204FBFC5BF773C2EC25C2829AC6BA0`): Trang hướng dẫn VI 390×844, không tràn ngang, chân trang sạch.
7. `r3_07_download_samsung_desktop.png` (`145,513` B, MD5 `C31D487D3DEE5461DDB936121BB401AF`): Khối mới `Samsung TV (Tizen 4.0+) — bản xem trước` hiển thị rõ nét, không đè chữ *(ghi chú quan sát: 3 hàng Windows có sẵn bên dưới như `Gói .appxbundle`, `YomiHub-RootCA.cer`, `Install-YomiHub.bat` bị chật cột 240px do `assets/site.css` đang khóa từ trước)*.
8. `r3_08_en_index_desktop.png` (`496,477` B, MD5 `B0C6627059D4949C746B667D1F4A7CC4`): Trang chủ EN 1366×900, hiển thị `Version 0.6.7` và `What’s new in 0.6.7`.

### 7. Kiểm chứng F2 (`PLAYER_STALL_067.md` & `patches_067_r3/*.diff`)
- **Đối chiếu `logs_17.txt`:** Mọi trích dẫn đều `<= 3` dòng/chỗ và khớp chính xác từng số dòng trong `audit/audit-0.6.7/input/logs_17.txt` (đã đọc kiểm `335, 341, 945, 947, 954, 955, 1019, 1020, 1023, 1024, 1026, 1028, 1030, 1034`).
- **Đối chiếu mã nguồn (`tệp:dòng`):** Đọc trực tiếp xác nhận `overlay/lib/modules/anime/anime_player_view.dart:1475-1526` (`_querySeekable` gọi `p.getProperty('seekable')` lặp trong `_yhCoordinateResume`) và `overlay/lib/modules/anime/widgets/mobile.dart:1113-1123` (`mobilePrimaryButtonBar` gọi `getEpisodeIndex()` 3 lần + `getEpisodesLength()` 1 lần). Báo cáo có đủ bảng xếp hạng 6 giả thuyết và phương pháp đo trước/sau (`FrameTiming`, `YomiPerf._beat`, `Server Switch Latency`, kịch bản Note 9 / Android 16 / Windows).
- **Kiểm tra `git apply --check` độc lập trên 4 tệp diff (chỉ đọc, không áp vào `overlay/`):**
  - `01_observe_seekable_no_sync_ffi.diff`: `EXIT=0`
  - `02_cache_episode_nav_mobile_controls.diff`: `EXIT=0`
  - `03_skip_redundant_font_write_and_db_churn.diff`: `EXIT=0`
  - `04_dedup_stop_before_open_on_switch.diff`: `EXIT=0`
  - Gộp cả 4 tệp (`git apply --check 01..04`): `EXIT=0`
