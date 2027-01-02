# Nhật ký phiên làm việc

Mỗi phiên thêm một mục MỚI Ở CUỐI: ngày · phiên bản · tác nhân – yêu cầu – đã làm – kết quả – tiếp theo. Chi tiết kỹ thuật ở `TECHNICAL_UPDATE_NOTES.md`; tệp này chỉ là dòng thời gian ngắn.

## Tóm tắt các phiên trước 18/11/2026 (theo TECHNICAL_UPDATE_NOTES)
- **25–26/10** · 0.3.9–0.4.1 – Tạo ghi chú kỹ thuật + AGENTS.md; sửa lỗi log, Cloudflare, Brotli; đóng gói Windows/Android/TV đầu tiên.
- **28–29/10** · 0.4.3–0.4.4 – Sửa hồi quy DNS, ảnh bìa lịch sử, app tự đóng khi bật Tor; Booru App, Rclone/MediaFire, Health Connect; còn lỗi cửa sổ trắng Windows.
- **30/10–01/11** · 0.4.5–0.4.7 – Telegram chia phần, splash 5 s morph vuông→tròn, tách APK TV; kiểm thử Xiaomi 15T, Note 9.
- **02–03/11** · 0.4.9–0.5.0 – Chạy tiện ích vBook (QuickJS), kiểm tra cập nhật nhiều nguồn; hết cửa sổ trắng; TV bỏ Comic/Novel/Play Books/Booru.
- **03–06/11** · 0.5.1–0.5.3 – Thư mục cục bộ, quyền Android 7–10, sao lưu nhanh; 29 tiện ích chuyển sang Kiritokmn Extension Repo.
- **10–13/11** · 0.5.5–0.5.6.1 – Hàng đợi ghi Isar; Thư viện gộp 4 mục, giao diện Cũ/Mới; sửa VPN V1–V8; APK Android 6.0 riêng.
- **14–15/11** · 0.5.7 – Sửa log 12–14/11 (Null check tab, Tor kẹt snowflake, Cloudflare); Shiori, Yomikiru/Yomihon; tạo Second Brain (14/11); điều phối nhiều tác nhân (bài học hạn mức).
- **17/11** · 0.5.8 – 11 nhóm sửa lỗi/tính năng (MangaDex stream, Isolate diff chương, Health Connect 14+, sao lưu Booru, i18n 18 ngôn ngữ); gom thư mục `audit/`.

## 18/11/2026 · 0.5.9 · Claude Opus 5.5 (Cowork, điều phối) + Google Antigravity
- **Sáng (phiên trước)**: sửa log 16–18/11 (mục 1–11 ghi chú kỹ thuật): Isar unsendable, chọn nhầm APK android6, DNS kiểm tra cập nhật, Tor nhớ cầu nối, Cloudflare cùng đường mạng, treo Thư viện, log video không thoát, nhãn log mỗi dòng, Google Sign-In → Drive, chọn mục sao lưu Booru, +258 liên kết GitHub. Antigravity /swarm 1–2: sửa 7 tiện ích, báo cáo kho/nguồn cập nhật.
- **11:19–12:10**: tiếp tục từ log phiên trước; xin quyền điều khiển máy; giao Antigravity /swarm 3 (README, rà lang/NSFW 196 nguồn, đối chiếu 29 kho). Chủ dự án đăng nhập GitHub/Google Cloud trong trình duyệt tích hợp → bật GitHub Pages (`docs/`), OAuth "In production". Cài bản phát hành 0.5.9 lên Note 9, log sạch lỗi Isar. Bật autosave 3 phút (yêu cầu chủ dự án).
- **12:48**: dây chuyền dựng xong (APK ×3, android6 ×3, TV ×3, Windows ×4, verify). **13:51**: thử Setup.exe cài đè trên Windows 11 – ĐẠT.
- **13:57–14:17**: chủ dự án xác nhận → push Extension Repo (`c919f87`), phát hành **GitHub Release v0.5.9** (19 tệp, khớp kích thước); Antigravity /swarm theo dõi 40 s, Claude 10 phút.
- **14:22–15:05**: cập nhật kiến thức; dừng autosave; gom `build_*.ps1` vào `build/`; tạo `04_cong_cu_su_dung.md`, Second Brain thành thư mục bắt buộc đọc (AGENTS/CLAUDE/GEMINI.md).
- **15:39–16:05**: About GitHub (Website + chính sách); trang chủ Pages viết lại đầy đủ tính năng, favicon = icon app, nút tải từng bản (tự trỏ bản mới nhất).
- **16:12–16:38**: đưa lên **APKPure**: chủ dự án đăng ký "Kiritokmn" (Cốc Cốc, Cloudflare chặn trình duyệt tích hợp); Claude tạo `com.yomihub.app`, mô tả EN + VI, 6 ảnh (2:1), ảnh nổi bật, Mature 17+, tải APK arm64 → gửi duyệt 16:36.
- **21:32–21:50**: tổ chức lại Second Brain 00–10 rồi 00–12 (thêm bàn giao, nhật ký phiên).
- **Tiếp theo**: chờ APKPure duyệt; chuẩn bị 0.6.0 theo mục "Còn mở" ở 11-D.

## 19/11/2026 · 0.6.0 · Claude Opus 5.5 (Cowork 09:02–11:40, rồi claude.ai + máy tính 11:45–) + Google Antigravity
- **Sáng (09:02–11:40)**: đọc log 16–19/11 + 2 Excel; sửa lỗi log (trang Cập nhật treo, CBHentai đổi URL, ảnh Kotatsu 127.0.0.1, Tor, Health Connect, thông báo android6); Sao lưu Google Drive (logo G), Savior quét link video, Short Video +7 trang, kho Salmanbappi/Secozzi, 5 thay đổi Mangayomi v0.9.96, i18n; test 28/28. Máy quá tải (PC Manager, 3 PowerShell quét đệ quy của Antigravity). Bật dây chuyền 11:33.
- **11:45** phiên mới nhận bàn giao: dây chuyền trượt bước test (5 test gắn cứng 0.5.x) → sửa test; sửa regex AppxBundle `0.5.9.0` trong `build_060.ps1`.
- **12:39** chủ dự án yêu cầu: mọi lựa chọn trong bộ lọc tiện ích thành ô chọn → `filter_checkbox.dart`, `FilterWidget` thành StatefulWidget (sửa luôn lỗi "mục bộ lọc không chọn được"), Kotatsu/Aniyomi dùng ô chọn; test 8/8. Dừng bản dựng cũ, dựng lại: test 942/942 → apk 34' → tv 30' → wintest (lần 1 trượt yh_055 chập chờn, lần 2 ĐẠT) → win → pack → a6build → verify XONG 15:04.
- Note 9: bộ lọc ô chọn MangaDex + nguồn APK ĐẠT (ảnh evidence/note9 01–14). Windows portable: mở được, bộ lọc ô chọn ĐẠT.
- **14:08** chủ dự án yêu cầu giao Antigravity qua /swarm: đợt 3 (@device_tester + @doc_writer) – kiểm thử sơ sài → đợt 4 làm lại có ảnh: Kotatsu ô chọn, Cập nhật, Google Drive, gợi ý kho ĐẠT; changelog EN dùng được.
- **15:25** phát hành GitHub Release v0.6.0 (19 tệp).
- **15:29** Release `v0.6.0` 19/19 asset khớp; bàn giao (11-E), dừng autosave.
- **15:38–16:12** theo yêu cầu chủ dự án: README viết lại theo mẫu Standard (The Documentation Compendium); sắp xếp toàn bộ `.ps1` → `scripts/{lib,runner,setup,pipeline,sync,build,packaging,release,autosave}` (sửa đường dẫn, tác vụ Windows runners, kiểm verify + khởi động lại runner); gỡ `scripts/lib/yh_defines.ps1` khỏi GitHub (giữ cục bộ, `.gitignore`); logo/ảnh → `assets/logo`, `assets/screenshots`, icon trang chủ → `docs/assets`; `.bat` → `scripts/setup`, `scripts/build`, `scripts/runner`. Lưu toàn bộ vào Second Brain (00, 03, 04, 05, 06, 08, 09, 10, 11, 12).
- **Tiếp theo (0.6.1)**: xem 11-E.

