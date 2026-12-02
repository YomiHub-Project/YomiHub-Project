# Kế hoạch & Nghiên cứu Samsung TV Tizen 2018+ — YomiHub 0.6.7 (Phần D1)

- **Ngày thực hiện & truy cập nguồn chính thức:** 26/11/2026
- **Tác nhân phụ trách:** `@tizen_researcher`
- **Phạm vi mục tiêu:** YomiHub cho Samsung Smart TV chạy Tizen OS từ đời **2018 trở đi**, chỉ giữ **Phim & Điện ảnh** (tương tự chế độ `IS_TV_BUILD` / "YumiHub Android TV" tại `overlay/lib/utils/platform_utils.dart:31`, bỏ Comic, Novel, Google Play Books, Booru và Tủ Sách).

---

## 1. Bảng đối chiếu đời Samsung Smart TV (2018–2026) ↔ Tizen OS ↔ Web Engine

Nguồn kiểm chứng trực tiếp ngày 26/11/2026:
- Samsung Developers — *Web Engine Specifications*: https://developer.samsung.com/smarttv/develop/specifications/web-engine-specifications.html
- Samsung Developers — *TV Model Groups*: https://developer.samsung.com/smarttv/develop/specifications/tv-model-groups.html

| Đời TV Samsung | Nhóm mẫu tại Seller Office | Phiên bản Tizen OS | Web Engine | Phiên bản Chromium | SDK TV Extension khuyến nghị | Ghi chú cho YomiHub |
|---|---|---|---|---|---|---|
| **2018** | `18TV_PREMIUM`, `18TV_STANDARD1..3` | **Tizen 4.0** | Chromium | **M56** | TV Extension 4.0+ | **Mốc tối thiểu** theo yêu cầu 0.6.7; thiếu `async/await` ổn định, thiếu `{...obj}`, `?.`, `??`, CSS flex `gap`, `DecompressionStream` |
| **2019** | `19TV_PREMIUM`, `19TV_STANDARD`, `19TV_BASIC1..2` | **Tizen 5.0** | Chromium | **M63** | TV Extension 5.0+ | Không chạy được `flutter-tizen` |
| **2020** | `20TV_PREMIUM`, `20TV_STANDARD`, `20TV_BASIC1..2` | **Tizen 5.5** | Chromium | **M69** | TV Extension 5.5+ | Không chạy được `flutter-tizen` |
| **2021** | `21TV_PREMIUM1..3`, `21TV_STANDARD1`, `21TV_BASIC1` | **Tizen 6.0** | Chromium | **M76** | TV Extension 6.0+ | **Mốc tối thiểu** của `flutter-tizen` |
| **2022** | `22TV_PREMIUM1..5`, `22TV_STANDARD1`, `22TV_BASIC1..3` | **Tizen 6.5** | Chromium | **M85** | TV Extension 6.5+ | Hỗ trợ cả `.wgt` và `flutter-tizen` |
| **2023** | `23TV_PREMIUM1..5`, `23TV_STANDARD1`, `23TV_BASIC1..3` | **Tizen 7.0** | Chromium | **M94** | TV Extension 7.0+ | Hỗ trợ cả `.wgt` và `flutter-tizen` |
| **2024** | `24TV_PREMIUM1..6`, `24TV_STANDARD1..3`, `24TV_BASIC2..4` | **Tizen 8.0** | Chromium | **M108** | TV Extension 8.0+ | Hỗ trợ cả `.wgt` và `flutter-tizen` |
| **2025** | `25TV_PREMIUM1..4`, `25TV_STANDARD1`, `25TV_BASIC1..3` | **Tizen 9.0** | Chromium | **M120** | TV Extension 9.0+ | Hỗ trợ cả `.wgt` và `flutter-tizen` |
| **2026** | `26TV_PREMIUM1..2,5`, `26TV_STANDARD1`, `26TV_BASIC1..2,5` | **Tizen 10.0** | Chromium | **M130** | TV Extension 10.0+ | Hỗ trợ cả `.wgt` và `flutter-tizen` |

*(Đối chiếu tham khảo đời cũ hơn từ cùng trang Web Engine Specifications: 2017 = Tizen 3.0 / Chromium M47; 2015–2016 = Tizen 2.3–2.4 / WebKit r152340).*

---

## 2. Kiểm chứng `flutter-tizen` so với YomiHub

Nguồn kiểm chứng ngày 26/11/2026:
- Repository `flutter-tizen/flutter-tizen`: https://github.com/flutter-tizen/flutter-tizen (`README.md`, `releases`, `tags`)
- Tài liệu dự án: `A.I Brain - Second Brain/06_tools_used_cong_cu_su_dung.md:14`, `overlay/pubspec.yaml:5-8`

