# Bản vá chờ gộp vào lần build lại (không áp vào overlay trước khi quyết định build lại – quy tắc 21: mã phát hành = mã đã dựng)
- `antigravity/patches_066/r4_01_manga_filter_sheet_clamp.diff` [TB] – sheet bộ lọc: khi chiều cao còn lại < 200 px (điện thoại xoay ngang + bàn phím) không ép 200 px; SafeArea vào trong SizedBox. `git apply --check` exit 0 (Antigravity 26/11 ~00:40).
Quyết định: chờ Codex review r2 (03:25). Nếu có lỗi khác cần sửa → áp tất cả rồi build lại 1 lần; nếu không → đưa vào 0.6.6.1 / ghi "Đã biết" trong changelog.
