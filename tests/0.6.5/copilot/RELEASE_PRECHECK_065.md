# RELEASE_PRECHECK_065 — kiểm tra trước phát hành 0.6.5 (đợt 6, [release])

Phạm vi: chỉ ĐỌC `scripts/release/release_065.ps1` (không chạy), đối chiếu `codex/README_065_final.md` + `release/docs_065/**` với `output/0.6.5`. Không sửa gì ngoài thư mục `copilot/`. Không đọc/in bí mật.

## 1. release_065.ps1 sẽ làm gì (tệp:dòng)
- Tham số: tag mặc định `v0.6.5`, repo mặc định `kiritokmn1403/YomiHub-Project` (dòng 5); tag khác `v0.6.5` → script dừng (dòng 7).
- Nhánh: tạo Release với `target_commitish = 'main'`, `name = "YomiHub 0.6.5"`, không draft/prerelease, `make_latest` (dòng 43). Nếu Release đã có theo tag thì dùng lại (dòng 40) và ghi đè body/name bằng changelog (dòng 48–49).
- Token lấy từ Git Credential Manager lúc chạy (dòng 12–20), không in ra/ghi đĩa (tệp tạm chỉ chứa `protocol/host`, xoá ở dòng 17).
- Tệp sẽ upload = MỌI tệp ở gốc `output\0.6.5` (không đệ quy: `Get-ChildItem $out -File`, dòng 26) + `TECHNICAL_UPDATE_NOTES.md` ở gốc dự án (dòng 27–32). Hiện tại = 18 tệp + 1 = **19 asset** (kiểm: `output/0.6.5` liệt kê 18 tệp, gồm `SHA256SUMS-0.6.5.txt`; `TECHNICAL_UPDATE_NOTES.md` tồn tại, 657.831 byte):
  `Install-YomiHub.bat`, `Install-YomiHub.ps1`, `SHA256SUMS-0.6.5.txt`, `YomiHub-0.6.5-{arm64-v8a,armeabi-v7a,x86_64}.apk`, `YomiHub-0.6.5-android6-{arm64-v8a,armeabi-v7a,x86_64}.apk`, `YumiHub-Android-TV-0.6.5-{arm64-v8a,armeabi-v7a,x86_64}.apk`, `YomiHub-0.6.5-windows-x64{,-full}.zip`, `YomiHub-0.6.5-windows-x64-Setup.exe`, `YomiHub-0.6.5-windows-x64.appxbundle`, `YomiHub-RootCA.cer`, `YomiHub-0.6.5-changelog.md`, + `TECHNICAL_UPDATE_NOTES.md`.
- Body Release = `output\0.6.5\YomiHub-0.6.5-changelog.md` (dòng 34–36); thiếu tệp hoặc còn `<<` → dừng (dòng 35, 37).
- Sau upload: kiểm đủ tên + đúng kích thước (dòng 103–114), rồi bật GitHub Pages `main:/docs` (dòng 116–122; lỗi chỉ cảnh báo).

