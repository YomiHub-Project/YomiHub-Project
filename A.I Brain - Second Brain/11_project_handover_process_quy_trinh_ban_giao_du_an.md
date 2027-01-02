# Quy trình bàn giao dự án

Áp dụng khi: kết thúc một phiên bản, kết thúc phiên làm việc (hết hạn mức, máy ngủ, chuyển sang tác nhân/phiên khác), hoặc bàn giao cho chủ dự án/người khác.

## A. Bàn giao cuối phiên làm việc (giữa chừng một phiên bản)
1. **Dừng an toàn**: không để job dựng chạy dở mà không ghi lại; nếu buộc phải dừng tiến trình dựng thì xóa nội dung `audit/audit-0.5.6/coordination/BUILD_LOCK.txt`.
2. **Ghi trạng thái** vào `TECHNICAL_UPDATE_NOTES.md` (mục phiên bản đang làm) và `audit/audit-<ver>/coordination/PROGRESS_<ver>.md`:
   - việc đã xong (kèm tệp sửa, test, bằng chứng), việc đang dở (dừng ở bước nào, job nào trong `jobs/pending*`), việc chưa làm;
   - trạng thái bản dựng (`main_build_status_<ver>.txt`), các tác nhân/Antigravity đang chạy và tệp NOTES của chúng.
3. **Thêm một mục vào `12_session log_nhat_ky_phien_lam_viec.md`** (ngày, tác nhân, yêu cầu, đã làm, kết quả, việc tiếp theo).
4. **Lưu lên GitHub**: commit có chọn lọc (notes, overlay, docs, Second Brain, audit trừ evidence/input/backup) và push.
5. **Tắt tác vụ nền**: lịch hẹn kiểm tra, autosave (`jobs/STOP_AUTOSAVE`), theo dõi của Antigravity; ghi lại nếu cố ý để chạy tiếp.
6. **Báo chủ dự án** (tiếng Việt): đang ở đâu, phiên sau bắt đầu từ đâu, việc chủ dự án cần làm (đăng nhập, xác nhận, cài tay…).

## B. Bàn giao một phiên bản (sau phát hành)
Danh sách kiểm:
- [ ] `output/<ver>/` đủ gói + `SHA256SUMS-<ver>.txt` + changelog; verify ĐẠT.
- [ ] GitHub Release `v<ver>` (make_latest) đủ asset, kích thước khớp; README + trang chủ trỏ đúng bản mới nhất.
- [ ] Repo tiện ích đã push (nếu đổi); APKPure đã tải phiên bản mới (nếu có kênh này).
- [ ] Kiểm thử thiết bị thật (Note 9, Windows) có ảnh/video/log trong `audit/audit-<ver>/evidence/`.
- [ ] `TECHNICAL_UPDATE_NOTES.md`: dòng tóm tắt ở mục 1 + nhật ký chi tiết + mục "Còn mở".
- [ ] Second Brain: bài học mới (04), công cụ mới (06), quy trình/quy tắc thay đổi (02/03/05/07), nhật ký phiên (12).
- [ ] Tất cả đã push; lịch hẹn/autosave/Antigravity đã tắt.
- [ ] Báo cáo cuối cho chủ dự án: đã phát hành gì, kết quả kiểm, việc còn mở, việc chủ dự án cần tự làm.

## C. Nhận bàn giao (phiên/tác nhân mới)
1. Đọc Second Brain 00 → 13, `AGENTS.md`, mục 1 + mục phiên bản đang làm của `TECHNICAL_UPDATE_NOTES.md`.
2. Đọc mục mới nhất của `12_session log...` và `PROGRESS_<ver>.md`.
3. Kiểm thực tế: `main_build_status_<ver>.txt`, `jobs/pending*`, `jobs/done/` (job mới nhất), `logs/`, `git log -5`, `audit/audit-<ver>/antigravity/NOTES_*`; runner còn sống (`jobs/runner_*_alive.txt`).
4. Tóm tắt trạng thái cho chủ dự án rồi tiếp tục từ việc dở dang đầu tiên.

## D. Trạng thái bàn giao hiện tại (sau 0.5.9 – 18/11/2026)
- 0.5.9 (0.5.9+52) đã phát hành GitHub Release 14:17; gửi duyệt APKPure 16:36 (chờ kết quả; chủ dự án cần liên kết email trong APKPure Console).
- Còn mở cho 0.6.0: kho `kohiden.xyz` lỗi chứng chỉ; thêm kho Salmanbappi/Secozzi vào `repo_discovery.dart`; 5 liên kết công cụ tấn công cũ trong Dự án GitHub chờ quyết định gỡ; các mục lớn của sheet YomiHub Update chưa tích hợp hết (quét Yomikiru/Nyora/Nuvio/Frank Yomik/Browser Fingerprint…).
- Xiaomi của chủ dự án đang chạy APK android6 → cần cài tay APK thường 0.5.9 một lần.
- Không còn tác vụ nền chạy (autosave dừng 14:29, lịch hẹn tắt). Tệp `jobs/STOP_AUTOSAVE` còn – xóa trước khi bật lại autosave.

