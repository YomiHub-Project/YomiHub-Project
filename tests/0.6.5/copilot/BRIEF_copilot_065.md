# /swarm – GitHub Copilot – YomiHub 0.6.5 (đọc kèm BRIEF_common_065.md)
Thư mục ghi: `audit\audit-0.6.5\copilot\`. Chỉ đọc mã, không sửa. Nếu bạn không có lệnh /swarm, hãy làm tuần tự 3 phần dưới.

## Phần 1 – @cloud_research → `CLOUD_OAUTH_065.md`
Thiết kế (không viết vào overlay) luồng đăng nhập tài khoản để sao lưu cho app Flutter cài đặt (Android, Android TV, Windows), dựa trên tài liệu chính thức:
- **Microsoft OneDrive**: Microsoft identity platform v2 – auth code + PKCE cho public client (Windows: loopback `http://localhost:<port>`, Android: custom scheme / `msauth://`), device code flow cho TV; scope `Files.ReadWrite.AppFolder offline_access` hoặc `Files.ReadWrite`; endpoint upload/list/delete Graph (`/me/drive/special/approot`, upload session cho tệp > 4 MB).
- **Dropbox**: OAuth2 PKCE (`token_access_type=offline`, không cần secret), endpoint `files/upload`, `upload_session/*` (> 150 MB), `files/list_folder`, `files/delete_v2`; App folder.
- **TeraBox**: https://www.terabox.com/integrations/docs/vietnamese – luồng OAuth, endpoint upload (precreate/upload/create), giới hạn; ghi rõ nếu cần duyệt đối tác.
- Mỗi dịch vụ: các bước đăng ký app trên cổng nhà phát triển (redirect URI phải khai báo), giá trị cần lưu (chỉ Client ID/App key – không secret), mẫu request/response, mã lỗi hay gặp.
- Đối chiếu mã hiện có: `git grep -n "OneDrive\|Dropbox\|TeraBox\|client_id" -- overlay/lib/yomihub/cloud overlay/lib/yomihub/backup` – ghi tệp:dòng chỗ cần thêm "2 tùy chọn trong cùng mục" (đăng nhập tài khoản / Client ID tự nhập) như Google Drive đã làm (`google_oauth_config.dart`).

## Phần 2 – @integration_gap → `INTEGRATION_GAP_065.md`
Với các project trong sheet YomiHub Update: Yomikiru, Yomihon, Zenshin, Nyora, Nuvio, Houdoku, Tiyo, Akat, Booru Project (Boorusama…), Video Short Scroll, DevTools Project, Widget Project, Page-turning Effect, Google Lens/SauceNAO, QR & Barcode, Personal Bookshelf: liệt kê tính năng chính của project (đọc README trên GitHub) → YomiHub đã có chưa (`tệp:dòng`) → 3–5 tính năng đáng làm nhất cho 0.6.5, mỗi cái kèm mô tả kỹ thuật ngắn khả thi trong Flutter (chạy được Android 6+ và Windows).

## Phần 3 – @readme_writer → `README_065_draft.md`
README mới theo mẫu Standard (https://github.com/race2infinity/The-Documentation-Compendium/blob/master/en/README_TEMPLATES/Standard.md): chỉ giới thiệu app + tính năng; logo `https://github.com/YomiHub-Project/Yomi-Logo/blob/main/YomiHub.png` (dùng raw); nút Download → `https://github.com/YomiHub-Project/YomiHub-Project/releases/latest`; bảng link tải từng tệp bản v0.6.5 (tên tệp theo mẫu `YomiHub-0.6.5-arm64-v8a.apk`… xem `README.md` hiện tại); liên kết Trang chủ/Tải về/Hướng dẫn/Chính sách. **KHÔNG nhắc Kiritokmn Extension Repo.** Mọi tính năng nêu ra phải grep được trong `overlay/lib` (ghi kèm tệp:dòng ở phụ lục cuối bản nháp).
