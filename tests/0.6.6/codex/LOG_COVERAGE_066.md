# B1 — Độ phủ logs_16, YomiHub 0.6.6

Ngày phân tích: 25/11/2026 (Việt Nam). Rà lại nguồn lúc 22:23 sau gián đoạn: Claude đã sửa nhiều nhánh 0.6.6; mô tả lịch sử không đồng nghĩa mã hiện tại vẫn lỗi. Chỉ đọc mã, không dựng/chạy Flutter, Dart, Gradle; không sửa overlay. Đây là phân tích tĩnh và log lịch sử Windows, không phải kết quả kiểm thử 0.6.6.

## Phạm vi, cách đếm

- Nguồn duy nhất: `audit/audit-0.6.6/input/logs_16.txt`; chỉ nhận header có nhãn chính xác `[YH 0.6.4 (57)` hoặc `[YH 0.6.5 (58)`. Bắt đầu tại `audit/audit-0.6.6/input/logs_16.txt:2328`; phiên 0.6.5 đầu tiên tại `audit/audit-0.6.6/input/logs_16.txt:3110`.
- Có **272 header**: **191** bản 0.6.4, **81** bản 0.6.5; gồm **38 ERROR, 112 WARNING, 122 INFO**. Continuation stack trace được đọc làm ngữ cảnh cho header đứng trước, không tính là lần lỗi mới. Các header đều ghi Windows 26H2 build 26300; không suy rộng kết quả sang Android/TV.
- Cột đếm bên dưới là **số header khớp**, không phải số sự cố độc lập. Một sự cố có thể xuất hiện ở Extension, Đề Xuất và Báo cáo lỗi; nhóm có thể chồng nhau. Dòng gom ảnh “thêm N lần” tính một header, không cộng N vào tổng request (tránh đếm trùng).
- Tái tạo: chạy `audit/audit-0.6.6/codex/count_logs_066.ps1` từ PowerShell. Script chỉ xuất counts và số dòng, không sao chép query/tài khoản. Các trích dẫn bên dưới dùng lỗi rút gọn và số dòng, tránh URL truyện hoặc header riêng tư.
- “Mã hiện tại” là overlay tại lúc đọc; Claude có thể đang sửa đồng thời. Số dòng log của stack cũ không được coi là số dòng nguồn hiện tại.

## Bảng độ phủ chính

Các số trong cột “Log” là dòng của `audit/audit-0.6.6/input/logs_16.txt`.

| Nhóm | 0.6.4 | 0.6.5 | Log tiêu biểu | Mức / phân loại |
|---|---:|---:|---|---|
| MES chưa cài | 0 | 11 | 3141, 3164, 3192, 3386, 3404 | Cao — lỗi tích hợp/cấu hình app |
| Bad type on operand stack | 4 | 0 | 2599, 2881, 2884, 3041 | Cao — tương thích bridge/tiện ích |
| ClassCast x2 → d0 | 1 | 0 | 2854 | Cao — tương thích bridge/tiện ích |
| android.app.ActivityThread | 1 | 0 | 2986 | Cao — tương thích Android API trên JVM |
| vBook lexical identifier | 0 | 2 | 3193, 3200 | Cao — app/adapter hoặc script nguồn |
| Hako URL ghép sai | 0 | 2 | 3330, 3350 | Cao — hợp đồng URL adapter/tiện ích |
| Failed to recognize file format | 2 | 1 | 2392, 2969, 3163 | TB — chưa phân định app/nguồn phát |
| Failed to open HLS loopback | 1 | 0 | 2583 | TB — proxy nội bộ/nguồn ngoài |
| Cannot create InAppWebView | 2 | 0 | 2584, 2591 | Cao — app/runtime Windows |
| Stack Overflow | 4 | 0 | 2404, 2467, 2494, 2557 | Cao — app |
| Cloudflare (mọi nhãn CF) | 14 | 0 | 2365, 2935, 3008, 3023 | TB — chặn nguồn ngoài + lệch route app |
| Danbooru timeout 40 s | 4 | 0 | 2362, 2364, 2379, 2966 | TB — nguồn/mạng + timeout app |
| /browseS chậm/treo | 4 | 0 | 2974, 2978, 2979, 2980 | Cao — hiệu năng app |
| /backupSync khung chậm | 5 | 1 | 2354, 2385, 2958, 2959, 2961, 3120 | TB — hiệu năng app |
| Tor không dựng mạch | 1 | 0 | 2944 | TB — mạng/transport; vòng đời app cần cải thiện |
| Kho chưa xác minh/0 nguồn/thêm thất bại | 7 | 0 | 2970–2977 (trừ 2974) | TB — app hoặc index/mạng ngoài |
| Ảnh/network load failed | 79 | 33 | 2329, 2331, 2370, 3114, 3381 | TB — chủ yếu CDN/mạng ngoài |

