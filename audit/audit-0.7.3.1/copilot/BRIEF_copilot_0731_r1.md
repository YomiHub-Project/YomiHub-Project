# BRIEF GitHub Copilot – YomiHub 0.7.3.1 – lượt r1 (Claude, 15/12/2026 15:55)

Đọc trước: `A.I Brain - Second Brain/` 00→13, `TECHNICAL_UPDATE_NOTES.md` mục "0.7.3.1" ở đầu mục 1.
KHÔNG sửa tệp, KHÔNG commit/push, KHÔNG mở `secrets/`. Trả lời ngay trong khung chat (Claude sẽ sao lại vào `audit/audit-0.7.3.1/copilot/`).

## Việc C1 – Rà mã thay đổi 0.7.3.1 (đọc, báo lỗi theo dòng)
1. `overlay/lib/yomihub/library/library_hub.dart` – `activityTabs`, `buildMainNav`, `YomiLibraryHub.stripFor`: Thông báo là tab đầu nhóm "Hoạt động" (giao diện Mới, không TV); nút chuông riêng biến mất khi đã gộp; Cập nhật+Lịch sử đều tắt → giữ chuông như 0.7.2. Tìm trường hợp sai: thứ tự lưu cũ có `/notifications`, ẩn `/notifications`, mọi thư viện tắt, TV, bố cục Cũ.
2. `overlay/lib/modules/main_view/main_screen.dart` – tab `/notifications` trong `_hubTab`, `_UpdatesBadgeWidget(withNotices:)` (ValueListenableBuilder + StreamBuilder), `validLocations`, nhấn đúp Hoạt động.
3. `overlay/lib/yomihub/browse/source_overview.dart` – nút Mở trong trình duyệt, Cài đặt (`/extension_detail`, `late Source source`), chip "Short" (`YomiShorts.supports`).
4. `overlay/windows/runner/Runner.rc` (ProductVersion "0.7.3.1+10068"), `overlay/pubspec.yaml` (0.7.3+10068).
5. `scripts/media/make_icons_0731.py` – đọc ICO thô, ghi ICO BMP/PNG (header BITMAPINFOHEADER, AND mask), tỉ lệ theo sheet.
6. `scripts/build/build_0731*.ps1`, `scripts/packaging/make_*_0731.ps1`, `scripts/sync/sync_0731.ps1`, `scripts/release/*_0731.ps1` – sao từ `*_073`: tìm chỗ còn sai phiên bản (0.7.3 vs 0.7.3.1, 10067 vs 10068, Appx Version 0.7.3.1, tên test `yh_073_*` phải giữ nguyên).
Ghi kết quả dạng bảng: Tệp:dòng | Mức (Cao/Vừa/Thấp) | Vấn đề | Đề xuất sửa (diff ngắn).

## Việc C2 – Văn bản phát hành
`audit/audit-0.7.3.1/release/YomiHub-0.7.3.1-changelog.md` và `README_0731.md` (phần "Có gì mới ở 0.7.3.1"): sai chính tả, câu khó hiểu, mô tả không khớp mã.

Xong: dòng cuối ghi `DONE C1 C2`.
