# Google Antigravity — Phần D, đợt 2 (0.6.6) — nhận thêm phần của Codex + Copilot
Bối cảnh 21:58: ChatGPT Codex hết hạn mức (mở lại 26/11 02:10), GitHub Copilot hết AI credits tháng (5 ngày). Bạn nhận phần còn lại. Quy tắc cứng giữ nguyên `coordination/BRIEF_COMMON_066.md` (chỉ ghi trong `audit/audit-0.6.6/antigravity/`, không sửa overlay, không flutter/dart/gradle, không push).

## R2-1 @ui_auditor → `antigravity/UI_OVERLAP_066.md` (YÊU CẦU MỚI của Kiệt 21:35)
Kiệt gửi ảnh: tab Thêm, mục "Giới thiệu" (icon i) bị thanh điều hướng nổi (Mv2FloatingNavBar, giao diện "YomiHub New Version") che. Claude đã sửa gốc: `overlay/lib/yomihub/ui/mangayomi_v2/mv2_nav_shell.dart` (`extendBody: false`, `Mv2FloatingNavScope enabled:false`).
Việc: rà mã tìm MỌI chỗ khác có thể che/đè nút: `Positioned(bottom:` / `Stack` đè nội dung, `bottomSheet`, thanh dưới cố định (`BottomSelectBar`, `bottomNavigationBar`), `SafeArea` thiếu, `padding` cố định đáy, FAB đè mục cuối danh sách, hộp thoại/sheet chiều cao cố định tràn trên màn 360×640, `Row` không `Expanded/Flexible` gây tràn ngang (Windows cửa sổ hẹp 800 px). Mỗi điểm: `tệp:dòng`, màn hình, rủi ro, diff đề xuất (`antigravity/patches_066/ui_*.diff`, `git apply --check` exit 0). Ưu tiên 3 giao diện: Old Version, Shiori (modern), New Version (mv2).

## R2-2 @code_reviewer → `antigravity/REVIEW_CLAUDE_066.md`
Rà `git diff 7028da1 -- overlay` (thay đổi 0.6.6 của Claude + bản vá Copilot đã áp): `yomi_mes.dart` (MesUnavailableException, autoInstallWindows, fallbackBridge, needsAndroidRuntime, installWindows single-flight), `isolate_service.dart`, `yomi_suggestions.dart`, `ext_errors.dart`, `lnreader/service.dart` (relPath), `assets/yomihub_extensions/vbook.js` (__vbExpandLoads, __vbLooseDecls, wrap), `extensions_repo_screen.dart` (_countIdx), `mv2_nav_shell.dart`, Tủ Sách (`bookshelf_*`, `yomi_backup_extras.dart`). Mỗi lỗi: `tệp:dòng`, mức Cao/TB/Thấp, cách tái hiện, diff đề xuất.

## R2-3 @bookshelf_checker → `antigravity/BOOKSHELF_GAP_066.md`
Copilot đã viết + Claude đã áp `audit/audit-0.6.6/copilot/patches_066/bookshelf_ALL.diff` (CSV ; / tiền VNĐ / ngày dd/mm, sắp xếp, lọc đang cho mượn, mục Đang cho mượn, ảnh trong bản sao lưu). Lập bảng FN-01..30 của `audit/audit-0.6.4/input/Ke_Hoach_App_Quan_Ly_Tu_Sach_Ca_Nhan.xlsx` (đọc bằng Python, chỉ đọc) → Đã có (tệp:dòng) / Thiếu / Lỗi, sau khi đã áp bản vá.

KHÔNG chạy adb/AVD cho tới `antigravity/GO_DEVICE_066.txt`. Tiến độ `antigravity/NOTES_066_r2.md` ≤5 phút/lần; xong `antigravity/DONE_066_r2.txt`.
