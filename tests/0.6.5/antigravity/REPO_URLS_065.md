# Báo cáo kiểm tra URL Extension Repo & Tình trạng Tiện ích YomiHub 0.6.5

**Tác tử thực hiện:** `@ext_fixer` (Google Antigravity Swarm)  
**Thời gian:** 2026-11-24  
**Working Repository:** `D:\A.I Project\A.I Project - Extension Repo\Kiritokmn - Extension Repo`  
**Tổ chức GitHub:** `YomiHub-Project` (chuyển tiếp từ `kiritokmn1403`)  

---

## 1. Kết quả kiểm tra HTTP thực tế các URL Extension Repo

Đã kiểm tra bằng HTTP HEAD/GET request thực tế đối với tất cả các endpoint thuộc tổ chức mới `YomiHub-Project` và URL cũ `kiritokmn1403`:

| STT | Địa chỉ URL | Trạng thái HTTP | Kích thước / Nội dung | Ghi chú |
|:---:|:---|:---:|:---:|:---|
| 1 | `https://raw.githubusercontent.com/YomiHub-Project/Kiritokmn---Extension-Repo/main/repo/mangayomi/anime.json` | **200 OK** | 33,078 bytes | 47 tiện ích Anime JS (Mangayomi format) |
| 2 | `https://raw.githubusercontent.com/YomiHub-Project/Kiritokmn---Extension-Repo/main/repo/mangayomi/manga.json` | **200 OK** | 26,637 bytes | 38 tiện ích Manga JS (Mangayomi format) |
| 3 | `https://raw.githubusercontent.com/YomiHub-Project/Kiritokmn---Extension-Repo/main/repo/mangayomi/novel.json` | **200 OK** | 81,090 bytes | 116 tiện ích Novel JS (Mangayomi format) |
| 4 | `https://raw.githubusercontent.com/YomiHub-Project/Kiritokmn---Extension-Repo/main/repo/index.json` | **200 OK** | 140,803 bytes | 201 tiện ích JS tổng hợp cả 3 loại (Anime, Manga, Novel) |
| 5 | `https://raw.githubusercontent.com/YomiHub-Project/Kiritokmn---Extension-Repo/main/repo/index.min.json` | **200 OK** | 64,353 bytes | 196 tiện ích APK Aniyomi/Mihon |
| 6 | `https://raw.githubusercontent.com/YomiHub-Project/Kiritokmn---Extension-Repo/main/repo/repo.json` | **200 OK** | 255 bytes | Metadata kho ("Kiritokmn Extension Repo") |
| 7 | `https://raw.githubusercontent.com/YomiHub-Project/Kiritokmn---Extension-Repo/main/repo/anime/index.min.json` | **200 OK** | 13,969 bytes | Chỉ mục APK Anime Aniyomi |
| 8 | `https://raw.githubusercontent.com/YomiHub-Project/Kiritokmn---Extension-Repo/main/repo/anime/repo.json` | **200 OK** | 269 bytes | Metadata kho Anime APK |
| 9 | `https://raw.githubusercontent.com/YomiHub-Project/Kiritokmn---Extension-Repo/main/repo/manga/index.json` | **200 OK** | 24,761 bytes | Chỉ mục APK Manga Mihon |
| 10 | `https://raw.githubusercontent.com/YomiHub-Project/Kiritokmn---Extension-Repo/main/repo/manga/index.min.json` | **200 OK** | 12,030 bytes | Chỉ mục rút gọn APK Manga Mihon |
| 11 | `https://raw.githubusercontent.com/YomiHub-Project/Kiritokmn---Extension-Repo/main/repo/novel/index.json` | **200 OK** | 78,214 bytes | Chỉ mục APK Novel / LNReader |
| 12 | `https://raw.githubusercontent.com/YomiHub-Project/Kiritokmn---Extension-Repo/main/repo/novel/index.min.json` | **200 OK** | 38,356 bytes | Chỉ mục rút gọn APK Novel / LNReader |
| 13 | `https://raw.githubusercontent.com/YomiHub-Project/Kiritokmn---Extension-Repo/main/repo/plugins.min.json` | **200 OK** | 43,375 bytes | Chỉ mục tiện ích LNReader plugin format |
| 14 | `https://raw.githubusercontent.com/YomiHub-Project/Kiritokmn---Extension-Repo/main/repo/plugin.json` | **200 OK** | 100,245 bytes | Chỉ mục tiện ích vBook / LeechText format |
| 15 | `https://raw.githubusercontent.com/kiritokmn1403/Kiritokmn---Extension-Repo/main/repo/mangayomi/anime.json` | **200 OK** | 33,078 bytes | GitHub tự động chuyển hướng từ kiritokmn1403 |
| 16 | `https://raw.githubusercontent.com/kiritokmn1403/Kiritokmn---Extension-Repo/main/repo/mangayomi/manga.json` | **200 OK** | 26,637 bytes | GitHub tự động chuyển hướng từ kiritokmn1403 |
| 17 | `https://raw.githubusercontent.com/kiritokmn1403/Kiritokmn---Extension-Repo/main/repo/mangayomi/novel.json` | **200 OK** | 81,090 bytes | GitHub tự động chuyển hướng từ kiritokmn1403 |
| 18 | `https://raw.githubusercontent.com/kiritokmn1403/Kiritokmn---Extension-Repo/main/repo/index.json` | **200 OK** | 140,803 bytes | GitHub tự động chuyển hướng từ kiritokmn1403 |
| 19 | `https://raw.githubusercontent.com/kiritokmn1403/Kiritokmn---Extension-Repo/main/repo/index.min.json` | **200 OK** | 64,353 bytes | GitHub tự động chuyển hướng từ kiritokmn1403 |
| 20 | `https://raw.githubusercontent.com/kiritokmn1403/Kiritokmn---Extension-Repo/main/repo/repo.json` | **200 OK** | 255 bytes | GitHub tự động chuyển hướng từ kiritokmn1403 |

