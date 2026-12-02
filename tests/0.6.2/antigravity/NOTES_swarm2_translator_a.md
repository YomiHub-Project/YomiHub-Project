# Ghi chú @translator_a — YomiHub 0.6.2 Swarm 2 (Ngôn ngữ)

- Môi trường kiểm: Node.js v24.19.0 (`JSON.parse` / `JSON.stringify` chuẩn UTF-8, `python` không cài sẵn trên máy).
- Nguồn: `overlay\assets\yomihub_i18n\en.json` (1.727 khóa), `D:\yh\build\mangayomi\lib\l10n\app_en.arb` (1.004 khóa chuỗi + 10 khóa ICU), riêng `fa` kế thừa 997/1.004 khóa từ `src\mangayomi-0.9.96\lib\l10n\app_fa.arb`.
- 26 ngôn ngữ được giao: `zh_Hant`, `pl`, `cs`, `ms`, `fa`, `el`, `ro`, `da`, `nb`, `bg`, `hr`, `sl`, `lv`, `ka`, `ta`, `mr`, `my`, `lo`, `si`, `kn`, `pa`, `am`, `sq`, `eu`, `eo`, `ceb`.

## Nhật ký tiến độ từng ngôn ngữ
- 23:03:20 XONG zh_Hant 23:05:31 (yomihub_i18n: 1727/1727, arb: 1004/1004, placeholders: OK)
- 23:06:24 XONG pl 23:07:59 (yomihub_i18n: 1727/1727, arb: 1004/1004, placeholders: OK)
- 23:08:37 XONG cs 23:09:27 (yomihub_i18n: 1727/1727, arb: 1004/1004, placeholders: OK)
- 23:10:10 XONG ms 23:10:59 (yomihub_i18n: 1727/1727, arb: 1004/1004, placeholders: OK)
- 23:11:20 XONG fa 23:12:02 (yomihub_i18n: 1727/1727, arb: 1004/1004, placeholders: OK; kế thừa app_fa.arb gốc + vá 7 khóa YomiHub)
- 23:13:22 XONG el 23:13:36 (yomihub_i18n: 1727/1727, arb: 1004/1004, placeholders: OK)
- 23:13:47 XONG ro 23:14:36 (yomihub_i18n: 1727/1727, arb: 1004/1004, placeholders: OK)
- 23:14:48 XONG da 23:16:08 (yomihub_i18n: 1727/1727, arb: 1004/1004, placeholders: OK)
- 23:16:28 XONG nb 23:17:17 (yomihub_i18n: 1727/1727, arb: 1004/1004, placeholders: OK)
- 23:17:26 XONG bg 23:18:32 (yomihub_i18n: 1727/1727, arb: 1004/1004, placeholders: OK)
- 23:18:44 XONG hr 23:19:38 (yomihub_i18n: 1727/1727, arb: 1004/1004, placeholders: OK)
- 23:19:48 XONG sl 23:20:37 (yomihub_i18n: 1727/1727, arb: 1004/1004, placeholders: OK)
- 23:20:50 XONG lv 23:21:48 (yomihub_i18n: 1727/1727, arb: 1004/1004, placeholders: OK)
- 23:22:01 XONG ka 23:22:37 (yomihub_i18n: 1727/1727, arb: 1004/1004, placeholders: OK)
- 23:23:44 Vá xong 3 chuỗi sót tiếng Anh ở lv (AirDrop), bg (This folder has {p0}), hr (Applies to Tor…) và kiểm lại `errors: 0`.
- 23:23:53 XONG ta 23:24:26 (yomihub_i18n: 1727/1727, arb: 1004/1004, placeholders: OK)
- 23:24:39 XONG mr 23:25:10 (yomihub_i18n: 1727/1727, arb: 1004/1004, placeholders: OK)
- 23:25:21 XONG my 23:26:23 (yomihub_i18n: 1727/1727, arb: 1004/1004, placeholders: OK)
- 23:26:37 XONG lo 23:27:26 (yomihub_i18n: 1727/1727, arb: 1004/1004, placeholders: OK)
- 23:27:59 XONG si 23:28:31 (yomihub_i18n: 1727/1727, arb: 1004/1004, placeholders: OK)
- 23:28:22 XONG kn 23:28:54 (yomihub_i18n: 1727/1727, arb: 1004/1004, placeholders: OK)
- 23:29:06 XONG pa 23:29:35 (yomihub_i18n: 1727/1727, arb: 1004/1004, placeholders: OK)
- 23:29:39 XONG am 23:30:31 (yomihub_i18n: 1727/1727, arb: 1004/1004, placeholders: OK)
- 23:30:44 XONG sq 23:31:20 (yomihub_i18n: 1727/1727, arb: 1004/1004, placeholders: OK)
- 23:31:20 XONG eu 23:32:08 (yomihub_i18n: 1727/1727, arb: 1004/1004, placeholders: OK)
- 23:32:21 XONG eo 23:33:07 (yomihub_i18n: 1727/1727, arb: 1004/1004, placeholders: OK)
- 23:32:45 XONG ceb 23:33:36 (yomihub_i18n: 1727/1727, arb: 1004/1004, placeholders: OK)
- 23:34:33 Kiểm tổng hợp 26/26 mã (`audit_all26.mjs` sau khi vá `app_eo.arb` `empty_placeholder`): 26/26 đạt `yomihub_i18n: 1727/1727`, `arb: 1004/1004`, `errors=0`, `warnings=0`, `leaks=0`.
XONG 23:34:33

- 23:43:39 Vá theo yêu cầu `@reviewer` (#53) + chuẩn hóa bổ sung token kỹ thuật trên cả 26 ngôn ngữ:
  * `am.json`: khôi phục `mangayomi://` và `/dalvik`.
  * `ceb.json`: sửa `mangayomi: //` → `mangayomi://`.
  * `kn.json`: sửa `/ dalvik` → `/dalvik`.
  * `da.json` & `nb.json`: khôi phục slug `Schnitzel5/mangayomi-custom-buttons`.
  * Chuẩn hóa thêm `yomihub_bin\tor\tor.exe` / `yomihub_bin\xray.exe` (`ms`, `eu`), `127.0.0.1:{p0}` (`fa`, `am`, `eu`), `M-Extension-Server` / `ApkBridge` trên các mã liên quan.
  * Kiểm lại toàn bộ 26 mã bằng `check_tech_tokens.mjs` + `audit_all26.mjs`: `0 tech-token issues`, `errors=0`, `warnings=0`, `leaks=0`.
XONG 23:43:39
