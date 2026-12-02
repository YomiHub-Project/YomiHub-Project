# Tiến độ R2-1 (ui-auditor) — Kiểm tra che/đè/tràn UI YomiHub 0.6.6

- **22:00 25/11/2026**: Đã đọc `BRIEF_COMMON_066.md`, `BRIEF_antigravity_066_r2.md`, `mv2_nav_shell.dart` (cách Claude sửa `extendBody: false`, `Mv2FloatingNavScope enabled: false`).
- Đã quét danh sách tệp trong `overlay/lib/` và tìm vị trí `Positioned(`, `bottomNavigationBar`, `bottomSheet`, `showModalBottomSheet`, `floatingActionButton`, `Mv2FloatingNavScope`, `Shiori`.
- Tiếp theo: kiểm tra sâu 3 shell giao diện (`main_screen.dart`, `shiori_nav_bar.dart`, `mv2_adaptive.dart`, `system_insets.dart`, `restore_bottom_padding.dart`, `bottom_select_bar.dart`) và rà các màn hình chính, hộp thoại, sheet, `Row`.

- **22:02 25/11/2026**: Đã kiểm tra các shell (`mv2_nav_shell.dart`, `mv2_adaptive.dart`, `shiori_nav_bar.dart`, `main_screen.dart`, `system_insets.dart`, `restore_bottom_padding.dart`), các màn hình FAB (`categories_screen.dart`, `source_repositories.dart`, `custom_button_screen.dart`, `apk_inspector_screen.dart`, `merge_screen.dart`, `foreign_downloads.dart`, `extensions_repo_screen.dart`, `download_queue_screen.dart`, `manga_details_view.dart`, `manga_detail_view.dart`, `bookshelf_home_screen.dart`), và `image_actions_dialog.dart`, `bookshelf_dialogs.dart`.
- Đã phát hiện nhiều lỗi cụ thể về FAB đè mục cuối, `bottomInset` của `BookshelfHomeScreen` bị sai sau khi `Mv2FloatingNavScope` tắt, dialog cố định `height: 400/420`, và nút sheet ảnh bị ép xuống dòng trên màn hẹp.
- Tiếp theo: quét các màn hình còn lại (`more/settings/`, `browse/`, `reader/`, `anime/`, `novel/`, `yomihub/`).

- **22:08 25/11/2026**: Hoàn tất rà soát 6 nhóm lỗi UI trên cả 3 giao diện (Old, Shiori, New Version `mv2`) cho Android và Windows.
- Đã xuất báo cáo chi tiết tại `UI_OVERLAP_066.md` gồm 19 điểm (10 Cao, 7 TB, 2 Thấp; trong đó UI-12 gộp 4 tệp dialog cố định chiều cao).
- Đã tạo 3 tệp patch unified diff sạch trong `patches_066/`: `ui_01_fab_bottom_padding.diff`, `ui_02_narrow_row_overflow.diff`, `ui_03_dialog_height_360x640.diff`. Cả 3 tệp đều `git apply --check` exit 0 (riêng lẻ và gộp cả 3).
