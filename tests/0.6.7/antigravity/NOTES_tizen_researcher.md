# Nhật ký tiến độ — @tizen_researcher (YomiHub 0.6.7 - Phần D1)

## Bước 1 (26/11/2026 21:27) — Đọc tài liệu bắt buộc & `overlay/pubspec.yaml`
- Đã đọc: `audit/audit-0.6.7/coordination/BRIEF_COMMON_067.md`, `audit/audit-0.6.7/antigravity/BRIEF_antigravity_067_r1.md`, `A.I Brain - Second Brain/01_architecture_kien_truc.md`, `04_technical_lesson_bai_hoc_ky_thuat.md`, `07_performance_rules_cac_quy_tac_thuc_hien.md`, `TECHNICAL_UPDATE_NOTES.md` (dòng 3999–4071).
- Đã đọc toàn bộ `overlay/pubspec.yaml` (dòng 1–211): ghi nhận phiên bản `0.6.6+60`, `sdk: ^3.13.4`, toàn bộ `dependencies`, `dependency_overrides` và `dev_dependencies`.
- Đang chuyển sang Bước 2: kiểm chứng mã nguồn TV/Backup/ApkBridge trong `overlay/` và tra cứu tài liệu chính thức Samsung Developer / Tizen / `flutter-tizen`.

## Bước 2 (26/11/2026 21:31) — Kiểm chứng nguồn chính thức & cấu trúc sao lưu/cầu nối
- Đã truy vấn `github.com/flutter-tizen/flutter-tizen` (README, tags, releases) và `github.com/flutter-tizen/plugins` (README, danh sách thư mục `packages/`).
  - `flutter-tizen` chỉ hỗ trợ Smart TV từ **Tizen 6.0 (2021) trở lên** (loại hoàn toàn TV 2018 Tizen 4.0, 2019 Tizen 5.0, 2020 Tizen 5.5).
  - Tag mới nhất của `flutter-tizen`: `3.47.5-tizen.1.0.2` (13/11/2026); trong khi YomiHub dùng Flutter `3.47.6` / Dart `3.13.5` (`A.I Brain - Second Brain/06_tools_used_cong_cu_su_dung.md:14`).
- Đã đọc `overlay/lib/utils/platform_utils.dart`, `overlay/lib/yomihub/features/feature_toggle_screen.dart`, `overlay/lib/modules/more/data_and_storage/providers/backup.dart`, `overlay/lib/yomihub/backup/yomi_backup_extras.dart`, `overlay/lib/yomihub/mes/yomi_mes.dart`:
  - `kIsTvBuild` ở `overlay/lib/utils/platform_utils.dart:31`.
  - Bản sao lưu `.backup` là tệp ZIP chứa tệp JSON `<name>.backup.db` (`backup.dart:245-261`) với các khóa `"version": "2"`, `"manga"`, `"categories"`, `"chapters"`, `"history"`, `"yomihub"`, v.v.
  - Đang tiếp tục tách nội dung chi tiết từ `developer.samsung.com/smarttv` (Web Engine, TV Model Groups, AVPlay, Tizen Studio/VS Code Extension) và rà từng gói trong `overlay/pubspec.yaml`.

## Bước 3 (26/11/2026 21:36) — Hoàn tất kiểm chứng Samsung TV 2018–2026, `flutter-tizen/plugins` và Tizen SDK
- Đã trích xuất trực tiếp bảng từ `https://developer.samsung.com/smarttv/develop/specifications/web-engine-specifications.html` và `https://developer.samsung.com/smarttv/develop/specifications/tv-model-groups.html`:
  - 2018 (Tizen 4.0 / Chromium M56) → 2019 (5.0 / M63) → 2020 (5.5 / M69) → 2021 (6.0 / M76) → 2022 (6.5 / M85) → 2023 (7.0 / M94) → 2024 (8.0 / M108) → 2025 (9.0 / M120) → 2026 (10.0 / M130).
- Đã kiểm tra mã nguồn `overlay/lib/` đối chiếu toàn bộ 66 gói trong `overlay/pubspec.yaml` với 38 thư mục trong `github.com/flutter-tizen/plugins/tree/main/packages`:
  - `isar_community` + `isar_community_flutter_libs`, `rhttp` (vendored trong `overlay/lib/services/http/rhttp/`, gọi `rust_lib_mangayomi`/`flutter_rust_bridge`), `media_kit*`, `flutter_qjs`, `d4rt`, `file_picker`, `share_plus`, `flutter_web_auth_2`, `window_manager`, `desktop_webview_window`, `m_extension_server`, `mobile_scanner`, `hive_flutter` đều KHÔNG có bản Tizen trong `flutter-tizen/plugins` (hoặc như `flutter_inappwebview_tizen` thiếu `HeadlessInAppWebView` và `CookieManager.getCookies`/`setCookie`).
  - Ghi nhận `workmanager` và `dart_eval` KHÔNG có mặt trong `overlay/pubspec.yaml` (dùng `d4rt: ^0.2.4`).
- Đã kiểm tra `https://download.tizen.org/sdk/Installer/` (tizen-studio_6.1 và tizen-sdk_10.0) và `https://developer.samsung.com/smarttv/develop/guides/user-interaction/remote-control.html` (các mã phím remote, chuẩn bị gửi cho `@tizen_builder`).
- Đang hoàn thiện chốt ràng buộc Tizen 4.0 gửi `@tizen_builder` và viết `TIZEN_PLAN_067.md`.

## Bước 4 (26/11/2026 21:38) — Gửi ràng buộc Tizen 4.0 cho `@tizen_builder` & hoàn tất `TIZEN_PLAN_067.md`
- Đã gửi thông điệp chi tiết ràng buộc Tizen 4.0 (Chromium M56, ES5/ES2015, cấm CSS flex `gap`, `config.xml`, remote keyCodes, AVPlay/HTML5, schema `.backup`) tới `@tizen_builder` trên message board.
- Đã tạo hoàn chỉnh `audit/audit-0.6.7/antigravity/TIZEN_PLAN_067.md` phủ đủ 7 mục nhiệm vụ D1, rà toàn bộ các gói trong `overlay/pubspec.yaml` với `file:line`, và đính kèm nguồn chính thức truy cập ngày 26/11/2026.
- Chuẩn bị kiểm tra lại 2 tệp sở hữu, rồi báo `@verifier` và `@coordinator [done]`.
