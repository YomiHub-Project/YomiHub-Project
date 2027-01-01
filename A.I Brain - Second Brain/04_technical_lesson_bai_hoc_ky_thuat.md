# Bài học kỹ thuật
Lỗi đã gặp, nguyên nhân gốc và cách xử lý đúng – xếp theo đợt. Quy trình dựng xem 03, kiểm thử xem 05, công cụ xem 06.

- Stack Dart bị làm rối (`_kDartSnapshotText+0x...`): `flutter symbolize` không đọc được; dùng `llvm-symbolizer --obj=<app.android-arm64.symbols>` với địa chỉ = địa chỉ ký hiệu `_kDartSnapshotText` + offset. Phải khớp build_id: đọc note GNU trong tệp .symbols. Mỗi lần dựng ghi đè `D:\yh\symbols` → nên dựng với thư mục symbols theo phiên bản.
- Log 0.5.6.1 của chủ dự án đến từ APK **android6** (build23) dù điện thoại chạy Android mới.
- "Null check" ở `_IndicatorPainter.paint` (tabs.dart:633) = TabBar vẽ bằng TabController đã dispose; đừng dispose controller ngay sau `await` mở sheet/route – để State của widget sở hữu nó.
- Yêu cầu tới cầu nối nội bộ (127.0.0.1) phải bỏ qua proxy VPN/Tor (lỗi "127.0.0.1:9").
- Flutter Windows chỉ nhận build-name 3 phần (x.y.z); 4 phần (0.5.6.1) bị thay bằng 1.0.0.
- Chuỗi `tr()` mới phải có trong cả 66 tệp `assets/yomihub_i18n/*.json` (đếm lại 28/12/2026), nếu không `yh_049` trượt.
- (15/11) `DbWriteQueue`: lệnh ghi "tách rời" (Timer, `then` không await) thừa hưởng Zone của tác vụ nên bị coi là lồng → chạy chen vào giao dịch Isar đang mở ("async write transaction already in progress"). Test chỉ lộ khi máy tải nặng (chạy riêng 3/3 đạt). Sửa: Zone mang `_Frame`, lệnh lồng FIFO, tác vụ giữ hàng đợi tới khi lệnh con xong.
- (15/11) `AImageDecoder` (NDK) chỉ có từ API 30 → bộ giải mã trang native trả NULL trên Android 6–10 ("Không tải được ảnh này"). Cần nhánh dự phòng Dart (`ImageDescriptor` → `instantiateCodec`), và PHẢI `getNextFrame()` trước khi `dispose()` descriptor/buffer, nếu không "Codec failed to produce an image".
- (15/11) Android 6: mỗi `System.loadLibrary` đặt lại LD_LIBRARY_PATH → `DynamicLibrary.open('libx.so')` tên trần hỏng sau khi WebView nạp thư viện. Mở bằng đường dẫn tuyệt đối (thư mục lib lấy từ /proc/self/maps) và nạp sẵn lúc khởi động.
- (15/11) Tệp log của job có thể là UTF-8 hoặc UTF-16LE; `iconv -f utf-16le` trên tệp UTF-8 cho ra chữ "Trung Quốc" rác → thử đọc thẳng trước.
- (15/11) Đồng hồ máy ảo Linux (device_bash) và Windows lệch vài phút – đừng suy luận thứ tự sự kiện chỉ từ giờ của hai bên.
- (15/11) Bước `pack` lỗi "file is being used by another process": một Setup.exe chạy thử còn treo giữ khóa tệp trong `output\`. Dừng tiến trình trước khi đóng gói lại.
- (15/11) Appx manifest cần phiên bản 4 phần (`0.5.7.0`), trong khi Flutter Windows chỉ nhận 3 phần → tách hai biến.
- (15/11) Bộ test đầy đủ có test mạng (`yh_017` Website Scan, timeout 20 s) có thể trượt do mạng; đọc `logs\b057_test.txt` mục "Failing tests" trước khi coi là lỗi mã, rồi chạy tiếp từ bước sau test.
- (15/11) Job PowerShell gọi `flutter.bat` trực tiếp sẽ lỗi "not recognized": PATH công cụ chỉ được đặt bên trong `Run` của build_057*.ps1.

## Bổ sung 15/11/2026 tối (0.5.7 – kiểm thử cuối và phát hành)
- R8 có thể xóa trường Flutter dùng qua reflection (vd. `FlutterRenderer.debugForceSurfaceProducerGlTextures`) → luôn thêm `-keepclassmembers` trong `proguard-rules.pro` và kiểm logcat bản release, không tin bản debug.
- Video đen trên Android ≤ 10: ép SurfaceTexture + tắt Impeller; kiểm bằng AVD API 29 khi màn hình máy thật hỏng. Tệp thử `Test_Anime_VOD.mp4` là một đoạn quay màn hình Samsung – đừng nhầm hình trong video với màn hình thiết bị.
- sdkmanager bị ngắt khi máy ngủ để lại zip đủ ở `Sdk\.temp\PackageOperationNN\` → giải nén bằng `tar.exe -xf` vào `system-images\...` rồi tự viết `config.ini` AVD, khỏi tải lại 1,3 GB. `cmd /c` chuỗi có ngoặc kép đầu dòng thì phải dùng `cmd /s /c`.
- adb `shell` tách tham số theo dấu cách → đặt tên thư mục/tệp không dấu cách. Bàn phím Telex trên máy biến "w" thành "ư" khi `input text`.
- Kiểm sao lưu không đụng dữ liệu thật trên Windows: tắt app → đổi tên `Documents\YomiHub` và `Documents\Mangayomi` (có `databases\yomihub_prefs.hive`) → mở app hồ sơ trống → thử → đổi tên lại; ghi kích thước `mangayomiDb.isar` trước/sau để chứng minh nguyên vẹn.
- Khôi phục Thay thế trên Note 9 mất ~10 phút (Windows ~1 phút): khi chờ, KHÔNG force-stop app; điều kiện dừng vòng chờ phải khớp đúng dòng "Khôi phục xong: <tệp>" – mẫu ngắn như 'L.i' khớp nhầm chữ "Lỗi" trong cảnh báo cũ.
- APK TV chỉ có intent LEANBACK → mở trên AVD điện thoại bằng `am start -n com.yomihub.app/com.kodjodevf.mangayomi.MainActivity`.
- Trước khi commit repo công khai: kiểm `.gitignore` loại `audit-*/evidence/` (UI dump/logcat chứa tên thư viện riêng); `release_*_publish.ps1 -DryRun` cho biết số tệp trong bộ commit.
- Dòng Claude-Session trong script phát hành phải cập nhật theo phiên hiện tại.

## Bổ sung 17/11/2026 (0.5.8 – Core Fixes & Performance)
- Image Stream `Cannot add event after closing`: StreamController trong `CustomExtendedNetworkImageProvider` do `_loadAsync` sở hữu, không được `await chunkEvents.close()` trong `finally` của `_loadNetwork` vì nếu thử lại (fallback mạng sau khi cache miss/lỗi), StreamController đã đóng sẽ ném ngoại lệ khi nhận chunk tiếp theo. Luôn kiểm tra `if (chunkEvents != null && !chunkEvents.isClosed)` trước khi `add` và bọc `_loadAsync` trong `try ... finally { if (!chunkEvents.isClosed) await chunkEvents.close(); }`.
- Treo luồng giao diện 2,6s - 2,9s khi cập nhật thư viện: do `ChapterRecognition().chapterIdentityKey()` chạy hàng loạt biểu thức chính quy (RegExp) phức tạp trên hàng trăm/nghìn chương của bộ truyện ngay trên luồng UI và bên trong `writeTransactionAsync`. Bóc tách cấu trúc dữ liệu thuần (DTO: `ChapterDiffInput`, `ChapterDiffResult`) và đẩy toàn bộ việc tính toán diff/nhận diện chương sang `Isolate.run()` ở luồng nền; giao dịch ghi DB chỉ việc áp dụng các danh sách đã tính toán sẵn.
- Trình phát Shorts Pornhub qua VPN: mpv kiểm tra `isProgressive()` khiến luồng HLS (.m3u8) bị bỏ qua proxy (`http-proxy` bị xóa rỗng), dẫn tới việc máy khách kết nối trực tiếp và bị nhà mạng chặn. Phải áp dụng proxy cho cả các luồng HLS của các nguồn bị chặn (`needsProxyForHls`). Ngoài ra, `HttpClient` trong `YomiHlsAdFilter` (`chunk_proxy.dart`) cấu hình `findProxy` tự động đi qua `YomiVpnState.activeProxy()`.
- Health Connect Android 14+ (API 34+): kiểm tra quyền ghi `MindfulnessSessionRecord` bằng `Class.forName` qua reflection thay vì dựa cứng vào `SdkExtensions.getExtensionVersion >= 15`. Việc xin quyền trên Android 14+ không dùng `requestPermissions` tiêu chuẩn mà phải khởi chạy Intent `android.health.connect.action.MANAGE_HEALTH_PERMISSIONS` kèm `EXTRA_PACKAGE_NAME`.
- Google Drive 500 & phục hồi kiểm tra cập nhật: khi máy chủ Google Drive trả về HTTP 500, áp dụng backoff lũy thừa cho các lần thử lại và bắt lỗi ở thư mục gốc (`depth == 0`) thay vì rethrow ngắt toàn bộ tiến trình kiểm tra cập nhật của các nguồn khác.

## Bổ sung 17/11/2026 (0.5.8 – UI Features, Shiori & Resilience)
- Kiểm tra tính đối xứng i18n trên Windows PowerShell: PowerShell `ConvertFrom-Json` không phân biệt chữ hoa/thường (case-insensitive dictionary), dẫn đến ném lỗi khi gặp các cặp khóa chỉ khác hoa/thường như `'Lỗi: {p0}'` và `'lỗi: {p0}'`. Luôn dùng công cụ tuân thủ chuẩn JSON chuẩn (ví dụ Node.js `JSON.parse` hoặc Dart `jsonDecode`) để kiểm toán đối xứng và bảo toàn 100% các khóa.
- Hive trong Flutter Test trên Desktop Windows: `Hive.initFlutter()` gọi `getApplicationDocumentsDirectory()`, đòi hỏi channel plugin Windows native chưa khởi tạo trong môi trường unit test thuần túy và gây treo test runner. Dùng `Hive.init(tempDir.path)` thuần Dart và thêm `@visibleForTesting static void initForTesting(String path)` trong `YomiHive` để hoàn thành `_init` Completer ngay lập tức mà không cần gọi platform channel. Luôn gọi `await Hive.close()` trước khi `tempDir.delete(recursive: true)` trên Windows để giải phóng khóa tệp `.hive`.
- CSDL Isar và sao lưu dự phòng (Backup Resilience): `YomiBackupExtras.collect()` và `restore()` không được truy cập thuộc tính ném lỗi `settingsRepository.current` khi chưa khởi tạo Isar. Luôn sử dụng `settingsRepository.currentOrNull` kèm kiểm tra `null` và bọc việc đọc `sourceRepository` / `sourcePreferenceRepository` trong khối `try ... catch (_)`. Điều này đảm bảo tính năng thu thập và phục hồi các hộp Hive độc lập (như `yomihub_booru`) hoạt động an toàn kể cả trong môi trường kiểm thử không đầu hoặc khi CSDL Isar chưa sẵn sàng.
- Khôi phục reactive cho Booru Store: Khi khôi phục bản sao lưu (`YomiBackupExtras.restore`), sau khi nạp lại hộp dữ liệu `yomihub_booru`, cần gọi hook phản ứng `BooruStore.instance.onRestored()` để phát thông báo `notifyListeners()`, giúp giao diện ứng dụng lập tức hiển thị lịch sử tìm kiếm và cài đặt mới mà không cần người dùng khởi động lại.

## Bổ sung 17/11/2026 (0.5.8 – Verifier, Device Testing & Runner Lessons)
- Thời gian biên dịch Unit Test trên Windows: Flutter unit test chạy trên Windows phải biên dịch các native plugin/harness thông qua MSVC `cl.exe`. Lần chạy đầu tiên (cold compile) mất từ 5 đến 7 phút. Đặt giới hạn `# timeout: 5` sẽ làm job runner kết thúc non (TIMEOUT). Tất cả các job chạy test liên kết/hồi quy phải đặt `# timeout: 15` hoặc `# timeout: 20` để đảm bảo hoàn tất.
- Đệm dòng ra của tiến trình ngầm (PowerShell output buffering): Khi runner chạy qua PowerShell `*> logfile`, các tiến trình con qua `.bat` (như `flutter.bat`) có thể đệm luồng xuất (C-runtime 4KB buffer) cho đến khi tiến trình kết thúc. Đừng vội phán đoán tiến trình treo chỉ vì tệp log chưa nhảy byte ngay lập tức; hãy kiểm tra trạng thái CPU và WorkingSet của tiến trình hệ thống qua `Get-Process`.
- Giới hạn tần suất ghi log lỗi ảnh (Rate-limiting & Throttling): Trong `CustomExtendedNetworkImageProvider`, khi gặp CDN bên ngoài trả HTTP 403/404/500 liên tục (như `i.hinhgg.com`), nếu ghi log liên tục sẽ làm tràn `logs.txt`. Cơ chế gom nhóm và cảnh báo theo chu kỳ 1 phút ("Tải ảnh từ X vẫn lỗi: thêm N lần trong 1 phút qua") đã được kiểm chứng hoạt động chính xác trên thiết bị thật Note 9 mà không làm giảm hiệu năng hệ thống.
- Định danh thiết bị và phiên bản khi khởi động: `AppLogger.init` trên thiết bị thật (Samsung Note 9 SM-N960N Android 10) ghi nhận định danh phiên chính xác dạng `===== Logger initialized (phiên mới) • samsung SM-N960N, Android 10 (SDK 29) • YomiHub 0.5.8 (2051) =====`, phục vụ hữu ích cho việc phân tích log sau sự cố.

## Bổ sung 17/11/2026 đêm (0.5.8 – Bài học Đóng gói & Phát hành Release Pipeline)
- Cờ lệnh makeappx: makeappx pack chấp nhận cờ /nv (no validation), nhưng makeappx bundle KHÔNG hỗ trợ /nv và sẽ báo lỗi Unknown command line option: "/nv" dẫn đến exit code 1. Khi đóng gói .appxbundle, bỏ /nv và sử dụng /o /bv <VersionQuad> (ví dụ /bv 0.5.8.0).
- Xử lý mảng tham số PowerShell từ CLI: Khi truyền -RunSteps pack,a6build,a6copy,verify từ runner hoặc script con, PowerShell có thể gom thành một chuỗi duy nhất "pack,a6build,a6copy,verify". Nếu script kiểm tra $RunSteps -contains , điều kiện sẽ trượt. Luôn phân tách thêm bằng dấu phẩy ($rs -split ',' | ForEach-Object { .Trim() }) để hỗ trợ đồng thời cả mảng đối tượng lẫn chuỗi phân cách phẩy.
- R8 minification & dexing trong AGP 8+: Khi biên dịch APK release (nhất là Android 6.0 build23 với nhiều thư viện native và plugin), bước R8 minification/shrinking và sinh file DEX (classes.dex đến classes4.dex) có thể tiêu tốn 10–15 phút. Tiến trình Java/Gradle daemon CPU tăng liên tục (>8,000s CPU) và ghi các file seeds.txt, usage.txt, mapping.prt trước khi ghi APK. Cần kiên nhẫn chờ đợi, không hủy tiến trình khi daemon đang hoạt động.
- Thiết kế Pipeline tái tục linh hoạt: Bộ kịch bản điều phối phát hành (
un_058_main.ps1) cần hỗ trợ tham số lọc bước (-RunSteps) kết hợp cơ chế kiểm tra sự tồn tại của artifact cũ/mới. Khi một bước đóng gói phụ (như appxbundle) gặp sự cố cú pháp, việc có thể tái tục từ bước đó giúp tiết kiệm từ 1 đến 2 giờ biên dịch lại toàn bộ các APK điện thoại và TV.

