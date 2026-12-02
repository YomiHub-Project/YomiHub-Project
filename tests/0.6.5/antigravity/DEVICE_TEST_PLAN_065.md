# KẾ HOẠCH KIỂM THỬ THIẾT BỊ TOÀN DIỆN YOMIHUB 0.6.5
**Mã tài liệu**: `DEVICE_TEST_PLAN_065.md`  
**Phiên bản ứng dụng**: `0.6.5`  
**Tác nhân thực hiện**: `@antigravity` (Đơn vị phối hợp: `@device_tester`, `@verifier`)  
**Điều phối dự án**: Claude (Anthropic) thay mặt Chủ dự án Kiệt  
**Ngày ban hành**: 25/11/2026  

---

## I. MỤC TIÊU VÀ PHẠM VI KIỂM THỬ (TEST OBJECTIVES & SCOPE)

### 1.1 Mục tiêu chính
1. Xác minh tính toàn vẹn, ổn định và hiệu năng của bản cập nhật **YomiHub 0.6.5** trên tất cả các nền tảng và thiết bị đích được chỉ định.
2. Kiểm tra độc lập và sâu sát toàn bộ 11 tính năng mới / lỗi sửa cốt lõi của phiên bản 0.6.5.
3. Đảm bảo tính tách biệt của phiên bản **YomiHub Android TV** (loại bỏ hoàn toàn Comic, Novel, Google Play Books, Booru, tối ưu D-pad Leanback UI).
4. Xác nhận khả năng tương thích ngược trên **Android 6.0 Marshmallow (API 23)** và hoạt động không lỗi trên thiết bị thật **Xiaomi Redmi Note 9 (Android 10/11 arm64)**.
5. Kiểm định đầy đủ cả 3 hình thức đóng gói trên **Windows 10/11 x64** (.appxbundle, Setup.exe, Portable .zip), đặc biệt là việc khắc phục triệt để lỗi Stack Overflow khi truy cập trang Cập nhật.

### 1.2 Ma trận môi trường kiểm thử (Target Environments)

| STT | Môi trường | Loại thiết bị | Hệ điều hành / API | Kiến trúc | Định dạng tệp cài đặt | Trọng tâm kiểm thử |
|---|---|---|---|---|---|---|
| **ENV-1** | **Xiaomi Redmi Note 9** | Thiết bị thật (Physical Device) | Android 10 (MIUI 12) | ARM64-v8a | `yomihub-0.6.5-arm64-v8a.apk` | Hiệu năng thực tế, cảm ứng, xoay màn hình, tìm ảnh Lens/SauceNAO, Sao lưu nhanh, VPN Tor, Camera quét QR/Mã vạch |
| **ENV-2** | **AVD Android 6.0** | Máy ảo (Android Emulator) | Android 6.0 Marshmallow (API 23) | x86 / ARM | `yomihub-0.6.5-android6.apk` | Tương thích ngược SDK 23, TLS 1.2/1.3, libmdbx database, không crash khởi động, khả năng tương thích OkHttp |
| **ENV-3** | **AVD Android TV** | Máy ảo TV (Android TV Emulator) | Android TV 9.0/11.0 (API 28/30 Leanback) | x86 / ARM64 | `YumiHub Android TV.apk` (`yomihub-0.6.5-tv.apk`) | **BẮT BUỘC KHÔNG CÓ Comic, Novel, Google Play Books, Booru**; điều hướng D-pad Remote, phát Video Anime 1080p, giao diện Leanback |
| **ENV-4** | **Windows 10/11 x64** | Máy tính trạm (Workstation PC) | Windows 10/11 64-bit | x64 (AMD64) | 1. `YomiHub-0.6.5-Setup.exe`<br>2. `YomiHub-0.6.5.appxbundle`<br>3. `YomiHub-0.6.5-Windows-Portable.zip` | Không bị Stack Overflow trang Cập nhật, tích hợp Desktop tray, phím tắt, đồng bộ đám mây, sao lưu lịch sử duyệt web |