## E. Trạng thái bàn giao hiện tại (sau 0.6.0 – 19/11/2026 15:35) – thay mục D
- 0.6.0 (0.6.0+53) đã phát hành GitHub Release `v0.6.0` 15:29 (19 asset khớp kích thước; Pages đã bật sẵn). KHÔNG đẩy Kiritokmn Extension Repo (chủ dự án: để phiên khác). Chưa gửi APKPure bản 0.6.0 (0.5.9 vẫn chờ duyệt).
- Còn mở cho 0.6.1: kho `kohiden.xyz` CERTIFICATE_VERIFY_FAILED; `yh_055` Case 1 chập chờn khi máy quá tải (cân nhắc nới thời gian); giao diện mới Mangayomi v0.9.96 (cần Flutter 3.50) + Frank Yomik/Browser Fingerprint/Anti-bot chưa tích hợp; nguồn APK trên Windows cần bản full (M-Extension-Server); Antigravity /swarm 4 chưa xong kịch bản 5 (Savior quét link) và 6 (rà log) – xem `audit/audit-0.6.0/antigravity/NOTES_swarm3_device_tester.md`.
- Note 9 đã cài 0.6.0 (2053) + Antigravity đã cài thêm tiện ích "ComicK (Kotatsu)" để kiểm. Xiaomi của chủ dự án vẫn cần cài tay APK thường (nếu còn chạy bản android6).
- Sau phát hành (15:38–16:12): README theo mẫu Standard; `.ps1`/`.bat` đã chuyển vào `scripts/<nhóm>/`, ảnh/logo vào `assets/` (icon trang chủ `docs/assets/`); `scripts/lib/yh_defines.ps1` chỉ còn cục bộ (git-ignored, bản cũ còn trong lịch sử commit `22405f2` – không chứa secret). Runner mở bằng `scripts\runner\3_run_jobs.bat` / `3b_run_fast_jobs.bat` (hoặc `scripts\runner\ensure_runners.ps1`). Bộ script cho 0.6.1: chép `scripts/{pipeline,sync,build,packaging,release}/*_060*` → `*_061*` và đổi chuỗi phiên bản (xem 03).
- Tác vụ nền: autosave 0.6.0 dừng bằng `jobs/STOP_AUTOSAVE_060` (15:35); lịch hẹn kiểm tra đã xong/không còn.

## F. Trạng thái bàn giao hiện tại (sau 0.6.1 – 19/11/2026 21:10) – thay mục E
- 0.6.1 (0.6.1+54) đã phát hành GitHub Release `v0.6.1` 21:05 (19 asset khớp kích thước, `releases/latest` = v0.6.1). README + trang chủ trỏ v0.6.1. KHÔNG đẩy Extension Repo, KHÔNG gửi APKPure.
- Đã kiểm: Note 9 (arm64), Windows 11 (Setup.exe cài đè), AVD Android 6.0 (android6 x86_64), AVD API 34 (TV x86_64). Chưa kiểm sâu tính năng trên Android 6/TV; chưa thử `.appxbundle` 0.6.1.
- Còn mở cho 0.6.2: xem `TECHNICAL_UPDATE_NOTES.md` mục 0.6.1 › 21 (giao diện Mangayomi v0.9.96 Flutter 3.50 trên nhánh riêng – `src/mangayomi-0.9.96/` đã có; `pending_062/`; KeiSource trên Windows; Frank Yomik; ghim toolchain/YH_ROOT; AVD TV x86_64).
- Tác vụ nền: autosave 0.6.1 dừng bằng `jobs/STOP_AUTOSAVE_061`; máy ảo đã tắt; Antigravity /swarm 3 xong (xem `audit/audit-0.6.1/antigravity/VERIFICATION_swarm3_061.md`).

## G. Trạng thái bàn giao hiện tại (sau 0.6.2 – 20/11/2026 06:50) – thay mục F
- 0.6.2 (0.6.2+55) đã phát hành GitHub Release `v0.6.2` 06:45 (19 asset khớp kích thước, `releases/latest` = v0.6.2). README + trang chủ trỏ v0.6.2. KHÔNG đẩy Extension Repo, KHÔNG gửi APKPure.
- Đã kiểm: Note 9 (APK arm64 cuối – New Version, bộ lọc cũ/mới, hồi quy bool→double, Polski, Drive 2 tùy chọn, nhãn log), Windows 11 (Setup.exe cài đè, bộ lọc mới), AVD Android 6.0 (mở app), AVD API 34 (APK TV cài + màn hình chờ).
- Còn mở cho 0.6.3: `TECHNICAL_UPDATE_NOTES.md` mục 0.6.2 › 18.
- Tác vụ nền: autosave 0.6.2 dừng bằng `jobs/STOP_AUTOSAVE_062`; lịch hẹn kiểm tra đã hết; máy ảo đã tắt; Antigravity hết credits tới 26/11.

## H. Trạng thái bàn giao hiện tại (0.6.3 đang làm – 20/11/2026 13:05) – thay mục G
- 0.6.3 (0.6.3+56) CHƯA phát hành; dây chuyền lần 5 đang chạy (`x063_build_main5`). Tiến độ chi tiết: `audit/audit-0.6.3/notes/PROGRESS_063.md` (cuối tệp).
- Kiểm thử thiết bị: Note 9 không vào được adb (lỗi ủy quyền phía máy) → dùng Xiaomi 15T qua Phone Link (xem 06).
- Repo tiện ích có 2 commit cục bộ chưa push (`edf2fbd`, `9d4b588`); chủ dự án đã đồng ý đẩy sau khi kiểm thử Xiaomi.
- Antigravity hết AI credits tới 20/11 14:11.