## 2. Không upload `secrets/`, keystore, `audit/**/evidence`
- Script không có đường dẫn nào tới `secrets\`, `*.jks`, `audit\`: nguồn duy nhất là `$out` (dòng 9, 26) và `TECHNICAL_UPDATE_NOTES.md` (dòng 27). ĐÚNG, theo mã.
- Nhưng KHÔNG có bộ lọc (allow-list): bất kỳ tệp nào ai đó bỏ vào `output\0.6.5` đều bị upload. Thư mục hiện tại 18 tệp, không có tệp lạ (đã liệt kê). **Đề xuất (thấp):** thêm allow-list theo `SHA256SUMS-0.6.5.txt` + chính nó + `TECHNICAL_UPDATE_NOTES.md` trước dòng 33, hoặc thêm `if ($files.Name -match '\.(jks|keystore|pfx|key|p12)$|secret|password') { throw }`.
- `TECHNICAL_UPDATE_NOTES.md` (dòng 27): tôi KHÔNG đọc nội dung; nên Claude tự grep mật khẩu/token trước khi phát hành (nó lên Release công khai; không có trong SHA256SUMS và README).

## 3. Điểm có thể hỏng
| # | Mức | Vấn đề | Chứng cứ | Đề xuất |
|---|---|---|---|---|
| 1 | Trung bình | Repo mặc định `kiritokmn1403/...` khác `origin` và mọi link docs `YomiHub-Project/YomiHub-Project`. `gh api repos/kiritokmn1403/YomiHub-Project` (chỉ đọc) trả `full_name = YomiHub-Project/YomiHub-Project` → đã đổi tên/chuyển, GET được chuyển hướng; POST (tạo Release, dòng 44) qua redirect có thể không giữ body/method trên PowerShell 5.1. | script dòng 5; `git remote -v`; README:6,53 | Đổi mặc định thành `YomiHub-Project/YomiHub-Project` (dòng 5). |
| 2 | Trung bình | **SHA256SUMS sẽ lỗi thời nếu chèn changelog vá.** `YomiHub-0.6.5-changelog.md` nằm trong SHA256SUMS (hash `f635b8e8…`, khớp bản ở `release/`). Chèn `CHANGELOG_065_patch.md` đổi hash. | SHA256SUMS-0.6.5.txt dòng 8 | Sinh lại SHA256SUMS sau khi sửa changelog và build lại, rồi chạy `verify_sha256_065.ps1`. Script đọc changelog từ `output\0.6.5` (dòng 34), không phải `audit/release/`. |
| 3 | Thấp | Tag `v0.6.5` chưa tồn tại: `gh api .../releases/tags/v0.6.5` và `.../git/ref/tags/v0.6.5` đều 404 (chỉ đọc). Script tạo tag trên đầu `main` (dòng 43) → `main` phải chứa commit 0.6.5 đã đẩy, nếu không tag trỏ commit cũ. | gh, script:43 | Đẩy commit trước; tag chưa có nên không đụng tag cũ. |
| 4 | Thấp | Tên asset trùng: xử lý tốt — cùng kích thước & `uploaded` thì SKIP (dòng 65), khác thì xoá rồi tải lại (dòng 70–73). Lưu ý SKIP chỉ so kích thước, không so hash → bản dựng lại cùng kích thước nhưng khác nội dung sẽ không được tải đè. | dòng 65 | Sau dựng lại, xoá asset cũ trên Release hoặc thêm so hash. |
| 5 | Thấp | Giới hạn 2 GB/asset: lớn nhất `YomiHub-0.6.5-windows-x64.appxbundle` = 271.860.888 B (~259 MB) → an toàn. Tổng ~2,4 GB (19 tệp). | `Get-ChildItem output\0.6.5` | Không cần xử lý. |
| 6 | Thấp | Token nằm trên dòng lệnh `curl.exe -H "Authorization: token …"` (dòng 88) → tiến trình khác trên máy thấy được trong lúc chạy. | dòng 88 | Dùng `-H @tệp` hoặc `--config` qua stdin. |
| 7 | Thấp | Retry: lỗi curl khác 201 → xoá asset dở rồi thử lại tối đa 3 lần (dòng 87–94); nhưng `Invoke-RestMethod` ở dòng 91 không bọc try → lỗi mạng làm script dừng hẳn (chạy lại vẫn tiếp tục nhờ SKIP). | dòng 91 | Bọc `try/catch` (tuỳ chọn). |
| 8 | Thấp | `$ErrorActionPreference='Stop'` + PS 5.1: `Log` dùng `Write-Output` nên chạy trong hàm trả giá trị; không gây lỗi ở đây. | dòng 6, 24 | — |

## 4. Đối chiếu link README/docs ↔ `output/0.6.5`
- Quét mọi tên tệp trong `codex/README_065_final.md`, `release/YomiHub-0.6.5-changelog.md` và toàn bộ `release/docs_065/**` (html VI/EN, assets): **18/18 tên khác nhau đều có thật** trong `output/0.6.5`, và **không tên nào không tồn tại**. (Hai "MISS" của công cụ quét là `SHA256SUMS` / `SHA256SUMS-` do cắt chuỗi, ví dụ `download.html:302,308,332`, không phải link hỏng.)
- Mọi link tải dùng `https://github.com/YomiHub-Project/YomiHub-Project/releases/download/v0.6.5/<tên>` (README:38,59–63; `docs_065/download.html:94–302`) — khớp `origin`; không còn `kiritokmn1403` trong docs/README.
- Mọi tệp thật đều được tham chiếu ít nhất một lần; **ngoại lệ:** `TECHNICAL_UPDATE_NOTES.md` sẽ được upload (script:27) nhưng không có link trong README/docs (README không nhắc, grep 0 kết quả) — chấp nhận được, chỉ cần biết.
- Phần "hầu hết"/tên hiển thị `YumiHub-Android-TV` (chữ "Yumi") khớp tên tệp thật, đúng chính tả như SHA256SUMS.
- Giới hạn: chưa mở từng trang trên Pages (chưa phát hành, tag 404) nên chưa kiểm được link HTTP thực; chỉ kiểm tên.

## 5. Kiểm hash (chỉ đọc)
`copilot/verify_sha256_065.ps1 -Strict` chạy trên `output/0.6.5`: **17 KHỚP, 0 lỗi, 0 tệp thừa** (mất 69 s, exit 0; SHA256SUMS không tự liệt kê chính nó). Đây là kết quả của trạng thái hiện tại — **cần chạy lại sau lần dựng lại `x065_build_main4`** và sau khi sinh lại SHA256SUMS.
Cách dùng: `powershell -File copilot\verify_sha256_065.ps1 [-Dir <thư mục>] [-Sums <tệp>] [-Strict]` (exit 0 = khớp, 1 = lệch).

## 6. Danh sách việc trước khi chạy release_065.ps1
1. Sửa mặc định repo (mục 3#1). 2. Chèn changelog vá → build lại → sinh lại SHA256SUMS → chạy verify. 3. Đẩy commit lên `main`. 4. Grep bí mật trong `TECHNICAL_UPDATE_NOTES.md`. 5. Xoá asset cũ cùng tên nếu dựng lại trùng kích thước.
