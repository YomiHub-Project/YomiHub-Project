# Báo cáo Kiểm duyệt Swarm 2 — YomiHub 0.6.3 (`REVIEW_swarm2_063.md`)

- **Người kiểm duyệt:** `@reviewer`
- **Tác tử được kiểm duyệt:** `@page_designer` (`#12`), `@doc_writer` (`#13`)
- **Phạm vi:** `D:\A.I Project\A.I Project - YomiHub Project\YomiHub-Project\audit\audit-0.6.3\antigravity\staging\docs\`
- **Kết luận tổng quát:** **ĐẠT 100%** (cả 4 tệp đầu ra `staging\docs\` và 2 tệp `NOTES_swarm2_*.md` đều đạt đầy đủ 5 tiêu chí kiểm duyệt).

---

## 1. Kiểm tra đủ tệp & nhật ký bàn giao

| Tệp | Tác tử | Dòng | Kích thước (bytes) | Trạng thái |
|---|---|---:|---:|---|
| `staging\docs\index.html` | `@page_designer` | 167 | 19,898 | Đạt |
| `staging\docs\privacy.html` | `@page_designer` | 106 | 11,910 | Đạt |
| `NOTES_swarm2_page_designer.md` | `@page_designer` | 7 | 2,195 | Đạt — dòng cuối `XONG 10:03` |
| `staging\docs\README_063.md` | `@doc_writer` | 86 | 12,264 | Đạt |
| `staging\docs\YomiHub-0.6.3-changelog.md` | `@doc_writer` | 146 | 19,890 | Đạt |
| `NOTES_swarm2_doc_writer.md` | `@doc_writer` | 52 | 9,663 | Đạt — dòng cuối `XONG 10:04` |

Thư mục `audit\audit-0.6.3\antigravity\staging\docs\` chỉ chứa đúng 4 tệp giao nộp nêu trên; không có tệp lạ phát sinh.

---

## 2. Tiêu chí 1 — Kiểm tra link tải & tên tệp phát hành `v0.6.3`

Đã kiểm tra toàn bộ URL trong `index.html`, `README_063.md` và `YomiHub-0.6.3-changelog.md`:

- **Nút tải chính (`releases/latest`):** có mặt trong `staging\docs\index.html` và `staging\docs\README_063.md`, trỏ đúng `https://github.com/kiritokmn1403/YomiHub-Project/releases/latest`.
- **18/18 tệp chuẩn dưới `https://github.com/kiritokmn1403/YomiHub-Project/releases/download/v0.6.3/<tên tệp>`:**
  - Android 7.0+: `YomiHub-0.6.3-arm64-v8a.apk`, `YomiHub-0.6.3-armeabi-v7a.apk`, `YomiHub-0.6.3-x86_64.apk`
  - Android 6.0: `YomiHub-0.6.3-android6-arm64-v8a.apk`, `YomiHub-0.6.3-android6-armeabi-v7a.apk`, `YomiHub-0.6.3-android6-x86_64.apk`
  - Android TV: `YumiHub-Android-TV-0.6.3-arm64-v8a.apk`, `YumiHub-Android-TV-0.6.3-armeabi-v7a.apk`, `YumiHub-Android-TV-0.6.3-x86_64.apk`
  - Windows 10/11 x64: `YomiHub-0.6.3-windows-x64-Setup.exe`, `YomiHub-0.6.3-windows-x64.appxbundle`, `YomiHub-0.6.3-windows-x64.zip`, `YomiHub-0.6.3-windows-x64-full.zip`
  - Hỗ trợ & kiểm tra: `YomiHub-RootCA.cer`, `Install-YomiHub.bat`, `Install-YomiHub.ps1`, `SHA256SUMS-0.6.3.txt`, `YomiHub-0.6.3-changelog.md`
- **`data-pat` trong `index.html`:** cả 18 thẻ `a.dl` khớp 100% giữa `data-pat` (khi thay `{v}` = `0.6.3`) và `href` tĩnh.
- **Không còn `0.6.2` trong link tải hay nhãn bản mới:** `0` lần xuất hiện `0.6.2` trong `index.html`, `privacy.html` và `README_063.md`; `0` link tải `0.6.2` trong `YomiHub-0.6.3-changelog.md` (chuỗi `0.6.2` trong changelog chỉ nằm ở mục so sánh `"So với 0.6.2"` / `"Compared to 0.6.2"`).

