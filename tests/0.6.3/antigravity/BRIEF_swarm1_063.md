# [Claude (Anthropic) điều phối thay mặt Kiệt] – YomiHub 0.6.3 – /swarm 1 (THIẾT KẾ)

Gốc dự án: `D:\A.I Project\A.I Project - YomiHub Project\YomiHub-Project`
ĐỌC TRƯỚC: `A.I Brain - Second Brain\00_README_READ_FIRST_DOC_TRUOC.md`, `01_architecture_kien_truc.md`, `07_performance_rules_cac_quy_tac_thuc_hien.md`.

## Quy tắc cứng
- KHÔNG sửa `overlay\`, `jobs\`, `scripts\`, `D:\yh\`, `src\`; KHÔNG git commit/push; KHÔNG cài/gỡ app; KHÔNG `ls -R`/`Get-ChildItem -Recurse` trên `D:\A.I Project`, `D:\yh`, `src\` (quy tắc 19 – làm nghẽn ổ). Chỉ đọc đúng tệp được nêu.
- Chỉ ghi vào `audit\audit-0.6.3\antigravity\` (mã vào `staging\`, ghi chú vào `NOTES_swarm1_<tác tử>.md` – cập nhật sau MỖI bước, 1 dòng/bước, có giờ).
- Không chạy `flutter`/`dart` (Claude chạy analyze/test qua runner). Không ghi mật khẩu/token.
- Dart phải biên dịch với Flutter 3.47.6 / Dart 3.13; chỉ dùng gói có trong `overlay\pubspec.yaml` (có: hive, http, mobile_scanner 7, file_picker 12, flutter_riverpod, go_router, cached_network_image/extended_image…). Mọi chữ hiển thị dùng `tr('...')` (`package:mangayomi/yomihub/i18n/...` – xem cách dùng trong `overlay\lib\yomihub\booru\booru_screen.dart`); chuỗi mới + bản dịch 18 ngôn ngữ (ar, as, de, en, es, es_419, fr, hi, id, it, ja, ko, pt, pt_BR, ru, th, tr, zh) vào `staging\i18n_swarm1.json` dạng {"khoá tiếng Việt": {"en":..., ...}}. Khoá `tr()` luôn là MỘT literal (không ghép 2 chuỗi).

## @bookshelf_ui – Giao diện "Tủ Sách Cá Nhân" (tính năng mới, YomiHub Update mục 14)
Đặc tả: `audit\audit-0.6.3\input\Ke_Hoach_App_Quan_Ly_Tu_Sach_Ca_Nhan.xlsx` (sheet Tinh_Nang_Chi_Tiet FN-01…FN-30, Luong_Hoat_Dong). Lớp dữ liệu ĐÃ VIẾT (chỉ đọc, KHÔNG sửa): `overlay\lib\yomihub\bookshelf\bookshelf_store.dart` (BookshelfStore.instance: init, search, latestList, gapsOf, shoppingList, stats, addVolume/addVolumes (trả duplicate), createSeries, addFolder, addWish, lookupIsbn, matchSeries, recordScan, exportCsv/importCsv, touchRecent…), `bookshelf_models.dart`, `bookshelf_logic.dart`. Phong cách giao diện như `overlay\lib\yomihub\booru\booru_screen.dart` (ChangeNotifier → AnimatedBuilder/ListenableBuilder).
Viết vào `staging\bookshelf\lib\yomihub\bookshelf\ui\`:
1. `bookshelf_home_screen.dart` – class `BookshelfHomeScreen` (route `/bookshelf`, là tab điều hướng như Booru): thanh tìm kiếm lớn giữa trên (FN-01, tìm khi gõ, gợi ý "One Piece 105", "jjk"), kết quả thẻ ngang có huy hiệu màu theo `BsOwnership` (xanh lá Đã có / cam Có bản thường – chưa Limited / đỏ Chưa mua, FN-02), dưới thanh tìm: 6 bộ gần đây (FN-03); nút menu (Drawer hoặc SegmentedButton) mở các tab: Tủ truyện (lưới/danh sách, lọc Đang ra/Trọn bộ/Thiếu tập – FN-06), Tập mới nhất hiện có (FN-05), Bản Limited, Cần mua (FN-25), Thống kê (FN-24); nút nổi Quét mã vạch (FN-07); menu ⋮: Nhập/Xuất CSV (FN-30 – dùng FilePicker), Thêm bộ mới.
2. `bookshelf_series_screen.dart` – `BookshelfSeriesScreen(seriesId)`: đầu trang kiểu MyAnimeList (nền mờ ảnh bìa, ảnh bìa, tên, tác giả, NXB, trạng thái, Đã có/Tổng – FN-10), cảnh báo tập thiếu (gapsOf), lưới ô số tập (FN-12: chạm = Đã mua/bỏ, giữ = ghi chú/giá/nơi mua/trạng thái đọc/cho mượn; nút "Chọn hàng loạt" nhập "1-50"), phiên bản Thường/Limited/Đặc biệt, thư mục phiên bản khác (FN-13 – tạo/đặt tên, item có checklist phụ kiện FN-15), sửa thông tin bộ + tên gọi khác (aliases, FN-23), xóa bộ.
3. `bookshelf_scan_screen.dart` – `BookshelfScanScreen`: `MobileScanner` (formats ean13/ean8/upcA), nhập ISBN tay (Windows/không camera), chế độ quét hàng loạt (FN-20, chống quét lặp 3 s, màn duyệt cuối phiên). Luồng (sheet Luong_Hoat_Dong A): đã có → cảnh báo đỏ "BẠN ĐÃ CÓ TẬP NÀY!" + hỏi bản Thường hay Limited (FN-21); chưa có nhưng thuộc bộ đã có (`matchSeries`) → "Thêm Tập X vào bộ Y?" (FN-19); bộ mới → tra `lookupIsbn`, không có thì form tạo nhanh 3 trường (FN-09). Ghi `recordScan`.
4. `bookshelf_dialogs.dart` – các hộp thoại dùng chung (thêm/sửa bộ, sửa tập, cảnh báo trùng FN-26 "Vẫn thêm (bản thứ 2)").
5. `staging\bookshelf\INTEGRATION.md` – ghi chú tích hợp (Claude tự nối router/thanh điều hướng/công tắc).
Tiêu chí ĐẠT: đủ 5 tệp; chỉ gọi API có thật trong bookshelf_store.dart (đúng tên + tham số); không import gói ngoài pubspec; mọi chữ qua tr(); i18n_swarm1.json có đủ 18 ngôn ngữ cho mọi khoá mới.

## @adaptive_ui – "YomiHub New Version" cho máy tính bảng / TV / Windows (0.6.2 chỉ có trên điện thoại)
Đầu vào (chỉ đọc): `overlay\lib\yomihub\ui\mangayomi_v2\*.dart`, `overlay\lib\yomihub\ui\ui_style.dart`, `overlay\lib\modules\main_view\main_screen.dart` (rail máy tính/TV ~dòng 700–800, thanh dưới ~900–960), `overlay\lib\yomihub\library\library_hub.dart`.
Việc: `staging\adaptive\lib\yomihub\ui\mangayomi_v2\mv2_adaptive.dart` – rail điều hướng kiểu New Version (bo góc, nhãn, chỉ báo viên thuốc, thu gọn được) cho màn rộng ≥ 600 dp và Windows, focus D-pad rõ cho TV (viền + phóng to), lưới thẻ truyện co giãn theo bề rộng; `staging\adaptive\INTEGRATION.md` – chính xác tệp/dòng cần sửa trong main_screen.dart để khi chọn New Version thì rail dùng mv2_adaptive (giữ nguyên Old Version).
Tiêu chí ĐẠT: 2 tệp; tên lớp/hàm trong INTEGRATION khớp mã thật (Claude grep lại).

## @reviewer
Khi 2 tác tử xong: đọc mã staging, kiểm mọi import/tên API có thật trong overlay, ghi `REVIEW_swarm1_063.md` (lỗi biên dịch nghi ngờ, chỗ thiếu). Không dừng trước khi cả 2 phần đủ tệp.

Báo xong: dòng cuối "XONG <giờ>" trong từng NOTES.