---

## II. QUY ƯỚC ĐẶT TÊN BẰNG CHỨNG (EVIDENCE CONVENTION)

Tất cả các ca kiểm thử đạt hoặc không đạt đều bắt buộc phải lưu ảnh chụp màn hình hoặc video chứng minh tại thư mục:  
`audit/audit-0.6.5/antigravity/evidence/<môi_trường>/`

- **Ảnh chụp màn hình**: `evidence/<env_code>/<TC_ID>_<MÔ_TẢ>.png`
- **Video ghi lại thao tác**: `evidence/<env_code>/<TC_ID>_<MÔ_TẢ>.mp4`

**Bảng mã môi trường (`env_code`)**:
- `note9`: Xiaomi Redmi Note 9
- `android6`: AVD Android 6.0 (API 23)
- `android_tv`: AVD Android TV
- `windows`: Windows 10/11 x64

---

## III. MA TRẬN TÍNH NĂNG MỚI & SỬA LỖI 0.6.5 (FEATURE MATRIX)

| Mã tính năng | Tên tính năng / Hạng mục | Mô tả kỹ thuật | Kết quả mong đợi |
|---|---|---|---|
| **FEAT-01** | **Logo ứng dụng mới (New Brand Logo)** | Nhận diện thương hiệu mới của YomiHub 0.6.5 trên App Icon, Splash Screen, Navigation Drawer | Hiển thị logo mới sắc nét, đúng tỷ lệ, không bị răng cưa hoặc sai màu |
| **FEAT-02** | **Tìm ảnh (Google Lens & SauceNAO)** | Menu ảnh trong Manga/Comic Reader bổ sung 2 công cụ tìm kiếm ảnh đảo ngược | Nhấn giữ/chọn ảnh -> menu hiển thị "Google Lens" và "SauceNAO", mở đúng intent/trình duyệt kèm URL/ảnh |
| **FEAT-03** | **Nút "Sao lưu nhanh" ở Thư viện** | Nút thao tác nhanh (Quick Backup) tích hợp trên AppBar/Action Header của Thư viện | Nhấn 1 chạm thực hiện sao lưu tức thì vào bộ nhớ máy, hiển thị SnackBar/Toast thông báo đường dẫn tệp sao lưu |
| **FEAT-04** | **Sao lưu Lịch sử trình duyệt & VPN/DNS** | Bổ sung bảng Browser History và cấu hình VPN Profile/Custom DNS vào schema sao lưu | Xuất tệp backup và khôi phục đầy đủ lịch sử duyệt web và các cấu hình VPN/DNS đã lưu |
| **FEAT-05** | **Đồng bộ đám mây với biểu tượng mới** | Tích hợp Google Drive, OneDrive, Dropbox với logo SVG/PNG chính thức mới | Giao diện Cài đặt Đám mây hiển thị rõ ràng 3 biểu tượng dịch vụ mới; luồng đăng nhập/đồng bộ chuẩn OAuth2/Device Code |
| **FEAT-06** | **Bộ lọc "Quốc Gia Phát Hành"** | Thêm tiêu chí lọc tác phẩm theo Quốc gia phát hành (Nhật Bản, Hàn Quốc, Trung Quốc, Việt Nam, Âu Mỹ,...) | Danh mục Tìm kiếm/Khám phá phân loại chính xác các đầu truyện/anime theo quốc gia được chọn |
| **FEAT-07** | **Hỗ trợ Barcode / Mã vạch đa định dạng** | Module QR Scanner bổ sung nhận dạng và tạo: EAN-13, EAN-8, UPC-A, UPC-E, Code 128, Code 39, Data Matrix | Quét mã vạch sách, truyện tranh nhận diện chính xác nội dung; tạo mã vạch hiển thị chuẩn định dạng |
| **FEAT-08** | **Thêm nhiều kho tiện ích cùng lúc** | Hộp thoại thêm kho tiện ích cho phép dán nhiều URL phân tách bằng dòng mới hoặc dấu phẩy | Ứng dụng phân tách danh sách, nạp đồng thời và báo cáo số kho thêm thành công |
| **FEAT-09** | **Tự động chuyển đổi kho cũ (Auto-migration)** | Cơ chế tự động phát hiện URL kho cũ `kiritokmn1403` và chuyển sang `YomiHub-Project` | Khởi động hoặc nạp repo cũ tự chuyển đổi về URL tổ chức chính thức `https://github.com/YomiHub-Project/...` |
| **FEAT-10** | **Khắc phục Stack Overflow trên Windows** | Tối ưu hóa đệ quy/vòng lặp state management tại trang Cập nhật (Update Page) | Truy cập trang Cập nhật, bấm kiểm tra phiên bản mới trên Windows hoạt động mượt mà, không bị sập crash |
| **FEAT-11** | **Khả năng tự phục hồi của VPN Tor** | Khi Tor gặp lỗi kết nối lần đầu (initial circuit timeout), không tự ngắt dịch vụ mà retry | Hiển thị trạng thái "Đang kết nối lại...", thử lại tối đa 3 lần trước khi thông báo lỗi cho người dùng |

