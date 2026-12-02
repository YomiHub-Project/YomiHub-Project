# Báo cáo kiểm tra kho tiện ích & tương thích – YomiHub 0.6.4 (`REPO_COMPAT_064.md`)

- **Thời điểm kiểm tra:** 21/11/2026 (Node `v24.19.0`, `fetch` với timeout `20.000 ms`, kiểm tra bổ sung TLS/DNS/RDAP/Protobuf/GitHub API).
- **Nguồn dữ liệu đầu vào:** `D:\A.I Project\A.I Project - YomiHub Project\YomiHub-Project\audit\audit-0.6.4\input\input_064_masked.json` (3 sheet: `yomihub::Extension Repo`, `yomihub::Website Scan - Extension Repo`, `yomihub::Website Update Apps`) + 3 kho lỗi từ `BRIEF_swarm1_064.md`.

---

## 1. Tóm tắt nhanh

| Nhóm kiểm tra | Tổng URL / mục | HTTP 200 | Lỗi HTTP / Mạng / TLS | Đúng định dạng index đọc trực tiếp | HTML / Trang nguồn / Chuyển hướng / Khác |
|---|---:|---:|---:|---:|---:|
| `yomihub::Extension Repo` | 14 | 14 | 0 | 11 (10 JSON + 1 `.pb`; lưu ý `FelipeGFA/index.min.json` chỉ còn 2 mục thông báo giả) | 3 (2 GitHub HTML + 1 codeKK HTML) |
| `yomihub::Website Scan - Extension Repo` | 13 | 12 | 1 (`403` Cloudflare) | 0 (là website/repo để quét) | 12 HTML sống + 1 Cloudflare 403 (`bio.link`) |
| `yomihub::Website Update Apps` | 8 | 8 | 0 | N/A (nguồn tải bản cập nhật app) | 8 trang web (GitHub + 3 Drive + 3 MediaFire; 3 thư mục Alpha/Beta đang trống) |
| **Tổng 3 sheet** | **35** | **34** | **1** | **11** | **24** |
| **3 kho lỗi bổ sung** | **3** | 1 repo sống (`sugoi-modules`, sai tên tệp index) | 2 hỏng hoàn toàn (`anymex_extensions` 451/404 DMCA; `kohiden.xyz` lỗi TLS Root YE + parked `parklogic.com`) | — | Xem chi tiết Mục 5 |

---

## 2. Sheet `yomihub::Extension Repo` (14 URL)

