# Nhật ký tiến độ — `@tizen_builder` (Phần D2: Khung Tizen Web App ES5 & ảnh chụp thật)

- **Phạm vi sở hữu:** `audit/audit-0.6.7/antigravity/tizen/` và `audit/audit-0.6.7/antigravity/NOTES_tizen_builder.md`.
- **Mục tiêu:** Dựng khung Tizen Web App `.wgt` thuần ES5 tương thích Tizen 4.0+ (TV Samsung đời 2018, Chromium 56), chỉ giữ Phim & Điện ảnh, có màn chờ 5 s morph logo, thanh bên 4 mục, lưới phim, trang chi tiết, trình phát video nhớ vị trí qua `localStorage`, nhập sao lưu `.backup` (JSON / ZIP / gzip) và kiểm chứng bằng ảnh chụp thật qua trình duyệt headless.

## Tiến độ từng bước

### 21:27 — Bước 1: Đọc tài liệu bắt buộc & phân tích định dạng `.backup` + giao diện TV
- Đã đọc xong `BRIEF_COMMON_067.md`, `BRIEF_antigravity_067_r1.md`, toàn bộ `A.I Brain - Second Brain/` (00 → 12), `TECHNICAL_UPDATE_NOTES.md` (dòng 3980–4071).
- Đã kiểm tra mã nguồn YomiHub để chốt thông số thiết kế và định dạng dữ liệu:
  - **Định dạng `.backup`** (`overlay/lib/modules/more/data_and_storage/providers/backup.dart:136-263`, `overlay/lib/yomihub/backup/yomi_backup_extras.dart:19-208`):
    - Tệp `.backup` là tệp **ZIP** (tạo bằng `ZipFileEncoder`) chứa 1 tệp JSON tên `<name>.backup.db` (hoặc người dùng có thể giải nén lấy JSON/gzip). Có tùy chọn mã hóa mật khẩu ZIP (`backupEncryptionEnabled`).
    - Các khóa JSON gốc: `"version": "2"`, `"manga"` (mảng `Manga`), `"categories"` (mảng `Category`), `"chapters"` (mảng `Chapter`), `"history"` (mảng `History`), `"updates"`, `"settings"`, `"extensions"`, `"yomihub"` (`repos`, `boxes`, ...).
    - **Lọc Phim & Điện ảnh** (`overlay/lib/models/manga.dart:161`, `overlay/lib/models/category.dart:35,57`):
      - `enum ItemType { manga, anime, novel }` → `ItemType.manga` = `0`, **`ItemType.anime` (Phim & Điện ảnh) = `1`**, `ItemType.novel` = `2`.
      - Trong `"manga"`: lọc `item.itemType === 1` (hoặc tương thích trường hợp chuỗi `"anime"`).
      - Trong `"categories"`: lọc `cat.forItemType === 1` (hoặc bản v1 `cat.forManga === false`).
      - Trong `"chapters"`: lọc các tập có `mangaId` thuộc danh sách phim đã lọc (trường `id`, `mangaId`, `name`, `url`, `dateUpload`, `scanlator`, `isRead`, `lastPageRead`, `duration`, `thumbnailUrl`, `updatedAt`). Lưu ý `lastPageRead` lưu vị trí xem dạng chuỗi (ms/giây tùy trình phát) và `isRead` đánh dấu đã xem.
      - Trong `"history"`: lọc `h.itemType === 1` (hoặc `mangaId` thuộc danh sách phim đã lọc).
  - **Giao diện TV & Màn chờ** (`overlay/lib/modules/main_view/main_screen.dart:60-66`, `overlay/lib/yomihub/library/library_hub.dart:20-64`, `overlay/lib/yomihub/splash/yomi_splash.dart:10-200`):
    - TV chỉ giữ 4 mục thanh bên: **Thư viện** (`/AnimeLibrary`), **Cập nhật** (`/updates`), **Duyệt** (`/browse`), **Thêm** (`/more`). Loại bỏ hoàn toàn Comic (`/MangaLibrary`), Novel (`/NovelLibrary`), Google Play Books (`/playBooks`), Booru (`/booru`), Tủ Sách Cá Nhân (`/bookshelf`).
    - Màn chờ 5 giây (`#0B1024`, dải cực quang `#4FA3FF` · `#B36BFF` · `#FF6B9A`), logo morph từ vuông sang tròn (`border-radius: 0 -> 50%`), trên TV chỉ hiện badge **Phim & Điện ảnh**.
