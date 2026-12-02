# Báo cáo kiểm tra kho tiện ích & tương thích – YomiHub 0.6.6 (`REPO_COMPAT_066.md`)

- **Người thực hiện:** `@repo-checker` (Nhiệm vụ D1)
- **Thời điểm kiểm tra:** 25/11/2026 21:29–21:34 (GMT+7) / `2026-11-25T14:29:33Z`
- **Công cụ kiểm tra:** Node.js `fetch` (timeout `20.000 ms`, User-Agent Chrome 131), giải nén gzip + giải mã wire-format Protobuf (`field 101`), GitHub REST Tree/Contents API và đối chiếu mã nguồn phân tích kho tại `overlay/lib/`.
- **Nguồn dữ liệu đầu vào:**
  - `D:\A.I Project\A.I Project - YomiHub Project\YomiHub-Project\audit\audit-0.6.6\input\Project_YomiHub_masked.txt` (14 URL sheet `Extension Repo`, 13 trang sheet `Website Scan - Extension Repo`)
  - Kho riêng dự án: `YomiHub-Project/Kiritokmn---Extension-Repo` (`repo/index.min.json`, `repo/index.json`, `repo/plugin.json`)
  - Báo cáo đối chiếu: `D:\A.I Project\A.I Project - YomiHub Project\YomiHub-Project\audit\audit-0.6.4\antigravity\REPO_COMPAT_064.md` (kiểm ngày 21/11/2026)

---

## 1. Tóm tắt tổng quan & So sánh với 0.6.4

| Nhóm kiểm tra | Tổng mục | HTTP 200 | Lỗi HTTP | Đọc index trực tiếp | HTML / SPA / Chuyển hướng | Biến động so với 0.6.4 (21/11 → 25/11/2026) |
|---|---:|---:|---:|---:|---:|---|
| Sheet `Extension Repo` | 14 | 14 | 0 | 11 (10 JSON + 1 `.pb`; lưu ý `FelipeGFA/index.min.json` vẫn chỉ có 2 mục giả) | 3 (2 GitHub HTML + 1 codeKK HTML) | **Không có kho nào mới chết hoặc mới sống.** Số lượng mục thay đổi nhẹ ở Aidoku (`180→187`), IReader (`147→153`), Keiyoushi (`1,711→1,707`). |
| Sheet `Website Scan - Extension Repo` | 13 | 12 | 1 (`403` Cloudflare) | 0 (trang web/API quét nguồn) | 12 trang `200 OK` + 1 `403` (`bio.link`) | **Không có trang nào mới chết/sống.** API `vbookext.me/api/plugin.json` tăng nhẹ (`776→780` nguồn). `bio.link/iitachiyomi` vẫn `403` Cloudflare. |
| Kho riêng `Kiritokmn---Extension-Repo` | 3 URL chính (+3 per-type) | 3 (+3) | 0 | 3 (`index.min.json`, `index.json`, `plugin.json`) | — | **Cả 3 URL đều `200 OK` và đầy đủ tiện ích** (`196` / `201` / `196`), không rỗng trên máy chủ. Xem phân tích nguyên nhân log `"0 tiện ích"` ở Mục 4. |

---

## 2. Chi tiết 14 URL sheet `Extension Repo`