## I. Trạng thái bàn giao hiện tại (sau 0.6.3 – 20/11/2026 16:05) – thay mục H
- 0.6.3 (0.6.3+56) đã phát hành GitHub Release `v0.6.3` 16:04 (19 asset khớp kích thước, `releases/latest` = v0.6.3). README (19 link v0.6.3 + nút Download → releases/latest) và trang chủ/chính sách (GitHub Pages 200) trỏ v0.6.3. Commit `1cb297d`. Kiritokmn Extension Repo đã đẩy `9d4b588`. KHÔNG gửi APKPure.
- Đã kiểm: Xiaomi 15T (APK 10:58 + lần 5), Note 9 (APK lần 6 – bản phát hành), Windows 11 Setup.exe (lần 6). Chưa kiểm sâu: APK TV và android6 trên AVD (chỉ dựng + verify), `.appxbundle`, nhập CSV Tủ Sách trên máy thật.
- Còn mở cho 0.6.4: `TECHNICAL_UPDATE_NOTES.md` mục 0.6.3 › 4 "Còn mở" + log Windows 6 ERROR 404 kho `MiraiEnoki/anymex_extensions`, `Schnitzel5/sugoi-modules` (kho người dùng thêm đã chết).
- **Website (20/11 20:44, commit `80c0b8e`)**: GitHub Pages 4 trang Trang Chủ (`index.html`) · Tải Về (`download.html`) · Hướng Dẫn (`guide.html`, 17 chương) · Chính Sách (`privacy.html`) – thiết kế theo logo + banner, menu mấu đánh dấu trang; link tải chỉ ở trang Tải Về (18 tệp, SHA-256 khớp Release). Mỗi bản mới: cập nhật theo 03 › "Bổ sung 20/11/2026 (website)".
- Tác vụ nền: autosave 063 dừng bằng `jobs/STOP_AUTOSAVE_063`; lịch hẹn kiểm tra đã hết; Codex /swarm 1–3 xong; Antigravity /swarm 4–5 (website) xong – còn chạy được bằng Gemini 3.8 Flash.

## J. Trạng thái bàn giao hiện tại (sau 0.6.4 – 21/11/2026 ~22:00) – thay mục I
- 0.6.4 (0.6.4+57) phát hành GitHub Release `v0.6.4` (21:46–22:22, 19 asset khớp kích thước, `releases/latest` = v0.6.4, Pages 200 – xác minh độc lập 22:25). README + website VI/EN (`f569ed5`) trỏ v0.6.4. Kiritokmn Extension Repo đẩy 6 commit (đến `39d60ed`). KHÔNG gửi APKPure.
- Đã kiểm: Note 9 (Antigravity S1–S7 + Claude đối chiếu ảnh/log), Windows 11 Setup.exe cài đè + Tủ Sách thanh tin NXB. Chưa kiểm: AVD Android 6/TV 0.6.4, `.appxbundle`, Xiaomi 15T (Phone Link chờ quyền chiếu màn hình).
- Còn mở cho 0.6.5: `audit/audit-0.6.4/pending_065/README.md` (48 ngôn ngữ phụ, 2 sửa REVIEW, bố cục Frank Yomik, AMAK 404) + nháp Hướng Dẫn `audit/audit-0.6.4/antigravity/web/guide_064_*`.
- Tác vụ nền: autosave 064b dừng bằng `jobs/STOP_AUTOSAVE_064b`; lịch hẹn kiểm tra đã hết; Antigravity /swarm 5 XONG; Codex không dùng.

## K. Trạng thái bàn giao hiện tại (sau 0.6.6 – 26/11/2026 ~07:15) – thay mục J
- 0.6.6 (0.6.6+59) phát hành GitHub Release `v0.6.6` (06:19–07:04, 19 asset khớp kích thước, `releases/latest` = v0.6.6, tag `3556145` = mã đã dựng – overlay khớp manifest 124/124). README + website VI/EN (download/index) chuyển 0.6.6 ở commit `31a3e15`, Pages download hiển thị 0.6.6.
- Đã kiểm: Note 9 (Claude), AVD TV API34 (APK armeabi-v7a), AVD Android 6 API23 – ảnh thật trong `audit/audit-0.6.6/evidence/`. Chưa chạy thử Windows (YomiHub.exe đang mở trên máy chủ dự án; mới kiểm tĩnh gói).
- Còn mở cho bản sau: `audit/audit-0.6.6/coordination/PENDING_REBUILD_066.md` (r4_01 bảng bộ lọc xoay ngang + bàn phím); Codex r2 (review diff cuối) chưa gửi vì quyền điều khiển máy tính bị dừng 02:57 – brief sẵn ở `audit/audit-0.6.6/codex/BRIEF_codex_066_r2.md`; Antigravity R4-3 kiểm thiết bị chưa làm (GO_DEVICE_066.txt đã tạo); 2 ghi chú Thấp của Antigravity về `mv2_manga_card` (lưới 3 cột 360 px, cỡ chữ lớn trên TV); repo tiện ích đã đổi tên thành `YomiHub-Project/YomiHub-Extension-Repo` (kiểm URL mặc định trong app).
- Tác vụ nền: autosave 066 dừng bằng `jobs/STOP_AUTOSAVE_066`; các lịch hẹn kiểm tra đã chạy hết.

