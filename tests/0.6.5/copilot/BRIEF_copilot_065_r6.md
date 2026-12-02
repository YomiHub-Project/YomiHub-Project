# GitHub Copilot — đợt 6 (giao 09:35 25/11/2026)
Bối cảnh: bản dựng 0.6.5 (logo glyph) xong 09:29; đang chờ test bộ lọc Quốc Gia (x065_b07_country) rồi dựng lại toàn bộ (x065_build_main4, ~2,5 giờ). Kiểm thử thiết bị: release/NOTE9_CLAUDE_065.md + antigravity/DEVICE_RESULT_065_v3.md.

## Việc (chỉ đọc mã/ghi báo cáo, KHÔNG sửa overlay/docs/Second Brain gốc)
1. **Review thay đổi mới của Claude** → `copilot/REVIEW_r6.md` (tệp:dòng, mức độ, diff đề xuất):
   - `overlay/lib/yomihub/filters/filter_v2_classifier.dart` (`_kOriginValues`, `_optionLabels`, `_looksLikeOrigin`, nhánh mới trong `classify`) + 3 test cuối `overlay/test/yh_062_filter_v2_classifier_test.dart` — tìm trường hợp phân loại nhầm (ví dụ 'my', 'han', 'comic' quá rộng?), đề xuất thêm test.
   - `overlay/utils/constant.dart` → thực ra `overlay/lib/utils/constant.dart` (`appIconAssets[2]` = icon-glyph.png), `overlay/assets/app_icons/icon-glyph.png`; tìm mọi chỗ dùng appIconAssets[2] KHÔNG tô màu (nếu có sẽ hiện glyph trắng trên nền trắng).
   - `overlay/lib/utils/log/logger.dart` (`redactSecrets`), `overlay/lib/yomihub/backup/yomi_backup_extras.dart` (`_runtimeKeys`, migrateUrl khi khôi phục), `overlay/lib/yomihub/cloud/cloud_backup_screen.dart` (`_makeBackup`), `overlay/lib/modules/more/data_and_storage/providers/storage_usage.dart` (Isolate.run).
2. **Kiểm tra trước phát hành** → `copilot/RELEASE_PRECHECK_065.md`:
   - Đọc `scripts/release/release_065.ps1`: liệt kê chính xác tệp sẽ upload, tag, repo, nhánh; xác nhận KHÔNG upload gì trong `secrets/`, keystore, `audit/**/evidence`; điểm nào có thể hỏng (asset trùng tên, giới hạn 2 GB/asset, tag đã tồn tại).
   - Đối chiếu `codex/README_065_final.md` + `release/docs_065/**` với danh sách tệp thật `output/0.6.5` (18 tệp, xem `SHA256SUMS-0.6.5.txt`): mọi link tải đúng tên.
   - Viết script `copilot/verify_sha256_065.ps1` (chỉ đọc) kiểm SHA256SUMS khớp tệp thật — để Claude chạy sau lần dựng lại.
3. **Changelog bổ sung** → `copilot/CHANGELOG_065_patch.md` (đoạn để Claude chèn vào `release/YomiHub-0.6.5-changelog.md`, VI + EN): (a) bộ lọc Quốc Gia nhận "Type: Manga/Manhwa/Manhua"/Nhật-Hàn-Trung; (b) Đã biết: trình duyệt trong app trên Windows báo ERR_PROXY_CONNECTION_FAILED khi cài đặt VPN bật dịch vụ cho WebView nhưng dịch vụ chưa chạy (`vpn_service.dart:394`).
4. **Bản vá 0.6.6** → `copilot/patches_066/V15_webview_proxy.diff` + mục trong README.md: chỉ đặt `--proxy-server` cho WebView2 khi dịch vụ VPN đã thật sự chạy (hoặc báo rõ trong trình duyệt); `git apply --check` trên overlay, ghi kết quả.
Quy tắc chung: không bí mật, không xoá tệp, không ghi "ĐẠT" thiếu bằng chứng. Tiến độ 5 phút/lần `copilot/NOTES_r6.md`, xong `copilot/DONE_r6.txt`. Viết tiếng Việt.