| # | URL | Mã HTTP / Lỗi | Định dạng | Số tiện ích | Loại hệ | Ghi chú & Đề xuất URL thay thế |
|---:|---|---|---|---:|---|---|
| 1 | `https://aidoku-community.github.io/sources/index.min.json` | `200 OK` (`43,918` B, `331 ms`) | `JSON đối tượng` (`{ name, sources }`) | 180 | `Aidoku` (`.aix`) | Đạt. Đúng chuẩn index Aidoku (`sources` 180 mục). |
| 2 | `https://raw.githubusercontent.com/Kareadita/tach-extension/repo/index.min.json` | `200 OK` (`407` B, `203 ms`) | `JSON mảng` | 1 gói (3 nguồn con) | `Kareadita` / `Mihon/Aniyomi` | Đạt. Gói `Tachiyomi: Kavita` chứa 3 nguồn `Kavita (1/2/3)` yêu cầu máy chủ Kavita/OPDS tự host của người dùng. |
| 3 | `https://raw.githubusercontent.com/IReaderorg/IReader-extensions/repov2/index.min.json` | `200 OK` (`35,478` B, `280 ms`) | `JSON mảng` | 147 | `IReader` | Đạt. Chạy qua cầu nối IReader tích hợp (APK trên Android, JAR trên Windows). Bản `repov2/index.json` cũng `200 OK` (147 mục). |
| 4 | `https://raw.githubusercontent.com/m2k3a/mangayomi-extensions/refs/heads/main/index.json` | `200 OK` (`203,424` B, `53 ms`) | `JSON mảng` | 335 | `Mangayomi` | Đạt. Kho Comic/Manga chính của Mangayomi. |
| 5 | `https://raw.githubusercontent.com/m2k3a/mangayomi-extensions/refs/heads/main/anime_index.json` | `200 OK` (`36,697` B, `56 ms`) | `JSON mảng` | 64 | `Mangayomi` | Đạt. Kho Film & Movie / Anime của Mangayomi. |
| 6 | `https://raw.githubusercontent.com/m2k3a/mangayomi-extensions/refs/heads/main/novel_index.json` | `200 OK` (`5,264` B, `59 ms`) | `JSON mảng` | 9 | `Mangayomi` | Đạt. Kho Novel của Mangayomi. |
| 7 | `https://raw.githubusercontent.com/LNReader/lnreader-plugins/plugins/v3.0.0/.dist/plugins.min.json` | `200 OK` (`140,582` B, `53 ms`) | `JSON mảng` | 373 | `LNReader` | Đạt. Kho plugin tiểu thuyết JS chuẩn của LNReader. |
| 8 | `https://raw.githubusercontent.com/yuzono/anime-repo/repo/index.min.json` | `200 OK` (`78,810` B, `49 ms`) | `JSON mảng` | 248 | `Mihon/Aniyomi` | Đạt. Kho Anime APK chuẩn cho Aniyomi. |
| 9 | `https://raw.githubusercontent.com/gato404/kegareta-sauces/main/index.json` | `200 OK` (`161,698` B, `265 ms`) | `JSON mảng` | 272 | `Mangayomi` | Đạt. Kho Comic định dạng Mangayomi (có nhiều nguồn NSFW). |
| 10 | `https://raw.githubusercontent.com/FelipeGFA/extensoes/repo/index.min.json` | `200 OK` (`786` B, `255 ms`) | `JSON mảng` (placeholder) | 2 (giả) | `Mihon/Aniyomi` | **Cảnh báo:** `index.min.json` chỉ còn 2 mục thông báo giả (`"App Desatualizado"`, `"Atualize para o Mihon 0.20.1+"`), không còn tiện ích thật. **Đề xuất thay bằng:** `https://raw.githubusercontent.com/FelipeGFA/extensoes/repo/index.pb` (đã kiểm `200 OK`, gzip Protobuf `696,214` B giải nén, **1,383** tiện ích thật). |
| 11 | `https://raw.githubusercontent.com/keiyoushi/extensions/repo/index.pb` | `200 OK` (`127,803` B nén; `851,728` B giải nén, `142 ms`) | `Protobuf (.pb)` (gzip) | 1,711 | `Mihon/Aniyomi` | Đạt. Kho Comic APK Mihon chuẩn (`field 101` chứa 1,711 mục `Extension`). |
| 12 | `https://github.com/Shebyyy/kotatsu-multi-parsers` | `200 OK` (`200,095` B, `879 ms`) | `HTML` (trang nguồn GitHub, không phải index) | 0 tại gốc (`5,984` trong `/index/*.json`) | `Kotatsu` | **Không phải URL index trực tiếp.** `YomiRepoImporter.isKotatsu()` định tuyến sang `KotatsuBridge.syncCatalog()`. Trong repo có 7 tệp `/index/*.json` (`Kotatsu-Redo.json` 1,217; `Gekkoushi.json` 1,160; `TamerAli-0.json` 1,162; `YakaTeam.json` 1,160; `glitch-228.json` 1,246; `hany18h.json` 39; `skepsun.json` 0) và bản release JAR tại `/releases/latest`. Đề xuất dùng luồng `KotatsuBridge` hoặc trỏ trực tiếp tệp index/JAR theo nhu cầu parser Kotatsu. |
| 13 | `https://github.com/IReaderorg/IReader-extensions` | `200 OK` (`375,396` B, `743 ms`) | `HTML` (trang nguồn GitHub, không phải index) | 0 tại gốc (`147` ở nhánh `repov2`) | `IReader` | **Không phải URL index trực tiếp.** Chỉ hoạt động nếu qua `YomiRepoImporter` tự thử `repov2/index.min.json`. **Đề xuất thay bằng** URL mục #3: `https://raw.githubusercontent.com/IReaderorg/IReader-extensions/repov2/index.min.json` (trùng mục #3, 147 mục). |
| 14 | `https://p.codekk.com/detail/Android/IReaderorg/IReader-extensions` | `200 OK` (`22,224` B, `1,953 ms`) | `HTML` (trang giới thiệu codeKK, không phải index) | 0 | `IReader` (trang tham chiếu) | **Không phải URL index.** Chỉ là trang gương mô tả dự án GitHub `IReaderorg/IReader-extensions` (`YomiRepoImporter` phải regex chuyển về GitHub rồi dò `repov2`). **Đề xuất thay bằng:** `https://raw.githubusercontent.com/IReaderorg/IReader-extensions/repov2/index.min.json` (147 mục). |

