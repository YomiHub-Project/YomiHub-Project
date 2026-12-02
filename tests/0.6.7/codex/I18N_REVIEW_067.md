# Rà bản dịch 0.6.7 · G2

Phạm vi gồm hai khóa thông báo kết quả kiểm tra kho trong 66 tệp JSON. Ứng dụng gán **p0** là số kho thành công, **p1** là số kho lỗi, **p2** là bản xem trước tên kho và lý do lỗi, **p3** là số kho lỗi ngoài ba mục đầu tiên. Đối chiếu `overlay/lib/modules/browse/browse_screen.dart:247` và `overlay/lib/modules/browse/browse_screen.dart:253`.

- Cả 132 bản dịch gốc có đúng tập biến. Có 65 bản dịch dạng dài dùng số `+{p3}` trần trước dấu đóng ngoặc. Đề xuất thêm từ chỉ số kho còn lại hoặc cách viết tương đương theo ngôn ngữ.
- Bản tiếng Nhật, Hàn, Thái và Trung giản thể đặt bộ đếm sau danh sách lỗi. Đề xuất đặt bộ đếm ngay sau **p1**.
- Mỗi bản dịch đề xuất định danh rõ hai nhóm theo kết quả kiểm tra. Dùng cách ghi số hoặc từ chỉ số lượng phù hợp ngôn ngữ và giữ `+{p3}` trong biến thể dài.

## Đối chiếu theo bản địa hóa