## Bổ sung 18/11/2026 (0.5.9 – Claude Opus 5.5)
- **Isolate.run + Isar:** closure tạo trong hàm có biến Isar (`Manga`, `IsarLinks`) bắt CẢ ngữ cảnh hàm cha → "object is unsendable – IsarImpl" dù chỉ dùng DTO. Luôn gọi `Isolate.run` trong một hàm cấp cao nhận đúng DTO làm tham số (`runChapterDiffInBackground(input)`), có nhánh dự phòng tính trên isolate hiện tại.
- **Chọn APK cập nhật:** đừng chỉ khớp ABI – tên `YomiHub-x-android6-arm64-v8a.apk` cũng chứa `arm64-v8a`. Chọn theo nhóm (TV / thường / android6 theo `sdkInt < 24`) rồi mới ABI (`apk_variant_picker.dart`). Log có dòng "[Bản cài] Đang chạy bản APK dành cho Android 6.0 trên Android 16" là dấu hiệu.
- **IsarLinks nạp đồng bộ:** `manga.chapters.any/every/length` trong provider lọc/sắp xếp thư viện = giải mã toàn bộ chương trên luồng UI (thư viện 4.490 bộ/88k chương → treo 3 s). Dùng truy vấn thuộc tính theo chỉ mục (`where().mangaIdProperty()`, `isReadEqualTo(true)`) – chỉ trả số nguyên (`library_chapter_stats.dart`).
- **cf_clearance gắn IP:** giải Cloudflare phải đi cùng đường mạng với tiện ích; `YomiVpnService.withWebViewRoute(route, body)` đặt tạm ProxyController rồi khôi phục.
- **Google OAuth cho app cài đặt:** client "TVs and Limited Input devices" dùng được luồng mã thiết bị trên Android/TV với scope `openid email drive.file`; Windows dùng client "Desktop app" + loopback 127.0.0.1 + PKCE. App ở "Testing" → token hết hạn 7 ngày; chuyển "In production" cần trang chủ + chính sách quyền riêng tư (docs/ trên GitHub Pages). Client ID/secret để ở `secrets/google_oauth.json` (git-ignored), nạp bằng `yh_defines.ps1` → `--dart-define`.
- **Runner:** giết `dart analyze` đang treo có thể khiến job `flutter test` ngay sau đó kẹt ở "loading" tới hết giờ; chạy lại job riêng thì bình thường. Test đầu tiên sau khi đồng bộ tệp lõi mất 2–4 phút biên dịch.
- **device_bash:** `grep -r` trên cả `overlay/lib` có thể vượt 120 s → giới hạn thư mục hoặc ghi kết quả ra tệp tạm.
- **PowerShell:** `Run 'flutter.bat' @(...) + (Get-YhDefines) 'log'` truyền dấu `+` như một tham số chữ – phải bọc `(@(...) + (...))`.
- **Danh sách Dự án GitHub:** sheet có liên kết công cụ tấn công (hack Wi-Fi, WPS-0DAY, AMSI bypass) – không bổ sung mới; 5 liên kết loại này đã có từ bản cũ, chờ chủ dự án quyết định có gỡ không.
- **Bản phát hành 0.5.9 (chiều 18/11):** dựng đủ bộ trong ~2 giờ 20 (test 10' → APK 24' → TV 33' → wintest 9' → win 19' → pack 5' → a6build 37' → verify 2'); tải 19 tệp ~2,9 GB lên Release mất ~19 phút (1 MB/s lúc đầu, 4–6 MB/s về sau). `release_059.ps1` tự đối chiếu kích thước 19 asset; lỗi 409 khi bật Pages trong script = Pages đã bật sẵn.
- **Kho `kohiden.xyz`** báo CERTIFICATE_VERIFY_FAILED trên Android 10 (thiếu chứng chỉ trung gian phía máy chủ) – chưa xử lý, xem ở 0.6.0.
- **Gợi ý kho (FC21):** Antigravity xác nhận 29 kho từ 13 website; đề xuất thêm Salmanbappi (`raw.githubusercontent.com/salmanbappi/extensions-repo/main/index.min.json`, 99 nguồn) và Secozzi vào `repo_discovery.dart`; bỏ các URL là repo mã nguồn không có index (keiyoushi/extensions-source, yuzono/anime-extensions). Chưa đưa vào 0.5.9.
- **README do tác nhân viết dễ "bịa" tính năng** (VLC, OpenDyslexic, đồng bộ hai chiều Drive…) → luôn grep `overlay/lib` kiểm từng khẳng định trước khi thay README.

## Bổ sung 19/11/2026 (0.6.0 – Claude Opus 5.5)
- **Test phiên bản gắn cứng:** `yh_051..055` kiểm `startsWith('YomiHub/0.5.')` → khi lên 0.6.0, bước test dây chuyền trượt 5 test sau 26 phút. Test phiên bản chỉ kiểm định dạng (`matches(RegExp(r'^YomiHub/\d+\.\d+(\.\d+)+$'))`), không gắn số minor; bản mới thì có test riêng cho đúng số.
- **Chép script dựng từ bản trước:** `build_060.ps1` còn regex `Version="0\.5\.9\.0"` ở bước verify AppxBundle. Sau khi chép `*_059.ps1 → *_060.ps1` luôn `grep -n "0\.5\.9\|0\\\\.5\\\\.9"` trên mọi script mới trước khi chạy dây chuyền.
- **Hàm PowerShell trả mã thoát:** `Run-Tests` (q0xx_lib) vừa xuất dòng của flutter vừa `return $code` → gán `$c = Run-Tests …` được MẢNG; `$c -ne 0` luôn "đúng" → job dừng nhầm dù TEST EXIT 0. Lấy phần tử cuối: `$out = @(Run-Tests $t); $c = $out[-1]`.
- **Runner chạy tệp ngay khi xuất hiện:** sửa tệp job trong `jobs/pending` sau khi thả vào có thể muộn (runner đã nạp bản cũ trong ≤ 5 s) → soạn xong rồi mới chép vào `pending`, sai thì thả job mới tên khác.
- **Máy chậm:** `flutter pub get --offline` mất 13 phút khi RAM trống ~2 GB (thường < 1 phút) – không phải treo nếu `Win32_Process` còn thấy `git rev-parse` mới trên pub-cache.
- **Sắp xếp `.ps1` (19/11 15:45):** mọi script gốc chuyển vào `scripts/<nhóm>/`. `common.ps1` đặt `$KIT = $PSScriptRoot` → khi chuyển phải đổi thành 2 cấp trên, nếu không mọi đường dẫn `$KIT\output`, `$KIT\logs` lệch. Thay chuỗi bằng `re.sub` trong Python: chuỗi thay thế chứa `\r` (vd. `scripts\release`) bị hiểu là ký tự CR – dùng `lambda` hoặc `str.replace`. Tác vụ Windows "YomiHub runners" trỏ đường dẫn tuyệt đối tới `ensure_runners.ps1` → cập nhật bằng `Set-ScheduledTask`. Kiểm sau khi chuyển: parse toàn bộ `.ps1` (`Parser::ParseFile`), chạy `run_060_main.ps1 -RunSteps verify` (SHA256SUMS giống hệt), khởi động lại 2 runner từ đường dẫn mới. (`scripts/build/build_055.ps1` lỗi parse sẵn từ trước – bản lưu trữ.)

## Bổ sung 19/11/2026 tối (0.6.1 – Claude Opus 5.5)
- **Tiện ích Keiyoushi kiểu mới (`KeiSource`)**: `supportsFilterFetching = true` → `getFilterList()` lần đầu chỉ trả bộ lọc tĩnh + dòng "Tap 'Reset' to load filters" và tải thể loại ở nền (`fetchFilterData()` trên `GlobalScope`, ghi `cacheDir/source_<id>/filters.json.zst`, tươi 3 ngày, tối đa 3 lần thử/instance). Cầu nối APK phải gọi lại `getFilterList()` tới khi hết dòng gợi ý (0.6.1: `MihonInvoker.kt` chờ ≤ 20 s, nhận diện bằng getter `getSupportsFilterFetching` qua reflection). Triệu chứng người dùng: "không chọn được Thể Loại" (DamCoNuong). Mã nguồn tiện ích đọc bằng `curl raw.githubusercontent.com/keiyoushi/extensions-source/main/...` (API GitHub của repo này bị chặn trong container).
- **`_convertFilters` (eval/mihon/service.dart)** chỉ gửi Text/Group/Select/Sort → CheckBox/TriState ở cấp ngoài cùng bị bỏ im lặng. Khi thêm kiểu bộ lọc phải kiểm cả 2 đầu: Dart `_convertFilters` và Kotlin `convertFilterList` (CheckBox cấp ngoài đọc ở `stateList[0].stateBoolean`). `JFilterList`/`JGroupFilter` có `@JsonIgnoreProperties(ignoreUnknown = true)` trên Android; M-Extension-Server Java của Windows là JAR dựng sẵn – đừng gửi khóa lạ ở cấp ngoài.
- **SelectFilter chỉ nhận MỘT chỉ số** ở mọi kiểu tiện ích → "chọn nhiều" làm bằng tìm từng ô rồi gộp (`multi_select_search.dart`), không thể gửi nhiều giá trị. Bộ lọc kiểu Sắp xếp/"Tìm theo" phải giữ chọn một.
- **Chứng chỉ Let's Encrypt thế hệ Y** (Root YE/YR, 2025+): máy chủ chỉ gửi lá + trung gian YE2 → Android ≤ 13 báo `unable to get local issuer certificate`. Thêm gốc vào `SecurityContext.defaultContext` – mỗi isolate có defaultContext riêng (gọi trong `main` VÀ entry của isolate service). Bỏ qua lỗi `CERT_ALREADY_IN_HASH_TABLE`.
- **file_picker 12**: `FilePicker.pickFiles` trả `List<PlatformFile>` (không còn `.files`), `withData` lỗi thời, đọc bằng `await f.readAsBytes()`.
- **Đổi số phiên bản hàng loạt trong script**: thay thế tuần tự có thể "đè" thay thế trước (`v0.5.9→v0.6.0` rồi `0.6.0→0.6.1` biến tag so sánh thành `v0.6.1` chưa tồn tại → `sync -Regen` báo "git không báo tệp overlay nào thay đổi"; danh sách test `yh_060_*` thành `yh_061_*` không có). Thay số phiên bản TRƯỚC, sửa tag so sánh SAU, rồi grep `v0\.6\.[01]` và tên test.
- **`Start-Process powershell -ArgumentList @(..., '-File', $path)`** không bọc ngoặc kép đường dẫn có dấu cách → tiến trình con thoát ngay, không có log. Dùng một chuỗi: `-ArgumentList "-NoProfile -ExecutionPolicy Bypass -File \`"$s\`""`.
- **`git rm -r --cached`** để bỏ thư mục khỏi nhánh mà GIỮ bản cục bộ (audit/ chứa BUILD_LOCK, trạng thái dựng, bằng chứng mà dây chuyền vẫn dùng) + thêm `.gitignore`. `.git` không nhỏ đi – muốn clone nhẹ cần `git filter-repo` + force-push (phải hỏi chủ dự án).
- **`git add -A -- <đường dẫn bị .gitignore>`** (vd. `jobs/q061_lib.ps1`, cả `/jobs/` bị ignore) có thể làm hỏng cả lệnh add của autosave → không đưa đường dẫn bị ignore vào danh sách autosave.
- **RAM thấp làm `dart analyze` chậm 3–5 phút** (còn ~850 MB trống khi Android Studio mở): Run-Analyze trả mảng – in `$a | Select -Last 25` để thấy lỗi, không chỉ mã thoát.

## Bổ sung 19/11/2026 đêm (0.6.1 – kiểm thử máy ảo & phát hành)
- **Emulator không lên, job chỉ hết giờ**: `scripts/lib/common.ps1` đặt `ANDROID_SDK_ROOT=D:\yh\tools\android-sdk`, nhưng system image của các AVD (`android-23`, `android-29`, `android-34`, `android-tv`) nằm trong SDK Android Studio `%LOCALAPPDATA%\Android\Sdk` → `FATAL | Broken AVD system path`. Job khởi động AVD phải đặt `$env:ANDROID_SDK_ROOT = $env:ANDROID_HOME = "$env:LOCALAPPDATA\Android\Sdk"` và ghi stdout/stderr emulator ra tệp (`Start-Process -RedirectStandardOutput`) để thấy lỗi.
- **Tiến trình emulator thừa** từ các lần thử hết giờ vẫn sống (0.6.1: 4 tiến trình) → ăn RAM, và `adb devices` có nhiều `emulator-555x` khiến job sau cài nhầm máy. Trước khi bật AVD mới: `adb -s <emu> emu kill` mọi máy ảo rồi `Stop-Process` các tiến trình `emulator`/`qemu`.
- Sau dây chuyền dựng, **Gradle/Kotlin daemon** còn giữ 1–1,3 GB RAM → dừng bằng `Win32_Process` (CommandLine chứa `GradleDaemon|KotlinCompileDaemon`) trước khi chạy máy ảo.
- **adb trong job PowerShell**: `common.ps1` đặt `$ErrorActionPreference='Stop'` → `& adb ... 2>&1` (adb ghi tiến độ ra stderr) làm job thoát EXIT 1 im lặng. Dùng `$ErrorActionPreference='Continue'` + `cmd /c "adb ... 2>&1"`. Job không dot-source `common.ps1` thì không có `adb` trong PATH.
- `pidof` trên Android 6 không lọc theo tên (in mọi PID) – dùng `ps | grep` hoặc chỉ dựa vào logcat/ảnh.
- AVD khởi động lạnh hay hiện "System UI isn't responding" che app → dump uiautomator, bấm "Wait" rồi chụp lại trước khi kết luận.
- **AVD Android TV trên máy là x86 32-bit** – không cài được APK TV x86_64; kiểm APK TV trên AVD điện thoại API 34 x86_64 bằng `am start -n com.yomihub.app/com.kodjodevf.mangayomi.MainActivity`.
- Autosave (3 phút) tự đẩy README/docs vừa sửa → kiểm `git log -1 --stat` trước khi tự commit, tránh commit trùng.

## Bổ sung 19/11/2026 đêm (0.6.2 – Claude Opus 5.5)
- **"type 'bool' is not a subtype of type 'double?' in type cast" ở `ScrollPosition.restoreScrollOffset`** = xung đột PageStorage: `ExpansionTile` lưu trạng thái mở/gập (bool) và một Scrollable bên trong (ô `TextField`, ListView lồng) cùng định danh PageStorage đọc nó làm vị trí cuộn. Thêm `PageStorageKey` cho ExpansionTile KHÔNG đủ (Scrollable con thừa hưởng cùng khóa tổ tiên). Cách sửa: bọc thân nhóm bằng `PageStorage(bucket: PageStorageBucket())` riêng (`YomiFilterStorageScope`) và/hoặc `ScrollController(keepScrollOffset: false)`. Lỗi "Null check" ở `EditableTextState.renderEditable` ngay sau đó chỉ là hệ quả.
- **Giải stack Dart bị làm rối nhanh trong VM**: `nm -n app.android-arm64.symbols` → bảng địa chỉ; tra địa chỉ `virt` trong log bằng `bisect` (Python) ra tên hàm Flutter/Dart – không cần llvm-symbolizer. Kiểm build_id bằng `readelf -n`. Thư mục `D:\yh\symbols_<ver>`.
- **Chứng minh bản sửa**: job chép tệp CŨ (từ `audit/audit-<ver>/backup/build/<giờ>/`, do `Sync-Overlay` tự lưu) vào bản dựng → chạy test mới (phải trượt đúng lỗi log) → chép lại tệp mới. Đưa kết quả vào ghi chú.
- **Phân loại theo từ khóa đa ngôn ngữ**: chọn từ khóa khớp DÀI NHẤT trên mọi nhóm, không phải nhóm xét trước (tiếng Việt "Thể loại" chứa "loại" của nhóm Danh mục); nhóm có cụm mở đầu đặc trưng ("Sắp xếp theo …", "Sort by …") ưu tiên tuyệt đối.
- **`tr('…' '…')` (chuỗi ghép bằng 2 literal liền nhau)**: test `yh_049` quét literal đầu → báo thiếu bản dịch. Luôn viết khóa `tr()` thành MỘT literal.
- **Kotatsu cổng ảnh `127.0.0.1/kotatsu/image`**: CDN ảnh có thể bật Cloudflare riêng → phải ném lỗi có `Status=403, URL=` để `withCf` giải; phía Dart chờ cổng nội bộ lâu hơn (120 s).
- **Logger**: đặt nhãn phiên bản TRƯỚC khi đánh dấu đã khởi tạo, nếu không các dòng ghi trong lúc chờ `deviceDescription()` mất nhãn và đứng trước dòng mở phiên.
- **VM device_bash không có mạng** (curl trả 000) → kiểm URL bằng job Windows `Invoke-WebRequest`.

