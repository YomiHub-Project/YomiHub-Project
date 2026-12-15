# BRIEF GitHub Copilot – YomiHub 0.7.3 – Lượt r1 (/swarm) – 15/12/2026

> **[Claude (Anthropic) điều phối thay mặt Kiệt]** KHÔNG triển khai toàn bộ kế hoạch, KHÔNG hỏi lại – đã chốt với Claude (`ROOT\audit\audit-0.7.3\input\REQUEST_073.md`). Claude sửa `overlay/`, dựng (dây chuyền đang chạy – ĐỪNG đụng `D:\yh\*`), kiểm thiết bị, phát hành. Copilot chỉ làm 2 phần dưới. Hết token/credits thì ghi rõ phần dở vào NOTES.

`ROOT` = `D:\A.I Project\A.I Project - YomiHub Project\YomiHub-Project`. `OUT` = `ROOT\audit\audit-0.7.3\copilot`.
Đọc trước: `ROOT\A.I Brain - Second Brain\00`, `04`, `07`; mục 1 `ROOT\TECHNICAL_UPDATE_NOTES.md` (0.7.3); `ROOT\audit\audit-0.7.3\antigravity\L\LOG_ANALYSIS_073.md`; log `ROOT\audit\audit-0.7.3\input\YomiHub-log_7_13-15122026.txt`.

## Quy tắc cứng
- Chỉ ghi vào `OUT\`. KHÔNG sửa `overlay/`, `tizen/`, `scripts/`, `README.md`, `TECHNICAL_UPDATE_NOTES.md`, `D:\yh\*`. Bản vá `.patch` tạo trên overlay HIỆN TẠI, đường dẫn `overlay/...`, **LF**, `git -c core.autocrlf=false apply --check` exit 0 (ghi kết quả vào NOTES).
- KHÔNG `flutter build/test`, KHÔNG `git commit/push`, KHÔNG xoá tệp, KHÔNG adb. KHÔNG mở `secrets\`, `*.jks`, `keystore-password.txt`. KHÔNG `ls -R`/tìm đệ quy cả `D:\A.I Project`, `D:\yh`, `src\`.
- Tiến độ `OUT\NOTES_073_r1.md` (1 dòng/bước, giờ thật); xong phần nào tạo `OUT\DONE_073_r1_<phần>.txt`; cuối lượt `OUT\SUMMARY_copilot_073.md` (chủ dự án yêu cầu Claude đọc) + `OUT\DONE_073_r1_ALL.txt`.
- Mọi khẳng định kèm `tệp:dòng`; không "ĐẠT" khi chưa có bằng chứng.

## Phần C1 – Treo luồng UI còn lại (đầu ra `C1\FREEZE_073.md`, `patches\C1\NN_*.patch` + test `overlay/test/yh_073_c1_<tên>_test.dart`)
1. `/animePlayerView` treo 2,7 / 3,1 / 3,4 / **14,6 s** (log dòng 125, 129, 133, 240, 2356) – các lần đều khi ĐANG xem (không phải lúc mở). Tìm việc đồng bộ dài trên luồng UI trong `overlay/lib/modules/anime/anime_player_view.dart`, `overlay/lib/modules/anime/providers/**`, `overlay/lib/yomihub/player/**`, `overlay/lib/modules/anime/widgets/**`: Isar `*Sync`, `jsonDecode` lớn, đọc/ghi tệp đồng bộ, vòng lặp theo danh sách tập, `Timer.periodic` nặng, lưu vị trí mỗi giây, phụ đề, ảnh xem trước. Xếp nghi vấn theo xác suất, mỗi nghi vấn `tệp:dòng` + cách đo. Vá 1–3 nghi vấn mạnh nhất (chuyển nền / chia lô / giảm tần suất) – KHÔNG đổi hành vi lưu vị trí xem (test `yh_039_player_test` phải còn đúng).
2. `/manga-reader` 2,8 s: `overlay/lib/modules/manga/reader/providers/reader_controller_provider.dart:188-199` – `writeTransaction` + `putSync` trên luồng UI; đề xuất/vá ghi bất đồng bộ an toàn.

## Phần C2 – Rà mã các thay đổi Claude tự làm (đầu ra `C2\REVIEW_073_copilot.md`, `patches\C2\`)
Rà (`git diff v0.7.2 -- <tệp>`, chỉ đọc): `overlay/lib/modules/manga/reader/reader_view.dart` (`_yhEmptyPagesView`, `_yhPageIndexAt`, chặn `pages.isEmpty` – có còn đường nào truy cập `pages[...]` không kiểm biên khi rỗng, ví dụ widget con, `reader_page_content.dart`, `image_view_*.dart`?), `overlay/lib/yomihub/backup/yomi_backup_extras.dart` (mở `Box<String>` cho `yomihub_browser_history`; còn nơi nào khác mở hộp này kiểu dynamic?), `overlay/lib/yomihub/repos/dead_repos.dart` (`consumeDailyDeadLog`), `overlay/lib/services/anilist_discovery.dart` (`cleanDiscoverySearchVariants`), `overlay/lib/yomihub/player/player_net.dart:123`, `overlay/lib/main.dart:781-786`, `overlay/lib/modules/more/data_and_storage/providers/backup.dart` (bỏ `_uploadSanitizedCloudBackup`). Mỗi phát hiện: mức (Cao/TB/Thấp), `tệp:dòng`, cách tái hiện, bản vá + test nếu là lỗi thật. Thêm 1 widget test cho trình đọc với chương 0 trang nếu viết được (`overlay/test/yh_073_c2_reader_empty_test.dart`).
