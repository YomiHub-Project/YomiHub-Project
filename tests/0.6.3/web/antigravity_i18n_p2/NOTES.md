# Nhật Ký Thực Hiện: /swarm i18n Phần 2 (Google Antigravity)

**Thời gian bắt đầu:** 21:08 – 20/11/2026  
**Mục tiêu:** Tiếp nhận phần việc i18n khi ChatGPT Codex hết hạn mức theo `BRIEF_web_i18n_part2.md`.  
**Phạm vi:**
1. Việc A: Dịch trang `en/privacy.html` hoàn chỉnh (giữ nguyên cam kết pháp lý, id, anchor, thêm `.lang-switch`, `hreflang`, `og:locale`).
2. Việc B: Rà soát 3 trang tiếng Anh của Codex (`index.html`, `download.html`, `guide.html`), xuất báo cáo `REVIEW_en_pages.md` và bảng thuật ngữ `GLOSSARY_en.md`.

---

## Tiến trình chi tiết

- **21:08**: Tiếp nhận chỉ thị từ điều phối viên Claude và đọc kỹ `BRIEF_web_i18n_part2.md`.
- **21:09**: Kiểm tra các tệp từ điển nguồn trong ứng dụng (`overlay/assets/yomihub_i18n/en.json` và `overlay/lib/l10n/app_en.arb`) bằng Node.js script. Xác nhận thuật ngữ chuẩn:
  - `Tủ Sách Cá Nhân` -> `Personal Bookshelf`
  - `Tủ Sách` -> `Bookshelf`
  - `Thêm bộ mới` -> `Add new series`
  - `Sao lưu dữ liệu Tủ Sách Cá Nhân` -> `Back up Personal Bookshelf data`
- **21:10**: Khảo sát cấu trúc 3 tệp HTML tiếng Anh của Codex trong `web/codex_i18n/en/` (`index.html`, `download.html`, `guide.html`). Phát hiện Codex dịch tốt nội dung nhưng thiếu `.lang-switch`, `hreflang` và `og:locale`.
- **21:11**: Tiến hành dịch và tạo `web/antigravity_i18n_p2/en/privacy.html`:
  - Thiết lập `<html lang="en">`, tài nguyên tĩnh trỏ `../assets/...`, script `../assets/site.js`.
  - Tích hợp cụm `.lang-switch` dạng viên thuốc trong `.top-actions`: nút `VI` trỏ về `../privacy.html`, nút `EN` mang `active`.
  - Giữ nguyên 100% các ID (`vi-1`..`vi-5`, `en-policy`) và các neo trong mục lục.
  - Dịch sát nghĩa, trung thực toàn bộ 5 phần cam kết pháp lý (dữ liệu trên máy, bảo vệ dữ liệu Tủ Sách Cá Nhân, tra cứu ISBN, Google Drive OAuth token, dịch vụ bên thứ ba).
  - Giữ nguyên văn phần tóm tắt tiếng Anh gốc dưới thẻ `#en-policy`.
- **21:13**: Kiểm tra toàn diện 17 chương trong `codex_i18n/en/guide.html`:
  - 17/17 chapter IDs khớp chuẩn không dấu (`cai-dat`, `tu-sach`, `vpn-tor`...).
  - 17/17 menu paths đối chiếu khớp 100% với `en.json` và `app_en.arb`.
  - Không phát hiện từ ngữ tiếng Việt bị sót ngoài dòng tiêu đề cột CSV mẫu.
- **21:15**: Soạn thảo bảng thuật ngữ chuẩn hóa `GLOSSARY_en.md` bao phủ 5 nhóm danh mục (Điều hướng & Web, Menu chính ứng dụng, Cài đặt & Tùy biến, Tủ Sách Cá Nhân, Nền tảng & Gói cài).
- **21:16**: Lập báo cáo thẩm định chi tiết `REVIEW_en_pages.md` ghi nhận toàn bộ kết quả rà soát và đề xuất giải pháp kỹ thuật cho Claude khi ghép 3 trang tiếng Anh của Codex.
- **21:18**: Kiểm tra lại toàn bộ quy tắc cứng:
  - Không dùng git.
  - Không sửa `docs\`, `overlay\`, `merged\`, `scripts\`, `jobs\`, `src\`, `D:\yh\`.
  - Không mở `secrets\`, `logs\`, `input\*.xlsx`.
  - Chỉ ghi trong `web\antigravity_i18n_p2\`.
  - Hoàn tất mọi tiêu chí bàn giao.

XONG 21:18