| Hạng mục | `flutter-tizen` (chính thức) | YomiHub hiện tại | Kết luận tương thích |
|---|---|---|---|
| **Smart TV được hỗ trợ** | **Tizen 6.0 (2021) trở lên** (`README.md` dẫn trực tiếp bảng `tv-model-groups.html`) | Yêu cầu chủ dự án: **TV đời 2018 trở lên (Tizen 4.0+)** | **KHÔNG ĐẠT** phủ đời TV 2018–2020 (Tizen 4.0, 5.0, 5.5). Galaxy Watch cũ dùng 3.16.2 cho Tizen 5.5, không áp dụng cho TV. |
| **Phiên bản Flutter** | Tag phát hành mới nhất: **`3.47.5-tizen.1.0.2`** (13/11/2026), bám commit Flutter upstream `6a19cca56475dbfba1478ee68d7bd0c2ef891da1` (Flutter **3.47.5**, 17/09/2026). Có PR mở #852/#848 nâng lên 3.50.x; nhánh `master` ghi `058e0af2c2` (3.44.8). | **Flutter 3.47.6 / Dart 3.13.5** (`06_tools_used_cong_cu_su_dung.md:14`), `environment.sdk: ^3.13.4` (`overlay/pubspec.yaml:8`). | Phiên bản Flutter/Dart gần khớp (chênh 1 bản vá `3.47.5` vs `3.47.6`), nhưng **tầng plugin native** mới là điểm gãy chính (mục 3 bên dưới). |
| **Kiến trúc đóng gói** | `.tpk` (host C#/C++ nhúng Flutter engine + plugin Tizen C++/C#) | Android `.apk`, Windows `.exe`/`.appxbundle` | Tệp `.tpk` không chạy trên TV 2018–2020; với TV 2021+, vẫn phải bỏ/thay hầu hết plugin lõi của YomiHub. |

---

## 3. Rà soát toàn bộ gói trong `overlay/pubspec.yaml` đối chiếu với `flutter-tizen/plugins`

Nguồn đối chiếu ngày 26/11/2026:
- `overlay/pubspec.yaml` (dòng 1–211, phiên bản `0.6.6+60`)
- Danh sách 38 gói chính thức trong `https://github.com/flutter-tizen/plugins/tree/main/packages` (`README.md` và API GitHub `/contents/packages`).
- Ghi chú các gói được nhắc trong mô tả rà soát nhưng **không có** trong `overlay/pubspec.yaml`:
  - `workmanager`: **không tồn tại** trong `overlay/pubspec.yaml` (kiểm tra `git grep workmanager overlay/` = 0 kết quả).
  - `dart_eval`: **không dùng** trong `overlay/pubspec.yaml`; YomiHub dùng **`d4rt: ^0.2.4`** (`overlay/pubspec.yaml:102`).
  - `rhttp`: không đứng thành gói pub riêng trong `pubspec.yaml` mà được **nhúng nội bộ** tại `overlay/lib/services/http/rhttp/` và gọi xuống thư viện Rust qua `rust_lib_mangayomi` (`overlay/rust_builder/`) + `flutter_rust_bridge: ^2.13.0` (`overlay/lib/services/http/m_client.dart:25-28`).

### 3.1. Nhóm gói trọng yếu (tính năng lõi & native)

| Gói trong `overlay/pubspec.yaml` (dòng) | Vai trò & tệp tham chiếu chính trong `overlay/` | Hỗ trợ trên `flutter-tizen/plugins`? | Tác động nếu dựng `.tpk` Tizen 6.0+ & hướng xử lý |
|---|---|---|---|
| `isar_community: ^3.3.2` + `isar_community_flutter_libs: ^3.3.2` (`:39-40`) | Toàn bộ CSDL cục bộ (`Manga`, `Chapter`, `History`, `Category`, `Source` — `overlay/lib/main.dart:42`, `overlay/lib/models/*.dart`) | **KHÔNG** (cần `libisar.so` native C++/Rust cho từng ABI; không có bản phát hành cho Tizen) | **Gãy toàn bộ app** nếu không thay bằng `sqflite_tizen` / Hive thuần Dart / tự biên dịch chéo `libisar.so` cho Tizen ARMv7/ARM64/x86. |
| `rhttp` (nội bộ) + `flutter_rust_bridge: ^2.13.0` + `rust_lib_mangayomi` (`:80-82`) | Tầng HTTP chính (`overlay/lib/services/http/m_client.dart:25-28`), máy chủ/runner Aidoku Wasm (`overlay/lib/eval/aidoku/src/interpreter/rust_runner.dart`) | **KHÔNG** (không có target Tizen sẵn trong `cargokit`/`flutter-tizen/plugins`) | Phải vô hiệu hoá `rhttp` / fallback hoàn toàn sang `dart:io` `HttpClient` + `package:http`, hoặc tự biên dịch chéo Rust cho Tizen toolchain (GCC 9.2–14.2 tuỳ đời SDK). |
| `media_kit`, `media_kit_video`, `media_kit_libs_video` (`:52-63`, fork `Schnitzel5/media-kit`) | Trình phát video chính (`overlay/lib/main.dart:87`, `overlay/lib/modules/anime/anime_player_view.dart`) | **KHÔNG** (xác nhận bởi maintainer `flutter-tizen/plugins#777` ngày 2024: không hỗ trợ `media_kit` / `libmpv`) | Phải viết lại toàn bộ player bằng **`video_player_tizen`** hoặc **`video_player_avplay`**. Lưu ý: `video_player_avplay` không chạy trên TV Emulator, chỉ hỗ trợ `Cookie`/`User-Agent`, và `drmplay` đòi Partner Certificate của Samsung (`packages/video_player_avplay/README.md`). |
| `flutter_inappwebview` (`:33-37`, fork `kodjodevf`) | Giải Cloudflare, WebView nội bộ, Aidoku JS (`overlay/lib/main.dart:38`, `overlay/lib/eval/aidoku/src/interpreter/js_manager.dart:5-6`) | **CÓ MỘT PHẦN** (`flutter_inappwebview_tizen: ^0.3.1`, non-endorsed) | **Thiếu phần cốt lõi**: README `flutter_inappwebview_tizen` ghi rõ **KHÔNG hỗ trợ** `HeadlessInAppWebView`, `CookieManager.getCookie`/`setCookie`, `InAppBrowser`, JS channels/user scripts. Vì YomiHub dùng `HeadlessInAppWebView` + `CookieManager` (`js_manager.dart:299-438`), giải Cloudflare & Aidoku WebView sẽ hỏng. |
| `flutter_qjs` (`:71-74`, fork `kodjodevf`) | Chạy tiện ích JS Mangayomi, vBook, LNReader (`overlay/lib/eval/javascript/service.dart:4`, `overlay/lib/eval/lnreader/service.dart:3`) | **KHÔNG** (dùng C QuickJS qua `dart:ffi`, không có mục tiêu Tizen) | Toàn bộ tiện ích JS/vBook/LNReader không chạy được trừ khi tự biên dịch chéo `libquickjs.so` cho Tizen và viết lại bộ nạp thư viện động. |
| `d4rt: ^0.2.4` (`:102`) | Bộ thông dịch tiện ích Dart (`overlay/lib/eval/dart/service.dart:1`) | **Thuần Dart (có cảnh báo)** | Chạy được phần Dart thuần, nhưng `overlay/lib/eval/dart/bridge/m_provider.dart:7` có nhập kèm `flutter_qjs` nên vẫn vướng liên đới. |
| `m_extension_server` (`:112-116`, path `packages/m_extension_server`) | Cầu chạy tiện ích APK Mihon/Aniyomi (`overlay/lib/yomihub/mes/yomi_mes.dart:16`) | **KHÔNG** (`pubspec.yaml:40-51` chỉ khai báo `android/ios/linux/macos/windows`) | TV Tizen không có Dalvik/JVM nhúng; chỉ gọi được **ApkBridge** từ điện thoại/PC cùng mạng LAN qua HTTP (`YomiMes.remoteUrl`). |
| `hive: ^2.2.3` + `hive_flutter: ^1.1.0` (`:103-104`) | Lưu cấu hình YomiHub (`overlay/lib/main.dart`, `yomihub_prefs`, `yomihub_mes`...) | **KHÔNG CÓ gói riêng** (`hive` thuần Dart; `hive_flutter` gọi `path_provider`) | Chạy được nếu kèm `path_provider_tizen` hoặc gọi `Hive.init(dir)` bằng đường dẫn từ `path_provider_tizen`. |
| `path_provider: ^2.1.5` (`:47`) | Thư mục dữ liệu/tạm (`overlay/lib/main.dart`, `anime_player_view.dart`) | **CÓ** (`path_provider_tizen: ^2.3.3`, non-endorsed) | Phải thêm `path_provider_tizen` (cần `tizen_interop` và Flutter >= 3.38). |
| `file_picker: ^12.0.0` (`:45`) | Chọn tệp phụ đề/sao lưu/torrent (`subtitle_section_widget.dart`, `add_torrent.dart`) | **KHÔNG** | TV không có hộp thoại chọn tệp chuẩn như mobile/desktop; phải tắt hoặc thay bằng nhập qua LAN/HTTP/QR. |
| `permission_handler: ^12.0.1` (`:32`) | Xin quyền lưu trữ (`download_file_screen.dart`, `storage_provider.dart`) | **CÓ** (`permission_handler_tizen: ^1.4.7`, non-endorsed) | Trên TV, README ghi rõ quyền được cấp sẵn mặc định; khai báo `<privilege>` trong `tizen-manifest.xml`. |
| `mobile_scanner: ^7.0.1` (`:125`) + `zxing2: ^0.2.3` (`:126`) | Quét QR (`overlay/lib/yomihub/qr/qr_screen.dart`, `bookshelf_scan_screen.dart`) | `mobile_scanner`: **KHÔNG**; `zxing2`: **Thuần Dart** | Smart TV không có camera; phải tắt `mobile_scanner` trên Tizen (`zxing2` giữ nguyên hoặc ẩn tính năng quét). |
| `flutter_secure_storage: ^11.1.1` (`:46`) | Lưu mật khẩu sao lưu / token cloud (`backup_password_storage.dart`, `cloud_backup_service.dart`) | **CÓ** (`flutter_secure_storage_tizen: ^0.1.6`, non-endorsed) | Cần kiểm tra giới hạn phiên bản interface (`flutter_secure_storage` v11 vs `platform_interface: ^2.0.3` của bản Tizen). |
| `url_launcher: ^6.3.1` (`:30`) | Mở liên kết ngoài (`extension_detail.dart`, `about_screen.dart`) | **CÓ** (`url_launcher_tizen: ^2.1.9`, non-endorsed) | Cần privilege `appmanager.launch`; bảng tương thích ghi emulator/TV không có trình duyệt mặc định chuẩn nên có thể ném `PlatformException`. |
| `share_plus: ^13.0.0` (`:41`) | Chia sẻ tệp sao lưu/video (`anime_player_view.dart`, `detail_overflow_actions.dart`) | **KHÔNG** (không có trong `flutter-tizen/plugins/packages`) | Phải tắt trên Tizen (dùng LAN Share / QR thay thế). |
| `flutter_web_auth_2: ^4.1.0` (`:49`, override `3.x-without-v1`) | OAuth AniList/Sync (`sync_server.dart`, `anilist.dart`) | **KHÔNG** | Không dùng được Custom Tabs/WebAuth trên TV; trên TV phải đổi sang luồng Device Code hoặc nhập từ điện thoại. |
| `window_manager: ^0.5.1` (`:66`) | Quản lý cửa sổ desktop (`main.dart`, `anime_player_view.dart`) | **KHÔNG** | Chỉ dành cho desktop; có `tizen_window_manager` riêng nhưng TV chạy toàn màn hình nên phải bọc điều kiện tắt `window_manager` trên Tizen. |
| `desktop_webview_window` (`:86-90`) | WebView cửa sổ desktop (`main.dart`, `webview.dart`) | **KHÔNG** | Tắt trên Tizen. |
| `connectivity_plus: 6.1.4` (`:94`) | Kiểm tra mạng (`download_provider.dart`, `library_updater.dart`) | **CÓ** (`connectivity_plus_tizen: ^1.3.3`, non-endorsed) | Bảng `flutter-tizen/plugins` cảnh báo: *Returns incorrect connection status* trên một số cấu hình → nên bọc fallback. |
| `device_info_plus: ^13.2.0` (`:100`, override git) | Đọc thông tin thiết bị (`download_file_screen.dart`, `storage_provider.dart`) | **CÓ** (`device_info_plus_tizen: ^1.4.3`, non-endorsed) | Cần gỡ `dependency_overrides` git `kodjodevf/plus_plugins` nếu xung đột platform interface. |
| `package_info_plus: ^9.0.1` (`:31`, override git) | Đọc version app (`check_for_update.dart`, `download_file_screen.dart`) | **CÓ** (`package_info_plus_tizen: ^1.3.0`, non-endorsed) | Tương tự trên: kiểm tra xung đột `package_info_plus_platform_interface: ^4.1.0`. |
| `wakelock_plus: ^1.7.0` (`:111`) | Giữ sáng màn hình (`reader_view.dart`, `novel_reader_view.dart`) | **CÓ** (`wakelock_plus_tizen: ^2.1.5`, non-endorsed) | Hoạt động trên TV (`✔️`). |
| `flutter_tts: ^4.2.5` (`:117`) | Đọc TTS Novel (`novel_tts_service.dart`) | **CÓ** (`flutter_tts_tizen: ^1.8.0`, non-endorsed) | Không cần nếu bản TV bỏ Novel. |

### 3.2. Các gói còn lại trong `overlay/pubspec.yaml`

- **Nhóm không tương thích / chỉ nền tảng khác (phải tắt hoặc tách khỏi bản Tizen):**
  - Windows / Desktop / Apple only: `win32: ^6.3.0` (`:96`, `windows_protocol.dart`), `win32_registry: ^3.0.3` (`:97`), `flutter_discord_rpc_fork` (`:105-108`, `discord_rpc.dart`), `flutter_avif_ios: ^3.1.0` (`:24`) + `flutter_avif_platform_interface: ^3.1.0` (`:25`, `avif.dart`).
  - Mobile / cảm biến / phần cứng không có trên TV: `external_path: ^2.2.0` (`:44`, Android only, `local_directory_resolver.dart`), `screen_brightness: ^2.1.1` (`:91`, `mobile.dart`), `local_auth: ^3.0.1` (`:110`, `app_lock_screen.dart`/`security_screen.dart`), `app_links: ^7.0.0` (`:95`, `main.dart`).
  - FFI / Native toolchain: `ffi: ^2.1.5` (`:67`, `torrent_server_ffi.dart` — torrent native không có `.so` Tizen), `ffigen: ^22.0.0` (`:68`), `code_assets: ^2.0.0` (`:118`), `hooks: ^2.2.0` (`:119`), `native_toolchain_c: ^0.19.4` (`:120`).
- **Nhóm UI / tiện ích thuần Dart (chạy được trên `flutter-tizen`):**
  - Routing & state: `go_router: ^18.0.1` (`:15`), `flutter_riverpod: ^3.1.0` (`:16`), `riverpod_annotation: ^4.0.0` (`:17`), `freezed_annotation: ^3.0.0` (`:85`).
  - UI & hiển thị (lưu ý nhiều gói chỉ dùng cho Comic/Novel nên bản TV chỉ Phim & Điện ảnh không cần): `font_awesome_flutter: ^11.0.0` (`:21`), `flex_color_scheme: ^8.3.1` (`:22`), `extended_image: ^10.1.0` (`:23`), `photo_view: ^0.15.0` (`:26`), `grouped_list: ^6.0.0` (`:27`), `google_fonts: ^8.0.2` (`:29`), `draggable_menu: ^4.4.1` (`:38`), `bot_toast: ^4.1.3` (`:48`), `numberpicker: ^2.1.2` (`:50`), `cupertino_icons: ^1.0.9` (`:65`), `re_editor: ^0.10.0` (`:76`), `re_highlight: ^0.0.3` (`:77`), `json_view: ^0.4.2` (`:78`), `super_sliver_list: ^0.4.1` (`:79`), `flutter_html: ^3.0.0` (`:92`), `marquee: ^2.2.3` (`:101`), `table_calendar: ^3.2.0` (`:109`), `cupertino_ui: ^1.0.2` (`:121`), `qr_flutter: ^4.1.0` (`:123`).
  - Phân tích dữ liệu / HTTP / nén / mã hoá thuần Dart: `html: ^0.15.7` (`:18`), `xml: ^7.0.1` (`:19`), `collection: ^1.19.1` (`:20`), `intl: ^0.20.2` (`:28`), `xpath_selector_html_parser: ^3.0.1` (`:42`), `archive: ^4.3.0` (`:43`), `encrypt: ^5.0.3` (`:51`), `crypto: ^3.0.7` (`:64`), `http_interceptor: ^2.0.0` (`:69`), `js_packer: ^0.0.6` (`:70`), `http: ^1.6.0` (`:75`), `pseudom: ^1.0.1` (`:83`), `path: ^1.9.0` (`:84`), `convert: ^3.1.2` (`:93`), `protobuf: ^5.0.0` (`:98`), `fixnum: ^1.1.1` (`:99`), `image: ^4.10.1` (`:122`).
- **`dev_dependencies` (`:148-163`):** `flutter_test`, `build_runner`, `riverpod_generator`, `flutter_launcher_icons`, `isar_community_generator`, `flutter_lints`, `freezed`, `inno_bundle` (Windows installer), `protoc_plugin` (chỉ phục vụ build/gen lúc phát triển).

---

## 4. So sánh 2 phương án triển khai cho Samsung TV

| Tiêu chí | Phương án (a): `flutter-tizen` dựng `.tpk` từ mã YomiHub | Phương án (b): Tizen Web App `.wgt` (HTML/CSS/JS ES5/ES2015) |
|---|---|---|
| **Đời TV hỗ trợ** | **Chỉ từ 2021+ (Tizen 6.0+)** — **KHÔNG đạt** mục tiêu 2018+. | **2018+ (Tizen 4.0 → 10.0)** — phủ 100% dải TV mục tiêu (Chromium M56 → M130). |
| **Trình phát video** | Phải bỏ `media_kit` (`libmpv`), viết lại bằng `video_player_tizen` / `video_player_avplay`. `avplay` không chạy trên TV Emulator; `drmplay` cần Partner Certificate. | Hỗ trợ kép: **HTML5 `<video>`** (chạy trực tiếp trên PC/Chrome lẫn TV với MP4/WebM) + **Samsung `webapis.avplay`** (`$WEBAPIS/webapis/webapis.js`, phát HLS `.m3u8`/DASH/4K UHD trên TV thật, từ TV 2015+ không cần privilege `avplay`). |
| **Điều khiển Remote** | Tận dụng được logic focus sẵn có của Flutter Android TV (`kIsTvBuild`), nhưng phải thêm lớp ánh xạ mã phím Tizen. | Dùng `keydown` + `tizen.tvinputdevice`: 6 phím cơ bản (`ArrowLeft=37`, `ArrowUp=38`, `ArrowRight=39`, `ArrowDown=40`, `Enter=13`, `Back=10009`) **tự động nhận** không cần `registerKey`; các phím media (`MediaPlayPause=10252`, `MediaPlay=415`, `MediaPause=19`, `MediaStop=413`, `MediaRewind=412`, `MediaFastForward=417`) đăng ký qua `registerKeyBatch` (bọc `try/catch` để chạy mượt cả trên trình duyệt PC). |
| **Đọc thư viện, lịch sử & nguồn phim** | Nếu port được `isar_community` + `flutter_qjs` + `rhttp` (rất nặng) mới chạy độc lập; nếu cắt bỏ các gói này thì cũng chỉ đóng vai trò client mỏng gọi LAN/đọc sao lưu. | 1) **Nhập bản sao lưu `.backup`** của YomiHub: tệp `.backup` là ZIP chứa `<name>.backup.db` JSON `version: "2"` (`overlay/lib/modules/more/data_and_storage/providers/backup.dart:245-261`), lọc `itemType === 1` (`ItemType.anime` ở `overlay/lib/models/manga.dart:161`) lấy danh sách phim, tập (`chapters`), lịch sử (`history`, `lastPageRead`), danh mục (`categories`).<br>2) **Kết nối mạng LAN**: kết nối YomiHub trên điện thoại/PC đang bật **ApkBridge / M-Extension-Server** (`:47321` hoặc `:8080`, `overlay/lib/yomihub/mes/yomi_mes.dart:56,159`) hoặc máy chủ LAN chia sẻ (`YomiLanShare` `:47330`, `overlay/lib/yomihub/share/lan_share.dart:36`) / API companion nhẹ ở 0.6.8+. |
| **Rủi ro & độ phức tạp kỹ thuật** | **Rất cao:** 4 trụ cột (`isar_community`, `media_kit`, `rhttp`/`flutter_rust_bridge`, `flutter_qjs`) + `HeadlessInAppWebView` đều gãy trên Tizen. Cần thêm C#/C++ embedder và chuỗi biên dịch chéo Rust/C cho Tizen. | **Thấp – Trung bình:** Tách biệt hoàn toàn khỏi `overlay/` Flutter (không đụng dây chuyền Android/Windows), nhưng phải tuân thủ chặt **Chromium M56 (ES5/ES2015)**, không dùng CSS flex `gap`, cẩn thận CORS (`<access origin="*" subdomains="true"/>`) và giải nén ZIP `.backup` bằng JS thuần ES5. |
| **Công sức ước tính** | **4–8 tuần+** (fork & cross-compile Isar, QuickJS, Rust HTTP, viết lại player AVPlay, sửa 15+ plugin, thiết kế UI TV Tizen), **và vẫn không chạy được TV 2018–2020**. | **3–5 ngày** cho bản `.wgt` MVP 0.6.7 (khung TV, màn chờ 5s, điều hướng remote, nhập `.backup`/`.backup.db`, phát HTML5/AVPlay + nhớ vị trí `localStorage`); **+1–2 tuần** ở 0.6.8+ cho chế độ LAN companion trực tiếp với YomiHub điện thoại/Windows. |