| # | URL | HTTP / Dung lượng / Độ trễ | Định dạng thực tế | Số tiện ích | Loại hệ | Ghi chú & Đối chiếu 0.6.4 |
|---:|---|---|---|---|---|---|
| 1 | `https://aidoku-community.github.io/sources/index.min.json` | `200 OK` (`45,685` B, `412 ms`) | JSON đối tượng (`{ name, sources }`) | **187** | Aidoku (`.aix`) | Đạt. Tăng **+7** mục so với 0.6.4 (`180`). |
| 2 | `https://raw.githubusercontent.com/Kareadita/tach-extension/repo/index.min.json` | `200 OK` (`407` B, `170 ms`) | JSON mảng | **1 gói** (`3` nguồn con) | Mihon / Aniyomi (Kavita) | Đạt. Gói `Tachiyomi: Kavita` gồm 3 nguồn `Kavita`. Không đổi so với 0.6.4. |
| 3 | `https://raw.githubusercontent.com/IReaderorg/IReader-extensions/repov2/index.min.json` | `200 OK` (`37,866` B, `467 ms`) | JSON mảng | **153** | IReader | Đạt. Tăng **+6** mục so với 0.6.4 (`147`). |
| 4 | `https://raw.githubusercontent.com/m2k3a/mangayomi-extensions/refs/heads/main/index.json` | `200 OK` (`203,424` B, `496 ms`) | JSON mảng | **335** | Mangayomi (Comic) | Đạt. Không đổi so với 0.6.4 (`335`). |
| 5 | `https://raw.githubusercontent.com/m2k3a/mangayomi-extensions/refs/heads/main/anime_index.json` | `200 OK` (`36,697` B, `895 ms`) | JSON mảng | **64** | Mangayomi (Film & Movie) | Đạt. Không đổi so với 0.6.4 (`64`). |
| 6 | `https://raw.githubusercontent.com/m2k3a/mangayomi-extensions/refs/heads/main/novel_index.json` | `200 OK` (`5,264` B, `430 ms`) | JSON mảng | **9** | Mangayomi (Novel) | Đạt. Không đổi so với 0.6.4 (`9`). |
| 7 | `https://raw.githubusercontent.com/LNReader/lnreader-plugins/plugins/v3.0.0/.dist/plugins.min.json` | `200 OK` (`140,582` B, `73 ms`) | JSON mảng | **373** | LNReader (Novel) | Đạt. Không đổi so với 0.6.4 (`373`). |
| 8 | `https://raw.githubusercontent.com/yuzono/anime-repo/repo/index.min.json` | `200 OK` (`78,810` B, `88 ms`) | JSON mảng | **248 gói** (`302` nguồn con) | Mihon / Aniyomi (Anime) | Đạt. Không đổi so với 0.6.4 (`248` gói). |
| 9 | `https://raw.githubusercontent.com/gato404/kegareta-sauces/main/index.json` | `200 OK` (`161,698` B, `79 ms`) | JSON mảng | **272** | Mangayomi (Comic) | Đạt. Không đổi so với 0.6.4 (`272`). |
| 10 | `https://raw.githubusercontent.com/FelipeGFA/extensoes/repo/index.min.json` | `200 OK` (`786` B, `313 ms`) | JSON mảng (placeholder) | **2 (giả)** | Mihon / Aniyomi | **Cảnh báo (giống 0.6.4):** vẫn chỉ chứa 2 mục thông báo giả (`"App Desatualizado"`, `"Atualize para o Mihon 0.20.1+"`). Bản `.pb` cùng nhánh (`.../repo/index.pb`) trả `200 OK` (`107,292` B nén / `696,214` B giải nén, `182 ms`) với **1,383** tiện ích thật. |
| 11 | `https://raw.githubusercontent.com/keiyoushi/extensions/repo/index.pb` | `200 OK` (`126,557` B nén / `855,231` B giải nén, `168 ms`) | Protobuf `.pb` (gzip) | **1,707** | Mihon / Aniyomi (Comic) | Đạt (`field 101 -> field 1 = 1707`). Giảm **-4** mục so với 0.6.4 (`1,711`). |
| 12 | `https://github.com/Shebyyy/kotatsu-multi-parsers` | `200 OK` (`199,981` B, `853 ms`) | HTML (GitHub repo) | **0** tại HTML gốc (**5,984** trong `/index/*.json`) | Kotatsu | Không phải file index trực tiếp; YomiHub định tuyến qua `KotatsuBridge`. 7 tệp `/index/*.json` (`200 OK`): `glitch-228.json` (1,246), `Kotatsu-Redo.json` (1,217), `TamerAli-0.json` (1,162), `Gekkoushi.json` (1,160), `YakaTeam.json` (1,160), `hany18h.json` (39), `skepsun.json` (0). |
| 13 | `https://github.com/IReaderorg/IReader-extensions` | `200 OK` (`377,905` B, `722 ms`) | HTML (GitHub repo) | **0** tại HTML gốc (**153** ở nhánh `repov2`) | IReader | Không phải URL index trực tiếp; `YomiRepoImporter` thử dò `repov2/index.min.json` (trùng mục #3). |
| 14 | `https://p.codekk.com/detail/Android/IReaderorg/IReader-extensions` | `200 OK` (`22,224` B, `1,764 ms`) | HTML (trang gương mô tả) | **0** | IReader (tham chiếu) | Không phải URL index; là trang mô tả dẫn về GitHub `IReaderorg/IReader-extensions`. |

---

## 3. Chi tiết 13 trang sheet `Website Scan - Extension Repo`

| # | Nhãn | URL | HTTP / Dung lượng / Độ trễ | Định dạng | Kết quả quét thực tế | Đối chiếu 0.6.4 & Ghi chú |
|---:|---|---|---|---|---|---|
| 1 | Wotaku | `https://wotaku.wiki/` | `200 OK` (`31,478` B, `456 ms`) | HTML | `0` link ở `/`; các trang con `/guides/ext/{mihon,aniyomi,mangayomi,lnreader}` đều `200 OK` (lần lượt **6**, **2**, **19**, **1** link khớp mẫu index trong HTML). | Sống bình thường. |
| 2 | Miyomi | `https://miyomi.app/` | `200 OK` (`4,352` B, `380 ms`) | HTML (Vite SPA) | `0` link trong HTML tĩnh; API `https://miyomi.app/api/extensions` trả `200 OK` (`86,771` B, `281 ms`) với **47** mục. | Không đổi (`47` mục). HTML có script passive `/cdn-cgi/challenge-platform/scripts/jsd/main.js` nhưng không chặn 403. Lưu ý `YomiRepoDiscovery._miyomi()` (`repo_discovery.dart:232-259`) vẫn tìm `supabase.co` nên chưa lấy được `/api/extensions`. |
| 3 | Tachiyomi & Mihon community | `https://bio.link/iitachiyomi?fbclid=...` | **`403 Forbidden`** (`6,274` B, `345 ms`) | HTML (Cloudflare `"Just a moment..."`) | `0` (bị Cloudflare chặn bot) | Vẫn chết với HTTP nền giống 0.6.4. Bỏ `?fbclid=...` (`https://bio.link/iitachiyomi`) vẫn trả `403` (`5,720` B, `256 ms`). |
| 4 | MIYOMI | `https://mikkiio.github.io/repos/` | `200 OK` (`4,055` B, `586 ms`) | HTML (`"Miyomi has moved"`) | `0` link trực tiếp | Trang chuyển hướng cũ sang `miyomi.pages.dev` → `miyomi.app` (trùng mục #2). |
| 5 | Tachiyomi | `https://tachiyomitips.com/tachiyomi-extension-repo/#:~:text=...` | `200 OK` (`248,978` B, `1,459 ms`) | HTML | Phát hiện **8** link khớp mẫu index (gồm `keiyoushi` `.pb` & `.min.json`). | Sống bình thường. Nên bỏ fragment `#:~:text=...`. |
| 6 | Tachiyomi Extensions | `https://observeroftime.frama.io/tachiyomi-extensions/` | `200 OK` (`39,084` B, `1,983 ms`) | HTML | Có link `tachiyomi://add-repo` và link trực tiếp `.../index.min.json` (`200 OK`, `15,504` B, `858 ms`, **14** tiện ích). | Không đổi (`14` mục). |
| 7 | EverythingMoe | `https://everythingmoe.com/post/aniyomirepo.html` | `200 OK` (`6,841` B, `522 ms`) | HTML | 2 raw index (`yuzono/anime-repo` 248 gói; `salmanbappi/extensions-repo` `200 OK`) + 4 link repo GitHub (`yuzono`, `salmanbappi`, `Secozzi` `200 OK`, `Claudemirovsky/cursedyomi-extensions`). | Sống bình thường. |
| 8 | Mihon & Aniyomi Extensions | `https://x.noz.one/` | `200 OK` (`13,932` B, `400 ms`) | HTML (Astro props) | **4** kho gương `.pb`: `/keiyoushi/index.pb`, `/yuzono/cursed/index.pb`, `/secozzi/index.pb`, `/yuzono/anime/index.pb`. | Sống bình thường. |
| 9 | Kotatsu Multi Parsers | `https://github.com/Shebyyy/kotatsu-multi-parsers ` *(dấu cách cuối)* | `200 OK` sau `.trim()` (`199,981` B, `348 ms`) | HTML (GitHub repo) | `0` trong HTML; `/index/*.json` có **5,984** parser. | Cần `.trim()` dấu cách thừa ở URL đầu vào. |
| 10 | LNReader | `https://www.lnreader.app/plugins` | `200 OK` (`77,416` B, `295 ms`) | HTML | **1** link trực tiếp `plugins.min.json` (**373** plugins). | Sống bình thường. |
| 11 | IReader Extension | `https://github.com/IReaderorg/IReader-extensions` | `200 OK` (`377,905` B, `86 ms`) | HTML (GitHub repo) | `0` trong HTML; nhánh `repov2/index.min.json` có **153** plugins. | Tăng 147 → 153 ở `repov2`. |
| 12 | vBook | `https://www.vbookext.me/sources?fbclid=...` | `200 OK` (`23,476` B, `863 ms`) | HTML (SPA CSR) | `0` trong HTML tĩnh; API `https://www.vbookext.me/api/plugin.json` trả `200 OK` (`298,701` B, `264 ms`) với **780** nguồn (`metadata` + `data`); `/api/registry/market?limit=100&sort=updated&order=desc` trả `200 OK` (`666,688 B`, **100** mục). | Tăng **+4** nguồn trên `/api/plugin.json` (`776→780`). Cần đọc từ `/api/plugin.json` thay vì HTML tĩnh. |
| 13 | codeKK | `https://p.codekk.com/detail/Android/IReaderorg/IReader-extensions` | `200 OK` (`22,224` B, `1,815 ms`) | HTML | `0` index trực tiếp; trỏ về GitHub `IReaderorg/IReader-extensions`. | Không đổi. |

---

## 4. Kiểm tra riêng kho của dự án (`YomiHub-Project/Kiritokmn---Extension-Repo`)

### 4.1. Kết quả đo thực tế trên GitHub (25/11/2026)

| URL | HTTP / Dung lượng / Độ trễ | Định dạng thực tế | Số mục thực tế | Chi tiết cấu trúc & kiểm tra tệp gói |
|---|---|---|---:|---|
| `https://raw.githubusercontent.com/YomiHub-Project/Kiritokmn---Extension-Repo/main/repo/index.min.json` | `200 OK` (`64,353` B, `698 ms`) | JSON mảng **Mihon / Aniyomi APK** (`name, pkg, apk, lang, code, version, nsfw, sources`) | **196 gói** (`196` nguồn con) | Phân bổ `pkg`: `44` `eu.kanade.tachiyomi.animeextension.*`, `37` `eu.kanade.tachiyomi.extension.*`, `115` `eu.kanade.tachiyomi.novelextension.*`. Kiểm `HEAD` mẫu `repo/apk/...kirianime47-v14.2007.apk` → **`200 OK`**. |
| `https://raw.githubusercontent.com/YomiHub-Project/Kiritokmn---Extension-Repo/main/repo/index.json` | `200 OK` (`140,803` B, `368 ms`) | JSON mảng **Mangayomi JS** (`Source.toJson`, `sourceCodeLanguage: 1`, `appMinVerReq: "0.5.0"`) | **201** | Phân bổ `itemType`: `0` (Comic) = **38**, `1` (Film & Movie) = **47**, `2` (Novel) = **116**. `0` mục rỗng `sourceCodeUrl`; `0` mục còn `kiritokmn1403`; `0` ID trùng. `repo/repo.json` kèm theo cũng **`200 OK`**. |
| `https://raw.githubusercontent.com/YomiHub-Project/Kiritokmn---Extension-Repo/main/repo/plugin.json` | `200 OK` (`100,245` B, `541 ms`) | JSON đối tượng **vBook** (`{ metadata, data }`) | **196** | `metadata`: `{"author":"Kiritokmn","description":"Kiritokmn Extension Repo v0.0.9"}`. Phân bổ `type`: `novel` = **115**, `video` = **44**, `comic` = **37**. `0` đường dẫn cũ `kiritokmn1403`; kiểm `HEAD` `repo/vbook/07br.zip` → **`200 OK`**. |
| *(Tham chiếu thêm)* `repo/mangayomi/{anime,manga,novel}.json` | `200 OK` (`33,078` / `26,637` / `81,090` B) | JSON mảng **Mangayomi JS** tách theo loại | **47 / 38 / 116** | Đều `200 OK` trên GitHub hiện tại (tổng `47+38+116 = 201`, khớp `repo/index.json`). |

### 4.2. Giải thích vì sao nhật ký `logs_16.txt` từng báo `"0 tiện ích"`

Trong `audit/audit-0.6.6/input/logs_16.txt` (phiên bản `YH 0.6.4 (57)` ngày 24/11/2026):
- **Dòng 2975 (`08:14:27`):** `Thêm kho tiện ích thất bại hoặc không đọc được tiện ích nào: https://raw.githubusercontent.com/YomiHub-Project/Kiritokmn---Extension-Repo/main/repo/mangayomi/anime.json · .../manga.json · .../novel.json` → do người dùng dán cả 3 URL nối bằng ` · ` vào một ô trước khi bản 0.6.5 bổ sung `YomiRepoImporter.splitInput`.
- **Dòng 2976–2977 (`08:14:37`–`08:14:38`):**
  - `Kho tiện ích chưa xác minh hoặc 0 tiện ích: .../repo/index.min.json`
  - `Kho tiện ích chưa xác minh hoặc 0 tiện ích: .../repo/index.json`

Đối chiếu mã nguồn cho thấy **kho trên GitHub không hề rỗng**, mà cảnh báo này phát sinh từ 2 nguyên nhân phía ứng dụng:
1. **Cách đếm nguồn gắn với `repo.jsonUrl` trong Isar (`overlay/lib/yomihub/repos/extensions_repo_screen.dart:226-234, 255-263` và `overlay/lib/services/fetch_sources_list.dart:277-303`):**
   - `extensions_repo_screen.dart` đếm số `Source` trong Isar có `s.repo?.jsonUrl == repo.jsonUrl`. Nếu tổng bằng `0`, `_refreshAll()` ghi cảnh báo `"Kho tiện ích chưa xác minh hoặc 0 tiện ích"`.
   - Khi `fetchSourcesList` nạp `repo/index.json` hoặc `repo/index.min.json`, nếu các `Source` có cùng `id` đã tồn tại sẵn trong Isar từ một URL kho khác (như địa chỉ cũ `kiritokmn1403/...`, `repo/mangayomi/*.json`, hay kho khác cùng `id`) và không có bản cập nhật phiên bản mới hơn, `fetch_sources_list.dart:303` chạy `if (!shouldUpdate) continue;` và **không gán lại `existingSource.repo`** sang URL kho mới. Do đó `s.repo?.jsonUrl` vẫn giữ địa chỉ cũ và `_count` cho URL mới trả về **0**.
2. **Phân loại `novelextension` trong `repo/index.min.json` (`overlay/lib/services/extension_store_service.dart:613-618`):**
   - `_parseLegacyJsonStore` chỉ ánh xạ `pkg.startsWith('eu.kanade.tachiyomi.animeextension')` thành `ItemType.anime`, còn lại đều gán `ItemType.manga`. Do đó `115` gói `eu.kanade.tachiyomi.novelextension.*` trong `repo/index.min.json` bị xếp vào Comic (`ItemType.manga`), nên nếu kho `repo/index.min.json` được gắn dưới mục **Novel** (`ItemType.novel`) thì kết quả lọc cho Novel đúng là **0 tiện ích**.