## 19/11/2026 tối · 0.6.1 · Claude Opus 5.5 (claude.ai + máy tính, 17:08–) + Google Antigravity
- **17:12** yêu cầu 0.6.1 (2 Excel + tệp đánh giá repo). Tóm tắt yêu cầu, hỏi 4 câu → chủ dự án chọn: Windows "tùy bạn" (→ Win 10/11 x64), 3 APK như 0.6.0, dọn thư mục + BUILDING.md, giao diện Mangayomi mới trên nhánh riêng.
- **17:18** chủ dự án: xin đủ quyền (đã cấp), giao Antigravity /swarm, tự lưu 5 phút → autosave_progress_061 (lần đầu không chạy vì Start-Process không bọc ngoặc kép đường dẫn).
- **17:25** /swarm 1 (kho tiện ích + nguồn cập nhật) – xong ~17:40, có mã HTTP thật.
- **17:27** dọn repo `git rm --cached` (6.136 → 2.500 tệp theo dõi), BUILDING.md.
- **17:29** chủ dự án bổ sung: bộ lọc ô chọn chọn nhiều + Thể loại DamCoNuong → sửa MihonInvoker.kt (KeiSource), `_convertFilters`, `multi_select_search.dart`.
- 17:45–18:09: chứng chỉ Let's Encrypt (kohiden), Google Drive 2 tùy chọn, Short cho mọi tiện ích, GIF Viewer, i18n 324 bản dịch, trang chủ ↔ chính sách, README nháp, 5 kho gợi ý; mọi test ĐẠT.
- **18:10–18:11** dây chuyền 0.6.1 (lần 1 lỗi sync do tag v0.6.1) → lần 2 chạy: test 950/950, apk, tv, win, pack, a6build…
- **18:40–18:56** Note 9 mất adb → chủ dự án cắm lại, `adb kill-server` mới thấy. Kiểm Note 9 (Short-all, Drive 2 tùy chọn, GIF Viewer, DamCoNuong qua Tor) ĐẠT; trang DamCoNuong bị nhà mạng chặn.
- **20:03** chủ dự án: giao thêm /swarm 2 (kiểm README/changelog/link bằng mã). Windows Setup.exe cài đè 0.5.9 → 0.6.1 ĐẠT, GIF Viewer + Drive trên Windows ĐẠT.
- **20:08** chủ dự án: tự lưu 3 phút/lần.

- **20:31** phiên mới nhận bàn giao (đọc Second Brain 00→12, AGENTS, ghi chú 0.6.1): dây chuyền xong 20:20, /swarm 2 ĐẠT; so 43 tệp overlay ↔ bản dựng giống hệt.
- **20:36–20:53** AVD Android 6.0: 2 lần hết giờ do `ANDROID_SDK_ROOT` sai SDK → sửa, máy ảo lên 41 s; APK android6 cài + chạy ĐẠT (ảnh evidence/avd6).
- **20:38** chủ dự án: xin đủ quyền (máy tính + phát hành GitHub), giao Antigravity /swarm 3 (theo dõi Release + kiểm link sau phát hành).
- **20:43** README + trang chủ sang v0.6.1 (autosave đẩy `37771d5`). **20:54–21:05** phát hành GitHub Release v0.6.1: 19/19 tệp khớp; xác minh API độc lập.
- **20:55–21:05** APK TV x86_64 trên AVD API 34 (dọn 4 emulator thừa): chỉ Phim & Điện ảnh – ĐẠT (ảnh evidence/avdtv).
- **21:10** ghi chú kỹ thuật mục 16–21, Second Brain 03/04/05/11/12; dừng autosave 0.6.1.
- **Tiếp theo (0.6.2)**: xem 11-F.

## 19–20/11/2026 · 0.6.2 · Claude Opus 5.5 (claude.ai + máy tính, 22:05–) + Google Antigravity
- **22:05** yêu cầu 0.6.2 (log 16–19/11 + 2 Excel). Tóm tắt, chủ dự án 22:11 "Đồng ý toàn bộ" (Windows 10/11 x64), giao Antigravity /swarm, tự lưu 5 phút.
- **22:12–22:16** quyền máy tính; script `*_062`, `pubspec 0.6.2+55`, autosave_062 (5 phút).
- **22:16** /swarm 1 (giao diện Mangayomi 0.9.96 + bộ lọc mới) – dừng lượt phân tích cũ của Antigravity rồi "Send Now"; xong 22:32.
- **22:20–22:35** giải stack log bằng symbols_061 → lỗi văng bool→double (PageStorage ExpansionTile) – sửa `YomiFilterStorageScope`, test + đối chứng mã cũ tái hiện lỗi. Sửa bộ lọc không tải, Kotatsu CDN Cloudflare, nhãn log, pending_062.
- **22:35–22:50** tích hợp bộ lọc mới (sửa classifier 4 ca trượt), giao diện YomiHub New Version (theme, nav nổi, thẻ bìa); i18n 35 chuỗi × 18.
- **22:43** chủ dự án: /swarm 2 dịch theo ngôn ngữ Aniyomi/Nekoyomi/Kotatsu → 52 mã xong 00:04; Claude tích hợp 48 (bỏ ceb, eo, jv, nn).
- **22:57** dây chuyền lần 1 (test 979/982 – 3 test nhãn cũ) → sửa → 23:16 lần 2 (test 981/982, yh_017 mạng) → 23:24 chạy tiếp từ apk; apk xong 00:05, tv đang chạy.
- **23:13** chủ dự án cho phép tự đẩy GitHub + Release khi xong. **23:19** lịch kiểm tra 1h31. **00:03** giao thêm /swarm 3 (Feature Check, README/changelog, tên mục 48 ngôn ngữ).
- **00:08** chủ dự án: lưu tiến độ ngay → commit + push.
- **Tiếp theo**: kiểm Note 9 với APK arm64; tích hợp /swarm 3; dựng lại lần cuối (có 48 ngôn ngữ); kiểm Windows/AVD 6/TV; phát hành v0.6.2.

## 20/11/2026 · 0.6.2 (tiếp) · Claude Opus 5.5 (claude.ai + máy tính, 00:21–06:50) + Google Antigravity
- **00:21** chủ dự án: kiểm tiến độ, xin đủ quyền (máy tính + GitHub), giao Antigravity /swarm, tiếp tục. Đọc Second Brain 00→12, AGENTS, mục 0.6.2; cấp quyền computer use 00:26.
- **00:22–00:28** duyệt /swarm 3; giao /swarm 4 (Note 9 + đối chiếu log). **00:29** tên 3 mục cho 48 ngôn ngữ + test. **00:30** dừng dây chuyền cũ (chưa có 48 ngôn ngữ), **00:40** dựng lại lần cuối.
- **00:42** Antigravity hết AI credits (Argon) → đổi Gemini 3.8 Flash, gửi lại 00:44; worker hết credits lần 2 ~01:05 sau kịch bản 4; @log_analyst xong (25 nhóm lỗi, không còn lỗi mã cần sửa ngay).
- **00:46 / 01:53 / 02:39** dây chuyền dừng 3 lần (test gắn cứng 18 ngôn ngữ; `yh_055` chập chờn; thiếu changelog) → sửa, chạy tiếp từng phần; verify XONG 03:34.
- **01:52–02:24** Claude kiểm APK cuối trên Note 9 (bộ lọc cũ/mới, hồi quy văng, Polski, Drive). **03:07** Windows Setup.exe cài đè ĐẠT. (Máy không phản hồi ~03:10–06:00.)
- **06:04–06:30** AVD Android 6 ĐẠT; AVD TV cài + màn hình chờ (máy ảo mất do xung đột adb). **06:38–06:45** phát hành **GitHub Release v0.6.2** (19/19 tệp), `latest` = v0.6.2.
- **Tiếp theo (0.6.3)**: xem 11-G và ghi chú 0.6.2 › 18.