## L. Cập nhật sau hotfix Windows 0.6.6+60 (26/11/2026 ~09:00) – bổ sung mục K
- Gói Windows trên Release v0.6.6 đã thay bằng 0.6.6+60: Setup.exe / `.zip` / `.appxbundle` đều kèm M-Extension-Server v1.1.1 + JRE 21; bỏ `-full.zip`; sửa cờ JVM `-XX:+UnlockDiagnosticVMOptions` (trước đó máy chủ không khởi động trên Windows từ 0.6.5). APK Android/Android 6/TV vẫn 0.6.6+59 (tag `v0.6.6` = `3556145`); mã hotfix nằm trên `main` sau tag.
- Quy tắc mới (07): mọi gói cài đặt phải tích hợp sẵn M-Extension-Server và ApkBridge.
- Còn mở: chuỗi `win_diag_screen.dart` còn nhắc `-full.zip`; chưa chạy thử YomiHub.exe 0.6.6+60 bằng giao diện với tiện ích APK thật (mới kiểm máy chủ kèm gói bằng đúng tham số app) – nhờ chủ dự án cài Setup.exe mới và mở 1 tiện ích Mihon/Aniyomi để xác nhận.

## M. Bàn giao sau 0.6.8 (06/12/2026 15:20)
- Release **v0.6.8** (id 471002504, 19 tệp) là bản mới nhất; README đã có link tải từng gói; Issue #2 đã đóng. Bằng chứng kiểm thử: `tests/0.6.8/`. Kết quả chi tiết: `audit/audit-0.6.8/release/RESULTS_068_claude.md`, `audit/audit-0.6.8/antigravity/RESULTS_068_r4.md`, `audit/audit-0.6.8/notes/FINDINGS_DEVICE_068.md`.
- Còn mở cho 0.6.9: xem mục "Còn lại cho 0.6.9" trong TECHNICAL_UPDATE_NOTES (khung đầu Thư viện chậm, Xray Windows, hiển thị vị trí sao lưu, WIN_04 tự đóng khi cập nhật cần bản > 0.6.8 để kiểm, N9_06/N9_08/WIN_06 cần nội dung sạch).
- 7 repo plugin (YomiHub-Plugin-*, Yomi-VPN) có `source/` mirror của 0.6.8 trước các sửa cuối (plugin_manager visiblePlugins/tiêu đề) – đồng bộ lại khi phát hành bản sau.
- Thiết bị: Note 9 <SERIAL_NOTE9>; TV Samsung UA55MU6500 hiện 192.168.1.x; PC 192.168.1.x (Wi-Fi, DHCP).

## N. Bàn giao sau 0.7.0 (11/12/2026 09:10)
- Release **v0.7.0** (id 477560709, 19 tệp) là bản mới nhất: https://github.com/YomiHub-Project/YomiHub-Project/releases/tag/v0.7.0. README có link tải từng gói. Website (GitHub Pages) đã lên 0.7.0. Bằng chứng: `tests/0.7.0/`. Chi tiết: `audit/audit-0.7.0/release/RESULTS_070_claude.md`.
- Còn mở:
  - Appx: chủ dự án tự cài (cần admin cho chứng chỉ gốc).
  - Samsung TV: chưa cài thử `.wgt` (không thấy TV trong mạng).
  - WordPress chưa cập nhật 0.7.0 (bài học 28 Yomi-Website).
  - 0.7.1: thông báo khi nhấn chương của nguồn chưa bật/đã gỡ (`pushMangaReaderView` im lặng).
  - Antigravity r3 nhóm X (rà tài liệu) chưa xong.
  - `plugin_sync` sửa RepoRoot mặc định.
- `_to_delete/0.6.9_sau_phat_hanh_070/` chứa `output_0.6.9` và `audit-0.6.9`: xoá hẳn khi chủ dự án đồng ý.
- Dọn cuối phiên 11/12 09:20:
  - đã tạo `jobs/STOP_AUTOSAVE_070`; dừng Gradle daemon do dây chuyền 0.7.0 mở; `adb kill-server`; không có AVD nào đang chạy;
  - không có tác vụ lịch "YomiHub runners" trên máy;
  - hai runner `run_jobs`/`run_jobs_fast` đang chạy không do phiên này mở nên tôi để nguyên (dừng bằng `jobs/STOP`, `jobs/STOP_FAST` khi cần);
  - **không** xoá `_to_delete` khi chưa có đồng ý của chủ dự án.
- APKPure 0.7.0: chủ dự án chọn đăng arm64 (2064) và x86_64 (4064). **0.7.1 phải đổi cách đánh versionCode** (mã cơ sở lớn hơn 4064 cho mọi ABI), nếu không APKPure chặn bản arm64. android6, TV, armeabi-v7a không đăng được vì trùng `com.yomihub.app` và mã phiên bản. Muốn có trang TV riêng thì phải đổi applicationId (cài mới).
- **Bàn giao 11/12/2026 14:40 (kết thúc phiên 0.7.0):**
  - APKPure: arm64 0.7.0 (mã 2064) gửi duyệt khoảng 11:46 trên tài khoản `Kiritokmn`, vẫn đang chờ duyệt. Trong lúc chờ, console khóa sửa trang và khóa tải lên.
  - Sau khi duyệt: lưu icon mới (`audit/audit-0.7.0/apkpure/icon_512_070.png`) ở tab Chi tiết, rồi tải x86_64 (4064) và gửi duyệt. Tệp lớn thì chia phần 9 MB, ghép và kiểm SHA-256 (xem bài học ở Brain 04).
  - Trang công khai: https://apkpure.com/p/com.yomihub.app
  - Chủ dự án tự làm: liên kết email và xác minh danh tính APKPure; cài appx bằng quyền admin; sửa menu Yomi-VPN trên WordPress; Samsung TV .wgt; cho phép hay không việc xóa `_to_delete`.
  - Việc cho 0.7.1: đổi cách đánh versionCode (mã cơ sở lớn hơn 4064); hiện thông báo khi nhấn chương của nguồn chưa bật.
  - Đã dừng khi kết thúc: runner `run_jobs` và `run_jobs_fast` (tạo `jobs\STOP` và `jobs\STOP_FAST`), adb kill-server, máy chủ tải tạm do Claude bật. Autosave đã dừng từ trước (`STOP_AUTOSAVE_070`).

