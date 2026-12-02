# YomiHub 0.4.2 — Nhật ký cập nhật và Thay đổi (Changelog)

**Bản phát hành chính thức ngày 27/10/2026:** Nâng cấp toàn diện phiên bản 0.4.2 cho YomiHub trên mọi nền tảng (Android Mobile, Android TV chuyên biệt `YumiHub Android TV`, và Windows). Phiên bản này tập trung giải quyết triệt để các lỗi ghi nhận từ nhật ký hoạt động (Activity Logs), hoàn thiện các yêu cầu trong bảng `Feature Check` và `YomiHub Update`, sửa lỗi giải mã novel Hako, tích hợp fallback DNS over HTTPS (DoH) khi kiểm tra cập nhật Google Drive, chuẩn hóa nhật ký lỗi tiện ích mở rộng (ghi rõ nguồn repo và engine), bổ sung huy hiệu nhận diện nội dung hợp nhất (Merged Badges) trong thư viện, tối ưu hóa điều hướng lịch sử đọc/xem, và cung cấp đầy đủ 3 định dạng Windows (.appxbundle, Setup .exe, Portable .zip).

- Phiên bản nguồn: `0.4.2+34`. User-Agent: `YomiHub/0.4.2`.
- Android Mobile: `versionName 0.4.2`; `versionCode` theo ABI: `armeabi-v7a: 1034`, `arm64-v8a: 2034`, `x86_64: 4034`.
- Android TV: `YumiHub Android TV` (`versionName 0.4.2`), bộ cài đặt độc lập, loại bỏ 100% tính năng Comic & Novel (`kIsTvBuild = true`).
- Windows: Tương thích Windows 7 trở lên (x64, x86, ARM), hỗ trợ cả 3 định dạng: `.appxbundle` (có chữ ký số), Setup `.exe`, và Portable `.zip`.

---

## 1. Thống kê cải tiến so với phiên bản trước (0.4.1)

| Hạng mục | Phiên bản 0.4.1 | Phiên bản 0.4.2 (Mới) |
| :--- | :--- | :--- |
| **Giải mã truyện chữ Hako Novel** | Bị lỗi `TypeError: not a function` khi đọc mô tả hoặc chương bảo vệ do xung đột 2 hàm `hakoDecode` và `.select("p").map()` thiếu kiểm tra mảng. | Hợp nhất hàm giải mã `hakoDecode` duy nhất, hỗ trợ đồng thời mảng chunk JSON (`base64_reverse`, `xor_shuffle`) và chuỗi Base64/XOR truyền thống. Bọc an toàn trích xuất mô tả fail-safe. |
| **Bộ trợ năng JS cho Tiện ích (Runtime Helpers)** | Các hàm trợ năng `yhText`, `yhStatus`, `yhBase`,... chỉ có trong tiện ích bundled; tiện ích ngoài hoặc tải từ repo dễ bị `ReferenceError`. | Bổ sung cơ chế tự động inject các hàm trợ năng `_common.js` vào trực tiếp môi trường runtime QuickJS của `JsExtensionService`, đảm bảo mọi tiện ích đều hoạt động ổn định. |
| **Kiểm tra cập nhật Google Drive** | Dùng `http.Client()` mặc định dễ bị lỗi `SocketException: Failed host lookup: 'drive.google.com'` khi DNS nhà mạng chặn hoặc phân giải chậm. | Sử dụng `IOClient(yomiDartHttpClient())` kết hợp phân giải DNS dự phòng qua DoH (DNS over HTTPS), tự động retry 2 lần và bắt lỗi an toàn không gây crash ứng dụng. |
| **Nhật ký lỗi tiện ích (Feature Check 34)** | Chỉ ghi tên tiện ích và ngôn ngữ (`Extension "Hako" (vi)`), thiếu thông tin nguồn gốc repo và engine tương thích. | Ghi rõ chi tiết nguồn gốc: Tên tiện ích, ngôn ngữ, mã nguồn engine (`javascript`, `dart`, `mihon`), tên Repo và đường dẫn URL Repo (`repo.jsonUrl`). |
| **Huy hiệu nội dung hợp nhất (Merged Badge)** | Chưa có dấu hiệu nhận biết trực quan trên thẻ thư viện và trang thông tin khi truyện/phim đã được gộp từ nhiều nguồn. | Thêm huy hiệu `Hợp nhất` với biểu tượng `Icons.call_merge_rounded` trên thẻ thư viện (`LibraryBadgeWidget`) và trang chi tiết (`MangaInfoHeader`). |
| **Điều hướng Lịch sử (History Navigation)** | Mục Lịch sử bị ẩn khỏi mục "Thêm" nếu thanh điều hướng chính đang bật tab Lịch sử. | Đưa mục Lịch sử luôn luôn hiển thị trong phần "Thêm" (More Screen), đồng thời duy trì luồng đồng bộ thời gian thực (`StreamProvider`) trong từng tab Comic, Anime, Novel. |
| **Bộ cài đặt Windows** | 3 định dạng cơ bản | Tái biên dịch và ký số bộ cài đặt `.appxbundle`, Setup `.exe`, và 2 bản Portable (bản tiêu chuẩn và bản full tích hợp JRE/MES) tương thích từ Windows 7 trở lên. |
| **Bộ cài đặt Android TV** | 3 APK riêng biệt | 3 file APK riêng biệt mang tên **`YumiHub Android TV`**, khóa cứng giao diện chỉ tập trung Phim/Anime, loại bỏ hoàn toàn Comic & Novel, tối ưu D-pad remote. |

