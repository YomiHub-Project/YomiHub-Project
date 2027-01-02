# Xây dựng bản phát hành

## Dây chuyền dựng
- Job dài `jobs/pending/x<ver>_build_main.ps1` → `scripts/pipeline/run_<ver>_main.ps1` chạy tuần tự: **sync → test → apk → tv → wintest → win → pack → a6build → a6copy → verify** (lọc bước bằng `-RunSteps pack,a6build,...`, tách chuỗi theo dấu phẩy).
- Script con nằm trong **`scripts/build/`**: `scripts/build/build_<ver>.ps1` (Windows: test, win, pack, verify; chuyển tiếp tác vụ Android), `scripts/build/build_<ver>_android.ps1` (test, apk, tv, a6 copy + kiểm chữ ký/ABI/nhãn), `scripts/build/build_<ver>_android6.ps1` (dựng APK Android 6 trong `D:\yh\build23`). `$root` = thư mục cha của `$PSScriptRoot`. Phụ trợ ở gốc: `scripts/sync/sync_<ver>.ps1` (`-Regen`), `scripts/packaging/make_installer_exe_<ver>.ps1` (Setup.exe C# tự viết, nhúng zip, ký Authenticode chứng chỉ nội bộ), `scripts/packaging/make_appxbundle_<ver>.ps1`, `scripts/release/release_<ver>.ps1`.
- Trạng thái: `audit/audit-<ver>/release/main_build_status_<ver>.txt` (+ transcript `.log`); khóa `audit/audit-0.5.6/coordination/BUILD_LOCK.txt` (giết tiến trình dựng thì phải xóa nội dung khóa).
- Lệnh Flutter cốt lõi (đã bọc trong script): `flutter build apk --no-pub --release --split-per-abi --target-platform android-arm,android-arm64,android-x64 --build-name <x.y.z> --build-number <N> --split-debug-info D:\yh\symbols_<ver> <dart-defines>`; TV thêm `--dart-define=IS_TV_BUILD=true --dart-define=APP_NAME=YumiHub Android TV`; `flutter build windows --release`.
- Mốc thời gian 0.5.9: test 10' → APK 24' → TV 33' → wintest 9' → win 19' → pack 5' → a6build 37' → verify 2' (~2 giờ 20).

## Sản phẩm (`output/<ver>/`)
- `YomiHub-<ver>-{arm64-v8a,armeabi-v7a,x86_64}.apk`, `YomiHub-<ver>-android6-*.apk`, `YomiHub-Android-TV-<ver>-*.apk` (tới 0.7.6 tên tệp là `YumiHub-Android-TV-…`; bộ cập nhật chọn theo chữ `android-tv` nên nhận cả hai)
- `YomiHub-<ver>-windows-x64-Setup.exe`, `.appxbundle` (phiên bản 4 phần `x.y.z.0`), `.zip` (portable), `-full.zip` (kèm Java cho máy chủ tiện ích)
- `YomiHub-RootCA.cer`, `Install-YomiHub.bat/.ps1`, `SHA256SUMS-<ver>.txt`, `YomiHub-<ver>-changelog.md` (thân Release lấy từ đây; không còn `<<placeholder>>`)

## Phát hành
1. **Chủ dự án xác nhận rõ trong chat** (bộ phân loại an toàn chặn nếu không).
2. Đẩy repo tiện ích nếu có thay đổi (`git push` trong Kiritokmn - Extension Repo).
3. `scripts/release/release_<ver>.ps1` (job dài): token từ Git Credential Manager lúc chạy; tạo Release `v<ver>` (make_latest), tải asset bằng curl (thử lại), tự đối chiếu kích thước; đính kèm `TECHNICAL_UPDATE_NOTES.md`. 19 tệp ~2,9 GB mất ~19 phút. Lỗi 409 bật Pages = đã bật sẵn.
4. Xác minh độc lập: API `releases/tags/v<ver>` (số asset, size khớp `output/`).
5. README chỉ giới thiệu + nút Download → `releases/latest`; trang chủ GitHub Pages tự lấy link bản mới nhất (không cần sửa mỗi bản).
6. **APKPure** (`developer.apkpure.com`, tài khoản "Kiritokmn", dùng Cốc Cốc): tab "Phiên bản quản lý" → tải APK arm64 mới (versionCode phải > bản trước, 0.5.9 = 2052) + "What's new" → chờ xác minh → "Công bố" → chờ duyệt. Tư liệu trang: `audit/audit-0.5.9/apkpure/`.
7. Ghi kết quả vào ghi chú kỹ thuật (mục 1 + nhật ký), Second Brain; tự lưu push.

## Bổ sung 19/11/2026 (0.6.0)
- Đường dẫn mới: `scripts/pipeline/run_<ver>_main.ps1` → `scripts/sync/`, `scripts/build/`, `scripts/packaging/`; phát hành `scripts/release/release_<ver>.ps1`. Script trong `scripts/<nhóm>/` lấy gốc dự án = 2 cấp trên `$PSScriptRoot`; `scripts/lib/common.ps1` đặt `$KIT` = gốc dự án.
- Khi tạo bộ script cho bản mới bằng cách chép bản trước: grep chuỗi phiên bản cũ trong mọi script mới (0.6.0 còn `Version="0\.5\.9\.0"` ở verify AppxBundle → sửa trước khi chạy).
- Dừng dây chuyền giữa chừng (khi chủ dự án đổi yêu cầu): job nhanh `taskkill /T /F` PowerShell của job + xóa nội dung `BUILD_LOCK.txt`; chạy lại một phần bằng `run_<ver>_main.ps1 -RunSteps 'apk,tv,...'`.
- Thời gian 0.6.0 trên máy quá tải: test 3–26' → apk 34' → tv 30' → wintest 2–4' → win ~20' → pack 3' → a6build ~25' → verify 2'; tải 19 asset (~2,3 GB) ~7 phút (5–6 MB/s).
- Thêm phần tiếng Anh vào changelog SAU bước verify → phải cập nhật dòng băm changelog trong `SHA256SUMS-<ver>.txt` (hoặc chạy lại `-RunSteps verify`) trước khi chạy release.
- **README: khung hiện hành ở tệp 17 (28/12/2026, bắt buộc theo mẫu gốc "Standard").** Bản đầu (19/11) theo mẫu "Standard" của The Documentation Compendium: logo `assets/logo/yomihub_logo_1024.png`, huy hiệu, nút Download → `releases/latest`, Mục lục, Giới thiệu, Bắt đầu, Kiểm thử, Sử dụng, Dựng & phát hành, Công nghệ, Tác giả, Ghi nhận. Mọi tính năng ghi trong README phải grep được trong `overlay/lib`.

## Bổ sung 19/11/2026 (0.6.1)
- Trước khi chạy `release_<ver>.ps1`: README ← bản nháp `audit/audit-<ver>/release/README_<ver>.md`; `docs/index.html` đổi mọi link tĩnh + chữ "phiên bản" sang bản mới (grep không còn số bản cũ); để autosave hoặc job git đẩy lên trước khi tạo Release.
- Job phát hành: `jobs/pending/x<ver>_release.ps1` gọi `scripts\release\release_<ver>.ps1` (đường dẫn mới, không còn ở gốc). 0.6.1: 19 tệp ~2,9 GB trong ~11 phút.
- Giao Antigravity /swarm theo dõi API Release + kiểm link sau phát hành (brief mẫu `audit/audit-0.6.1/antigravity/BRIEF_swarm3_061.md`).

## Bổ sung 20/11/2026 (0.6.3 – website 4 trang)
- Mỗi phiên bản mới, cập nhật website trong `docs/`:
  1. `download.html` (repo Yomi-Website; số tệp theo bản phát hành, 0.7.4 có 20) – sửa `href` tĩnh `releases/download/v<ver>/…`, dung lượng (MB = byte/1048576, 1 chữ số; tệp < 1 MB ghi byte/KB) và SHA-256 (`data-sha`, `data-copy` của nút Chép) lấy từ `output/<ver>/SHA256SUMS-<ver>.txt`; giữ `data-pat` (`{v}`) để script tự đổi sang bản mới nhất. Kiểm khớp API `releases/latest` (size + `digest`) – có thể giao Codex (@verifier, xem `audit/audit-0.6.3/web/codex_dl/CHECK_dl.md`).
  2. `index.html`: mục "Có gì mới trong <ver>" + nhãn "Mới/Cập nhật <ver>" trên thẻ tính năng; KHÔNG thêm lại bảng/link tải (chủ dự án 20/11 20:29: link tải chỉ ở trang Tải Về).
  3. `guide.html`: thêm/sửa chương khi tính năng đổi (tên menu phải có bằng chứng `tệp:dòng`).
  4. `privacy.html`: chỉ sửa nội dung khi app xử lý dữ liệu mới; KHÔNG đổi tên tệp/URL.
- Sau push: kiểm Pages (~20–60 s) bằng job `Invoke-WebRequest` có `?t=<guid>` chống cache; so khớp bằng chuỗi ASCII (id, class) – PowerShell 5 giải mã sai tiếng Việt nên `-match 'Có gì mới'` báo trượt giả.
- **Song ngữ**: làm bước 1–2 cho CẢ `docs/download.html` và `docs/en/download.html` (cùng href, dung lượng, SHA); "Có gì mới" thêm ở cả `docs/index.html` và `docs/en/index.html`.
- README mục Liên kết có đủ 4 trang: Trang chủ, Tải về (`download.html`), Hướng dẫn (`guide.html`), Chính sách (`privacy.html`).

## Bổ sung 25/11/2026 (0.6.5 – chuyển tổ chức GitHub)
- Đổi tổ chức (kiritokmn1403 → YomiHub-Project): rà **mọi** `param` mặc định (`scripts/release/release_*.ps1` còn `repo='kiritokmn1403/...'` – Copilot bắt được), URL cập nhật trong app (giữ kho cũ làm nguồn dự phòng), `repoBase` kho tiện ích + `migrateUrl` cho cài đặt và bản sao lưu cũ, README/docs/`site.js`.
- Sửa mã khi pipeline đang ở bước `test`: đồng bộ vào **cả** `D:\yh\build\mangayomi` và `D:\yh\buildwin\mangayomi` (Sync-Overlay của q065_lib chỉ chép vào `build`); bước `a6build` chép lại từ `build` nên Android 6 tự nhận.
- Máy ngủ/khởi động lại giữa bước a6build → `BUILD_LOCK.txt` ("A6 hh:mm") treo, pipeline mới chờ 6 giờ: kiểm không còn java/flutter/dart rồi mới làm rỗng khoá; rút job dựng trùng khỏi `jobs/pending` (sang `jobs/_hold`).
- Không tự kill tiến trình dựng (bị chặn) – nếu cần dừng sớm, nhờ chủ dự án đóng cửa sổ runner.
- Changelog sửa trước bước `pack` thì pack tự chép + sinh lại SHA256SUMS; kiểm bằng `copilot/verify_sha256_065.ps1` (17 khớp).

## Bổ sung 26/11/2026 (0.6.6)
- Script sinh bằng `sed` từ bản trước giữ **số build ghi cứng** (`make_installer_exe_066.ps1` đòi `0.6.6+58`) → bước `pack` hỏng sau 1 giờ dựng. Mọi kiểm phiên bản phải đọc `version:` trong `overlay/pubspec.yaml`; sau khi sao script, `grep` số build cũ (vd. `+58`, `52`) trước khi chạy.
- Chạy lại từ bước hỏng bằng `run_066_main.ps1 -RunSteps 'pack,a6build,a6copy,verify'` (không dựng lại APK). Trước phát hành so `overlay/` với `overlay_manifest_066.txt` (SHA-256) để chắc mã phát hành = mã đã dựng.
- Sửa changelog sau khi dựng → cập nhật dòng băm trong `SHA256SUMS-<ver>.txt` rồi `sha256sum -c`.
- README/docs: soạn bản nháp trong `audit/.../release/` và chỉ chép vào `README.md`/`docs/` sau khi asset Release đã lên đủ (autosave đẩy main mỗi 5 phút → liên kết chết nếu chép sớm).
- **Gói Windows phải kèm M-Extension-Server** (hotfix 26/11): trước đây chỉ `-full.zip` và `.appxbundle` có `yomihub_bin\mes`; `make_installer_exe_066.ps1` ưu tiên `output\<ver>\YomiHub-<ver>-windows-x64.zip` (bản KHÔNG có MES) nên Setup.exe thiếu máy chủ → app phải tự tải. Nay bước `win` giải nén `D:\yh\win_deps\mes-windows-x64-bundle.zip` (M-Extension-Server v1.1.1 + JRE 21, SHA-256 `73F51761…A75A7`; bản cũ giữ tên `mes-windows-x64-bundle-v1.0.8-r1.zip`) vào `yomihub_bin\mes` TRƯỚC khi nén `.zip`; không còn `-full.zip`; bước verify chặn nếu `.zip` thiếu `MExtensionServer*.jar`/`javaw.exe`. Kiểm sau dựng: giải nén `.zip`, chạy java của gói với đúng tham số app → `/capabilities` 200.
- Dựng lại chỉ Windows: nâng `pubspec` build number (0.6.6+60), cho `sync_066.ps1`/`build_066.ps1` nhận 59|60, chạy `run_066_main.ps1 -RunSteps 'sync,wintest,win,pack,verify'`, thay asset Windows trên Release (xoá asset đã bỏ qua API), APK giữ +59 và ghi rõ trong changelog.
- **0.6.7 (27/11/2026):** Release thêm `YumiHub-SamsungTV-<ver>.wgt` (đã ký bằng hồ sơ Samsung `yomihub`, bản lưu `audit/audit-<ver>/release/tizen/`; `release_<ver>.ps1` tự chép vào output + thêm SHA-256). Changelog/README/website phải ghi: chỉ cài được trên TV có DUID trong chứng chỉ (hiện UA55MU6500). Kiểm AVD sau khi dây chuyền xong – chạy AVD lúc đang dựng a6build gây ANR giả.
- **0.6.8 (06/12/2026):** cài thử Setup.exe xong phải **đóng cửa sổ Setup** (bước pack chép đè `output\...Setup.exe` → "file đang dùng"). Trong `release_<ver>.ps1` không đặt biến `$h` cho việc khác (đè header GitHub → `Cannot bind parameter 'Headers'`); đã đổi `$wgtHash`. Sau phát hành chạy `scripts/release/post_release_<ver>.ps1` (kiểm API độc lập, `releases/latest`, HEAD link, chép README, đóng Issue). Bằng chứng kiểm thử công khai: `tests/<ver>/` (bỏ `PRIVATE_*`). Chỉ dựng lại bước cần: `run_068_main.ps1 -RunSteps sync,test,apk,tv,pack,a6build,a6copy,verify` (giữ bản win nếu sửa không chạm Windows).
- **0.7.0 (11/12/2026):**
  - Release `v0.7.0` (id 477560709) có 19 asset, khớp size và `digest` từ API; `releases/latest` = v0.7.0.
  - Thứ tự đã chạy:
    1. Dựng lại đủ các bước (quy tắc 21).
    2. Kiểm `overlay_manifest_070.txt` (lệch 0) và SHA256SUMS 17/17.
    3. Commit TECHNICAL_UPDATE_NOTES + logo, push main.
    4. `release_070.ps1` chạy tách khỏi app bằng WMI, log ở `audit/audit-0.7.0/release/release_070_run.log`, khoảng 13 phút cho 2,35 GB.
    5. `post_release_070.ps1` (README ← README_070, 19 link).
    6. Đồng bộ `source/` của 7 repo plugin (`plugin_sync_070.ps1 -RepoRoot`, clone vào `D:\yh\plugins070`).
    7. Đẩy `tests/0.7.0`.
    8. Yomi-Website (link + size + SHA điền sẵn, đối chiếu digest).
    9. Chuyển `output/0.6.9` và `audit-0.6.9` vào `_to_delete/0.6.9_sau_phat_hanh_070/`.
  - Bản WordPress chưa cập nhật: theo bài học 28 của Yomi-Website, `wp_export.py` hiện xuất menu trỏ `github.io/.../yomi-vpn`, nên không xuất hay ghi lên WordPress khi chưa xử lý.
- **APKPure (11/12/2026):**
  - **31/12/2026: chủ dự án BỎ đăng APKPure từ bản 0.7.6. Không tự đăng khi chưa được yêu cầu;** các ghi chú dưới đây chỉ để tham khảo.
  - Chỉ nhận APK có versionCode tăng dần cho `com.yomihub.app`. Các bản tách ABI có mã base+1000/2000/4000, và android6, TV trùng mã với bản điện thoại → mỗi phiên bản chỉ đăng được arm64 (và x86_64 nếu chấp nhận mã cao).
  - 0.7.0 đã đăng x86_64 4064, nên từ 0.7.1 phải đổi cách đánh mã.
  - Trình duyệt nối Claude in Chrome phải được chủ dự án đăng nhập Developer Console trước (không đăng nhập thì `/console` đẩy về trang chủ).

## Bổ sung 15/12/2026 (0.7.3 – phát hành)
- Dây chuyền lần 6 (bản phát hành) 11:15–13:03 (~1 giờ 50): test 8 phút, apk ~22 phút, tv ~21 phút, win ~15 phút, pack, a6build ~25 phút, verify. `verify` tự chép `audit/audit-<ver>/release/YomiHub-<ver>-changelog.md` vào `output/` và tính SHA256SUMS → sửa changelog trước verify thì không cần tính lại; sửa sau verify phải thay dòng changelog trong SHA256SUMS.
- `.wgt`: chạy `scripts/build/tizen_pack_<ver>.ps1` qua job (ES5 12/12, ký author + distributor, ~1 phút) → **tự thêm dòng `.wgt` vào SHA256SUMS TRƯỚC khi điền SHA của chính tệp SHA256SUMS vào README** (release_<ver>.ps1 chỉ thêm khi thiếu – nếu để nó thêm thì SHA trong README sai).
- README nháp `README_<ver>.md` và web `download.html` VI/EN: điền `__SIZE__`/`__SHA__` bằng script theo `href=".../v<ver>/<tệp>"` của **chính dòng đó** (đừng tìm lùi – lấy nhầm tệp dòng trước). Bản mẫu Antigravity có giá trị giả (vd. "188,1 MB" ở dòng mã nguồn `tizen/`) → đổi thành "GitHub".
- Job phát hành `jobs/pending/f<ver>_release.ps1`: commit + push `TECHNICAL_UPDATE_NOTES.md` + `tests/<ver>` rồi gọi `release_<ver>.ps1`. 0.7.3: 20 asset ~3,3 GB trong 9 phút (TV arm64 có lúc chỉ 1,3 MB/s).
- Sau đó: `post_release_<ver>.ps1` (API, latest, HEAD SHA256SUMS, README ← README_<ver>, push) → job kiểm `digest` API (không token) với SHA cục bộ + `download.html` trên Pages (200, đếm `v<ver>`) → Yomi-Website (pull, chép 4 trang `download.html`, `en/download.html`, `index.html`, `en/index.html`, commit, push).
- Trang chủ Yomi-Website: thêm khối "Có gì mới trong <ver>" lên trên, đổi `id="moi"` của bản trước thành `id="moi-<ver cũ>"`, sửa `shelf-note` (link release + danh sách bản trước) và `meta description`.
- **28/12/2026 (0.7.5) Rust báo `ld.exe:D:/A.I: file format not recognized`:** gcc nằm trong `D:\A.I Project\yh` (có dấu cách) không liên kết được build script. Phải có `YH_MINGW=D:\yhmingw64` (bản sao gcc ở đường dẫn không dấu cách, đừng xoá); từ 0.7.5 `scripts/pipeline/run_075_main.ps1` tự đặt. Gradle vẫn chạy tiếp sau lỗi này, nên sau khi bắt đầu bước `apk` khoảng 7 phút phải tìm `Cargokit BuildTool failed` trong `logs/b<ver>_apk.txt`, đừng đợi hết 25 phút.

## Đưa lên Microsoft Store (tìm hiểu 31/12/2026; chủ dự án quyết định TẠM DỪNG cùng ngày, không tự làm lại khi chưa được yêu cầu)
Nguồn: learn.microsoft.com/windows/apps/publish (Store Policies 7.20, hiệu lực 22/10/2026; App package requirements for MSIX app; Store readiness checklist).
1. Tài khoản cá nhân miễn phí, chỉ đăng ký từ `https://storedeveloper.microsoft.com` (đi từ Partner Center có thể gặp luồng cũ có phí). Chủ dự án tự làm: tài khoản Microsoft, chụp giấy tờ và ảnh mặt.
2. Giữ tên "YomiHub" trong Partner Center, lấy Identity/Name, Identity/Publisher, PublisherDisplayName ở trang Product identity, đưa vào manifest.
3. Gói: dùng `.appxbundle`/`.msixbundle`, Store tự ký lại, không cần mua chứng thư. Đi đường `.exe` thì phải tự ký Setup và mọi tệp PE bằng chứng thư thuộc Microsoft Trusted Root, liên kết HTTPS theo phiên bản, cài im lặng.
4. **Số phiên bản của gói Store không được bắt đầu bằng 0** và phần thứ tư phải là 0: `0.7.6.0` hiện nay sẽ bị từ chối. Cần đánh số riêng cho gói Store.
5. `runFullTrust` là quyền hạn chế: phải giải trình khi nộp. Bắt buộc có liên kết chính sách quyền riêng tư (ứng dụng Win32 đóng gói luôn cần).
6. Trước khi nộp: Windows App Certification Kit, thử trên máy sạch, ảnh chụp PNG, mô tả, bảng câu hỏi độ tuổi, ghi chú cho người kiểm duyệt.
7. Rủi ro chính là chính sách: 11.2 (nội dung phải có quyền), 11.7 (cấm nội dung khiêu dâm), 10.2.2 (không tải mã từ xa để thêm chức năng ngoài mô tả hay trái chính sách). Bản đầy đủ có nguồn 18+ và nguồn phim/truyện không rõ quyền thì khó đạt. Muốn nộp phải làm bản riêng, và khai thật với người kiểm duyệt.
- **Đăng lại gói trên Release đã có (31/12/2026, 0.7.6):** trước khi chạy `build_<ver>_android.ps1 -step tv` phải chạy `scripts/sync/sync_<ver>.ps1 -Regen`, script dựng không tự chép `overlay/`. `release_076.ps1` so cả kích thước lẫn SHA-256 với `digest` của GitHub (trước chỉ so kích thước nên bỏ sót tệp đổi nội dung mà giữ độ dài), và chỉ gỡ tệp `YumiHub-*` sau khi tệp `YomiHub-*` đã kiểm xong. Đổi tên tệp TV thì sửa cùng lúc README, `download.html`, `en/download.html` (cả `data-pat`).
- **01/01/2027, `ld.exe:D:/A.I:1: syntax error` khi chạy riêng `build_076_android.ps1 -step tv`:** thiếu `YH_MINGW=D:\yhmingw64` (chỉ `run_076_main.ps1` đặt). Nay script dựng tự đặt. APK vẫn ra nhưng mang librust dựng trước đó, và lỗi chỉ báo ở cuối, sau 43 phút: xem nhật ký có `Cargokit BuildTool failed` ngay vài phút đầu. Lần này ba APK dùng được vì `librust_lib_mangayomi.so` giống hệt bản đã phát hành (so SHA-256) và mã Rust không đổi; mã Rust có đổi thì phải dựng lại.

- **Phát hành qua bản nháp (từ 0.7.7):** `release_077.ps1 -commit <mã 40 ký tự trên main>` tạo Release nháp, tải đủ tệp, so SHA-256 với `digest` của GitHub, rồi mới công khai. Bản nháp không tìm được qua `/releases/tags/<tag>`, phải tìm trong danh sách `/releases`.
- Sau khi đổi tên tệp phát hành phải tìm tên cũ trong mọi kịch bản `*_<ver>*`, kể cả bước `verify`.
- **Mọi lệnh PATCH lên Release nháp phải gửi kèm `tag_name`.** Ngày 02/01/2027 thiếu trường này nên GitHub công khai v0.7.7 với tag tạm `untagged-…` trong khoảng hai phút; sửa bằng PATCH `tag_name`, rồi xoá tag tạm. `release_077.ps1` nay dừng nếu tag trên Release khác tag yêu cầu.