**Kết luận HTTP:** 100% URL đều tồn tại và trả về HTTP 200 OK trên máy chủ GitHub. Không có URL nào bị 404 hay chuyển hướng hỏng.

---

## 2. Nguyên nhân các lỗi trong Log 14

### 2.1. Lỗi: `Thêm kho tiện ích thất bại hoặc không đọc được tiện ích nào: https://raw.githubusercontent.com/YomiHub-Project/Kiritokmn---Extension-Repo/main/repo/mangayomi/anime.json · .../manga.json · .../novel.json`
- **Nguyên nhân cốt lõi:** Người dùng (hoặc script test) đã dán nguyên văn một chuỗi ghi chú chứa ký tự dấu chấm ở giữa (` · `) và dấu ba chấm (`...`) vào ô nhập URL "Thêm kho" trong giao diện:
  `"https://raw.githubusercontent.com/YomiHub-Project/Kiritokmn---Extension-Repo/main/repo/mangayomi/anime.json · .../manga.json · .../novel.json"`
- Chuỗi này không phải là một URL đơn lẻ hợp lệ, khiến hàm `Uri.tryParse` và bộ kiểm tra định dạng URL từ chối, sinh ra log lỗi `Thêm kho tiện ích thất bại...` với nội dung nguyên văn chuỗi đã nhập.

### 2.2. Lỗi: `Kho tiện ích chưa xác minh hoặc 0 tiện ích: .../repo/index.min.json`
- **Nguyên nhân:** Tệp `repo/index.min.json` tại thư mục gốc là chỉ mục dành cho **APK Aniyomi / Mihon** (`pkg: eu.kanade.tachiyomi.*`).
- Khi chạy trên Windows (hoặc môi trường không có JVM/extension-server), YomiHub không thực thi được các tiện ích APK Android, dẫn tới bộ đếm tiện ích khả dụng trả về `0`, kích hoạt cảnh báo `Kho tiện ích chưa xác minh hoặc 0 tiện ích`.

### 2.3. Lỗi: `Kho tiện ích chưa xác minh hoặc 0 tiện ích: .../repo/index.json`
- **Nguyên nhân:** Tệp `repo/index.json` chứa 201 tiện ích JavaScript của Mangayomi/YomiHub. Khi nạp kho thông qua `ExtensionStoreService.fetchStore`, do không có định dạng `index_v2` trong `repo.json`, hàm `_parseLegacyJsonStore` được gọi. Tuy nhiên, `_parseLegacyJsonStore` chỉ bóc tách các nguồn có trường `pkg` (APK) hoặc `.aix` (Aidoku), dẫn đến trả về danh sách trống trước khi tầng fallback của `fetchSourcesList` kịp đồng bộ vào cơ sở dữ liệu Isar. Khi giao diện làm mới đồng thời (`_refreshAll()`), hàm đếm kiểm tra thấy `total == 0` và ghi cảnh báo.

---

## 3. Danh mục URL chính xác được khuyến nghị cho YomiHub-Project

Để YomiHub hoạt động ổn định và tối ưu nhất theo từng nền tảng và mục đích sử dụng, các URL chuẩn dưới tổ chức `YomiHub-Project` gồm:

### 3.1. Dành cho Mangayomi / YomiHub (JavaScript engine – Đa nền tảng: Android + Windows)
1. **Kho tổng hợp (khuyến nghị dùng chung cho cả Anime, Manga, Novel):**
   ```text
   https://raw.githubusercontent.com/YomiHub-Project/Kiritokmn---Extension-Repo/main/repo/index.json
   ```
   *(Bao gồm đầy đủ 201 tiện ích JavaScript cho cả 3 mục Duyệt)*