---

## 2. Chi tiết các bản sửa lỗi kỹ thuật trong 0.4.2

### A. Sửa lỗi tiện ích đọc tiểu thuyết Hako (`hako.js`)
- **Nguyên nhân lỗi:**
  1. Trong `hako.js`, có hai định nghĩa hàm `function hakoDecode` trùng tên (một ở đầu tệp xử lý Base64/XOR đơn, một ở cuối tệp xử lý mảng JSON chunk). Định nghĩa sau đã ghi đè định nghĩa trước khiến các chương dùng mã hóa kiểu cũ ném ngoại lệ khi `JSON.parse` nhận chuỗi không phải JSON.
  2. Tại dòng 154, `sum.select("p").map(...)` giả định phần tử luôn có thẻ `<p>`. Nếu truyện có mô tả bằng chữ thuần hoặc thẻ khác, việc gọi `.map()` gây lỗi `TypeError: not a function`.
- **Giải pháp xử lý:**
  - Hợp nhất thành một hàm `hakoDecode` duy nhất: Kiểm tra chuỗi bắt đầu bằng `[` để giải mã mảng JSON chunk và sắp xếp theo số thứ tự; nếu không, tự động fallback sang giải mã Base64/XOR và Base64 chuẩn qua UTF-8 bytes.
  - Bọc khối kiểm tra `Array.isArray(sum.select("p"))` an toàn, trích xuất text từng đoạn và nếu rỗng thì lấy trực tiếp `sum.text`.

### B. Tiêm hàm trợ năng toàn cục trong JavaScript Service (`service.dart`)
- **Nguyên nhân lỗi:** Nhiều tiện ích tải về từ kho mở rộng hoặc người dùng thêm thủ công không có sẵn tệp tiền tố `_common.js`, dẫn đến các lỗi hàm không xác định như `yhText is not defined`.
- **Giải pháp xử lý:** Khởi tạo sẵn các hàm cốt lõi (`yhPref`, `yhBase`, `yhAbs`, `yhText`, `yhStatus`) ngay trong lệnh `evaluate` khi khởi tạo `JsExtensionService`, đảm bảo tính khả dụng 100% cho mọi tiện ích JavaScript.

### C. Nâng cấp kênh kiểm tra cập nhật Google Drive (`drive_update.dart`)
- **Nguyên nhân lỗi:** Tại Việt Nam, nhiều nhà mạng chặn hoặc làm chậm truy vấn DNS tới tên miền `drive.google.com`, khiến hàm kiểm tra phiên bản mới quăng lỗi `SocketException: Failed host lookup`.
- **Giải pháp xử lý:** 
  - Chuyển sang sử dụng `IOClient(yomiDartHttpClient())`, tự động kích hoạt DNS over HTTPS (DoH qua Cloudflare/Google DNS) khi DNS hệ thống gặp sự cố.
  - Thêm cơ chế tự động thử lại 2 lần với khoảng trễ 500ms trước khi kết luận lỗi mạng.

