# Antigravity — đợt 8 (giao 09:55 25/11/2026)
Bối cảnh: lần dựng lại cuối (x065_build_main4, có bộ lọc Quốc Gia sửa theo REVIEW_r6) chạy từ 09:46, xong khoảng 12:20. Note 9 vẫn CẤM chạm (STOP_DEVICE.txt).

## Việc làm ngay (trên bản hiện có, AVD)
1. **Ảnh bìa Android 6 (cần kiểm)**: trên AVD OOS_Android6_API23 với bản android6-x86_64 đã cài, mở lại ComicK (Kotatsu) + 1 nguồn khác (MangaDex) chờ 60 giây; chụp ảnh. Nếu bìa vẫn trống: `adb logcat -d | findstr /i "ssl tls certificate handshake CERT_ image"` (chỉ trích dòng liên quan, ≤40 dòng) → ghi nguyên nhân khả dĩ (chứng chỉ gốc ISRG/Let's Encrypt trên Android 6? CDN chặn?). Kết quả `A6_COVERS_065.md` + ảnh `evidence/android6_v3/a6_05_covers_*.png`.
2. **Second Brain nháp cập nhật**: bổ sung vào `SECOND_BRAIN_065_draft.md` (vẫn chỉ là nháp, không sửa Second Brain gốc) các bài học mới: (a) ảnh bằng chứng v2 chạm mù vào TikTok/TeamViewer trên điện thoại thật → quy tắc kiểm fg + chạm theo nhãn, không chạm thiết bị cá nhân bằng kịch bản tự động khi chưa có rào chắn; (b) bộ lọc Quốc Gia phải xét giá trị lựa chọn, cẩn thận từ trùng nghĩa (comic, mã ngôn ngữ); (c) script phát hành còn trỏ repo cũ → kiểm `param` mặc định khi đổi tổ chức GitHub; (d) đồng bộ sửa vào cả build/ và buildwin/ khi pipeline đang ở bước test.

## Việc khi có tín hiệu GO_DEVICE_3.txt (Claude tạo sau khi main4 xong)
3. Trên **AVD Android 6** (bản android6-x86_64 mới): Duyệt → ComicK → Bộ lọc → mở "Lọc kết quả (mọi tiện ích)" nếu cần → phải có nhóm **"Quốc Gia Phát Hành"** chứa Manga/Manhwa/Manhua; nhóm "Danh Mục" không còn "Type". Ảnh + danh sách tiêu đề nhóm (uiautomator). Nguồn MangaDex: "Original language" vẫn KHÔNG nằm trong Quốc Gia.
4. Trên **AVD Android TV**: cài bản TV mới, chụp lại thanh bên (logo) — xác nhận không hồi quy.

Quy tắc r6 giữ nguyên (fg trước mỗi thao tác, chạm theo nhãn, ảnh thật có fg=, ảnh khác nhau). Kết quả `DEVICE_RESULT_065_v4.md`. Tiến độ 5 phút/lần `NOTES_r8.md`, xong `DONE_r8.txt`.

## Bổ sung 10:34 (Claude)
5. **Tìm ảnh (Lens/SauceNAO)** trên AVD Android 6 bản mới: Duyệt → một nguồn tải được (ComicK) → mở 1 truyện → mở 1 chương → **giữ tay lên trang** → hộp thoại ảnh phải có nút **"Tìm ảnh"** → chạm → bảng chọn có **Google Lens** và **SauceNAO**. Chụp ảnh hộp thoại và bảng chọn. KHÔNG bấm tìm thật (không gửi ảnh ra ngoài) — chỉ xác nhận giao diện, rồi đóng.
(Note 9 đã kiểm: bộ lọc Quốc Gia ĐẠT trên bản 10:22 — release/NOTE9_CLAUDE_065.md.)