---

## IV. KỊCH BẢN KIỂM THỬ CHI TIẾT THEO MÔI TRƯỜNG

### PHẦN A: THIẾT BỊ THẬT XIAOMI REDMI NOTE 9 (ANDROID 10 / MIUI 12)
*Tệp cài đặt*: `yomihub-0.6.5-arm64-v8a.apk` (hoặc bản universal apk)  
*Thư mục bằng chứng*: `evidence/note9/`

#### Kịch bản A1: Cài đặt, Cấp quyền & Logo nhận diện mới
- **Mã kiểm thử**: `TC_NOTE9_01_INSTALL_LOGO`
- **Các bước thực hiện**:
  1. Cài đặt APK qua ADB: `adb install -r yomihub-0.6.5-arm64-v8a.apk`.
  2. Quan sát biểu tượng ứng dụng trên màn hình chính (MIUI Launcher).
  3. Mở ứng dụng, quan sát màn hình khởi động (Splash Screen).
  4. Kiểm tra hộp thoại cấp quyền bộ nhớ/thông báo.
- **Kết quả mong đợi**:
  - Biểu tượng ứng dụng hiển thị logo 0.6.5 mới, bo góc thích ứng (adaptive icon) sắc nét.
  - Màn hình Splash hiển thị logo mới, thời gian khởi động lạnh (cold start) dưới 2.5 giây.
- **Bằng chứng**: `evidence/note9/NOTE9_01_LAUNCH_LOGO.png`

#### Kịch bản A2: Nút Sao lưu nhanh tại Thư viện & Sao lưu Lịch sử Web / VPN
- **Mã kiểm thử**: `TC_NOTE9_02_QUICK_BACKUP`
- **Các bước thực hiện**:
  1. Thêm 2-3 tác phẩm vào Thư viện.
  2. Mở trình duyệt nhúng, duyệt qua 2 trang web (tạo lịch sử).
  3. Cấu hình 1 hồ sơ VPN/Custom DNS trong Cài đặt.
  4. Quay lại màn hình Thư viện, chạm vào biểu tượng "Sao lưu nhanh" trên thanh tiêu đề.
  5. Kiểm tra thông báo xuất hiện và kiểm tra tệp sao lưu `.yhbackup` trong bộ nhớ máy.
- **Kết quả mong đợi**:
  - Nút Sao lưu nhanh phản hồi tức thì, hiển thị snackbar: "Đã tạo bản sao lưu thành công tại...".
  - Tệp sao lưu chứa đầy đủ bảng thư viện, bảng `browser_history`, và cấu hình VPN/DNS.
- **Bằng chứng**: `evidence/note9/NOTE9_02_QUICK_BACKUP.png`

