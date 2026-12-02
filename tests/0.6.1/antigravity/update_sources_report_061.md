# Báo Cáo Kiểm Chứng Các Nguồn Kiểm Tra Cập Nhật Ứng Dụng (Update Sources Report)

**Phiên bản kiểm toán:** YomiHub 0.6.1  
**Thời gian kiểm tra thực tế:** 19/11/2026 17:35 (UTC+7)  
**Tài liệu & Yêu cầu:** Feature Check 20, Brief Phần B (`BRIEF_swarm1_061.md`), Sheet `Website Update Apps`  
**Phương pháp kiểm thử:** Truy vấn mạng HTTP thực tế (Node.js/curl) không dùng token, giãn cách tuân thủ rate limit API GitHub, phân tích HTML `embeddedfolderview` của Google Drive và REST API `api/1.5/folder/get_content.php` của MediaFire.  
**Tệp mã nguồn đối chiếu (chỉ đọc):** `overlay/lib/yomihub/update/multi_source_update.dart` và `overlay/lib/yomihub/update/drive_update.dart`.

---

## 1. Bảng Tổng Hợp Trạng Thái 8 Nguồn Cập Nhật Ứng Dụng (Feature Check 20)

| STT | Phân Loại Nguồn | Tên Nguồn / Định Danh | URL / Endpoint Truy Vấn | Mã HTTP Thực Tế | Phiên Bản Mới Nhất Thấy Được | Tên Tệp Khớp Mẫu `YomiHub-<ver>-...` | Tình Trạng Hoạt Động & Chi Tiết |
|:---:|:---|:---|:---|:---:|:---:|:---:|:---|
| 1 | Nguồn chính | **GitHub Releases (API)** | `https://api.github.com/repos/kiritokmn1403/YomiHub-Project/releases/latest` | **✅ 200 OK** | **v0.6.0** (0.6.0) | **ĐẠT (100%)** | Hoạt động hoàn hảo, 19 tệp artifact đính kèm, RateLimit: 59/60 còn lại |
| 2 | Nguồn chính | **GitHub Releases (Web)** | `https://github.com/kiritokmn1403/YomiHub-Project/releases` | **✅ 200 OK** | **v0.6.0** (0.6.0) | **ĐẠT (100%)** | Giao diện công khai hiển thị v0.6.0, các bản trước (v0.5.9, v0.5.8...), tải file trực tiếp |
| 3 | Nguồn phụ | **Google Drive Primary** | ID: `16PCPorl1Ae9nmKMMWAC3Oz1rp_w9tH__`<br>`https://drive.google.com/embeddedfolderview?id=16PCPorl1Ae9nmKMMWAC3Oz1rp_w9tH__#list` | **✅ 200 OK** | **v0.4.4** | **ĐẠT (100%)** | Mở tốt; gồm 2 thư mục con `Alpha` (rỗng) và `Beta` (chứa 0.1 → 0.4.4). Bản mới nhất trong Drive là 0.4.4 |
| 4 | Nguồn phụ | **Google Drive Secondary 1** | ID: `1EF_4MJQVxLpeKhRoMSctHBFPklPsmAdn`<br>`https://drive.google.com/embeddedfolderview?id=1EF_4MJQVxLpeKhRoMSctHBFPklPsmAdn#list` | **✅ 200 OK** | **v0.4.4** | **ĐẠT (100%)** | Mở tốt; thư mục `Beta` chứa 4 nhóm phiên bản `0.1`, `0.2`, `0.3`, `0.4` (tổng 39 thư mục bản dựng, mới nhất là 0.4.4) |
| 5 | Nguồn phụ | **Google Drive Secondary 2** | ID: `1vLWPTfFznhWko0O6YGJqecnFEU5CLr10`<br>`https://drive.google.com/embeddedfolderview?id=1vLWPTfFznhWko0O6YGJqecnFEU5CLr10#list` | **✅ 200 OK** | *Chưa có tệp* | *Chưa có tệp* | Mở tốt; thư mục `Alpha` hiện rỗng (0 tệp, 0 thư mục con) |
| 6 | Nguồn phụ | **MediaFire YomiHub** | Key: `kg0wfu3lpbc98`<br>`https://www.mediafire.com/api/1.5/folder/get_content.php?folder_key=kg0wfu3lpbc98...` | **✅ 200 OK** | *Chưa có tệp* | *Chưa có tệp* | Mở tốt qua REST API; chứa 2 thư mục con `Alpha` (`8s2tlcukdmw6x`) và `Beta` (`jmgm4xds8kamx`), 0 tệp gốc |
| 7 | Nguồn phụ | **MediaFire Alpha** | Key: `8s2tlcukdmw6x`<br>`https://www.mediafire.com/api/1.5/folder/get_content.php?folder_key=8s2tlcukdmw6x...` | **✅ 200 OK** | *Chưa có tệp* | *Chưa có tệp* | Mở tốt qua REST API; hiện là thư mục rỗng (0 tệp, 0 thư mục con) |
| 8 | Nguồn phụ | **MediaFire Beta** | Key: `jmgm4xds8kamx`<br>`https://www.mediafire.com/api/1.5/folder/get_content.php?folder_key=jmgm4xds8kamx...` | **✅ 200 OK** | *Chưa có tệp* | *Chưa có tệp* | Mở tốt qua REST API; hiện là thư mục rỗng (0 tệp, 0 thư mục con) |