2. **Kho tách riêng từng loại hình (dành cho mục Duyệt tương ứng):**
   - **Phim & Điện ảnh (Anime - 47 nguồn):**
     ```text
     https://raw.githubusercontent.com/YomiHub-Project/Kiritokmn---Extension-Repo/main/repo/mangayomi/anime.json
     ```
   - **Truyện tranh (Manga - 38 nguồn):**
     ```text
     https://raw.githubusercontent.com/YomiHub-Project/Kiritokmn---Extension-Repo/main/repo/mangayomi/manga.json
     ```
   - **Tiểu thuyết (Novel - 116 nguồn):**
     ```text
     https://raw.githubusercontent.com/YomiHub-Project/Kiritokmn---Extension-Repo/main/repo/mangayomi/novel.json
     ```

### 3.2. Dành cho Aniyomi / Mihon (APK format – Chỉ dành cho Android)
- **Kho tổng hợp APK:**
  ```text
  https://raw.githubusercontent.com/YomiHub-Project/Kiritokmn---Extension-Repo/main/repo/index.min.json
  ```
- **Kho Anime APK:**
  ```text
  https://raw.githubusercontent.com/YomiHub-Project/Kiritokmn---Extension-Repo/main/repo/anime/index.min.json
  ```
- **Kho Manga APK:**
  ```text
  https://raw.githubusercontent.com/YomiHub-Project/Kiritokmn---Extension-Repo/main/repo/manga/index.min.json
  ```
- **Kho Novel APK:**
  ```text
  https://raw.githubusercontent.com/YomiHub-Project/Kiritokmn---Extension-Repo/main/repo/novel/index.min.json
  ```

### 3.3. Dành cho LNReader / IReader plugins & vBook
- **LNReader plugins:**
  ```text
  https://raw.githubusercontent.com/YomiHub-Project/Kiritokmn---Extension-Repo/main/repo/plugins.min.json
  ```
- **vBook plugins:**
  ```text
  https://raw.githubusercontent.com/YomiHub-Project/Kiritokmn---Extension-Repo/main/repo/plugin.json
  ```

---

## 4. Tình trạng kiểm tra và sửa lỗi các nguồn Anime

### 4.1. Nguồn Anime47
- **Hiện tượng trong log cũ (15/11/2026):** Cảnh báo `HTTP 404 HTML: máy chủ trả về trang HTML thay vì dữ liệu` khi tìm kiếm/lọc.
- **Tình trạng mã nguồn hiện tại:**
  - Tên miền chính: `https://anime47.best`.
  - API endpoint: `https://animevui.com/api` (hoạt động tốt với HTTP 200).
  - Tìm kiếm: endpoint `/search/full/?keyword=<q>&page=<p>` trả về dữ liệu JSON hợp lệ.
  - Lọc thể loại: đã chuẩn hóa dùng tham số `?genres=<id>` thông qua bảng mã `A47_GENRE_IDS`.
- **Kết quả kiểm thử tự động:**
  - `node .build/test/anime47.mjs`: **PASS** (popular✓ search✓ detail✓ chapters✓ videos✓).
  - `node tools/test/one.mjs anime47`: **PASS** (lấy đủ 20 phim đề xuất, 20 kết quả tìm kiếm, chi tiết phim, 8 tập phim và stream URL).

### 4.2. Nguồn AVSub – AnimeVietsub
- **Hiện tượng trong log (24/11/2026):** `CLOUDFLARE: Trang AnimeVietsub yêu cầu xác minh. Mở nguồn bằng WebView trong ứng dụng để tiếp tục.`
- **Tình trạng mã nguồn hiện tại:**
  - Nguồn hỗ trợ cơ chế tự động chuyển tên miền dự phòng (`BACKUP_DOMAINS` trong `config.js` và `AVS_MIRRORS` trong `sources-yomihub/avsub.js`).
  - Kiểm tra thực tế danh sách tên miền:
    * `animevietsub.bid`: Không phân giải được DNS (đã dừng hoạt động).
    * `animevietsub.tv`, `animevietsub.nl`: Bị chặn / lỗi TLS kết nối.
    * `animevsub.co.uk`: **Hoạt động tốt, HTTP 200 OK** (Nội dung HTML đầy đủ 464 KB, tiêu đề "AnimeHay | Anime Vietsub").
  - Khi tên miền chính `animevsub.co.uk` được ưu tiên đầu danh sách, hệ thống kết nối thẳng thành công và lấy danh sách phim bình thường.
  - Trường hợp trang gặp Cloudflare challenge, tiện ích đã có cơ chế xử lý chuẩn theo quy tắc dự án: không can thiệp giải CAPTCHA tự động, mà bắt lỗi và báo người dùng mở WebView trong ứng dụng để xác thực tự nhiên.
- **Kết quả kiểm thử tự động:**
  - `node .build/test/avsubanimevietsub.mjs`: **PASS** (popular✓ search✓ detail✓ chapters✓ videos✓).
  - `node tools/test/one.mjs avsubanimevietsub`: **PASS** (lấy đủ 20 phim đề xuất, 10 kết quả tìm kiếm, chi tiết phim Đảo Hải Tặc, 2210 tập phim và luồng video m3u8).