#### Kịch bản A3: Tìm kiếm hình ảnh trong Trình đọc Manga (Google Lens & SauceNAO)
- **Mã kiểm thử**: `TC_NOTE9_03_REVERSE_IMAGE_SEARCH`
- **Các bước thực hiện**:
  1. Mở một chương truyện tranh bất kỳ trong trình đọc.
  2. Chạm vào màn hình để hiện thanh công cụ đọc -> mở menu thao tác trang ảnh hiện tại.
  3. Chọn mục "Tìm kiếm hình ảnh".
  4. Kiểm tra danh sách hiển thị: Xác nhận có 2 tùy chọn "Google Lens" và "SauceNAO".
  5. Thử chọn "Google Lens" -> kiểm tra mở Google App / Trình duyệt.
  6. Thử chọn "SauceNAO" -> kiểm tra mở trang saucenao.com với dữ liệu ảnh được truyền đi.
- **Kết quả mong đợi**:
  - Menu hiển thị chuẩn 2 tùy chọn với tên đúng.
  - Khi kích hoạt, trình duyệt hoặc ứng dụng tương ứng mở ra trang tìm kiếm với ảnh trang truyện.
- **Bằng chứng**: `evidence/note9/NOTE9_03_LENS_SAUCENAO.png`

#### Kịch bản A4: Quét & Tạo mã vạch đa định dạng (EAN/UPC/Code128/DataMatrix)
- **Mã kiểm thử**: `TC_NOTE9_04_BARCODE_SCAN`
- **Các bước thực hiện**:
  1. Mở tính năng "Quét mã" từ thanh tìm kiếm hoặc công cụ.
  2. Đưa camera quét qua các mẫu mã vạch: Mã vạch sách EAN-13, mã UPC, mã Code 128 và Data Matrix.
  3. Mở tính năng "Tạo mã QR/Mã vạch", chọn loại mã EAN-13, nhập chuỗi số và bấm tạo.
- **Kết quả mong đợi**:
  - Camera lấy nét nhanh, tự động nhận diện đúng định dạng mã vạch và hiển thị kết quả chuỗi số/ký tự.
  - Tính năng tạo mã xuất ra đồ họa mã vạch sắc nét, có thể lưu hoặc chia sẻ.
- **Bằng chứng**: `evidence/note9/NOTE9_04_BARCODE_SCAN.png`

#### Kịch bản A5: Đám mây Google Drive / OneDrive / Dropbox với biểu tượng mới
- **Mã kiểm thử**: `TC_NOTE9_05_CLOUD_SYNC_ICONS`
- **Các bước thực hiện**:
  1. Vào Cài đặt -> Đồng bộ & Đám mây.
  2. Quan sát danh sách các nhà cung cấp đám mây: Google Drive, Microsoft OneDrive, Dropbox.
  3. Kiểm tra biểu tượng hiển thị cạnh tên từng dịch vụ.
  4. Chạm vào từng dịch vụ để kiểm tra luồng kết nối / đăng nhập.
- **Kết quả mong đợi**:
  - Biểu tượng của Google Drive, OneDrive, Dropbox là các icon thương hiệu mới, hiển thị rõ ràng, không bị lệch tỷ lệ.
  - Nhấp vào mở đúng giao diện kết nối tài khoản tương ứng.
- **Bằng chứng**: `evidence/note9/NOTE9_05_CLOUD_ICONS.png`

#### Kịch bản A6: Thêm nhiều kho tiện ích & Tự động chuyển đổi kho cũ
- **Mã kiểm thử**: `TC_NOTE9_06_EXT_REPOS_MULTI_AND_MIGRATE`
- **Các bước thực hiện**:
  1. Vào mục Khám phá -> Tiện ích mở rộng -> Quản lý kho lưu trữ.
  2. Nhấn nút "Thêm kho", dán đồng thời 2 URL phân tách bởi dấu xuống dòng:
     - `https://raw.githubusercontent.com/YomiHub-Project/kiritokmn-extension/repo/index.min.json`
     - `https://raw.githubusercontent.com/kiritokmn1403/kiritokmn-extension/repo/index.min.json` (kho cũ)
  3. Nhấn "Thêm".
  4. Quan sát danh sách kho lưu trữ sau khi nạp.