## 20/11/2026 · 0.6.3 · phiên 2 · Claude Opus 5.5 (claude.ai + máy tính, 10:29–) + Google Antigravity
- **10:29** chủ dự án gửi `logs (12).txt` + 3 Excel (thêm `Ke_Hoach_App_Quan_Ly_Tu_Sach_Ca_Nhan.xlsx`): kiểm tiến độ, xin đủ quyền (máy + GitHub), /swarm cho Antigravity, tiếp tục. Đọc Second Brain 00→12, AGENTS, ghi chú 0.6.2, `PROGRESS_063.md` (phiên 1 sáng nay đã làm Tủ Sách, auto-Tor, giao diện thích ứng, dây chuyền lần 2 đang chạy).
- **10:33** quyền computer use; **10:37** /swarm 3 (log + Feature Check + sửa tiện ích). Note 9 adb offline → **10:46** chủ dự án: kiểm thử trên Xiaomi 15T qua Phone Link; **11:17** dùng Phone Link gửi file.
- **10:58–11:20** sửa 4 lỗi app theo `LOG_COVERAGE_063.md` + test; dừng dây chuyền lần 2, dựng lần 3.
- **11:20–11:45** Xiaomi: gửi APK qua Chia sẻ → Xiaomi 15T, cài đè, kiểm Tủ Sách, DamCoNuong, VPN, nhật ký ĐẠT.
- **11:28/11:53/12:24** chủ dự án báo Thể Loại vẫn ⓘ → sửa chuyển đổi TriState (dựng lần 4) → phát hiện bộ lọc đã lưu trong Isar → tự sửa khi đọc (dựng lần 5, 12:36).
- **11:55–12:38** repo tiện ích: Anime47 (`?genres=<id>`), commit cục bộ cùng Hako/FikFap/Phimmoi; AVSub bị chặn DNS.
- **13:04** chủ dự án: lưu tiến độ → commit + push.
- **Tiếp theo**: xem `audit/audit-0.6.3/notes/PROGRESS_063.md` mục "Còn lại".

## 20/11/2026 · 0.6.3 · phiên 3 · Claude Opus 5.5 (claude.ai + máy tính, 13:15–) + ChatGPT Codex
- **13:15** chủ dự án: phân tích tiến độ các phiên trước, xin đủ quyền (máy + GitHub), giao ChatGPT Desktop – Codex bằng /swarm. Đọc Second Brain 00/07/08/09/11/12 + PROGRESS; quyền computer use 13:17.
- **13:20** Codex /swarm 1 (rà mã, nháp ghi chú, thống kê, kiểm duyệt) – xong 13:24. **13:28–13:40** sửa 9 lỗi theo REVIEW_CODE (Tủ Sách, auto-Tor, trang Cập nhật), test 23/23. **13:30** dừng dây chuyền lần 5 (bước tv), **13:44** dựng lần 6 (bản phát hành).
- **13:38–13:50** Xiaomi 15T (APK lần 5) ĐẠT: Thể Loại DamCoNuong, Hako, trang Cập nhật, nhật ký. **13:52** đẩy Extension Repo `9d4b588`.
- **14:26** APK lần 6 xong; Phone Link đòi cấp lại quyền chiếu màn hình (chưa cấp). **14:51** Note 9 vào lại adb → kiểm APK lần 6 (Tủ Sách hàng loạt + Cần mua, công tắc Tor, nhật ký 0 ERROR) có ảnh + 2 video.
- **15:04–15:25** tv/wintest/win/pack xong; Windows Setup.exe cài đè 0.6.2 → 0.6.3+56, Tủ Sách có trên Windows ĐẠT. TECHNICAL_UPDATE_NOTES mục 0.6.3 thêm Phiên 3 + Tổng hợp; Second Brain 04/06/09/11/12.
- **15:55–16:05** dây chuyền lần 6 XONG → commit `1cb297d` (README ← README_063) → **GitHub Release v0.6.3** 19/19 asset (kiểm API + tải APK 200 + Pages) → Second Brain 11 mục I, `6bc0b13`.
- **19:23** chủ dự án: thêm tính năng mới lên Trang Chủ → mục "Có gì mới trong 0.6.3" (`3f7b5a6`).
- **20:07–20:44** website: 20:07 thêm trang Hướng Dẫn + menu chuyển liền mạch 3 trang, nền tảng logo + banner; 20:12 chia việc Antigravity (thiết kế) + Codex (nội dung 17 chương, soát Trang Chủ); 20:29 thêm trang Tải Về chỉ chứa link bản cài (Antigravity khung + menu 4 mấu, Codex nội dung 18 tệp + đối chiếu Release). Claude ghép, sửa SHA mẫu giả, nút Chép, tràn ngang; Playwright kiểm; `80c0b8e`; Pages 200 cả 4 trang.
- **20:46** chủ dự án: cập nhật A.I Brain → 03, 04, 06, 07 (quy tắc website 22–26), 09, 10, 11, 12.
- **Tiếp theo (0.6.4)**: xem `TECHNICAL_UPDATE_NOTES.md` 0.6.3 › 4 "Còn mở"; mỗi bản mới cập nhật `download.html` (href, dung lượng, SHA) + "Có gì mới" trên Trang Chủ.

- **20:50–21:20** chủ dự án: website song ngữ Việt / Anh cho 4 trang, chia ChatGPT Desktop + Google Antigravity. Codex dịch index/download/guide rồi hết hạn mức → Antigravity nhận nốt privacy EN + rà soát + bảng thuật ngữ. Claude ghép nút VI | EN + hreflang vào 4 trang EN, sửa chuỗi phiên bản, placeholder ô tìm cả 2 ô, tràn 390px; Playwright 8 trang × 1280/390/tối + kiểm giữ #anchor, nhớ lựa chọn, dải gợi ý; sao lưu `docs` → `backup/manual/docs_2120/`; README thêm link English; `93c9bbf`; Pages 200 cả 8 trang (en/download 18 link, en/guide 17 chương).