## O. Việc để dành 0.7.2 (ghi 13/12/2026 16:33, 0.7.1 đang hoàn tất)
- **Thông báo che nội dung khi xem phim** (chủ dự án báo 16:26, quyết định hoãn sang 0.7.2 lúc 16:31). Phân tích nguồn + hướng sửa đầy đủ: `TECHNICAL_UPDATE_NOTES.md` mục 0.7.1 dòng "ĐỂ DÀNH 0.7.2" và `audit/audit-0.7.1/antigravity/BRIEF_antigravity_071_r3.md` (nhóm P). Làm đầu tiên ở 0.7.2.
- **Tính năng mới: nút "Thông báo"** (chủ dự án yêu cầu 16:34) hiển thị toàn bộ thông báo của ứng dụng; làm chung với việc trên (bộ ghi thông báo trung tâm, khi xem phim chỉ lưu vào danh sách). Chi tiết: `TECHNICAL_UPDATE_NOTES.md` mục 0.7.1 dòng "ĐỂ DÀNH 0.7.2 – TÍNH NĂNG MỚI".
- **Lần mở phim đầu qua proxy `127.0.0.1/yh_hls` có thể lỗi `Failed to open`, trình phát đứng vòng quay, không tự thử lại** (Windows 16:39; mở lại thì phát được). Chi tiết: `TECHNICAL_UPDATE_NOTES.md` mục 0.7.1 dòng "Phát phim trên Windows bản cài 0.7.1".
- Đã ghi từ trước: hộp danh sách chương hiện trạng thái đánh dấu cũ trong cùng phiên đọc; mp4 trực tiếp trên tên miền bị DNS chặn chưa qua proxy DoH; ảnh bìa trống nhiều trên Windows (cần kiểm).

## P. Bàn giao sau 0.7.2 (14/12/2026 23:10) – thay mục O
- **Đã phát hành:** Release `v0.7.2` (id 481887303, 20 asset kể cả `.wgt` + `.wgt.sha256` + `TECHNICAL_UPDATE_NOTES.md`, `releases/latest`), README (`fc4217c`), `tests/0.7.2` (`68fa1a0`, `23b2244`), Yomi-Website `94573c7` (Pages 200, 19 link v0.7.2 mỗi trang Tải Về). WordPress CHƯA cập nhật (vẫn vướng menu Yomi-VPN – xem N). Repo plugin không đồng bộ (0.7.1, 0.7.2 không yêu cầu).
- **Kiểm:** Note 9 N1–N12, Windows (gói + giao diện), AVD Android 6 + TV (Antigravity r5, Claude đã xem ảnh) – `tests/0.7.2/RESULTS_072_claude.md`. Samsung TV thật chưa cài `.wgt` 0.7.2.
- **Đã biết / 0.7.3:**
  1. **Windows – tiện ích JS lâu (RoPhim qua Tor) → `Stack Overflow` → "Danh sách video trống"**: nguyên nhân đã xác nhận ở `flutter_qjs` `HandlePromises._doHandlePromise` (`D:\yh\pub-cache\git\flutter_qjs-3261eb4…\lib\extensions\handle_promises.dart:102-130`, `await` đệ quy mỗi 20 ms). Bản vá `audit/audit-0.7.2/pending_073/00_qjs_promise_stack_overflow.patch` (Timer.periodic) + test – áp ĐẦU TIÊN ở 0.7.3, kiểm lại trên Windows với RoPhim.
  2. Bản vá rà mã r3/r4/r5: `pending_073/01–06` (+ `PATCHES_073.md`): thông báo pending trước khi box mở, hộp chương async, chữ ký hàng Lịch sử, prefs/TV autofocus, nối `/yh_h2` vào trình phát + danh sách host TLS, đồng bộ dấu trang ReaderView.
  3. Nhãn "Thông báo" bị cắt khi thanh dưới 7 mục (AVD Android 6).
  4. Antigravity: Claude/GPT trong Antigravity hết hạn mức tuần (14/12), Gemini còn ~47% tuần.
- **Dọn máy (đồng ý trong REQUEST_072):** xoá `output/0.7.1`, 2 bộ cài 0.7.1 ở gốc `output/`, `audit-0.7.1/evidence`, `audit-0.7.2/scratch` (~4,6 GB) sau khi Release v0.7.2 đủ 20/20.
- **Nền:** autosave 072 + watchdog đã dừng (`jobs/STOP_AUTOSAVE_072`), lịch nhắc tiến độ của Claude đã xoá; runner + Task Scheduler `YomiHub runners` vẫn chạy (chưa có lệnh dừng phiên).