- **Kết quả mong đợi**:
  - Cả 2 kho được xử lý hợp lệ; kho có tiền tố `kiritokmn1403` tự động được định tuyến và cập nhật về `YomiHub-Project`.
  - Danh sách tiện ích hiển thị đầy đủ (Anime47, AVSub,...) và có thể cài đặt mượt mà.
- **Bằng chứng**: `evidence/note9/NOTE9_06_EXT_MIGRATION.png`

#### Kịch bản A7: Kiểm tra VPN Tor chống tự tắt ở lần lỗi đầu
- **Mã kiểm thử**: `TC_NOTE9_07_TOR_VPN_RESILIENCE`
- **Các bước thực hiện**:
  1. Bật mạng Wifi/4G nhưng chuyển sang mạng có độ trễ cao hoặc bật chế độ Tor VPN khi kết nối đang chập chờn.
  2. Nhấn Bật Tor VPN.
  3. Quan sát log và chỉ báo trạng thái nếu kết nối vòng lặp (circuit) đầu tiên gặp timeout.
- **Kết quả mong đợi**:
  - Ứng dụng không lập tức tắt công tắc VPN mà chuyển sang trạng thái thử lại (Retrying...), duy trì kết nối nền cho đến khi thông tuyến.
- **Bằng chứng**: `evidence/note9/NOTE9_07_TOR_RETRY.mp4`

---

### PHẦN B: MÁY ẢO AVD ANDROID 6.0 MARSHMALLOW (API 23)
*Tệp cài đặt*: `yomihub-0.6.5-android6.apk`  
*Thư mục bằng chứng*: `evidence/android6/`

#### Kịch bản B1: Khởi động & Tương thích hệ điều hành cũ (API 23)
- **Mã kiểm thử**: `TC_AND6_01_BOOT_COMPAT`
- **Các bước thực hiện**:
  1. Khởi động AVD Android 6.0 (Google APIs x86/ARM, API 23).
  2. Cài đặt APK: `adb -s emulator-5554 install -r yomihub-0.6.5-android6.apk`.
  3. Khởi chạy ứng dụng từ màn hình ứng dụng.
  4. Theo dõi logcat: `adb logcat | grep -iE "yomihub|fatal|crash|flutter"`.
- **Kết quả mong đợi**:
  - Ứng dụng khởi chạy thành công vào màn hình chính, không gặp lỗi `NoSuchMethodError`, không văng do thiếu thư viện mã hóa TLS hoặc lỗi nạp native library `libmdbx.so`.
- **Bằng chứng**: `evidence/android6/AND6_01_BOOT_SUCCESS.png`

#### Kịch bản B2: Thao tác tính năng mới trên Android 6.0
- **Mã kiểm thử**: `TC_AND6_02_FEATURES_AND6`
- **Các bước thực hiện**:
  1. Kiểm tra màn hình Thư viện và bấm nút "Sao lưu nhanh".
  2. Mở Cài đặt -> kiểm tra các biểu tượng đám mây mới.
  3. Mở Khám phá -> kiểm tra bộ lọc "Quốc Gia Phát Hành".
- **Kết quả mong đợi**:
  - Giao diện render phẳng mượt mà trên Material Design của Android 6.0.
  - Các tính năng Sao lưu nhanh, Bộ lọc quốc gia hoạt động chính xác.
- **Bằng chứng**: `evidence/android6/AND6_02_CORE_FEATURES.png`

---

### PHẦN C: MÁY ẢO AVD ANDROID TV (LEANBACK UI)
*Tệp cài đặt*: `YumiHub Android TV.apk` (`yomihub-0.6.5-tv.apk`)  
*Thư mục bằng chứng*: `evidence/android_tv/`