## 21/11/2026 · 0.6.4 · phiên 2 · Claude Opus 5.5 (claude.ai + máy tính, 19:33–) + Google Antigravity
- **19:33** chủ dự án gửi log 13 + 3 Excel: phân tích tiến độ, xin đủ quyền, /swarm chia Antigravity + Codex, lưu phiên 5 phút/lần cho cả 3. Đọc Second Brain 00→12, AGENTS, ghi chú 0.6.4, PROGRESS (dây chuyền lần 2 đang dựng TV).
- **19:40–19:46** quyền computer use; Antigravity hết credits (cả Claude Sonnet 5.5), Codex hết hạn mức; autosave 064b (5 phút, gồm ghi chú tác nhân).
- **19:55** chủ dự án bỏ Codex → Claude rà mã (0 lỗi Cao/TB), soạn trang chủ 0.6.4 VI/EN nháp, pending_065.
- **20:04** /swarm 4 (8 nguồn + 48 ngôn ngữ) – xong 20:45. **20:52** Note 9 adb về device sau khi đóng Samsung DeX; cài 0.6.4. **20:59** /swarm 5 (Note 9 S1–S7 + nháp Hướng Dẫn) – xong 21:37.
- **20:44–21:16** Windows Setup.exe cài đè 0.6.4+57; Tủ Sách thanh tin NXB khớp 4 tin Kim Đồng, ẩn/hiện lại tin ĐẠT; AMAK 404 → 0.6.5. **21:01** chủ dự án: 48 ngôn ngữ phụ để 0.6.5, xong thì đẩy GitHub.
- **21:39** dây chuyền XONG → changelog bổ sung + SHA → website/README `f569ed5` → Extension Repo push 21:47 → Release v0.6.4 (21:46–).
- **Tiếp theo (0.6.5)**: 11-J.

## 24–25/11/2026 · 0.6.5 · Claude Opus 5.5 (claude.ai + máy tính) + Google Antigravity + ChatGPT Codex + GitHub Copilot
- **24/11 chiều–tối**: tóm tắt yêu cầu 0.6.5, chủ dự án chọn Windows 10/11 x64, đồng ý phát hành; /swarm 3 bên (Codex: LOG/FEATURE/README; Copilot: REVIEW; Antigravity: i18n 65 ngôn ngữ ×2 đợt). Sửa overlay theo log 14/15 + sheet (xem TECHNICAL_UPDATE_NOTES "0.6.5"). Dropbox app YomiHub (icon 64/256 qua Chooser, Apply for production cần tài khoản test → chủ dự án tự điền).
- **25/11 00:30–02:40**: Dropbox (Cốc Cốc), gộp 2 376 bản dịch, Copilot REVIEW_r3 (49 điểm, 2 nghiêm trọng – Claude kiểm rồi sửa N1/N2/V1/V5/V6/PERF), dựng lần 1 (02:41).
- **02:50–05:15**: test yh_053 (repo mới) → dựng lại; Antigravity vòng 1 nộp ảnh chữ tự dựng → không nhận; phát hiện logo TV ô vuông → icon-glyph.
- **06:42** máy khởi động lại → BUILD_LOCK treo → gỡ; **07:55–08:05** vòng 2 Antigravity chạm mù TikTok/TeamViewer trên Note 9 → STOP_DEVICE, Claude tự kiểm Note 9 (uiautomator theo nhãn); phát hiện bộ lọc Quốc Gia không nhận "Type: Manga/Manhwa/Manhua" → sửa.
- **09:35–09:50** Copilot REVIEW_r6 + RELEASE_PRECHECK (repo mặc định script sai, comic/mã ngôn ngữ) → sửa, đồng bộ vào build+buildwin khi main4 đang test.
- **09:46–11:38** dựng main4 (1044/1044 test, verify OK, SHA 17/17); kiểm thử ảnh thật: Note 9 (Claude), TV/Windows/Android 6 (Antigravity) – Claude xem từng ảnh.
- **12:06–12:16** docs/README/Second Brain → commit `dc850f3` → **Release v0.6.5** (19 tệp, kích thước khớp) → Pages download VI/EN 200, 38 link v0.6.5.
- **Tiếp theo (0.6.6)**: copilot/patches_066 (V2–V4, V8–V15), che bí mật JSON/header, A7 sao lưu hiển thị Danh Mục, Microsoft client ID (OneDrive dựng sẵn), nhãn sheet ảnh màn hẹp, Dropbox production (chủ dự án).

## 25–26/11/2026 – YomiHub 0.6.6 (Claude Opus 5.5 + Antigravity + Codex + Copilot)
- **21:14–22:40**: phạm vi lỗi log 16, ApkBridge/MES, phần dở 0.6.5, Tủ Sách; chia 4 phần (/swarm). Copilot hết credit, Codex hết lượt (21:57); Antigravity r1–r3 (kho, vBook, UI che nút 19 mục, review 14 điểm, i18n 65 ngôn ngữ). Claude áp và sửa các bản vá hỏng (review_02/03/04, ui_02).
- **22:40–23:01**: Antigravity cũng hết quota → Claude tự làm UI-11/15–19 + 3 khóa A7×65; a08 analyze 0 lỗi, test đạt.
- **23:01–03:28**: dựng 3 lần (test yh_057_t4 theo nền tảng; pack ghi cứng +58) → 17 gói, SHA 17/17.
- **00:16–00:45** Antigravity r4 review 7 tệp UI (1 TB → r4_01 để bản sau). **01:32** Note 9 ĐẠT. **02:57** chủ dự án dừng điều khiển máy tính; **05:51** "Tiếp tục" → Claude kiểm AVD TV/Android 6 bằng job adb, đẩy repo tiện ích `8cfe2be`.
- **06:19–07:05**: Release v0.6.6 (19 asset), README + Pages VI/EN 0.6.6.
- **07:25–09:00 (26/11) hotfix Windows**: Kiệt báo MES vẫn lỗi, muốn tích hợp sẵn → chạy thử java của gói: JVM từ chối cờ chẩn đoán → thêm `-XX:+UnlockDiagnosticVMOptions`; Setup.exe nhúng nhầm `.zip` không có MES → bước `win` nhúng MES v1.1.1 vào mọi gói, bỏ `-full.zip`; dựng lại Windows 0.6.6+60 (08:00–08:36), kiểm `/capabilities` 200 từ gói; thay 3 asset Windows + xoá `-full.zip` trên Release v0.6.6; README/docs/changelog/Second Brain cập nhật, đẩy lên GitHub.

## 26/11/2026 – 0.6.7 (Claude Opus 5.5, claude.ai + máy tính; Antigravity đợt 1–2; Codex đợt 1)
- 21:00–21:40 brief + chia việc; Codex (log/issues/feature check + bản vá i18n), Antigravity (Tizen Web App `.wgt` ES5, kho tiện ích, kế hoạch test thiết bị).
- Sửa: ảnh `content://`, bộ ngắt máy chủ ảnh, kho tiện ích đổi tên `YomiHub-Extension-Repo`, FetchGate + nguồn chết DNS, xem trước sao lưu theo lô, chốt vị trí xem khi trình phát lỗi, chuỗi win_diag; Antigravity đợt 2 (22:13–22:23) Issue #2 (ID + phiên bản nguồn trong log, kho lỗi cụ thể khi kiểm tra cập nhật) + `check_es5.mjs` + workflow `.github/workflows/tizen-wgt.yml` + phím ColorF0–3.
- Website: chuyển sang `Yomi-Website` (6298e94, 50364aa, fe2a9e6); WordPress 8 trang giống hệt giao diện GitHub (22:00–22:20).
- 22:34 dây chuyền `run_067_main` (bước test → verify) chạy; `.wgt` chưa ký 716 KB ở `audit/audit-0.6.7/release/tizen/`. IP máy tính 192.168.1.x (Wi-Fi) cho test TV Samsung; chưa có Tizen Studio/chứng chỉ Samsung.
- 23:00–23:40 Codex r2 (rà mã: 1 Cao + 4 TB) + Antigravity r3 (website 0.6.7, PLAYER_STALL) → Claude sửa/áp, dừng dây chuyền cũ, dựng lại (main3 hỏng yh_054 chuỗi chữ ký, main4 hỏng yh_055 ngẫu nhiên lúc máy cài Tizen, main5 đạt 00:26–03:15).
- 00:05–00:56 Samsung TV UA55MU6500 (Tizen 3.0): cài Tizen Studio 6.1 + gói Samsung (UAC chủ dự án bấm), chủ dự án tạo chứng chỉ (author + distributor), `tizen install-permit` → cài + mở YumiHub thật. 00:56 chủ dự án yêu cầu đưa `.wgt` lên Release, ghi rõ chỉ cài được trên TV có DUID trong chứng chỉ.
- 02:41–03:35 AVD TV (lần 2 đạt) + Android 6 đạt, push a6ddf31, Release v0.6.7 (19 tệp), Yomi-Website 64da0da + WordPress 8 trang, README 0.6.7.

