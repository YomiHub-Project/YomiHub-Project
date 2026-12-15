# Copilot r2 – YomiHub 0.7.3.1 (16:33–16:35, Claude chép từ khung chat; DONE C3 C4)

## C3 – TV và giao diện Cũ
| Tệp:dòng | Mức | Vấn đề | Xử lý |
|---|---|---|---|
| main_screen.dart:815-824,1618-1623; base_library_tab_screen.dart:43-48 | Vừa | Trên TV huy hiệu Cập nhật có thể đếm cả truyện/tiểu thuyết không hiển thị (bộ đếm chỉ xét hideItems) | **Claude sửa 16:38**: `_UpdatesBadgeWidget` tính `tvOnly = isTv \|\| kIsTvBuild \|\| animeOnlyTvMode` → `hideManga/hideNovel: tvOnly \|\| …`; test `yh_0731_test` +1 (8/8 ĐẠT, analyze 0) |
| library_hub.dart:76-95,139-149; router.dart:239 | — | TV và giao diện Cũ không gộp Hoạt động; chuông riêng dẫn tới Thông báo (trừ khi ẩn trong cài đặt) | Đúng thiết kế |
| notification_center.dart:280-283,473-494,677-681 | — | Chuông đếm mục chưa đọc, 99+ | Không sai |
| main_screen.dart:1239-1285; mv2_adaptive.dart:1300-1391; source_overview.dart:197-250,349-355 | Chưa xác minh | Tiêu điểm D-pad tới nút Cài đặt / Short trên TV | Claude kiểm trên AVD TV |
| source_overview.dart:126-129,230-239; yomi_shorts.dart:62-74 | — | Short chỉ hiện cho nguồn anime | Không thấy đường hiện chip cho truyện/tiểu thuyết |
| tizen/index.html:64-69; tizen/js/app.js:224-240,2412-2433 | — | Tizen có Thông báo, Lịch sử, Cập nhật riêng | Không cần đổi trong 0.7.3.1 |

## C4 – So với v0.7.3 (overlay, tizen, scripts; chưa gồm sửa 16:38)
- 105 tệp, +1.433 / −35 dòng (số dòng không tính nội dung ảnh nhị phân).
- Test mới: 1 tệp `overlay/test/yh_0731_test.dart`.
- 87 ảnh logo/banner thay: Android 27, ứng dụng Windows 5, Appx 52, ICO Windows 1, Tizen 2; + 2 XML adaptive Android → 89 tệp liên quan logo.
