# Khóa i18n mới cho Phần E1 (Đợt 2 — Issue #2)

Tệp `overlay/assets/yomihub_i18n/*.json` đang bị khóa trong đợt này nên các khóa `tr()` mới trong `overlay/lib/modules/browse/browse_screen.dart` được ghi tại đây để Claude hợp nhất vào `en.json` và các tệp ngôn ngữ khác.

| Khóa (`vi`) | Bản dịch `en` | Ghi chú sử dụng |
|---|---|---|
| `Kho thành công: {p0}. Kho lỗi: {p1} ({p2}).` | `Repositories checked: {p0}. Failed: {p1} ({p2}).` | Hiển thị khi có 1–3 kho lỗi (`p0`: số kho thành công, `p1`: số kho lỗi, `p2`: danh sách `nhãn kho (lý do)`). |
| `Kho thành công: {p0}. Kho lỗi: {p1} ({p2}; +{p3} kho khác).` | `Repositories checked: {p0}. Failed: {p1} ({p2}; +{p3} more).` | Hiển thị khi có từ 4 kho lỗi trở lên (`p2`: 3 kho đầu, `p3`: số kho lỗi còn lại). |

Ghi chú: Khóa `Kho thành công: {p0}. Kho lỗi: {p1}.` (dùng khi `result.failures.isEmpty`) đã có sẵn trong `overlay/assets/yomihub_i18n/en.json` (dòng 1567) và các tệp ngôn ngữ khác.