---

## 5. Đề xuất cuối cùng cho Samsung TV 2018+ (chỉ Phim & Điện ảnh)

**Quyết định kiến trúc:** Chọn **Phương án (b) — Tizen Web App (`.wgt`)** làm hướng triển khai cho Samsung Smart TV 2018+. Không dựng `.tpk` bằng `flutter-tizen` trong 0.6.7 vì không hỗ trợ TV 2018–2020 (Tizen 4.0–5.5) và gãy hàng loạt gói native lõi.

### Lộ trình thực hiện rõ ràng

1. **Làm ngay trong 0.6.7 (bản `.wgt` độc lập + đồng bộ qua sao lưu):**
   - Tạo gói Tizen Web App chuẩn Tizen 4.0 (`required_version="4.0"`, `tizen:profile name="tv"` cho khung mẫu / Developer Mode và lưu ý chuyển `tv-samsung` khi nộp Samsung TV Seller Office), chỉ ES5/ES2015 thuần (tương thích Chromium M56), CSS dùng margin thay flex `gap`.
   - Giao diện đồng nhất với YumiHub Android TV: màn chờ 5 giây dùng `overlay/assets/app_icons/icon-red.png`, thanh bên 4 mục (**Thư viện · Cập nhật · Duyệt · Thêm**), chỉ hiển thị **Phim & Điện ảnh** (ẩn hoàn toàn Comic, Novel, Google Play Books, Booru, Tủ Sách).
   - Điều khiển 100% bằng Remote (`Arrow` 37–40, `Enter` 13, `Back` 10009, các phím Media) và mô phỏng phím bàn phím trên trình duyệt PC.
   - Nhập thư viện & lịch sử từ tệp sao lưu YomiHub (`.backup` ZIP hoặc `.backup.db` JSON, lọc `itemType === 1`), lưu cục bộ trên TV (`localStorage` / `IndexedDB`) và nhớ vị trí phát video từng tập.
   - Trình phát hỗ trợ HTML5 `<video>` (MP4/WebM + kiểm thử trên Chrome/Edge PC) kèm lớp trừu tượng gọi `webapis.avplay` khi chạy trên TV thật.
   - Kèm tài liệu hướng dẫn đóng gói `.wgt` (`tizen package -t wgt`) và cài lên TV qua Developer Mode để chủ dự án tự ký chứng chỉ & cài thử.