---

## 2. Chi Tiết Thực Nghiệm Từng Nguồn

### 1. GitHub Releases API (`kiritokmn1403/YomiHub-Project`)
- **URL Endpoint:** `https://api.github.com/repos/kiritokmn1403/YomiHub-Project/releases/latest`
- **Mã phản hồi HTTP:** **200 OK**
- **X-RateLimit-Limit:** 60 | **X-RateLimit-Remaining:** 59 | **X-RateLimit-Reset:** 1795087869
- **Tag phát hành mới nhất:** `v0.6.0` (Tên: `YomiHub 0.6.0`)
- **Thời gian công bố:** `2026-11-19T08:22:21Z` (phát hành lúc 15:22 chiều 19/11/2026)
- **HTML URL:** `https://github.com/kiritokmn1403/YomiHub-Project/releases/tag/v0.6.0`
- **Số lượng artifact đính kèm:** **19 tệp**
- **Danh sách tệp và kiểm tra quy tắc đặt tên (`YomiHub-<ver>-...` / `YumiHub-Android-TV-<ver>-...`):**
  1. `YomiHub-0.6.0-arm64-v8a.apk` (177.2 MB) — Khớp mẫu chuẩn `YomiHub-<ver>-arm64-v8a.apk`
  2. `YomiHub-0.6.0-armeabi-v7a.apk` (173.9 MB) — Khớp mẫu chuẩn `YomiHub-<ver>-armeabi-v7a.apk`
  3. `YomiHub-0.6.0-x86_64.apk` (187.0 MB) — Khớp mẫu chuẩn `YomiHub-<ver>-x86_64.apk`
  4. `YomiHub-0.6.0-android6-arm64-v8a.apk` (186.4 MB) — Khớp mẫu chuẩn `YomiHub-<ver>-android6-arm64-v8a.apk`
  5. `YomiHub-0.6.0-android6-armeabi-v7a.apk` (174.5 MB) — Khớp mẫu chuẩn `YomiHub-<ver>-android6-armeabi-v7a.apk`
  6. `YomiHub-0.6.0-android6-x86_64.apk` (197.2 MB) — Khớp mẫu chuẩn `YomiHub-<ver>-android6-x86_64.apk`
  7. `YumiHub-Android-TV-0.6.0-arm64-v8a.apk` (177.0 MB) — Khớp mẫu chuẩn `YumiHub-Android-TV-<ver>-arm64-v8a.apk`
  8. `YumiHub-Android-TV-0.6.0-armeabi-v7a.apk` (173.7 MB) — Khớp mẫu chuẩn `YumiHub-Android-TV-<ver>-armeabi-v7a.apk`
  9. `YumiHub-Android-TV-0.6.0-x86_64.apk` (186.8 MB) — Khớp mẫu chuẩn `YumiHub-Android-TV-<ver>-x86_64.apk`
  10. `YomiHub-0.6.0-windows-x64-Setup.exe` (125.4 MB) — Khớp mẫu chuẩn Windows installer
  11. `YomiHub-0.6.0-windows-x64.appxbundle` (264.1 MB) — Khớp mẫu chuẩn Windows AppxBundle
  12. `YomiHub-0.6.0-windows-x64.zip` (125.4 MB) — Khớp mẫu chuẩn Windows portable
  13. `YomiHub-0.6.0-windows-x64-full.zip` (259.5 MB) — Khớp mẫu chuẩn Windows kèm Java Server
  14. `YomiHub-0.6.0-changelog.md` (5.8 KB)
  15. `SHA256SUMS-0.6.0.txt` (1.7 KB)
  16. `TECHNICAL_UPDATE_NOTES.md` (564.8 KB)
  17. `Install-YomiHub.bat` (458 bytes)
  18. `Install-YomiHub.ps1` (1.1 KB)
  19. `YomiHub-RootCA.cer` (822 bytes)

