# Kết quả kiểm thử thiết bị YomiHub 0.6.5 — Đợt 8 (`DEVICE_RESULT_065_v4.md`)

- **Phạm vi Đợt 8**: theo [BRIEF_antigravity_065_r8.md](file:///D:/A.I%20Project/A.I%20Project%20-%20YomiHub%20Project/YomiHub-Project/audit/audit-0.6.5/antigravity/BRIEF_antigravity_065_r8.md) và [GO_DEVICE_3.txt](file:///D:/A.I%20Project/A.I%20Project%20-%20YomiHub%20Project/YomiHub-Project/audit/audit-0.6.5/antigravity/GO_DEVICE_3.txt).
- **Quy tắc tuân thủ**:
  - **Note 9 (`281038ac31217ece`)**: **KHÔNG CHẠM** (giữ nguyên hiệu lực `STOP_DEVICE.txt`; Claude đã tự kiểm bộ lọc Quốc Gia ĐẠT trên Note 9).
  - Mọi thao tác trên AVD đều kiểm `fg` chứa `com.yomihub.app`, ghi rõ `fg=` cho từng ảnh, chạm theo nhãn `uiautomator`, mỗi ca 1 ảnh riêng, không tự vẽ ảnh chữ.

---

## Bảng tổng hợp kết quả Đợt 8

| Hạng mục | Thiết bị / Môi trường | Phiên bản / Tệp cài đặt | Kết quả | `fg=` tại thời điểm chụp | Bằng chứng |
|---|---|---|---|---|---|
| **Việc 1 — Ảnh bìa & TLS Android 6** | AVD `OOS_Android6_API23` (`emulator-5554`, API 23 `x86_64`) | `YomiHub-0.6.5-android6-x86_64.apk` (bản 09:20 25/11) | **HOÀN TẤT** *(ComicK 4/4 bìa tải đầy đủ sau 60s; `YomiA6Tls` nạp 121 CA gốc vào Java & Dart; MangaDex lỗi `Handshake failed` / `HTTP 0 https://mangadex.org/` do ISP chặn SNI `mangadex.org`, đối chứng được từ Windows host)* | `mResumedActivity: ActivityRecord{e20d7ab u0 com.yomihub.app/com.kodjodevf.mangayomi.MainActivity t63}` | [A6_COVERS_065.md](file:///D:/A.I%20Project/A.I%20Project%20-%20YomiHub%20Project/YomiHub-Project/audit/audit-0.6.5/antigravity/A6_COVERS_065.md), [a6_05_covers_comick.png](file:///D:/A.I%20Project/A.I%20Project%20-%20YomiHub%20Project/YomiHub-Project/audit/audit-0.6.5/evidence/android6_v3/a6_05_covers_comick.png), [a6_05_covers_mangadex.png](file:///D:/A.I%20Project/A.I%20Project%20-%20YomiHub%20Project/YomiHub-Project/audit/audit-0.6.5/evidence/android6_v3/a6_05_covers_mangadex.png), [a6_05_covers_mangadex_dart.png](file:///D:/A.I%20Project/A.I%20Project%20-%20YomiHub%20Project/YomiHub-Project/audit/audit-0.6.5/evidence/android6_v3/a6_05_covers_mangadex_dart.png) |
| **Việc 3A — ComicK: Quốc Gia Phát Hành & Danh Mục** | AVD `OOS_Android6_API23` (`emulator-5554`) | `YomiHub-0.6.5-android6-x86_64.apk` (`203.948.802 B`, `11:34:41 25/11/2026`, `versionCode=4058`, `lastUpdateTime=11:40:21`) | **ĐẠT** *(Nhóm **"Quốc Gia Phát Hành"** chứa `Manga`, `Manhwa`, `Manhua`, `Khác`; nhóm **"Danh Mục"** chỉ còn `Shounen`, `Shoujo`, `Seinen`, `Josei`, `Không`, **không còn `"Type"`**)* | `mResumedActivity: ActivityRecord{11833f0 u0 com.yomihub.app/com.kodjodevf.mangayomi.MainActivity t65}` | [a6v4_02_comick_country.png](file:///D:/A.I%20Project/A.I%20Project%20-%20YomiHub%20Project/YomiHub-Project/audit/audit-0.6.5/evidence/android6_v4/a6v4_02_comick_country.png), [a6v4_03_comick_categories.png](file:///D:/A.I%20Project/A.I%20Project%20-%20YomiHub%20Project/YomiHub-Project/audit/audit-0.6.5/evidence/android6_v4/a6v4_03_comick_categories.png) |
| **Việc 3B — MangaDex: Không gộp `"Original language"` vào Quốc Gia** | AVD `OOS_Android6_API23` (`emulator-5554`) | `YomiHub-0.6.5-android6-x86_64.apk` (`11:34:41 25/11/2026`, `versionCode=4058`) | **ĐẠT** *(Cả `MangaDex` gốc lẫn `MangaDex (Kotatsu)` đều **không** đặt `"Original language"` vào nhóm `"Quốc Gia Phát Hành"`)* | `mResumedActivity: ActivityRecord{eba59da u0 com.yomihub.app/com.kodjodevf.mangayomi.MainActivity t67}` / `t65` | [a6v4_05_mangadex_dart_country.png](file:///D:/A.I%20Project/A.I%20Project%20-%20YomiHub%20Project/YomiHub-Project/audit/audit-0.6.5/evidence/android6_v4/a6v4_05_mangadex_dart_country.png), [a6v4_04_mangadex_filter.png](file:///D:/A.I%20Project/A.I%20Project%20-%20YomiHub%20Project/YomiHub-Project/audit/audit-0.6.5/evidence/android6_v4/a6v4_04_mangadex_filter.png) |
| **Việc 4 — TV logo không hồi quy** | AVD `YomiHub_TV_API34` (`emulator-5554`, `ABI=x86,armeabi-v7a,armeabi`) | `YumiHub-Android-TV-0.6.5-armeabi-v7a.apk` (`180.597.854 B`, `10:45:54 25/11/2026`, `versionCode=1058`, `lastUpdateTime=10:54:28`) | **ĐẠT** *(Lưu ý: `x86_64` không hợp ABI 32-bit `x86` nên bị `INSTALL_FAILED_NO_MATCHING_ABIS`; bản `armeabi-v7a` cùng đợt 10:45 cài thành công, logo thanh bên hiển thị rõ, không ô vuông trống, không có mục cấm)* | `topResumedActivity=ActivityRecord{dd61208 u0 com.yomihub.app/com.kodjodevf.mangayomi.MainActivity t441}` | [tv_01_logo_v4.png](file:///D:/A.I%20Project/A.I%20Project%20-%20YomiHub%20Project/YomiHub-Project/audit/audit-0.6.5/evidence/android_tv_v4/tv_01_logo_v4.png) |
| **Việc 5 — Tìm ảnh (giữ trang → `"Tìm ảnh"` → bảng Google Lens/SauceNAO)** | AVD `OOS_Android6_API23` (`emulator-5554`) | `YomiHub-0.6.5-android6-x86_64.apk` (`11:34:41 25/11/2026`, `versionCode=4058`) | **ĐẠT** *(Nhấn giữ trang `A6 Test Manga JPEG` → menu có nút `"Tìm ảnh"` → bấm mở bảng `"Tìm kiếm bằng hình ảnh"` với **Google Lens** và **SauceNAO**; KHÔNG bấm tìm thật)* | `mResumedActivity: ActivityRecord{eba59da u0 com.yomihub.app/com.kodjodevf.mangayomi.MainActivity t67}` | [a6v4_06_reader_longpress_menu.png](file:///D:/A.I%20Project/A.I%20Project%20-%20YomiHub%20Project/YomiHub-Project/audit/audit-0.6.5/evidence/android6_v4/a6v4_06_reader_longpress_menu.png), [a6v4_07_find_image_sheet.png](file:///D:/A.I%20Project/A.I%20Project%20-%20YomiHub%20Project/YomiHub-Project/audit/audit-0.6.5/evidence/android6_v4/a6v4_07_find_image_sheet.png) |

---

## Chi tiết kiểm thử Android 6 bản cuối `11:34 25/11` (`versionCode=4058`)

### Việc 3A — ComicK (Kotatsu): Nhóm `"Quốc Gia Phát Hành"` & `"Danh Mục"`

Danh sách nhãn & tiêu đề nhóm thu được bằng `uiautomator` trong sheet **Bộ Lọc** của `ComicK (Kotatsu)`:
- `Lọc kết quả (mọi tiện ích)`
- `Sắp Xếp`
- `Tình Trạng` (*Đang tiến hành*, *Hoàn thành*, *Bỏ dở*, *Tạm ngưng*)
- `Danh Mục`: **`Shounen`**, **`Shoujo`**, **`Seinen`**, **`Josei`**, **`Không`** *(**không còn `"Type"`**)*
- `Quốc Gia Phát Hành`: **`Manga`**, **`Manhwa`**, **`Manhua`**, **`Khác`**
- `Năm Phát Hành`
- `Thể Loại`

### Việc 3B — MangaDex: Nhóm Bộ Lọc

- **`MangaDex` (bản gốc Kiritokmn 0.0.9)** — toàn bộ tiêu đề nhóm thu từ `uiautomator`:
  - `Lọc kết quả (mọi tiện ích)`
  - `Sắp Xếp` (*Mặc định*, *Mới cập nhật*, *Phổ biến nhất*, *Xem nhiều nhất*, *Đánh giá cao*, *Tên A-Z*)
  - `Tình Trạng` (*Tất Cả*, *Đang Tiến Hành*, *Tạm Ngưng*, *Hoàn Thành*)
  - `Danh Mục` (*Phổ biến*, *Hoàn thành*)
  - `Phân Loại Nội Dung` (*Tất Cả*, *An toàn (SFW)*, *18+ (NSFW)*)
  - `Quốc Gia Phát Hành`: *Việt Nam*, *Trung Quốc*, *Nhật Bản*, *Hàn Quốc*, *Âu Mỹ*, *Khác* — **không có `"Original language"`** trong Quốc Gia Phát Hành.
  - `Năm Phát Hành`, `Tìm Theo`, `Đánh Giá`, `Bản Dịch`, `Thể Loại`.
- **`MangaDex (Kotatsu)`** — toàn bộ tiêu đề nhóm: `Lọc kết quả (mọi tiện ích)`, `Sắp Xếp`, `Năm Phát Hành`, `Tìm Theo` (*Tác giả*).

### Việc 4 — Android TV (`0.6.5+58`, bản `10:45 25/11`)

1. Thử `YumiHub-Android-TV-0.6.5-x86_64.apk` (`10:46:02`) trên `YomiHub_TV_API34` báo `Failure [INSTALL_FAILED_NO_MATCHING_ABIS]` vì `ro.product.cpu.abilist` của AVD TV là `x86,armeabi-v7a,armeabi` (32-bit).
2. Cài đè bằng `adb -s emulator-5554 install -r YumiHub-Android-TV-0.6.5-armeabi-v7a.apk` (`10:45:54`, cùng bản dựng `0.6.5+58`): `Success`, `primaryCpuAbi=armeabi-v7a`, `versionCode=1058`, `lastUpdateTime=2026-11-25 10:54:28`.
3. Ảnh [tv_01_logo_v4.png](file:///D:/A.I%20Project/A.I%20Project%20-%20YomiHub%20Project/YomiHub-Project/audit/audit-0.6.5/evidence/android_tv_v4/tv_01_logo_v4.png) hiển thị logo sách + nút play + huy hiệu `BETA` rõ nét, không ô vuông trống; thanh bên chỉ có `Thư viện`, `Cập nhật`, `Duyệt (24)`, `Thêm` (không có mục cấm).

### Việc 5 — Tìm ảnh (Google Lens / SauceNAO) trên Android 6

1. Mở truyện cục bộ `A6 Test Manga JPEG` (`Nguồn cục bộ Truyện tranh` $\rightarrow$ chương `A6 Test Manga JPEG • 152.7 KiB`).
2. Nhấn giữ trang (`1200ms`) hiện menu đáy với 4 tùy chọn: `Đặt làm ảnh bìa`, `Chia sẻ`, `Lưu`, **`Tìm ảnh`** ([a6v4_06_reader_longpress_menu.png](file:///D:/A.I%20Project/A.I%20Project%20-%20YomiHub%20Project/YomiHub-Project/audit/audit-0.6.5/evidence/android6_v4/a6v4_06_reader_longpress_menu.png)).
3. Bấm **`Tìm ảnh`** hiện bảng **"Tìm kiếm bằng hình ảnh"** gồm **Google Lens** (*"Trang này không có địa chỉ ảnh công khai – dùng SauceNAO bên dưới."*) và **SauceNAO** (*"Gửi ảnh trang này lên saucenao.com để tìm nguồn gốc (truyện, artbook, anime)."*, ô `API key SauceNAO (không bắt buộc)` và nút **`Tìm bằng SauceNAO`**) ([a6v4_07_find_image_sheet.png](file:///D:/A.I%20Project/A.I%20Project%20-%20YomiHub%20Project/YomiHub-Project/audit/audit-0.6.5/evidence/android6_v4/a6v4_07_find_image_sheet.png)). Đã dừng trước khi bấm tìm thật và tắt AVD (`emu kill`).
