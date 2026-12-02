# [Claude (Anthropic) điều phối thay mặt Kiệt] – YomiHub 0.6.3 – /swarm 3 (RÀ LOG + FEATURE CHECK + SỬA TIỆN ÍCH)

Giờ giao: 20/11/2026 ~10:40. Gốc dự án YomiHub: `D:\A.I Project\A.I Project - YomiHub Project\YomiHub-Project`.
Repo tiện ích: `D:\A.I Project\A.I Project - Extension Repo\Kiritokmn - Extension Repo` (đọc `A.I Brain - Second Brain\00_*` và `AGENTS.md` của repo này trước khi sửa).

## QUY TẮC CỨNG
- KHÔNG sửa `overlay\`, `docs\`, `README.md`, `jobs\`, `scripts\`, `D:\yh\`. KHÔNG chạy flutter/dart/adb. KHÔNG `ls -R`/`Get-ChildItem -Recurse` trên `D:\A.I Project`, `D:\yh`, `src\` (nghẽn ổ đĩa) – chỉ grep trong `overlay\lib` / thư mục cụ thể.
- Repo tiện ích: chỉ sửa `sources\<nguồn>\` cần sửa, chạy `node .build/test/<nguồn>.mjs` (nếu có) và `npm run build`; `git commit` CỤC BỘ, KHÔNG push.
- Không ghi tài khoản/mật khẩu (sheet Excel có tài khoản Anime47 – không chép vào NOTES).
- Mỗi tác tử ghi `NOTES_swarm3_<tác tử>.md` trong thư mục này TỪ ĐẦU và thêm 1 dòng sau mỗi bước; xong ghi dòng cuối `XONG <giờ>`.
- Không bịa: mọi kết luận "đã có/đã sửa" phải kèm đường dẫn tệp + số dòng grep được.

## Đầu vào
- Log: `audit\audit-0.6.3\input\logs_12.txt` (16–20/11; từ dòng 2617 là bản 0.6.2 đã phát hành).
- Excel: `audit\audit-0.6.3\input\Project_YomiHub.xlsx` (sheet Feature Check 43 mục, YomiHub Update 14 mục), `Ke_Hoach_App_Quan_Ly_Tu_Sach_Ca_Nhan.xlsx`.
- Tóm tắt thay đổi 0.6.3: `audit\audit-0.6.3\notes\PROGRESS_063.md`, `audit\audit-0.6.3\antigravity\BRIEF_swarm2_063.md` (9 mục).

## @log_auditor → `LOG_COVERAGE_063.md`
Nhóm mọi ERROR/WARNING trong logs_12 (bỏ cảnh báo ảnh CDN lặp kiểu "Tải ảnh từ X vẫn lỗi") theo loại; với mỗi nhóm: số lần, phiên bản app xuất hiện cuối (nhãn `[YH x.y.z]`), nguyên nhân (mã app hay phía trang/mạng), bản sửa đã có (0.6.0–0.6.3, tệp+dòng) hoặc "CHƯA SỬA" + đề xuất. Ưu tiên các dòng của 0.6.2 (dòng 2617–2760): DamCoNuong timeout, Tor kẹt 10% → obfs4, hentaicb.help DNS, Anime47 404, HentaiVN.plus tls eof, Hako lnreader Handshake, Rule34Video DNS, VinaHentai bộ lọc, Đề Xuất timeout 20 s, khung hình chậm /browse /updates, ảnh bìa mangadex trả HTML, i.hinhgg/i.hinhhinh 403, mimihentai.com/logo.png lặp.
Tiêu chí ĐẠT: bảng ≥ 20 nhóm, mỗi nhóm có cột "Bản sửa (tệp:dòng) / CHƯA SỬA".

## @feature_auditor → `FEATURE_CHECK_063.md`
Đối chiếu 43 mục Feature Check + 14 mục YomiHub Update + các tính năng trong sheet `Ke_Hoach_App_Quan_Ly_Tu_Sach_Ca_Nhan.xlsx` (Tinh_Nang_Chi_Tiet) với mã `overlay\lib` (+ Kotlin `overlay\android\app\src\main\kotlin`): mỗi mục = ĐÃ CÓ / MỘT PHẦN / CHƯA CÓ + bằng chứng grep (tệp:dòng) + việc còn thiếu. Có thể tham khảo `audit\audit-0.6.2\antigravity\FEATURE_CHECK_062.md`.
Tiêu chí ĐẠT: đủ 57 mục + mọi tính năng Tủ Sách; danh sách "CHƯA CÓ / MỘT PHẦN" ở cuối, sắp theo ưu tiên.

## @ext_fixer → sửa tiện ích trong Kiritokmn Extension Repo
Lỗi từ log (engine javascript, repo Kiritokmn):
1. `anime47`: "máy chủ trả về trang HTML (HTTP 404)… mặc định https://animevui.com/api" → tìm API/miền mới còn sống, đổi mặc định + thêm gương dự phòng; vẫn giữ ô "Địa chỉ API".
2. `lnhakovnhako` (Hako Novel): "Headless browser is not available in this app (Mangayomi)" → bỏ phụ thuộc headless browser (dùng http + cheerio/parse HTML), nếu trang chặn thì báo lỗi rõ ràng.
3. `fikfap`: "HTTP 404 – https://api.fikfap.com" (getDetail) → kiểm endpoint mới.
4. `phimmoi`, `avsubanimevietsub`: lỗi DNS/tls eof ở `phimmoii.mom`, `animevietsub.nl` → cập nhật miền hiện tại (log 20/11 có `animevietsub.news`) + danh sách gương.
Mỗi nguồn: kiểm bằng `node .build/test/<nguồn>.mjs` (popular/search/detail/videos) – ghi mã HTTP thật vào NOTES; tăng version nguồn; `npm run build`; commit cục bộ "fix(<nguồn>): …". Trang bị chặn/không truy cập được từ máy → ghi rõ, KHÔNG báo ĐẠT.
Tiêu chí ĐẠT: mỗi nguồn có kết quả test thật (ĐẠT/KHÔNG) + commit cục bộ.

## @reviewer → `REVIEW_swarm3_063.md`
Kiểm ngẫu nhiên ≥ 10 bằng chứng grep của 2 báo cáo (mở đúng tệp:dòng), kiểm commit của @ext_fixer (`git log -5 --stat`), kết luận ĐẠT/KHÔNG từng phần.
