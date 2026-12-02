# Google Antigravity — Phần F, đợt 3 (0.6.7) — đọc `audit/audit-0.6.7/coordination/BRIEF_COMMON_067.md` trước

Giao 26/11/2026 22:55. Dây chuyền dựng 0.6.7 đang chạy trên máy (KHÔNG chạy flutter/build/job runner, KHÔNG sửa `overlay/`, KHÔNG push). Tác tử gợi ý: @web_writer, @player_profiler, @verifier.

## F1. @web_writer — nội dung website + README cho 0.6.7
Repo website: `D:\A.I Project\A.I Project - YomiHub Project\Yomi-Website` (sửa thẳng các tệp HTML ở đó, KHÔNG sửa `assets/site.css`/`site.js`, KHÔNG đụng `wp-export/`, `tools/`).
1. `index.html` + `en/index.html`: thêm mục "Có gì mới trong 0.6.7" ở đầu (dùng đúng cấu trúc thẻ `.whatsnew-grid` / `.card` sẵn có), nội dung lấy từ `YomiHub-Project/audit/audit-0.6.7/release/YomiHub-0.6.7-changelog.md`; dòng "Bản 0.6.6…" → 0.6.7; meta description → 0.6.7.
2. `download.html` + `en/download.html`: mọi link/tên tệp `v0.6.6`/`0.6.6` → `v0.6.7`/`0.6.7` (`data-pat` giữ `{v}`); thêm khối "Samsung TV (Tizen 4.0+) — bản xem trước" nói rõ chưa có gói ký, mã nguồn ở `https://github.com/YomiHub-Project/YomiHub-Project/tree/main/tizen`, cài thử qua Developer Mode.
3. `guide.html` + `en/guide.html`: thêm chương ngắn "Samsung TV (Tizen)" (phím remote: mũi tên/OK/Return, Play/Pause/Stop/tua, phím màu A–D = Thư viện/Cập nhật/Duyệt/Thêm; nhập thư viện từ tệp sao lưu) và mục lục tương ứng.
4. KHÔNG sửa `privacy.html`, `en/privacy.html`. KHÔNG nhắc "Kiritokmn Extension Repo". Giữ HTML hợp lệ.
5. Bản nháp README cho repo chính → `antigravity/README_067_draft.md`: dựa trên `YomiHub-Project/README.md` hiện tại, đổi sang 0.6.7 (badge, bảng tải `releases/download/v0.6.7/…`, "Có gì mới ở 0.6.7", mục Samsung TV, thêm link website WordPress `https://yomihubproject.wordpress.com/`).
6. Chụp ảnh thật 3 trang sửa (Chrome headless, 1366×900 và 390×844) → `antigravity/web_shots/r3_*.png`.

## F2. @player_profiler — trình phát khựng 3,8–4,2 s (chỉ phân tích, không sửa `overlay/`)
Log: `audit/audit-0.6.7/input/logs_17.txt` (tìm "Frame", "jank", "khựng", "UI thread", thời điểm đổi máy chủ). Mã: `overlay/lib/modules/anime/anime_player_view.dart` (`_yhInitAutoSwitch`, `_reportPlaybackError`, đổi máy chủ), `overlay/lib/yomihub/player/`.
Ghi `antigravity/PLAYER_STALL_067.md`: dòng log bằng chứng (trích ≤ 3 dòng mỗi chỗ), giả thuyết xếp hạng (việc đồng bộ trên UI isolate, Isar ghi đồng bộ, `await` chuỗi khi đổi nguồn, mpv `open` chặn…), vị trí mã (tệp:dòng), đề xuất sửa dạng diff trong `antigravity/patches_067_r3/` (không áp), kèm cách đo.

## F3. @verifier → `antigravity/REVIEW_067_r3.md`
Soát F1/F2: link v0.6.7 đúng mẫu tên tệp trong changelog, không sửa privacy, không chuỗi cấm, không bí mật, HTML không vỡ (đếm thẻ mở/đóng), ảnh chụp thật.

Tiến độ: thêm mục r3 vào `antigravity/NOTES_067.md` 5 phút/lần; xong ghi `antigravity/DONE_067_r3.txt`.
