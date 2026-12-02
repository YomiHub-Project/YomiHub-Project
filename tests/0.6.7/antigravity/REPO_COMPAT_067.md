# Báo cáo kiểm tra kho tiện ích & URL Extension Repo – YomiHub 0.6.7 (`REPO_COMPAT_067.md`)

- **Người thực hiện:** `@repo_checker` (Nhiệm vụ D3)
- **Thời điểm kiểm tra:** 26/11/2026 21:27–21:30 (GMT+7)
- **Công cụ kiểm tra:** Node.js `fetch` (`timeout` 20.000–25.000 ms, `User-Agent` Chrome 131), `zlib.gunzipSync` + giải mã wire-format Protobuf (`field 101 -> field 1`), GitHub REST API (`repos`, `git/trees`), và `git grep` trên `overlay/lib`.
- **Nguồn dữ liệu đầu vào:**
  - `audit/audit-0.6.7/input/Project_YomiHub_masked.txt` (14 URL sheet `Extension Repo`, 13 URL sheet `Website Scan - Extension Repo`)
  - Kho mới của dự án: `YomiHub-Project/YomiHub-Extension-Repo` (kiểm tra `repo/index.json`, `repo.json`, `repo/repo.json`, `repo/index.min.json`, `repo/plugin.json`, `repo/aidoku/index*.json`, `repo/plugins.min.json`, `repo/mangayomi/*.json`)
  - Báo cáo đối chiếu: `audit/audit-0.6.6/antigravity/REPO_COMPAT_066.md` (kiểm ngày 25/11/2026)

---

## 1. Tóm tắt tổng quan & So sánh với `REPO_COMPAT_066.md`

| Nhóm kiểm tra | Tổng mục | HTTP 200 | Lỗi / Cảnh báo HTTP | Đọc index trực tiếp | HTML / SPA / Chuyển hướng | Biến động so với `0.6.6` (25/11 → 26/11/2026) |
|---|---:|---:|---:|---:|---:|---|
| Sheet `Extension Repo` | 14 | 13 ổn định + 1 chập chờn (`codekk`) | 1 lần `ERR` timeout/fetch failed (`p.codekk.com` đợt 1; thử lại ra `200 OK`) | 11 (10 JSON + 1 `.pb`; `FelipeGFA/index.min.json` vẫn chỉ có 2 mục giả) | 3 (2 GitHub HTML + 1 codeKK HTML) | **Không có kho nào mới chết hoặc mới sống.** `Keiyoushi` `.pb` tăng nhẹ **`1,707 → 1,708`** (+1). `p.codekk.com` phát hiện lỗi rớt mạng ở lần thử đầu (`10,669 ms`), các lần sau `200 OK`. |
| Kho mới `YomiHub-Project/YomiHub-Extension-Repo` | 9 endpoint chính | 8 (`200 OK`) | 1 (`404` tại `main/repo.json` gốc) | 8 (`repo/index.json`, `repo/repo.json`, `repo/index.min.json`, `repo/plugin.json`, `repo/aidoku/index*.json`, `repo/plugins.min.json`, `repo/mangayomi/*.json`) | — | Kho đã đổi tên trên GitHub từ `Kiritokmn---Extension-Repo` → `YomiHub-Extension-Repo`, nâng metadata lên **v0.1.0**, bổ sung `repo/aidoku/` (152 nguồn) và `repo/plugins.min.json` (115 nguồn). `repo/index.json` giữ **201** nguồn và trỏ nội bộ về `YomiHub-Extension-Repo`. **Lưu ý:** `main/repo.json` ở gốc trả `404` (tệp thật nằm tại `main/repo/repo.json` `200 OK`). |
| Sheet `Website Scan - Extension Repo` | 13 | 12 | 1 (`403` Cloudflare `bio.link`) | 0 (trang web / API quét nguồn) | 12 trang `200 OK` + 1 `403` (`bio.link`) | **Không có trang nào mới chết hoặc mới sống.** `vbookext.me/api/plugin.json` tăng **`780 → 782`** (+2). `salmanbappi/extensions-repo` trên EverythingMoe đo thực tế **`100`** gói (ghi chú trong app còn ghi `97`). |
| Mã nguồn app (`overlay/lib`) | — | — | **Chưa migrate** | — | — | **`git grep -n "YomiHub-Extension-Repo" overlay` = 0 kết quả.** Toàn bộ `BuiltinExtensions`, `migrateUrl()`, `yomiGithubProjects` vẫn trỏ tên cũ `Kiritokmn---Extension-Repo` / `kiritokmn1403`. |

