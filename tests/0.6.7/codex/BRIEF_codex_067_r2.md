# ChatGPT Codex — Phần G, đợt 2 (0.6.7) — đọc `audit/audit-0.6.7/coordination/BRIEF_COMMON_067.md` trước

Giao 26/11/2026 22:58. Dây chuyền dựng 0.6.7 đang chạy trên máy. Chỉ ghi vào `audit/audit-0.6.7/codex/`. Git chỉ đọc. KHÔNG sửa `overlay/`, KHÔNG chạy flutter/build/job runner, KHÔNG push. Antigravity đang sửa `Yomi-Website/` — không đụng.

Tác tử gợi ý: @code_reviewer, @i18n_reviewer, @ci_writer, @verifier.

## G1. @code_reviewer → `codex/REVIEW_CODE_067.md`
Rà toàn bộ thay đổi 0.6.7: `git diff 065d314 -- overlay` + tệp chưa theo dõi trong `overlay/` (`git status --short overlay`). Trọng tâm: `local_image_uri.dart` + `YomiTools.kt` (`readUri`), `ImageHostBreaker` + `custom_extended_image_provider.dart`, `builtin_extensions.dart` (di trú tên kho, khoá `repo_migrated_067`), `global_search_screen.dart` (`FetchGate`, `GlobalSearchDeadSources`), `backup_format.dart`, `anime_player_view.dart`, `repo_log_format.dart` + `isolate_service.dart` + `fetch_item_sources.dart` + `browse_screen.dart`.
Mỗi lỗi: `tệp:dòng`, kịch bản tái hiện cụ thể, mức (Cao/TB/Thấp), đề xuất sửa. Lỗi Cao/TB kèm diff đề xuất trong `codex/patches_067_r2/` (kiểm `git apply --check`, KHÔNG áp). Không liệt kê vấn đề phong cách.

## G2. @i18n_reviewer → `codex/I18N_REVIEW_067.md` (+ diff trong `codex/patches_067_r2/`)
2 khoá mới trong 66 tệp `overlay/assets/yomihub_i18n/*.json`: `Kho thành công: {p0}. Kho lỗi: {p1} ({p2}).` và `… ({p2}; +{p3} kho khác).` — bản dịch được ghép tự động từ khoá cũ (ví dụ `ja.json` thành "失敗：{p1} ({p2}) 件" sai trật tự). Rà từng ngôn ngữ: giữ đủ `{p0}..{p3}`, trật tự tự nhiên, `+{p3}` có nghĩa "thêm N kho khác". Xuất diff sửa (JSON hợp lệ, giữ thứ tự khoá).

## G3. @ci_writer → `codex/ci/android-build.yml` (bản nháp cho 0.6.8, KHÔNG chép vào `.github/`)
Workflow GitHub Actions dựng APK Android 7.0+ (3 ABI) + APK TV (`IS_TV_BUILD`) từ `src/mangayomi-*` + `overlay/` theo đúng các bước trong `scripts/build/build_067_android.ps1` và `scripts/sync/sync_067.ps1` (Flutter 3.47.6, Rust/cargo, NDK). Bí mật (`YH_GOOGLE_*`, `YH_DROPBOX_APP_KEY`, keystore) chỉ qua `secrets.*`, KHÔNG ghi giá trị. Ghi `codex/CI_PLAN_068.md`: những bước máy local làm mà Actions chưa làm được (engine Flutter vá, android6, Windows MES/JRE), ước thời gian chạy.

## G4. @verifier → `codex/REVIEW_067_r2.md`
Kiểm G1–G3 bằng chứng thật (lệnh đã chạy + kết quả), không bí mật trong mọi tệp, không chuỗi "Kiritokmn Extension Repo".

Tiến độ: `codex/NOTES_067.md` (mục r2) 5 phút/lần; xong ghi `codex/DONE_067_r2.txt`.