2. **Để sang 0.6.8+:**
   - Mở rộng **LAN Companion API** trên YomiHub Android/Windows (bổ sung endpoint JSON nhẹ trên `YomiLanShare` / `ApkBridge` để TV gọi lấy danh sách nguồn phim, tìm kiếm, lấy tập và link stream qua mạng nội bộ, tránh phải xử lý QuickJS/Cloudflare/Mihon trực tiếp trên Chromium 56 của TV).
   - Đồng bộ 2 chiều tiến độ xem & lịch sử giữa TV và YomiHub qua mạng LAN hoặc Google Drive.
   - Hoàn thiện xử lý phụ đề rời (SRT/ASS/VTT) trên AVPlay TV thật, phím tua nhanh/chậm theo đoạn, và xem xét đánh giá lại `flutter-tizen` `.tpk` như một tuỳ chọn riêng cho TV đời mới (2021+) nếu có nhu cầu đưa lên Samsung TV Seller Office.

---

## 6. Công cụ cần cài trên Windows (Chỉ liệt kê — KHÔNG tự cài, KHÔNG tạo chứng chỉ)

Theo tài liệu chính thức kiểm chứng ngày 26/11/2026:
- Tizen Studio từ bản **6.1** đã chính thức ngừng hỗ trợ để chuyển sang **VS Code Extension for Tizen** (bản 10.4.0+ hỗ trợ cả Web/Tizen và Flutter Tizen) và **Tizen SDK 10.0** (nguồn: `flutter-tizen` `doc/install-tizen-sdk.md`, `flutter-tizen/issues/803`, `https://samsungtizenos.com/tools-download/`).
- Tuy nhiên, để đóng gói/ký `.wgt` cho TV 2018 (Tizen 4.0+) bằng dòng lệnh hoặc GUI truyền thống, chủ dự án có thể dùng một trong hai bộ công cụ chính thức dưới đây:

| Thành phần | Link tải / tài liệu chính thức (truy cập 26/11/2026) | Dung lượng đo thật / ước tính | Ghi chú cài đặt & chứng chỉ |
|---|---|---|---|
| **Tizen Studio CLI / IDE (6.1 — tương thích TV 2018+)** hoặc **Tizen SDK 10.0 CLI** | Kho tải chính thức Tizen: https://download.tizen.org/sdk/Installer/<br>• 6.1: `tizen-studio_6.1/web-cli_Tizen_Studio_6.1_windows-64.exe`<br>• 10.0: `tizen-sdk_10.0/web-cli_Tizen_SDK_10.0_windows-64.exe`<br>Trang Samsung: https://developer.samsung.com/smarttv/develop/tools/tizen-studio.html | Đo trực tiếp từ chỉ mục `download.tizen.org`:<br>• `web-cli` 6.1: **295.377.744 byte (~281,7 MB)**<br>• `web-cli` 10.0: **373.556.224 byte (~356,2 MB)**<br>• `web-ide` 6.1 / 10.0: **660,4 MB / 737,9 MB**<br>• `Baseline` 6.1 / 10.0: **1,66 GB / 1,82 GB** | Chỉ cần `web-cli` nếu đóng gói `.wgt` bằng dòng lệnh (`tizen package -t wgt`). Nếu dùng VS Code, tải **VS Code Extension for Tizen**: https://samsungtizenos.com/tools-download/ |
| **Samsung TV Extension** (Package Manager → Extension SDK) | Hướng dẫn chính thức: https://developer.samsung.com/smarttv/develop/tools/tizen-studio.html và cấu hình SDK trong `Package Manager` | Khoảng **900 MB – 1,2 GB** khi tải qua Package Manager (tuỳ chọn phiên bản TV Extension; Samsung khuyến nghị tối thiểu **6 GB trống ổ đĩa** cho toàn bộ bộ SDK + TV Extension). | Cung cấp profile TV (`tv-samsung`), Web Inspector và công cụ TV. |
| **Samsung Certificate Extension & Certificate Manager** | Cài qua Package Manager (tab *Extension SDK* → *Samsung Certificate Extension*); tài liệu: https://developer.samsung.com/smarttv/develop/getting-started/setting-up-sdk/creating-certificates.html | Rất nhẹ (**vài MB** cho plugin `org.tizen.common.cert` trong Package Manager). | **Chủ dự án phải tự tạo:** yêu cầu đăng nhập tài khoản Samsung Developer để sinh Author Certificate + Distributor Certificate gắn **DUID** của TV thật / emulator (như quy định tại `BRIEF_antigravity_067_r1.md:13`). |
| **TV Emulator** (cài qua Package Manager + Emulator Manager) | Cài từ gói `TV Extension` / `Emulator` trong Package Manager; hướng dẫn tăng tốc ảo hoá VT-x/AMD-V: `flutter-tizen/doc/install-tizen-sdk.md` | Mỗi system image TV Emulator thêm khoảng **vài trăm MB đến > 1 GB** (tổng cài đầy đủ IDE + TV Extension + Emulator thường **4–6 GB**). | Cần bật ảo hoá phần cứng **Intel VT-x / AMD-V** trong BIOS/Windows. Lưu ý: TV Emulator kiểm tốt UI/remote/HTML5 `<video>`, nhưng API `webapis.avplay` DRM/codec phần cứng chỉ phản ánh chính xác trên **TV Samsung thật** (cài qua **Developer Mode** trên TV bằng `sdb connect <TV_IP>` và `tizen install`). |

