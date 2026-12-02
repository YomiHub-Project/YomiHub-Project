
## 20/11/2026 — YomiHub 0.6.3 (0.6.3+56)

### 1. Yêu cầu và phạm vi
- Yêu cầu chủ dự án 20/11 sáng: log `logs (12).txt`, `Project_YomiHub.xlsx` (Feature Check 43 mục, YomiHub Update 14 mục), `Project_GitHub.xlsx`, `Ke_Hoach_App_Quan_Ly_Tu_Sach_Ca_Nhan.xlsx` (tính năng mới Tủ Sách Cá Nhân). Gói: APK Android 7.0+, APK `android6`, `YumiHub Android TV` (bỏ Comic, Novel, Google Play Books, Booru, Tủ Sách Cá Nhân), Windows 10/11 x64 (`.appxbundle`, `Setup.exe`, portable). Thống nhất: Windows 10/11 x64 (không Windows 7), Tủ Sách làm bản MVP pha 1, Claude không nhập mật khẩu Anime47.
- Ba phiên Claude (sáng; 10:29–13:05; 13:15–) + Google Antigravity (/swarm 1–3) + ChatGPT Codex (/swarm 1). Tiến độ chi tiết: `audit/audit-0.6.3/notes/PROGRESS_063.md`.

### 2. Tính năng mới
1. **Tủ Sách Cá Nhân** (`overlay/lib/yomihub/bookshelf/`, route `/bookshelf`, nút cạnh Booru App, bật/tắt trong "Bật/Tắt tính năng & Nguồn mở rộng", ẩn trên TV): tìm không dấu/viết tắt/số tập, huy hiệu sở hữu (Đã có / Có bản thường – chưa Limited / Chưa mua), quét mã vạch ISBN (Google Books → Open Library, cache), chống mua trùng theo bộ/tập/phiên bản, tập thiếu, Cần mua, tập mới nhất, thư mục Limited/Artbook/Goods (phụ kiện + ảnh), thống kê, nhập/xuất CSV, sao lưu cùng ứng dụng (hộp Hive `yomihub_bookshelf`, công tắc riêng). Giao diện do Antigravity /swarm 1 thiết kế (`bookshelf/ui/*`).
2. **Tự chuyển qua Tor khi trang bị chặn** (`yomihub/vpn/auto_tor.dart`, `YomiAutoTorClient` trong `services/http/m_client.dart`, `YomiAutoTorSelector` trong `YomiVpn.kt`, ảnh bìa trong `custom_extended_image_provider.dart`, worker LNReader trong `services/isolate_service.dart`): lỗi TLS EOF/DNS/kết nối bị ngắt khi Tor đang chạy → gửi lại qua Tor 1 lần và nhớ tên miền trong phiên. Công tắc ở VPN & DNS (mặc định bật).
3. **Giao diện YomiHub New Version thích ứng** (`ui/mangayomi_v2/mv2_adaptive.dart`): thanh bên thu gọn cho tablet/TV/Windows, lưới thẻ theo kích thước, tiêu điểm D-pad trên TV.
4. **Hợp nhất trên danh sách chương**: chip "Đã hợp nhất · N nguồn" + bộ chọn tiện ích thành viên (`manga_detail_view.dart`).
5. **+46 liên kết Dự án GitHub** (không thêm công cụ tấn công) và **+228 chuỗi × 18 ngôn ngữ** (mỗi tệp 1.955 khóa).

### 3. Lỗi đã sửa
| # | Lỗi (nguồn) | Sửa | Tệp |
|---|---|---|---|
| 1 | Tiện ích bị nhà mạng chặn (TLS EOF, DNS, connection closed) dù Tor đang chạy nhưng tiện ích ngoài Phạm vi (log 12) | Tự chuyển qua Tor (mục 2.2) | `auto_tor.dart`, `m_client.dart`, `YomiVpn.kt`, `eval/mihon/service.dart` |
| 2 | Tor báo "kẹt" giả khi app bị treo nền (log 12) | `TorStallTracker(pauseGap)` | `vpn/tor_fallback.dart`, `vpn_service.dart` |
| 3 | Ảnh bìa trả trang HTML chặn (log 12) | nhớ tên miền, tải lại qua Tor | `custom_extended_image_provider.dart` |
| 4 | Lỗi nguồn khó hiểu (Aidoku JSON, headless browser, SSL, TLS reset) | thêm gợi ý | `extensions/ext_errors.dart` |
| 5 | Thể Loại DamCoNuong hiện ⓘ, không chọn được (chủ dự án 11:28) | TriState trong Group + tự sửa bộ lọc đã lưu trong Isar (chỉ nguồn Mihon) | `services/fetch_sources_list.dart`, `eval/mihon/service.dart` |
| 6 | LNReader (Hako…) không biết Tor đang bật (log 12, Antigravity LOG_COVERAGE) | worker nhận bản chụp VPN + auto-Tor | `services/isolate_service.dart` |
| 7 | Trang Cập nhật đọc Isar đồng bộ trên luồng UI (log 20/11 08:16, khung 891 ms) | nạp truyện bất đồng bộ | `perf/updates_preload.dart`, `updates_screen.dart` |
| 8 | Nhật ký nhiễu (Đề Xuất, `logo.png`) | INFO / bỏ dòng lặp | `main.dart`, … |
| 9–17 | 9 lỗi tiềm ẩn do ChatGPT Codex rà mã (`audit/audit-0.6.3/codex/REVIEW_CODE_063.md`) | Tủ Sách: `_save` trả bool, nhập CSV hoàn tác + báo lỗi khi không lưu được; CSV chỉ gộp khi tên khớp chính xác (không gộp "Solaris"/"Solaris Plus"); đọc cột "Trạng thái đọc"; thêm hàng loạt xóa mục Cần mua; `ctx.mounted` ở 3 hộp chọn ảnh. Auto-Tor: tối đa 1 lượt Tor/yêu cầu, chỉ gửi lại POST/PUT khi lỗi trước khi tới máy chủ (`safeToResend`); bản chụp worker thay thế tập host; tắt công tắc xóa cấu hình JVM; Kotlin dùng `Cfg` bất biến. Trang Cập nhật: dựng lại cache mỗi lần phát | `bookshelf_store.dart`, `bookshelf_scan_screen.dart`, `bookshelf_dialogs.dart`, `auto_tor.dart`, `m_client.dart`, `vpn_service.dart`, `vpn_screen.dart`, `YomiVpn.kt`, `updates_preload.dart` |