## Trạng thái bàn giao 15/12/2026 14:40 – YomiHub 0.7.3 ĐÃ PHÁT HÀNH
- Release `v0.7.3` (id 482813175, 20 asset, digest khớp), README (6f76376), `tests/0.7.3`, Yomi-Website 69356e3 (VI/EN). Đã xoá bản 0.7.2 (output, bộ cài), symbols 0.6.0–0.7.1, qa*, `_to_delete*`, APK/so/aar cũ trong audit (giữ symbols_072 + 073).
- Đã tắt: autosave 073 (`jobs/STOP_AUTOSAVE_073`), AVD, lời nhắc 1 giờ. Runner job + Task Scheduler `YomiHub runners` vẫn bật (phiên sau dùng ngay).
- Việc cho 0.7.4: bản vá C4 `audit/audit-0.7.3/pending_074/c4_runtime_tv_hide.patch` (chủ dự án quyết: APK điện thoại cài lên TV có được bật lại Comic/Novel không); đo lại treo trình phát 14,6 s; `LocalLibraryScanner` "Permission denied" thẻ SD; cài `.wgt` lên Samsung TV thật; WordPress chưa cập nhật (menu Yomi-VPN).

## Trạng thái bàn giao 15/12/2026 22:45 – YomiHub 0.7.3.1 ĐÃ PHÁT HÀNH
- Release `v0.7.3.1` (id 483440943, tag 4b15f19, 20 asset, digest khớp), README, Yomi-Website 043a256, `tests/0.7.3.1` f57d8d1. `output/` chỉ còn `0.7.3.1`.
- 23:21: symbols ≤0.7.2, qa* (trừ 2), `a6_restore` đã lưu lên Release `archive-20261215` (pre-release, 27/27 khớp SHA-256) rồi xoá. Còn lại trên máy (không được đưa lên GitHub công khai): `D:\yh\qa059win` (nhúng client secret Google), `D:\yh\qa056` (system image Android, giấy phép SDK) – chủ dự án tự quyết; giữ `symbols_073`/`0731` (+ TV).
- Đầu vào Android 6 `audit/audit-0.5.8/android6/` đã khôi phục đủ (xem `AAR_YH23_README.md`) – không xoá.
- Việc cho 0.7.4: chạy thử VPN WireGuard/Tor trên Android 6 thật với AAR dựng lại; `BoxFit.contain` cho logo ở Thêm/Giới thiệu/màn tải (Copilot C5 Thấp); tiêu điểm D-pad tới nút Cài đặt/Short trên TV (Copilot C3 chưa xác minh); việc tồn 0.7.3 (pending_074 C4, treo 14,6 s, LocalLibraryScanner).
- 16/12/2026 06:04 (chủ dự án: "kiểm tra xem còn tác vụ chạy ngầm nào thì đóng hết đi"): đã TẮT Task Scheduler `YomiHub runners` (Disabled) và dừng 2 runner `scripts/runner/run_jobs.ps1`, `run_jobs_fast.ps1` (ghi `jobs/runners_stopped.txt`). Tự lưu 0731 đã dừng 22:47, không còn lời nhắc/AVD/adb/Gradle/Flutter. **Phiên sau phải bật lại runner trước khi chạy job:** chủ dự án bật lại tác vụ (Task Scheduler › `YomiHub runners` › Enable, hoặc `Enable-ScheduledTask -TaskName 'YomiHub runners'` trong PowerShell) rồi chạy `scripts/runner/3_run_jobs.bat` + `3b_run_fast_jobs.bat` (hoặc `ensure_runners.ps1`). Claude không tự bật được vì job runner chính là đường chạy lệnh Windows.

## Trạng thái bàn giao 24/12/2026 – YomiHub 0.7.4 ĐÃ PHÁT HÀNH
- Release `v0.7.4` (id 496342899, 20 tệp, SHA-256 khớp). Kiểm lại bất cứ lúc nào: `python -X utf8 scripts/release/verify_release_074.py`.
- Trang web dựng bằng `scripts/release/make_web_074.py`; ảnh thử ở `tests/0.7.4/` (chỉ ảnh máy ảo).
- Kho tiện ích 0.1.4 CHƯA phát hành: chủ dự án tự làm riêng. Không gộp PR 1 của kho đó khi chưa được bảo.
- Việc để sau: YouTube trên Note 9 không có tiếng tới khi chạm loa; Android 6 không tự phát trang YouTube; tải phim khi thư mục tải trỏ vào thẻ nhớ đã tháo; ô tìm của HayChill bỏ qua từ khoá. Cách lặp lại và giả thuyết ở `audit/audit-0.7.4/claude/MAY_AO_074.md`.
- Chưa thử: tải và xem ngoại tuyến trên Note 9, cài gói appxbundle, tiếng phim trên Windows, gói Samsung TV trên TV thật.
- Dữ liệu YomiHub trên máy trước khi cài 0.7.4: `D:\yh\sao_luu_may_truoc_074_20261224` (không xoá, không đưa lên GitHub).
- 24/12 23:50 dọn máy (chủ dự án chọn "Chỉ xoá nhóm 1"): đã xoá `output/0.7.3.1`, 5 tệp 0.7.4 trùng ở `output/`, 5 tệp r22 trùng ở `output/0.7.4_thu`, `D:\yh\plugins070`; tất cả đã khớp GitHub trước khi xoá. Giữ lại 33 bản thử r1–r21 ở `output/0.7.4_thu` và `D:\yh\qa074_*` vì không có trên GitHub: không xoá khi chưa được đồng ý.
- Tự lưu 5 phút, nhắc mỗi giờ và máy ảo đã dừng. Phiên sau cần tự lưu thì chạy lại `scripts/autosave/autosave_progress_074.ps1`.