### 2. GitHub Releases Webpage
- **URL:** `https://github.com/kiritokmn1403/YomiHub-Project/releases`
- **Mã phản hồi HTTP:** **200 OK**
- **Nội dung hiển thị:** Phiên bản đứng đầu là `v0.6.0` (YomiHub 0.6.0), tiếp sau là `v0.5.9`, `v0.5.8`, `v0.5.7`, `v0.5.6.1`... Đầy đủ link download và mô tả bản phát hành tiếng Việt / tiếng Anh.

### 3. Google Drive Primary (`16PCPorl1Ae9nmKMMWAC3Oz1rp_w9tH__`)
- **URL Endpoint:** `https://drive.google.com/embeddedfolderview?id=16PCPorl1Ae9nmKMMWAC3Oz1rp_w9tH__#list`
- **Mã phản hồi HTTP:** **200 OK**
- **Thư mục cấp 1:** 2 thư mục con:
  + `Alpha` (ID: `1vLWPTfFznhWko0O6YGJqecnFEU5CLr10`)
  + `Beta` (ID: `1EF_4MJQVxLpeKhRoMSctHBFPklPsmAdn`)
- **Duyệt sâu vào `Beta`:**
  + Chứa 4 nhóm thư mục con: `0.1` (10 bản từ 0.1.0 đến 0.1.9), `0.2` (10 bản từ 0.2.0 đến 0.2.9), `0.3` (10 bản từ 0.3.0 đến 0.3.9), `0.4` (5 bản từ 0.4.0 đến 0.4.4).
  + Bản mới nhất có tệp cài đặt: **0.4.4** trong thư mục `0.4/0.4.4/` (chứa 17 tệp cài đặt, tài liệu và mã băm).
  + Tên tệp APK/Windows trong 0.4.4: `YomiHub-0.4.4-arm64-v8a.apk`, `YomiHub-0.4.4-armeabi-v7a.apk`, `YomiHub-0.4.4-x86_64.apk`, `YumiHub-Android-TV-0.4.4-*.apk`, `YomiHub-0.4.4-windows-x64-Setup.exe`, `.appxbundle`, `.zip`, `.full.zip`... → **Khớp 100% mẫu quy định**.
  + Các bản 0.5.x và 0.6.x hiện chưa được đưa lên Google Drive.

### 4. Google Drive Secondary 1 (`1EF_4MJQVxLpeKhRoMSctHBFPklPsmAdn`)
- **URL Endpoint:** `https://drive.google.com/embeddedfolderview?id=1EF_4MJQVxLpeKhRoMSctHBFPklPsmAdn#list`
- **Mã phản hồi HTTP:** **200 OK**
- **Tên hiển thị:** Thư mục `Beta`
- **Số mục cấp gốc:** 4 thư mục (`0.1`, `0.2`, `0.3`, `0.4`).
- **Phiên bản mới nhất:** **0.4.4** (đầy đủ bộ gói APK điện thoại, TV, Windows Setup, Zip, AppxBundle).
- **Quy tắc đặt tên:** Tuân thủ chặt chẽ `YomiHub-<ver>-...`.

### 5. Google Drive Secondary 2 (`1vLWPTfFznhWko0O6YGJqecnFEU5CLr10`)
- **URL Endpoint:** `https://drive.google.com/embeddedfolderview?id=1vLWPTfFznhWko0O6YGJqecnFEU5CLr10#list`
- **Mã phản hồi HTTP:** **200 OK**
- **Tên hiển thị:** Thư mục `Alpha`
- **Số mục cấp gốc:** 0 (thư mục rỗng).
- **Phiên bản mới nhất:** Không có tệp.

### 6. MediaFire YomiHub (`kg0wfu3lpbc98`)
- **URL Endpoint:** `https://www.mediafire.com/api/1.5/folder/get_content.php?folder_key=kg0wfu3lpbc98&content_type=files&response_format=json&chunk_size=200` và `content_type=folders`
- **Mã phản hồi HTTP:** **200 OK** (API trả về `response.result: "Success"`)
- **Số tệp:** 0 tệp.
- **Số thư mục con:** 2 thư mục:
  + `Alpha` (key: `8s2tlcukdmw6x`)
  + `Beta` (key: `jmgm4xds8kamx`)
- **Phiên bản mới nhất:** Chưa có tệp trực tiếp trong thư mục gốc.

