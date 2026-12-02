# YomiHub 0.6.3 – Tiến độ (lưu 20/11/2026 10:23)

## Trạng thái nhanh
- Phiên bản: `overlay/pubspec.yaml` = `0.6.3+56`. Ngưỡng so sánh: tag `v0.6.2` (đã fetch về máy).
- Bản dựng đầy đủ đang chạy: `jobs/pending/x063_build_main2.ps1` → `scripts/pipeline/run_063_main.ps1`.
  - Trạng thái: `audit/audit-0.6.3/release/main_build_status_063.txt`.
  - 09:58 sync OK → 10:09 test OK (11 phút) → đang `apk` → tv → wintest → win → pack → a6build → a6copy → verify.
- Autosave 063 đang chạy (dừng bằng `jobs/STOP_AUTOSAVE_063`).

## Đã làm xong (mã nguồn)
- **Tủ Sách Cá Nhân (MVP Phase 1)**: `overlay/lib/yomihub/bookshelf/` (logic, models, store, setting tile, ui/* do Antigravity /swarm 1 thiết kế).
  - Route `/bookshelf`, nút cạnh Booru, bật/tắt trong "Bật/Tắt tính năng & Nguồn mở rộng".
  - Có trong sao lưu và khôi phục; ẩn trên Android TV.
- **Sửa lỗi log (logs_12)** – tự chuyển qua Tor khi trang bị chặn (`YomiAutoTor`):
  - Áp dụng cho yêu cầu Dart (`YomiAutoTorClient` trong m_client), ảnh bìa và JVM/APK (`YomiAutoTorSelector` trong YomiVpn.kt + `jvmAutoTor`).
  - TorStallTracker có `pauseGap` (không tính thời gian treo nền là kẹt).
  - Gợi ý lỗi mới trong `ext_errors.dart`.
- **Hợp nhất**: chip "Đã hợp nhất · N nguồn" và bộ chọn tiện ích thành viên ngay trên danh sách chương.
- **Giao diện thích ứng** Mv2 (rail cho tablet/TV/Windows, card V2 trên TV có autofocus D-pad).
- **+46 liên kết Dự án GitHub** (không có công cụ tấn công). **+228 khóa i18n × 18 ngôn ngữ**, mỗi ngôn ngữ 1.955 khóa.
- **Kiểm chứng**: test yh_063_bookshelf (11) và yh_063_autotor đều đạt; `dart analyze lib` 0 lỗi; yh_049, yh_050 và yh_062_section_terms đạt.

## Tài liệu (Antigravity /swarm 2 – đã kiểm, đã tích hợp)
- `docs/index.html` và `docs/privacy.html` đã thay. Bản cũ lưu tại `audit/audit-0.6.3/release/*_062_backup.html`.
- `audit/audit-0.6.3/release/README_063.md`: sẽ thay `README.md` khi phát hành. 18/18 tên file tải về khớp với mẫu output 0.6.2.
- `audit/audit-0.6.3/release/YomiHub-0.6.3-changelog.md` là bản của Antigravity (VI + EN). Bản của Claude lưu ở `...changelog.claude.md`.

## Kiểm tra URL (f063_n01_urls)
- Đạt (200): GitHub, nguồn cập nhật Drive và MediaFire, toàn bộ kho tiện ích, các trang quét kho.
- Bị chặn hoặc chết – dùng để thử auto-Tor:
  - damconuong.ws, hentaivn.show: quá thời gian chờ.
  - animevietsub.nl, phimmoii.mom: lỗi DNS.
  - animevui.com/api: 404.

## Note 9 (adb serial 281038ac31217ece) – ĐANG VƯỚNG
- Windows nhận thiết bị (SAMSUNG Android ADB Interface OK) nhưng adb báo `offline` hoặc mất hẳn. Người dùng xác nhận đã tick "Luôn cho phép".
- Runner nhanh từng bị treo: job dùng `Start-Process -Wait adb start-server`, mà `-Wait` chờ cả tiến trình daemon con. Đã đóng cửa sổ runner; ensure_runners bật lại lúc 10:13.
- Job f063_d11_waitdev (≤12 phút) đang chờ thiết bị chuyển sang trạng thái `device`, khi đó tự mở scrcpy (`D:\yh\tools\scrcpy\scrcpy-win64-v5.0.1`, đặt `ADB` trỏ về adb của SDK).
- Hướng tiếp theo:
  - Thử adb đi kèm scrcpy, `adb kill-server`, hoặc đổi chế độ USB (MTP/PTP).
  - Thu hồi ủy quyền rồi cắm lại.
  - Kiểm tra tiến trình adb 32-bit lạ.

## Còn lại
1. Đợi bản dựng xong (kiểm tra status file), rồi cài APK arm64 lên Note 9.
2. Kiểm thử Note 9 có ảnh chụp và video: Tủ Sách, hợp nhất, auto-Tor (các trang bị chặn ở trên), Short Video, Booru, sao lưu Telegram. VPN kiểm ngoài app.
3. Kiểm AVD Android 6 / API 29 / API 34 (TV x86_64) và Windows (Setup.exe, portable, appxbundle).
4. Thêm mục 0.6.3 vào TECHNICAL_UPDATE_NOTES.md: Feature Check 43 mục, YomiHub Update 14 mục, lỗi, dòng thay đổi, công cụ, kết quả test.
5. Phát hành `release_063.ps1`, thay README, kiểm asset qua API, báo tiến độ tải lên.
6. Cập nhật Second Brain (04, 06, 09, 11, 12); dừng autosave; gửi thống kê so với 0.6.2 và các file cho người dùng.

## Bài học mới (đưa vào Second Brain)
- Dòng `# timeout:` của runner tính bằng **phút**, không phải giây.
- Không dùng `Start-Process -Wait` với `adb start-server`. Dùng `Start-Job` + `Wait-Job -Timeout`.
- Task Manager chạy với quyền nâng cao nên không nhận click điều khiển. Để gỡ runner treo: đóng cửa sổ cmd "YomiHub - tác vụ nhanh" qua thumbnail trên taskbar; ensure_runners bật lại trong ≤10 phút.
- Khi build báo "git không báo tệp overlay nào thay đổi", kiểm tra tag so sánh đã có trên máy chưa (`git fetch origin --tags`).

---
# Cập nhật 20/11/2026 13:05 (phiên 2 – Claude Opus 5.5)
## Trạng thái nhanh
- Dây chuyền **lần 5** `jobs/pending/x063_build_main5.ps1` (12:36): sync → test 12:42 ĐẠT (5') → **apk đang chạy** (bắt đầu 12:42) → tv → wintest → win → pack → a6build → a6copy → verify. Trạng thái: `release/main_build_status_063.txt`.
- Lần 2 (APK 10:58), 3, 4 đã dừng tay để thêm sửa; mã của lần 5 = overlay hiện tại.
## Đã làm phiên 2
- Quyền computer use (Antigravity, YomiHub, Cốc Cốc, GitHub Desktop, Phone Link full; VS Code, Android Studio, PowerShell, cmd, Explorer, Task Manager click).
- Antigravity /swarm 3 (`antigravity/BRIEF_swarm3_063.md`): `FEATURE_CHECK_063.md`, `LOG_COVERAGE_063.md` xong; @ext_fixer hết AI credits 10:58 (hạn mức làm mới 20/11 14:11).
- Sửa app (đều có test, analyze 0 lỗi): LNReader nhận trạng thái VPN/auto-Tor trong worker isolate (`yh_063_isolate_vpn_test`), trang Cập nhật nạp truyện bất đồng bộ, Đề Xuất lỗi mạng = INFO, bỏ log `logo.png`; **Thể Loại ⓘ** (TriState trong Group đọc thành Header) – sửa khi chuyển đổi + tự sửa bộ lọc đã lưu trong Isar (`yh_063_filter_genre_tristate_test` 3 ca).
- Repo tiện ích (commit CỤC BỘ, chưa push): `edf2fbd` Hako Novel/FikFap/Phimmoi (test node PASS 3/3), `9d4b588` Anime47 lọc thể loại `?genres=<id>` + meta 0.6.3. AVSub: mọi miền bị chặn DNS ở nhà mạng – không sửa được trong tiện ích.
- Kiểm Xiaomi 15T qua Phone Link (APK 10:58): Tủ Sách (thêm bộ, tập thiếu, tìm không dấu), DamCoNuong tải được, công tắc tự chuyển Tor, Hợp nhất (46 nhóm, chip "Đã hợp nhất · 2 nguồn"), Booru, nhật ký 0.6.3 không ERROR – ĐẠT. Ảnh `evidence/xiaomi/`.
- Changelog 0.6.3 thêm mục 4–7 (cần thêm dòng "tự sửa bộ lọc đã lưu" – đã gộp trong mục 4).
## Còn lại
1. APK lần 5 xong → gửi Xiaomi (Explorer /select → Chia sẻ → Xiaomi 15T) → kiểm **Thể Loại DamCoNuong** (ô chọn ✓/✗, lọc ra kết quả), Hako qua Tor, trang Cập nhật; xóa bộ thử "Thử nghiệm Claude" trong Tủ Sách.
2. Chủ dự án 11:48: "Kiểm thử trên Xiaomi, sau đó đẩy lên GitHub luôn" → push repo tiện ích + phát hành v0.6.3 (README ← `release/README_063.md`), kiểm API.
3. Windows Setup.exe / AVD nếu kịp; Second Brain 11/12 cuối đợt; dừng autosave (log git cho thấy autosave 063 không commit từ 06:38).

---
# Cập nhật 20/11/2026 13:55 (phiên 3 – Claude Opus 5.5)
- 13:15 nhận bàn giao (Second Brain 00/08/09/11/12/07, PROGRESS). Quyền computer use: ChatGPT(Codex), Phone Link, Antigravity, GitHub Desktop, Cốc Cốc, YomiHub (full); Explorer, VS Code, Android Studio, PowerShell (click).
- 13:20 **ChatGPT Codex /swarm 1** (`audit/audit-0.6.3/codex/BRIEF_codex_swarm1_063.md`): @code_reviewer, @notes_writer, @stats, @reviewer – xong 13:24 (`REVIEW_CODE_063.md`, `TUN_063_DRAFT.md`, `STATS_063_VS_062.md`, `REVIEW_SWARM1_CODEX.md`).
- 13:26 dây chuyền lần 5: APK xong (13:24) → 13:30 dừng ở bước tv (job f063_g03) để thêm sửa; APK lần 5 lưu `audit/audit-0.6.3/test_apk/build5/`.
- 13:28–13:40 sửa 9 lỗi theo REVIEW_CODE_063 (Tủ Sách: _save trả bool + nhập CSV hoàn tác/báo lỗi, khớp tên chính xác, cột Trạng thái đọc, addVolumes xóa wish, ctx.mounted ở 3 hộp chọn ảnh; auto-Tor: tối đa 1 lượt Tor, chỉ gửi lại POST khi lỗi DNS/TLS (`safeToResend`), worker snapshot thay thế tập host, tắt công tắc xóa cấu hình JVM, Kotlin `Cfg` bất biến; trang Cập nhật dựng lại cache mỗi lần phát). Test 23/23 ĐẠT (f063_g04), analyze 0 error/warning. Bộ lọc TriState heal chỉ áp cho nguồn Mihon → giữ nguyên.
- 13:44 **dây chuyền lần 6** (`jobs/pending/x063_build_main6.ps1`).
- 13:38–13:50 Xiaomi 15T (APK lần 5, chép qua `C:\Users\nguye\CrossDevice\Xiaomi 15T\storage\Download\` rồi mở bằng Quản lý Tập tin qua Phone Link › Apps): DamCoNuong Thể Loại là ô chọn, lọc Action ra kết quả; Hako tải danh sách + đọc chương (hợp nhất 2 nguồn); trang Cập nhật mở nhanh; nhật ký "Chỉ lỗi" chỉ có WARNING ảnh máy chủ ngoài – ĐẠT. Đã xóa bộ thử "Thử nghiệm Claude". Ảnh `evidence/xiaomi/x10–x14_b5_*`.
- 13:52 **đẩy Extension Repo** `da00bd1..9d4b588` (Hako/FikFap/Phimmoi/Anime47).
- Changelog 0.6.3: thêm mục 8 (9 lỗi sau rà soát) + tóm tắt 8 hạng mục (VI/EN).
- Bài học: cửa sổ Task Manager (quyền admin, luôn trên cùng) che màn hình và không nhận click → nhờ chủ dự án đóng; APK sang Xiaomi nhanh nhất = Copy-Item vào `CrossDevice\Xiaomi 15T\storage\Download` + mở bằng Phone Link › Apps › Quản lý Tập tin; nút Home/Back của Phone screen không ăn – dùng nút back trong app.
- 14:26 APK lần 6 xong (arm64 SHA256 CD5E57C3…, bản lưu `test_apk/build6/`); 14:28 tv → 14:59 wintest ĐẠT → 15:04 win.
- 14:51 **Note 9 vào lại adb** (`device`, SM-N960N Android 10) – cài APK lần 6 (0.6.2 2055 → 0.6.3 2056). Kiểm (ảnh `evidence/note9/n01–n19_b6_*`, video `v01_b6_tusach.mp4`, `v02_b6_vpn_nhatky.mp4`): khởi động + thanh điều hướng có "Tủ Sách" cạnh Booru; Tủ Sách thêm bộ mới, chạm tập 1/3 → cảnh báo thiếu tập 2 + "Thêm vào Cần mua", Chọn hàng loạt 1-5 → đủ 5 tập, Cần mua chỉ còn "Tập 6 – tập tiếp theo" (không còn tập 2); công tắc "Tự chuyển qua Tor khi trang bị chặn" bật → tắt → bật (checked true/false/true); nhật ký phiên: 0 ERROR, 1 WARNING (kho kohiden.xyz connection closed – vấn đề cũ). Đã xóa bộ thử "Tét Claude 063" (bàn phím Telex đổi "Test" thành "Tét").
- 15:25 Windows Setup.exe cài đè → 0.6.3+56, Tủ Sách trên Windows ĐẠT (`evidence/windows/w01_b6_setup_tusach.jpg`); log Windows 6 ERROR 404 (kho anymex/sugoi người dùng thêm).
- 15:55 dây chuyền lần 6 XONG (a6build 31', verify ĐẠT) – 18 tệp `output/0.6.3`.
- 15:56 commit + push `1cb297d` (README ← README_063, docs, TECHNICAL_UPDATE_NOTES, Second Brain). `/audit/` bị .gitignore (như 0.6.2) – không đẩy.
- 15:57–16:04 **GitHub Release v0.6.3**: 19/19 asset, kiểm kích thước SUCCESS; API `releases/latest` = v0.6.3 (19 asset), tải APK 200, Pages index/privacy 200, README 19 link v0.6.3.
- **XONG 0.6.3.**
- 19:23 chủ dự án: "Bổ sung thêm tính năng mới trên Trang Chủ" → `docs/index.html` thêm mục "Có gì mới trong 0.6.3" (5 tính năng mới + 6 dòng sửa lỗi/cải tiến, link changelog/Release), cập nhật thẻ Tủ Sách (chọn hàng loạt, Cần mua tự xóa, tập tiếp theo, sao lưu), Kho tiện ích (Thể Loại 3 trạng thái, huy hiệu Cập nhật 0.6.3), Tiểu thuyết (LNReader dùng VPN/Tor); nav "Có gì mới" trên cả index + privacy. Bản cũ `backup/manual/*.1925.html`. Kiểm HTML 0 lỗi thẻ, xem trước desktop/mobile (Chrome headless). Commit `3f7b5a6`, GitHub Pages đã cập nhật (19:30).
- 20:07–20:44 **Website 4 trang** (chủ dự án 20:07 + 20:12 "chia việc cho Antigravity và ChatGPT Desktop", 20:29 "thêm trang chỉ chứa link bản cài, chia cho Antigravity và Codex"):
  - Brief: `audit/audit-0.6.3/web/BRIEF_web_063.md`, `BRIEF_web_antigravity.md`, `BRIEF_web_codex.md`, `BRIEF_web_download.md`.
  - Antigravity /swarm (2 đợt, Gemini 3.8 Flash, không hết credits): thiết kế "trang sách mở" – dải banner gradient #5a2cb6→#2371e1→#00bda6, logo icon-512, menu mấu đánh dấu trang, View Transitions + prefetch, Be Vietnam Pro tự lưu trữ; `web/antigravity/`, `web/antigravity_dl/`.
  - Codex /swarm (2 đợt): 17 chương Hướng Dẫn + `SOURCES_guide.md` (63 dòng có bằng chứng tệp:dòng) + `HOMEPAGE_FIXES.md` (12 câu sai, đã áp 11); nội dung trang Tải Về 18 tệp – dung lượng/SHA-256 khớp API Release 18/18 (`web/codex_dl/CHECK_dl.md`).
  - Claude ghép (`web/merged/` → bản cuối), sửa: SHA mẫu của Antigravity là giả → thay bằng SHA thật của Codex; thêm nút Chép SHA cho 18 tệp; dung lượng tệp nhỏ (byte/KB); bỏ nhãn IN HOA; tràn ngang mobile ở privacy (URL trong code); "phiên bản" lặp ở hero Tải Về. Kiểm: HTML 0 lỗi thẻ, 4 trang × (1280/390/tối) không tràn, TOC 17 + tìm kiếm, gợi ý thiết bị Android, nút Chép, privacy giữ nguyên văn 19/19 đoạn.
  - `docs/` (bản cũ `backup/manual/docs_2040/`), README thêm link Tải về + Hướng dẫn; commit `80c0b8e`; GitHub Pages 200 cả 4 trang + assets, index 0 link tải, download 18 link, guide 17 chương.
  - Lưu ý: 20:27–20:29 thư mục tạm /home/claude/web của Claude bị thay bằng tệp không rõ nguồn (có download.html, chỉ đọc) sau khi container khởi động lại – không dùng, dựng lại từ kết quả trên máy.
- **20:50–21:20 Website song ngữ VI/EN** (chủ dự án): Codex dịch index/download/guide → hết hạn mức (mở lại 21/11 01:16); Antigravity: nút VI|EN + site.js từ điển + 4 trang VI, phần 2: en/privacy + REVIEW_en_pages (không lỗi) + GLOSSARY_en. Claude ghép `web/merged_i18n/`, sửa versionPrefix, placeholder, tràn 390px; Playwright 8 trang OK; docs cũ → `backup/manual/docs_2120/`; README link English; commit `93c9bbf`; Pages 200 cả 8 trang. Second Brain 03/07(27–29)/09/10/12 + TUN §6.