#### Kịch bản C1: XÁC MINH CỨNG - LOẠI BỎ HOÀN TOÀN COMIC, NOVEL, GOOGLE PLAY BOOKS, BOORU
- **Mã kiểm thử**: `TC_ATV_01_NO_COMIC_NOVEL_GPBOOKS_BOORU`
- **Các bước thực hiện**:
  1. Cài đặt APK lên Android TV Emulator: `adb install -r "YumiHub Android TV.apk"`.
  2. Mở ứng dụng từ hàng ứng dụng Leanback Launcher của Android TV.
  3. Rà soát thanh menu điều hướng bên trái (Navigation Drawer) và thanh tab.
  4. Kiểm tra màn hình Cài đặt và màn hình Tiện ích mở rộng.
- **Kết quả mong đợi (YÊU CẦU CỐT LÕI BẮT BUỘC)**:
  - **HOÀN TOÀN KHÔNG CÓ** các mục hoặc biểu tượng:
    * Comic (Truyện tranh)
    * Novel (Tiểu thuyết / Light Novel)
    * Google Play Books (Sách Google Play)
    * Booru (Kho ảnh Booru)
  - Chỉ tập trung vào nội dung: **Anime, Video, Cài đặt, Tiện ích Video**.
- **Bằng chứng**: `evidence/android_tv/ATV_01_NO_COMIC_NOVEL.png`

#### Kịch bản C2: Điều hướng bằng D-pad Remote & Phát Video Anime
- **Mã kiểm thử**: `TC_ATV_02_DPAD_PLAYBACK`
- **Các bước thực hiện**:
  1. Sử dụng phím mũi tên điều hướng (D-pad Up/Down/Left/Right) và phím Enter/Select trên bàn phím/remote ảo.
  2. Chọn một bộ Anime bất kỳ từ danh sách.
  3. Nhấn Select để phát tập phim.
  4. Nhấn các phím điều khiển: Tạm dừng (Space/Pause), Tua nhanh (Right), Tua lùi (Left), Bật/Tắt phụ đề.
- **Kết quả mong đợi**:
  - Vùng chọn (Focus state) thể hiện rõ ràng qua viền sáng/phóng to thẻ phim khi di chuyển D-pad.
  - Trình phát video TV phản hồi mượt mà với các lệnh remote, tỷ lệ khung hình 16:9 chuẩn TV.
- **Bằng chứng**: `evidence/android_tv/ATV_02_DPAD_PLAYBACK.mp4`

---

### PHẦN D: WINDOWS 10/11 X64 (DESKTOP TRẠM)
*Tệp kiểm thử*:
1. `YomiHub-0.6.5-Windows-Portable.zip` (giải nén chạy `YomiHub.exe`)
2. `YomiHub-0.6.5-Setup.exe` (trình cài đặt InnoSetup)
3. `YomiHub-0.6.5.appxbundle` (gói cài đặt MSIX/UWP)  
*Thư mục bằng chứng*: `evidence/windows/`

#### Kịch bản D1: Kiểm thử bản Portable (.zip) & Cài đặt (.exe, .appxbundle)
- **Mã kiểm thử**: `TC_WIN_01_DISTRIBUTION_FORMATS`
- **Các bước thực hiện**:
  1. **Portable**: Giải nén `YomiHub-0.6.5-Windows-Portable.zip` vào thư mục tạm, chạy trực tiếp `YomiHub.exe`.
  2. **Setup.exe**: Chạy trình cài đặt `YomiHub-0.6.5-Setup.exe`, hoàn tất wizard cài đặt, khởi chạy từ Start Menu.
  3. **Appxbundle**: Cài đặt gói `Add-AppxPackage -Path YomiHub-0.6.5.appxbundle`, mở từ danh sách ứng dụng Windows.
- **Kết quả mong đợi**:
  - Cả 3 bản đều khởi chạy mượt mà, tải đúng cấu hình dữ liệu người dùng, không báo lỗi thiếu DLL runtime.
- **Bằng chứng**: `evidence/windows/WIN_01_PORTABLE_SETUP_APPX.png`