## Trạng thái bàn giao 28/12/2026 – YomiHub 0.7.5 ĐÃ PHÁT HÀNH
- Release `v0.7.5` (0.7.5+10070, id 500944414, 20 tệp, đăng 20:51 28/12/2026, commit `ff265857`). Kiểm lại: `python -X utf8 scripts/release/verify_release_075.py`.
- Web: `scripts/release/make_web_075.py`, commit `5b7b03a`. README, TODO, CONTRIBUTING theo mẫu Standard, sinh bằng `make_readme_standard.py`. Kết quả kiểm công khai: `tests/0.7.5/` (chỉ máy ảo).
- 7 kho plugin đã đồng bộ mã nguồn 0.7.5. APKPure: bản arm64 gửi 28/12, chờ duyệt.
- Khi đẩy mã: `.gitignore` có `**/build/` nên cần `git add -f` cho `scripts/build/*075*.ps1`.
- **Để sang 0.7.6:** dấu "đã tải" cập nhật chậm (`library_badge_stats.dart:79`); trình phát màn đen khi tệp trên máy thiếu quyền; khôi phục "Thay thế" bỏ lịch sử của bộ ngoài Thư viện; YouTube trên Android 6 cần chạm Phát; bắt tay TLS khi thử nhiều địa chỉ (`doh_fallback.dart`); huỷ yêu cầu quá giờ (`chunk_proxy.dart`). Ngoài phạm vi 0.7.5 theo chủ dự án: Isar 4, tách hẳn 7 tính năng, thay toàn bộ giao diện Mangayomi 0.9.96.
- **Chưa thử:** tải ngoại tuyến trên Note 9, cài appxbundle, quét QR, WARP/WireGuard/OpenVPN, TV Android và Samsung thật, Windows ARM64.
- **Chủ dự án làm:** cài chứng chỉ gốc nếu dùng appxbundle (quyền quản trị); bật chế độ nhà phát triển trên Samsung TV; chọn lại thư mục tải trên Note 9 (đang trỏ thẻ nhớ đã tháo).
- Dọn máy: đã xoá gói 0.7.4 và bản chép 0.7.5 trùng (khớp SHA-256 với GitHub, 3,4 GB). Giữ `output/0.7.5`, `output/0.7.4_thu`, `D:\yh\qa074_*`, `D:\yh\qa075win` và ảnh thử có dữ liệu riêng trong `audit/audit-0.7.5/evidence`.
- Dữ liệu trên máy trước 0.7.5: `D:\yh\sao_luu_may_truoc_075_20261228` (không xoá, không đưa lên GitHub).
- 28/12 đêm: đã thay gói Samsung TV trên Release v0.7.5 (SHA-256 `eb8ea733…`, cùng số phiên bản) sau khi Kiệt xác nhận trên TV thật UA55MU6500. Bản đầu lưu ở `output/0.7.5_samsungtv_goc`. Các gói khác không đổi.

## Trạng thái bàn giao 31/12/2026 – YomiHub 0.7.6 ĐÃ PHÁT HÀNH
- Release `v0.7.6` (0.7.6+10071, id 505464220, 20 tệp, đăng 21:31 31/12/2026, commit `d7d5972f`). Kiểm lại: `python -X utf8 scripts/release/verify_release_076.py`.
- Web: `scripts/release/make_web_076.py`, commit `9255a39`. README, TODO, CONTRIBUTING theo mẫu Standard, sinh bằng `make_readme_standard.py`. Kết quả kiểm công khai: `tests/0.7.6/` (chỉ máy ảo).
- 7 kho plugin đã đồng bộ mã nguồn 0.7.6. APKPure: không đăng 0.7.6 (chủ dự án quyết định bỏ ngày 31/12/2026). Các phiên sau không tự đăng lên APKPure khi chưa được yêu cầu.
- Khi đẩy mã: `.gitignore` có `**/build/` nên cần `git add -f` cho `scripts/build/*076*.ps1`.
- **Để sang bản sau:** các điểm rà mã `A8-06a/b`, `A8-09`, `A8-11`, `B8-06`, `B8-07`, `B8-09b`, `C9-04`, `C9-06` (ca hiếm, mô tả trong TECHNICAL_UPDATE_NOTES); giao diện Mangayomi 0.9.96, Isar 4, tách hẳn 7 plugin; bản Microsoft Store (tạm dừng, chỉ làm khi được yêu cầu).
- **Chưa thử:** cài trực tiếp `.appxbundle` (chủ dự án nói không cần), Windows 10, Windows ARM64, TV Android thật, bản 0.7.6 trên Samsung TV thật, quét QR, WARP/WireGuard/OpenVPN, tải ngoại tuyến trên Note 9.
- **Chủ dự án làm:** cài chứng chỉ gốc nếu dùng `.appxbundle`; bật chế độ nhà phát triển trên Samsung TV để cài `.wgt`.
- Dọn máy: đã xoá bộ cài 0.7.4, 0.7.5 và bản chép 0.7.6 trùng (khớp SHA-256 với GitHub). Giữ `output/0.7.6`, `output/0.7.4_thu`, `output/0.7.5_samsungtv_goc`, `D:\yh\qa074_*`, `D:\yh\qa075win`. Hồ sơ thử `YomiHub-QA074` còn một kho cục bộ 127.0.0.1:8976 đã tắt, gỡ khi dùng lại.
- Bản sao thư viện Windows (chụp 31/12/2026, ngay sau khi lên 0.7.6): `D:\yh\sao_luu_may_truoc_076_20261231` (không xoá, không đưa lên GitHub).

