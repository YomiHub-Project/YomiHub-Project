# BRIEF /swarm 1 – YomiHub 0.6.1 (19/11/2026)
**[Claude (Anthropic) điều phối thay mặt Kiệt – chủ dự án YomiHub]**

Đọc trước: `A.I Brain - Second Brain/` 00→12 (bắt buộc), rồi brief này. Viết tiếng Việt.

## Phạm vi (chỉ đọc mạng + viết báo cáo)
Thư mục làm việc DUY NHẤT: `audit/audit-0.6.1/antigravity/` (ghi báo cáo, ảnh, NOTES ở đây).

### Phần A – @repo_checker (Feature Check 5, 6, 9, 21)
1. Với **từng URL** trong danh sách Extension Repo dưới đây: tải về (HTTP), ghi mã HTTP, định dạng (JSON Mihon/Aniyomi `index.min.json`, Mangayomi `index.json`, LNReader `plugins.min.json`, Aidoku `index.min.json`, Keiyoushi `.pb` protobuf, hay trang repo mã nguồn không có index), số tiện ích, loại nội dung (manga/anime/novel), ví dụ 3 tên tiện ích.
   - https://aidoku-community.github.io/sources/index.min.json
   - https://raw.githubusercontent.com/Kareadita/tach-extension/repo/index.min.json
   - https://raw.githubusercontent.com/IReaderorg/IReader-extensions/repov2/index.min.json
   - https://raw.githubusercontent.com/m2k3a/mangayomi-extensions/refs/heads/main/index.json
   - https://raw.githubusercontent.com/m2k3a/mangayomi-extensions/refs/heads/main/anime_index.json
   - https://raw.githubusercontent.com/m2k3a/mangayomi-extensions/refs/heads/main/novel_index.json
   - https://raw.githubusercontent.com/LNReader/lnreader-plugins/plugins/v3.0.0/.dist/plugins.min.json
   - https://raw.githubusercontent.com/yuzono/anime-repo/repo/index.min.json
   - https://raw.githubusercontent.com/gato404/kegareta-sauces/main/index.json
   - https://raw.githubusercontent.com/FelipeGFA/extensoes/repo/index.min.json
   - https://raw.githubusercontent.com/keiyoushi/extensions/repo/index.pb
   - https://github.com/Shebyyy/kotatsu-multi-parsers
   - https://github.com/IReaderorg/IReader-extensions
2. Với **13 website** trong sheet "Website Scan – Extension Repo" (wotaku.wiki, miyomi.app, bio.link/iitachiyomi, mikkiio.github.io/repos, tachiyomitips.com, observeroftime.frama.io/tachiyomi-extensions, everythingmoe.com/post/aniyomirepo.html, x.noz.one, kotatsu-multi-parsers, lnreader.app/plugins, IReader-extensions, vbookext.me/sources, p.codekk.com): liệt kê mọi URL kho (index) tìm được; đánh dấu kho nào **CHƯA có** trong `overlay/lib/yomihub/repos/repo_discovery.dart` và `yomiSuggestedRepos` trong `overlay/lib/yomihub/repos/extensions_repo_screen.dart` (chỉ ĐỌC hai tệp này). Kiểm lại riêng `kohiden.xyz` (lỗi CERTIFICATE_VERIFY_FAILED ở 0.6.0): chứng chỉ thiếu trung gian hay hết hạn?
3. Kết quả: `audit/audit-0.6.1/antigravity/extension_repos_report_061.md` (bảng: URL | HTTP | định dạng | số tiện ích | loại | đã có trong app? | ghi chú).

### Phần B – @update_checker (Feature Check 20)
Với 8 nguồn kiểm tra cập nhật: GitHub repo + `/releases` (dùng API `https://api.github.com/repos/kiritokmn1403/YomiHub-Project/releases/latest`, không token, giãn ≥ 70 s giữa các lần gọi), 3 thư mục Google Drive (16PCPorl1Ae9nmKMMWAC3Oz1rp_w9tH__, 1EF_4MJQVxLpeKhRoMSctHBFPklPsmAdn, 1vLWPTfFznhWko0O6YGJqecnFEU5CLr10), 3 thư mục MediaFire (kg0wfu3lpbc98, 8s2tlcukdmw6x, jmgm4xds8kamx): mở được không, bản mới nhất thấy được là bản nào, tên tệp APK/Windows có theo mẫu `YomiHub-<ver>-...` không. So với cách đọc trong `overlay/lib/yomihub/update/multi_source_update.dart`, `drive_update.dart` (chỉ ĐỌC). Kết quả: `audit/audit-0.6.1/antigravity/update_sources_report_061.md`.

## Quy tắc cứng
- KHÔNG sửa `overlay/`, `jobs/`, `scripts/`, `D:\yh`, `src/`; KHÔNG git commit/push; KHÔNG cài/gỡ app; KHÔNG dùng adb/Note 9 (Claude đang dùng).
- KHÔNG `ls -R` / `Get-ChildItem -Recurse` / tìm đệ quy trên `D:\A.I Project`, `D:\yh`, `src/` (từng làm nghẽn ổ đĩa 1,5 giờ).
- KHÔNG đăng nhập, nhập mật khẩu, giải CAPTCHA.
- Ghi `audit/audit-0.6.1/antigravity/NOTES_swarm1_061.md` NGAY từ đầu và thêm 1 dòng sau mỗi bước (giờ – việc – kết quả).
- **Tiêu chí ĐẠT đo được:** Phần A đủ 13 URL + 13 website, mỗi dòng có mã HTTP thật; Phần B đủ 8 nguồn. Không dừng trước khi đủ. Không ghi "ĐẠT" khi chưa tải thật.
- Xong mỗi phần ghi dòng `XONG Phần A` / `XONG Phần B` cuối NOTES.
