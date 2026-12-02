<!-- BẢN NHÁP 0.6.5 (Copilot r4, 25/11/2026). Danh sách "đã làm" do Claude xác nhận; cột Bằng chứng chỉ là đối chiếu tĩnh bằng git grep (chưa chạy app). Số dòng có thể trôi vì overlay còn đang sửa. -->
# YomiHub 0.6.5 — Ghi chú phát hành (so với 0.6.4)

Phiên bản: `0.6.4 (57)` → `0.6.5+58` (`overlay/pubspec.yaml:5`). Thay đổi `overlay/` so với tag `v0.6.4`: 141 tệp, +5 446 / −178 dòng (`git diff --stat v0.6.4 -- overlay`, gồm cả thay đổi chưa commit).

## Thống kê

| Nhóm | Số mục | Ghi chú |
|---|---|---|
| Tính năng mới / cải tiến | 14 | mục N1–N14 |
| Lỗi đã sửa | 4 | mục L1–L4 |
| Bảo mật & hiệu năng | 4 | mục B1–B4 |
| Đã biết (chưa sửa) | 4 | mục K1–K4 |
| Tổng mục thay đổi | 22 | (không tính "Đã biết") |

| So với 0.6.4 | 0.6.4 | 0.6.5 |
|---|---|---|
| Kho GitHub | `kiritokmn1403/YomiHub-Project` | `YomiHub-Project/YomiHub-Project` (+ tự chuyển kho cũ) |
| Số bản dịch cho khoá mới | — | 66 ngôn ngữ |
| Mục sao lưu mở rộng | cài đặt/danh mục | + Lịch sử trình duyệt, VPN & DNS (bật/tắt) |
| Đám mây có sẵn không cần tự tạo app | Google | + OneDrive, Dropbox |

## ✨ Tính năng mới

| # | Nội dung | Bằng chứng (tĩnh) |
|---|---|---|
| N1 | Đổi kho GitHub sang tổ chức YomiHub-Project; kiểm tra cập nhật vẫn thử kho cũ như nguồn dự phòng | `overlay/lib/yomihub/update/multi_source_update.dart:23-24,58` |
| N2 | Thêm nhiều kho tiện ích cùng lúc bằng dán nhiều URL | `overlay/lib/yomihub/repos/repo_importer.dart:41` (`splitInput`); `overlay/lib/yomihub/repos/extensions_repo_screen.dart:318` (Claude xác nhận) |
| N3 | Sao lưu Lịch sử trình duyệt và VPN/DNS, có công tắc bật/tắt | `overlay/lib/yomihub/backup/yomi_backup_extras.dart:101`; `overlay/lib/modules/more/data_and_storage/create_backup.dart:237-242`; `data_and_storage.dart:608` |
| N4 | Nút **Sao lưu nhanh** ở Thư viện | `overlay/lib/modules/library/widgets/library_app_bar.dart:241`; `overlay/lib/yomihub/backup/quick_backup.dart:20` |
| N5 | Công cụ "Hợp Nhất Các Bộ" thành màn riêng | `overlay/lib/yomihub/merge/content_merge_screen.dart:16` |
| N6 | OneDrive/Dropbox dùng sẵn (App Folder), không cần tự tạo app | `overlay/lib/yomihub/cloud/cloud_backup_service.dart:551` (`Files.ReadWrite.AppFolder`) |
| N7 | Xoá bản sao lưu cũ trên đám mây theo "Số bản sao lưu giữ lại" (0 = giữ tất cả) | `cloud_backup_service.dart:103-107` (`yomiCloudFilesToPrune`) |
| N8 | Biểu tượng nhà cung cấp đám mây | `overlay/lib/yomihub/cloud/cloud_backup_screen.dart:282-291` |
| N9 | Dấu "đã thêm vào Danh Mục" ở cả lưới và danh sách | `overlay/lib/modules/widgets/manga_image_card_widget.dart:75-98` (còn hạn chế khớp theo tên — xem K-liên quan trong FEATURE_CHECK A15) |
| N10 | Bộ lọc **Quốc Gia Phát Hành** | `overlay/lib/yomihub/filters/filter_v2_classifier.dart:10,41` |
| N11 | Logo mới | `overlay/android/app/src/main/res/drawable-*/splash_logo.png` đổi so với v0.6.4 (`git diff --stat v0.6.4`); icon launcher/Windows chưa đối chiếu |
| N12 | Quét QR thêm mã vạch EAN-13/EAN-8/UPC-A/UPC-E/Code128/Code39/DataMatrix | `overlay/lib/yomihub/qr/qr_screen.dart:57-63` (Claude đính chính: không phải bookshelf_scan_screen) |
| N13 | Tìm ảnh ngược: Google Lens / SauceNAO | `overlay/lib/yomihub/search/reverse_image_search.dart:16,31`; `overlay/lib/modules/manga/reader/widgets/image_actions_dialog.dart:120` |
| N14 | Dịch i18n 66 ngôn ngữ cho các khoá mới | `overlay/assets/yomihub_i18n/*.json` 66 tệp × 36 khoá mới (Antigravity dịch, Claude gộp; test yh_049 đạt 02:38 25/11) |

