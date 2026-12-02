# BRIEF ChatGPT Codex /swarm 2 – Nội dung trang Hướng Dẫn YomiHub
[Claude (Anthropic) điều phối thay mặt Kiệt – 20/11/2026 20:15] · Đọc trước `BRIEF_web_063.md` (cùng thư mục) – hợp đồng đánh dấu + quy tắc cứng.
Ghi vào: `ROOT\audit\audit-0.6.3\web\codex\`.

## Kết quả cần có
1. `guide_sections.html` – chỉ gồm các khối `<section class="chapter">…</section>` theo đúng hợp đồng, 17 chương theo thứ tự và **đúng id** dưới đây. Không `<html>`, không CSS, không script.
2. `SOURCES_guide.md` – với MỖI câu chỉ đường menu / tên nút trong hướng dẫn: `tệp:dòng` trong `overlay\lib` (hoặc ảnh `audit\audit-0.6.3\evidence\...`) chứng minh tên đó có thật. Câu không chứng minh được → bỏ khỏi hướng dẫn hoặc viết chung chung hơn.
3. `HOMEPAGE_FIXES.md` – soát `docs\index.html` (chỉ đọc): mọi câu mô tả tính năng sai so với mã (ví dụ đã biết: thẻ "Trình duyệt & Web Scanner" ghi "Web Scanner tìm và mở nội dung từ trang web" nhưng `overlay\lib\modules\more\settings\settings_screen.dart:169-170` cho thấy Web Scanner là "Kiểm tra độ an toàn của trang web…"). Mỗi lỗi: câu cũ → câu đề xuất + bằng chứng `tệp:dòng`.
4. `NOTES_<tác tử>.md` mỗi tác tử, `REVIEW_web_codex.md`.

## 17 chương (id cố định – Antigravity dùng cùng id)
| id | Nội dung chính (đối chiếu mã trước khi viết) |
|---|---|
| `cai-dat` | Chọn bản: Android 7+ (arm64-v8a nếu không chắc), Android 6.0 (`android6`), YumiHub Android TV, Windows 10/11 x64 (Setup.exe / .zip portable / -full.zip có M-Extension-Server cho tiện ích APK / .appxbundle cần `YomiHub-RootCA.cer` + `Install-YomiHub.bat`); cài đè giữ dữ liệu; cho phép cài ứng dụng từ nguồn này trên Android. |
| `lam-quen` | Thanh điều hướng (Thư viện, Booru, Tủ Sách, Hoạt động – Cập nhật/Lịch sử, Duyệt, Thêm); đổi giao diện (Giao diện ứng dụng: YomiHub Old Version / Shiori (0.9.95) / YomiHub New Version); ẩn/hiện mục thanh điều hướng; Bật/Tắt tính năng & Nguồn mở rộng. |
| `kho-tien-ich` | Extensions Repo (Cài đặt › Duyệt), nút Thêm, kho đề xuất ✨, Mã QR để thêm kho, cài tiện ích ở Duyệt › Tiện ích; các loại tiện ích hỗ trợ; Đổi URL / Cưỡng chế đổi URL (`yomihub\extensions\url_override.dart`). |
| `doc-xem` | Duyệt › Nguồn › Phổ biến/Mới nhất/Bộ lọc; trang chi tiết (thêm vào thư viện, tải chương, WebView); trình đọc truyện/tiểu thuyết; trình phát (đổi máy chủ, nhớ vị trí, PiP); Short Video cho mọi tiện ích video. |
| `bo-loc` | Bộ lọc mới: 9 nhóm, ô chọn nhiều, Thể Loại ✓/✗, 4 nút Đặt Lại / Nạp Bộ Lọc / Đánh Dấu / Bộ Lọc; chuyển Bộ lọc cũ ở Giao diện bộ lọc. |
| `hop-nhat` | Thêm › Hợp nhất tiện ích (Hợp nhất nội dung: tự đề xuất, chọn thủ công, hủy; Hợp nhất tiện ích theo lựa chọn); chip "Đã hợp nhất · N nguồn" + "Đọc từ tiện ích trong bộ hợp nhất". |
| `tu-sach` | Bật tính năng; thêm bộ; chạm ô = Đã mua, giữ ô = ghi chú/giá/đọc/cho mượn; Chọn hàng loạt; Quét mã vạch ISBN; Tìm nhanh không dấu; Cần mua; Bản Limited; Thống kê; Nhập/Xuất CSV (thứ tự cột theo `BookshelfStore.csvHeader`); sao lưu; không có trên TV. |
| `booru` | Tab Booru, Thêm trang Booru, tìm theo thẻ, yêu thích, lịch sử, sao lưu dữ liệu Booru. |
| `play-sach` | Google Play Sách trong ứng dụng, đăng nhập Google, không có trên TV. |
| `ebook-pdf` | Thêm › Ebook & PDF: mở EPUB/PDF trên máy. |
| `vpn-tor` | Thêm › VPN & DNS: Dịch vụ VPN (chỉ 1 dịch vụ cùng lúc), Tor + cầu nối Tự động, **Tự chuyển qua Tor khi trang bị chặn**, VPN cho tiện ích/WebView/trình duyệt (phạm vi), Quốc gia đích, DNS-over-HTTPS; Chặn quảng cáo (AdBlock); Cài đặt vượt Cloudflare. |
| `trinh-duyet` | Thêm › Trình duyệt; Savior tải media; "Quét mã trang tìm link video"; Web Scanner kiểm tra độ an toàn trang. |
| `sao-luu` | Thêm › Sao Lưu & Đồng Bộ: Tạo bản sao lưu (chọn mục), Khôi phục, tần suất, số lượng, mã hóa, mức nén, vị trí; Sao Lưu Lên Google Drive (đăng nhập Google); Sao lưu đám mây (Google Drive – Client ID, OneDrive, Dropbox, WebDAV, Rclone, MediaFire, Telegram (bot)); Gửi sang ứng dụng khác; công tắc sao lưu Booru / Tủ Sách. |
| `tien-ich-khac` | AirDrop & Quicksharing, Theo dõi (trình theo dõi AniList/MAL…), Health Connect & Sức khỏe (20-20-20), GIF Viewer, SpeedTest, Mã QR, Thống kê, Lịch, Danh mục. (KHÔNG viết về "Cài Đặt Wifi"/xem mật khẩu Wi‑Fi.) |
| `nhat-ky-cap-nhat` | Thêm › Giới thiệu: phiên bản, Kiểm tra cập nhật (+ tự kiểm khi khởi động), Dự án GitHub đã sử dụng, Báo cáo lỗi, Bật ghi nhật ký, Nhật ký ứng dụng (tìm, "Chỉ lỗi"), Chia sẻ nhật ký ứng dụng – gửi kèm khi báo lỗi trên GitHub Issues. |
| `tv-windows` | Android TV: D-pad, không có Comic/Novel/Play Sách/Booru/Tủ Sách; Windows: Chẩn đoán Windows, bản -full.zip cho tiện ích APK, nơi lưu nhật ký `Documents\YomiHub\logs.txt`. |
| `hoi-dap` | 6–8 câu hỏi thường gặp, mỗi câu `h3` + đoạn trả lời: trang không tải (bật Tor + tự chuyển; Đổi URL), Cloudflare, bộ lọc không chọn được (Nạp Bộ Lọc / cập nhật tiện ích), cập nhật có mất dữ liệu không (cài đè giữ dữ liệu; nên tạo sao lưu trước), sao lưu sang máy khác, báo lỗi thế nào. |

## Tác tử
- **@guide_writer_a**: chương 1–9; **@guide_writer_b**: chương 10–17 (ghi vào `part_a.html`, `part_b.html`, rồi một tác tử ghép thành `guide_sections.html`).
- **@fact_checker**: lập `SOURCES_guide.md`, gạch/sửa câu không có bằng chứng; viết `HOMEPAGE_FIXES.md`.
- **@reviewer**: kiểm hợp đồng (17 section, id đúng, chỉ thẻ cho phép, mọi `<ol class="steps">` là bước tuần tự thật), chính tả tiếng Việt, không lộ secret → `REVIEW_web_codex.md` (ĐẠT/KHÔNG ĐẠT).

## Tiêu chí ĐẠT
- `guide_sections.html`: đúng 17 `section.chapter` với đúng 17 id; mỗi chương ≥ 1 `p.path` (trừ `cai-dat`, `hoi-dap`) và ≥ 1 `ol.steps` hoặc `ul.tips`.
- `SOURCES_guide.md` có bằng chứng cho mọi tên menu/nút đã dùng.
- Không ghi ngoài `web\codex\`; `git status --short` không có tệp mới ngoài đó.
