# BRIEF /swarm 2 – YomiHub 0.6.1 (19/11/2026 20:05)
**[Claude (Anthropic) điều phối thay mặt Kiệt – chủ dự án YomiHub]**

Đọc trước: `A.I Brain - Second Brain/` 00→12, mục "19/11/2026 — YomiHub 0.6.1" cuối `TECHNICAL_UPDATE_NOTES.md`, rồi brief này. Viết tiếng Việt.
Thư mục ghi DUY NHẤT: `audit/audit-0.6.1/antigravity/`.

## Phần A – @claim_checker: kiểm từng khẳng định tài liệu bằng mã nguồn
Tài liệu cần kiểm (chỉ ĐỌC):
1. `audit/audit-0.6.1/release/README_061.md` (README mới, mục "Tính năng" + bảng "Tải về")
2. `audit/audit-0.6.1/release/YomiHub-0.6.1-changelog.md` (phần tiếng Việt + English)
3. `docs/index.html`, `docs/privacy.html`

Với MỖI gạch đầu dòng tính năng/sửa lỗi: tìm bằng chứng trong `overlay/lib` hoặc `overlay/packages/m_extension_server/android/src/main/kotlin` (tên tệp + số dòng + đoạn mã ngắn ≤ 2 dòng). Gợi ý tệp: `yomihub/filters/multi_select_search.dart`, `yomihub/filters/filter_checkbox.dart`, `eval/mihon/service.dart` (`_convertFilters`), `.../impl/MihonInvoker.kt` (`supportsFilterFetching`, `take(`), `yomihub/net/extra_roots.dart`, `yomihub/cloud/cloud_backup_service.dart` (`GoogleDriveClientIdProvider`), `utils/log/logger.dart` (`_cloudApiRegex`), `yomihub/player/shorts_store.dart` (`allSources`), `yomihub/gif/gif_viewer_screen.dart`.
- Ghi ĐÚNG / SAI / THIẾU BẰNG CHỨNG cho từng dòng. Khẳng định nào không có mã → đề xuất câu sửa (không tự sửa tài liệu).
- Kiểm bản tiếng Anh của changelog khớp nghĩa bản tiếng Việt; chính tả/ngữ pháp tiếng Anh.

## Phần B – @link_checker: liên kết & trang web
1. README_061.md: liệt kê mọi link `releases/download/v0.6.1/<tệp>`; đối chiếu tên tệp với danh sách tệp THẬT trong `output/0.6.1/` (chỉ liệt kê thư mục này, KHÔNG đệ quy nơi khác) – báo tên sai/thiếu. Link khác (Pages, privacy, BUILDING.md, TECHNICAL_UPDATE_NOTES.md, LICENSE, issues) → mã HTTP thật (`https://github.com/kiritokmn1403/YomiHub-Project/blob/main/<tệp>` cho tệp trong repo).
2. `docs/index.html` ↔ `docs/privacy.html`: hai trang có cùng CSS/thanh điều hướng/chân trang? trang này có link sang trang kia? Liệt kê link tĩnh còn trỏ `v0.5.9` trong index.html (sẽ đổi sang v0.6.1 khi phát hành – chỉ báo cáo, KHÔNG sửa).
3. HTML hợp lệ cơ bản (thẻ đóng mở, `id="tai-ve"` tồn tại cho link `#tai-ve`).

## Kết quả
- `audit/audit-0.6.1/antigravity/claims_report_061.md` (Phần A, bảng: Dòng tài liệu | Kết luận | Bằng chứng tệp:dòng | Đề xuất)
- `audit/audit-0.6.1/antigravity/links_report_061.md` (Phần B)

## Quy tắc cứng
- KHÔNG sửa `overlay/`, `jobs/`, `scripts/`, `docs/`, README, changelog, `D:\yh`, `src/`; KHÔNG commit/push; KHÔNG adb (Claude đang dùng Note 9); KHÔNG chạy/kill YomiHub hay bộ cài.
- KHÔNG `ls -R` / `Get-ChildItem -Recurse` trên `D:\A.I Project`, `D:\yh`, `src/`; grep chỉ trong các thư mục con đã nêu.
- Ghi `audit/audit-0.6.1/antigravity/NOTES_swarm2_061.md` từ đầu, thêm 1 dòng sau mỗi bước.
- Tiêu chí ĐẠT: mọi gạch đầu dòng của README "Tính năng" + changelog đều có kết luận kèm bằng chứng tệp:dòng; mọi link có mã HTTP thật. Cuối ghi "XONG Phần A" / "XONG Phần B".