### 06/12/2026 (Claude Opus 5.5 + Google Antigravity) – 0.6.8
- 00:16–09:23 dựng lần 1 (a6build hỏng khâu kiểm MANIFEST jnilibs23 → sửa, verify lại XONG 09:23). 00:28–01:22 Note 9 N9_01–11. 00:30 giao Antigravity r4 (Tizen/TV/A6); Antigravity đứng 00:34–09:22, gửi lại.
- 09:23–10:58 Windows WIN_01–09; Antigravity tìm 2 lỗi TV; Claude sửa TV + tên plugin + UA; dựng lần 2 (10:58).
- 11:50 Kiệt đồng ý phát hành. 12:20 Note 9 xác nhận sửa. 12:52 pack hỏng (Setup mở). 13:09 dựng lần 3 + sửa r5 (phụ đề TV, sao lưu không quyền). 13:22 cài .wgt lên TV Samsung thật (IP mới .19). 14:34 dựng XONG; Antigravity r6 ĐẠT.
- 14:57–15:04 Release v0.6.8 (lần 1 lỗi `$h`), post-release: latest OK, README, Issue #2 đóng. 15:10 tests/0.6.8 lên GitHub. 15:15 xoá output/0.6.7, audit-0.6.7, scratch.
- 15:31 D?NG PHI�N: t?t t�c v? Windows 'YomiHub runners', 2 runner (STOP/STOP_FAST), autosave, adb/sdb, AVD, Gradle/Kotlin daemon, MES th?; kh�ng c�n l?ch h?n Claude. Phi�n sau: Enable-ScheduledTask 'YomiHub runners', xo� jobs\STOP, jobs\STOP_FAST r?i ch?y ensure_runners.

### 08–09/12/2026 (Claude Opus 5.5 + Google Antigravity) – 0.6.9
- 14:11 chủ dự án giao 0.6.9: Android 6+, TV, Tizen, Windows 10/11 x64 (Win7/x86/ARM ghi giới hạn); sửa Programs & Features và gỡ cài đặt; dùng swarm Antigravity; tự lưu 5 phút.
- 21:00–22:10 sửa lỗi + test 8/8, rà installer theo Antigravity r1, Tizen 5 bản vá (sửa bộ chọn nguồn giả), đồng bộ `source/` 7 repo plugin.
- 22:02–00:23 dây chuyền `run_069_main` (sync → test → apk → tv → wintest → win → pack → a6build → a6copy → verify) đều exit 0.
- 23:30–00:20 Windows:
  - tìm và sửa 2 lỗi Setup (khoá DLL khi cài đè, lối tắt tên tiếng Việt)
  - cài đè khi app mở ĐẠT, Programs & Features ĐẠT
  - phát hiện registry ảo MSIX của Claude Desktop
- 00:20–00:35 AVD Android 6 ĐẠT; AVD TV giao diện sạch, phát video không kết luận được; Samsung TV tắt.
- 00:36 tests/0.6.9 lên GitHub (37a4779); 00:36 bắt đầu Release v0.6.9.

## 11/12/2026 · 0.7.0 · Claude (máy dựng, Remote Control) – thử Windows, sửa lỗi chặn, phát hành
- 05:41 nối lại sau khi dây chuyền chết theo bản cập nhật ngầm của Claude Desktop (00:37). Chạy lại win/pack/a6/verify bằng WMI. Note 9: sửa `invalid_grant` của Google Drive, đạt.
- 06:40 chủ dự án đồng ý đóng 0.6.9. Setup 0.7.0 cài đè đạt; Google Drive mở trình duyệt. **Lỗi chặn:** đóng app để lại tiến trình chiếm CPU (`exit(0)` treo) → TerminateProcess, test 6/6.
- 07:02–08:44 dựng lại win, pack, verify, rồi apk, tv, pack (lỗi vì cửa sổ Setup tôi mở, đã đóng và chạy lại), a6build, a6copy, verify: tất cả exit 0. Thử lại Windows: đóng app 0,1–0,2 s, zip đạt, appx cần admin. 08:33 chủ dự án xác nhận Cài đặt › Ứng dụng hiện 0.7.0.
- 08:48–09:05 Release v0.7.0 (19 asset, digest khớp, latest), README, 7 repo plugin, tests/0.7.0, Yomi-Website (`c4b513d`), dọn 0.6.9 vào `_to_delete`.
- Tiếp theo: WordPress 0.7.0 (sau khi xử lý menu Yomi-VPN), appx do chủ dự án cài, .wgt khi TV bật, 0.7.1.
- 09:20 dọn nền: STOP_AUTOSAVE_070, dừng Gradle daemon của dây chuyền, adb kill-server. Runner để nguyên vì không do phiên này mở. Việc chờ chủ dự án: appx (admin), WordPress (menu Yomi-VPN), Samsung TV, xoá hẳn `_to_delete/0.6.9_sau_phat_hanh_070`. Để 0.7.1: chương của nguồn chưa bật.

## 13/12/2026 – YomiHub 0.7.1 (10:56–17:52)
- Phát hành v0.7.1 (20 tệp) + README + tests/0.7.1 + tests-archive zip + Yomi-Website (b13f585). Dây chuyền cuối 16:19, đóng gói lại 17:05 vì sửa changelog.
- Kiểm: Windows cài đè/portable/phát phim ĐẠT; Note 9 phát Đảo Hải Tặc 1180 tới hết ĐẠT; AVD Android 6 lõi ĐẠT; AVD TV ẩn mục không phải phim ĐẠT; Samsung TV chưa cài (.wgt chờ Developer mode).
- Antigravity: r1 13 bản vá (4 hồi quy đã sửa), r2 i18n/changelog/review/AVD script (2 lỗi đã sửa), r3 dừng (hoãn 0.7.2), r4 tài liệu phát hành (đã duyệt, sửa SHA sau đóng gói lại).
- Để dành 0.7.2: thông báo che phim + nút Thông báo; lần mở phim đầu qua proxy có thể lỗi; danh sách chương đánh dấu cũ; MP4 trực tiếp qua DoH. Xem 11 mục O.
- Dọn máy 17:48–17:52 theo đồng ý: xoá 7,4 GB bản cũ/tệp tạm (đã kiểm có trên Releases).
- 20:44 chủ dự án yêu cầu tắt hết tác vụ nền: tắt Task Scheduler '\YomiHub runners', STOP_AUTOSAVE_071 + dừng tiến trình autosave/watchdog, adb/sdb kill-server, tạo jobs\STOP + STOP_FAST (2 bộ chạy việc thoát). Không còn lời nhắc YomiHub nào của Claude. Phiên sau: bật lại task 'YomiHub runners' + xoá jobs\STOP, STOP_FAST trước khi giao job; ghi chú này chưa được đẩy lên GitHub (autosave đã tắt) – commit ở đầu phiên sau.

