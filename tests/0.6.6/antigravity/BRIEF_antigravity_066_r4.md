# BRIEF Antigravity — 0.6.6 đợt r4 (25/11/2026, sau 22:40)

Đọc trước: `../coordination/BRIEF_COMMON_066.md` (luật chung, bảo mật, chỉ ghi trong `audit/audit-0.6.6/antigravity/`, KHÔNG sửa `overlay/`, KHÔNG commit/push).

## Tình trạng đã nhận (Claude đã kiểm)
- r3 i18n: 65/65 tệp hợp lệ sau khi Claude sửa lt.json (dấu " chưa escape) và bổ sung 1 khóa thiếu ở ne, th. Đã gộp 1235 bản dịch vào overlay. Cảm ơn.
- review_01..04, ui_01..03: đã áp dụng. Bài học: diff có `$` và dấu " trong chuỗi JSON từng làm hỏng tệp → sinh diff bằng `git diff`, kiểm JSON bằng parser trước khi báo XONG.
- Codex B2_01 (generation guard cho fallbackBridge) đã áp dụng vào yomi_mes.dart.

## R4-1, R4-2 — Claude đã tự làm lúc 22:45 (Antigravity hết quota)
- 3 khóa A7 × 65 ngôn ngữ đã gộp vào overlay.
- UI-11, 15–19 đã sửa trực tiếp (xem TECHNICAL_UPDATE_NOTES mục 15). Việc của bạn: **@reviewer** đọc `git diff` các tệp sources_screen, mv2_manga_card, novel_reader_view, yomi_shorts, manga_home_screen, appearance_screen, reader_screen; ghi nhận xét vào `NOTES_066_r4_review.md` (lỗi bố cục, ngoặc, hồi quy). Không sửa overlay; đề xuất bằng diff riêng `patches_066/r4_xx.diff` nếu cần.

## R4-3 @device_tester — CHỜ tín hiệu
Chỉ bắt đầu khi có tệp `antigravity/GO_DEVICE_066.txt` (Claude tạo sau khi build xong). Làm theo DEVICE_TEST_PLAN_066.md: AVD YomiHub_TV_API34 (APK TV), OOS_Android6_API23 (APK android6), Windows Setup/portable/appx. Chụp màn hình + quay video vào `device_066/`. Không dùng máy Note 9 thật (Claude làm). Không đăng nhập hộ, không giải CAPTCHA.

## Khi xong
Tạo `DONE_066_r4.txt` liệt kê tệp đã giao và kết quả kiểm (JSON parse, git apply --check).
