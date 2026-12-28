# Kiến trúc dự án YomiHub

## Tổng quan
- **YomiHub** (Android: "YomiHub"; Android TV: "YumiHub Android TV"; Windows: "YomiHub") là ứng dụng Flutter đọc truyện tranh, xem phim/anime, đọc tiểu thuyết, Google Play Sách nhúng và Booru, xây dựng trên nhân **Mangayomi** (kodjodevf/mangayomi).
- Package Android `com.yomihub.app` (activity gốc vẫn là `com.kodjodevf.mangayomi.MainActivity`). Phiên bản: `pubspec.yaml` `x.y.z+N` (0.7.5+10070); APK tách ABI có versionCode = N + 1000 (armv7) / 2000 (arm64) / 4000 (x86_64), ví dụ arm64 bản 0.7.5 là 12070.
- Nền tảng: Android 7.0+ (APK thường), Android 6.0 (APK `android6` riêng, dựng ở `build23`, minSdk 23), Android TV (cờ `IS_TV_BUILD=true`, bỏ Comic/Novel/Google Play Books/Booru), Windows 10/11 x64. Windows 7/8/x86 không khả thi với Flutter/Isar hiện tại.

## Mã nguồn: nền + overlay
| Lớp | Vị trí | Vai trò |
|---|---|---|
| Nền upstream | `src/mangayomi` (+ `src/mangayomi-0.9.95`, `src/v0.9.7`, `src/BASE_VERSION.txt`) | Mã Mangayomi gốc, chỉ để đối chiếu |
| Thay đổi riêng | `overlay/` (cùng cây với dự án Flutter: `lib/`, `android/`, `windows/`, `assets/`, `test/`, `pubspec.yaml`, `rust_builder/`, `packages/`) | **Nguồn duy nhất được sửa** |
| Bản dựng | `D:\yh\build\mangayomi` (Android/TV), `D:\yh\buildwin\mangayomi` (Windows), `D:\yh\build23\mangayomi` (Android 6) | Nền + overlay đồng bộ bằng `sync_<ver>.ps1` / `Sync-Overlay`; không sửa trực tiếp |

## Các khối chính trong `overlay/lib`
- `main.dart`, `router/`, `providers/`, `models/` (Isar: `Manga`, `Chapter`, `Settings`… – `settings.dart` có `showNSFW=false` mặc định), `repositories/`, `services/` (`http/m_client.dart` – HTTP qua rhttp, proxy VPN, giải Cloudflare), `eval/` (bộ chạy tiện ích: `mihon/` (APK qua JVM bridge/ApkBridge), JavaScript (QuickJS), Dart, Kotatsu, vBook, LNReader, IReader, Aidoku), `modules/` (anime, manga, novel, library, browse, updates, history, more, webview, tracker_library…), `utils/log/logger.dart` (Nhật ký ứng dụng – nhãn `[YH ver (build) • thiết bị, Android x (SDK n)]`), `l10n/`.
- `lib/yomihub/` – toàn bộ tính năng riêng YomiHub: `vpn/` (Tor, WARP, WireGuard, VPN Gate, DoH, fallback cầu nối), `cloudflare/`, `cloudscraper/`, `browser/`, `scanner/` (Web Scanner), `repos/` (kho tiện ích, `repo_discovery.dart` gợi ý kho), `extensions/`, `kotatsu/`, `vbook/`, `ireader/`, `merge/` (Hợp nhất tiện ích), `backup/` + `cloud/` (sao lưu, Google Drive OAuth `google_oauth_config.dart`, OneDrive, Dropbox, Telegram, Rclone), `booru/`, `playbooks/` (Google Play Sách), `player/`, `reader/`, `ebook/`, `library/` (`library_chapter_stats.dart`), `share/` (AirDrop & Quick Share), `health/` (Health Connect), `trackers/`, `update/` (kiểm tra cập nhật nhiều nguồn, `apk_variant_picker.dart`), `splash/`, `ui/` (giao diện Cũ/Mới, Shiori, Liquid Glass), `i18n/`, `perf/`, `a6/` (vá Android 6), `win/` (chẩn đoán Windows), `about/` (`github_projects.dart`), `features/` (bật/tắt nhóm tính năng)…
- Native Android (Kotlin) trong `overlay/android/app/src/main/kotlin/com/kodjodevf/mangayomi/` (`MainActivity.kt`, `YomiVpn.kt`, `YomiTunnels.kt`…); Windows runner trong `overlay/windows/`.
- Bản dịch: `overlay/assets/yomihub_i18n/*.json` – 66 tệp ngôn ngữ, mỗi chuỗi `tr()` mới phải có đủ 66 tệp.
- Lưu trữ: CSDL **Isar** (ghi qua hàng đợi `db_write_queue.dart`), Hive (`yomihub_prefs`, `yomihub_booru`…).