## Bổ sung 20/11/2026 (0.6.2 – dựng lần cuối & phát hành)
- **Test gắn cứng số ngôn ngữ**: `yh_050/051/053` kiểm `assets/yomihub_i18n` đúng 18 tệp → thêm 48 ngôn ngữ làm trượt bước test của dây chuyền. Test đếm tệp chỉ kiểm `greaterThanOrEqualTo(18)`; đối xứng ngôn ngữ kiểm bằng `YomiTr.languages` (`yh_062_section_terms_test.dart`).
- **Bước pack cần changelog** `audit/audit-<ver>/release/YomiHub-<ver>-changelog.md` có sẵn TRƯỚC khi chạy dây chuyền (không có → dừng sau 14' dựng Windows). Bỏ phần "bằng chứng grep" nội bộ của bản nháp tác nhân trước khi đưa vào changelog công khai.
- **Hai server adb khác phiên bản**: job gọi `%LOCALAPPDATA%\Android\Sdk\platform-tools\adb.exe` trong khi job khác dùng adb của `common.ps1` (`D:\yh\tools\android-sdk`) → server bị khởi động lại, máy ảo/điện thoại "not found" giữa chừng. Mọi job adb dùng chung adb từ `common.ps1`.
- **Máy ảo cũ còn sống** khi bật AVD khác: lấy nhầm `emulator-5554` cũ (INSTALL_FAILED_OLDER_SDK), hoặc "Running multiple emulators with the same AVD". Tắt hết emulator (`adb emu kill` + Stop-Process qemu/emulator), chờ ≥ 15 s, xóa `*.lock` của AVD rồi mới khởi động.
- Máy có thể không phản hồi vài giờ (ngủ) giữa các bước computer use → kiểm lại `date` VM + `runner_alive.txt` trước khi suy luận thời gian.

## Bổ sung 20/11/2026 (0.6.3 – Claude Opus 5.5)
- **Trạng thái tĩnh (static) không qua isolate:** LNReader chạy trong worker isolate riêng → `YomiVpnState`/`YomiAutoTor` ở đó luôn mặc định (Tor tắt), nên mọi tính năng Tor/auto-Tor "không có tác dụng" với Hako/TruyenSS/TruyenDich dù bật. Mọi trạng thái cần ở worker phải gửi kèm mỗi tin nhắn (`snapshot()` → `applySnapshot()`), và đổi tuyến thì `bump()` revision để dựng lại client đã cache.
- **Bộ lọc Mihon qua Jackson:** mục TriState của tiện ích Keiyoushi mới có thể đến Dart chỉ còn `{name, state: int}` (không có `included/ignored/excluded`) → bị đọc thành `HeaderFilter` (ⓘ, không chọn được). Mihon không đặt Header trong Group, nên trong Group số nguyên 0..2 = TriState. Khi sửa kiểu bộ lọc luôn kiểm đủ 3 đầu: Dart `_filterFromJson`, Dart `_convertFilters`, Kotlin `convertFilterList`.
- **Trang Cập nhật:** nạp trước chương ở nền chưa đủ – `getAllByIds` (getAllSync) mọi truyện trên luồng UI vẫn tạo khung 891 ms; nạp truyện bằng `isar.mangas.getAll` (bất đồng bộ) trong provider.
- **Runner:** job dài vòng lặp chờ thiết bị (≤ 30 phút) chiếm `pending_fast` → mọi job nhanh sau đó phải chờ. Job chờ nên ≤ 5 phút, lặp lại nếu cần; đừng để một job nhanh dài hơn 10 phút.
- **Note 9 adb `offline` rồi biến mất** dù PnP thấy "SAMSUNG Android ADB Interface": lỗi ủy quyền phía điện thoại (thu hồi ủy quyền gỡ lỗi USB + cắm lại). Không gỡ được từ máy tính.
- **Phát APK qua HTTP nội bộ thất bại** khi Wi‑Fi Windows đặt "Public" (tường lửa chặn cổng, ERR_CONNECTION_REFUSED). Dùng Phone Link: Explorer chọn tệp → nút Chia sẻ → tên điện thoại.
- **Commit message từ PowerShell 5:** `Set-Content -Encoding UTF8` ghi BOM → tiêu đề commit bắt đầu bằng ký tự lạ. Ghi bằng `[IO.File]::WriteAllText($f, $m, (New-Object Text.UTF8Encoding $false))`.

## Bổ sung 20/11/2026 chiều (0.6.3 – phiên 3)
- **Thử lại qua mạng khác phải giới hạn và an toàn:** wrapper tự chuyển Tor từng gửi một yêu cầu tối đa 3 lần (Tor → thẳng → Tor) kể cả POST. Quy tắc: tối đa 1 lượt qua đường dự phòng; GET/HEAD/OPTIONS thử lại khi lỗi mạng kiểu bị chặn, phương thức ghi chỉ thử lại khi lỗi xảy ra TRƯỚC khi tới máy chủ (DNS, TLS handshake) – `YomiAutoTor.safeToResend`.
- **Lưu Hive phải báo được thất bại:** hàm `_save` nuốt lỗi khiến nhập CSV báo "xong" dù không lưu. Trả `bool`, coi hộp null/đã đóng là lỗi, chức năng hàng loạt hoàn tác bộ nhớ và ném lỗi.
- **Khớp mờ không dùng cho nhập tự động:** "Solaris Plus" bị gộp vào "Solaris" (chứa nhau → điểm 0,9). Nhập CSV chỉ gộp khi tên/bí danh khớp chính xác (không dấu); khớp mờ chỉ để gợi ý.
- **Cấu hình đọc từ nhiều luồng (Kotlin ProxySelector):** gom host/cổng/danh sách vào một data class bất biến gán qua một `@Volatile`, đọc 1 bản chụp trong `select()`.
- **Đồng bộ trạng thái sang JVM/worker phải gửi cả trạng thái rỗng** (tắt công tắc, quên host) – điều kiện `if (list.isNotEmpty)` làm JVM giữ cấu hình cũ; bản chụp cho worker phải THAY THẾ chứ không cộng dồn.
- **Rà mã bằng tác nhân thứ hai trước khi dựng bản phát hành** (ChatGPT Codex /swarm @code_reviewer) tìm được 9 lỗi tiềm ẩn mà test hiện có không bắt – nên làm ở mỗi phiên bản, trước lần dựng cuối.
- **Note 9 `offline` (10:00–14:50) rồi tự `device`** – không do Samsung DeX (không có tiến trình DeX); kiểm định kỳ `adb devices` bằng job ngắn (`Start-Job` + `Wait-Job -Timeout`).

## Bổ sung 20/11/2026 tối (website 4 trang)
- **Bản mẫu của tác nhân có thể chứa dữ liệu bịa:** Antigravity điền SHA-256 "mẫu" trông như thật (bắt đầu đúng 8 ký tự `cd5e57c3…` rồi sai phần còn lại) và dung lượng làm tròn khác thật. Luôn thay toàn bộ nội dung mẫu bằng dữ liệu đối chiếu (Codex `CHECK_dl.md`: byte local = byte API, SHA local = `digest` API).
- **Hai tác nhân làm song song cần "hợp đồng đánh dấu"**: định nghĩa trước cấu trúc HTML (`section.chapter#id` / `section.dl-group#id`, lớp `p.path`, `ol.steps`, `.dl-sha[data-sha]`…) + dòng marker `<!-- GUIDE_SECTIONS -->` / `<!-- DOWNLOAD_SECTIONS -->` → ghép bằng thay thế chuỗi trong 1 bước. Khi khung (Antigravity) mong cấu trúc chi tiết hơn nội dung (Codex) – vd. `div.dl-primary`, `button.btn-copy` – Claude chuyển đổi bằng script khi ghép rồi kiểm số lượng (18 mục, 18 nút, 18 icon).
- **Tác nhân có thể ghi đè sửa của Claude:** Antigravity đợt 2 chép từ `merged/` nhưng `site.js` lại về chuỗi cũ ("· phiên bản"). Sau mỗi đợt, diff bản mới với bản ghép trước của Claude.
- **Kiểm website không cần trình duyệt thật:** Playwright + `/usr/bin/google-chrome` headless trong container: chụp 1280/390/tối, đo `document.documentElement.scrollWidth` (tràn ngang), chặn `api.github.com` khi chạy `file://`, kiểm TOC/tìm kiếm/nút Chép bằng `fill`/`click`, giả `user_agent` Android để thử gợi ý thiết bị. Tràn ngang hay gặp: URL dài trong `<code>` → `overflow-wrap:anywhere`.
- **Container của phiên có thể khởi động lại giữa chừng** (tiến trình `environment-manager … --session-mode resume`): tệp tải lên thành chỉ đọc, thư mục tạm có thể bị thay bằng tệp lạ. Không tin thư mục tạm cũ – dựng lại từ tệp trên máy chủ dự án (nguồn sự thật là thư mục trên máy).

## Bổ sung 21/11/2026 (0.6.4 – Claude Opus 5.5)
- **Chép bộ script bản trước bằng thay chuỗi: KHÔNG thay nối tiếp** `v0.6.2→v0.6.3` rồi `0.6.3→0.6.4` – lượt sau biến tag so sánh thành `v0.6.4` (chưa có) → sync báo "git không báo tệp overlay nào thay đổi". Thay tag so sánh SAU CÙNG hoặc dùng ký hiệu tạm; sau khi chép, `grep -n "diff .*v0\.6\."` trong `sync_<ver>.ps1` phải là tag bản TRƯỚC.
- **Đọc log nhiều phiên bản: lọc theo nhãn `[YH x.y.z (build)]` trước khi sửa** – log 13 có 77 ERROR nhưng hầu hết thuộc 0.5.9–0.6.2 (đã sửa); chỉ 5 nhóm thuộc 0.6.3. Dòng không nhãn là bản cũ (< 0.5.9).
- **Tor "dừng ở 100%: Done" mà vẫn báo chưa kết nối**: hết 90 s chờ đúng lúc bootstrap vừa xong, broadcast ON của TorService đến sau → kiểm `PROGRESS=100` + `status/circuit-established == 1` ở nhánh hết giờ (Kotlin) và thăm dò lại phía Dart.
- **Proxy nội bộ cho trình phát không được trả 502** khi đọc nguồn lỗi: mpv coi cả máy chủ hỏng. Lỗi → `302` về URL gốc; luôn có `.timeout()` cho yêu cầu playlist.
- **Giới hạn thời gian theo phương thức của cầu nối APK**: getPageList/duyệt/tìm 90 s, chi tiết/chương/video 3 phút; hết giờ coi như "bị chặn" → auto-Tor 1 lần.
- **file_picker 12**: `PlatformFile.bytes` không còn, `withData` deprecated → `await file.readAsBytes()`. **package:image** `decodeImage` có thể NÉM (PsdDecoder RangeError) với dữ liệu rác thay vì trả null → bọc try/catch.
- **Khớp tên theo nguyên từ cần độ dài tối thiểu ≥ 4 ký tự** (tên bộ "Tôi" khớp mọi tiêu đề có chữ "tôi").
- **Kho chết**: 404/410/451 (451 = gỡ theo DMCA) → cảnh báo 1 lần + hướng dẫn, không ERROR mỗi lần làm mới; thử `index.json` ↔ `index.min.json` (sugoi-modules chỉ có `index.json`).
- **device_bash giới hạn độ dài lệnh ~128 KB**: tệp dữ liệu lớn (bản dịch) ghi trong container bằng Write rồi `device_commit_files` vào máy.
- **`grep -r` trên ổ gắn của VM rất chậm** (quá 120 s với `overlay/lib`) → dùng `git grep` (~4 s).

## Bổ sung 21/11/2026 tối (0.6.4 – phiên 2)
- **Note 9 adb "offline"/biến mất khi cắm cáp = Samsung DeX trên PC** (`SamsungDeX.exe` tự mở, chiếm USB). Đóng DeX → `adb devices` về `device` ngay. Kiểm `Get-Process SamsungDeX` trước khi kết luận lỗi ủy quyền.
- **`adb devices`/`kill-server` có thể treo job runner** (2 phút timeout) – luôn bọc `Start-Job` + `Wait-Job -Timeout 20`; `adb start-server` qua `cmd /c` giữ handle → dùng `Start-Process adb start-server`.
- **`adb shell input text` không hiểu `%20` như dấu cách khi tác nhân tự mã hoá** – tên bộ thử thành "Tham%20Tu…". Kiểm ảnh trước khi nhận "ĐẠT"; với chữ có dấu/khoảng trắng dùng clipboard hoặc ADBKeyboard.
- **DropdownButton ở `ListTile.trailing` với chữ dài ép `title` thành 1 chữ/dòng trên điện thoại** (Frank Yomik "Chế độ xử lý"): đặt dropdown ở `subtitle` + `isExpanded: true` + `overflow: ellipsis`.
- **Trang NXB có thể trả HTTP 404 cho client app nhưng 200 cho trình duyệt** (AMAK) – nguồn tin HTML cần thử User-Agent khác/chấp nhận thân trang.
- **Sửa changelog sau verify** → cập nhật dòng băm trong `SHA256SUMS-<ver>.txt` giữ nguyên BOM/CRLF, rồi `sha256sum -c` trước khi phát hành.
- **Labels/uiautomator đọc tệp tạm cũ khi adb mất kết nối** (`Get-UiXml` đọc `%TEMP%\yh_ui060.xml` cũ) → xoá tệp tạm trước khi dump, đừng tin nhãn khi lệnh adb báo "not found".

## Bổ sung 25/11/2026 (0.6.5)
- **Logo màu đặc + `Image.asset(color:)` = khối đặc**: `appIconAssets[2]` được vẽ có tô màu ở 7 chỗ (thanh bên TV, Giới thiệu, Thêm, onboarding, loading, mv2) → logo mới (hình tròn tô màu) thành ô vuông. Cần bản **glyph** (hình trắng nền trong suốt): `assets/app_icons/icon-glyph.png`. Khi thay logo luôn tìm `appIconAssets[` + `color:`.
- **Phân loại bộ lọc theo giá trị lựa chọn**: nguồn đặt tên "Type" nhưng giá trị là Manga/Manhwa/Manhua → Quốc Gia. Tránh từ trùng nghĩa (`comic` là loại; `en/ja/ko/zh` là ngôn ngữ) – có ngôn ngữ như English/Vietnamese thì không xếp Quốc Gia.
- **Chuỗi raw Dart không escape được `'`**: `r'...[^"\'<>]'` lỗi biên dịch → dùng `r'''...'''`.
- **Che bí mật trong log**: `AppLogger.redactSecrets` che `api_key|login|token|password…=` trong URL (Danbooru). Chưa che JSON/header Authorization/Cookie/user:pass@ → 0.6.6.
- **Bản sao lưu rời máy** (đám mây/chia sẻ) không được kèm mục 8 (token, mật khẩu proxy); khoá API mới phải thêm vào `_sensitiveKeys`; cờ runtime (Tor) không đi theo bản sao lưu.
- **Đo dung lượng thư mục trên luồng UI** (`lengthSync` từng tệp) làm giật 1–2,4 s → `Isolate.run` + `statSync`, và không watch provider ở màn không hiển thị.
- **Android 6**: một số nguồn (MangaDex) lỗi TLS (`HTTP 0`/`Handshake failed`) dù đã thêm 121 CA gốc; ghi "Đã biết".
- **WebView2 Windows** đi qua proxy 127.0.0.1 khi cài đặt VPN bật dịch vụ cho WebView dù dịch vụ chưa chạy → `ERR_PROXY_CONNECTION_FAILED` (0.6.6: patches_066/V15).

## Bổ sung 25/11/2026 (0.6.6)
- **M-Extension-Server Windows "chưa cài"**: `locateWindows()` cần CẢ `java(w).exe` VÀ `MExtensionServer*.jar` trong `yomihub_bin\mes` hoặc `%APPDATA%\...\mes`. Gói 0.6.5 có `yomihub_bin\mes\jre` (dùng cho cầu khác) nhưng không có jar → mọi tiện ích Mihon lỗi. 0.6.6: tự cài nền 1 lần/phiên (`autoInstallWindows`), lỗi dùng `MesUnavailableException` và chỉ ghi 1 dòng/phiên.
- **Không tự dò cổng lạ làm cầu tiện ích** (Codex B2): chỉ dùng địa chỉ ApkBridge người dùng đã lưu; probe phải single-flight (Antigravity C2) để các nguồn chạy song song không nhận `null` giả.
- **vBook**: cấu hình plugin (`__vbConsts`) phải ở hàm NGOÀI, script ở hàm TRONG – script `var API_URL` trùng khoá config `API_URL` làm QuickJS báo "invalid redefinition of lexical identifier". `load()` gộp mỗi tệp 1 lần.
- **LNReader**: plugin luôn ghép `site + path` → truyền đường dẫn tương đối (`relPath`), không truyền URL đầy đủ (Hako sau khi đổi tên miền).
- **Windows WebView2 không đổi proxy khi đang chạy** (`withWebViewRoute` chỉ Android) → sau khi giải Cloudflare bằng WebView2 qua proxy, cho tiện ích/Booru đi cùng proxy cho host đó (`YomiVpnState.alignHostToWebView`), không bao giờ ép "đi thẳng".
- **Thanh điều hướng nổi (mv2)**: `extendBody: true` làm mọi màn có padding cố định bị che nút cuối (tab Thêm → "Giới thiệu"). Dùng `extendBody: false`.
- **Biến `var` trong Dart mất type promotion trong closure** (`torProxy` đổi từ final sang var → `Uri.parse(torProxy)` lỗi `String?`): tính bằng biến tạm rồi gán `final`.
- **Bản vá do tác nhân tạo bằng ghép chuỗi có ký tự `$`** (Antigravity `review_02`): `git apply --check` vẫn exit 0 nhưng tệp kết quả bị lặp nửa sau (2 lần `setJvmProxy`). Sau khi áp diff của tác nhân: đếm định nghĩa trùng / chạy analyze trước khi tin.
- **Đếm theo kho trên màn Kho tiện ích**: không gọi `getByItemType()` (quét toàn bộ nguồn) trong vòng lặp từng kho trên luồng UI → lập chỉ mục 1 lượt/loại.
- **flutter_test `OutsideTestException`**: gọi hàm có `expect()` ở cấp `group()` (ngoài `test()`) làm cả tệp test "Failed to load". Dùng `late final x = ...` trong group để chỉ tính khi test chạy.
- **Bản vá UI đổi cấu trúc cây widget** (Antigravity `ui_02`, `migrate_screen.dart`): `git apply --check` exit 0 nhưng ngoặc `)`/`]` đảo chỗ → lỗi biên dịch dây chuyền làm hỏng mọi test. Sau khi áp bản vá UI luôn chạy `dart analyze` trên tệp đó trước khi gộp thêm.
- **ListView trong `showModalBottomSheet` tự đệm vùng an toàn đáy** (padding null → lấy MediaQuery padding) → không cần bọc SafeArea; chỉ sheet có chiều cao cố định + ô nhập cần trừ `viewInsets.bottom`.
- **JVM: tuỳ chọn chẩn đoán cần mở khoá** (hotfix 0.6.6+60, 26/11): `-XX:-BytecodeVerificationRemote` (thêm ở 0.6.5 để né VerifyError) là tuỳ chọn *diagnostic* trên JDK 21 → thiếu `-XX:+UnlockDiagnosticVMOptions` **đứng trước** thì JVM in "VM option ... is diagnostic" và thoát ngay → M-Extension-Server chưa từng chạy được trên Windows suốt 0.6.5–0.6.6+59, mọi nhật ký chỉ thấy "không phản hồi"/"chưa cài". Mỗi lần đổi tham số dòng lệnh của tiến trình ngoài (java, xray, tor) phải chạy thử đúng dòng lệnh đó trên máy Windows thật (job `x066_mes_test`: gọi `/capabilities` chờ marker `mangayomiMihonBridge`), không chỉ đọc mã. Test nguồn `yh_066_win_mes_test.dart` khoá thứ tự 2 cờ.
- **WordPress.com gói Free (26/11, 0.6.7):** bỏ `<style>`, `<script>`, `<nav>`, `<svg>`, `<button>`, `<input>` và `backdrop-filter`/`inset` trong nội dung trang, nhưng **giữ style nội dòng** (gradient, grid, flex, box-shadow, transform, `min()`) → muốn giống hệt trang GitHub thì chuyển CSS thành style nội dòng (`Yomi-Website/tools/wp_inline.py`, bs4 + soupsieve), đổi thẻ ngữ nghĩa thành `div`, dựng tĩnh phần JS (mục lục), dùng template `template-blank` của theme Assembler. Không có media query → thay grid cố định bằng flex-wrap. Đẩy nội dung qua `wp.apiFetch` trong wp-admin, lấy tệp bằng `fetch` từ `raw.githubusercontent.com` (CORS *), không dán 100 KB qua công cụ JS.
- **Job dựng dài phải thả vào `jobs/pending/`, không phải `pending_fast/`** (26/11, 0.6.7): thả `x067_build_main2.ps1` nhầm vào `pending_fast` → runner nhanh bị chiếm cả dây chuyền; job nhanh lúc đó chuyển sang `jobs/pending`.
- **Script `*_<ver>` sinh từ bản trước phải sửa số build cứng** (`$code -ne '59'`, `[string]$buildNumber = '59'`, regex `Version="0\.6\.6\.0"`) – bước test dừng ngay ở 0.6.7 vì kỳ vọng '59'.
- **Samsung TV (Tizen) cài app qua CLI (27/11, 0.6.7):** `package-manager-cli` cần quyền Admin (mở UAC cho chủ dự án bấm); Certificate Manager chạy bằng `javaw.exe` – computer use không cấp quyền được → chủ dự án tự thao tác (tạo hồ sơ Samsung TV: author + distributor + DUID). Sau khi bật Developer mode phải tắt/mở lại hẳn TV thì cổng sdb 26101 mới mở. Lỗi `install failed[118]` ở 22% → chạy `tizen install-permit -s <ip>:26101` trước. Dùng `sdb push` + `sdb shell 0 vd_appinstall <appid> <path>` để thấy mã lỗi cụ thể (tizen install chỉ báo "Failed").
- **Lưu trữ + dọn máy (02/12/2026):** bản cũ chưa có Release → pre-release lưu trữ (`scripts/archive/archive_old_releases.ps1`), ảnh/log kiểm thử → `tests/` (JPG xem trước) + pre-release `tests-archive` (zip gốc). Luôn quét lại tài khoản/bí mật trước khi đưa lên: changelog cũ và `inputs/` từng chứa tài khoản Anime47. Sau `git filter-branch` phải xoá `refs/original` trước khi kiểm `git log --all -S`. Runner job đã TẮT (Task Scheduler `\YomiHub runners` Disabled) – bật lại trước khi dùng `jobs/`.

## Bổ sung 05/12/2026 (0.6.8 – Claude Opus 5.5)
- **Thư mục audit cũ vẫn là ĐẦU VÀO DỰNG:** đợt dọn 02/12 xoá `audit-0.5.6/coordination/BUILD_LOCK.txt` (khoá dây chuyền) và `audit-0.5.8/android6/` (jnilibs23, embedding yh23, AAR WireGuard/Tor đã vá, bộ CA) → `build_<ver>_android6.ps1` không chạy được. Dựng lại từ `D:\yh\build23` (bản dựng trước, cùng engine): chép `jniLibs/<abi>/*.so` + `MANIFEST.txt` (abi tệp kích_thước sha256), `app/libs/*.jar|*.aar`, `YhA6Future.kt`, `YomiA6Tls.kt`, `assets/yh_a6_cacert.pem`, tách lại `a6_tls.dart.tmpl` (thay PEM → `__PEM__`, nguồn CA → `__CA_SOURCE__`). Khi dọn máy: GIỮ hai thư mục này.
- **Lịch sử git đã viết lại (filter-branch 02/12):** mã băm cũ trong script (`3556145` = v0.6.6) không còn đúng → `sync_<ver>.ps1` so với **tên tag** (`v0.6.7`), không so với mã băm.
- **Tệp i18n KHÔNG sắp xếp khoá:** gộp bản dịch bằng `json.dumps(sort_keys)` làm đổi thứ tự cả 66 tệp (diff rác). Đúng: đọc dict, chỉ thêm khoá mới vào cuối, `indent=2, ensure_ascii=False` + `\n` cuối.
- **Flutter 3.47.6 không dựng chéo Windows ARM64** (`flutter build windows` không có `--target-platform`); chỉ dựng được trên máy ARM64. Gói x64 chạy trên Windows 11 ARM qua giả lập.
- **Bản sheet Antigravity đọc có URL bị bộ lọc bí mật che** (`[REDACTED-CREDENTIAL]`) → nó tự lấy ảnh thay thế. Tải đúng URL trong sheet bằng runner Windows (`Invoke-WebRequest`, UA trình duyệt); container bị chặn nhiều host ảnh (vecteezy, freelogopng, magnific, lapakgaming, seeklogo, pinimg).
- **Ảnh PNG "nền ca-rô in sẵn"** (Telegram pinimg) không có alpha thật → cắt theo hình tròn của logo (PIL `ImageDraw.ellipse` mask).
- **Reviewer của tác nhân ghi "ĐẠT/ngoặc cân bằng" nhưng bản vá vẫn lỗi biên dịch** (`bookshelf_feed_ui.dart` thiếu import `bookshelf_models.dart` → `Undefined class 'BsSeries'`). Luôn chạy `dart analyze` thật sau khi áp.
- **Log 04–05/12:** kho JSON viết tay sai cú pháp → `YomiLenientJson` (sửa dấu phẩy thừa/thiếu, chú thích, BOM) thay vì bỏ cả kho; kho 404 lặp mọi phiên → `YomiDeadRepos` (2 lần liên tiếp → bỏ qua 3 ngày); `GhMirror.getValid` phải thử gương cả khi lần đầu NÉM lỗi (timeout), không chỉ khi trả mã sai; "Network is unreachable" (errno 101) là offline giống "Failed host lookup"; vBook mã hoá phải kiểm `isKnownEncrypted` TRƯỚC khi tự cập nhật.
- **Plugin (Phương án A):** Flutter không nạp mã Dart lúc chạy → mã ở repo riêng + dựng chung; app chỉ tải DỮ LIỆU theo `manifest.json` (kích thước + SHA-256, staging → active, giữ backup_prev). Repo plugin của chủ dự án dùng **GPL-3.0** – không ghi đè LICENSE bằng khung Apache của tác nhân.

## 06/12/2026 – Bài học 0.6.8 (kiểm thử thiết bị)
- `jnilibs23/MANIFEST.txt` chỉ được liệt kê **thư viện đã vá cho API 23** (libflutter, libisar, libtor, libmpv, librust_lib_mangayomi, libyhcompat). Thư viện thường của app (liblyrebird, libhev-socks5-tunnel, libxray) bị Gradle strip → sha khác → bước a6build báo hỏng. Đã chuyển sang `jnilibs23/_app_libs_not_patched/`.
- Dòng `# timeout: N` của job runner tính bằng **PHÚT**, không phải giây.
- Tệp job .ps1 viết từ device_bash phải có **BOM UTF-8** (`printf '\xef\xbb\xbf'`) nếu có tiếng Việt, nếu không PowerShell 5 đọc sai dấu → TapText không khớp.
- PowerShell: `(...) .Substring()` (có dấu cách trước dấu chấm) là lỗi cú pháp → cả job không chạy (EXIT 1 ngay).
- Note 9 dùng bàn phím **Laban Key (Telex)**: `adb shell input text` bị đổi chữ (Test→Tét, picsum.photos→"pi sum.phốt"). Muốn gõ URL/mã: tạm `ime set com.samsung.android.honeyboard/.service.HoneyBoardService` rồi **trả lại** `com.vng.inputmethod.labankey/.LatinIME`.
- `TapText` ghép nhãn dạng `"$txt|$cd"` → regex phải là `(^|\|)Nhãn`, không dùng `^Nhãn`. Nhãn con của mục khác có thể khớp ("Nhật ký ứng dụng" khớp "Chia sẻ nhật ký ứng dụng") → neo `($|\|)` hoặc `&#10;`.
- `YomiTr.sections()` thay "Comic"/"Novel"/"Film & Movie" trong MỌI chuỗi qua `tr()` → tên hiển thị có chữ "Comic"/"Novel" bị dịch lặp; dùng "Manga/Manhwa", "Light Novel" (regex bỏ qua).
- Chụp màn Windows bằng computer-use: cửa sổ WebView2 và Command Prompt bị che (mask) → dùng job PrintWindow (`jobs/wincap068.ps1`, hàm `CapYomi`). Nút WinForms của Setup.exe không nhận click tự động → `PostMessage(hwnd, BM_CLICK)` qua UI Automation lấy NativeWindowHandle.
- Thư viện thật trên Note 9/Windows của chủ dự án có nội dung 18+: mọi ảnh chụp Thư viện/Duyệt/log thô đặt tên `PRIVATE_*`, không đưa lên GitHub.
- Antigravity có thể "ngủ" giữa chừng (cron vẫn chạy nhưng không làm): kiểm `PROGRESS_068_r4.md`; nếu đứng >30 phút, gửi lại `/swarm` với lệnh tiếp tục cụ thể.

### 0.6.9 (08/12/2026)
- **Cẩn thận `Path.GetFullPath` với đường dẫn ổ đĩa:**
  - `Path.GetFullPath("D:")` (ổ không kèm `\`) trả về THƯ MỤC HIỆN HÀNH của ổ D, không phải gốc ổ.
  - Vì vậy `TrimEnd('\')` rồi kiểm "gốc ổ" sẽ lọt: Setup 0.6.9 bản đầu cài nhầm vào thư mục làm việc.
  - Cách đúng: chỉ nhận `X:\…` hoặc `\…`, và chuẩn hoá bằng `GetFullPath(dir.TrimEnd('\') + "\\")`.
- **Trình gỡ cài đặt tự xoá chính nó:**
  - Lệnh `cmd /c ping … & del` phải chạy SAU `MessageBox`. Nếu chạy trước, cả 2 tệp còn bị khoá nên del lỗi.
  - Dùng vòng `for /l %i in (1,1,15) do (…)` để thử lại; đường dẫn truyền qua biến môi trường vì giá trị biến không bị cmd mở rộng lại.
  - Giai đoạn 1 (`<thư mục cài>\Uninstall YomiHub.exe`) còn khoá tệp đến khi giai đoạn 2 thoát.
- **Git Bash đổi `/quiet`, `/S`… thành đường dẫn** (`C:/Program Files/Git/quiet`) khi chạy tệp .exe: trình gỡ nhận không đúng tham số và mở hộp thoại ẩn, khiến lệnh treo. Chạy .exe có tham số `/x` qua PowerShell (`Start-Process -ArgumentList '/quiet'`) hoặc đặt `MSYS2_ARG_CONV_EXCL='*'`.
- **Isar `IsarLinks` (`manga.chapters`) trong `build`:**
  - Mỗi lần truy cập là một lần nạp ĐỒNG BỘ toàn bộ chương của bộ đó. Với thẻ bìa Thư viện, sắp xếp hoặc huy hiệu, nó nhân lên theo số bộ đang hiển thị, gây treo 2–5 s.
  - Dùng truy vấn thuộc tính bất đồng bộ (`where().mangaIdProperty().findAll()`) gom theo mangaId, tính lại sau `watchLazy()` (debounce).
- **Ghi mã nguồn có `\` bằng `node -e`/heredoc dễ mất dấu `\`** (regex Dart `[\/]` thành `[\/]`). Với dòng chứa `\` hoặc `${}` nên dùng công cụ Edit, rồi chạy test để bắt lỗi (0.6.9 bắt được nhờ `yh_069_fixes_test`).
- **Bản vá của tác tử khác cần đọc nội dung, đừng chỉ kiểm "áp được":** bản vá Tizen r1 thêm bộ chọn 1080p/720p/480p và 4 máy chủ cùng MỘT URL, đổi chất lượng không đổi nguồn (giao diện giả). Tôi đã sửa để chỉ hiện nguồn thật.
- **Claude Desktop chạy trong gói MSIX: ghi `HKCU\Software` từ phiên Claude là ghi vào registry ẢO** (`%LOCALAPPDATA%\Packages\Claude_*\SystemAppData\Helium\User.dat`).
  - Setup chạy từ phiên Claude thì `reg query` trong phiên vẫn thấy khoá Uninstall, nhưng Control Panel và Cài đặt thật không thấy.
  - Muốn kiểm Programs & Features phải chạy Setup ngoài phiên (người dùng bấm đúp). Tệp trong `%LOCALAPPDATA%` không bị ảo hoá.
  - Không dùng Task Scheduler để "thoát" vùng ảo: bộ phân loại quyền chặn. Nhờ chủ dự án kiểm.
- **Windows giữ khoá DLL vài giây sau khi tiến trình đã thoát.** Cài đè ngay sau `Kill` có thể lỗi "file is being used" giữa chừng và để lại bản cài hỏng. Phải chờ mở được tệp ở chế độ ghi độc quyền (`WaitUnlocked`), rồi thử lại từng tệp khi giải nén.
- **`WScript.Shell.CreateShortcut(path).Save()` chỉ nhận đường dẫn ANSI:** tên `.lnk` tiếng Việt ("Gỡ cài đặt YomiHub.lnk") lưu lỗi. Lưu dưới tên ASCII tạm rồi `File.Move`; khi đọc `.lnk` cũng chép sang tên ASCII trước.
- **Ảnh chụp và video màn hình Windows dễ lộ thư viện riêng:** cửa sổ YomiHub nằm sau hộp thoại Setup. Mọi ảnh/video có cửa sổ YomiHub phải đặt tên `PRIVATE_*` trước khi gom vào `tests/`.
- **AVD TV `YomiHub_TV_API34` là x86 32-bit** (abilist `x86,armeabi-v7a`): APK `x86_64` báo `INSTALL_FAILED_NO_MATCHING_ABIS`, phải cài `armeabi-v7a`. Phát video qua dịch nhị phân quá tải (khung 11–43 s), nên không kết luận được phát lại trên AVD này.
- **Bước dựng có thể treo im lặng (0.7.0, 10/12/2026):** bước `tv` của run_070_main dừng ở dòng "tree-shaken" lúc 20:40 và đứng yên tới 21:14 (Gradle daemon dùng lại từ bước apk, 0 CPU, không có gen_snapshot). Dây chuyền không có hạn giờ nên chờ mãi, và tôi chỉ phát hiện khi chủ dự án hỏi.
  - Dấu hiệu: log `logs/b070_tv.txt` không đổi và tổng CPU java/dart không tăng sau nhiều phút.
  - Xử lý: dừng cây tiến trình `run_070_main` + daemon Gradle/Kotlin, nhả `BUILD_LOCK`, chạy lại `-RunSteps tv,...`.
  - Phòng: watchdog trong autosave 5 phút (quy tắc 07, bổ sung 10/12/2026) tạo `jobs/ALERT_STALL_070.txt` khi đứng yên ≥ 10 phút.
- **`Get-YhDefines` trả 1 tham số dính liền (0.6.9 → sửa 0.7.0):** `Get-YhCloudDefines` trả 1 phần tử thì PowerShell trả **chuỗi**; `chuỗi + @(mảng)` = 1 chuỗi. Năm `--dart-define` dính thành một, khoá Dropbox mang cả đoạn và **không Client ID Google nào được định nghĩa**. Đây là gốc lỗi "Bản dựng này chưa có cấu hình đăng nhập Google" và hỏng Dropbox ở 0.6.9.
  - Cổng kiểm cũ "ID có trong app.so" vẫn qua vì ID nằm lẫn trong giá trị Dropbox → phải kiểm thêm **không có chuỗi `--dart-define=` trong app.so/libapp.so**.
  - Luôn bọc `@(...)` khi nối kết quả hàm PowerShell; log dựng phải che `*_SECRET`/`CLIENT_ID`/`APP_KEY`.
- **11/12/2026 – Dây chuyền dựng chết theo Claude Desktop:** phiên chờ quá 60 phút thì Remote Control dọn phiên (idle sweep). Sau đó app tự cập nhật ngầm (stealth update) và tắt mọi tiến trình con, kể cả `Start-Process` chạy từ shell của Claude. Bước win 0.7.0 chết lúc 00:37, không ai biết cho tới 05:41. Cách làm: tác vụ dài (dây chuyền, autosave/watchdog) phải tạo bằng `Invoke-CimMethod Win32_Process -MethodName Create` (nằm ngoài job của app) hoặc qua runner `jobs\pending`; xem `%LOCALAPPDATA%\Claude\logs\main.log` (dòng `stealth-update`) khi tiến trình biến mất không rõ lý do.
- **11/12/2026 – Không dùng `tail -F` (Git Bash) để theo dõi tệp status mà PowerShell đang `Add-Content`:** tail giữ handle không cho ghi chung, dây chuyền báo "being used by another process" và mất dòng status (bước vẫn chạy). Theo dõi bằng vòng lặp đọc `Get-Content -Tail` hoặc `grep` định kỳ.
- **11/12/2026 – `exit(0)` trên Windows treo sau khi đóng cửa sổ:** cửa sổ ẩn, log ghi "[Thoát] dừng 4 tiến trình phụ", nhưng YomiHub.exe vẫn sống hơn 2 phút, 1 luồng, chiếm trọn 1 nhân CPU. Nguyên nhân: ExitProcess chạy phần dọn DLL (media_kit/Rust/Isar) và kẹt ở đó. Cách làm: `WinProc.terminateSelf()` gọi TerminateProcess(GetCurrentProcess) sau khi đã flush log và trả proxy. Kiểm "đóng app" phải đo **tiến trình biến mất**, không chỉ cửa sổ biến mất.
- **11/12/2026 – Lại để cửa sổ Setup mở làm hỏng bước `pack`** (bài học 0.6.8). Hộp "Thông báo – Cài đặt thành công" vẫn giữ Setup.exe trong `output\`. Cách làm: sau khi cài thử phải bấm OK và kiểm `Get-Process *Setup*` rỗng trước khi chạy pack. Nên cài thử từ **bản sao** của Setup.exe nằm ngoài `output\`.
- **11/12/2026 – Quy tắc 21 với bản sửa chỉ cho Windows trong `lib/` dùng chung:** vẫn phải dựng lại APK (apk, tv, a6build) để tag khớp gói. AOT Android tự bỏ mã nhánh `Platform.isWindows` (libapp.so không chứa `TerminateProcess`, `OpenProcess`), nên đổi hành vi Android là không có, nhưng hash gói thay đổi.
- **11/12/2026 – PowerShell 5.1:**
  - `adb exec-out screencap -p > f.png` làm hỏng ảnh (thêm BOM, đổi byte) → dùng `screencap -p /sdcard/x.png` + `adb pull`.
  - `"…/$u?t=…"` bị hiểu là biến `$u?t` → dùng `${u}`.
  - Thông điệp commit có dấu ngoặc kép truyền cho git qua `-m @'…'@` bị tách thành pathspec → viết ra tệp rồi `git commit -F`.
- **11/12/2026 – `plugin_sync_070.ps1` tính RepoRoot sai** (script đã chuyển sang `scripts/release`, còn tính lùi 3 cấp) → báo thiếu 276 tệp. Truyền `-RepoRoot <gốc dự án>`. Bản sau nên sửa mặc định thành 2 cấp.
- **11/12/2026 – Repo Yomi-Website trên máy có thể đã cũ** (bản 0.6.9 được commit từ máy khác/phiên cloud): luôn `git fetch` + `git status -sb` trước khi sửa. Lần này sửa trên bản 0.6.7, push bị từ chối, phải làm lại trên `origin/main`. Bản cũ để ở nhánh cục bộ `bak-web070-tren-ban-cu`.
29. **Bản clone trên máy chủ dự án có thể cũ hơn GitHub** (bản 0.6.9 và Yomi-VPN được commit từ phiên khác). Lần 0.7.0 tôi sửa trên bản 0.6.7 nên push bị từ chối. → Luôn `git fetch` + `git status -sb` trước khi sửa; nếu bị sau `origin/main` thì `git merge --ff-only` trước. (11/12/2026)

- **APKPure qua Claude in Chrome (11/12/2026):** tài khoản đang giữ `com.yomihub.app` là `Kiritokmn` (không phải `Kiritokmn1`). file_upload tối đa ~10 MB mỗi lần, nên chia APK thành phần 9 MB, ghép trong trang bằng `new File`, kiểm tra SHA-256, rồi gán ô tải lên bằng `DataTransfer`. Khi một bản đang chờ duyệt, console khóa nút tải lên, nên mỗi lần chỉ gửi được một APK.

## Bài học 0.7.1 (13/12/2026)
- **Dart `whenComplete(() => x.remove(k))`**: callback dạng mũi tên trả về giá trị của `remove` (chính Future đang chờ) → Future tự chờ chính nó, treo vĩnh viễn. Viết callback dạng khối `{ x.remove(k); }`.
- **PowerShell không phân biệt hoa thường tên biến**: `$O`/`$o`, `$T`/`$t` (kể cả tham số hàm) là MỘT biến – đã làm hỏng 2 job 0.7.1. Đặt tên khác hẳn (`$OUT`, `$LOG`).
- **Hàm PowerShell dùng `Write-Output` để ghi log** sẽ trộn dòng log vào giá trị trả về → `$ret.Prop` lỗi dưới StrictMode. Ghi log bằng `Write-Host`/`Add-Content`.
- **PowerShell 5 + `$ErrorActionPreference='Stop'` + `native.exe 2>&1`**: mọi dòng stderr (adb in "Performing Push Install" ra stderr) thành lỗi dừng. Dùng `Continue` quanh lệnh native hoặc `cmd /c "… 2>&1"`.
- **Bản vá của Antigravity phải rà như mã người khác**: r1 có 4 hồi quy test + gọi hàm không tồn tại; script AVD r2 hỏng 2 lỗi ngay lần chạy đầu. Luôn `git apply --check`, `rg` hàm được gọi, chạy test trước khi tin.
- **uiautomator không đọc được nhãn Flutter đáng tin** (AVD Android 6): chạm theo nhãn hụt, 1 lần chạm nhầm mở trình duyệt hệ thống. Kiểm tay/computer use bằng ảnh chụp đúng tỉ lệ; regex kiểm chữ phải có ranh giới từ (`\bComic\b` – "comical" trong mô tả phim gây báo nhầm).
- **"Không xem được phim" có 2 nguyên nhân khác nhau**: CDN trả 403 (lỗi nguồn) và DNS nhà mạng chặn tên miền (NXDOMAIN, DoH phân giải được). Kiểm `nslookup` + DoH trước khi sửa trình phát. Lần mở đầu qua proxy 127.0.0.1 có thể lỗi chập chờn – mở lại phát được (để 0.7.2).
- **adb với Note 9 chập chờn qua USB** dù Windows vẫn thấy ADB Interface: thêm `adb wait-for-device`, kiểm `adb devices` ngay trước mỗi lần chạy, đổi cáp/cổng.
- **Sửa changelog sau khi đóng gói ⇒ phải chạy lại `pack` (+`a6copy`,`verify`)**; pack tạo lại Setup.exe/appxbundle nên SHA đổi → cập nhật README/website theo `SHA256SUMS` mới, không dùng số cũ.

## Bài học 0.7.2 (14/12/2026)
- **Script kiểm chép tệp "đã đổi" phải so với tag bản trước (`v0.7.1`), không so với HEAD**: tự lưu 5 phút commit liên tục nên `git diff HEAD` rỗng → tệp mới không được chép sang thư mục dựng (lỗi "không tìm thấy library_template.dart").
- **Bản vá tác nhân chỉ qua `git apply --check` là CHƯA đủ**: I/07 trùng tên `HttpRequest/HttpHeaders` (`dart:io` vs `rhttp`) → không biên dịch; L/01 gọi hàm đã đổi tên; test gọi API không tồn tại (`YomiHive.init`, `YomiPrefs.close`, `Source.sourceCodeLanguage`). Bắt buộc `flutter analyze` + chạy test trên máy dựng trước khi coi là áp xong.
- **Hai bản vá viết riêng có thể không khớp nhau**: I/06 thêm `logSkipOnce` + bộ đếm, L/04 đổi đường gọi sang `logGoneSummaryOnce` → bộ đếm của I/06 luôn 0. Khi áp nhiều nhóm chạm cùng tệp, chạy test của CẢ hai nhóm sau khi áp xong toàn bộ.
- **`Timer` trong singleton tĩnh làm hỏng `testWidgets`** ("A Timer is still pending…"): chỉ hẹn giờ lưu khi kho đã mở (`_box != null`), `resetForTest` huỷ timer.
- **Windows: Hive còn giữ tệp → `tearDownAll` xoá thư mục tạm lỗi errno 32**: bọc try/`FileSystemException`.
- **`Isar.open` trong test phải đủ schema phụ thuộc**: `SettingsSchema` cần `SourceSchema` (+History, Track) – thiếu là IsarError ngay lúc mở.
- **Băm icon**: `Get-FileHash` trả chữ HOA, Python `hashlib` chữ thường → thống nhất chữ thường khi ghi JSON và khi so.
- **Không gọi `flutter` trong job nhanh (`pending_fast`)**: `flutter --version` có thể treo tới hết giờ job (tải lại SDK/telemetry).
- **Git trong job dùng `GIT_CONFIG_GLOBAL=D:\yh\.gitconfig`** báo "Author identity unknown" → job commit dùng git hệ thống `C:\Program Files\Git\cmd` như autosave.
- **Windows ARM64**: Flutter chỉ dựng ARM64 trên máy chủ ARM64; máy chủ x64 không dựng chéo được → phát hành x64, ghi giới hạn (Windows 11 ARM chạy x64 qua giả lập). Win7/8, x86, ARM32 không khả thi.
- **Đối tượng Isar giữ trong `manga.value` là bản chụp lúc nạp**: hiển thị hay `save()` lại đối tượng cũ sẽ ghi đè trạng thái mới hơn (đánh dấu, `lastPageRead`). Đọc lại theo lô (`getAllByIds`) trước khi hiển thị/ghi.

## 14/12/2026 (0.7.2 phiên 2) – job PowerShell cho Note 9
- Job `.ps1` có chữ tiếng Việt (nhãn "Thông báo", "Cài đặt"…) **phải có BOM UTF-8**: PowerShell 5 đọc tệp không BOM theo ANSI → nhãn thành ký tự lỗi → `Khong thay nhan`. Khi tạo job từ VM: `printf '\xef\xbb\xbf' > job.ps1` rồi mới ghi nội dung.
- PowerShell không phân biệt hoa thường: tham số hàm `$t` đè biến script `$T` (đường dẫn `note9_ui_072.ps1`) → "The term 'Thư viện' is not recognized". Đặt tên biến đường dẫn rõ ràng (`$Scr`), tham số hàm `$act,$txt,$dst`.
- Thoát trình phát: Back 1 lần là về màn trước; Back 2 lần ra màn hình chính nhưng phim vẫn phát nền → cổng foreground của `note9_ui_072.ps1` dừng và tạo `antigravity/STOP_DEVICE.txt` – nhớ xoá trong job sau.
- `screencap` không chụp được lớp video mpv (ảnh đen 0,0) – chứng minh phát bằng thanh tiến trình tăng giữa 2 ảnh + `dumpsys audio state:started`.
- **Windows "Stack Overflow" (0.7.2):** mọi provider dạng `async* { yield* repo.watch() }` hoặc `async* { await for (... watch()) yield ...}` có thể tràn ngăn xếp nhỏ của Windows khi nhiều sự kiện Isar dồn lại (11 630 khung `_createAsyncStarCallback`). Quy tắc: provider luồng **trả thẳng** `repo.watch...()`; cần biến đổi thì `.map(...).distinct()`; không viết `async*` mới. Logger phải cắt dòng trước regex và không bao giờ ném lỗi (regex `.+` trên chuỗi 700 000 ký tự → `FormatException: Stack overflow` che mất lỗi gốc).
- Job PowerShell: `foreach($r in …)` đè `$R` (không phân biệt hoa thường) – lần 2 sau `$t`/`$T`. Đặt tên vòng lặp khác hẳn (`$proc`). `Set-Content -NoNewline` không có ở PowerShell 5.0 cũ trên runner → dùng `[IO.File]::WriteAllText`.
- **Gốc lỗi Windows "Stack Overflow" khi mở phim (0.7.2, xác nhận 23:00):** không nằm trong mã app mà ở `flutter_qjs` `HandlePromises._doHandlePromise` – vòng chờ Promise viết bằng `await Future.delayed(20ms, () => fnEvaluatePromise())` đệ quy; Promise JS dài ~46 s → ~2 300 tầng, giải phóng đồng bộ → tràn stack 1 MB (Windows). Bài học: khi stack toàn khung `dart:async` (`_createAsyncStarCallback` do AOT gộp mã), tìm vòng **poll/retry đệ quy bằng `await`** trong cả package (`pub-cache\git\…`), không chỉ `async*` của app. Sửa bằng `Timer.periodic`/vòng `while` – `pending_073/00_*.patch`.

## Bổ sung 15/12/2026 (0.7.3)
- **`git apply` trên Windows đổi tệp sang CRLF** (`core.autocrlf=true`): áp 17 bản vá Antigravity bằng job PowerShell làm 84 tệp overlay/tizen thành CRLF → 6 test cũ dò chuỗi mã nguồn có `\n` (yh_050, yh_052, yh_054…) hỏng ở bước test của dây chuyền. Áp bản vá bằng `git -c core.autocrlf=false apply`, hoặc sau khi áp chạy chuẩn hoá LF (python thay `\r\n`→`\n` cho các tệp trong `git diff --name-only <tag> -- overlay tizen`), và kiểm `grep -c $'\r'` trước khi dựng.
- **Nhân script theo phiên bản bằng sed: thay số mới trước, số cũ sau.** `s/v0.7.1/v0.7.2/; s/0.7.2/0.7.3/` biến mốc so sánh `v0.7.1` thành `v0.7.3` (tag chưa có) → `sync_073 -Regen` báo "git không báo tệp overlay nào thay đổi". Đúng: `s/0.7.2/0.7.3/g; s/v0.7.1/v0.7.2/g` (như `claude_check_073.ps1`), rồi `grep -n "v0\.7\.[0-9]"` kiểm từng script.
- **Bản vá của tác nhân chưa chạy test** (Antigravity bị cấm `flutter test`): r1 0.7.3 có 2 lỗi biên dịch (thiếu import `flutter_riverpod` cho `.select`; `List<dynamic>` khi spread `?? []`) và 5 test sai (Hive ghi đĩa trong `testWidgets` cần `tester.runAsync` + `pumpAndSettle`; tiêu đề có số đếm; số tab sai) nhưng cũng phát hiện 2 lỗi thật của app (hộp Hive `yomihub_browser_history` mở kiểu dynamic khi sao lưu làm `Box<String>` ném lỗi; regex hậu tố chương xoá tên phụ sau `|`). Luôn chạy analyze + test của bản vá TRƯỚC khi dựng.
- Hộp Hive có kiểu (`Box<String>`) phải được mọi nơi mở đúng kiểu đó; mở `YomiHive.open(name)` (dynamic) ở chỗ khác làm `Hive.box<String>(name)` ném `HiveError` cho tới khi app khởi động lại.
- (15/12, 0.7.3) Dừng tay `run_0xx_main.ps1` bằng Kill-Tree **không** xoá `audit/audit-0.5.6/coordination/BUILD_LOCK.txt` → lần chạy sau đứng ở "cho khoa" (kiểm lại mỗi 60 s, tối đa 6 giờ). Sau khi dừng, chuyển tệp khoá vào `_to_delete/` (đã chắc tiến trình cũ tắt).
- (15/12, 0.7.3) `claude_check_0xx.ps1` chép tệp vào **cùng** thư mục build với pipeline (`D:\yh\build\mangayomi`) → không chạy kiểm khi pipeline đang ở bước apk/tv/a6build; hoặc dừng pipeline, kiểm, rồi dựng lại từ sync.
- (15/12, 0.7.3) Bản vá Kotlin của tác nhân phụ (Antigravity F/01) dùng lớp mới mà thiếu import – test Dart không bắt được, chỉ lộ ở `compileReleaseKotlin`. Khi nhận bản vá `.kt`, grep tên lớp mới với các dòng `import`.
- (15/12, 0.7.3) `git -c core.autocrlf=false apply` vẫn để lại CRLF trên đĩa vì `.gitattributes` có `* text=auto` → sau mỗi lần áp bản vá chạy bước chuẩn hoá LF (so với v0.7.2: chỉ đổi tệp gốc là LF).
- (15/12, 0.7.3) **Văng trình đọc chương 0 trang:** `RangeError (length): Valid value range is empty: 0` + `Invalid argument(s): 0` + `Null check` lặp 6 lần (log 14/12 23:15) do trình đọc tính chỉ số trang khi danh sách trang rỗng → mọi chỉ số đi qua hàm kẹp biên và vẽ khung trống trước khi dựng PageView.
- (15/12, 0.7.3) **Đối chiếu tài liệu với mã trước khi phát hành:** Copilot C3 bắt "ghi JSON sao lưu ngoài khung UI" là SAI (chia đợt trên UI isolate rồi mới `Isolate.run`), "mục lồng hiện dạng ô chọn" SAI với `TextFilter` (ô nhập chữ), "ẩn hết đường vào" trên TV là PHÓNG ĐẠI. Mỗi câu README/changelog phải có `tệp:dòng`.
- (15/12, 0.7.3) **APK điện thoại chạy trên TV ≠ bản YumiHub Android TV:** chặn theo `kIsTvBuild` chỉ áp bản TV; `isTv` lúc chạy có lối thoát "Anime-only TV layout" (cố ý). Khi rà "ẩn Comic/Novel trên TV" phải nói rõ đang nói bản nào.
- (15/12, 0.7.3) Sau khi Antigravity/Copilot áp bản vá vào overlay qua `git apply`, mã phát hành phải = mã đã dựng: sửa phát sinh sau sync cất vào `pending_<ver+1>/` (bản vá C4 để `audit/audit-0.7.3/pending_074/`).
- (15/12, 0.7.3.1) Khi đổi hành vi (ví dụ logo glyph → ảnh gốc), tìm test bị ảnh hưởng bằng `grep -r` **đệ quy** trong `overlay/test/` (có thư mục con `test/widgets/`), không chỉ `test/*.dart` – lần 5 dừng ở bước test vì sót 2 test onboarding.
- (15/12, 0.7.3.1) "Logo" của chủ dự án gồm cả logo **trong ứng dụng** (thanh bên TV, Thêm, Giới thiệu, màn chào, màn tải), không chỉ icon cài đặt: hằng `yomiLogoAsset` (ảnh gốc, không tô màu). Không dùng `appIconAssets[2]` (glyph) làm logo. Kiểm thiết bị phải xem ảnh thật, không tin nhãn "ĐẠT" của kịch bản.
- (15/12, 0.7.3.1) Dừng dây chuyền rồi sửa thêm: kiểm nhanh trên thư mục build đang rảnh (`D:\yh\buildwin` khi Android đang dựng; `D:\yh\build` khi đã qua bước tv) để không trộn mã với bản đang dựng. Truyền mảng PowerShell cho `dart analyze` ra "Analyzing bin..." → ghi đường dẫn tường minh.
- (15/12, 0.7.3.1) Đầu vào dựng Android 6 (`audit/audit-0.5.8/android6/`) bị xoá **lần thứ 2** (02/12 và 15/12 14:38 – quy tắc dọn "tệp nhị phân trong audit cũ"); thư mục bị gitignore nên không có bản trên GitHub. Khôi phục: `jnilibs23/*.so` chép từ `D:\yh\build23\mangayomi\android\app\src\main\jniLibs` (đối chiếu SHA trong `MANIFEST.txt`); AAR yh23 dựng lại từ bộ đệm Gradle bằng `scripts/build/a6_cp_remap.py` (xem `audit-0.5.8/android6/AAR_YH23_README.md`). Bước sync của a6build ghi đè `build23\android\app\libs` → không coi đó là bản sao lưu AAR.
- (15/12, 0.7.3.1) Kiểm cài đặt Windows bằng `output\<ver>\…-Setup.exe` → sau khi cài xong phải đóng trình cài (tiến trình còn mở khoá tệp) trước khi dây chuyền chạy lại bước pack ("The process cannot access the file … Setup.exe"). Tốt hơn: chép Setup.exe ra thư mục tạm rồi chạy bản chép.

## Bổ sung 24/12/2026 (0.7.4)
- **App ì mà không biết vì sao: đo trước, đừng đoán.** 0.7.4 đã nghi quét thư mục cục bộ, làm mới kho và gắn nguồn; CPU profile chỉ ra thủ phạm khác (huy hiệu Tiện ích, 74 % luồng giao diện). Cách làm: dựng APK `--profile` cùng khoá ký, cài đè `-r`, `adb forward` cổng VM service, gọi `getCpuSamples` cho giây 2–45.
- **Không `watch()` hay `findAll()` trên bảng `Source` nếu chỉ cần đếm hoặc so phiên bản.** Mỗi dòng mang cả mã tiện ích (có cái vài MB). Dùng truy vấn thuộc tính và `watchLazy`. Không tạo luồng Isar trong `build()`.
- **Trước khi ghi, so giá trị cũ.** Ghi lại đúng giá trị cũ vẫn kích mọi `watch()`. Nhiều dòng thì ghi theo lô.
- **Tuỳ chọn dạng danh sách của mpv:** đặt `""` tạo một mục rỗng, không phải danh sách rỗng. Muốn xoá dùng `change-list <tuỳ chọn> clr ""`.
- **Tệp cấu hình chép ra máy người dùng một lần thì sửa trong gói là chưa đủ:** phải có bước sửa tệp đã chép, và giữ nguyên tệp người dùng tự đổi.
- **Ảnh chụp màn hình đen không chứng minh phim đen, cũng không bác bỏ:** đối chiếu cùng một tập với một cấu hình khác trên cùng máy.
- **`flutter test --total-shards` chia theo từng test, không theo tệp:** tệp có các test nối tiếp nhau (`yh_063_bookshelf_test.dart`) sẽ hỏng giả. Muốn chạy song song thì chia danh sách tệp.
- **Trong `testWidgets`, luồng và `Timer` thật bị treo:** test logic không có giao diện thì dùng `test`.
- **Không gọi `setState` của widget cha trong `dispose()` của widget con:** bản release không báo lỗi, nhưng widget cha bị đánh dấu chờ vẽ mà không có khung nào được hẹn, nên giao diện đứng luôn. Bản debug báo "setState() called when widget tree was locked".
- **Chuyển từ trình phát gốc sang trang web phải khoá trước, dừng sau:** đặt cờ "đang rời" ngay dòng đầu, trước mọi `await`, để lỗi tới muộn, hết phim hay đổi máy chủ không mở thêm lần nữa.
- **Trình duyệt dừng phim khi script bật tiếng mà người dùng chưa thao tác:** phát tắt tiếng rồi `muted = false` làm phim dừng. Kiểm `v.paused` sau khi bật tiếng, nếu dừng thì chạy tiếp không tiếng.
- **Test với dữ liệu đúng dạng đã lưu:** test YouTube dùng link đầy đủ nên đạt, còn tập thật lưu mã video trần nên hỏng. Lấy mẫu từ tiện ích, không tự nghĩ ra.
- **adb "offline" khác "unauthorized":** "offline" là điện thoại không trả lời, đừng nhắc chủ dự án bấm Cho phép.
- **Không dùng `Navigator.pushReplacement` trên route của go_router:** go_router không biết route đã bị thay, nên khi quay lại dựng lại trang cũ và mất thanh điều hướng. Đổi nội dung bên trong route, hoặc dùng `context.replace`.
- **Trình tải phải đi cùng đường mạng với trình phát** (DNS, HTTP/2, header, đổi máy chủ). Phim phát được không có nghĩa là tải được, phải thử riêng.
- **Luật đổi địa chỉ theo tên miền phải khớp trọn tên miền:** biểu thức khớp một phần đã đổi nhầm máy chủ ảnh của trang khác.
- **Bộ kiểm tiện ích `run-tests.mjs` cần mạng thật:** chạy trong máy đám mây sẽ ra 0/197 vì tên miền bị chặn, không phải tiện ích hỏng. Chạy trên máy chủ dự án.
- **Trạng thái suy ra từ vị trí phát phải biết ai gây ra cú nhảy:** cùng là "từ 10:00 về 0:20", người xem tự tua khác với luồng tự khởi động lại. Đánh dấu ngay tại nơi người xem ra lệnh.
- **Màn hình mới nào cũng phải có đường đi bằng điều khiển từ xa:** nút chỉ hiện bằng chạm thì trên TV coi như không có.
- **Máy chủ báo 404 mà gọi tay lại được 200 thì in đúng địa chỉ đã gửi đi** trước khi nghi TLS hay vân tay trình duyệt. Hàm "làm sạch" địa chỉ ở tầng mạng có thể đã đổi nó; địa chỉ nội bộ của app phải được miễn.
- **Bấm Back rồi mở lại app là ca thử bắt buộc, và phải nhìn màn hình thật:** 0.7.3.1 phát hành với lỗi kẹt ở logo vì chưa ai thử; `am start` báo "mở lại 87 ms" không có nghĩa là app đã vào được. Thử cả "Không giữ hoạt động" và vuốt khỏi danh sách gần đây khi VPN đang chạy.
- **Không để engine Flutter thứ hai chạy trong cùng tiến trình:** nó dừng mãi ở `Isar.open`. Back ở màn hình gốc thì `moveTaskToBack`; activity đã bị huỷ thì mở lại bằng tiến trình mới (`YomiRestartActivity`).
- **Thư viện mã hoá `aws-lc` treo trên Android nhân dưới 3.17** (Android 6, hộp TV cũ) vì chờ đủ 256 bit ngẫu nhiên. Android dùng `ring`. Bước verify chặn APK còn `aws_lc` hoặc `RNDGETENTCNT` trong `librust`.
- **Cargokit báo lỗi mà Gradle vẫn ra APK với thư viện cũ:** bước dựng phải tìm dòng lỗi trong log và dừng, rồi kiểm nội dung thư viện trong APK. gcc nằm trong đường dẫn có dấu cách không liên kết được.
- **"Tải xong" phải kiểm nội dung tệp:** máy chủ HLS không phải lúc nào cũng có `.m3u8` trong địa chỉ, nên app từng lưu danh sách phát thành `.mp4`. Nhận dạng bằng vài byte đầu; ghi vào tên tạm rồi mới đổi tên.
- **Ghi tệp lớn có thể hết bộ nhớ thì không dùng `IOSink`:** lỗi đĩa đầy lọt ra ngoài `try`. Dùng `RandomAccessFile`; ghép đoạn nào xoá đoạn đó để không cần chỗ gấp đôi.
- **Tên miền trả 200 chưa chắc còn dùng được:** `www.rophimhd.com` trả trang giới thiệu không có phim. Dò tên miền phải nhìn nội dung.

## Bổ sung 28/12/2026 (0.7.5 – nhật ký cài tiện ích)
- **Lỗi bị nuốt ở tầng gom kho:** `refreshExtensionRepos` bắt lỗi từng kho rồi trả về bình thường, nên nút Cài tưởng đã xong. Cách chắc chắn là kiểm kết quả sau khi chạy (tiện ích có mã trong máy chưa), không chỉ dựa vào `catch`.
- `logOnce` cho lỗi mạng làm lần bấm cài thứ hai trong cùng phiên không để lại dấu vết.
- **Bản dựng "đứng" chưa chắc là treo (28/12/2026):** Gradle ít CPU, nhật ký im. Xem `jstack <pid>` (luồng nằm ở `FileDispatcherImpl.read0` là đang đọc đĩa) và hàng đợi đĩa (`Win32_PerfFormattedData_PerfDisk_PhysicalDisk`). Lần này ổ D là đĩa cơ, hàng đợi 31 vì tác nhân khác quét tệp cùng lúc. Không dừng bản dựng khi số MB đọc vẫn tăng.
- **Thanh ẩn bằng `height: 0` vẫn vẽ các nút con ra ngoài** nếu không đặt `clipBehavior`. Dời nút sang `bottomNavigationBar` làm lộ thanh ẩn bên dưới; phải mở màn thật để kiểm, bài kiểm bố cục không bắt được.
- **Ngưỡng bề rộng theo dp phải thử đúng 411 dp:** 411/3 = 137 nên ngưỡng 136 bỏ lọt Note 9.

- **28/12/2026, dựng Windows riêng lẻ báo `linking with x86_64-w64-mingw32-gcc failed`:** biến `CARGO_TARGET_X86_64_PC_WINDOWS_GNU_LINKER` trước đây chỉ được đặt ở bước Android, nên bước Windows chỉ chạy được khi nối sau bước đó. Nay `run_075_main.ps1` đặt ngay đầu. `-RunSteps` luôn chạy theo thứ tự cố định trong script, không theo thứ tự gõ vào.

- **28/12/2026, tính năng "không chạy" mà mã đúng:** Lập chỉ mục tải xuống ra 0 mục vì dữ liệu thật khác giả định (vị trí lưu trỏ ổ `E:` nay là `D:`, thư mục kiểu Mihon). Đọc mã và kiểm thử tự động không thấy được; phải thử với dữ liệu thật trên máy người dùng trước khi báo đã sửa.
- **28/12/2026, phim bị chặn DNS không mở dù máy chủ còn sống:** DNS-over-HTTPS trả nhiều địa chỉ, vài địa chỉ chết. Đừng kết luận "tên miền đã chết" từ nhật ký; dùng `curl --doh-url` thử thẳng. Cách sửa là thử nhiều địa chỉ lệch nhau 300 ms, không thử từng cái.
- **28/12/2026, trình phát web trông đen trên ảnh chụp:** ảnh chụp toàn màn hình ẩn cửa sổ WebView2. Chụp riêng cửa sổ ứng dụng và đo âm thanh của `msedgewebview2` trước khi kết luận.
- **28/12/2026, không kết luận từ một ảnh chụp trễ:** cửa sổ nhỏ trên Note 9 từng bị báo hỏng nhầm vì chỉ chụp một ảnh sau vài giây. Chụp 5 ảnh liên tiếp rồi mới kết luận.
- **28/12/2026, phim trên máy hiện đen 00:00 sau khi cài mới:** kiểm quyền bộ nhớ trước khi nghi bộ giải mã. Cài mới là mất quyền đã cấp.
- **28/12/2026, không in dòng lệnh của tiến trình dựng** (`CommandLine`): trong đó có Client Secret của Google. Chỉ in tên, mã tiến trình và CPU.
- **28/12/2026, kiểm gói Samsung TV không cần TV:** `tizen/tools/test/tv_e2e.mjs` chạy được trên Windows bằng Chrome `--headless=new --remote-debugging-port=9347`; cần đổi đường dẫn `file:///` và bỏ `detached`.
- **28/12/2026, Samsung TV thật cấm mã động khi không khai CSP:** Tizen 3.0 mặc định `script-src 'self'`, nên worker từ `blob:` và `new Function` bị chặn, 0/41 nguồn chạy dù thử trên Chrome đạt hết. Khai `tizen:content-security-policy` trong `config.xml`. Chrome trên máy tính không thay được TV thật cho lỗi này.
- **28/12/2026, một địa chỉ IP của máy chủ phim có thể chết:** cầu mạng TV phải thử địa chỉ kế tiếp khi 4 giây chưa kết nối được (`CONNECT_WAIT` trong `tizen/service/bridge.js`).
- **28/12/2026, gỡ lỗi app trên TV:** `sdb shell 0 debug <appid> 10` trả về cổng; `sdb forward tcp:9555 tcp:<cổng>` rồi nối CDP. TV Tizen 3.0 không chụp màn hình được qua CDP. Trước khi bấm giao diện hoặc cài lại, xem `YumiPlayer.isOpen()` vì có thể đang có người xem.
- **28/12/2026, TV Samsung có tiếng mà không có hình:** AVPlay vẽ phía sau trang web, nên `html`, `body` và `.app-shell` phải trong suốt khi phát (`html.is-tv-video`, hàm `showOverlay` trong `player.js`). `getState()=PLAYING` và thời gian chạy đều không chứng minh có hình; phải hỏi người ngồi trước TV hoặc kiểm từng lớp nền.
- **28/12/2026, thẻ bắt buộc của AVPlay:** trang phải có `<object type="application/avplayer">` đủ cỡ màn hình và đang hiện trước khi gọi `avplay.open`; CSP không được đặt `object-src 'none'`. Thiếu thẻ thì TV vẫn báo PLAYING, có tiếng, không có hình và không báo lỗi.
- **28/12/2026, Kiệt xác nhận TV Samsung có hình** với gói `eb8ea733…` (có `<object type="application/avplayer">`). Sau đó thử riêng trên TV: AVPlay có thẻ, `<video>` HTML5 mở thẳng HLS, và AVPlay không thẻ khi mọi lớp khác bị ẩn đều có hình. Vậy lớp nền che là nguyên nhân chính; vẫn giữ thẻ vì tài liệu và dự án khác yêu cầu. `<video>` HTML5 là đường dự phòng dùng được.
- **28/12/2026, kiểm TV Samsung trước khi phát hành phải có đủ 3 việc trên TV thật:** nạp hết nguồn trong `ext/index.json`, phát một kênh trực tiếp, và hỏi người ngồi trước TV có thấy hình không. Để người xem trả lời nhanh, phát lần lượt các cách kèm số to trên màn hình.
- **28/12/2026, tin nhắn đến trễ hơn việc đang làm:** đọc lại cả luồng và so giờ gửi với giờ cài bản mới trước khi kết luận bản sửa hỏng.
- **28/12/2026, thay tệp trên Release đã phát hành:** `update_tv_075.py` sửa changelog, SHA256SUMS, README, website cùng lúc; `upload_tv_075.py` tải lên tên tạm, so digest rồi mới đổi tên; cuối cùng chạy `verify_release_075.py`.

## Bổ sung 31/12/2026 (0.7.6)
- **Danh sách chặn quảng cáo chỉ có tác dụng ở nơi đã nạp nó:** trình phát web không hề gọi `YomiAdBlock.load()`. Tính năng dùng chung phải tự nạp dữ liệu của mình (`ensureLoaded`), không trông vào màn hình khác.
- **Plugin WebView2 trên Windows bỏ qua một số tuỳ chọn mà không báo:** `contentBlockers` không có trong mã C++. Tìm tên tuỳ chọn trong mã của plugin trước khi tin là nó chạy.
- **Hình trong hình và bật tiếng cần cú nhấp thật trong đúng khung chứa video.** Khung khác tên miền không thấy nút của ứng dụng. `preventDefault()` ở `pointerdown` làm mất luôn `mousedown`/`mouseup`.
- **Thử kịch bản trang bằng Edge ẩn trước khi dựng:** hai tên `127.0.0.1` và `localhost` đủ để tạo khung khác tên miền. Mất vài giây thay cho 10 phút dựng.
- **Kịch bản chèn vào trang phải là ES5:** WebView gốc của Android 6 là Chromium 44, một dấu `=>` làm hỏng cả kịch bản.
- **Trang có thể phát hiện công cụ gỡ lỗi** rồi không phát phim. Khi đó chỉ kiểm bằng ứng dụng thật.
- **"Hết phim" do máy chủ báo chưa chắc là hết phim:** so với vị trí xa nhất người xem đã tới trước khi chuyển tập hoặc mang vị trí sang máy chủ khác.
- **Nhóm luồng nền phải xoá tác vụ khi xong, không chỉ khi lỗi**, nếu không bộ nhớ không bao giờ được trả.
- **`run-tests.mjs` của kho tiện ích là bộ kiểm qua mạng thật và ghi đè `test-results.json`;** kiểm đơn vị là `node --test test/*.test.mjs`.
- **Lệnh dựng kho tiện ích phải chạy tới dòng `built 197/197`:** bị cắt giữa chừng thì bài kiểm dùng gói cũ mà vẫn báo đạt.
- **`publish.ps1` của kho tiện ích chạy `git add -A`:** xem `git status` trước, ảnh chụp trên máy thật có thể đang nằm trong thư mục.
- **Danh bạ phim chậm trong tiện ích:** đặt giới hạn riêng cho từng danh bạ và bỏ danh bạ không trả lời hai lần liền.
- **Lệnh nền trong Git Bash phải có `< /dev/null`**, nếu không lệnh đọc bàn phím sẽ đứng mãi.

### Trình phát chung cho máy chủ thường và máy chủ web (0.7.6)
- **Đưa trang web vào trình phát sẵn có, không viết màn hình thứ hai.** `YomiWebEngine extends PlatformPlayer implements NativePlayer` được trao cho `Player(platformPlayer: …)`, nên thanh tiến trình, nút, phím tắt, cài đặt và nhớ vị trí dùng chung mã. Hàm nào nhận `synchronized` phải khai đủ, nếu không trình phân tích báo `invalid_implementation_override`.
- **Lấy video như tiện ích Picture-in-Picture:** lấy chính thẻ `<video>`, xếp video dài từ 60 giây lên trước rồi mới tới diện tích, tìm cả trong shadow DOM mở và khung nhúng. Shadow DOM đóng thì không lấy được.
- **Trang nằm dưới, nút của ứng dụng nằm trên.** `IgnorePointer` bật khi phim đang chiếm khung. Không đổi chỗ `InAppWebView` trong cây widget: đổi chỗ là trang tải lại.
- **Cha của video được đặt `overflow: visible`, nên `html`, `body` phải có luật `overflow: hidden` riêng mạnh hơn**, nếu không thanh cuộn của trang lòi ra mép phải (thấy ở AVSub).
- **Giá trị 0 là một vị trí thật.** `if (pendingSeek > 0)` làm mất lệnh tua về đầu; dùng -1 cho "không có lệnh".
- **Chỗ gọi thẳng `mpv`/`ctx` phải rẽ nhánh khi `widget.web`.** Trạng thái riêng của trang (`pageAsked`, khoá màn hình, tự vào cửa sổ nhỏ) phải đặt lại khi đổi máy chủ hoặc rời chế độ phim.
- **Thẻ video nhúng bị trang tắt tiếng:** Chromium chỉ cho bật tiếng sau một cú bấm thật trong đúng khung đó. Bảng thống kê có `(0)` ở cuối nghĩa là phim đang tắt tiếng.
- **Khi điều khiển máy để thử, phải cấp quyền cho cả `msedgewebview2.exe`.** Thiếu quyền thì công cụ ẩn cửa sổ của WebView, hình thành đen dù phim vẫn chạy; bấm Tải lại là có hình.
- **RAM dưới khoảng 1 GB làm hỏng phép đo:** tiện ích hết giờ 2 phút, máy chủ phân tích Dart tự tắt. Tắt daemon Gradle do mình để lại và chạy từng việc rồi mới kết luận.
- **Lệnh cần một cú bấm thật (bật tiếng, Hình trong hình) phải xin lại khi bị từ chối**, vì lần đầu thường tới trước khi khung phim phủ kín màn hình. Xin một lần rồi thôi làm phim lúc có tiếng lúc không.
- **Soi trang thật trong WebView2:** mở bản thử với biến môi trường `WEBVIEW2_ADDITIONAL_BROWSER_ARGUMENTS=--remote-debugging-port=9377`, rồi đọc `http://127.0.0.1:9377/json`. Thấy trạng thái `<video>` trong khung nhúng ngay, không phải dựng lại 8 phút cho mỗi phỏng đoán. Không để cổng này trong bản phát hành.

### Kiểm thử và đóng gói cuối (0.7.6)
- **Bút S Pen và chuột gửi sự kiện rê trước cú chạm.** Rê làm thanh điều khiển hiện, cú chạm ngay sau đó lại tắt nó. Cú chạm trong 0,7 giây sau khi thanh vừa hiện do rê thì giữ thanh lại (`hoverJustRevealed` ở `mobile.dart`). `adb shell input tap` và scrcpy cũng gửi sự kiện rê, nên tái hiện được mà không cần bút.
- **Đo thời gian hiện thanh điều khiển bằng video:** quay `screenrecord`, đọc độ sáng một dải điểm ảnh ở thanh tiến trình theo từng khung. Nhìn ảnh chụp không thấy được lỗi 0,4 giây.
- **Bộ cài chỉ dọn được tệp có trong `uninstall\files.txt`.** Bản trước 0.6.9 không có danh sách này nên MExtensionServer cũ (103 MB) nằm lại qua nhiều lần nâng cấp. Khi đổi tên tệp lớn trong gói phải có bước xoá tên cũ.
- **Công cụ chạy lệnh của Claude thấy bản sao riêng của HKCU và `%LOCALAPPDATA%`.** Cài thử và đọc registry phải làm từ Terminal của người dùng, nếu không kết quả sai (mục gỡ cài đặt vẫn ghi bản cũ).
- **Chạy app từ thư mục mới thì Windows hỏi tường lửa** (tiến trình `PickerHost`), hộp này chặn thao tác điều khiển máy. Luôn giải nén bản thử vào `D:\yh\qa074_r8win`.
- **Thử gói AppX không cần chứng chỉ:** giải nén `.appx` rồi `Add-AppxPackage -Register AppxManifest.xml`. Cách này kiểm nội dung gói, không kiểm chữ ký.
- **`tizen/tools/test/tv_e2e.mjs` chạy được bằng Chrome máy tính:** `--headless=new --remote-debugging-port=9347 --allow-file-access-from-files --autoplay-policy=no-user-gesture-required`, chờ 4 giây sau khi nối. Thiếu tuỳ chọn tự phát thì bước phát phim hỏng giả.

## Bổ sung 31/12/2026 (0.7.6 – phát hành)
- Bản thử cục bộ của tiện ích phải mang số phiên bản khác bản phát hành; trùng số thì ứng dụng không cập nhật và ta thử nhầm mã cũ.
- WebView Chromium 44 (Android 6 gốc) không có `DOCUMENT_START_SCRIPT` nên thiếu cầu `callHandler`: nút của ứng dụng không điều khiển được phim trong trang.
- Máy ảo có thể bị máy chủ video đòi xác minh Cloudflare trong khi máy thật phát được: đối chiếu trên máy thật trước khi kết luận lỗi, không vượt xác minh.
- Thêm tệp Dart mới trong `overlay/lib/yomihub/player/` thì thêm luôn vào danh sách của `plugin_sync_<ver>.ps1`; script chỉ báo tệp thiếu nguồn, không báo tệp chưa được liệt kê (0.7.6 từng sót 11 tệp).
- `tests/**/*.mp4` bị `.gitignore` bỏ qua: cần `git add -f`.

## Bổ sung 31/12/2026 (Samsung TV thật, sau khi phát hành 0.7.6)
- **`sdb connect` báo "failed to connect" dù cổng 26101 mở:** TV chỉ nhận đúng IP máy tính đã khai trong Developer mode. So `developerIP` ở `http://<IP TV>:8001/api/v2/` với IP hiện tại của máy tính; khác nhau thì sửa trên TV rồi tắt hẳn, mở lại.
- **AVPlay có thể không báo gì:** gặp HLS cắt khúc fMP4, `prepareAsync` trên Tizen 3.0 không gọi hàm thành công lẫn hàm lỗi, trạng thái đứng ở `IDLE`. Luôn đặt giờ chờ (`PREPARE_WAIT` trong `tizen/js/player.js`) và bỏ qua lời gọi của lần mở cũ.
- **fMP4 trên Tizen 3.0:** AVPlay và `<video src>` không mở được, nhưng **MediaSource (MSE) mở được**, thử trên UA55MU6500 ở 720p và 1080p. `tizen/js/mse.js` dùng MSE để ghép tệp hình với tệp tiếng (BiliBili, YouTube) và phát HLS cắt khúc fMP4 (BLVietsub). Chỉ H.264 + AAC; gặp `EXT-X-KEY` hoặc rãnh `encv` thì từ chối, không giải mã.
- **YouTube trên TV:** đoạn đầu phát được, phần sau bị máy chủ trả HTTP 403 cho mọi chất lượng. Đây là giới hạn của YouTube, không phải lỗi trình phát.
- **Tìm tập thay thế phải đúng ngôn ngữ (chủ dự án nhắc 31/12/2026):** nguồn tiếng Việt chỉ được thay bằng bản tiếng Việt, đúng tên phim và đúng số tập; không có thì báo lỗi, không mở bản nước khác. Cách này (`findSpare` trong `tizen/js/ext_ui.js`) chỉ là **tạm thời**. Nhãn `lang: 'vi'` của BiliBili, Dailymotion không nói lên ngôn ngữ của video.
- **`vsmov.com` im lặng trên mạng nhà chủ dự án:** cùng IP, cổng 80 trả lời tên khác nhưng không trả lời tên này, nên nhiều khả năng mạng lọc theo tên. Các nguồn Việt có Shinja Zero và Dark Summoner tập 12 đều dẫn về kho này. Khung nhúng `streamc.xyz` của NguonC chặn cả khi mở trong `iframe` trên TV; không tìm cách vượt.
- **`YumiExt.videos` trả `{servers, subtitles}`**, không phải mảng.
- **Trước khi phát thử trên TV của chủ dự án:** lưu `localStorage`, thử xong trả lại lịch sử, tiến độ và nguồn đã dùng.
- **Chạy `tv_e2e.mjs` trên Windows** cần thêm `--allow-file-access-from-files` cho Chrome, và đổi khoảng trắng trong đường dẫn thành `%20`.
- **Trước khi đóng gói TV Samsung phải dựng lại `tizen/ext`** từ kho tiện ích mới nhất (`tizen/tools/ext/build.mjs --repo … --ref …`). Bản 0.7.6 quên bước này nên mang nguồn cũ nhiều phiên bản. So `version` trong `tizen/ext/index.json` với `anime_index.json` của kho.
- **Trang web trong ứng dụng Tizen:** widget đọc và chèn kịch bản được vào `iframe` khác gốc, nên về nguyên tắc ghép được như bản điện thoại. Riêng AnimeVietsub không chạy trên Tizen 3.0: trình phát của trang dùng cú pháp mới (`jwplayer is not defined`), không có WebAssembly, và khung phim có lớp chống can thiệp (nhận dạng thiết bị, chặn công cụ gỡ lỗi, khoá từng đoạn). Không viết lại hay vượt lớp đó. TV đời mới hơn chưa thử.
- **Chặn quảng cáo của trang trong khung trên Tizen (01/01/2027):** widget không chặn được yêu cầu mạng của `iframe`, phải làm trong từng document. `MutationObserver` gỡ được thẻ `script` do trang viết sẵn trước khi chạy; `script` do mã khác thêm vào vẫn chạy dù đã gỡ, phải chặn ở `appendChild`/`insertBefore`. Kịch bản đã bắt đầu tải trước lần nhìn đầu tiên thì Chromium 47 vẫn chạy. Quảng cáo đầu phim có thể nằm trong cùng thẻ `<video>`: không lưu chỗ xem, không coi "hết clip" là hết tập. Không đụng trang xác minh Cloudflare.
- **Thử bằng Chromium 47 trên Linux:** bản 352221 của chromium-browser-snapshots, thêm `libgconf-2-4` lấy từ kho Ubuntu cũ, chạy dưới Xvfb; `YH_OLD=1 CHROME=… node tizen/tools/test/web_player.mjs`.
- **Thử trang web trên TV của chủ dự án phải để khung ngoài màn hình**, vì trang hiện quảng cáo cờ bạc và người xem tưởng là lỗi của ứng dụng.

## Bổ sung 01/01/2027 (0.7.7)
- **Tự lưu vẫn "sống" nhưng không lưu được gì (18:47–18:57):** phiên Claude mở autosave đóng lại thì `conhost.exe` (console ẩn) của tiến trình đó mất theo. Từ lúc ấy mọi lệnh `& git …` thoát ngay với mã -1073741502 (0xC0000142), không in gì.
  - Dấu hiệu trong `logs/autosave_<ver>.txt`: `khong o nhanh … - bo qua commit` dù nhánh đúng, và `extrepo: HEAD , patch 0 ky tu` (HEAD rỗng). Watchdog vẫn ghi OK.
  - Đã chứng minh bằng tiến trình thử: tắt `conhost` của nó thì `& git` hỏng y hệt, còn `Diagnostics.Process` với `CreateNoWindow = $true` vẫn chạy.
  - Đã sửa trong `autosave_progress_077.ps1`: mọi lệnh git đi qua hàm `G` (console ẩn riêng, giới hạn 60–180 giây, đọc mã thoát); lỗi thì ghi `STALL GIT` và `jobs/ALERT_STALL_077.txt`. Chép sang bản sau thì giữ hàm này.
- **Kiểm tự lưu bằng giờ commit cuối trên GitHub**, không chỉ xem tiến trình còn sống: `git fetch`, rồi `git log origin/wip/<ver> -1 --format=%ci`. Cách đây quá 10 phút mà vẫn có tệp đang đổi là hỏng.
- `NavigatorState.maybePop()` trả `true` cả khi trang chặn việc quay lại: bài thử phải xem trang còn đó không, đừng xét giá trị trả về.
- Đổi giao diện có chủ ý thì tìm bài thử cũ đang tìm biểu tượng hay chữ cũ. Nhãn "Trong thư viện" (`InLibraryBadge`) làm hỏng `yh_073_category_checkmark_test.dart`; chỉ thấy khi chạy cả bài của các bản trước.
- **Lối tắt và liên kết `yomihub://` mở khi ứng dụng đang chạy thì rơi về Thư viện (có từ 0.4.4):** Flutter chỉ đọc `flutter_deeplinking_enabled` trong `<activity>`; đặt ở `<application>` thì bị bỏ qua, GoRouter nhận địa chỉ lạ và `onException` đưa về trang đầu, đè lên trang do `app_links` mở. Thử lối tắt phải thử cả hai: ứng dụng đang đóng và đang chạy.
- **Ghi phim từ trang web (0.7.7, `yomihub/player/web_capture.dart`, `yomihub/video/capture_arrange.dart`):** khi phim không có địa chỉ tải được, mở trang ẩn, chép dữ liệu trang đưa vào `SourceBuffer.appendBuffer`, xếp lại theo `tfdt` rồi ghép thành `.mp4`. Thứ tự thử khi tải: máy chủ thường → địa chỉ dò trong trang → ghi từ trang.
  - Chép dữ liệu ngay lúc `appendBuffer`: trang có thể dùng lại bộ đệm. Đừng bỏ phần trước đoạn khởi tạo (`ftyp`) cuối cùng như cat-catch, sẽ mất đầu phim.
  - Không tải: phim DRM, phim trực tiếp, YouTube. Chưa ghép được WebM. MediaSource chạy trong Worker thì không bắt được.
  - Khảo sát 4 dự án và giấy phép: `audit/audit-0.7.7/web_download/SURVEY.md`.
- **Bản dựng "đứng" chưa chắc là treo:** log Gradle im hơn 10 phút nhưng `jstack <pid java>` cho thấy một luồng đang đọc tệp để tính mã băm, `PhysicalDisk(D:)` bận 100% mà chỉ đọc 4–19 MB/s. Xem hai thứ đó trước khi dừng bản dựng; Antigravity, PC Manager, Windows Search cũng dùng ổ D.
- **Luồng phát phải đúng ngôn ngữ và phụ đề (chủ dự án yêu cầu 01/01/2027 20:32):** tìm thấy một luồng chạy được chưa phải là xong. Mọi chỗ tự chọn luồng (phát, đổi máy chủ, tải, dò trong trang web, ghi từ trang) phải giữ đúng loại: Vietsub, thuyết minh, lồng tiếng, Engsub, raw.
  - Nhận ngôn ngữ bằng `yomihub/player/film_language.dart` (`languageInLabel`, `filmVoice`, `serversOfVoice`), không so chuỗi trực tiếp: "Tiếng Việt", "Vietsub", "vi-VN", "vie" là một. Trước 0.7.7 "Tiếng Việt" không khớp với lựa chọn "Vietnamese" nên trình phát lấy phụ đề đầu danh sách.
  - Loại cần giữ lấy từ tên tập, không có thì từ máy chủ mà trình phát mở đầu tiên. Khi phát, hết máy chủ cùng loại mới sang loại khác và báo tên máy chủ. Khi tải thì bỏ qua loại khác, vì không có ai ở đó để chọn lại.
  - Tên không nói rõ ("HX 1080p", "Vietsub + Thuyết minh") là chưa biết: không đoán, xếp sau máy chủ nói rõ.
  - HLS và DASH có nhiều tiếng: theo "Ngôn ngữ âm thanh ưu tiên", không có thì tiếng gốc của phim. Phụ đề khai trong danh sách HLS phải được tải cùng phim (`yomihub/video/hls_subtitles.dart`).
  - Mỗi chất lượng hình trong danh sách HLS có thể có nhóm phụ đề riêng (`SUBTITLES="…"`): chỉ lấy nhóm của chất lượng đang dùng, nếu không sẽ tải trùng cùng một ngôn ngữ. Đoạn phụ đề có thể mã hoá AES-128 hoặc cắt bằng `EXT-X-BYTERANGE`; đồng hồ MPEGTS chỉ có 33 bit nên có thể quay về 0 giữa phim. Bài kiểm thử: `yh_077_hls_subtitle_parts_test.dart`.
- **Trang phát được mà ứng dụng báo không thấy phim: dò từng chặng, không đoán (01/01/2027):**
  - Mở bản Windows với `WEBVIEW2_ADDITIONAL_BROWSER_ARGUMENTS=--remote-debugging-port=9333 --remote-debugging-address=127.0.0.1`, nối vào `/json/version` và đọc thẻ `video` trong từng khung. Gửi tin thử trỏ về một máy chủ nhỏ trên 127.0.0.1 để biết khung nào gọi được ứng dụng. Chỉ dùng trên máy thử, tắt khi xong.
  - Không bật `Runtime.enable` và không `fetch` lại địa chỉ phim trong trang: phản hồi lỗi nằm lại trong bộ nhớ đệm, làm hỏng lần thử sau.
  - Máy chủ phim hay chuyển hướng sang máy khác và kiểm Referer ở máy thứ hai. reqwest tự đổi Referer khi chuyển hướng, trình duyệt thì không; phải `referer(false)`.
  - `flutter test` không có rhttp nên đi đường mạng khác với ứng dụng thật: bài thử đạt chưa chứng minh ứng dụng đạt.
- **Nút tải trong trình phát phải tải đúng thứ đang xem (bắt buộc, chủ dự án 01/01/2027 20:35):** kể cả máy chủ chỉ có trang web và nguồn AVSub. Dùng `yomihub/player/watched_server.dart`. Kiểm bằng cách so độ dài, tiếng, phụ đề rồi ngắt mạng xem lại.
- **Tải xong chưa chắc là tải đúng (02/01/2027):** ứng dụng báo "đã tải xong" nhưng tệp là quảng cáo 10 giây trong trang. Khi dò phim trong trang web phải hỏi độ dài thật (`mvhd` của MP4, tổng `#EXTINF` của HLS); dưới 60 giây không phải phim. Khi kiểm thử luôn xem dung lượng và độ dài tệp, không chỉ nhìn dấu đã tải.
- **Một thông báo lỗi có nhiều cửa ra (02/01/2027):** mất mạng có thể lộ ra ở màn "không có máy chủ" hoặc trong khung của trình phát, tuỳ danh sách máy chủ còn nhớ hay không. Thử cả khi vừa xem tập đó lẫn khi mở lần đầu.
- **`Track.file` của phụ đề có thể là địa chỉ hoặc chính nội dung phụ đề.** Chỗ nào dùng nó cũng phải xét cả hai (0.7.7: trình tải HLS đã xét, trình tải MP4 thì chưa). Phụ đề hỏng không được làm mất phim đã tải.
- **Android hoãn mở phim trong WebView khi ứng dụng ở nền, nếu trang đó chưa phát gì.** Hạn chờ phải trừ thời gian ở nền; phim đã phát thì vẫn chạy tiếp ở nền.

### Giới hạn thời gian và máy chủ "nối được nhưng im lặng" (02/01/2027)
- Nhà mạng có thể cho nối TCP rồi bỏ rơi bước sau. `connectTimeout` không cắt được trường hợp này, phải có giới hạn tổng.
- Tham số giới hạn phải được kiểm tận lớp cuối (Rust). Bài thử chạy trên Windows dùng lớp mạng khác nên không lộ lỗi.
- Trang mở lúc ứng dụng ở nền có thể không phát phim cả sau khi quay lại; làm lại từ đầu, gồm cả danh sách máy chủ, mới chắc.
