# Copilot r3 – C5 rà logo trong ứng dụng (18:06–18:11, Claude chép từ chat; DONE C5)
| Tệp:dòng | Mức | Vấn đề | Quyết định Claude |
|---|---|---|---|
| about_screen.dart:42-45; more_screen.dart:56-59; loading_icon.dart:19-22 | Thấp | `BoxFit.cover` cao 100 có thể cắt mép nếu bị ép rộng < 100 | Logo nằm giữa cột rộng → không cắt; để 0.7.4 (`BoxFit.contain`) |
| constant.dart:18-28; backup.dart:83; restore.dart:242; unified_restore.dart:668 | — | `appIconAssets[0/1]` (icon-black/icon-red) khớp pixel logo gốc thu nhỏ, không phải glyph | Giữ |
| constant.dart:23; mipmap-anydpi-v26/launcher_icon.xml:8 | — | `icon-glyph.png` vẫn khai báo, dùng cho biểu tượng đơn sắc Android 13+ | Giữ (Android yêu cầu đơn sắc) |
| main_screen.dart:1646,1664-1670; mv2_adaptive.dart:723-750; mv2_nav_shell.dart:531-563 | — | `accent` vẫn dùng cho nhãn BETA / biểu tượng dự phòng | Không thừa biến |
Kết luận Copilot: 7 vị trí dùng `yomiLogoAsset` không tô màu; không còn nơi vẽ glyph làm logo trong `overlay/lib`.
