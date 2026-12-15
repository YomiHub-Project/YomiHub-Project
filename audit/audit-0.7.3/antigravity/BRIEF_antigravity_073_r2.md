# BRIEF Antigravity – YomiHub 0.7.3 – Lượt r2 (/swarm) – 15/12/2026

> **[Claude (Anthropic) điều phối thay mặt Kiệt]** KHÔNG hỏi lại, KHÔNG triển khai toàn bộ kế hoạch. Quy tắc cứng giống r1 (`BRIEF_antigravity_073_r1.md` – đọc lại mục "Quy tắc cứng"; danh sách tệp cấm vá giữ nguyên). Chỉ ghi `OUT\` = `ROOT\audit\audit-0.7.3\antigravity`. Tiến độ `NOTES_073_r2.md` 5 phút/lần; `DONE_073_r2_<nhóm>.txt`; cuối lượt cập nhật `SUMMARY_antigravity_073.md` (thêm mục "Lượt r2") + `DONE_073_r2_ALL.txt`. Hết token → coordinator làm tiếp/chia lại.

**Trạng thái (Claude, 08:40):** đã áp vào `overlay/` (HEAD main): pending_073 00–06, sửa văng trình đọc (`reader_view.dart` `_yhEmptyPagesView`, `_yhPageIndexAt`), r1 T/01–02, B/01–02 (Claude BỎ phần `_uploadSanitizedCloudBackup` – đám mây giữ đúng lựa chọn mục 8 của người dùng), F/01–04, L/01–06. Đang chạy analyze + 19 tệp test (c3).

## Nhóm I – i18n (đầu ra `I\i18n_073\<mã>.json` mỗi ngôn ngữ chỉ chứa khoá MỚI, `I\I18N_073.md`)
1. Khoá có trong `overlay/assets/yomihub_i18n/en.json` mà thiếu ở từng tệp ngôn ngữ khác (65 tệp) → dịch đúng nghĩa, giữ nguyên `{p0}`/`{pN}`, thuật ngữ theo `audit\audit-0.6.3\web\antigravity_i18n_p2\GLOSSARY_en.md` và bản tiếng Việt `vi.json`.
2. Kiểm: JSON hợp lệ, đủ khoá, placeholder khớp, chuỗi không rỗng. Không sửa tệp trong overlay – Claude gộp.

## Nhóm R – Rà mã (đầu ra `R\REVIEW_073_r2.md`, `patches\R\` nếu sửa)
`git diff v0.7.2 -- overlay` (chỉ đọc): tìm hồi quy/lỗi thật (Cao/TB/Thấp, `tệp:dòng`, cách tái hiện), đặc biệt: tương tác giữa các bản vá áp chồng (backup.dart: B/01 + L/01; en.json: F/02 + L/06; fetch_sources_list.dart: F/01 + L/03; eval/mihon/service.dart: F/01 + L/04), Kotlin `m_extension_server` (F/01) biên dịch được không, TV ẩn mục (T/02) có chặn nhầm route Phim không, trình phát `/yh_h2` (bản vá 05). Bản vá sửa (nếu có) tạo trên HEAD hiện tại, `git apply --check` exit 0, có test.

## Nhóm W – Tài liệu phát hành (đầu ra `W\`)
1. `W\README_073.md` theo mẫu Standard.md (race2infinity/The-Documentation-Compendium `en/README_TEMPLATES/Standard.md`: Title, Badges, Short description, Table of Contents, Install, Usage, Maintainers, Contributing, License) – chỉ giới thiệu ứng dụng & tính năng (grep mã chứng minh mỗi tính năng), nút **Download** → `https://github.com/YomiHub-Project/YomiHub-Project/releases/latest`, bảng tải từng tệp `v0.7.3` với `__SHA__`/`__SIZE__` (Claude điền sau dựng), KHÔNG nhắc "Kiritokmn Extension Repo". Dựa README hiện tại (`ROOT\README.md`).
2. `W\YomiHub-0.7.3-changelog.md` (VI + EN): Mới / Sửa lỗi / Đã biết – chỉ ghi điều có trong mã (đọc diff v0.7.2), giới hạn Win7/x86/ARM32.
3. `W\web_073\` – trang Tải Về VI/EN của repo `Yomi-Website` (lấy bản hiện tại từ `https://github.com/YomiHub-Project/Yomi-Website` raw – chỉ đọc), đổi 0.7.2→0.7.3, `__SHA__`/`__SIZE__`, giữ mọi `id` và 18–19 link `data-pat`.