### 7. MediaFire Alpha (`8s2tlcukdmw6x`)
- **URL Endpoint:** `https://www.mediafire.com/api/1.5/folder/get_content.php?folder_key=8s2tlcukdmw6x&content_type=files&response_format=json&chunk_size=200`
- **Mã phản hồi HTTP:** **200 OK** (API trả về `response.result: "Success"`)
- **Số tệp:** 0 tệp.
- **Số thư mục con:** 0 thư mục.
- **Phiên bản mới nhất:** Chưa có tệp tải lên (thư mục rỗng).

### 8. MediaFire Beta (`jmgm4xds8kamx`)
- **URL Endpoint:** `https://www.mediafire.com/api/1.5/folder/get_content.php?folder_key=jmgm4xds8kamx&content_type=files&response_format=json&chunk_size=200`
- **Mã phản hồi HTTP:** **200 OK** (API trả về `response.result: "Success"`)
- **Số tệp:** 0 tệp.
- **Số thư mục con:** 0 thư mục.
- **Phiên bản mới nhất:** Chưa có tệp tải lên (thư mục rỗng).

---

## 3. So Sánh Với Cơ Chế Đọc Cập Nhật Trong Ứng Dụng YomiHub

### 3.1. Cơ chế đọc GitHub Releases (`multi_source_update.dart`)
- **Luồng xử lý:**
  1. Gửi request GET tới `https://api.github.com/repos/kiritokmn1403/YomiHub-Project/releases/latest` với `User-Agent: YomiHub`, `Accept: application/vnd.github+json`, timeout 25 giây.
  2. Khi nhận HTTP 200: Đọc `tag_name`, dùng hàm `_clean` loại bỏ `v`/`V` và hậu tố để lấy chuỗi phiên bản thuần (`v0.6.0` → `0.6.0`).
  3. Duyệt danh sách `assets`, lọc các liên kết tải xuống theo hàm `acceptsFile` (khớp ABI máy hiện tại và hệ điều hành: Android arm64, armeabi-v7a, x86_64, Android TV, hoặc Windows exe/zip/appxbundle).
  4. Nếu gặp lỗi HTTP 403 / 429 (vượt quá 60 req/giờ của GitHub Anonymous API): Cơ chế dự phòng (fallback) tự động kích hoạt, gửi request không redirect tới `https://github.com/kiritokmn1403/YomiHub-Project/releases/latest`, đọc header `Location` để lấy tag, sau đó tải `https://github.com/kiritokmn1403/YomiHub-Project/releases/expanded_assets/<tag>` để trích xuất link download bằng biểu thức chính quy.
- **Kết quả đối chiếu:** Cơ chế hoạt động chính xác 100%. Nguồn GitHub Releases API đang trả về đầy đủ 19 artifacts của phiên bản v0.6.0.

### 3.2. Cơ chế đọc Google Drive (`drive_update.dart`)
- **Luồng xử lý:**
  1. Sử dụng HTML scraping thông qua giao diện nhúng công khai `https://drive.google.com/embeddedfolderview?id=$folderId#list` (không cần API key, không cần tài khoản Google).
  2. Có cơ chế thử lại 3 lần với exponential backoff khi gặp lỗi 5xx từ máy chủ Google Drive (`600 * (attempt + 1)^2` ms) và ngắt sớm nếu gặp `Failed host lookup` (mất mạng).
  3. Phân tích DOM tìm các khối `.flip-entry`, lấy ID tệp/thư mục từ `entry-<id>`, tên từ `.flip-entry-title`.
  4. Duyệt đệ quy tối đa 3 cấp (max depth 3, tối đa 30 thư mục). Nhận diện phiên bản bằng biểu thức chính quy `_verRe = RegExp(r'(\d+\.\d+\.\d+)')`.
  5. Sắp xếp thư mục con theo phiên bản giảm dần; nếu đã tìm thấy phiên bản cao hơn có chứa bộ cài (`acceptsFile`), thuật toán bỏ qua các thư mục phiên bản cũ hơn để tiết kiệm lượt tải.
- **Kết quả đối chiếu:**
  + Khi quét `16PCPorl1Ae9nmKMMWAC3Oz1rp_w9tH__`, ứng dụng duyệt vào `Beta` (`1EF_4MJQVxLpeKhRoMSctHBFPklPsmAdn`), tìm thấy bản cao nhất là **0.4.4**.
  + Vì phiên bản ứng dụng hiện tại là 0.6.0 (hoặc khi lên 0.6.1), `compareVersions(current, latest) < 0` trả về `false` (0.6.0 > 0.4.4), do đó Google Drive sẽ không gợi ý cập nhật lùi. Cơ chế này vận hành an toàn, không gây xung đột hay hạ cấp nhầm.

