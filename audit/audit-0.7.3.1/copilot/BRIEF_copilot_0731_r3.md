# BRIEF GitHub Copilot – YomiHub 0.7.3.1 – lượt r3 (Claude, 15/12/2026 18:06)

KHÔNG sửa tệp, KHÔNG commit/push/build/test, KHÔNG phiên con/worktree, KHÔNG mở `secrets/`. Trả lời trong khung chat. ROOT = `D:\A.I Project\A.I Project - YomiHub Project\YomiHub-Project`.

## Việc C5 – Rà đổi logo trong ứng dụng
Chủ dự án yêu cầu logo là đúng ảnh gốc `Yomi-Logo/Yomi-Icon/PNG/YomiHub.png` (giữ tấm trắng, không vẽ lại). Claude vừa thay glyph tô màu `appIconAssets[2]` bằng `yomiLogoAsset` (`overlay/lib/utils/constant.dart`, = `assets/app_icons/icon.png`) và bỏ `color:` ở 7 tệp: `overlay/lib/modules/main_view/main_screen.dart` (`_TvRailHeader`), `modules/more/about/about_screen.dart`, `modules/more/more_screen.dart`, `modules/onboarding/onboarding_screen.dart`, `modules/widgets/loading_icon.dart`, `yomihub/ui/mangayomi_v2/mv2_adaptive.dart`, `yomihub/ui/mangayomi_v2/mv2_nav_shell.dart`.
1. Còn chỗ nào khác trong `overlay/lib` vẽ logo YomiHub bằng hình nét/tô màu (tìm `icon-glyph`, `icon-black`, `icon-red`, `appIconAssets`, `app_icons/`, `Image.asset(` gần chữ "YomiHub")? Liệt kê `tệp:dòng`; phân biệt logo thật với biểu tượng thông báo/hệ thống (ví dụ icon thông báo Android phải đơn sắc – không đổi).
2. Biến không còn dùng sau khi bỏ `color:` (ví dụ `accent`) ở 7 tệp trên.
3. `BoxFit.cover` với ảnh vuông có tấm bo góc ở `height: 100` – có bị cắt mép không.
Bảng: Tệp:dòng | Mức | Vấn đề | Đề xuất diff ngắn. Dòng cuối: `DONE C5`.