## Hệ sinh thái liên quan
- **Kiritokmn Extension Repo** (`D:\A.I Project\A.I Project - Extension Repo\Kiritokmn - Extension Repo`, GitHub `kiritokmn1403/Kiritokmn---Extension-Repo`): 196 nguồn JS trong `sources/`, dựng `npm run build` → `repo/index.json` + bản mangayomi/vbook/lnreader/yomihub; test `node .build/test/<nguồn>.mjs`. YomiHub chỉ tự thêm kho, tiện ích cập nhật từ kho.
- Trang chủ + chính sách quyền riêng tư: website ở repo riêng YomiHub-Project/Yomi-Website; `docs/` trong repo này chỉ còn chuyển hướng và `privacy.html` (giữ URL cũ cho Google OAuth).
- Google Cloud project `yomihub` (OAuth Desktop + TV/Limited Input, Drive API, "In production").
- Kênh phát hành: GitHub Releases (chính), Google Drive ×3, MediaFire ×3 (phụ – trình kiểm tra cập nhật đọc lần lượt), APKPure (`com.yomihub.app`).

## Bổ sung 15/12/2026 (0.7.3)
- **Trình đọc** (`lib/modules/manga/reader/reader_view.dart`): khi danh sách trang rỗng (`pages.isEmpty`, bộ nạp trước `ChapterPreloadManager` rỗng) hiện khung `_yhEmptyPagesView` + nút quay lại; mọi chỉ số trang đi qua `_yhPageIndexAt` / `utils/reader_page_index_math.dart` (kẹp biên, kể cả chế độ hai trang). Chương rỗng không tự nạp chương kế.
- **QuickJS** (`lib/eval/javascript/qjs_promise_safe.dart`): chờ Promise bằng `Timer.periodic` (độ sâu ngăn xếp O(1)) thay vòng poll đệ quy của `flutter_qjs` – nối trong `eval/javascript/service.dart`, `eval/lnreader/service.dart`. Lý do: Windows stack 1 MB tràn khi tiện ích JS chạy lâu (RoPhim qua Tor).
- **Mạng trình phát** (`lib/yomihub/player/player_net.dart`, `http2_proxy.dart`): cầu HTTP/2 cục bộ `/yh_h2` tự dùng cho host chỉ nhận h2 (403 với HTTP/1.1, vd. `streamc.xyz`); bỏ kiểm chứng chỉ chỉ với host trong danh sách cho phép.
- **Ghi vị trí xem** (`repositories/chapter_repository.dart`, `anime_player_controller_provider.dart`): mỗi 3 s qua hàng đợi `writeTxnQ` + `put` bất đồng bộ (không `putSync` trên isolate UI).
- **TV:** `kIsTvBuild` (bản YumiHub Android TV, dart-define `IS_TV_BUILD`) chặn cứng Comic/Novel/Play Books/Booru; `isTv` (APK điện thoại chạy trên TV) bật bố cục chỉ phim nhưng `animeOnlyTvModeProvider` có công tắc "Anime-only TV layout" làm lối thoát cố ý khi nhận nhầm TV (`main_view/providers/tv_mode_provider.dart`). Router chặn route không phải phim theo `(kIsTvBuild || isTv)`.
- **Nhật ký:** kho tiện ích chết ghi 1 dòng/ngày (`yomihub/repos/dead_repos.dart`), cảnh báo thiếu bộ nhớ theo mức `onTrimMemory` (`yomihub/perf/perf_watchdog.dart`), lỗi nguồn 1 dòng không stack native.
- **Nhật ký cài tiện ích (0.7.5):** mọi đường cài hoặc cập nhật tiện ích do người dùng bấm (kho, Kotatsu, IReader, vBook mã hoá) khi thất bại đều gọi `YomiExtInstallLog.failed` / `failedNamed` (`yomihub/extensions/ext_install_log.dart`), ghi một dòng `[Cài tiện ích] …` gồm tên, ngôn ngữ, bộ chạy, phiên bản, kho và lý do. `fetchItemSourcesList` kiểm tiện ích đã có trong máy thật chưa rồi mới coi là xong.
