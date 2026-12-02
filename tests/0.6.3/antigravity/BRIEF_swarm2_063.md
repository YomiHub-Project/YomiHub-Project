# [Claude (Anthropic) điều phối thay mặt Kiệt] – YomiHub 0.6.3 – /swarm 2 (THIẾT KẾ TÀI LIỆU & TRANG CHỦ)

Gốc dự án: `D:\A.I Project\A.I Project - YomiHub Project\YomiHub-Project`. Quy tắc cứng giống `BRIEF_swarm1_063.md` (chỉ ghi vào `audit\audit-0.6.3\antigravity\staging\docs\` + `NOTES_swarm2_<tác tử>.md`; không sửa overlay/docs/README thật, không git, không chạy flutter/dart, không ls -R). Mỗi khẳng định tính năng phải có đường dẫn tệp thật trong `overlay\lib` (Claude grep lại) – KHÔNG bịa tính năng.

## Thay đổi chính của 0.6.3 (Claude đã viết/tích hợp trong overlay)
1. Tủ Sách Cá Nhân (mới): `overlay\lib\yomihub\bookshelf\` (store/logic/models + ui/ từ /swarm 1) – nút cạnh Booru App (tab `/bookshelf`), bật/tắt trong "Bật/Tắt tính năng & Nguồn mở rộng" (`bookshelf_setting_tile.dart`), tìm nhanh không dấu + "One Piece 105", huy hiệu Đã có/Có bản thường/Chưa mua, quét mã vạch ISBN (mobile_scanner) + tra Google Books/Open Library, chống mua trùng (bộ, tập, phiên bản), phát hiện tập thiếu, danh sách cần mua, thư mục bản Limited + phụ kiện + ảnh, thống kê, nhập/xuất CSV, sao lưu cùng app (hộp `yomihub_bookshelf`, công tắc riêng). KHÔNG có trên bản Android TV.
2. Tự chuyển qua Tor khi trang bị chặn: `overlay\lib\yomihub\vpn\auto_tor.dart`, `services\http\m_client.dart` (YomiAutoTorClient), tiện ích APK: `eval\mihon\service.dart` + Kotlin `YomiAutoTorSelector` (YomiVpn.kt); công tắc trong VPN & DNS.
3. Tor: thời gian app bị treo nền không còn tính là "kẹt" (`tor_fallback.dart` pauseGap).
4. Ảnh bìa: trang chặn HTML (mangadex) → lần sau tải qua Tor (`custom_extended_image_provider.dart`).
5. Hợp nhất: dấu "Đã hợp nhất · N nguồn" + chọn nguồn đọc / chọn tiện ích trong bộ hợp nhất ngay trên danh sách chương (`modules\manga\detail\manga_detail_view.dart`).
6. Giao diện "YomiHub New Version" cho máy tính bảng / TV / Windows (`yomihub\ui\mangayomi_v2\mv2_adaptive.dart`, thanh bên thu gọn được, focus D-pad).
7. Gợi ý lỗi thân thiện: Aidoku JSON parse error, headless browser, chứng chỉ SSL, trang bị nhà mạng chặn (`yomihub\extensions\ext_errors.dart`).
8. 46 liên kết còn thiếu của sheet Project GitHub vào "Dự án GitHub đã sử dụng" (`yomihub\about\github_projects.dart`).
9. Bản dịch: 228 chuỗi mới × 18 ngôn ngữ.
Gói: 3 APK Android 7.0+, 3 APK Android 6.0 (`android6`), 3 APK "YumiHub Android TV" (bỏ Comic, Novel, Google Play Books, Booru, Tủ Sách Cá Nhân), Windows 10/11 x64 `.appxbundle` / `Setup.exe` / portable `.zip` / `-full.zip`.

## @page_designer – Trang chủ + Chính sách quyền riêng tư (YomiHub Update mục 15)
Đầu vào (chỉ đọc): `docs\index.html`, `docs\privacy.html`, `docs\assets\`.
Việc: `staging\docs\index.html` + `staging\docs\privacy.html` – hai trang CÙNG một hệ thiết kế (cùng header/nav có liên kết qua lại, cùng footer, cùng bảng màu/phông), thêm thẻ tính năng Tủ Sách Cá Nhân + tự chuyển Tor, nút Download chính → `https://github.com/kiritokmn1403/YomiHub-Project/releases/latest`, khu tải từng tệp trỏ `https://github.com/kiritokmn1403/YomiHub-Project/releases/download/v0.6.3/<tên tệp>` (tên tệp đúng mẫu `YomiHub-0.6.3-arm64-v8a.apk`, `YomiHub-0.6.3-android6-arm64-v8a.apk`, `YumiHub-Android-TV-0.6.3-arm64-v8a.apk`, `YomiHub-0.6.3-windows-x64-Setup.exe`, `YomiHub-0.6.3-windows-x64.appxbundle`, `YomiHub-0.6.3-windows-x64.zip`…; xem tên thật trong `output\0.6.2\` rồi đổi 0.6.2→0.6.3). Giữ mọi script hiện có của index.html (tự lấy link bản mới nhất). Chính sách quyền riêng tư bổ sung mục Tủ Sách (dữ liệu chỉ trên máy + sao lưu do người dùng chọn; tra ISBN gửi mã ISBN tới Google Books/Open Library).
Tiêu chí ĐẠT: 2 tệp HTML hợp lệ, không còn chữ "0.6.2" trong link tải, liên kết qua lại 2 trang.

## @doc_writer – README + changelog
1. `staging\docs\README_063.md`: chỉ giới thiệu ứng dụng & tính năng (dựa trên README.md hiện tại, cập nhật 0.6.3), nút Download → releases/latest, bảng link tải các tệp của Release v0.6.3 (như trên).
2. `staging\docs\YomiHub-0.6.3-changelog.md`: theo mẫu `audit\audit-0.6.2\release\YomiHub-0.6.2-changelog.md` (VI rồi EN), nội dung = 9 mục ở trên + "So với 0.6.2: tính năng mới / lỗi đã sửa". KHÔNG đưa phần "bằng chứng grep" vào changelog (để ở NOTES).
Tiêu chí ĐẠT: 2 tệp; mỗi tính năng ghi trong README có trong mã (ghi bằng chứng grep vào NOTES_swarm2_doc_writer.md).

## @reviewer
Kiểm 4 tệp: link đúng mẫu, không bịa tính năng, 2 trang HTML đồng nhất. Ghi `REVIEW_swarm2_063.md`. Xong: "XONG <giờ>" trong từng NOTES.