## Phân tích nguyên nhân và đề xuất

### 1. MES chưa cài: lỗi hiện hành 0.6.5

**Bằng chứng:** `audit/audit-0.6.6/input/logs_16.txt:3141` báo “Chưa cài M-Extension-Server cho Windows”; tổng 11 header gồm 7 lỗi lời gọi tiện ích và 4 cảnh báo Đề Xuất (3192, 3238, 3267, 3296). AVSub, Anime47, Xvideos, Rule34Video, MissAV, CBHentai đều bị chặn trước khi thực thi nội dung.

**Nguyên nhân chắc chắn trong mã:** `overlay/lib/yomihub/mes/yomi_mes.dart:303` chỉ tìm Java/JAR rồi trả null khi thiếu; chức năng tải nằm riêng ở `overlay/lib/yomihub/mes/yomi_mes.dart:374`. `overlay/lib/yomihub/mes/yomi_mes.dart:481` hiện gọi ensure, sau đó fallbackBridge ở dòng487 và tự cài nền ở dòng490 trước khi ném MesUnavailableException. Đây là thay đổi 0.6.6 đã có sau khi thu log. `overlay/lib/eval/mihon/service.dart:433` đưa lời gọi về YomiMes.dalvik. Dedupe thường ở `overlay/lib/yomihub/extensions/ext_errors.dart:53` theo tên nguồn/phương thức. Riêng 0.6.6 đã có nhánh MesUnavailableException dùng firstInSession tại `overlay/lib/services/isolate_service.dart:252`; cần kiểm phạm vi isolate và các caller khác, không còn kết luận hoàn toàn thiếu dedupe.

**Trạng thái bàn giao:** auto-install, fallback và typed dedupe đã có trong snapshot 0.6.6; không triển khai lại từ báo cáo lịch sử. Phần còn thiếu và diff bổ sung xem B2; các ca dưới đây dùng để kiểm hồi quy. **Tiêu chí sửa/kiểm:** một coordinator ở isolate chính quản lý trạng thái cài/start dùng chung; chỉ tải một lần cho nhiều request đồng thời, timeout và thử lại có chủ đích; nếu ApkBridge đã cấu hình và health hợp lệ thì chuyển có kiểm chứng. Thông báo dependency chung một lần, không gắn nhầm lỗi mạng/Tor; không âm thầm đánh dấu thành công. Chi tiết và diff thuộc B2. Kiểm tra bản cài sạch + 10 request đồng thời + mất mạng + cài hỏng + bridge dự phòng chết.

### 2. VerifyError và ClassCast Keiyoushi

**Bằng chứng:** `audit/audit-0.6.6/input/logs_16.txt:2599` CBHentai Bad type; `audit/audit-0.6.6/input/logs_16.txt:2881` bộ lọc cùng dạng; `audit/audit-0.6.6/input/logs_16.txt:2884` Manga Ball và `audit/audit-0.6.6/input/logs_16.txt:3041` DamCoNuong ghi rõ VerifyError. Vì vậy **4 header Bad type, trong đó 2 có chữ VerifyError**. `audit/audit-0.6.6/input/logs_16.txt:2854` là ClassCast x2/d0 độc lập, không phải HTTP timeout dù nhãn log cũ ghi Tor Timeout.