Extension Repo (đẩy 13:52, `da00bd1..9d4b588`): Hako Novel bỏ headless browser, FikFap API_URL + ảnh bìa, Phimmoi miền `phimmoii.run`, Anime47 lọc thể loại `?genres=<id>`. AVSub: mọi miền bị chặn DNS ở nhà mạng – không sửa được trong tiện ích.

### 4. Feature Check (43) và YomiHub Update (14)
Bảng đầy đủ từng mục (trạng thái + `tệp:dòng`): `audit/audit-0.6.3/codex/TUN_063_DRAFT.md` mục 1–2 (Codex, đối chiếu `antigravity/FEATURE_CHECK_063.md`). Tóm tắt (bản nháp Codex lúc 13:24, trước kiểm thử lần 6): Feature Check 32 Đã làm / 11 Một phần (1, 2, 3, 7, 9, 10, 13, 18, 27, 30, 43 – các mục "toàn bộ"/"mọi tiện ích"/kiểm tổng thể không thể đóng hẳn); YomiHub Update 7 Đã làm / 7 Một phần (R2 log, R4 bộ lọc, R6 Yomikiru/Nyora…, R7 Frank Yomik/Fingerprint, R9 Isar libmdbx, R15 README/trang chủ – hoàn tất khi phát hành, R16 treo/lag) + R14 Tủ Sách (MVP pha 1: 16/30 chức năng đủ, 11 một phần, 3 chưa).

### 5. Thay đổi mã
`git diff --stat v0.6.2 -- overlay` (trước đợt sửa Codex): 61 tệp, +13.333 / −51 dòng; lớn nhất là `bookshelf/ui/*` (~5.500 dòng) và `mv2_adaptive.dart` (1.490). Test mới: `yh_063_autotor_test` (5), `yh_063_bookshelf_test` (13), `yh_063_filter_genre_tristate_test` (3), `yh_063_isolate_vpn_test` (2) – 23/23 ĐẠT (job f063_g04, 13:39); `dart analyze` các tệp đổi: 0 error/warning.

### 6. Dựng và kiểm thử
- Dây chuyền `run_063_main.ps1`: lần 1 dừng ở sync (thiếu tag `v0.6.2` cục bộ → `git fetch --tags`); lần 2–5 dừng tay để thêm sửa; **lần 6** (13:44) là bản phát hành.
- Thiết bị: Note 9 adb `offline` (Windows nhận ADB Interface; chưa rõ nguyên nhân) → kiểm Xiaomi 15T (Android 16) qua Phone Link. APK 10:58: Tủ Sách, DamCoNuong, công tắc Tor, Hợp nhất, Booru, nhật ký. APK lần 5 (13:41): Thể Loại DamCoNuong ô chọn + lọc Action ra kết quả, Hako tải + đọc chương, trang Cập nhật, nhật ký "Chỉ lỗi" không ERROR. Ảnh `audit/audit-0.6.3/evidence/xiaomi/`.
- **Note 9 (SM-N960N, Android 10) – APK lần 6 (bản phát hành, 14:51–15:06):** cài đè 0.6.2 (2055) → 0.6.3 (2056); thanh điều hướng có Tủ Sách cạnh Booru; Tủ Sách thêm bộ, tập 1/3 → cảnh báo thiếu tập 2 + Thêm vào Cần mua, Chọn hàng loạt 1-5 → đủ 5 tập, Cần mua chỉ còn tập 6 (tập tiếp theo); công tắc Tự chuyển qua Tor bật/tắt/bật đúng; nhật ký phiên 0 ERROR, 1 WARNING (kho kohiden.xyz – lỗi cũ). Ảnh `evidence/note9/n01–n19_b6_*`, video `v01_b6_tusach.mp4`, `v02_b6_vpn_nhatky.mp4`. Note 9 từng `offline` (10:00–14:50) rồi tự vào lại, chưa rõ nguyên nhân.
- Công cụ: Git/GitHub (job PowerShell), Flutter/Gradle (Android SDK), Visual Studio Build Tools (Windows), VS Code, Phone Link, Google Antigravity /swarm, ChatGPT Codex /swarm, Node (test tiện ích).
