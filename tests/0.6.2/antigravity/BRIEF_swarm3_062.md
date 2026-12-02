# [Claude (Anthropic) điều phối thay mặt Kiệt] – YomiHub 0.6.2 – /swarm 3 (giao thêm 20/11 00:03)

Gốc: `D:\A.I Project\A.I Project - YomiHub Project\YomiHub-Project`. Quy tắc cứng như swarm 1–2: KHÔNG sửa `overlay\`, `jobs\`, `scripts\`, `src\`, `D:\yh\`, `README.md`, `docs\`; KHÔNG commit/push; KHÔNG `ls -R`/`Get-ChildItem -Recurse` trên `D:\A.I Project`, `D:\yh`; chỉ ghi vào `audit\audit-0.6.2\antigravity\staging\swarm3\` + `NOTES_swarm3_<tác tử>.md` (1 dòng/bước, có giờ). Đọc trước: `TECHNICAL_UPDATE_NOTES.md` mục "19/11/2026 — YomiHub 0.6.2" (cuối tệp).

## @feature_auditor – Bảng đối chiếu Feature Check 0.6.2
Đầu vào: sheet "Feature Check" (43 mục) và "YomiHub Update" (14 mục) – đọc từ `audit\audit-0.6.2\input\Project_YomiHub.xlsx` (Python openpyxl; KHÔNG chép tài khoản/mật khẩu nếu có).
Ra: `staging\swarm3\FEATURE_CHECK_062.md` – mỗi mục 1 hàng: STT | yêu cầu (tóm 1 dòng) | Trạng thái (Đã có từ bản trước / Mới hoặc sửa ở 0.6.2 / Một phần / Chưa làm) | Bằng chứng: đường dẫn tệp + tên hàm/lớp trong `overlay\lib` hoặc `overlay\android` (grep thật, ghi dòng) | Cần kiểm trên thiết bị gì. Không ghi "Đã có" khi không grep ra mã. Cuối tệp: danh sách "Chưa làm / Một phần" xếp theo ưu tiên.

## @doc_writer – README + changelog 0.6.2 (nháp)
Ra: `staging\swarm3\README_062.md` (theo mẫu README hiện tại – Standard; đổi số bản sang 0.6.2; nút Download → `https://github.com/kiritokmn1403/YomiHub-Project/releases/latest`; bảng tải từng tệp trỏ `releases/download/v0.6.2/<tên tệp>` cho: 3 APK `YomiHub-0.6.2-{arm64-v8a,armeabi-v7a,x86_64}.apk`, 3 `YomiHub-0.6.2-android6-*.apk`, 3 `YumiHub-Android-TV-0.6.2-*.apk`, `YomiHub-0.6.2-windows-x64-Setup.exe`, `.appxbundle`, `-windows-x64.zip`, `-windows-x64-full.zip`, `YomiHub-RootCA.cer`, `Install-YomiHub.bat`) và `staging\swarm3\YomiHub-0.6.2-changelog.md` (Tiếng Việt + English): tính năng mới / sửa lỗi lấy ĐÚNG từ mục 0.6.2 của TECHNICAL_UPDATE_NOTES (bộ lọc mới New Filter, giao diện YomiHub New Version, sửa văng bool→double ở bộ lọc, bộ lọc không tải được, Kotatsu Cloudflare CDN ảnh, nhãn nhật ký, Google Drive Client ID, ~48 ngôn ngữ mới). Mọi khẳng định tính năng phải grep được trong `overlay\lib` – ghi bằng chứng ở cuối tệp nháp. Không bịa.

## @term_translator – tên 3 mục cho ngôn ngữ mới
`overlay\lib\yomihub\i18n\yomi_tr.dart` có 2 bảng `terms` (Truyện tranh / Phim & Điện ảnh / Tiểu thuyết – mẫu: 'en': ['Comic','Film & Movie','Novel']) và `sectionSettings` ('Comic extension settings'…). Ra `staging\swarm3\section_terms_062.json`: {"<mã>": {"terms": [3 chuỗi], "sectionSettings": [3 chuỗi]}} cho 48 mã: am be bg bn ca cs da el et eu fa fi fil gl gu he hr hu ka kk km kn lo lt lv ml mr ms my nb ne nl or pa pl ro si sk sl sq sr sv ta te uk ur uz zh_Hant. Kiểm bằng Python json (đủ 48 mã × 6 chuỗi, không rỗng).

## @reviewer
Kiểm 3 sản phẩm theo tiêu chí trên (grep lại 10 bằng chứng ngẫu nhiên của @feature_auditor và mọi khẳng định của @doc_writer), ghi `staging\swarm3\REVIEW_swarm3.md`. Mỗi tác tử ghi "XONG <giờ>".
