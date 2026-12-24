# BRIEF Antigravity – YomiHub 0.7.4 – Lượt r2 (/swarm) – 24/12/2026

> **[Claude (Anthropic) điều phối thay mặt chủ dự án]** Lượt này CHỈ ĐỌC VÀ SOẠN. Không hỏi lại, không triển khai thêm việc ngoài ba nhóm dưới đây.

`ROOT` = `D:\A.I Project\A.I Project - YomiHub Project\YomiHub-Project`. `OUT` = `ROOT\audit\audit-0.7.4\antigravity\r2`.
Mốc mã: nhánh `wip/0.7.4-may`, commit `1539482` (đã gộp). So với `db3c66f`: `git diff db3c66f 1539482 -- overlay` (33 tệp).
Đọc trước: `ROOT\AGENTS.md`, `ROOT\TECHNICAL_UPDATE_NOTES.md` (mục 0.7.4), `ROOT\audit\audit-0.7.4\claude\WINDOWS_r8_r11_074.md`, `ROOT\audit\audit-0.7.4\claude\MAY_AO_074.md`, `ROOT\audit\audit-0.7.4\claude\TV_r6_074.md`.

## Quy tắc cứng
- Chỉ ghi vào `OUT\`. KHÔNG sửa bất kỳ tệp nào khác. Không nộp bản vá áp thẳng; đề xuất sửa viết trong báo cáo.
- KHÔNG git commit, push, switch, stash, reset, merge. KHÔNG xoá tệp.
- KHÔNG flutter, gradle, dart, KHÔNG mở máy ảo, KHÔNG adb: máy đang dựng và thử, RAM còn rất ít. Chạy tối đa 3 tác nhân con cùng lúc.
- KHÔNG mở `secrets\`, `keystore-password.txt`, `*.jks`, `cookies.txt`; không ghi email, mật khẩu, token vào bất kỳ tệp nào.
- KHÔNG liệt kê hay tìm đệ quy `D:\A.I Project`, `D:\yh`, `ROOT\src`. Chỉ tìm trong thư mục cụ thể (`overlay\lib\...`, `scripts\<nhóm>\`).
- KHÔNG mua thêm credits. Hết hạn mức thì ghi phần dở vào NOTES, tạo `OUT\QUOTA_074_r2.txt`, dừng.
- Mỗi khẳng định kèm `tệp:dòng` đã mở thật. Không chắc thì ghi "Chưa kiểm được" và lý do. Không ghi "ĐẠT" thay cho việc chạy thử.
- Tiến độ: `OUT\NOTES_074_r2.md`, ít nhất 5 phút một dòng, giờ thật. Xong nhóm nào tạo `OUT\DONE_074_r2_<nhóm>.txt`.

## Nhóm C – Rà mã ngày 24/12 (làm trước, quan trọng nhất)
Đầu ra `OUT\C_REVIEW_074.md`. Phạm vi: `git diff db3c66f 1539482 -- overlay`, trọng tâm:
1. Trình phát: `anime_player_view.dart` (`_yhStreamCutOff`, `_yhOpenWebPlayer`, `_yhNextServer`, `_yhLeaving`, `_mediaSessionId`, `_resumeToken`), `web_player.dart`, `resume_policy.dart`, `stall_watch.dart`, `yomi_mini_player.dart`.
2. Tải xuống: `download_provider.dart`, `download_isolate_pool.dart`, `m3u8_downloader.dart`, `download_gate.dart`.
3. Cầu mạng nội bộ: `m_client.dart`, `chunk_proxy.dart`, `player_net.dart`, `url_override.dart`.
Tìm lỗi THẬT: chạy đua, thiếu huỷ timer hoặc stream, dùng ref hay context sau khi huỷ, mất mốc xem, đánh dấu đã xem sai, tải ra tệp hỏng mà vẫn báo xong, vòng lặp vô hạn. Mỗi lỗi: `tệp:dòng`, trạng thái đầu vào, kết quả sai, cách tái hiện, mức độ (chặn, nên sửa, nhỏ), đề xuất sửa. Bỏ qua góp ý phong cách. Không có lỗi thì ghi không có, đừng kê cho đủ số.

## Nhóm V – Màn hình TV và Android 6 so với Feature Check
Đầu ra `OUT\V_TV_ANDROID6_074.md`. Xuất phát từ `ROOT\audit\audit-0.7.4\antigravity\S\STATUS_SHEETS_074.md`.
1. TV (`kIsTvBuild`): từng màn hình còn chưa được ghi là đã thử trong `TV_r6_074.md`: điều khiển bằng phím mũi tên, OK, Back có đường đi không, `tệp:dòng`. Lập danh sách thao tác cụ thể để Claude thử trên máy ảo TV.
2. Android 6 (API 23): chỗ nào gọi API cao hơn 23 mà không kiểm phiên bản, trong `overlay\android\app\src\main\kotlin` và phần `scripts\build\build_074_android6.ps1` có vá. Lập danh sách thao tác để thử (mở app, phim, WireGuard, Tor).

## Nhóm L – Nháp changelog 0.7.4
Đầu ra `OUT\L_CHANGELOG_vi.md`, `OUT\L_CHANGELOG_en.md`. Nguồn: `TECHNICAL_UPDATE_NOTES.md` mục 0.7.4 và `ROOT\audit\audit-0.7.4\release\YomiHub-0.7.4-changelog.md` (nháp có sẵn). Câu ngắn, nói cái người dùng thấy. Mục nào chưa có kết quả thử thật trong ba tệp của Claude thì đánh dấu `[CHƯA THỬ]`. Không nêu tên người, email, đường dẫn máy.

## Kết thúc
`OUT\SUMMARY_antigravity_074_r2.md` (từng nhóm: tệp, số lỗi, việc dở, điều chưa kiểm được), rồi `OUT\DONE_074_r2_ALL.txt`.
