# BRIEF /swarm 3 – YomiHub 0.6.1 – Theo dõi phát hành & kiểm link sau phát hành
**[Claude (Anthropic) điều phối thay mặt Kiệt] – 19/11/2026 20:45**

Gốc dự án: `D:\A.I Project\A.I Project - YomiHub Project\YomiHub-Project`
Đọc trước: `A.I Brain - Second Brain/00` → `12`, mục 0.6.1 trong `TECHNICAL_UPDATE_NOTES.md`, `antigravity/VERIFICATION_swarm2_061.md`.

## Bối cảnh
Claude sắp chạy `scripts/release/release_061.ps1` (tạo GitHub Release `v0.6.1`, tải 19 tệp trong `output/0.6.1/` – ~2,9 GB, ~10–20 phút). Log: `logs/release_061.txt` (có thể UTF-16LE). Sau đó Claude đẩy README.md mới (bảng tải v0.6.1) và `docs/index.html` (link tĩnh v0.5.9 → v0.6.1).

## Việc của bạn (3 tác tử)
1. **@release_watch** – mỗi 60 s đọc API công khai `https://api.github.com/repos/kiritokmn1403/YomiHub-Project/releases/tags/v0.6.1` (không token, ≤ 60 lượt/giờ → giãn 70 s nếu cần): ghi số asset, tên, `size`, `state` vào `antigravity/RELEASE_PROGRESS_061.md` (1 dòng/lượt). Dừng khi đủ 19 asset `state=uploaded` HOẶC sau 40 phút.
2. **@link_checker** – sau khi đủ asset: đối chiếu `size` từng asset với tệp cùng tên trong `output/0.6.1/` (Get-Item Length). Kiểm HTTP thật (HEAD/GET theo redirect, mã 200) mọi link `releases/download/v0.6.1/...` trong `README.md` và `docs/index.html` trên GitHub (raw: `https://raw.githubusercontent.com/kiritokmn1403/YomiHub-Project/main/README.md`), link `releases/latest` phải chuyển hướng về `tag/v0.6.1`, trang `https://kiritokmn1403.github.io/YomiHub-Project/` và `/privacy.html` trả 200. Ghi `antigravity/postrelease_links_061.md` (bảng: link, mã HTTP, size khớp/không).
3. **@verifier** – tự chạy lại ngẫu nhiên ≥ 5 kiểm tra của 2 tác tử trên, ghi `antigravity/VERIFICATION_swarm3_061.md`, kết luận ĐẠT/KHÔNG ĐẠT có số liệu.

## Quy tắc cứng
- CHỈ tạo/sửa tệp trong `audit/audit-0.6.1/antigravity/`. KHÔNG sửa `overlay/`, `jobs/`, `scripts/`, `docs/`, `README.md`, `output/`, `D:\yh`, `src/`.
- KHÔNG chạy git, adb, flutter, không tạo/sửa/xóa Release, không dùng token.
- KHÔNG liệt kê/tìm đệ quy `D:\A.I Project`, `D:\yh`, `src/`.
- Ghi `antigravity/NOTES_swarm3_061.md` từ đầu, thêm 1 dòng sau mỗi bước. Không báo "ĐẠT" khi chưa có mã HTTP/size thật.
- Không dừng trước khi xong cả 3 phần (hoặc hết 40 phút chờ asset – ghi rõ).