---

## 2. Chi tiết 14 URL sheet `Extension Repo`

| # | URL | HTTP / Dung lượng / Độ trễ | Định dạng thực tế | Số tiện ích đo thật | Loại hệ | So sánh với `REPO_COMPAT_066.md` & Ghi chú |
|---:|---|---|---|---:|---|---|
| 1 | `https://aidoku-community.github.io/sources/index.min.json` | `200 OK` (`45,685` B, `495 ms`) | JSON đối tượng (`{ name, sources }`) | **187** | Aidoku (`.aix`) | Không đổi (`187` → `187`). |
| 2 | `https://raw.githubusercontent.com/Kareadita/tach-extension/repo/index.min.json` | `200 OK` (`407` B, `162 ms`) | JSON mảng (`sources` lồng) | **1 gói** (`3` nguồn con) | Mihon / Aniyomi (Kavita) | Không đổi (`1` gói / `3` nguồn). |
| 3 | `https://raw.githubusercontent.com/IReaderorg/IReader-extensions/repov2/index.min.json` | `200 OK` (`37,866` B, `57 ms`) | JSON mảng | **153** | IReader | Không đổi (`153` → `153`). |
| 4 | `https://raw.githubusercontent.com/m2k3a/mangayomi-extensions/refs/heads/main/index.json` | `200 OK` (`203,424` B, `58 ms`) | JSON mảng (`itemType: 0`) | **335** | Mangayomi (Comic) | Không đổi (`335` → `335`). |
| 5 | `https://raw.githubusercontent.com/m2k3a/mangayomi-extensions/refs/heads/main/anime_index.json` | `200 OK` (`36,697` B, `341 ms`) | JSON mảng (`itemType: 1`) | **64** | Mangayomi (Film & Movie) | Không đổi (`64` → `64`). |
| 6 | `https://raw.githubusercontent.com/m2k3a/mangayomi-extensions/refs/heads/main/novel_index.json` | `200 OK` (`5,264` B, `68 ms`) | JSON mảng (`itemType: 2`) | **9** | Mangayomi (Novel) | Không đổi (`9` → `9`). |
| 7 | `https://raw.githubusercontent.com/LNReader/lnreader-plugins/plugins/v3.0.0/.dist/plugins.min.json` | `200 OK` (`140,582` B, `63 ms`) | JSON mảng | **373** | LNReader (Novel) | Không đổi (`373` → `373`). |
| 8 | `https://raw.githubusercontent.com/yuzono/anime-repo/repo/index.min.json` | `200 OK` (`78,810` B, `62 ms`) | JSON mảng (`sources` lồng) | **248 gói** (`302` nguồn con) | Mihon / Aniyomi (Anime) | Không đổi (`248` gói / `302` nguồn). |
| 9 | `https://raw.githubusercontent.com/gato404/kegareta-sauces/main/index.json` | `200 OK` (`161,698` B, `319 ms`) | JSON mảng (`itemType: 0`) | **272** | Mangayomi (Comic) | Không đổi (`272` → `272`). |
| 10 | `https://raw.githubusercontent.com/FelipeGFA/extensoes/repo/index.min.json` | `200 OK` (`786` B, `271 ms`) | JSON mảng (placeholder) | **2 (giả)** | Mihon / Aniyomi | Vẫn là 2 mục thông báo giả (`"App Desatualizado"`, `"Atualize para o Mihon 0.20.1+"`). Bản `.pb` cùng nhánh (`.../repo/index.pb`) đo được `200 OK` (`107,292` B nén / `696,214` B giải nén, `253 ms`) với **1,383** tiện ích thật (không đổi so với `0.6.6`: `1,383`). |
| 11 | `https://raw.githubusercontent.com/keiyoushi/extensions/repo/index.pb` | `200 OK` (`126,778` B nén / `855,663` B giải nén, `146 ms` / `561 ms`) | Protobuf `.pb` (gzip) | **1,708** | Mihon / Aniyomi (Comic) | **Tăng +1 mục** so với `0.6.6` (`1,707 → 1,708`, dung lượng nén `126,557 → 126,778` B; `field 101 -> field 1 = 1708`). |
| 12 | `https://github.com/Shebyyy/kotatsu-multi-parsers` | `200 OK` (`200,187` B, `973 ms`) | HTML (GitHub repo) | **0** tại HTML gốc (**5,984** trong 7 tệp `/index/*.json`) | Kotatsu | Không đổi (`5,984` parser: `glitch-228.json`: 1,246; `Kotatsu-Redo.json`: 1,217; `TamerAli-0.json`: 1,162; `Gekkoushi.json`: 1,160; `YakaTeam.json`: 1,160; `hany18h.json`: 39; `skepsun.json`: 0). |
| 13 | `https://github.com/IReaderorg/IReader-extensions` | `200 OK` (`378,221` B, `748 ms`) | HTML (GitHub repo) | **0** tại HTML gốc (**153** ở nhánh `repov2`) | IReader | Không đổi. App dò `repov2/index.min.json` (trùng mục #3). |
| 14 | `https://p.codekk.com/detail/Android/IReaderorg/IReader-extensions` | Lần 1: `ERR` (`TypeError: fetch failed`, `10,669 ms`); các lần thử lại: `200 OK` (`22,224` B, `156–1,586 ms`) | HTML (trang gương mô tả) | **0** | IReader (tham chiếu) | **Chập chờn kết nối:** ở `0.6.6` đo `200 OK` (`1,764 ms`), lần kiểm `0.6.7` rớt lần gọi đầu (`10,669 ms`) trước khi trả `200 OK` ở các lần thử sau. |

---

## 3. Kiểm tra kho mới `YomiHub-Project/YomiHub-Extension-Repo`

### 3.1. Trạng thái chuyển đổi trên GitHub
- `GET https://api.github.com/repos/YomiHub-Project/YomiHub-Extension-Repo` → `200 OK`, `full_name: "YomiHub-Project/YomiHub-Extension-Repo"`, `default_branch: "main"`, `pushed_at: "2026-11-26T10:43:50Z"`, cây repo gồm `4,716` đối tượng.
- `GET https://api.github.com/repos/YomiHub-Project/Kiritokmn---Extension-Repo` → `200 OK`, GitHub tự động chuyển hướng sang `full_name: "YomiHub-Project/YomiHub-Extension-Repo"`.
- Các địa chỉ raw cũ `https://raw.githubusercontent.com/YomiHub-Project/Kiritokmn---Extension-Repo/main/repo/index.json` (`200 OK`, `138,788` B, `365 ms`) và `https://raw.githubusercontent.com/kiritokmn1403/Kiritokmn---Extension-Repo/main/repo/index.json` (`200 OK`, `138,788` B, `326 ms`) hiện **vẫn còn sống** nhờ cơ chế redirect của GitHub, nhưng tên chính thức hiện nay là `YomiHub-Project/YomiHub-Extension-Repo`.

### 3.2. Chi tiết các tệp index & `repo.json` của kho mới

| Endpoint (`raw.githubusercontent.com/YomiHub-Project/YomiHub-Extension-Repo/main/...`) | HTTP / Dung lượng / Độ trễ | Định dạng thực tế | Số tiện ích | Chi tiết & Đối chiếu `0.6.6` |
|---|---|---|---:|---|
| `repo/index.json` | `200 OK` (`138,788` B, `446 ms`) | JSON mảng **Mangayomi JS** (`Source.toJson`, `sourceCodeLanguage: 1`, `appMinVerReq: "0.5.0"`, `notes: "YomiHub Extension Repo 0.1.0"`) | **201** | Phân bổ `itemType`: `0` (Comic) = **38**, `1` (Film & Movie) = **47**, `2` (Novel) = **116**. `0` mục `sourceCodeUrl` rỗng, `201/201` ID duy nhất, `201/201` đã trỏ URL về `YomiHub-Extension-Repo` (`0` mục còn `Kiritokmn---Extension-Repo` hay `kiritokmn1403`). So với `0.6.6`: giữ nguyên **201** nguồn, dung lượng giảm nhẹ `140,803 → 138,788` B do đổi tên đường dẫn nội bộ. |
| `repo.json` *(tại gốc nhánh `main`)* | **`404 Not Found`** (`14` B, `446 ms`) | — | — | **Không tồn tại `repo.json` ở gốc.** Tệp `repo.json` đặt trong thư mục `repo/`. |
| `repo/repo.json` | `200 OK` (`250` B, `416 ms`) | JSON đối tượng (`{ meta }`) | — | Nội dung: `name: "YomiHub Extension Repo"`, `shortName: "YomiHubExt"`, `website: "https://github.com/YomiHub-Project/YomiHub-Extension-Repo"`, có `signingKeyFingerprint`. Khi app đọc `repo/index.json`, `ExtensionStoreService.fetchStore` (`overlay/lib/services/extension_store_service.dart:181-190`) tách `baseUrl = .../repo` và gọi `$baseUrl/repo.json` nên **khớp `repo/repo.json` (`200 OK`)**. Tuy nhiên nếu người dùng dán URL gốc `.../YomiHub-Extension-Repo/main`, `getRepoInfos` (`browse_state_provider.dart:244`) thử `$normalized/repo.json` sẽ bị `404` vì không tự thử `$normalized/repo/index.json`. |
| `repo/index.min.json` | `200 OK` (`64,307` B, `410 ms`) | JSON mảng **Mihon / Aniyomi APK** | **196 gói** | Phân bổ `pkg`: `44` `animeextension`, `37` `extension`, `115` `novelextension` (không đổi so với `0.6.6`: `196`). Tên tệp APK đã đổi theo chuẩn package: kiểm `HEAD repo/apk/eu.kanade.tachiyomi.animeextension.vi.kirianime47-v14.3009.apk` → **`200 OK`** (`553,740` B), trong khi tên cũ `tachiyomi-vi.kirianime47-v14.2007.apk` trả **`404`**. |
| `repo/plugin.json` | `200 OK` (`98,453` B, `457 ms`) | JSON đối tượng **vBook** (`{ metadata, data }`) | **196** | `metadata`: `{"author":"Kiritokmn","description":"YomiHub Extension Repo v0.1.0"}` (`0.6.6` là `v0.0.9`). Đường dẫn nguồn đã trỏ `YomiHub-Extension-Repo`; kiểm `HEAD repo/vbook/07br.zip` → **`200 OK`** (`7,310` B). |
| `repo/aidoku/index.min.json` & `repo/aidoku/index.json` | `200 OK` (`44,936` B `549 ms` / `56,193` B `447 ms`) | JSON đối tượng **Aidoku** (`{ name, sources }`) | **152** | **Mới bổ sung** so với `0.6.6` (`name: "YomiHub Extension Repo"`, nguồn `.aix` tại `repo/aidoku/sources/`). |
| `repo/plugins.min.json` | `200 OK` (`41,701` B, `407 ms`) | JSON mảng **LNReader** | **115** | **Mới bổ sung** so với `0.6.6` (nguồn JS tại `repo/lnreader/*.js`, đã trỏ `YomiHub-Extension-Repo`). |
| `repo/mangayomi/{anime,manga,novel}.json` | `200 OK` (`32,665` / `26,243` / `79,938` B) | JSON mảng **Mangayomi JS** tách theo loại | **47 / 38 / 116** | Tổng `47 + 38 + 116 = 201`, khớp `repo/index.json`, toàn bộ trỏ `YomiHub-Extension-Repo`. |
| `Output/{index.json, index.min.json, plugin.json, plugins.min.json}` | `200 OK` (`137,825` / `63,375` / `96,456` / `41,701` B) | Bản xuất tương ứng trong `Output/` | **201 / 196 / 196 / 115** | Tồn tại bản sao thư mục `Output/` ở gốc repo, đều trả `200 OK`. |

---

## 4. Chi tiết 13 URL sheet `Website Scan - Extension Repo`

| # | Nhãn | URL trong sheet | HTTP / Dung lượng / Độ trễ | Định dạng | Kết quả quét thực tế | So sánh `0.6.6` & Ghi chú |
|---:|---|---|---|---|---|---|
| 1 | Wotaku | `https://wotaku.wiki/` | `200 OK` (`31,478` B, `517 ms`) | HTML | `0` link tại `/`; 4 trang con đều `200 OK`: `/guides/ext/mihon` (**6** link), `/aniyomi` (**2** link), `/mangayomi` (**19** link khớp mẫu), `/lnreader` (**1** link). | Không đổi (`6 / 2 / 19 / 1`). |
| 2 | Miyomi | `https://miyomi.app/` | `200 OK` (`4,352` B, `389 ms`) | HTML (Vite SPA) | `0` link trong HTML tĩnh; API `https://miyomi.app/api/extensions` trả `200 OK` (`86,771` B, `347 ms`) với **47** mục. | Không đổi (`47` mục). Lỗi cũ trong `overlay/lib/yomihub/repos/repo_discovery.dart:232-259` vẫn dò `supabase.co` thay vì gọi `/api/extensions`. |
| 3 | Tachiyomi & Mihon community | `https://bio.link/iitachiyomi?fbclid=...` | **`403 Forbidden`** (`6,274` B, `388 ms`) | HTML (Cloudflare `"Just a moment..."`) | `0` link (bị Cloudflare chặn bot). | Không đổi (`403`). Bỏ `?fbclid=...` (`https://bio.link/iitachiyomi`) vẫn `403` (`5,720` B, `201 ms`). |
| 4 | MIYOMI | `https://mikkiio.github.io/repos/` | `200 OK` (`4,055` B, `260 ms`) | HTML (`"Miyomi has moved"`) | `0` link trực tiếp. | Không đổi; trang chuyển hướng sang `miyomi.app` (trùng mục #2). |
| 5 | Tachiyomi | `https://tachiyomitips.com/tachiyomi-extension-repo/#:~:text=...` | `200 OK` (`250,955` B, `1,567 ms`, `finalUrl` bỏ fragment) | HTML | Phát hiện **8** lần khớp mẫu index (**2** URL duy nhất: `github.com/keiyoushi/extensions/raw/repo/index.pb` và `raw.githubusercontent.com/keiyoushi/extensions/repo/index.min.json`). | Không đổi. Dung lượng HTML tăng nhẹ `248,978 → 250,955` B. |
| 6 | Tachiyomi Extensions | `https://observeroftime.frama.io/tachiyomi-extensions/` | `200 OK` (`39,084` B, `1,669 ms`) | HTML | Có link `tachiyomi://add-repo` và link trực tiếp `.../index.min.json` (`200 OK`, `15,504` B, `1,230 ms`, **14** tiện ích). | Không đổi (`14` tiện ích). |
| 7 | EverythingMoe | `https://everythingmoe.com/post/aniyomirepo.html` | `200 OK` (`6,841` B, `511 ms`) | HTML | 2 link raw (`yuzono/anime-repo` **248** gói; `salmanbappi/extensions-repo` `200 OK`, `30,556` B, **100** gói) + 4 repo GitHub (`yuzono`, `salmanbappi`, `Secozzi` `200 OK` **1** gói, `Claudemirovsky/cursedyomi-extensions`). | `salmanbappi` đo thực tế được **100** gói (ghi chú ở `extensions_repo_screen.dart:92` vẫn ghi `97 nguồn`). |
| 8 | Mihon & Aniyomi Extensions | `https://x.noz.one/` | `200 OK` (`13,932` B, `585 ms`) | HTML (Astro props) | **4** gương `.pb`: `/keiyoushi/index.pb`, `/yuzono/cursed/index.pb`, `/secozzi/index.pb`, `/yuzono/anime/index.pb`. | Không đổi. |
| 9 | Kotatsu Multi Parsers | `https://github.com/Shebyyy/kotatsu-multi-parsers ` *(có dấu cách cuối)* | `200 OK` sau `.trim()` (`200,187` B, `903 ms`) | HTML (GitHub repo) | `0` tại HTML gốc; `/index/*.json` có **5,984** parser. | Không đổi. Cần `.trim()` dấu cách thừa ở URL đầu vào. |
| 10 | LNReader | `https://www.lnreader.app/plugins` | `200 OK` (`77,416` B, `289 ms`) | HTML | **1** link trực tiếp `plugins.min.json` (**373** plugins). | Không đổi (`373`). |
| 11 | IReader Extension | `https://github.com/IReaderorg/IReader-extensions` | `200 OK` (`378,221` B, `925 ms`) | HTML (GitHub repo) | `0` tại HTML gốc; nhánh `repov2/index.min.json` có **153** plugins. | Không đổi (`153`). |
| 12 | vBook | `https://www.vbookext.me/sources?fbclid=...` | `200 OK` (`23,476` B, `387 ms`) | HTML (SPA CSR) | `0` trong HTML tĩnh; API `https://www.vbookext.me/api/plugin.json` trả `200 OK` (`299,615` B, `87 ms`) với **782** nguồn; `/api/registry/market?limit=100&sort=updated&order=desc` trả `200 OK` (`666,688` B, `137 ms`, **100** mục). | API `/api/plugin.json` tăng **+2** nguồn (`780 → 782`). `repo_discovery.dart:74` vẫn quét HTML tĩnh của `/sources` nên không lấy được danh sách từ `/api/plugin.json`. |
| 13 | codeKK | `https://p.codekk.com/detail/Android/IReaderorg/IReader-extensions` | `200 OK` (`22,224` B, `967 ms` ở lượt quét web) | HTML | `0` index trực tiếp; trỏ về GitHub `IReaderorg/IReader-extensions`. | Không đổi nội dung, nhưng kết nối từ Việt Nam có lúc rớt timeout (`ERR` như ở Mục 2 #14). |

---

## 5. Kiểm tra mã nguồn `overlay/lib` (`git grep` Extension-Repo & Kiritokmn)

Chạy `git grep -n "YomiHub-Extension-Repo" overlay` → **0 kết quả** (toàn bộ ứng dụng **chưa** trỏ sang kho mới `YomiHub-Project/YomiHub-Extension-Repo`).

Kết quả `git grep -n "Extension-Repo" overlay/lib` và `git grep -ni "kiritokmn" overlay/lib` theo từng `tệp:dòng`:

### 5.1. URL mặc định, tên hiển thị và logic migration kho
- `overlay/lib/yomihub/extensions/builtin_extensions.dart:43` — Docstring cũ: `/// Since 0.5.3 their code lives in the Kiritokmn Extension Repo.`
- `overlay/lib/yomihub/extensions/builtin_extensions.dart:386` — Comment cũ: `// code moved to github.com/kiritokmn1403/Kiritokmn---Extension-Repo`
- `overlay/lib/yomihub/extensions/builtin_extensions.dart:393` — `repoName = 'Kiritokmn Extension Repo'` (**chưa đổi** sang `'YomiHub Extension Repo'` theo `repo/repo.json` mới).
- `overlay/lib/yomihub/extensions/builtin_extensions.dart:398` — `repoBase = 'https://raw.githubusercontent.com/YomiHub-Project/Kiritokmn---Extension-Repo/main'` (**vẫn trỏ kho cũ**, chưa đổi thành `YomiHub-Extension-Repo`).
- `overlay/lib/yomihub/extensions/builtin_extensions.dart:400` — `legacyRepoBase = 'https://raw.githubusercontent.com/kiritokmn1403/Kiritokmn---Extension-Repo/main'`.
- `overlay/lib/yomihub/extensions/builtin_extensions.dart:401` — `repoJson = '$repoBase/repo/index.json'` (kế thừa URL kho cũ từ dòng 398).
- `overlay/lib/yomihub/extensions/builtin_extensions.dart:403` — `repoWebsite = 'https://github.com/YomiHub-Project/Kiritokmn---Extension-Repo'` (**vẫn trỏ kho cũ**, chưa đổi thành `YomiHub-Extension-Repo`).
- `overlay/lib/yomihub/extensions/builtin_extensions.dart:409` — `_legacyOwner` chỉ bắt `kiritokmn1403/Kiritokmn---Extension-Repo`, **chưa bắt `YomiHub-Project/Kiritokmn---Extension-Repo`** để tự nâng cấp URL cho người dùng bản `0.6.5–0.6.6`.
- `overlay/lib/yomihub/extensions/builtin_extensions.dart:413` — `_perTypeIndex` chỉ khớp `/Kiritokmn---Extension-Repo/main/repo/mangayomi/(anime|manga|novel)(_index)?\.json$` (thiếu trường hợp đã đổi tên thành `/YomiHub-Extension-Repo/...`).
- `overlay/lib/yomihub/extensions/builtin_extensions.dart:424` — `migrateUrl()` ghi đè về `'${m[1]}/YomiHub-Project/Kiritokmn---Extension-Repo'` thay vì `YomiHub-Project/YomiHub-Extension-Repo`.
- `overlay/lib/yomihub/extensions/builtin_extensions.dart:477-514` (`_migrate065`) — Đánh cờ Hive `repo_migrated_065` đã chạy ở `0.6.5–0.6.6`, nên sang `0.6.7` cần cờ migration mới (hoặc nâng cấp theo URL đích `YomiHub-Extension-Repo`) mới chuyển tiếp được các máy đã chạy `_migrate065`.
- `overlay/lib/yomihub/extensions/builtin_extensions.dart:524, 554` — Chuỗi log lỗi vẫn ghi tên `Kiritokmn`.
- `overlay/lib/main.dart:230` — Comment cũ về `BuiltinExtensions.install()` (`Kiritokmn Extension Repo`).
- `overlay/lib/yomihub/extensions/ext_errors.dart:75` — Comment nhắc `Kiritokmn repo`.

### 5.2. Các điểm gọi `migrateUrl()` và gợi ý kho trong app
- `overlay/lib/modules/more/settings/browse/providers/browse_state_provider.dart:228-230` — Gọi `BuiltinExtensions.migrateUrl(jsonUrl.trim())` khi lấy thông tin kho; vì `migrateUrl` chưa đổi sang `YomiHub-Extension-Repo` nên vẫn giữ URL cũ. Ngoài ra `:242-247` khi URL không kết thúc bằng `.json`/`.pb` chỉ thử `index.min.json`, `repo.json`, `index.json`, `index_v2.json` — không thử `repo/index.json`.
- `overlay/lib/yomihub/repos/repo_importer.dart:40, 60, 68` — `splitInput()` và `candidates()` đều dùng `BuiltinExtensions.migrateUrl(...)`; `:92` cũng chưa có `$u/repo/index.json`.
- `overlay/lib/yomihub/backup/yomi_backup_extras.dart:154-169` — Khôi phục danh sách kho từ bản sao lưu qua `BuiltinExtensions.migrateUrl(...)`, hiện vẫn chuẩn hóa về `Kiritokmn---Extension-Repo`.
- `overlay/lib/yomihub/repos/extensions_repo_screen.dart:33-126` (`yomiSuggestedRepos`) — Chứa 18 kho gợi ý cộng đồng (trong đó `Salmanbappi` ở `:90-92` ghi chú `97 nguồn` nhưng thực tế đo được `100`). Không liệt kê kho mặc định của YomiHub vì kho này được `BuiltinExtensions.install()` tự động cài ở `:529-533`.

### 5.3. Các tham chiếu `kiritokmn1403` khác trong `overlay/lib`
- `overlay/lib/yomihub/about/github_projects.dart:25` — Mục `YomiHub – mã nguồn và bản phát hành (0.5.2)` vẫn trỏ `'https://github.com/kiritokmn1403/YomiHub-Project'` (chưa cập nhật sang `YomiHub-Project/YomiHub-Project` và chưa có mục `YomiHub-Extension-Repo`).
- `overlay/lib/yomihub/about/github_projects.dart:138`, `overlay/lib/yomihub/apk/axml_decoder.dart:8`, `overlay/lib/yomihub/apk/dex_reader.dart:45` — Tham chiếu repo công cụ cá nhân `'https://github.com/kiritokmn1403/Decode-Extract'`.
- `overlay/lib/yomihub/update/multi_source_update.dart:18, 24, 58` — Giữ `legacyGithubRepo = 'kiritokmn1403/YomiHub-Project'` làm nguồn kiểm tra cập nhật phụ (đúng theo sheet `Website Update Apps`).

---

## 6. Kết luận & Khuyến nghị cho bản 0.6.7 (Phần A)

1. **Cập nhật `overlay/lib/yomihub/extensions/builtin_extensions.dart` sang kho mới:**
   - Đổi `repoName` (`:393`) thành `'YomiHub Extension Repo'` (khớp `repo/repo.json`).
   - Đổi `repoBase` (`:398`) và `repoWebsite` (`:403`) sang `YomiHub-Project/YomiHub-Extension-Repo`.
   - Mở rộng `_legacyOwner` (`:409`) và `_perTypeIndex` (`:413`) để bắt cả `kiritokmn1403/Kiritokmn---Extension-Repo` **và** `YomiHub-Project/Kiritokmn---Extension-Repo` → viết lại thành `YomiHub-Project/YomiHub-Extension-Repo`, đồng thời thêm bước migration mới (cờ mới ngoài `repo_migrated_065`) để cập nhật lại danh sách kho và `sourceCodeUrl` cho người dùng đã nâng cấp lên `0.6.5`/`0.6.6`.
   - Đồng thời chú ý yêu cầu sheet `YomiHub Update` dòng 103: không đưa thông tin cập nhật liên quan đến tên cũ `Kiritokmn Extension Repo` ra giao diện/tài liệu công khai.
2. **Bổ sung dò `repo/index.json` khi nhập URL gốc:** Ở `browse_state_provider.dart:242-247` và `repo_importer.dart:92`, nên thêm `$normalized/repo/index.json` vì kho YomiHub không có `repo.json` ở gốc (`404`) mà đặt `index.json` và `repo.json` trong `repo/`.
3. **Nên cập nhật `github_projects.dart:25` và ghi chú `extensions_repo_screen.dart:92`:** Cập nhật link `YomiHub-Project/YomiHub-Project` + `YomiHub-Extension-Repo` trong `github_projects.dart`, và chỉnh ghi chú `Salmanbappi` (`97` → `100` nguồn).
4. **Hạ tầng quét web (`repo_discovery.dart`):** Nếu muốn quét đầy đủ `miyomi.app` (47 nguồn) và `vbookext.me` (782 nguồn), cần gọi thẳng `/api/extensions` và `/api/plugin.json` thay vì dò `supabase.co` và HTML tĩnh. `bio.link/iitachiyomi` vẫn bị Cloudflare chặn `403`.