---

## 3. Sheet `yomihub::Website Scan - Extension Repo` (13 URL)

| # | Nhãn | URL | Mã HTTP / Lỗi | Định dạng | Số kho / mục phát hiện | Loại hệ | Ghi chú & Đề xuất |
|---:|---|---|---|---|---:|---|---|
| 1 | Wotaku | `https://wotaku.wiki/` | `200 OK` (`31,839` B, `402 ms`) | `HTML` | 0 tại `/`; 37+ link ở `/guides/ext/*` | `Website Scan` (`Mihon/Aniyomi`, `Mangayomi`, `LNReader`) | Trang chủ `/` không chứa trực tiếp link index. `YomiRepoDiscovery._wotaku()` đã quét đúng các trang con `/guides/ext/{mihon,aniyomi,mangayomi,lnreader}` (riêng `mihon` có 6 raw index, `aniyomi` 2, `mangayomi` 28 URL, `lnreader` 1). Đạt khi giữ các trang con. |
| 2 | Miyomi | `https://miyomi.app/` | `200 OK` (`4,719` B, `436 ms`) | `HTML` (Vite SPA) | 0 trong HTML tĩnh; `47` mục qua `/api/extensions` | `Website Scan` (`Mihon/Aniyomi`, `Mangayomi`, `LNReader`, `Aidoku`, `Kotatsu`…) | **Lưu ý kỹ thuật quan trọng:** `miyomi.app` đã bỏ cấu hình `*.supabase.co` + JWT `eyJ...` khỏi bundle `/assets/index-CGJpN_Jb.js` (`miyomi-api.supabase.co` trả `ENOTFOUND`) và chuyển sang endpoint cùng gốc `https://miyomi.app/api/extensions` (`200 OK`, JSON `{"success":true,"data":[47 mục]}`). Hàm `YomiRepoDiscovery._miyomi()` tìm `supabase.co` hiện không bắt được dữ liệu mới — cần cập nhật sang `/api/extensions`. |
| 3 | Tachiyomi & Mihon community | `https://bio.link/iitachiyomi?fbclid=IwY2xjawI-ZexleHRuA2FlbQIxMQABHQ_OphBCu4WT8gu0Dp_hQUJspYQWdSoxiAJF2vsgScbbAfHol1-t5NeLTA_aem_IlFYUXoTSXZB2Jm0JD7AEw` | **`403 Forbidden`** (`6,316` B, `292 ms`) | `HTML` (Cloudflare `"Just a moment..."`) | 0 (bị chặn bot) | `Website Scan` (`Mihon/Aniyomi`) | **Lỗi Cloudflare challenge (`403`)** khi `fetch`/HTTP nền không qua trình duyệt. Đề xuất bỏ tham số `fbclid` (`https://bio.link/iitachiyomi`), đánh dấu cần WebView hoặc loại khỏi quét nền tự động (các kho chính đã có từ `wotaku.wiki` và `miyomi.app`). |
| 4 | MIYOMI | `https://mikkiio.github.io/repos/` | `200 OK` (`4,269` B, `505 ms`) | `HTML` (trang chuyển hướng cũ `"We've Moved! \| Miyomi"`) | 0 | `Website Scan` (chuyển hướng cũ) | Trang thông báo chuyển sang `https://miyomi.pages.dev/` sau 10s JS, mà `miyomi.pages.dev` HTTP-redirect sang `https://miyomi.app/` (trùng mục #2). **Đề xuất thay bằng:** `https://miyomi.app/` (hoặc gỡ dòng trùng). |
| 5 | Tachiyomi | `https://tachiyomitips.com/tachiyomi-extension-repo/#:~:text=We%20tested%20the%20latest%20Keiyoushi%20repository%20setup%20on,each%20step%20on%20multiple%20devices%20to%20ensure%20accuracy.` | `200 OK` (`248,978` B, `1,536 ms`) | `HTML` | 2 link index (`keiyoushi` `.pb` & `.min.json`) | `Website Scan` (`Mihon/Aniyomi`) | Đạt. Quét được link Keiyoushi `.pb` và `.min.json`. Nên bỏ phần fragment `#:~:text=...` cho gọn. |
| 6 | Tachiyomi Extensions | `https://observeroftime.frama.io/tachiyomi-extensions/` | `200 OK` (`39,084` B, `1,936 ms`) | `HTML` | 1 kho (`14` tiện ích trong `index.min.json`) | `Website Scan` (`Mihon/Aniyomi`) | Đạt. Chứa deep-link `tachiyomi://add-repo` và link trực tiếp `https://observeroftime.frama.io/tachiyomi-extensions/index.min.json` (đã kiểm `200 OK`, 14 mục). |
| 7 | EverythingMoe | `https://everythingmoe.com/post/aniyomirepo.html` | `200 OK` (`6,841` B, `679 ms`) | `HTML` | 2 raw index (`yuzono`, `salmanbappi`) + 4 link GitHub | `Website Scan` (`Mihon/Aniyomi`) | Đạt. Chứa `yuzono/anime-repo` (248) và `salmanbappi/extensions-repo` (99), cùng link GitHub `Secozzi` và `Claudemirovsky/cursedyomi-extensions`. |
| 8 | Mihon & Aniyomi Extensions | `https://x.noz.one/` | `200 OK` (`14,299` B, `395 ms`) | `HTML` (Astro props) | 4 kho gương `.pb` | `Website Scan` (`Mihon/Aniyomi`) | Đạt. `YomiRepoDiscovery` trích xuất được 4 gương `/keiyoushi/index.pb`, `/yuzono/cursed/index.pb`, `/secozzi/index.pb`, `/yuzono/anime/index.pb`. |
| 9 | Kotatsu Multi Parsers | `https://github.com/Shebyyy/kotatsu-multi-parsers ` *(có dấu cách cuối)* | `200 OK` (`200,095` B sau `.trim()`, `305 ms`) | `HTML` (trang nguồn GitHub) | 0 tại trang HTML (`5,984` parser trong `/index/*.json`) | `Website Scan` (`Kotatsu`) | Cần `.trim()` dấu cách thừa trong dữ liệu nguồn. Quét HTML chuẩn (`_probe`) không nhận ra thư mục `/index/*.json` nếu không có xử lý riêng cho Kotatsu. |
| 10 | LNReader | `https://www.lnreader.app/plugins` | `200 OK` (`77,416` B, `308 ms`) | `HTML` | 1 kho (`plugins.min.json`, 373 plugins) | `Website Scan` (`LNReader`) | Đạt. Link `https://raw.githubusercontent.com/LNReader/lnreader-plugins/plugins/v3.0.0/.dist/plugins.min.json` nằm trực tiếp trong HTML. |
| 11 | IReader Extension | `https://github.com/IReaderorg/IReader-extensions` | `200 OK` (`375,396` B, `83 ms`) | `HTML` (trang nguồn GitHub) | 1 kho qua probe `repov2` (`147` plugins) | `Website Scan` (`IReader`) | Đạt khi dùng `_probe` thử nhánh `repov2/index.min.json`. |
| 12 | vBook | `https://www.vbookext.me/sources?fbclid=IwY2xjawVSRQdleHRuA2FlbQIxMQBwZG9mA3NydGMGYXBwX2lkDzQwOTk2MjYyMzA4NTYwOQABHw-5tx7snE8WyMeUnEohQehFoOF61cU1AlJVjRznkSgKq0jrk2WWC3EgXMEf_aem_EGP3EexUfqwAz-RXYQcugQ` | `200 OK` (`23,843` B, `669 ms`) | `HTML` (SPA CSR) | 0 trong HTML tĩnh; `776` nguồn qua `/api/plugin.json` | `Website Scan` (`vBook`) | Trang `/sources` tải danh sách bằng `script.js` → quét HTML tĩnh ra 0 kho. API thật của trang là `https://www.vbookext.me/api/plugin.json` (`200 OK`, `297,084` B, JSON đối tượng `data` gồm **776** nguồn) và `/api/registry/market?limit=100&sort=updated&order=desc` (100 kệ). Đề xuất bỏ `fbclid` và trỏ scanner thêm tới `https://www.vbookext.me/api/plugin.json` (bổ sung cho `Darkrai9x/vbook-extensions/master/repository.json` đã có 19 kho). |
| 13 | codeKK | `https://p.codekk.com/detail/Android/IReaderorg/IReader-extensions` | `200 OK` (`22,224` B, `674 ms`) | `HTML` | 0 trực tiếp (chỉ link về GitHub `IReaderorg`) | `Website Scan` (`IReader`) | Đạt gián tiếp qua link GitHub `IReaderorg/IReader-extensions` trong trang (trùng đích với mục #11). |

---

## 4. Sheet `yomihub::Website Update Apps` (8 URL)

| Nhóm / STT | URL | Mã HTTP / Lỗi | Định dạng | Nội dung kiểm được (qua API / view nguồn) | Loại hệ | Ghi chú |
|---|---|---|---|---|---|---|
| I.1 | `https://github.com/kiritokmn1403/YomiHub-Project` | `200 OK` (`279,812` B, `624 ms`) | `HTML` (trang repo GitHub) | Mã nguồn chính YomiHub | `Update Source` (GitHub chính) | Hoạt động bình thường. |
| I.2 | `https://github.com/kiritokmn1403/YomiHub-Project/releases` | `200 OK` (`482,849` B, `914 ms`) | `HTML` (trang Releases GitHub) | API `/releases/latest` trả `200 OK`: bản `v0.6.3`, **19** tệp asset | `Update Source` (GitHub Releases chính) | Hoạt động tốt; là nguồn chính trong `multi_source_update.dart`. |
| II.1 | `https://drive.google.com/drive/folders/16PCPorl1Ae9nmKMMWAC3Oz1rp_w9tH__?usp=drive_link` | `200 OK` (`348,126` B, `1,695 ms`) | `HTML` (`YomiHub - Google Drive`) | `embeddedfolderview`: `200 OK`, gồm **2** thư mục con (`Alpha`, `Beta`) | `Update Source` (Google Drive phụ – gốc) | Truy cập công khai bình thường. |
| II.2 | `https://drive.google.com/drive/folders/1EF_4MJQVxLpeKhRoMSctHBFPklPsmAdn?usp=drive_link` | `200 OK` (`366,214` B, `938 ms`) | `HTML` (`Beta - Google Drive`) | `embeddedfolderview`: `200 OK`, gồm **4** thư mục con (`0.1`, `0.2`, `0.3`, `0.4`) | `Update Source` (Google Drive phụ – Beta) | Truy cập công khai bình thường (chưa có thư mục `0.5`/`0.6` tại thời điểm kiểm). |
| II.3 | `https://drive.google.com/drive/folders/1vLWPTfFznhWko0O6YGJqecnFEU5CLr10?usp=drive_link` | `200 OK` (`309,884` B, `788 ms`) | `HTML` (`Alpha - Google Drive`) | `embeddedfolderview`: `200 OK`, **0** mục bên trong | `Update Source` (Google Drive phụ – Alpha) | Link sống, quyền đọc công khai OK, nhưng thư mục hiện đang trống. |
| II.4 | `https://www.mediafire.com/folder/kg0wfu3lpbc98/YomiHub` | `200 OK` (`159,241` B, `458 ms`) | `HTML` (`My Files`) | API `folder/get_content.php`: `Success`; `folders`: **2** (`Alpha` `8s2tlcukdmw6x`, `Beta` `jmgm4xds8kamx`); `files`: **0** | `Update Source` (MediaFire phụ – gốc) | Link sống; lưu ý gốc chỉ chứa thư mục con (chưa chứa tệp trực tiếp). |
| II.5 | `https://www.mediafire.com/folder/8s2tlcukdmw6x/Alpha` | `200 OK` (`159,237` B, `1,171 ms`) | `HTML` (`My Files`) | API `folder/get_content.php`: `Success`; `folders`: **0**, `files`: **0** | `Update Source` (MediaFire phụ – Alpha) | Link sống nhưng thư mục hiện đang trống. |
| II.6 | `https://www.mediafire.com/folder/jmgm4xds8kamx/Beta` | `200 OK` (`159,237` B, `319 ms`) | `HTML` (`My Files`) | API `folder/get_content.php`: `Success`; `folders`: **0**, `files`: **0** | `Update Source` (MediaFire phụ – Beta) | Link sống nhưng thư mục hiện đang trống. |

---

## 5. Điều tra chi tiết 3 kho lỗi bổ sung

### Bảng tóm tắt 3 kho lỗi

| Kho lỗi | Kết quả kiểm tra chính | Nguyên nhân gốc | Tệp / URL khả dụng & Đề xuất thay thế |
|---|---|---|---|
| `MiraiEnoki/anymex_extensions` | GitHub & API trả **`HTTP 451`** (DMCA block); Raw `raw.githubusercontent.com/...` trả **`HTTP 404`** | Bị gỡ do yêu cầu bản quyền DMCA (`2025-09-04T17:44:31Z`, Crunchyroll); `MiraiEnoki/anymex-extensions` cũng bị `disabled: true`. Trên Windows khi probe file raw trả về `404`. | Repo `MiraiEnoki/repo` hiện chỉ có `sources.json` (trỏ sang `yuzono` & `keiyoushi`). **Thay thế sống (200 OK):** `m2k3a/mangayomi-extensions` (`index.json` 335 / `anime_index.json` 64 / `novel_index.json` 9), hoặc `Mallyd11/mangayomi-anime-extensions` (`anime_index.json` 17 / `index.json` 4 / `novel_index.json` 4), hoặc bản lưu trữ `laidnk/anymex_extensions` / `codeaeternum/anymex_extensions` (`index.json` 363 / `anime_index.json` 79 / `novel_index.json` 4). |
| `Schnitzel5/sugoi-modules` | Repo GitHub **`HTTP 200` (vẫn sống!)**, fork từ `m2k3a/mangayomi-extensions`, nhánh `main` (`pushed_at: 2026-04-08`). `index.min.json` trả **`HTTP 404`** | Kho **không tạo `index.min.json` / `index.pb`**, chỉ dùng `index.json`, `anime_index.json`, `novel_index.json`. Khi người dùng nhập `github.com/Schnitzel5/sugoi-modules`, `YomiRepoImporter.candidates()` trong YomiHub chỉ thử `index.min.json` và `index.pb` nên dính `404`. | **URL dùng thẳng hoạt động ngay (HTTP 200, Mangayomi):**<br>- Comic: `https://raw.githubusercontent.com/Schnitzel5/sugoi-modules/main/index.json` (**327** tiện ích)<br>- Anime: `https://raw.githubusercontent.com/Schnitzel5/sugoi-modules/main/anime_index.json` (**62** tiện ích)<br>- Novel: `https://raw.githubusercontent.com/Schnitzel5/sugoi-modules/main/novel_index.json` (**8** tiện ích)<br>*(Hoặc dùng kho gốc cập nhật mới hơn `m2k3a/mangayomi-extensions`.)* |
| `kohiden.xyz` | **TLS lỗi `UNABLE_TO_GET_ISSUER_CERT_LOCALLY`** (Node fetch); **HTTP thật sau khi bỏ qua TLS:** trang HTML **`parklogic.com`** (`200 OK`, `<title>Redirecting...</title>`) hoặc **`socket hang up`** trên `.json` | **2 lớp lỗi:** (1) Chứng chỉ `CN=kohiden.xyz` (`06/10/2026 → 04/01/2027`) ký bởi `Let's Encrypt CN=YE2` → `ISRG Root YE` không có bản ký chéo Root X1/X2 nên lỗi TLS ở client chưa có Root YE. (2) Quan trọng hơn: NS của `kohiden.xyz` đã chuyển sang **`ns1/ns2.ag614.parklogic.com`** (`162.4.84.239`, RDAP `last changed: 2026-08-01`), trang trả `permissions-policy: ch-ua=(self "https://*.parklogic.com")` → **tên miền đã parked/ngừng phục vụ kho Kohi-den**. | Không còn index hoạt động trên `kohiden.xyz`; `github.com/Kohi-den` chỉ còn repo mã nguồn `extensions-source` (README vẫn trỏ `kohiden.xyz`); `miyomi.app` cũng đã gỡ Kohi-den. **Thay thế Aniyomi (HTTP 200):**<br>- `https://raw.githubusercontent.com/yuzono/anime-repo/repo/index.min.json` (**248** nguồn)<br>- `https://raw.githubusercontent.com/salmanbappi/extensions-repo/main/index.min.json` (**99** nguồn)<br>- `https://raw.githubusercontent.com/Secozzi/aniyomi-extensions/refs/heads/repo/index.pb` (**3** nguồn) |

---

### Chi tiết chứng cứ kỹ thuật cho 3 kho lỗi

1. **`MiraiEnoki/anymex_extensions`**
   - `https://github.com/MiraiEnoki/anymex_extensions` → `HTTP 451`.
   - `https://api.github.com/repos/MiraiEnoki/anymex_extensions` → `HTTP 451`: `{"message":"Repository access blocked","block":{"reason":"dmca","created_at":"2025-09-04T17:44:31Z","html_url":"https://github.com/github/dmca/blob/master/2025/09/2025-09-03-crunchyroll-3.md"}}`.
   - `https://raw.githubusercontent.com/MiraiEnoki/anymex_extensions/main/index.json` và `index.min.json` → `HTTP 404` (`404: Not Found`).
   - Tài khoản `MiraiEnoki` hiện còn `MiraiEnoki/repo` (`HTTP 200`), bên trong chỉ có `sources.json` (`2,677` B) trỏ về `yuzono/anime-repo` và `keiyoushi/extensions`.
   - Các repo thay thế đã kiểm `HTTP 200`:
     - `https://raw.githubusercontent.com/m2k3a/mangayomi-extensions/refs/heads/main/index.json` (335), `anime_index.json` (64), `novel_index.json` (9).
     - `https://raw.githubusercontent.com/Mallyd11/mangayomi-anime-extensions/main/anime_index.json` (17), `index.json` (4), `novel_index.json` (4).
     - `https://raw.githubusercontent.com/laidnk/anymex_extensions/main/index.json` (363), `anime_index.json` (79), `novel_index.json` (4) *(và bản tương tự tại `codeaeternum/anymex_extensions`; lưu ý các fork này dừng từ 07–08/2025)*.

2. **`Schnitzel5/sugoi-modules`**
   - `https://api.github.com/repos/Schnitzel5/sugoi-modules` → `HTTP 200`, `fork: true`, `parent: m2k3a/mangayomi-extensions`, `default_branch: "main"`, các nhánh: `["fix/animepahe", "main", "pahe"]`, `pushed_at: "2026-04-08T23:13:35Z"`.
   - Cây tệp gốc nhánh `main` gồm: `index.json`, `anime_index.json`, `novel_index.json`, `repo.json`, `dart/`, `javascript/`, `images/`, `model/`, `source_generator.dart`.
   - Kiểm trực tiếp:
     - `https://raw.githubusercontent.com/Schnitzel5/sugoi-modules/main/index.min.json` → `HTTP 404`
     - `https://raw.githubusercontent.com/Schnitzel5/sugoi-modules/main/modules.json` → `HTTP 404`
     - `https://raw.githubusercontent.com/Schnitzel5/sugoi-modules/main/index.json` → `HTTP 200` (`199,002` B, JSON mảng **327** mục)
     - `https://raw.githubusercontent.com/Schnitzel5/sugoi-modules/main/anime_index.json` → `HTTP 200` (`35,519` B, JSON mảng **62** mục)
     - `https://raw.githubusercontent.com/Schnitzel5/sugoi-modules/main/novel_index.json` → `HTTP 200` (`4,743` B, JSON mảng **8** mục)
     - `https://raw.githubusercontent.com/Schnitzel5/sugoi-modules/main/repo.json` → `HTTP 200` (`{"name":"Mangayomi extensions (m2k3a)","website":"https://github.com/m2k3a/mangayomi-extensions"}`)
   - Nguyên nhân lỗi 404 trên Windows: `YomiRepoImporter.candidates()` (`overlay/lib/yomihub/repos/repo_importer.dart` dòng 52–57) chỉ tạo ứng viên `index.min.json` và `index.pb` cho link `github.com/<owner>/<repo>`, thiếu `index.json`, `anime_index.json`, `novel_index.json`.

3. **`kohiden.xyz`**
   - **DNS:** `A = 162.4.84.239`, `AAAA = ENODATA`, `CNAME = ENODATA`, `NS = [ns1.ag614.parklogic.com, ns2.ag614.parklogic.com]`.
   - **RDAP (`centralnic.com/xyz`):** đăng ký `2025-05-20`, hết hạn `2027-05-20`, `last changed: 2026-08-01T08:11:44.0Z`.
   - **TLS (`tls.connect` cổng 443):** `TLSv1.3` (`TLS_AES_256_GCM_SHA384`), `authorized: false`, `authorizationError: UNABLE_TO_GET_ISSUER_CERT_LOCALLY`.
     - `Cert[0]`: `CN=kohiden.xyz`, `SAN=DNS:kohiden.xyz`, issuer `C=US, O=Let's Encrypt, CN=YE2`, hiệu lực `Oct 6 22:09:13 2026 GMT` → `Jan 4 22:09:12 2027 GMT`.
     - `Cert[1]`: `C=US, O=Let's Encrypt, CN=YE2`, issuer `C=US, O=ISRG, CN=Root YE`, hiệu lực `Sep 3 00:00:00 2025 GMT` → `Sep 2 23:59:59 2028 GMT`.
   - **HTTP (chẩn đoán TLS không xác thực để đọc phản hồi máy chủ):**
     - `https://kohiden.xyz/`, `https://kohiden.xyz/Mihon/`, `https://kohiden.xyz/Kohi-den/extensions`, `https://kohiden.xyz/Kohi-den/extensions/raw/branch/main/index.pb`, `https://git.kohiden.xyz/` → `HTTP 200 text/html` (`~5.6 KB`, `server: openresty`, `permissions-policy: ch-ua=(self "https://*.parklogic.com")`, `<title>Redirecting...</title>`, liên kết `/.IGV0hOcNusVJOgqoD1HuWTk0PssdueKB`).
     - `https://kohiden.xyz/Kohi-den/extensions/raw/branch/main/index.min.json`, `/index.min.json`, `/Mihon/index.min.json`, `/extensions/index.min.json`, `/Aniyomi/index.min.json`, `/repo/index.min.json` → `socket hang up`.
   - **GitHub:** `https://api.github.com/users/Kohi-den/repos` chỉ còn 1 repo `Kohi-den/extensions-source` (mã nguồn; `README.md` vẫn ghi link cũ `kohiden.xyz/Kohi-den/extensions/raw/branch/main/index.min.json`); các thử nghiệm mirror `raw.githubusercontent.com/kohiden/extensions/...` và `kohiden.github.io/extensions/...` đều `HTTP 404`.
   - **Cách xử lý đề xuất:** Ngừng dùng `kohiden.xyz` (gỡ khỏi kho mặc định/gợi ý nếu có, thông báo kho đã ngừng/domain bị park sang `parklogic.com`); chuyển người dùng sang `yuzono/anime-repo`, `salmanbappi/extensions-repo`, `Secozzi/aniyomi-extensions`. (Về phần gốc tin cậy `ISRG Root YE`, YomiHub 0.6.1+ đã có `YomiExtraRoots.install()`, nhưng riêng `kohiden.xyz` không còn dữ liệu kho để tải.)

---

## 6. Ghi chú kỹ thuật đề xuất cho nhóm phát triển (ngoài phạm vi sửa của `@repo_checker`)

1. **`YomiRepoImporter.candidates()` (`repo_importer.dart`):** nên bổ sung `index.json`, `anime_index.json`, `novel_index.json` khi người dùng nhập link `https://github.com/<owner>/<repo>` (giúp các kho dạng Mangayomi/fork như `Schnitzel5/sugoi-modules` không bị `404`).
2. **`YomiRepoDiscovery._miyomi()` (`repo_discovery.dart`):** `miyomi.app` đã chuyển từ Supabase trực tiếp sang `https://miyomi.app/api/extensions` (47 mục), không còn `*.supabase.co` + `eyJ...` trong JS bundle — cần cập nhật bộ quét Miyomi để không trả rỗng.
3. **`FelipeGFA/extensoes` & `vbookext.me`:** cập nhật URL đề xuất của `FelipeGFA` từ `repo/index.min.json` (chỉ còn 2 thông báo giả) sang `repo/index.pb` (1,383 tiện ích); có thể bổ sung quét `https://www.vbookext.me/api/plugin.json` (776 nguồn) cho `vBook`.
4. **Làm sạch URL trong sheet nguồn:** cắt dấu cách thừa ở cuối `https://github.com/Shebyyy/kotatsu-multi-parsers ` và loại bỏ `?fbclid=...` / `#:~:text=...` ở `bio.link`, `vbookext.me`, `tachiyomitips.com`.