## 14/12/2026 – YomiHub 0.7.2 (15:35– , Claude Opus 5.5 điều phối + Google Antigravity /swarm r1, r2)
- 15:35–15:51 nhận yêu cầu 0.7.2, tóm tắt + 2 lượt chốt (Windows x64 + thử ARM64; kiểm từng mục sheet; logo A; bố cục mẫu mặc định + công tắc; Lịch sử theo thư viện). Mọi quyết định: `audit/audit-0.7.2/input/REQUEST_072.md`.
- 16:00–16:35 nút Thông báo + chặn thông báo đè, logo A (96 tệp), Mẫu Thư Viện / Mẫu Extension, trình phát (thử lại proxy, khung lỗi, MP4 qua DoH), Issue #3 mục 2. Áp Antigravity r1 (I, L, T). Kiểm c1–c4 (sửa lỗi biên dịch bản vá).
- 16:06 kiểm Note 9 kết nối theo yêu cầu.
- 16:39–17:02 kiểm c5–c8: 5 tệp test hỏng → sửa (timer, 2 bản vá kho không khớp, errno 32, schema Isar, marker vBook); áp Antigravity r2 (7 bản vá rà mã + Tizen + i18n 65 ngôn ngữ); sửa hộp danh sách chương (việc tồn 0.7.1). c6/c7/c8 ĐẠT.
- 17:03 khởi chạy dây chuyền `run_072_main.ps1` (WMI, PID 28704).
- **17:21 phiên 2** (chủ dự án gửi log 6 + 4 sheet, xin đủ quyền, /swarm Antigravity, lưu 5 phút, nhắc 1 giờ): đọc Second Brain, PROGRESS, r3; quyền computer use cấp 17:28; sửa changelog theo r3/W; /swarm r4 (P/W/D) 17:30; dây chuyền lần 2 đang dựng apk.
- **17:21–23:10 phiên 2 (Claude Opus 5.5 + Antigravity r3–r5):** Note 9 N1–N12 ĐẠT; Windows phát hiện logger tràn ngăn xếp regex → sửa (dựng lần 3), RoPhim vẫn `Stack Overflow` → bỏ 7 provider `async*` (dựng lần 4, vẫn lỗi) → ghi Đã biết; 22:19 chủ dự án "chia việc cho Antigravity" → r5: nhóm X tìm ra `flutter_qjs` promise polling đệ quy (Claude xác nhận mã), D chạy AVD A6 + TV ĐẠT, P bản vá 05–06. 22:28 chủ dự án xin lại đủ quyền (sau dừng khẩn cấp 22:19). 22:29–22:39 đóng gói lại (changelog) + `.wgt`; 22:44–22:52 Release v0.7.2 20/20; README, tests/0.7.2, Yomi-Website; dọn 4,6 GB; tắt autosave + lịch nhắc. Bàn giao: 11 mục P.

## 15/12/2026 – YomiHub 0.7.3 (phiên 1 08:08–11:36, phiên 2 12:16–, Claude Opus 5.5 điều phối + Antigravity r1–r3 + GitHub Copilot r1–r3)
- Phiên 1: sửa văng trình đọc chương 0 trang, áp pending_073 00–06, Antigravity r1 (14 bản vá) + r2 (i18n, R/01, tài liệu), Copilot r1 (5 bản vá: ghi vị trí trình phát bất đồng bộ…), bỏ nút "Bộ lọc" đầu Thư viện; dây chuyền lần 1–5; Note 9 N1–N6. Antigravity hết credits 09:28.
- Phiên 2 (chủ dự án gửi lại log + 4 sheet, xin đủ quyền, /swarm chia đều Antigravity + Copilot, tự lưu 5 phút, nhắc 1 giờ, xong tự đẩy GitHub): 12:22 cấp quyền computer use + toàn màn hình; Copilot r2 (C3/C4, trả trong chat vì phiên chỉ đọc) + r3 (C5 thống kê, C6 nháp ghi chú); sửa 6 câu README/changelog; bản vá C4 để `pending_074`. 13:03 dây chuyền lần 6 xong. Note 9 N10, Windows W1–W3, Tizen `.wgt` ký. Antigravity r3 (13:51, Gemini còn ~4–8%) chạy AVD A6 + TV: lần 1 có 4 ảnh sai nhãn (Duyệt thay trình đọc, Thư viện thay Cài đặt/Sao lưu) → Claude bắt làm lại → lần 2 ĐẠT. 14:14 Release v0.7.3 (20 tệp). Website: download VI/EN điền SHA + trang chủ mục "Có gì mới 0.7.3".
- 12:43 yêu cầu quyền cho Setup.exe bị ngắt khi worker khởi động lại → xin lại 13:50; sau khởi động lại, cờ clipboard + toàn màn hình mất → phải xin lại.
- 14:14–14:24 Release v0.7.3 20/20 (digest khớp 19/19 tệp output), post_release (latest, README 6f76376), Yomi-Website 69356e3. 14:27 tắt autosave/AVD/lời nhắc. 14:27 chủ dự án: "xoá bản cũ luôn, giữ file quan trọng, lưu vào A.I Brain" → xin quyền xoá, xoá ~9 GB (0.7.2, symbols 0.6.0–0.7.1, qa*, _to_delete*, 37 tệp apk/so/aar/tar trong audit) → quy tắc ở 07. 14:40 cập nhật toàn bộ Second Brain 00–13 (13 mới viết).

## 15/12/2026 – YomiHub 0.7.3.1 (phiên 15:13–16:15 + phiên 16:19–22:45, Claude Opus 5.5 + GitHub Copilot r1–r3; Antigravity hết credits tới 20/12)
- Yêu cầu chủ dự án: (1) logo = đúng `YomiHub.png`/`YomiHub_result.ico` theo sheet kích thước, giữ nền trắng, không vẽ lại; (2) gộp Thông báo vào Hoạt động; (3) trang tiện ích mẫu mới mất nút Cài đặt; (4) mất nút Short; nâng 0.7.3.1. 16:20 "có 1 phiên đang làm dở, cứ thế làm tiếp"; 19:38 quy tắc chỉ xoá tệp đã có trên GitHub; 21:06 hỏi tự lưu 5 phút (vẫn chạy).
- Phiên 2: phát hiện bản vá Copilot r1 áp sau sync → dựng lại; Copilot r2 (lỗi huy hiệu TV) + r3 (logo trong app); Claude thấy logo trong app (7 chỗ glyph tô màu) và màn chờ (phóng 1,14 cắt mép) vẫn sai → sửa; lần 5 hỏng 2 test onboarding cũ; lần 6 hỏng a6build do đợt dọn 14:38 xoá đầu vào Android 6 → khôi phục .so (SHA MANIFEST) + dựng lại AAR (`scripts/build/a6_cp_remap.py`); lần 7 = bản phát hành (pack hỏng 1 lần do trình cài còn mở).
- Kiểm: Note 9 N1–N8, Windows cài đè, AVD TV + Android 6 – ĐẠT. 22:22–22:38 Release v0.7.3.1 20/20 (digest 18/18), README, Website 043a256, tests/0.7.3.1. 22:41 xoá 26 tệp bản cũ sau khi khớp digest GitHub.

## 23–24/12/2026 – YomiHub 0.7.4 (Claude Opus 5.6 + Google Antigravity; không dùng GitHub Copilot)
- Yêu cầu chủ dự án: các dòng của YomiHub Update và Feature Check, Issue #3 và #4, Windows 10/11 x64. 24/12 22:37 "Xong việc thì nhớ phát hành ứng dụng lên GitHub".
- Dựng tới r22 (mã d29f264b). Lỗi kẹt logo khi mở lại app trên Android sửa ở r21; YouTube không chạy tiếp sau hình trong hình sửa ở r22.
- Kiểm r22: Note 9, Android 14, Android 6, Android TV (máy ảo), Windows 11 – kết quả và mục chưa thử ở `audit/audit-0.7.4/claude/MAY_AO_074.md`.
- 23:18–23:27 Release v0.7.4 (id 496342899): 20 tệp, SHA-256 trên GitHub khớp từng tệp. Kho tiện ích giữ 0.1.3; 0.1.4 để ở issue của kho, chủ dự án tự cập nhật sau.