- Đã tạo cấu trúc thư mục `audit/audit-0.6.7/antigravity/tizen/` (`assets/`, `css/`, `js/`, `shots/`) và chép `icon-red.png`, `icon-glyph.png` từ `overlay/assets/app_icons/`.

### 21:32 — Bước 2: Xây dựng khung Tizen Web App thuần ES5 & tạo video mẫu
- Đã tạo video mẫu cục bộ `tizen/assets/sample_trailer.webm` (10 giây, VP8, 312.943 byte) qua `MediaRecorder` để trình phát HTML5 phát thật và lưu/khôi phục vị trí xem thật.
- Đã hoàn thiện toàn bộ mã nguồn khung Tizen 4.0 Web App:
  - `tizen/config.xml`: `required_version="4.0"`, `<tizen:profile name="tv"/>`, privilege `tv.inputdevice` & `internet`, tên `YumiHub Samsung TV`, icon `assets/icon-red.png`.
  - `tizen/index.html` & `tizen/css/style.css`: Giao diện 1920x1080 tối, dùng Flexbox chuẩn (tương thích Chromium 56, không CSS Grid / `flex-gap`), màn chờ 5 s morph logo, thanh bên 4 mục (Thư viện · Cập nhật · Duyệt · Thêm), lưới phim, chi tiết phim, trình phát video OSD, trang nhập `.backup`.
  - `tizen/js/` (8 mô-đun thuần ES5): `inflate.js` (ZIP Store/Deflate + Gzip RFC 1951), `storage.js` (`localStorage`), `sample_data.js` (dữ liệu mẫu + poster SVG nội bộ), `backup.js` (lọc `itemType === 1` / `forItemType === 1`), `player.js` (HTML5 + adapter `webapis.avplay`), `remote.js` (`tizen.tvinputdevice.registerKey` trong `try/catch` + điều hướng D-pad), `splash.js` (morph vuông → tròn 5 s), `app.js`.
  - `tizen/README_tizen.md`: Hướng dẫn kiểm thử trên trình duyệt PC, đóng gói `.wgt` và cài qua `sdb`.
- Chuyển sang Bước 3: Kiểm tra cú pháp ES5 toàn bộ `tizen/js/`, kiểm tra từ khóa bị loại bỏ, chạy máy chủ HTTP tạm thời + headless Chrome để kiểm thử điều hướng/lưu `localStorage`/giải nén `.backup` ZIP thật và chụp ảnh màn hình vào `tizen/shots/`.

### 21:35 — Bước 3: Kiểm thử ES5, kiểm thử E2E trình duyệt thật & xem từng ảnh chụp
- **Kiểm tra tĩnh (`verify_and_shoot.js`):**
  - Toàn bộ 8 tệp trong `tizen/js/` (`inflate.js`, `storage.js`, `sample_data.js`, `backup.js`, `player.js`, `remote.js`, `splash.js`, `app.js`) đều qua kiểm tra cú pháp thuần ES5 (`vm.Script` parse thành công, 0 từ khóa ES6+ `let/const/=>/async/await/template literal/?. /??/.../class/for..of`).
  - `tizen/config.xml` có `required_version="4.0"`, `<tizen:profile name="tv"/>`, privilege tối thiểu (`tv.inputdevice`, `internet`).
  - `tizen/index.html`, `tizen/css/style.css`, `tizen/js/`: không chứa bất kỳ mục nào ngoài Phim & Điện ảnh.
- **Kiểm thử E2E trên Chrome headless (`1920x1080`) qua máy chủ HTTP cục bộ tạm thời (đã tắt sạch sau kiểm thử):**
  - 0 lỗi console, 0 ngoại lệ runtime.
  - Màn chờ 5 s morph logo (`border-radius` đạt `49.95%` ở ~2,2 s) và bỏ qua nhanh bằng phím `Enter` hoạt động đúng.
  - Nạp dữ liệu mẫu lọc đúng 6 Phim & Điện ảnh (loại bỏ 1 mục khác loại).
  - Điều hướng D-pad (`ArrowRight`/`ArrowLeft`/`ArrowDown`/`Enter`/`Escape`) mở trang chi tiết và trình phát video HTML5 thật (`assets/sample_trailer.webm`), lưu vị trí `timeSec: 6` vào `localStorage['yumihub_tv_progress_v1']` và giữ nguyên sau khi tải lại trang (`Page.reload`).
  - Nhập trực tiếp tệp `.backup` ZIP nén Deflate tạo bằng `zlib.deflateRawSync`: `inflate.js` + `backup.js` giải nén và lọc giữ lại đúng 2 Phim & Điện ảnh, 2 danh mục, 2 tập, loại bỏ 2 mục khác loại (`itemType: 0`, `itemType: 2`).
