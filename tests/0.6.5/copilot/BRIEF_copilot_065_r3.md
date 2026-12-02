# GitHub Copilot — YomiHub 0.6.5, đợt 3 (giao lúc 00:50 25/11/2026)

## Việc (chỉ đọc mã, ghi báo cáo vào `audit/audit-0.6.5/copilot/`)
1. **Review mã mới** → `copilot/REVIEW_r3.md`: mỗi vấn đề ghi tệp:dòng, mức độ (nghiêm trọng/vừa/nhỏ), cách sửa đề xuất (đoạn diff). Tệp:
   - `overlay/lib/yomihub/search/reverse_image_search.dart`, `overlay/lib/modules/manga/reader/widgets/image_actions_dialog.dart`
   - `overlay/lib/yomihub/backup/quick_backup.dart`, `yomi_backup_extras.dart`, `overlay/lib/modules/library/widgets/library_app_bar.dart`
   - `overlay/lib/yomihub/cloud/cloud_backup_service.dart`, `cloud_backup_screen.dart`
   - `overlay/lib/yomihub/vpn/vpn_service.dart` (torCrashStrikes), `overlay/lib/yomihub/perf/updates_preload.dart` (yomiSwitchMap: rò rỉ subscription, pause/resume, lỗi)
   - `overlay/lib/yomihub/extensions/builtin_extensions.dart` (migrateUrl/_migrate065), `overlay/lib/yomihub/repos/repo_importer.dart` (splitInput)
   - `overlay/lib/yomihub/filters/filter_v2_classifier.dart` (Quốc Gia), `overlay/lib/yomihub/qr/qr_screen.dart`
2. **Hiệu năng màn Sao Lưu & Đồng Bộ** (`/backupSync`, log: khung hình 1,2–2,4 s) → `copilot/PERF_backupSync.md`: soi `overlay/lib/modules/more/data_and_storage/data_and_storage.dart` và `providers/storage_usage.dart` (`_getdirectorySize` gọi `lengthSync()` cho từng tệp, `existsSync` trong build), đề xuất bản sửa cụ thể (ví dụ dùng `Isolate.run`/`compute` + `stat()` bất đồng bộ, cache kết quả).
3. **Thiết kế A7** → `copilot/A7_category_display_backup.md`: sao lưu/khôi phục cách hiển thị & sắp xếp riêng từng Danh Mục (model Category hiện không có trường này; tìm nơi app đang lưu cài đặt hiển thị theo danh mục, đề xuất định dạng lưu trong yomi_backup_extras và cách khôi phục, tương thích bản sao lưu cũ).

## Quy tắc chung (bắt buộc)
- KHÔNG sửa `overlay/`, `docs/`, `src/`, các thư mục build; chỉ ghi vào thư mục của mình trong `audit/audit-0.6.5/<tác nhân>/` (và `audit/audit-0.6.5/release/docs_065/` nếu được giao).
- KHÔNG đưa mật khẩu, token, Client Secret, keystore, `secrets/`, tài khoản trong sheet vào bất kỳ tệp nào.
- KHÔNG xoá tệp; tệp bỏ đi thì chuyển vào `_to_delete/`.
- KHÔNG ls -R / tìm đệ quy trên `D:\A.I Project`, `D:\yh`, `src\`.
- Không ghi "ĐẠT" nếu chưa có bằng chứng (lệnh đã chạy, dòng code, ảnh).
- **Mỗi 5 phút** ghi tiến độ vào `NOTES_r3.md` (thời gian, đã xong, đang làm, còn lại).
- Khi xong toàn bộ: tạo tệp `DONE_r3.txt` (1 dòng tóm tắt + danh sách tệp kết quả).
- Trả lời và viết bằng tiếng Việt (trừ bản tiếng Anh được yêu cầu).