## 28/12/2026 - YomiHub 0.7.5 (Claude + Google Antigravity r1-r8 + GitHub Copilot r1-r5)
- Bắt đầu 08:50: nhánh `wip/0.7.5-may` gộp sạch `origin/main` + PR 10 (`cadc9528`). Chia việc: Claude (giao diện, Cập nhật tất cả, TheSubtitleDB, ghép, dựng, thử, phát hành); Antigravity và Copilot theo BRIEF.
- 09:30-09:55: ghép Antigravity r2 (`F.patch`), r3 (`H` 20 tệp nút bị che, `I` giữ vị trí cuộn) và Copilot r2 (`K`, `F` huỷ yêu cầu TV, `G` thông báo lỗi nguồn TV). Viết `ext_install_log.dart`, đổi `make_web_075.py` sang 0.7.5. Sửa 3 test cũ (`yh_052`, `yh_054`, `yh_057_p8f`) và 6 test của bản vá mới (51/51 đạt, analyze 0 lỗi). Kiểm APKPure 09:33: chủ dự án đã đăng nhập, bản đang phát hành là 0.7.0 (16/12), chờ sau Release để tải `arm64`. Đóng gói `.wgt` 0.7.5 lúc 09:53 (5.557.821 byte, SHA tạm `0cf5ba8d...f69c`). Tizen ES5, bridge 19/19, `detail_cancel`, `source_errors` chạy tốt. Đo nguồn TV trên PC: 26 nguồn chạy cùng lúc có 16 chạy và 6 báo 502 do nghẽn (đo riêng 4/4); tổng theo changelog 22/31 nguồn không phải 18+ chạy được, 9 nguồn hỏng phía trang nguồn hoặc kết nối.
- 10:05-10:52: dựng APK lần 1 hỏng Rust do thiếu `YH_MINGW`, đã thêm vào `run_075_main.ps1`. Cửa sổ dựng dính chế độ Select, chủ dự án bấm Esc để chạy tiếp (bài học: lần sau thêm `-WindowStyle Hidden`). Viết README/TODO/CONTRIBUTING theo mẫu Standard (`make_readme_standard.py`) và Brain 18 (69/69 đường dẫn có thật). Đóng Copilot r3 (treo, chạm 95% hạn mức). Antigravity r4 xong (sửa 7 câu sai tài liệu và 7 chỗ `BUILDING.md`).
- 11:05-12:00: thử Note 9 bản dựng lần 1, phát hiện YouTube 403 câm ~22 s, thanh bên màn ngang đè nhãn, lỗi `eval/mihon/service.dart` xin trang 2 trước (`page + 1`), và tiểu thuyết sang chương bị thanh trạng thái đè/tắt giữ sáng. Sửa các lỗi trên, ghép thêm Antigravity r5 (25 mục N, nhóm O) và 14 `AlertDialog` scrollable + `isolate_service.dart`. Dựng thử `arm64` (18 phút): trên Note 9 bản 12:00, AnimeXin trang 1 đúng, YouTube 403 chuyển trình phát web có tiếng sau ~11 s, thanh bên đủ 6 mục không đè chữ, tiểu thuyết giữ sáng và không bị đè dòng đầu.
- 12:17-12:57: soát 10 trang Thêm và 15 trang Cài đặt trên Note 9; sửa Thống kê chậm, nút nổi (`YhBottomAction` 6 màn), dịch thêm chuỗi ở 66 JSON (2.357 khoá), thẻ cắt chữ cuộn ngang, tải trước chương tiểu thuyết kế. Dừng lượt dựng 12:03, chạy lại `sync,apk,tv` lúc 12:23 (analyze 0 lỗi); `apk` xong 12:57 (34 phút, 3 bản). Đính chính lúc 14:00: ghi chú 12:58 nói Note 9 "đang khoá màn hình" là sai; máy không đặt khoá (`deviceLocked=0`).
- 14:05-14:36: trên bản 12:50, máy ảo Android 14 kiểm cài đè, log lỗi cài/nguồn rỗng, ComicK đọc/tải/ngoại tuyến (148/160 khi tắt mạng), tiểu thuyết, YouTube, Booru, Tủ Sách CSV, PDF, EPUB, sao lưu 3,7 MB, Tor toàn thiết bị, màn ngang. Máy ảo Android TV 14 (bản 13:xx) kiểm cài đè và các màn chính. Sửa trong overlay: màn đen sau trình phát web, thư viện quay mãi ở engine thứ hai, nút nổi 4 màn, thanh trên PDF/EPUB, tab chồng nhau, tương phản TV, chuỗi tiếng Anh. Lượt `run_075_main` (13:58) hoàn tất `test` lúc 14:06 (7 phút). Note 9 bản 12:50 thấy Thống kê >45 s (4.377 bộ, 82.536 chương), sửa `getMangaIdsByReadState` đọc 1 lượt + lưu số cũ (`yh_075_statistics_test` 1/1). Sau khi chủ dự án cấp quyền toàn màn hình (14:31), gửi Antigravity r6 (P, Q, S) và Copilot r4 (R). `apk` mới xong 14:35 (29 phút); cài đè Note 9 thấy Thống kê còn 2,1 s, 5 số khớp, engine thứ hai tự khởi động lại. Phát hiện lỗi mới do sửa nút Đọc: `BottomSelectBar` bị lộ trên trang chi tiết -> sửa `clipBehavior` (`yh_075_select_bar_test` 1/1), cần dựng lại `apk` và `tv`.
- 14:45-15:18: xử lý xong Antigravity r6 và Copilot r4; sửa `get_html_content` (chống tải lặp), `yh_tabs` (136 -> 150), `yh_on_accent`, 4 chỗ changelog, `library_hub_bar.dart` (`yh_075_hub_bar_test` 4/4, accent/select 3/3, analyze sạch). Copilot r5 xong (chỉ ca biên). Antigravity r7 xong T, U, V (còn verifier). Rút bài học 14:59: không quét nhiều tệp khi Gradle đang dựng trên ổ D (hàng đợi đĩa tăng lên 31). `tv` xong 15:08 (33 phút), `win` bắt đầu 15:08:29 (đang dựng Rust lúc 15:18). Giao Antigravity r8 (whatsnew, nội dung Release, Brain 11/12).
- 15:18-20:26: sửa Lập chỉ mục tải xuống, phim bị chặn tên miền, trình phát web; dựng lại toàn bộ. Điện thoại 46 phút, Android TV 23 phút, Android 6.0 34 phút, Windows 12 phút, đóng gói 13 phút.
- 17:40-20:50: kiểm bản cuối trên Note 9, Windows, Android 14, Android 6, Android TV và Samsung TV giả lập. 1.557 bài đạt, 2 bài bỏ qua, 0 bài hỏng; `dart analyze` toàn bộ mã: 0 lỗi, 191 cảnh báo nhẹ (phần lớn là mã thừa), 77 gợi ý. Chi tiết: `tests/0.7.5/RESULTS_075.md`.
- 20:51 28/12/2026: Release `v0.7.5` (id 500944414, 20 tệp), README, web `5b7b03a`, 7 kho plugin. APKPure: bản arm64 gửi 28/12, chờ duyệt. Dọn máy: đã xoá gói 0.7.4 và bản chép 0.7.5 trùng (khớp SHA-256 với GitHub, 3,4 GB). Giữ `output/0.7.5`, `output/0.7.4_thu`, `D:\yh\qa074_*`, `D:\yh\qa075win` và ảnh thử có dữ liệu riêng trong `audit/audit-0.7.5/evidence`.