| Mã | Vị trí hai khóa | Điểm rà chính |
|---|---|---|
| am | `overlay/assets/yomihub_i18n/am.json:1568`, `overlay/assets/yomihub_i18n/am.json:1569` | Mơ hồ về đơn vị số kho còn lại |
| ar | `overlay/assets/yomihub_i18n/ar.json:1568`, `overlay/assets/yomihub_i18n/ar.json:1569` | Mơ hồ về đơn vị số kho còn lại |
| as | `overlay/assets/yomihub_i18n/as.json:1568`, `overlay/assets/yomihub_i18n/as.json:1569` | Mơ hồ về đơn vị số kho còn lại |
| be | `overlay/assets/yomihub_i18n/be.json:1568`, `overlay/assets/yomihub_i18n/be.json:1569` | Mơ hồ về đơn vị số kho còn lại |
| bg | `overlay/assets/yomihub_i18n/bg.json:1568`, `overlay/assets/yomihub_i18n/bg.json:1569` | Mơ hồ về đơn vị số kho còn lại |
| bn | `overlay/assets/yomihub_i18n/bn.json:1568`, `overlay/assets/yomihub_i18n/bn.json:1569` | Mơ hồ về đơn vị số kho còn lại |
| ca | `overlay/assets/yomihub_i18n/ca.json:1568`, `overlay/assets/yomihub_i18n/ca.json:1569` | Mơ hồ về đơn vị số kho còn lại |
| cs | `overlay/assets/yomihub_i18n/cs.json:1568`, `overlay/assets/yomihub_i18n/cs.json:1569` | Mơ hồ về đơn vị số kho còn lại |
| da | `overlay/assets/yomihub_i18n/da.json:1568`, `overlay/assets/yomihub_i18n/da.json:1569` | Mơ hồ về đơn vị số kho còn lại |
| de | `overlay/assets/yomihub_i18n/de.json:1568`, `overlay/assets/yomihub_i18n/de.json:1569` | Mơ hồ về đơn vị số kho còn lại |
| el | `overlay/assets/yomihub_i18n/el.json:1568`, `overlay/assets/yomihub_i18n/el.json:1569` | Mơ hồ về đơn vị số kho còn lại |
| en | `overlay/assets/yomihub_i18n/en.json:1568`, `overlay/assets/yomihub_i18n/en.json:1569` | Diễn đạt p0 là số kho thành công |
| es | `overlay/assets/yomihub_i18n/es.json:1568`, `overlay/assets/yomihub_i18n/es.json:1569` | Mơ hồ về đơn vị số kho còn lại |
| es_419 | `overlay/assets/yomihub_i18n/es_419.json:1568`, `overlay/assets/yomihub_i18n/es_419.json:1569` | Mơ hồ về đơn vị số kho còn lại |
| et | `overlay/assets/yomihub_i18n/et.json:1568`, `overlay/assets/yomihub_i18n/et.json:1569` | Mơ hồ về đơn vị số kho còn lại |
| eu | `overlay/assets/yomihub_i18n/eu.json:1568`, `overlay/assets/yomihub_i18n/eu.json:1569` | Mơ hồ về đơn vị số kho còn lại |
| fa | `overlay/assets/yomihub_i18n/fa.json:1568`, `overlay/assets/yomihub_i18n/fa.json:1569` | Mơ hồ về đơn vị số kho còn lại |
| fi | `overlay/assets/yomihub_i18n/fi.json:1568`, `overlay/assets/yomihub_i18n/fi.json:1569` | Mơ hồ về đơn vị số kho còn lại |
| fil | `overlay/assets/yomihub_i18n/fil.json:1568`, `overlay/assets/yomihub_i18n/fil.json:1569` | Mơ hồ về đơn vị số kho còn lại |
| fr | `overlay/assets/yomihub_i18n/fr.json:1568`, `overlay/assets/yomihub_i18n/fr.json:1569` | Mơ hồ về đơn vị số kho còn lại |
| gl | `overlay/assets/yomihub_i18n/gl.json:1568`, `overlay/assets/yomihub_i18n/gl.json:1569` | Mơ hồ về đơn vị số kho còn lại |
| gu | `overlay/assets/yomihub_i18n/gu.json:1568`, `overlay/assets/yomihub_i18n/gu.json:1569` | Mơ hồ về đơn vị số kho còn lại |
| he | `overlay/assets/yomihub_i18n/he.json:1568`, `overlay/assets/yomihub_i18n/he.json:1569` | Mơ hồ về đơn vị số kho còn lại |
| hi | `overlay/assets/yomihub_i18n/hi.json:1568`, `overlay/assets/yomihub_i18n/hi.json:1569` | Mơ hồ về đơn vị số kho còn lại |
| hr | `overlay/assets/yomihub_i18n/hr.json:1568`, `overlay/assets/yomihub_i18n/hr.json:1569` | Mơ hồ về đơn vị số kho còn lại |
| hu | `overlay/assets/yomihub_i18n/hu.json:1568`, `overlay/assets/yomihub_i18n/hu.json:1569` | Mơ hồ về đơn vị số kho còn lại |
| id | `overlay/assets/yomihub_i18n/id.json:1568`, `overlay/assets/yomihub_i18n/id.json:1569` | Mơ hồ về đơn vị số kho còn lại |
| it | `overlay/assets/yomihub_i18n/it.json:1568`, `overlay/assets/yomihub_i18n/it.json:1569` | Mơ hồ về đơn vị số kho còn lại |
| ja | `overlay/assets/yomihub_i18n/ja.json:1568`, `overlay/assets/yomihub_i18n/ja.json:1569` | Bộ đếm 件 gắn nhầm sau danh sách |
| ka | `overlay/assets/yomihub_i18n/ka.json:1568`, `overlay/assets/yomihub_i18n/ka.json:1569` | Mơ hồ về đơn vị số kho còn lại |
| kk | `overlay/assets/yomihub_i18n/kk.json:1568`, `overlay/assets/yomihub_i18n/kk.json:1569` | Mơ hồ về đơn vị số kho còn lại |
| km | `overlay/assets/yomihub_i18n/km.json:1568`, `overlay/assets/yomihub_i18n/km.json:1569` | Mơ hồ về đơn vị số kho còn lại |
| kn | `overlay/assets/yomihub_i18n/kn.json:1568`, `overlay/assets/yomihub_i18n/kn.json:1569` | Mơ hồ về đơn vị số kho còn lại |
| ko | `overlay/assets/yomihub_i18n/ko.json:1568`, `overlay/assets/yomihub_i18n/ko.json:1569` | Bộ đếm 개 gắn nhầm sau danh sách |
| lo | `overlay/assets/yomihub_i18n/lo.json:1568`, `overlay/assets/yomihub_i18n/lo.json:1569` | Mơ hồ về đơn vị số kho còn lại |
| lt | `overlay/assets/yomihub_i18n/lt.json:1568`, `overlay/assets/yomihub_i18n/lt.json:1569` | Mơ hồ về đơn vị số kho còn lại |
| lv | `overlay/assets/yomihub_i18n/lv.json:1568`, `overlay/assets/yomihub_i18n/lv.json:1569` | Mơ hồ về đơn vị số kho còn lại |
| ml | `overlay/assets/yomihub_i18n/ml.json:1568`, `overlay/assets/yomihub_i18n/ml.json:1569` | Mơ hồ về đơn vị số kho còn lại |
| mr | `overlay/assets/yomihub_i18n/mr.json:1568`, `overlay/assets/yomihub_i18n/mr.json:1569` | Mơ hồ về đơn vị số kho còn lại |
| ms | `overlay/assets/yomihub_i18n/ms.json:1568`, `overlay/assets/yomihub_i18n/ms.json:1569` | Mơ hồ về đơn vị số kho còn lại |
| my | `overlay/assets/yomihub_i18n/my.json:1568`, `overlay/assets/yomihub_i18n/my.json:1569` | Mơ hồ về đơn vị số kho còn lại |
| nb | `overlay/assets/yomihub_i18n/nb.json:1568`, `overlay/assets/yomihub_i18n/nb.json:1569` | Mơ hồ về đơn vị số kho còn lại |
| ne | `overlay/assets/yomihub_i18n/ne.json:1568`, `overlay/assets/yomihub_i18n/ne.json:1569` | Mơ hồ về đơn vị số kho còn lại |
| nl | `overlay/assets/yomihub_i18n/nl.json:1568`, `overlay/assets/yomihub_i18n/nl.json:1569` | Mơ hồ về đơn vị số kho còn lại |
| or | `overlay/assets/yomihub_i18n/or.json:1568`, `overlay/assets/yomihub_i18n/or.json:1569` | Mơ hồ về đơn vị số kho còn lại |
| pa | `overlay/assets/yomihub_i18n/pa.json:1568`, `overlay/assets/yomihub_i18n/pa.json:1569` | Mơ hồ về đơn vị số kho còn lại |
| pl | `overlay/assets/yomihub_i18n/pl.json:1568`, `overlay/assets/yomihub_i18n/pl.json:1569` | Mơ hồ về đơn vị số kho còn lại |
| pt | `overlay/assets/yomihub_i18n/pt.json:1568`, `overlay/assets/yomihub_i18n/pt.json:1569` | Mơ hồ về đơn vị số kho còn lại |
| pt_BR | `overlay/assets/yomihub_i18n/pt_BR.json:1568`, `overlay/assets/yomihub_i18n/pt_BR.json:1569` | Mơ hồ về đơn vị số kho còn lại |
| ro | `overlay/assets/yomihub_i18n/ro.json:1568`, `overlay/assets/yomihub_i18n/ro.json:1569` | Mơ hồ về đơn vị số kho còn lại |
| ru | `overlay/assets/yomihub_i18n/ru.json:1568`, `overlay/assets/yomihub_i18n/ru.json:1569` | Mơ hồ về đơn vị số kho còn lại |
| si | `overlay/assets/yomihub_i18n/si.json:1568`, `overlay/assets/yomihub_i18n/si.json:1569` | Mơ hồ về đơn vị số kho còn lại |
| sk | `overlay/assets/yomihub_i18n/sk.json:1568`, `overlay/assets/yomihub_i18n/sk.json:1569` | Mơ hồ về đơn vị số kho còn lại |
| sl | `overlay/assets/yomihub_i18n/sl.json:1568`, `overlay/assets/yomihub_i18n/sl.json:1569` | Mơ hồ về đơn vị số kho còn lại |
| sq | `overlay/assets/yomihub_i18n/sq.json:1568`, `overlay/assets/yomihub_i18n/sq.json:1569` | Mơ hồ về đơn vị số kho còn lại |
| sr | `overlay/assets/yomihub_i18n/sr.json:1568`, `overlay/assets/yomihub_i18n/sr.json:1569` | Mơ hồ về đơn vị số kho còn lại |
| sv | `overlay/assets/yomihub_i18n/sv.json:1568`, `overlay/assets/yomihub_i18n/sv.json:1569` | Mơ hồ về đơn vị số kho còn lại |
| ta | `overlay/assets/yomihub_i18n/ta.json:1568`, `overlay/assets/yomihub_i18n/ta.json:1569` | Mơ hồ về đơn vị số kho còn lại |
| te | `overlay/assets/yomihub_i18n/te.json:1568`, `overlay/assets/yomihub_i18n/te.json:1569` | Mơ hồ về đơn vị số kho còn lại |
| th | `overlay/assets/yomihub_i18n/th.json:1568`, `overlay/assets/yomihub_i18n/th.json:1569` | Bộ đếm แห่ง gắn nhầm sau danh sách |
| tr | `overlay/assets/yomihub_i18n/tr.json:1568`, `overlay/assets/yomihub_i18n/tr.json:1569` | Mơ hồ về đơn vị số kho còn lại |
| uk | `overlay/assets/yomihub_i18n/uk.json:1568`, `overlay/assets/yomihub_i18n/uk.json:1569` | Mơ hồ về đơn vị số kho còn lại |
| ur | `overlay/assets/yomihub_i18n/ur.json:1568`, `overlay/assets/yomihub_i18n/ur.json:1569` | Mơ hồ về đơn vị số kho còn lại |
| uz | `overlay/assets/yomihub_i18n/uz.json:1568`, `overlay/assets/yomihub_i18n/uz.json:1569` | Mơ hồ về đơn vị số kho còn lại |
| zh | `overlay/assets/yomihub_i18n/zh.json:1568`, `overlay/assets/yomihub_i18n/zh.json:1569` | Bộ đếm 个 gắn nhầm sau danh sách |
| zh_Hant | `overlay/assets/yomihub_i18n/zh_Hant.json:1568`, `overlay/assets/yomihub_i18n/zh_Hant.json:1569` | Mơ hồ về đơn vị số kho còn lại |

## Kiểm chứng tĩnh

- `git apply --check -- audit/audit-0.6.7/codex/patches_067_r2/G2_repo_refresh_i18n.diff` trả mã 0. `git apply --numstat` xác nhận 66 tệp, mỗi tệp thay đúng 2 dòng.
- Dùng Node.js `JSON.parse` đọc cả 66 JSON gốc và 66 bản sửa trong bộ nhớ. Đối chiếu thứ tự khóa trước/sau và mọi giá trị ngoài hai khóa. Đủ 132/132 bản dịch có đúng các biến, mỗi biến xuất hiện đúng một lần.
- Thay thử biến với 7 kho thành công, 4 kho lỗi, 3 mục xem trước và 1 kho ngoài danh sách. 132/132 chuỗi giữ trọn nội dung p2, và 66/66 biến thể dài cho ra `+1`.
- Đối chiếu SHA-256 của 66 tệp gốc trước và sau khi tạo diff. Đây là rà tĩnh và biên tập, chưa có đối chiếu bởi người bản ngữ cho từng bản địa hóa hoặc xác nhận thông báo trên thiết bị, nhất là các bản RTL.

Bản vá đề xuất nằm tại `patches_067_r2/G2_repo_refresh_i18n.diff`.