**Mã:** `overlay/lib/yomihub/mes/yomi_mes.dart:318` có cờ `-XX:-BytecodeVerificationRemote` trước `-jar`; `overlay/lib/yomihub/mes/yomi_mes.dart:326` truyền args vào WinProc.start. Đây là dấu hiệu mitigation 0.6.5 có trong nguồn, **không chứng minh JRE đã chấp nhận cờ hay dex chuyển đổi chạy đúng**. ClassCast là kiểu runtime khác biệt, tắt verifier không bảo đảm sửa được. Phân loại incompatibility hiện có tại `overlay/lib/yomihub/extensions/ext_errors.dart:160`.

**Đề xuất:** thu stderr/version Java thật, kiểm cờ JVM với gói runtime đóng kèm, chạy đúng ba APK với checksum/version xác định trên MES và Android bridge; xem dex2jar/classloader/API dependency trước khi cân nhắc cờ khác. Không coi 0 header Verify trong 0.6.5 là khỏi: MES chưa cài khiến đường thực thi không tới JVM. Đừng retry Tor cho ClassCast/VerifyError.

### 3. AVSub thiếu ActivityThread

`audit/audit-0.6.6/input/logs_16.txt:2986` ghi android.app.ActivityThread, continuation `audit/audit-0.6.6/input/logs_16.txt:2989` HTTP500. Luồng MES desktop dùng Java process tại `overlay/lib/yomihub/mes/yomi_mes.dart:326`; lời gọi đưa vào bridge tại `overlay/lib/eval/mihon/service.dart:433`. Đây là bằng chứng lỗi tương thích API Android ở môi trường desktop, **chưa có stack Java đầy đủ để khẳng định ClassNotFoundException hay phương thức cụ thể bị thiếu**. Cần đối chiếu JAR/stub của MES với API AVSub gọi; bổ sung stub chỉ khi có hành vi tối thiểu đúng, hoặc định tuyến sang bridge Android thực sự có API đó. Không sửa DNS/VPN cho tên lớp này.

### 4. vBook Anime47 search.js: lexical identifier

`audit/audit-0.6.6/input/logs_16.txt:3193` là lỗi gốc; `audit/audit-0.6.6/input/logs_16.txt:3200` là cảnh báo Đề Xuất cùng thời điểm. Adapter lấy plugin.json và script ở `overlay/lib/yomihub/vbook/vbook_bridge.dart:174`, `overlay/lib/yomihub/vbook/vbook_bridge.dart:188`, nhúng chúng ở `overlay/lib/yomihub/vbook/vbook_bridge.dart:196`. Runtime chèn khai báo `const` cho từng config tại `overlay/assets/yomihub_extensions/vbook.js:656`; expand load bằng chép script nguyên văn tại `overlay/assets/yomihub_extensions/vbook.js:665`. Mã 0.6.6 hiện đã chống load trùng (dòng669) và đặt config ở scope ngoài tại `overlay/assets/yomihub_extensions/vbook.js:703`; không còn đúng khi mô tả chúng ở cùng scope.

**Nguyên nhân có khả năng cao, chưa chốt tên biến:** config và script/load trùng khai báo lexical trong cùng scope. Chưa đọc gói plugin Anime47 đúng bản gây lỗi nên chưa xác định biến trùng hay lỗi gốc trong script. Scope cha/con và chống load trùng đã có trong snapshot 0.6.6; cần kiểm hồi quy giải pháp hiện tại. Nhánh fallback regex const/let→var còn rủi ro ngữ nghĩa (xem cuối báo cáo), nên ưu tiên parser hoặc báo không tương thích khi không thể bảo toàn. Test fixture config HOST + script const HOST, load hai lần, script search độc lập, rồi APK/script đúng checksum. Không cần đăng nhập để kiểm lỗi cú pháp.

### 5. Hako ghép URL sai, không phải lỗi DNS đơn thuần

`audit/audit-0.6.6/input/logs_16.txt:3330` nhận URL docln tuyệt đối rồi request host `ln.hako.vnhttps`; `audit/audit-0.6.6/input/logs_16.txt:3350` ghi lại từ cập nhật thư viện, cùng một lỗi. `overlay/lib/eval/lnreader/service.dart:331` hiện đã truyền `relPath(url)` cho `parseNovel` (thay đổi 0.6.6); list giữ `e.path` tại `overlay/lib/eval/lnreader/service.dart:258`. `_abs` tại `overlay/lib/eval/lnreader/service.dart:233` chỉ dùng chuyển cover/URL đầu ra, không sửa đầu vào parseNovel; phần chuẩn hóa đầu vào hiện nằm ở `overlay/lib/eval/lnreader/service.dart:65`.

