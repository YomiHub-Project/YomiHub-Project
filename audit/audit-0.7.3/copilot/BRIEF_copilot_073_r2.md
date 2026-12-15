# BRIEF GitHub Copilot – YomiHub 0.7.3 – Lượt r2 (/swarm) – 15/12/2026 11:30

> **[Claude (Anthropic) điều phối thay mặt Kiệt]** KHÔNG hỏi lại, KHÔNG triển khai ngoài 2 phần dưới. r1 của bạn: cả 5 bản vá đã được Claude áp và test thật ĐẠT (c10). Dây chuyền dựng lần 6 đang chạy – ĐỪNG đụng `D:\yh\*`. Hết token/credits thì ghi phần dở vào NOTES.

`ROOT` = `D:\A.I Project\A.I Project - YomiHub Project\YomiHub-Project`. `OUT` = `ROOT\audit\audit-0.7.3\copilot`.
Đọc trước: mục 0.7.3 đầu `ROOT\TECHNICAL_UPDATE_NOTES.md`; `ROOT\audit\audit-0.7.3\release\YomiHub-0.7.3-changelog.md`; `ROOT\audit\audit-0.7.3\release\README_073.md`.

## Quy tắc cứng (như r1)
- Chỉ ghi vào `OUT\`. KHÔNG sửa `overlay/`, `tizen/`, `scripts/`, `README.md`, `TECHNICAL_UPDATE_NOTES.md`, `D:\yh\*`. Bản vá `.patch` trên mã HIỆN TẠI, đường dẫn `overlay/...` hoặc `tizen/...`, **LF**, `git -c core.autocrlf=false apply --check` exit 0.
- KHÔNG `flutter build/test`, KHÔNG `git commit/push`, KHÔNG xoá tệp, KHÔNG adb. KHÔNG mở `secrets\`, `*.jks`, `keystore-password.txt`. KHÔNG `ls -R`/tìm đệ quy cả `D:\A.I Project`, `D:\yh`, `src\`.
- **Mã hoá: mọi tệp .md ghi UTF-8 (có dấu tiếng Việt)** – r1 `C1\FREEZE_073.md` bị mất dấu thành `?`; kiểm lại tệp sau khi ghi.
- Tiến độ `OUT\NOTES_073_r2.md`; xong phần nào tạo `OUT\DONE_073_r2_<phần>.txt`; cuối lượt cập nhật `OUT\SUMMARY_copilot_073.md` (thêm mục r2) + `OUT\DONE_073_r2_ALL.txt`.
- Mọi khẳng định kèm `tệp:dòng`; không "ĐẠT" khi chưa có bằng chứng.

## Phần C3 – Đối chiếu tài liệu phát hành với mã (đầu ra `C3\DOCS_CHECK_073.md`)
Với TỪNG gạch đầu dòng trong "Có gì mới ở 0.7.3" của `release\README_073.md` và 13 mục "Sửa lỗi"/"Fixes" của `release\YomiHub-0.7.3-changelog.md`: tìm mã thật trong `overlay/` (hoặc `tizen/`) chứng minh, ghi `tệp:dòng`; đánh dấu **ĐÚNG / SAI / PHÓNG ĐẠI / KHÔNG TÌM THẤY**. Đề xuất câu thay thế (giữ văn phong, VI + EN) cho mục SAI/PHÓNG ĐẠI. Không sửa trực tiếp tệp; ghi đề xuất vào C3.

## Phần C4 – Rà ẩn nội dung trên TV (đầu ra `C4\TV_HIDE_REVIEW_073.md`, `patches\C4\`)
Yêu cầu chủ dự án: bản "YumiHub Android TV" và Samsung TV (Tizen) KHÔNG có Comic (truyện tranh), Novel (tiểu thuyết), Google Play Books, Booru – kể cả lối vào gián tiếp. Rà tĩnh:
1. Android TV: mọi lối vào (router `overlay/lib/router/router.dart`, thanh điều hướng, Thêm/More, Cài đặt, tìm kiếm toàn cục, Lịch sử, Cập nhật, Tải xuống, Hợp nhất, QR/deep link, nhập kho, thông báo có nút "Xem", widget, intent chia sẻ/mở tệp CBZ/EPUB/PDF) có điều kiện `kIsTvBuild || isTv` chưa. Liệt kê lối vào CÒN SÓT kèm `tệp:dòng` + cách tái hiện bằng remote D-pad.
2. Tizen `tizen/js/**`, `tizen/index.html`: có chuỗi/nút/route nào dẫn tới manga/novel/booru/books không.
3. Lối vào sót thật → bản vá nhỏ + test `overlay/test/yh_073_c4_<tên>_test.dart` (kiểm tĩnh hoặc widget).