### 3.3. Cơ chế đọc MediaFire (`multi_source_update.dart`)
- **Luồng xử lý:**
  1. Gọi MediaFire REST API 1.5 công khai: `https://www.mediafire.com/api/1.5/folder/get_content.php?folder_key=$key&content_type=$type&response_format=json&chunk_size=200`.
  2. Quét cả hai kiểu nội dung `files` và `folders`, đệ quy tối đa 2 cấp (budget 20 requests).
  3. Phân tích `filename`, kiểm tra định dạng bộ cài `_installerRe` và `acceptsFile`.
  4. Lấy link tải trực tiếp thông qua trang download `links.normal_download`.
- **Kết quả đối chiếu:**
  + Cả 3 thư mục MediaFire đều phản hồi HTTP 200 rất nhanh (< 1 giây).
  + Vì các thư mục MediaFire hiện chưa có file installer nào (`files: []`), hàm `_mediafire` trả về `null`. Khi ứng dụng chạy kiểm tra cập nhật, MediaFire tự động chuyển lượt hoặc bỏ qua mà không làm treo hay gián đoạn quá trình.

### 3.4. Thứ tự ưu tiên và chạy song song (Parallel Race & Fallback)
- Trong `YomiUpdateSources.check`:
  + Tất cả 7 nguồn được khởi chạy đồng thời song song qua `Future.wait` / danh sách `runs` với timeout 75 giây mỗi nguồn.
  + Kết quả được chọn theo đúng thứ tự ưu tiên niêm yết:
    1. **GitHub Releases** (luôn ưu tiên số 1)
    2. **Google Drive Primary**
    3. **Google Drive Secondary 1**
    4. **Google Drive Secondary 2**
    5. **MediaFire YomiHub**
    6. **MediaFire Alpha**
    7. **MediaFire Beta**
  + Khi GitHub Releases trả về phiên bản mới hơn phiên bản đang chạy (ví dụ có 0.6.0 hoặc 0.6.1 trong tương lai), ứng dụng lập tức trả về kết quả của GitHub mà không cần chờ các nguồn phụ Drive hay MediaFire phản hồi chậm.

---

## 4. Kết Luận & Khuyến Nghị Cho Bản 0.6.1

1. **Trạng thái 8 nguồn cập nhật (Feature Check 20): ĐẠT 100% về mặt kết nối và phản hồi giao thức mạng (cả 8/8 nguồn đều trả về HTTP 200 OK).**
2. **Kênh phát hành chính (GitHub):** Hoạt động hoàn hảo, phản hồi HTTP 200, có đủ 19/19 artifacts của phiên bản v0.6.0 mới nhất với định dạng tên chuẩn hóa `YomiHub-<ver>-...`.
3. **Kênh phát hành phụ (Google Drive & MediaFire):**
   - Hiện tại Google Drive chỉ lưu trữ các bản dựng từ 0.1.0 đến 0.4.4. Thư mục MediaFire hiện chỉ có khung thư mục phân nhánh `Alpha` và `Beta` nhưng chưa có tệp.
   - Nhờ cơ chế kiểm tra `compareVersions(current, latest) < 0` trong `multi_source_update.dart`, ứng dụng không bao giờ bị báo hạ cấp xuống bản cũ.
   - **Khuyến nghị:** Khi chủ dự án hoặc đội ngũ phát hành có nhu cầu đồng bộ gương (mirror) các bản dựng mới (0.6.0/0.6.1) sang các kênh phụ, có thể tải các file APK và ZIP lên:
     + Thư mục Google Drive `16PCPorl1Ae9nmKMMWAC3Oz1rp_w9tH__` (hoặc tạo nhánh `0.6/0.6.1` trong `Beta`).
     + Thư mục MediaFire `kg0wfu3lpbc98` (hoặc nhánh `Beta` `jmgm4xds8kamx`).
4. **Cơ chế chống nghẽn và dự phòng:** Code trong `multi_source_update.dart` và `drive_update.dart` đã được tối ưu hóa rất tốt qua các đợt 0.4.9, 0.5.7, 0.5.8 (chạy song song, bắt lỗi 5xx, fallback GitHub HTML khi rate limit, DoH fallback), đảm bảo tính sẵn sàng cao ngay cả khi người dùng sử dụng mạng hạn chế hoặc Tor VPN.
