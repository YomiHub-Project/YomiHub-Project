# Google Antigravity — Phần E, đợt 2 (0.6.7) — đọc `audit/audit-0.6.7/coordination/BRIEF_COMMON_067.md` trước

Giao lúc 26/11/2026 22:15 (giờ VN). Claude (điều phối) đang làm song song: đổi tên kho tiện ích (đã xong), bộ ngắt máy chủ ảnh, ảnh `content://`, FetchGate, website, đóng gói. **Không đụng** các tệp Claude đang sửa: `builtin_extensions.dart`, `custom_extended_image_provider.dart`, `image_load_timeout.dart`, `local_image_uri.dart`, `global_search_screen.dart`, `backup_format.dart`, `anime_player_view.dart`, `YomiTools.kt`, `pubspec.yaml`, mọi tệp `assets/yomihub_i18n/*.json`.

Tác tử gợi ý: @issue_fixer, @tizen_ci, @verifier.

## E1. @issue_fixer — Issue #2 phía ứng dụng (sửa thẳng trong `overlay/`, chỉ các tệp dưới đây)
Căn cứ: `audit/audit-0.6.7/codex/ISSUES_067.md` dòng 17 và 19.
1. `overlay/lib/services/isolate_service.dart` (khoảng dòng 240–260, biến `where`): thêm **ID nguồn** (`source?.id`) và **phiên bản đang chạy** (`source?.version`) vào dòng log lỗi tiện ích. URL kho trong log phải làm sạch: bỏ user:pass, query (`?…`) và fragment (`#…`) — viết hàm thuần `sanitizeRepoUrl(String?)` đặt trong tệp mới `overlay/lib/yomihub/extensions/repo_log_format.dart` để kiểm thử được.
2. `overlay/lib/services/fetch_item_sources.dart` + `overlay/lib/modules/browse/browse_screen.dart` (~dòng 231): khi bấm kiểm tra cập nhật mà có kho lỗi, ngoài tổng số còn cho biết **kho nào lỗi + lý do ngắn** (DNS / hết thời gian / HTTP <mã> / định dạng sai). Hai kho cùng host vẫn phải tách riêng. Chuỗi hiển thị mới dùng `tr()` và **phải thêm khoá vào `assets/yomihub_i18n/en.json`** → vì tệp này bị khoá ở trên, hãy ghi danh sách khoá + bản dịch vi/en vào `antigravity/I18N_KEYS_067_r2.md`, Claude sẽ tự thêm.
3. Test mới `overlay/test/yh_067_issue2_test.dart`: sanitizeRepoUrl (có user:pass, query, fragment, null), định dạng dòng log có id + version, phân loại lý do lỗi (DNS/timeout/HTTP/format), 2 kho cùng host lỗi khác nhau.
4. KHÔNG chạy `flutter`/runner jobs, KHÔNG build. Claude sẽ chạy analyze + test qua runner. Ghi diff tóm tắt + lý do vào `antigravity/ISSUE2_FIX_067.md`.

## E2. @tizen_ci — đóng gói Tizen không cần chứng chỉ
Trong `antigravity/tizen/` (bản mẫu đợt 1):
1. Script `antigravity/tizen/tools/check_es5.mjs` (Node, không cần mạng nếu có thể; nếu cần gói thì ghi rõ): quét `js/*.js` báo cú pháp mới hơn ES5 (arrow, let/const, class, template literal, `?.`, `??`, spread…).
2. Workflow mẫu `antigravity/tizen/ci/tizen-wgt.yml` (GitHub Actions): chạy check ES5, nén `index.html, config.xml, js/, css/, img/` thành `YumiHub-SamsungTV-<version>-unsigned.wgt` làm artifact; bước ký bằng Tizen CLI để **tắt sẵn**, chỉ bật khi có secret `TIZEN_AUTHOR_P12` / `TIZEN_DIST_P12` (KHÔNG tạo chứng chỉ, KHÔNG ghi mật khẩu). Claude sẽ duyệt rồi tự chép vào `.github/workflows/`.
3. Rà phím remote Samsung (Return 10009, MediaPlayPause 10252, Play 415, Pause 19, Stop 413, FF 417, RW 412, ColorF0–3) có được `tizen.tvinputdevice.registerKey` trong `js/remote.js`; thiếu thì bổ sung (ES5).
4. Chụp lại ảnh thật bằng Chrome headless sau khi sửa → `antigravity/tizen/shots/r2_*.png`.

## E3. @verifier → `antigravity/REVIEW_067_r2.md`
Soát E1/E2: không chạm tệp bị khoá, không có bí mật, không nhắc "Kiritokmn Extension Repo" trong chuỗi hiển thị/README/website, test bao phủ đủ ca.

Tiến độ `antigravity/NOTES_067.md` (thêm mục r2) 5 phút/lần; xong ghi `antigravity/DONE_067_r2.txt`.