### D. Chuẩn hóa nguồn gốc trong nhật ký lỗi tiện ích (`isolate_service.dart`)
- **Thực hiện theo Feature Check 34 & YomiHub Update:**
  - Định dạng lại thông báo lỗi extension:
    `Extension "[Tên]" ([Ngôn ngữ], engine: [Engine], repo: [Tên Repo] <[URL Repo]>) [Loại tác vụ] [URL/Query]`
  - Giúp quản trị viên và người dùng dễ dàng nhận biết lỗi phát sinh từ tiện ích thuộc kho lưu trữ nào trên GitHub.

### E. Bổ sung huy hiệu nhận diện nội dung hợp nhất (`chapter_origins.dart`, `library_entry_utils.dart`, `manga_info_header.dart`)
- **Tính năng:**
  - Thêm phương thức `ChapterOrigins.isMangaMerged(int? mangaId)` kiểm tra xem truyện/phim có chương/tập nào được gộp từ nguồn khác hay không.
  - Thêm thuộc tính `icon` cho `EntryBadgeChip`.
  - Hiển thị chip `Hợp nhất` kèm biểu tượng `Icons.call_merge_rounded` trong `LibraryBadgeWidget` ở thư viện và tại phần đầu trang chi tiết truyện/phim `MangaInfoHeader`.

### F. Đồng bộ hóa mục Lịch sử (`more_screen.dart`)
- **Tính năng:** Loại bỏ điều kiện ẩn mục Lịch sử trong màn hình "Thêm" (MoreScreen). Người dùng có thể truy cập toàn bộ danh sách lịch sử tại mục "Thêm" bất cứ lúc nào, trong khi tại các tab Comic, Anime, Novel vẫn có danh sách lịch sử thu gọn thời gian thực.

---

## 3. Danh mục gói cài đặt phát hành YomiHub 0.4.2

