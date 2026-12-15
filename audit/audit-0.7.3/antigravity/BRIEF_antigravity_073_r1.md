# BRIEF Antigravity – YomiHub 0.7.3 – Lượt r1 (/swarm) – 15/12/2026

> **[Claude (Anthropic) điều phối thay mặt Kiệt]**
> **KHÔNG triển khai toàn bộ kế hoạch ở phiên chat này, KHÔNG hỏi lại** – chủ dự án đã chốt với Claude (08:15–08:17). Quyết định: `ROOT\audit\audit-0.7.3\input\REQUEST_073.md` (đọc trước). **Giao diện, thông báo, logo icon đã cập nhật ở 0.7.2 – không làm lại, chỉ kiểm.**
> Claude: sửa `overlay/`, áp bản vá, dựng, ký, kiểm thiết bị thật (Note 9, Windows), phát hành. Antigravity chỉ làm các nhóm dưới, chia đều cho worker; worker/model nào hết token (429, "credits too low") thì coordinator làm tiếp hoặc chia cho worker còn lại, ghi rõ vào NOTES.

`ROOT` = `D:\A.I Project\A.I Project - YomiHub Project\YomiHub-Project`. `OUT` = `ROOT\audit\audit-0.7.3\antigravity`.
Đọc trước: `ROOT\A.I Brain - Second Brain\00..12`, `ROOT\AGENTS.md`, mục 1 `ROOT\TECHNICAL_UPDATE_NOTES.md` (0.7.2), `ROOT\audit\audit-0.7.2\antigravity\SUMMARY_antigravity_072.md`, `ROOT\audit\audit-0.7.2\pending_073\PATCHES_073.md`.
Đầu vào: `ROOT\audit\audit-0.7.3\input\` (log `YomiHub-log_7_13-15122026.txt` 2.437 dòng, `Project_YomiHub_Final.txt` = sheet Feature Check/YomiHub Update/New Filter/Extension Repo…, `Project_GitHub_Full.txt`, `Ke_Hoach_Tu_Sach.txt`). Issue #3 GitHub (7/8 xong ở 0.7.2, mục 7 chờ bản vá 05).

## Quy tắc cứng
- Chỉ ghi vào `OUT\`. KHÔNG sửa `overlay/`, `src/`, `tizen/`, `scripts/`, `README.md`, `TECHNICAL_UPDATE_NOTES.md`, `D:\yh\*`. Bản vá `.patch` tạo trên overlay HIỆN TẠI (`overlay/...`, `git apply --check` exit 0, ghi kết quả vào NOTES), UTF-8 không BOM, LF.
- **Tệp Claude đang sửa – KHÔNG vá:** `overlay/lib/modules/manga/reader/**`, `overlay/lib/modules/novel/novel_reader_view.dart`, `overlay/lib/yomihub/notify/notification_center.dart`, `overlay/lib/yomihub/library/library_template.dart`, `overlay/lib/modules/library/library_screen.dart`, `overlay/lib/yomihub/net/http2_proxy.dart`, `overlay/lib/yomihub/player/player_net.dart`, `overlay/lib/modules/anime/anime_player_view.dart` (bản vá pending_073 00–06 + lỗi văng trình đọc). Cần đổi các tệp này → ghi đề xuất `tệp:dòng` trong báo cáo, không làm patch.
- KHÔNG mở `secrets\`, `keystore-password.txt`, `*.jks`, `fetch\cookies.txt`; không ghi email/mật khẩu/token (kể cả tài khoản Anime47 trong sheet).
- KHÔNG `flutter build`/`flutter test` trên `D:\yh\build*`, KHÔNG `git commit/push`, KHÔNG xoá tệp, KHÔNG bật/tắt runner.
- KHÔNG `ls -R`/`Get-ChildItem -Recurse` trên `D:\A.I Project`, `D:\yh`, `src\` (quy tắc 19) – chỉ `rg` trong thư mục cụ thể.
- KHÔNG dùng điện thoại thật qua adb. AVD chỉ khi có `OUT\GO_DEVICE_073.txt` do Claude tạo.
- Tiến độ: `OUT\NOTES_073_r1.md` mỗi 5 phút (1 dòng/bước, giờ thật); xong nhóm nào tạo `OUT\DONE_073_r1_<nhóm>.txt`. Cuối lượt viết `OUT\SUMMARY_antigravity_073.md` (chủ dự án yêu cầu Claude đọc).
- Worker 30 phút không ghi tệp → `AGENT_IDLE <nhóm>` trong NOTES và giao lại. Mọi khẳng định có `tệp:dòng`; không "ĐẠT" khi chưa có bằng chứng.

## Nhóm L – Log 13–15/12 (đầu ra `L\LOG_ANALYSIS_073.md`, `patches\L\NN_*.patch` + test `overlay/test/yh_073_<tên>_test.dart`)
(Claude tự làm lỗi văng `/mangaReaderView` dòng 777–2328.)
1. **Treo luồng UI**: `/animePlayerView` 2,7–14,6 s (dòng 125,129,133,240,2356), `/updates` 3,4 s (439), `/manga-reader` 2,8 s (421), `/MangaLibrary` 2,7 s (561). Tìm việc đồng bộ trên luồng UI (Isar `*Sync`, giải mã, ghi tệp) ngoài các tệp cấm; với `anime_player_view.dart` chỉ ghi đề xuất.
2. **Khung đầu chậm**: `/AnimeLibrary` dựng 1,4–3,6 s (104,145,220,293,359,443,767), `/browse` 1,5 s, "Thống kê huy hiệu Thư viện 1,6–2,3 s (nền)" dù đã có cache L/02 của 0.7.2 – vì sao vẫn chậm.
3. **"Hệ thống báo thiếu bộ nhớ (RAM 11.1 GB)"** vẫn ~1 lần/phiên sau L/03 0.7.2 → kiểm mức thật được ghi; chỉ ghi khi RUNNING_LOW/CRITICAL/COMPLETE.
4. **Kho m2k3a 404**: 0.7.2 vẫn ghi 2 WARNING `[Lỗi Nguồn 404]` mỗi lần mở app (2408–2409, 2430–2431) + 1 INFO tóm tắt → chỉ 1 dòng/ngày; đề xuất tự tắt kho sau N ngày 404 (hỏi người dùng 1 lần).
5. **Lỗi nguồn kèm stack Dart vô nghĩa** (`statusCode: 500` + `*** *** ***` khung `_kDartSnapshotText`) – CBHentai (607–656), MangaDex "Migrate this entry" (2368): log 1 dòng có hướng dẫn (đổi nguồn / Migrate / WebView), không kèm stack native; MangaDex → gợi ý mở Migrate.
6. **Ảnh**: tải ảnh `127.0.0.1` lỗi (507, 535) – ảnh qua proxy cục bộ nào? ; hết giờ 30 s cho máy chủ không phản hồi → đề xuất connect timeout ngắn hơn khi đã có circuit breaker; icon Aidoku 404 vẫn log (278, 479).
7. Cloudflare CBHentai `2tencb.pro` (2423–2425), tiện ích timeout 90 s (673–679): thông báo hướng dẫn đúng, không trùng.

## Nhóm S – Đối chiếu sheet (đầu ra `S\STATUS_SHEETS_073.md`, `S\GITHUB_PROJECTS_DIFF_073.md`, `patches\S\`)
1. 43 mục Feature Check + 31 mục YomiHub Update: STT · tóm tắt · trạng thái (Đã có / Một phần / Chưa có / Giới hạn) · `tệp:dòng` · phần còn thiếu cụ thể (nhỏ/vừa/lớn) – dựa `audit-0.7.2\antigravity\S\STATUS_SHEETS_072.md`, kiểm lại HEAD. Mục giao diện/thông báo/logo → chỉ kiểm có trong mã.
2. Xếp 10 việc "Một phần" đáng làm nhất cho 0.7.3 (giá trị/công sức).
3. Sheet Project GitHub: dự án chưa có trong `overlay/lib/yomihub/about/github_projects.dart` → `patches\S\01_github_projects_073.patch` (KHÔNG công cụ tấn công/keygen/game mod/hack Wi-Fi – quy tắc 8).

## Nhóm F – Bộ lọc, Danh Mục, Đề Xuất (đầu ra `F\FILTER_073.md`, `patches\F\`)
1. Rà mọi kiểu bộ lọc tiện ích (Mihon/Aniyomi/Mangayomi JS/LNReader/Aidoku/IReader/vBook/Kotatsu): còn mục nào không phải ô chọn (dropdown/chip/Select/Sort không chọn được), Thể Loại không bấm được (ví dụ DamCoNuong) → vá về `overlay/lib/yomihub/filters/filter_checkbox.dart`.
2. Bộ lọc mới theo sheet "New Filter" (nút Đặt Lại/Nạp Bộ Lọc/Đánh Dấu/Bộ Lọc; ô Sắp Xếp, Tình Trạng, Danh Mục, Phân Loại Nội Dung, Quốc Gia, Năm, Tìm Theo, Đánh Giá, Bản Dịch, Thể Loại) + công tắc cũ/mới trong Giao Diện: kiểm đã có đủ chưa, vá phần thiếu.
3. Danh Mục: bộ đã thêm vào danh mục nhưng không hiện dấu → tìm nguyên nhân `tệp:dòng` + vá. Đề Xuất: lỗi gì, vá.

## Nhóm B – Sao lưu & Khôi phục (đầu ra `B\BACKUP_073.md`, `patches\B\`)
Kiểm theo sheet: chọn từng mục sao lưu (lịch sử tìm kiếm, Booru, kho/tiện ích cài/ghim/hợp nhất, bộ hợp nhất, hiển thị/sắp xếp Danh Mục, lịch sử web, VPN), nút "Sao Lưu" trong Thư Viện + cài đặt ở "Sao Lưu & Khôi Phục", số bản sao lưu mây = cài đặt, thư mục mây "YomiHub", Telegram Bot (tham khảo Kotatsu) – trạng thái + vá phần thiếu + test.

## Nhóm T – Samsung TV Tizen + YumiHub Android TV (đầu ra `T\TIZEN_PARITY_073.md`, `patches\T\`)
`tizen/` lên 0.7.3; `node tizen/tools/check_es5.mjs` PASS; bảng tính năng/cài đặt Tizen ↔ APK TV (chỉ Phim & Điện ảnh) – vá phần thiếu nhỏ (ES5). Kiểm APK TV ẩn Comic/Novel/Play Books/Booru trong mọi đường vào (mã).

## Nhóm D – Kế hoạch kiểm thử (đầu ra `D\DEVICE_TEST_PLAN_073.md`, `D\avd_test_073.ps1`)
Từ `audit-0.7.2\antigravity\D\` + `r4`: cập nhật 0.7.3, thêm ca lỗi văng trình đọc (chương 0 trang), RoPhim Windows, HTTP/2 streamc, dấu trang reader; VPN có ca kiểm bên ngoài app (IP/DNS trước–sau). Script: chỉ `emulator-*`, thoát nếu thiếu `GO_DEVICE_073.txt`, kiểm cú pháp `Parser::ParseFile`.

## Kết thúc lượt r1
`SUMMARY_antigravity_073.md` (nhóm, tệp, số bản vá, `git apply --check`, việc dở) + `DONE_073_r1_ALL.txt`.
