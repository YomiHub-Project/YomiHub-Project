# BRIEF ChatGPT Codex — 0.6.6 đợt r2 (chạy khi có lượt lại, sau 02:10 26/11)
Đọc `../coordination/BRIEF_COMMON_066.md`. Chỉ ghi trong `audit/audit-0.6.6/codex/`. Không sửa overlay, không commit/push, không mở secrets/Excel.
B2_01 đã được Claude áp dụng (cảm ơn). Việc r2:
1. R2-1 Review diff cuối: `git diff dc850f3 -- overlay/` (v0.6.5 → hiện tại). Tìm lỗi logic/hồi quy/rò rỉ thông tin trong log; ưu tiên yomi_mes.dart, m_client.dart, vpn_state.dart, library_screen.dart + category_display_store.dart, bookshelf_*. Ghi REVIEW_066_r2.md (mức độ, tệp:dòng, đề xuất); bản sửa nhỏ thì giao `patches_066/B3_xx.diff` kèm `git apply --check`.
2. R2-2 Precheck phát hành: so `audit/audit-0.6.6/release/README_066.md` và `YomiHub-0.6.6-changelog.md` với mã thật — mỗi dòng "đã sửa/tính năng" phải có bằng chứng trong diff. Ghi RELEASE_PRECHECK_066.md.
3. Tạo `DONE_066_r2.txt` khi xong.