## Trạng thái bàn giao 02/01/2027 – YomiHub 0.7.7
- Release `v0.7.7` (0.7.7+10072, id 507291267, 20 tệp, commit `81916260`). Kiểm lại: `python -X utf8 scripts/release/verify_release_077.py`. Kết quả thử: `tests/0.7.7/TEST_PLAN_077.md`.
- 7 kho plugin đã đồng bộ mã nguồn 0.7.7 ngày 02/01/2027 (chủ dự án duyệt, gộp qua nhánh `sync/0.7.7`). Chưa dựng hay chạy thử riêng từng kho.
- **Bài học đồng bộ plugin:** bảng tệp trong `plugin_sync_*.ps1` không tự theo kịp mã mới, bản đầu của 0.7.7 sót 33 tệp (gói bộ lọc, `web_capture.dart`, `vertical_text_view.dart`…). Trước khi chạy, so bảng với các tệp mới từ bản trước (`git diff --diff-filter=A --name-only v0.7.6 v0.7.7 -- overlay`). Khi so SHA-256 giữa Windows và GitHub, bỏ `\r` trước.
- **Không làm:** APKPure (chủ dự án đã bỏ).
- **Chưa thử:** cài trực tiếp `.appxbundle`, Windows 10 và ARM64, Android TV thật, ngắt mạng trên Windows, YouTube và hình trong hình với gói cuối.
- **Việc chủ dự án yêu cầu cho bản nâng cấp sau (02/01/2027):**
  1. **Nút xoá từng mục lịch sử.** `history_screen.dart` đã có hộp thoại xoá ở dạng danh sách (`isGridView: false`) nhưng không màn nào mở dạng này, dạng lưới chưa có nút. Chỉ xoá mục được chọn, giữ tiến độ tập và phim đã tải. Xong thì xoá nốt lịch sử của 5 phim thử trên Note 9 (Conan, Shinja Zero, Seitokai, Nia Liston, Dark Summoner).
  2. **Lỗi: khi vào hình trong hình (PiP) thì video không phát tiếp.** Chủ dự án gặp ở các nguồn Film & Movie, cụ thể là YouTube (0.7.4 từng sửa YouTube không chạy tiếp sau PiP ở r22, commit `a3d44260`, `d29f264b`; gói 0.7.7 cuối chưa thử lại). Nghi vấn đầu tiên: `base.js` của trang YouTube tự dừng phim khi khung còn 228x128, bản 0.7.4 ghi là giới hạn (`TECHNICAL_UPDATE_NOTES.md`, r18) và chỉ cho phát tiếp khi mở lại toàn màn hình. Xác định trước YouTube đang phát bằng trình phát thường hay trang web. Chưa rõ thiết bị và lỗi xảy ra lúc vào hay lúc thoát PiP; gặp lại lỗi trước khi sửa. Thử YouTube trước, rồi các nguồn Film & Movie khác ở cả trình phát của ứng dụng và trình phát web. Chỗ xem trước: `_enterPip`, `_onPipEvent` trong `anime_player_view.dart` (`_onPipEvent` chỉ đổi cờ `_inPip` và lưu vị trí, không kiểm video còn chạy); `_pip`, `_onPip` trong `web_player.dart`; `yomi_pip.dart`, `MainActivity.kt`. Thử vào PiP bằng nút, phím Quay lại và tự vào khi về màn hình chính, rồi thoát PiP; đạt khi vị trí phát vẫn tăng.
  3. **Tính năng "Đề Xuất" cho bản Samsung TV (Tizen).** Bản điện thoại đã có ở `overlay/lib/yomihub/browse/yomi_suggestions.dart` (đếm thể loại trong thư viện và lịch sử, tìm theo thể loại ở các nguồn đã cài, bỏ bộ đã có trong thư viện, xếp hạng); bản Tizen chưa có, `tizen/js/sample_data.js` chỉ có danh mục mẫu. Phải chạy trên Chromium 47 và dùng được bằng điều khiển TV.
  4. **Tự động cập nhật tiện ích và kho tiện ích cho bản Samsung TV (Tizen).** Hiện TV chỉ tải lại kho khi bấm nút (`fetchAllReposJson` trong `tizen/js/app.js`, không có lịch tự chạy); `addRepoEntries` trong `tizen/js/extensions.js` đã biết nhận nguồn có số bản mới hơn. Việc cần làm: tự tải lại các kho đã thêm khi mở ứng dụng và theo chu kỳ, tự dùng bản tiện ích mới, báo cho người dùng biết nguồn nào vừa lên bản, có công tắc bật/tắt. Mất mạng hay tệp mới hỏng thì vẫn dùng bản cũ; không đổi tiện ích đang phát phim. Đối chiếu cách làm của bản điện thoại (`overlay/lib/services/fetch_sources_list.dart`).
- **Để sang bản sau (việc còn lại khác):** HotPhim trên Samsung TV tua quanh giây 900; giữ đúng máy chủ khi rời ứng dụng ngay sau khi bấm tải; thử hết máy chủ dự phòng khi tải HLS; phần còn lại của giao diện Mangayomi 0.9.96.