**Kết luận chắc chắn:** URL thành host sai trước DNS. **Chưa chứng minh:** phép nối xảy ra trong plugin nào/dòng nào, vì mã plugin thực thi nằm trong nguồn tải/cache chứ không có trong đoạn adapter đã đọc. Sửa hợp đồng URL theo plugin: đối với Hako, chuyển alias ln.hako.vn/docln.sbs hợp lệ thành path+query trước parseNovel nếu plugin kỳ vọng path; giữ URL tuyệt đối cho engine/plugin hỗ trợ chúng. Không cắt host toàn cục hoặc xóa dấu ':' mù. Test đường dẫn tương đối, absolute cả hai alias, query/fragment, URL ngoài allowlist; không retry DoH/Tor cho URL cấu trúc hỏng.

### 6. Video format/HLS

`audit/audit-0.6.6/input/logs_16.txt:3163` chứng minh format error còn ở 0.6.5; tổng 3 header format, 1 loopback HLS open failure tại `audit/audit-0.6.6/input/logs_16.txt:2583`. Điểm mở player truyền headers tại `overlay/lib/modules/anime/anime_player_view.dart:1621`; nơi ghi lỗi stream tại `overlay/lib/modules/anime/anime_player_view.dart:2230`.

Log không lưu content-type/status/body của nguồn phát nên **không đủ kết luận codec thiếu hay URL trả HTML/challenge**. Đề xuất kiểm phân loại MIME/status và dấu đầu nội dung trước khi mở, bảo toàn Referer/Cookie cần thiết trong request nhưng không ghi bí mật; chẩn đoán loopback và upstream riêng; test MP4/HLS hợp lệ, HTML403, URL hết hạn và upstream timeout. Không coi mọi format error là lỗi mpv.

### 7. WebView Windows: đã có xử lý trong mã, chưa kiểm runtime mới

2 header `audit/audit-0.6.6/input/logs_16.txt:2584` và `audit/audit-0.6.6/input/logs_16.txt:2591` thuộc một sự cố 09:05:08 bản0.6.4 (runZonedGuarded + báo cáo). `overlay/lib/services/http/m_client.dart:873` đặt createFailed, `overlay/lib/services/http/m_client.dart:875` nhận lỗi tạo, `overlay/lib/services/http/m_client.dart:888` thoát vòng chờ; environment Windows có ở `overlay/lib/yomihub/player/web_player.dart:433` và `overlay/lib/yomihub/browser/browser_screen.dart:496`.

Không thấy tái diễn trong 81 header0.6.5 nhưng không thay thế kiểm thiết bị. Kiểm máy có/không WebView2, profile bị khóa, khởi tạo đồng thời, hiện thông báo một lần và hủy instance sạch.

### 8. Stack Overflow async*: đã thay cấu trúc trong 0.6.5

4 header tại `audit/audit-0.6.6/input/logs_16.txt:2404`, `audit/audit-0.6.6/input/logs_16.txt:2467`, `audit/audit-0.6.6/input/logs_16.txt:2494`, `audit/audit-0.6.6/input/logs_16.txt:2557` tương ứng **2 thời điểm**; không phải 4 crash độc lập. `overlay/lib/modules/history/providers/isar_providers.dart:49` hiện trả yomiSwitchMap thay async*/yield*. `overlay/lib/yomihub/perf/updates_preload.dart:104` subscribe inner mới và dòng100 hủy inner cũ.

Kết luận: thay đổi xử lý đã có trong mã, không thấy tái diễn ở log0.6.5. Vẫn cần test outer phát nhanh, inner cũ phát muộn sau cancel, đóng/dispose, lỗi map; không tự tuyên bố switchMap hoàn chỉnh. Giao Copilot đối chiếu patch tồn đọng0.6.5 theo phân công.

### 9. Danbooru Cloudflare và timeout40s