## 🐞 Lỗi đã sửa

| # | Lỗi | Sửa | Bằng chứng |
|---|---|---|---|
| L1 | Stack Overflow ở trang Cập nhật (chuỗi ≈2 330 chu kỳ future, log14:2404, 2494) | Dùng `yomiSwitchMap` thay `asyncMap` trong luồng cập nhật | `overlay/lib/modules/history/providers/isar_providers.dart:49`; `overlay/lib/yomihub/perf/updates_preload.dart:82` |
| L2 | Tạo WebView thất bại trên Windows (thiếu `webViewEnvironment` ở trình phát web và trình duyệt; gợi ý cài WebView2) | Truyền `webViewEnvironment` | `overlay/lib/yomihub/player/web_player.dart:433`; `overlay/lib/yomihub/browser/browser_screen.dart:496`; `overlay/lib/main.dart:380` |
| L3 | `VerifyError` M-Extension-Server làm hỏng ≥3 tiện ích Windows (log14:2599, 2884, 3041); nhãn log sai | Cờ JVM `-XX:-BytecodeVerificationRemote`; nhận diện "không tương thích"; nhãn `[Lỗi Nguồn]`/`[Lỗi Mạng]` đúng | `overlay/lib/yomihub/mes/yomi_mes.dart:289`; `overlay/lib/yomihub/extensions/ext_errors.dart:157`; `overlay/lib/utils/log/logger.dart:188` |
| L4 | Tor bị tắt ngay sau lần lỗi đầu | Chỉ tắt ở lần lỗi thứ 2 | `overlay/lib/yomihub/vpn/vpn_service.dart:554-556,673-679` `vpn_service.dart:561-570` (`torCrashStrikes`, Claude xác nhận) |

## 🔒 Bảo mật & hiệu năng

| # | Thay đổi | Bằng chứng |
|---|---|---|
| B1 | Che `api_key`/`login`/`token` trong mọi dòng log (kể cả Danbooru) | `overlay/lib/utils/log/logger.dart:126,134-135` (`AppLogger.redactSecrets`) |
| B2 | Sao lưu gửi lên đám mây/chia sẻ không kèm mục nhạy cảm; khoá SauceNAO không vào bản sao lưu | `overlay/lib/yomihub/backup/yomi_backup_extras.dart:37,42,61,109-112` (`_sensitiveKeys`, `includeSensitive=false` mặc định) |
| B3 | Đo dung lượng bộ đệm chạy trong Isolate: màn Sao Lưu & Đồng Bộ hết giật | `overlay/lib/modules/more/data_and_storage/providers/storage_usage.dart:67` (`Isolate.run`); `data_and_storage.dart:45` (không quét ở /backupSync) |
| B4 | Trình duyệt trong app dùng chung WebView2 environment trên Windows | `browser_screen.dart:496` |
| B5 | Khôi phục không ghi đè cờ chống treo Tor; khôi phục kho cũ tự chuyển địa chỉ (không trùng kho) | `yomi_backup_extras.dart:48,154` (Copilot REVIEW_r3 V5, V6) |
| B6 | Lỗi SauceNAO không lộ API key vào log/giao diện | `reverse_image_search.dart:93` |

## ⚠️ Đã biết (chưa sửa ở 0.6.5)

- K1 Chưa sao lưu cách hiển thị/sắp xếp riêng của từng Danh Mục.
- K2 Danbooru bị Cloudflare chặn khi WebView đi qua proxy còn tiện ích đi thẳng (log14:2965; `cf_webfetch.dart:73-75`) — xem LOG_COVERAGE_065 mục 6.
- K3 "Failed to recognize file format" ở một số luồng HLS (`yh_hls`, `chunk_proxy.dart:335`).
- K4 TeraBox chưa được hỗ trợ.

## Ghi chú cho người điều phối
- Dòng đánh dấu "cần Claude chỉ dòng/xác nhận" (N2, N14, B3, L4) chưa tra được tệp:dòng; mọi mục khác có bằng chứng git grep ngày 25/11/2026.
- Tên tệp tải và checksum xem `README_065_draft.md` / `DOCS_065_CHANGES.md` (chưa xác minh với Release thật).
