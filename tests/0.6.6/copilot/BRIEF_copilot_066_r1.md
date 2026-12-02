# GitHub Copilot — Phần C, đợt 1 (0.6.6) — đọc `coordination/BRIEF_COMMON_066.md` trước

## C1. Tủ Sách Cá Nhân → `copilot/BOOKSHELF_GAP_066.md` + `copilot/patches_066/bookshelf_*.diff`
- Kế hoạch: `audit/audit-0.6.4/input/Ke_Hoach_App_Quan_Ly_Tu_Sach_Ca_Nhan.xlsx` (đọc bằng Python openpyxl/pandas, chỉ đọc; các mã FN-xx). Mã hiện tại: grep `bookshelf` trong `overlay/lib/yomihub/**` + test `overlay/test/*bookshelf*`.
- Bảng: mỗi FN → Đã có (tệp:dòng) / Thiếu / Lỗi. Tham khảo thêm sheet "Personal Bookshelf Project" (Ritesh2211/Personal-Bookshelf-main, AndyHazz/bookshelf.koplugin, Lt0/bookshelf, AKASH-PRASAD7/Personal-Bookshelf) – chỉ lấy ý tưởng tính năng, không chép mã có giấy phép không tương thích.
- Viết bản vá diff cho tối đa 6 mục thiếu quan trọng nhất (ưu tiên: nhập/xuất CSV ổn định, tìm/lọc/sắp xếp, thống kê, trạng thái đọc/mượn, ảnh bìa, sao lưu Tủ Sách trong bản sao lưu app). Có `git apply --check`. Mọi chuỗi hiển thị qua hệ i18n hiện có (`yomihub_i18n/*.json`, ghi danh sách khoá mới + bản VI/EN).

## C2. patches_066 (0.6.5 để lại) → `copilot/PATCHES_066_RECHECK.md`
- Chạy lại `git apply --check` `audit/audit-0.6.5/copilot/patches_066/ALL_066.diff` và `V15_webview_proxy.diff` trên `overlay/` hiện tại (KHÔNG áp thật). Viết các test đã đề xuất trong README đó (V8, V9, V12, V13, V14) thành `copilot/patches_066/tests_066.diff` (tệp `overlay/test/yh_066_patches_test.dart`).

## C3. (đợt 2, khi Claude báo) rà diff `git diff v0.6.5 -- overlay` → `copilot/REVIEW_066_r2.md`.

Tiến độ `copilot/NOTES_066.md`; xong `copilot/DONE_066_r1.txt`.