4 timeout tại `audit/audit-0.6.6/input/logs_16.txt:2362`, `audit/audit-0.6.6/input/logs_16.txt:2364`, `audit/audit-0.6.6/input/logs_16.txt:2379`, `audit/audit-0.6.6/input/logs_16.txt:2966`. Trong 14 header CF, **9 Danbooru**, **5 AnimeVietsub/AVSub**; 3 Danbooru header (2365,2935,2965) nói rõ WebView proxy127.0.0.1:10809 trong khi tiện ích đi thẳng.

**Nguyên nhân app chắc chắn:** `overlay/lib/yomihub/vpn/vpn_service.dart:1136` bỏ qua đổi route với nền tảng không phải Android; `overlay/lib/yomihub/vpn/vpn_service.dart:1164` ghi WebView2 lấy proxy khi khởi động. Mã 0.6.6 tại `overlay/lib/services/http/m_client.dart:779` nay đọc route WebView2 và gọi alignHostToWebView ở dòng783. Đây là sửa mới trong nguồn, chưa có kiểm runtime chứng minh đồng bộ IP. Timeout API ở `overlay/lib/yomihub/booru/booru_api.dart:87` là40s, có thể hết trước vòng xử lý CF.

**Đề xuất:** Windows dùng environment WebView2 có route phù hợp (hoặc yêu cầu khởi động lại sau đổi scope, nêu route thực); xác minh endpoint proxy còn sống; timeout/challenge lifecycle phối hợp thay vì chỉ tăng40s; không khẳng định có thể vượt CF. Bản0.6.5 có lỗi DNS Danbooru riêng tại `audit/audit-0.6.6/input/logs_16.txt:3385`, không phải bằng chứng CF đã sửa.

### 10. UI treo thêm kho và backupSync

`audit/audit-0.6.6/input/logs_16.txt:2978` treo5.3s, `audit/audit-0.6.6/input/logs_16.txt:2979` treo11.9s; thêm 2 frame /browseS 1358/1028ms. `overlay/lib/yomihub/repos/extensions_repo_screen.dart:237` hiện đã quét sources một lần cho mỗi type và cache `_countIdx`; `overlay/lib/yomihub/repos/extensions_repo_screen.dart:269` dùng lại chỉ mục khi đếm entry (thay đổi 0.6.6). `overlay/lib/services/fetch_sources_list.dart:106`, `overlay/lib/services/fetch_sources_list.dart:112` giải nén/JSON đồng bộ; `_flushNew` dòng505 đã ghi theo batch150 và yield dòng506.

**Chưa có CPU trace**, nên đây là các điểm nghi vấn có bằng chứng mã, không gán toàn bộ11.9s cho jsonDecode. Đề xuất profile theo phase download/decode/buildModels/db/count/render; parse DTO ở isolate, tổng hợp counts một lượt, debounce rebuild, batch DB theo đo đạc.

Backup có5 frame0.6.4 (1141–1575ms) và **1808ms còn ở0.6.5** tại `audit/audit-0.6.6/input/logs_16.txt:3120`. `overlay/lib/modules/more/data_and_storage/providers/storage_usage.dart:67` đã chuyển tính kích thước sang Isolate.run. Vì vậy không viết “đã hết giật”; cần đo build màn và preview/restore với dữ liệu tạm, xác nhận widget còn watch gì, tránh tối ưu lại cùng đoạn đã tách nền.

### 11. Tor/Snowflake: không đưa nhầm 14% của bản cũ

Phạm vi có **1 lỗi Tor** tại `audit/audit-0.6.6/input/logs_16.txt:2944`; continuation2945–2950 ghi2%,10%, offer created/broker peer. **Dòng14% duy nhất là `audit/audit-0.6.6/input/logs_16.txt:2169`, nằm trước phạm vi0.6.4/0.6.5, bị loại khỏi số đếm và kết luận bản mới.** Không được dùng yêu cầu trong brief để suy ra14% xuất hiện trong log mới.

`overlay/lib/yomihub/vpn/win/win_vpn.dart:399` đợi100%; `overlay/lib/yomihub/vpn/win/win_vpn.dart:406` timeout120/240s; dòng410 dừng Tor rồi báo lỗi413. Log cho thấy transport chưa hoàn tất, không phân biệt chắc ISP chặn, peer kém hay cấu hình. Đề xuất theo dõi progress/stall trên Windows và chuyển transport có giới hạn; giữ thông tin phần trăm hiện tại, kiểm circuit established trước tuyên bố kết nối. Không thử mạng thật trong Phần B.