Toàn bộ gói cài đặt được lưu trữ tại thư mục: `D:\A.I Project\A.I Project - YomiHub Project\output\0.4.2\`

### A. Nền tảng Android (Mobile & Android TV)
- `YomiHub-0.4.2-arm64-v8a.apk` (163.4 MB) — Android 6.0+, thiết bị di động 64-bit.
- `YomiHub-0.4.2-armeabi-v7a.apk` (159.4 MB) — Android 6.0+, thiết bị di động 32-bit.
- `YomiHub-0.4.2-x86_64.apk` (168.4 MB) — Android giả lập, Android x86 PC.
- `YumiHub-Android-TV-0.4.2-arm64-v8a.apk` (163.3 MB) — Android TV chuyên dụng (loại bỏ Comic & Novel).
- `YumiHub-Android-TV-0.4.2-armeabi-v7a.apk` (159.3 MB) — Android TV 32-bit.
- `YumiHub-Android-TV-0.4.2-x86_64.apk` (168.3 MB) — Android TV x86_64.

### B. Nền tảng Windows (Windows 7 trở lên)
- `YomiHub-0.4.2-windows-x64.appxbundle` (270.5 MB) — Gói cài đặt AppX Bundle chính thức (kèm chứng chỉ số `YomiHub-RootCA.cer` và script cài đặt tự động `Install-YomiHub.bat`).
- `YomiHub-0.4.2-windows-x64-Setup.exe` (138.3 MB) — Bộ cài đặt tự động dạng trình cài đặt EXE có giao diện GUI.
- `YomiHub-0.4.2-windows-x64.zip` (138.2 MB) — Bản Portable giải nén chạy ngay, không cần cài đặt.
- `YomiHub-0.4.2-windows-x64-full.zip` (266.1 MB) — Bản Portable tích hợp sẵn M-Extension-Server (Java runtime).

---

## 4. Bảng mã băm kiểm tra tính toàn vẹn (SHA-256 & MD5)

| Tệp phát hành | Dung lượng (Bytes) | Kích thước | Mã băm SHA-256 |
| :--- | :--- | :--- | :--- |
| `YomiHub-0.4.2-arm64-v8a.apk` | 171,325,973 | 163.39 MB | `6d0f20303e65c1cf70055da87041e5cf43c7c45771ba24a78c33910220fd0202` |
| `YomiHub-0.4.2-armeabi-v7a.apk` | 167,098,857 | 159.36 MB | `38d51cb8cc269c19052bff8a270d645ac2dbb68f053b11b07ce308733ff140cd` |
| `YomiHub-0.4.2-x86_64.apk` | 176,548,613 | 168.37 MB | `be1db45710eeb1636ffb58f172121c43f03a11fb0bbda528d9656a98092ac3eb` |
| `YumiHub-Android-TV-0.4.2-arm64-v8a.apk` | 171,282,369 | 163.35 MB | `c65f17feeb5fca573ad4aa4aa5baf137f454778d2131651b3e8fbe028fd6561f` |
| `YumiHub-Android-TV-0.4.2-armeabi-v7a.apk` | 167,053,109 | 159.31 MB | `983a7335528ec9baf78c46b208329db3f35530d6d1b668ba49fee8cd0209609a` |
| `YumiHub-Android-TV-0.4.2-x86_64.apk` | 176,504,401 | 168.33 MB | `5983126fd6ef8abf5e22843bb2f40a651606b8b7f586831476f512efbe185cb5` |
| `YomiHub-0.4.2-windows-x64.zip` | 144,917,906 | 138.20 MB | `7cf26a84e46f95e4e410f6a9e9c341f7f37a27b3673234e659b571b404d12e13` |
| `YomiHub-0.4.2-windows-x64-full.zip` | 279,006,892 | 266.08 MB | `64e678876d8e416acb34ea7b9248b1daf021731cc35d44b4772c296207a4e4a7` |
| `YomiHub-0.4.2-windows-x64-Setup.exe` | 144,993,792 | 138.28 MB | `cd1c0294c2ce2bfdac43f04a018f6c3cda1db0f6fe2169e531081e341aba63cd` |
| `YomiHub-0.4.2-windows-x64.appxbundle` | 283,660,981 | 270.52 MB | `60b859ffb8e29e6703290d2c2ce691005bd4541a0865850ab0fd3a64292a1259` |

---

## 5. Kết quả kiểm thử và bằng chứng xác minh (Evidence)

- **Bộ kiểm thử đơn vị tự động (Unit Tests):** 24/24 bài test vượt qua (100% Pass), bao gồm kiểm thử `yh_042_test.dart`, `yh_041_test.dart`, `yh_040_test.dart`, `yh_039_merge_test.dart`.
- **Kiểm thử thực tế trên Windows:** Chạy trực tiếp `YomiHub.exe` và bộ cài đặt `Setup.exe`, giao diện tải mượt mà không crash.
- **Kiểm thử thực tế trên Android Emulator (Medium_Phone_API_37.0 & Android 6.0 Marshmallow):**
  - Cài đặt thành công `YomiHub-0.4.2-x86_64.apk`.
  - Đã chụp ảnh màn hình các phân hệ: Thư viện Truyện tranh, Anime, Tiểu thuyết, phân mục "Thêm", màn hình thông tin phiên bản 0.4.2.
  - Đã xuất video walkthrough: `yomihub_v042_mobile_walkthrough.mp4`.
- **Kiểm thử thực tế trên Android TV:**
  - Cài đặt thành công `YumiHub-Android-TV-0.4.2-x86_64.apk`.
  - Xác nhận 100% không có mục Comic và Novel, chỉ có giao diện Phim/Anime.
  - Điều hướng hoàn hảo bằng các phím điều khiển từ xa D-Pad (Up, Down, Left, Right, Select).
  - Đã chụp ảnh màn hình điều hướng TV và xuất video walkthrough: `yumihub_v042_tv_walkthrough.mp4`.