---

## 7. Tài liệu nguồn chính thức đã kiểm chứng (truy cập 26/11/2026)

1. Samsung Developers — *Web Engine Specifications*: https://developer.samsung.com/smarttv/develop/specifications/web-engine-specifications.html
2. Samsung Developers — *TV Model Groups*: https://developer.samsung.com/smarttv/develop/specifications/tv-model-groups.html
3. Samsung Developers — *Remote Control*: https://developer.samsung.com/smarttv/develop/guides/user-interaction/remote-control.html
4. Samsung Developers — *Playback Using AVPlay*: https://developer.samsung.com/smarttv/develop/guides/multimedia/media-playback/using-avplay.html
5. Samsung Developers — *Tizen Studio*: https://developer.samsung.com/smarttv/develop/tools/tizen-studio.html
6. Tizen SDK Installer Index: https://download.tizen.org/sdk/Installer/ (`tizen-studio_6.1/` và `tizen-sdk_10.0/`)
7. Samsung Tizen OS Tools Download & VS Code Extension Docs: https://samsungtizenos.com/tools-download/ và https://samsungtizenos.com/docs/sdk-tools/dotnet/vscode/vscode-ext/Tizen/dotnet
8. `flutter-tizen/flutter-tizen` (`README.md`, tag `3.47.5-tizen.1.0.2`, `doc/install-tizen-sdk.md`, `doc/windows-install.md`, `issues/803`): https://github.com/flutter-tizen/flutter-tizen
9. `flutter-tizen/plugins` (`README.md`, `packages/*`, `issues/777`): https://github.com/flutter-tizen/plugins