#### Kịch bản D2: XÁC MINH CỐT LÕI - KHẮC PHỤC TRIỆT ĐỂ LỖI STACK OVERFLOW TRANG CẬP NHẬT
- **Mã kiểm thử**: `TC_WIN_02_UPDATE_PAGE_NO_STACKOVERFLOW`
- **Các bước thực hiện**:
  1. Mở YomiHub trên Windows.
  2. Điều hướng vào Cài đặt -> "Thông tin & Cập nhật" (About / Update Page).
  3. Nhấn liên tục hoặc quan sát quá trình ứng dụng tự động kiểm tra bản cập nhật mới từ GitHub API.
  4. Để trang mở trong 30 giây và chuyển qua lại giữa các tab Cài đặt khác rồi quay lại.
- **Kết quả mong đợi (YÊU CẦU CỐT LÕI BẮT BUỘC)**:
  - Trang Cập nhật hiển thị phiên bản hiện tại là `0.6.5`.
  - Quá trình kiểm tra phiên bản mới diễn ra ngầm êm ả, hiển thị thông báo "Bạn đang sử dụng phiên bản mới nhất" hoặc thông tin bản phát hành.
  - **HOÀN TOÀN KHÔNG BỊ CRASH, KHÔNG XUẤT HIỆN LỖI Stack Overflow Exception**.
- **Bằng chứng**: `evidence/windows/WIN_02_UPDATE_PAGE_OK.png` và `evidence/windows/WIN_02_UPDATE_PAGE_OK.mp4`

#### Kịch bản D3: Sao lưu Lịch sử Trình duyệt & Cấu hình VPN/DNS trên Windows
- **Mã kiểm thử**: `TC_WIN_03_BACKUP_BROWSER_VPN`
- **Các bước thực hiện**:
  1. Mở trình duyệt tích hợp trên Windows, truy cập 2 trang web.
  2. Cấu hình DNS tùy chỉnh trong Cài đặt Nâng cao.
  3. Nhấn "Sao lưu nhanh" ở Thư viện hoặc vào Cài đặt Sao lưu -> Tạo bản sao lưu.
  4. Đổi tên cơ sở dữ liệu hoặc xóa dữ liệu tạm -> Khôi phục từ tệp `.yhbackup` vừa tạo.
- **Kết quả mong đợi**:
  - Dữ liệu lịch sử duyệt web và DNS tùy chỉnh được phục hồi nguyên vẹn 100%.
- **Bằng chứng**: `evidence/windows/WIN_03_BACKUP_RESTORE_WIN.png`

---

## V. TIÊU CHUẨN NGHIỆM THU VÀ KÝ DUYỆT (SIGN-OFF CRITERIA)

Một ca kiểm thử chỉ được đánh dấu là **ĐẠT (PASS)** khi thỏa mãn toàn bộ các điều kiện sau:
1. **Bằng chứng xác thực**: Có ảnh chụp màn hình rõ nét hoặc video ghi lại quá trình thực tế với tên tệp chuẩn tại `evidence/<env_code>/`.
2. **Không ngoại lệ nghiêm trọng**: Không phát sinh lỗi Crash (Fatal Signal, NullPointerException, StackOverflowError, Unhandled Exception) trong suốt quá trình kiểm thử.
3. **Đúng tiêu chí nghiệp vụ**:
   - Android TV: 100% không có Comic, Novel, Google Play Books, Booru.
   - Windows: 100% không bị Stack Overflow ở trang Cập nhật.
   - Tính năng mới: Hoạt động đúng mô tả tại Mục III.
4. **Báo cáo trung thực**: Mọi trường hợp lỗi chưa đạt phải được ghi lại mã lỗi, log stacktrace và tạo mục theo dõi riêng, tuyệt đối không được che giấu.

---
*Tài liệu được lập bởi Antigravity Swarm Coordinator, sẵn sàng kích hoạt `@device_tester` khi nhận được tệp tín hiệu `antigravity/GO_DEVICE.txt` từ Claude.*