## 31/12/2026 - YomiHub 0.7.6 (Claude + Google Antigravity /swarm r1-r9 + GitHub Copilot r1)
- Phạm vi chủ dự án chốt sáng 31/12: Windows chỉ 10/11 x64 (ba gói) và bản ARM64 thử; để sau giao diện Mangayomi 0.9.96, Isar 4, tách hẳn 7 plugin; ảnh từ điện thoại thật vào kho riêng.
- Chính: máy chủ web và máy chủ thường dùng chung một trình phát, trang web giấu sau vòng xoay tới khi phim sẵn sàng; chặn quảng cáo theo AdBlock/uBlock; Hình trong hình cho phim nhúng; tải đúng mức nét; tải HLS fMP4 và DASH. Chi tiết: `TECHNICAL_UPDATE_NOTES.md` mục `0.7.6`.
- Kho tiện ích 0.1.6.2 phát hành trước ứng dụng (sửa AVSub, Anime47), Issue 9 đã trả lời và để mở.
- Chủ dự án nhắc trong phiên: thanh tiến trình nằm dưới; hộp "xem tiếp" của AVSub không được che phim; dùng trình phát của ứng dụng; giữ quyền điều khiển máy tới hết phiên; tạm dừng Microsoft Store; không cần thử `.appxbundle`; tài khoản thử không đưa lên GitHub.
- Copilot hết tín dụng từ 07:52, phần còn lại do Claude và Antigravity làm. Antigravity chỉ đọc mã và nộp bản vá, Claude áp và kiểm.
- Kết thúc dựng 31/12/2026. điện thoại 35 phút, Android TV 40 phút, Android 6 40 phút, Windows 7 phút, đóng gói Windows 21 phút.
- Kiểm thử: `flutter analyze` không có lỗi; 1730 test đạt, 2 bỏ qua; 1 test đo tốc độ chặn quảng cáo vượt ngưỡng khi máy bận, chạy riêng thì đạt. Chi tiết: `tests/0.7.6/RESULTS_076.md`.
- 21:31 31/12/2026: Release `v0.7.6` (id 505464220, 20 tệp), README, web `9255a39`, 7 kho plugin. APKPure: không đăng 0.7.6 (chủ dự án quyết định bỏ ngày 31/12/2026). Các phiên sau không tự đăng lên APKPure khi chưa được yêu cầu. Dọn máy: đã xoá bộ cài 0.7.4, 0.7.5 và bản chép 0.7.6 trùng (khớp SHA-256 với GitHub). Giữ `output/0.7.6`, `output/0.7.4_thu`, `output/0.7.5_samsungtv_goc`, `D:\yh\qa074_*`, `D:\yh\qa075win`. Hồ sơ thử `YomiHub-QA074` còn một kho cục bộ 127.0.0.1:8976 đã tắt, gỡ khi dùng lại.
- 22:16 31/12/2026: chủ dự án yêu cầu đưa toàn bộ Google Sheet "Project YomiHub" vào A.I Brain. Đọc 15 trang (6 trang chỉ có hình), viết tệp 19, thêm chỉ dẫn ở 00, 02, 14, 15, `AGENTS.md`, `CLAUDE.md`. Không chép tài khoản và liên kết sheet.
- 22:28–23:00 31/12/2026: cài 0.7.6 lên TV Samsung thật, 41/41 nguồn nạp, 20 nguồn phát được. Sửa hai lỗi nhỏ trong `tizen/js/player.js`, `storage.js` sau khi phát hành; gói trên Release chưa thay, chờ chủ dự án quyết định. Chi tiết: `tests/0.7.6/RESULTS_076.md`.
- 23:00–23:30 31/12/2026: dựng lại 41 nguồn của bản TV Samsung từ kho 0.1.6.2; tập 12 chỉ có trên trang AnimeVietsub không phát được trên Tizen 3.0. Chờ chủ dự án quyết định: thay gói TV trên Release, đổi tên hiển thị YumiHub thành YomiHub.
- 23:20–23:50 31/12/2026: thêm trình phát MSE (`tizen/js/mse.js`) và tìm tập thay thế bằng tiếng Việt cho TV Samsung; đổi tên hiển thị trên TV thành YomiHub (chủ dự án duyệt, giữ mã nội bộ). Nia Liston tập 12 phát được từ AVSub. Shinja Zero tập 12 và Dark Summoner tập 12 chưa có bản tiếng Việt nào mở được từ mạng này. Chờ: chủ dự án thử `vsmov.com` bằng 4G, quyết định thay gói TV trên Release.
- **01/01/2027 – đăng lại gói TV 0.7.6:** chủ dự án yêu cầu tên hiển thị là YomiHub và cập nhật Release. Samsung TV: `YomiHub-SamsungTV-0.7.6.wgt` (`b0df9477…`), 41 nguồn từ kho 0.1.6.2, thêm `tizen/js/mse.js`, đã cài và thử trên TV thật. Android TV: ba APK dựng lại, so với thẻ `v0.7.6` chỉ khác chuỗi tên; kiểm nhãn, phiên bản, chữ ký; **không thử máy ảo theo lời chủ dự án, chỉ lần này**. Tệp `YumiHub-*` đã gỡ khỏi Release, bản cũ còn ở `output/0.7.6_ten_cu/` trên máy. Phiên bản giữ 0.7.6 nên TV đã cài không tự báo có bản mới.

## 01/01/2027 tối – YomiHub 0.7.7, nhận việc từ phiên hết hạn mức (Claude)
- 18:43 phiên trước dừng vì hết hạn mức; 18:49 phiên mới nhận việc trên `wip/0.7.7`, không có phiên khác đang ghi.
- Mã vòng 12: phân tích 0 lỗi (275 nhắc nhở); 722 bài đạt, 2 bỏ qua, 1 hỏng (`yh_073_category_checkmark_test.dart`, tìm biểu tượng cũ). Sửa bài thử theo nhãn mới, chạy lại đạt. `yh_075_doh_race_test.dart` chạy riêng đạt 6/6.
- Tự lưu hỏng từ 18:47: tìm nguyên nhân, sửa, chủ dự án đồng ý "Dừng và mở lại", bản mới chạy từ 19:02 (chi tiết ở 04).
- 19:04 dựng APK thử 5 với mã vòng 12.
- 19:16–19:28 vòng 13: Antigravity xong P, V (3 bản vá đã áp); Copilot không làm được T, L. L do Claude tự kiểm bằng script (16 khoá mới, 66 ngôn ngữ, không lỗi); T chuyển cho Antigravity ở vòng 14.
- 19:31 gộp `claude/project-thread-x3dwgv` (ghi phim từ trang web, PR 12) vào `wip/0.7.7`; thêm 2 chuỗi cho 66 ngôn ngữ.

## 02/01/2027 – YomiHub 0.7.7, gói cuối và phát hành (Claude)
- 09:49 toàn bộ `flutter test`: 1.932 đạt, 2 bỏ qua, 4 bài cũ sửa rồi đạt. 10:00–12:13 dựng gói cuối.
- 11:33–12:44 thử gói cuối: Note 9, Samsung TV, Windows, máy ảo Android 14, 10, 6, Android TV 14.
- 12:46 bước `verify` đạt sau khi sửa tên TV cũ trong `build_077.ps1`. PR 19 gộp `wip/0.7.7` vào `main` (`81916260`), rồi tạo Release `v0.7.7`.