### 12. 0 tiện ích và URL kho cũ

7 header: 4 kho ngoài tại `audit/audit-0.6.6/input/logs_16.txt:2970`–2973; 3 Kiritokmn tại2975–2977. `audit/audit-0.6.6/input/logs_16.txt:2976` là index.min.json,2977 index.json;2975 dán chuỗi gồm nhiều đường dẫn có dấu phân cách. Log chỉ nói không đọc được/count0, không chứng minh GitHub trả0 item.

`overlay/lib/yomihub/repos/extensions_repo_screen.dart:269` cảnh báo dựa trên count DB, không phải count response. `overlay/lib/services/fetch_sources_list.dart:94` chỉ thử sibling index khi HTTP404; dòng117 yêu cầu decoded List. Migration owner/per-type đã có tại `overlay/lib/yomihub/extensions/builtin_extensions.dart:420`, `overlay/lib/yomihub/extensions/builtin_extensions.dart:429`. Đề xuất tách pha tải/schema/lọc type/ghi DB và số lượng ở từng pha; canonical URL nhất quán giữa entry và source. Test index.min404→index200, schema sai200, JSON rỗng thật, multi-URL, alias owner; không tự kết luận repo chết hay đã hết lỗi0.6.5.

### 13. Ảnh403/503 và cảnh báo khác

112 header ảnh (79+33) bao gồm warning ảnh riêng và INFO gom network. `audit/audit-0.6.6/input/logs_16.txt:2331` HTTP503 hinhgg; `audit/audit-0.6.6/input/logs_16.txt:2370` HTTP403 nhattruyensss; nhiều hentaicb timeout30s (`audit/audit-0.6.6/input/logs_16.txt:2332`). Không cộng số “thêm N” vì các kênh ghi log có thể nói cùng request.

`overlay/lib/modules/widgets/custom_extended_image_provider.dart:488` lấy Referer/Origin; `overlay/lib/modules/widgets/custom_extended_image_provider.dart:645`–662 đã có biến thể bỏ Referer, exact host, root host. **Không đủ cơ sở khẳng định thiếu Referer là nguyên nhân**. Đề xuất giữ Referer nguồn thực, kiểm redirect/CDN/status và route; negative cache/backoff cho503, tránh lặp retry gây tải UI; kiểm bằng ảnh mẫu công khai và không tắt TLS validation.