---

## 3. Tiêu chí 2 — Kiểm tra HTML & sự đồng nhất `index.html` ↔ `privacy.html`

- **HTML hợp lệ:** kiểm tra cân bằng thẻ (loại trừ void tags) và thực thể `&` cho kết quả `errs: []`, `rawAmp: []` trên cả `index.html` và `privacy.html`.
- **Đồng nhất hệ thiết kế:**
  - Khối `<style>` (CSS, bảng màu sáng/tối, phông chữ), cấu trúc `<footer>` và 5 đường dẫn `assets/` (`favicon.ico`, `favicon-32.png`, `icon-192.png`, `apple-touch-icon.png`, `icon-512.png`, đều có thật trong `docs\assets\`) **trùng khớp 100%** giữa hai trang.
  - Thanh `<nav class="nav">` có liên kết qua lại đầy đủ (`index.html` ↔ `privacy.html`, cùng `#tai-ve` / `index.html#tai-ve`).
- **Script gốc của `index.html`:** phần `<script>` tự gọi API `releases/latest` của GitHub để cập nhật liên kết tải được **giữ nguyên hoàn toàn** so với `docs\index.html` gốc.
- **Nội dung mới trên `privacy.html`:** cập nhật ngày `20/11/2026`; bổ sung mục **2. Tủ Sách Cá Nhân** (và bản tiếng Anh **1. Personal Bookshelf**) nêu rõ:
  - Dữ liệu lưu cục bộ trên máy (hộp Hive `yomihub_bookshelf` và bộ nhớ nội bộ ứng dụng); quét camera xử lý trên thiết bị.
  - Sao lưu đám mây / xuất nhập CSV chỉ chạy khi người dùng tự bật/chọn (`backupBookshelf`).
  - Tra cứu trực tuyến chỉ gửi duy nhất mã ISBN tới Google Books (`googleapis.com`) và Open Library (`openlibrary.org`), kèm ghi chú không có trên YumiHub Android TV.

---

## 4. Tiêu chí 3 — Kiểm tra đối chiếu tính năng thật trong `overlay\` (không bịa tính năng)

Đối chiếu toàn bộ 9 hạng mục 0.6.3 và các tính năng liệt kê trong 4 tệp `staging\docs\` với mã nguồn thật và bằng chứng grep trong `NOTES_swarm2_doc_writer.md`:

1. **Tủ Sách Cá Nhân:** xác nhận có thật tại `overlay\lib\yomihub\bookshelf\` (`bookshelf_store.dart` với `boxName = 'yomihub_bookshelf'`, `maxRecent = 6`, `googleapis.com/books/v1/volumes`, `openlibrary.org/api/books`, `exportCsv`; `bookshelf_models.dart`, `bookshelf_logic.dart`, `bookshelf_setting_tile.dart`, `ui\bookshelf_*.dart`), nút cạnh `/booru` và ẩn trên Android TV tại `main_screen.dart` (dòng 65–66, 781–783, 966–972), `router.dart` (dòng 206–207), `feature_toggle_screen.dart` (dòng 254, 274), công tắc sao lưu tại `yomi_backup_extras.dart` (dòng 91) và `data_and_storage.dart` (dòng 563–566). Các huy hiệu (`Đã có`, `Có bản thường`, `chưa Limited`, `Chưa mua`) và thẻ phụ kiện (`Postcard`, `Poster`, `Standee`, `Nguyên Seal`) khớp `ui\bookshelf_dialogs.dart` / `bookshelf_models.dart`.
2. **Tự chuyển qua Tor khi trang bị chặn:** xác nhận tại `overlay\lib\yomihub\vpn\auto_tor.dart` (`YomiAutoTor`, `prefKey = 'autoTorOnBlock'`), `vpn_screen.dart` (dòng 353–360), `services\http\m_client.dart` (`YomiAutoTorClient`), `eval\mihon\service.dart` (`YomiMes.setJvmAutoTor`) và `overlay\android\app\src\main\kotlin\com\kodjodevf\mangayomi\YomiVpn.kt` (`YomiAutoTorSelector`).
3. **Tor không tính thời gian treo nền là kẹt:** xác nhận `TorStallTracker.pauseGap` tại `tor_fallback.dart` (dòng 104–140) và `vpn_service.dart` (dòng 262–266).
4. **Ảnh bìa HTML chuyển qua Tor:** xác nhận tại `overlay\lib\modules\widgets\custom_extended_image_provider.dart` (dòng 542–552: `YomiAutoTor.remember(resolved.host, 'trang HTML thay vì ảnh')`).
5. **Dấu hợp nhất & chọn nguồn trên danh sách chương:** xác nhận tại `overlay\lib\modules\manga\detail\manga_detail_view.dart` (dòng 119–236: `_mergedMark` `'Đã hợp nhất · {p0} nguồn'`, `DropdownButtonFormField` `'Nguồn đọc'` và `'Đọc từ tiện ích trong bộ hợp nhất'`).
6. **Giao diện `"YomiHub New Version"` thích ứng:** xác nhận `Mv2AdaptiveNavShell`, `Mv2AdaptiveRail`, `Mv2AdaptiveGrid`, D-pad focus và `mv2RailExpanded` tại `overlay\lib\yomihub\ui\mangayomi_v2\mv2_adaptive.dart` và `overlay\lib\modules\main_view\main_screen.dart` (dòng 2, 538–575).
7. **Gợi ý lỗi thân thiện:** xác nhận tại `overlay\lib\yomihub\extensions\ext_errors.dart` (dòng 100–113).
8. **+46 liên kết Dự án GitHub:** xác nhận tại `overlay\lib\yomihub\about\github_projects.dart` (từ dòng 1727 có đúng `46` URL bổ sung 0.6.3 duy nhất).
9. **+228 chuỗi dịch × 18 ngôn ngữ cốt lõi:** xác nhận trong `overlay\assets\yomihub_i18n\` có `18` tệp đạt `1,955` khóa (`+228` so với mốc `1,727`) và `48` tệp ở mốc `1,727` khóa, cùng `67` tệp `.arb` trong `overlay\lib\l10n\`.
- **Nền tảng & các tính năng giữ lại:** Android TV ghi đúng loại bỏ `Comic, Novel, Google Play Books, Booru, Tủ Sách Cá Nhân`; Windows ghi `Windows 10/11 x64`; các tính năng giữ/bổ sung khác (`SponsorBlock`, `novel_translate.dart`, `anti_fingerprint.dart`, `savior.dart`, `YomiBluetooth.kt`, `cloud_backup_service.dart`, `yomi_trackers.dart`, `browser_screen.dart`, `speedtest_screen.dart`) đều có mã nguồn thật trong `overlay\`.

---

## 5. Tiêu chí 4 — Kiểm tra mẫu `YomiHub-0.6.3-changelog.md`

- Đúng mẫu `audit\audit-0.6.2\release\YomiHub-0.6.2-changelog.md`: tiêu đề `# YomiHub 0.6.3 (0.6.3+56)`, phần `## 🇻🇳 Tiếng Việt` trước, `## 🇬🇧 English` sau, cuối cùng là bảng `## 📦 Tệp phát hành / Release Assets (v0.6.3)`.
- Có đủ mục **So với 0.6.2: Tính năng mới / Lỗi đã sửa** (và bản **Compared to 0.6.2**), đầy đủ cả 9 nhóm thay đổi của 0.6.3 và tóm tắt gói `output/0.6.3/`.
- Không có `<<placeholder>>`; không lộ phần `"bằng chứng grep"` nội bộ vào tệp changelog (chỉ nằm riêng trong `NOTES_swarm2_doc_writer.md`).

---

## 6. Ghi nhận nhỏ ngoài tệp giao nộp (không chặn)

- Trong `NOTES_swarm2_doc_writer.md` (dòng 33), tác giả ghi chú cá nhân `"tổng 781 URL trong yomiGithubProjects"`, trong khi tệp `github_projects.dart` có 984 chuỗi `http(s)://` / 698 URL duy nhất; con số 781 này không xuất hiện trong `README_063.md` hay `YomiHub-0.6.3-changelog.md` (cả hai tệp giao nộp chỉ nêu chính xác `+46` liên kết).