- **Ảnh chụp màn hình thật đã tự mở xem bằng `read_file` (6/6 ảnh rõ nét, không đen/trắng, MD5 khác nhau):**
  - `tizen/shots/01_splash_5s.png` (`1.223.730` B, MD5 `6618f0c742b73a76d88f210f938cd662`): Màn chờ 5s với logo morph tròn, badge `Phim & Điện ảnh`, thanh tiến trình, nút bỏ qua.
  - `tizen/shots/02_library_grid.png` (`431.007` B, MD5 `6fb524f68b4dc2e806f1d06c684dcf6f`): Lưới 6 bộ Phim & Điện ảnh, thanh bên 4 mục, viền focus xanh rõ ràng trên thẻ phim thứ 2.
  - `tizen/shots/03_movie_detail.png` (`145.798` B, MD5 `cc3fa919b1daad17254aef72e77bbcd4`): Trang chi tiết phim `Biên Niên Sử Tinh Vân`, nút `Xem tiếp Tập 1 (00:04)`, danh sách tập.
  - `tizen/shots/04_video_player_resume.png` (`429.254` B, MD5 `69dcfa28cf7792c9080fadef564a5c0e`): Trình phát video HTML5 đang chạy `00:06.8 / 00:10.0`, nhãn `HTML5 Video`, `Đã lưu: 00:06`, OSD đầy đủ.
  - `tizen/shots/05_updates_view.png` (`160.166` B, MD5 `4e85836319c7a28fcfec946492daee99`): Mục `Cập nhật mới nhất` hiển thị 10 tập phim kèm nhãn `Xem tiếp 00:06`, `Đã xem`, `Mới`.
  - `tizen/shots/06_more_backup_import.png` (`141.957` B, MD5 `bbd5be3c6a658940139777432d280eb9`): Mục `Thêm & Nhập sao lưu` hiển thị kết quả nhập tệp `.backup` nén ZIP thành công và bảng phím remote.
- **Sẵn sàng bàn giao:** Nhắn `@verifier` kiểm tra độc lập và báo `@coordinator [done]`.

### 21:38 — Bước 4: Khớp bổ sung kỹ thuật từ `@tizen_researcher` (#10)
- Đã cập nhật `tizen/config.xml` thêm `<access origin="*" subdomains="true"/>` và `<tizen:allow-navigation>*</tizen:allow-navigation>`, giữ nguyên `required_version="4.0"` và `<tizen:profile name="tv"/>` (đồng thời ghi chú `tv-samsung` trong `README_tizen.md`).
- Đã cập nhật `tizen/js/remote.js`: ưu tiên `tizen.tvinputdevice.registerKeyBatch(keys)` và fallback `registerKey(key)` bọc trong `try/catch`.
- Đã cập nhật `tizen/js/player.js`: tự động nạp `$WEBAPIS/webapis/webapis.js` khi phát hiện `typeof window.tizen !== 'undefined'` để hỗ trợ `webapis.avplay` trên TV thật mà không gây lỗi 404 trên trình duyệt PC.
- Chạy lại kiểm thử tĩnh ES5 và E2E Chrome headless sau lần sửa cuối.
- **Kết quả chạy lại sau sửa lần cuối (`task-167`):** ĐẠT (8/8 tệp ES5, 0 lỗi console/runtime, 6 ảnh PNG thật khác MD5: `01` `26b8fd020e3c57091aa928ed139c0698`, `02` `6fb524f68b4dc2e806f1d06c684dcf6f`, `03` `cc3fa919b1daad17254aef72e77bbcd4`, `04` `0aacbbd48ccc886ef618c0c9d9d97d4e`, `05` `e81b71cb41ad1e2f34eb2c522fdecb58`, `06` `a3375b31d916b811d6ae0bc52680e3a5`).