| Nhóm bổ sung | Đếm 064/065 | Log | Mã / nguyên nhân / cách xử lý |
|---|---|---|---|
| Anime47 cần đăng nhập | 1/0 | `audit/audit-0.6.6/input/logs_16.txt:2401` | `overlay/lib/yomihub/extensions/ext_errors.dart:11`: lỗi cấu hình nguồn, mứcThấp; giữ hướng dẫn đăng nhập do người dùng thực hiện, không tự đăng nhập |
| vBook mã hóa | 4/0 | `audit/audit-0.6.6/input/logs_16.txt:2982`, `audit/audit-0.6.6/input/logs_16.txt:2983`, `audit/audit-0.6.6/input/logs_16.txt:3032`, `audit/audit-0.6.6/input/logs_16.txt:3034` | `overlay/lib/yomihub/vbook/vbook_bridge.dart:192`: giới hạn định dạng nguồn ngoài, mứcThấp; báo không hỗ trợ, không retry tải/cố giải mã |
| Bộ lọc không có dữ liệu | 3/0 | `audit/audit-0.6.6/input/logs_16.txt:2881`, `audit/audit-0.6.6/input/logs_16.txt:3039`, `audit/audit-0.6.6/input/logs_16.txt:3090` | `overlay/lib/yomihub/filters/filter_loader.dart:47`, `overlay/lib/yomihub/filters/filter_loader.dart:96`: mứcTB; 2881 trùng Bad type, hai mục còn lại chưa đủ phân biệt nguồn chết/bridge; giữ nguyên nhân gốc, không hướng dẫn VPN cho mọi lỗi |
| Pornhub connection reset | 0/1 | `audit/audit-0.6.6/input/logs_16.txt:3298` | `overlay/lib/yomihub/extensions/ext_errors.dart:70`, `overlay/lib/services/isolate_service.dart:277`: mạng/nguồn ngoài mứcTB; retry hữu hạn theo route, không khẳng định do ISP nếu chưa so sánh |
| Hako TLS handshake | 0/3 | `audit/audit-0.6.6/input/logs_16.txt:3352`, `audit/audit-0.6.6/input/logs_16.txt:3372`, `audit/audit-0.6.6/input/logs_16.txt:3374` | `overlay/lib/yomihub/extensions/ext_errors.dart:71`, `overlay/lib/eval/lnreader/service.dart:331`: mạng/nguồn ngoài mứcTB, khác URL hỏng; hai kênh có thể ghi cùng request, không hạ xác minh TLS |
| Hako bỏ qua sau3 lỗi | 0/1 | `audit/audit-0.6.6/input/logs_16.txt:3375` | `overlay/lib/eval/lnreader/service.dart:331`: hậu quả lỗi parse/detail ở trên, mứcThấp; xác minh reset bộ đếm ở lượt cập nhật mới, không coi mọi mục bị bỏ qua là lỗi nguồn mới |
| DNS | 0/3 | `audit/audit-0.6.6/input/logs_16.txt:3330`, `audit/audit-0.6.6/input/logs_16.txt:3350`, `audit/audit-0.6.6/input/logs_16.txt:3385` | `overlay/lib/yomihub/extensions/ext_errors.dart:69`: 2 header đầu URL hỏng (lỗi adapter); chỉ Danbooru là host hợp lệ không phân giải, mứcTB; không gom cùng nguyên nhân |
| Khung chậm màn khác | 2/5 | `audit/audit-0.6.6/input/logs_16.txt:2403`, `audit/audit-0.6.6/input/logs_16.txt:3089`, `audit/audit-0.6.6/input/logs_16.txt:3113`, `audit/audit-0.6.6/input/logs_16.txt:3128`, `audit/audit-0.6.6/input/logs_16.txt:3136`, `audit/audit-0.6.6/input/logs_16.txt:3319`, `audit/audit-0.6.6/input/logs_16.txt:3380` | MứcTB, app; log không có CPU stack. Điểm dữ liệu liên quan `overlay/lib/modules/history/providers/isar_providers.dart:38` chưa chứng minh là thủ phạm; profile từng màn MangaLibrary/AnimeLibrary/more/mangaHome/browse thay vì gán nguyên nhân chung |

## Thứ tự bàn giao

1. B2: MES bootstrap/dedupe/fallback (chặn nhiều nguồn0.6.5), rồi xác minh Java/Verify/ClassCast/ActivityThread với runtime thật.
2. Chuẩn hóa Hako path và scope vBook (lỗi cấu trúc hiện hành, bật VPN không sửa được).
3. Route CF Windows, nội dung trả về cho player, đo UI theo phase.
4. Giữ Stack/WebView là “đã có sửa trong nguồn, cần hồi quy”; không gán trạng thái ĐẠT khi chưa dựng/kiểm thử.

Không có kiểm thử thiết bị, ảnh, video, network probe hoặc chỉnh sửa overlay trong báo cáo này. Các trường hợp root cause chưa đủ bằng chứng đều được đánh dấu; count0 không phải bằng chứng hết lỗi.

## Cập nhật kiểm chứng nguồn 0.6.6 lúc 22:23

- Các số đếm giữ nguyên vì phản ánh log lịch sử. MES tự cài/fallback/dedupe, Hako relPath, vBook scope/load trùng, cache count kho, route CF Windows hiện đã có sửa trong nguồn; chưa chạy test.
- Hako relPath hiện cắt origin của mọi URL HTTP(S), cần kiểm plugin giữ absolute URL hoặc URL ngoài nguồn trước khi khẳng định không hồi quy.
- vBook có nhánh regex đổi const/let thành var tại overlay/assets/yomihub_extensions/vbook.js:679; regex không phân tích cú pháp nên cần ca template literal, block scope và khai báo lồng, không coi là chuyển đổi bảo toàn ngữ nghĩa.
