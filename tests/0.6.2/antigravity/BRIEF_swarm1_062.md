# [Claude (Anthropic) điều phối thay mặt Kiệt] – YomiHub 0.6.2 – /swarm 1

Gốc dự án: `D:\A.I Project\A.I Project - YomiHub Project\YomiHub-Project`
ĐỌC TRƯỚC: `A.I Brain - Second Brain\00_README_READ_FIRST_DOC_TRUOC.md`, `01_architecture_kien_truc.md`, `07_performance_rules_cac_quy_tac_thuc_hien.md`.

## Quy tắc cứng
- KHÔNG sửa `overlay\`, `jobs\`, `scripts\`, `D:\yh\`, `src\`; KHÔNG git commit/push; KHÔNG cài/gỡ app; KHÔNG `ls -R`/`Get-ChildItem -Recurse` trên `D:\A.I Project`, `D:\yh`, `src\` (làm nghẽn ổ – quy tắc 19). Chỉ đọc đúng tệp được nêu.
- Chỉ ghi vào `audit\audit-0.6.2\antigravity\` (mã vào `staging\`, ghi chú vào `NOTES_swarm1_<tác tử>.md` – cập nhật sau MỖI bước, 1 dòng/bước, có giờ).
- Không chạy `flutter`/`dart` (Claude chạy test qua runner). Không ghi mật khẩu/token.
- Mã Dart phải biên dịch được với Flutter 3.47.6 / Dart 3.13 (KHÔNG dùng gói `material_ui` của Flutter 3.50), chỉ dùng gói đã có trong `overlay\pubspec.yaml`. Mọi chữ hiển thị dùng `tr('...')` (hàm i18n hiện có, xem `overlay\lib\yomihub\i18n\`) và liệt kê chuỗi mới + bản dịch 18 ngôn ngữ (ar, as, de, en, es, es_419, fr, hi, id, it, ja, ko, pt, pt_BR, ru, th, tr, zh) vào `staging\i18n_swarm1.json` dạng {"khoá": {"vi":..., "en":..., ...}}.

## @ui_designer – Giao diện mới theo Mangayomi bản mới nhất (v0.9.96)
Đầu vào: `src\mangayomi-0.9.96\lib\` (bản upstream mới nhất – chỉ đọc), so với `src\mangayomi\lib\` (nền đang dùng) và giao diện hiện tại `overlay\lib\yomihub\ui\ui_style.dart` (enum `YomiUiStyle { classic, modern }`), `overlay\lib\yomihub\ui\shiori\`, `overlay\lib\yomihub\ui\liquid_glass.dart`.
Việc:
1. `staging\newui\UI_DIFF_0996.md`: liệt kê thay đổi giao diện của 0.9.96 (thanh điều hướng, thẻ truyện, màn chi tiết, cài đặt, theme màu, font, bo góc, hiệu ứng), tệp upstream tương ứng, phần nào cần Flutter 3.50 và cách thay thế trên 3.47.6.
2. `staging\newui\lib\yomihub\ui\mangayomi_v2\`: hiện thực giao diện "YomiHub New Version" dựa trên 0.9.96 dưới dạng widget/theme độc lập: `mv2_theme.dart` (ThemeData sáng/tối), `mv2_nav_shell.dart` (khung điều hướng: rail trên Windows/màn rộng, thanh dưới trên điện thoại, D-pad focus cho TV), `mv2_manga_card.dart`, `mv2_section_header.dart`. Thêm giá trị thứ 3 đề xuất `YomiUiStyle.mangayomiV2` trong tệp ghi chú (KHÔNG sửa ui_style.dart thật – Claude tích hợp).
3. `staging\newui\INTEGRATION.md`: chính xác cần sửa tệp nào trong overlay, dòng nào, để công tắc Cài đặt › Giao Diện chọn được "YomiHub Old Version" / "YomiHub New Version".
Tiêu chí ĐẠT: đủ 3 mục, mỗi khẳng định trong UI_DIFF có đường dẫn tệp upstream thật (Claude sẽ grep lại).

## @filter_designer – Bộ lọc mới (sheet "New Filter")
Thiết kế (từ Excel, chủ dự án): hàng nút trên cùng: "Đặt Lại", "Nạp Bộ Lọc", "Đánh Dấu", "Bộ Lọc" (áp dụng). Các ô (thẻ gập/mở) theo thứ tự: "Sắp Xếp" (các lựa chọn sắp xếp), "Tình Trạng" (vd. Đang Tiến Hành/Hoàn Thành…), "Danh Mục", "Phân Loại Nội Dung", "Năm Phát Hành", "Tìm Theo", "Đánh Giá", "Bản Dịch", "Thể Loại" (tag). Mọi lựa chọn là Ô CHỌN (checkbox) – quy tắc dự án từ 0.6.0, dùng lại `overlay\lib\yomihub\filters\filter_checkbox.dart`; Sắp Xếp / Tìm Theo vẫn chọn-một (SelectFilter chỉ nhận 1 chỉ số – xem `multi_select_search.dart`); Thể loại có 3 trạng thái (✓ / ✗ loại trừ / trống) khi là TriState.
Đầu vào (chỉ đọc): `overlay\lib\eval\model\filter.dart` (SelectFilter, SortFilter, TriStateFilter, GroupFilter, CheckBoxFilter, TextFilter, HeaderFilter, SeparatorFilter), `overlay\lib\modules\manga\home\widget\filter_widget.dart`, `overlay\lib\yomihub\filters\filter_sheet.dart`, `filter_checkbox.dart`, `filter_loader.dart`, `multi_select_search.dart`, `filter_profiles.dart`.
Việc:
1. `staging\filter_v2\lib\yomihub\filters\filter_v2_classifier.dart`: hàm thuần `FilterV2Section classify(dynamic filter)` xếp mỗi bộ lọc của tiện ích (Mangayomi/Mihon/Aniyomi/Kotatsu/vBook/LNReader/IReader/Aidoku đều đã quy về các lớp trong filter.dart) vào 1 trong 9 ô theo tên (từ khóa nhiều ngôn ngữ: sort/order/sắp xếp/排序…, status/tình trạng/trạng thái…, genre/tag/thể loại/ジャンル…, year/năm…, type/category/danh mục/loại…, rating/đánh giá/score…, translation/language/bản dịch/ngôn ngữ…, content/rating 18+/phân loại…, search by/tìm theo…) và kiểu lớp; không khớp → ô "Khác" ở cuối. Kèm danh sách từ khóa dạng bảng hằng.
2. `staging\filter_v2\lib\yomihub\filters\filter_v2_sheet.dart`: widget bộ lọc mới nhận `List<dynamic> filters` + `onChanged`, `onReset`, `onLoad` (Nạp Bộ Lọc = tải lại bộ lọc từ tiện ích – gọi callback), `onBookmark` (Đánh Dấu = lưu bộ lọc hiện tại thành hồ sơ, xem filter_profiles.dart), `onApply`. KHÔNG làm mất trạng thái khi cuộn/gập ô (StatefulWidget, giống FilterWidget 0.6.0).
3. `staging\filter_v2\test\yh_062_filter_v2_classifier_test.dart`: ≥ 25 ca kiểm (tên tiếng Việt, Anh, Nhật, Trung, Bồ Đào Nha) cho classify.
4. `staging\filter_v2\INTEGRATION.md`: chỗ gắn vào FilterWidget + công tắc "Bộ lọc mới / Bộ lọc cũ" trong Cài đặt › Giao Diện (Claude tích hợp).
Tiêu chí ĐẠT: đủ 4 tệp, mã không import gói ngoài pubspec, test có ≥ 25 ca.

## @reviewer
Sau khi 2 tác tử xong: đọc lại mã staging, kiểm import tồn tại thật trong overlay (đường dẫn `package:mangayomi/...`), ghi `REVIEW_swarm1.md` (lỗi biên dịch nghi ngờ, chỗ thiếu). Không dừng trước khi cả 2 phần có đủ tệp.

Báo xong: ghi dòng cuối "XONG <giờ>" vào từng NOTES.
