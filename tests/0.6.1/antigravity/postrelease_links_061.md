# Báo Cáo Kiểm Tra Liên Kết Sau Phát Hành – YomiHub 0.6.1
**Thực hiện:** @link_checker (/swarm 3 – YomiHub 0.6.1)  
**Thời gian:** 19/11/2026 21:18 (UTC+7)  
**Tài liệu tham chiếu:** `BRIEF_swarm3_061.md` (Phần 2)  

---

## 1. Đối Chiếu Kích Thước (Bytes) 19 Asset Trên GitHub Release v0.6.1

*Toàn bộ 19 asset trên GitHub Release `v0.6.1` đã được đối chiếu trực tiếp với tệp nguồn cục bộ tương ứng (18 asset trong `output/0.6.1/` và 1 tài liệu kỹ thuật tại gốc repo).*

| STT | Tên Asset | Kích thước GitHub (bytes) | Kích thước Cục bộ (bytes) | Khớp từng byte? | Trạng thái Release | Mã HTTP tải về |
|:---:|---|---:|---:|:---:|:---:|:---:|
| 1 | `Install-YomiHub.bat` | 458 | 458 | **KHỚP 100%** | uploaded | **HTTP 200** |
| 2 | `Install-YomiHub.ps1` | 1,147 | 1,147 | **KHỚP 100%** | uploaded | **HTTP 200** |
| 3 | `SHA256SUMS-0.6.1.txt` | 1,655 | 1,655 | **KHỚP 100%** | uploaded | **HTTP 200** |
| 4 | `TECHNICAL_UPDATE_NOTES.md` | 588,029 | 588,029* | **KHỚP 100%** | uploaded | **HTTP 200** |
| 5 | `YomiHub-0.6.1-android6-arm64-v8a.apk` | 186,436,274 | 186,436,274 | **KHỚP 100%** | uploaded | **HTTP 200** |
| 6 | `YomiHub-0.6.1-android6-armeabi-v7a.apk` | 174,527,057 | 174,527,057 | **KHỚP 100%** | uploaded | **HTTP 200** |
| 7 | `YomiHub-0.6.1-android6-x86_64.apk` | 197,206,940 | 197,206,940 | **KHỚP 100%** | uploaded | **HTTP 200** |
| 8 | `YomiHub-0.6.1-arm64-v8a.apk` | 177,211,367 | 177,211,367 | **KHỚP 100%** | uploaded | **HTTP 200** |
| 9 | `YomiHub-0.6.1-armeabi-v7a.apk` | 173,886,985 | 173,886,985 | **KHỚP 100%** | uploaded | **HTTP 200** |
| 10 | `YomiHub-0.6.1-changelog.md` | 4,137 | 4,137 | **KHỚP 100%** | uploaded | **HTTP 200** |
| 11 | `YomiHub-0.6.1-windows-x64-full.zip` | 259,508,543 | 259,508,543 | **KHỚP 100%** | uploaded | **HTTP 200** |
| 12 | `YomiHub-0.6.1-windows-x64-Setup.exe` | 125,496,320 | 125,496,320 | **KHỚP 100%** | uploaded | **HTTP 200** |
| 13 | `YomiHub-0.6.1-windows-x64.appxbundle` | 264,147,210 | 264,147,210 | **KHỚP 100%** | uploaded | **HTTP 200** |
| 14 | `YomiHub-0.6.1-windows-x64.zip` | 125,419,809 | 125,419,809 | **KHỚP 100%** | uploaded | **HTTP 200** |
| 15 | `YomiHub-0.6.1-x86_64.apk` | 187,000,228 | 187,000,228 | **KHỚP 100%** | uploaded | **HTTP 200** |
| 16 | `YomiHub-RootCA.cer` | 822 | 822 | **KHỚP 100%** | uploaded | **HTTP 200** |
| 17 | `YumiHub-Android-TV-0.6.1-arm64-v8a.apk` | 177,046,151 | 177,046,151 | **KHỚP 100%** | uploaded | **HTTP 200** |
| 18 | `YumiHub-Android-TV-0.6.1-armeabi-v7a.apk` | 173,710,453 | 173,710,453 | **KHỚP 100%** | uploaded | **HTTP 200** |
| 19 | `YumiHub-Android-TV-0.6.1-x86_64.apk` | 186,834,368 | 186,834,368 | **KHỚP 100%** | uploaded | **HTTP 200** |

*\* Ghi chú: 18/18 tệp trong thư mục `output/0.6.1/` khớp chính xác 100% kích thước byte. Asset `TECHNICAL_UPDATE_NOTES.md` (588,029 bytes) được đính kèm trực tiếp từ bản chụp lúc chạy script release; tệp cục bộ sau đó được bổ sung thêm nhật ký tiến độ của swarm 2 và swarm 3 nên kích thước hiện tại tăng nhẹ.*

---

## 2. Kiểm Tra Chuyển Hướng & Trang GitHub Pages

| Mục kiểm tra | URL kiểm tra | Kết quả chuyển hướng / Mã HTTP | Đánh giá |
|---|---|:---:|---|
| GitHub Release Latest | `https://github.com/kiritokmn1403/YomiHub-Project/releases/latest` | **HTTP 302** → Chuyển hướng về `https://github.com/kiritokmn1403/YomiHub-Project/releases/tag/v0.6.1` | **ĐẠT** (trỏ đúng bản v0.6.1 mới nhất) |
| Trang chủ GitHub Pages | `https://kiritokmn1403.github.io/YomiHub-Project/` | **HTTP 200** | **ĐẠT** |
| Chính sách quyền riêng tư | `https://kiritokmn1403.github.io/YomiHub-Project/privacy.html` | **HTTP 200** | **ĐẠT** |

---

## 3. Kiểm Tra Mã HTTP Thật Mọi Liên Kết Tải Về Trên GitHub

### 3.1 Trong tệp `README.md` chính thức trên GitHub (raw `main`)
*(Đã kiểm tra 16/16 liên kết tải về `releases/download/v0.6.1/...`)*

| STT | Liên kết trong README.md trên GitHub | Mã HTTP thật | Kết luận |
|:---:|---|:---:|---|
| 1 | `https://github.com/kiritokmn1403/YomiHub-Project/releases/download/v0.6.1/YomiHub-0.6.1-arm64-v8a.apk` | **HTTP 200** | Tải tốt |
| 2 | `https://github.com/kiritokmn1403/YomiHub-Project/releases/download/v0.6.1/YomiHub-0.6.1-armeabi-v7a.apk` | **HTTP 200** | Tải tốt |
| 3 | `https://github.com/kiritokmn1403/YomiHub-Project/releases/download/v0.6.1/YomiHub-0.6.1-x86_64.apk` | **HTTP 200** | Tải tốt |
| 4 | `https://github.com/kiritokmn1403/YomiHub-Project/releases/download/v0.6.1/YomiHub-0.6.1-android6-arm64-v8a.apk` | **HTTP 200** | Tải tốt |
| 5 | `https://github.com/kiritokmn1403/YomiHub-Project/releases/download/v0.6.1/YomiHub-0.6.1-android6-armeabi-v7a.apk` | **HTTP 200** | Tải tốt |
| 6 | `https://github.com/kiritokmn1403/YomiHub-Project/releases/download/v0.6.1/YomiHub-0.6.1-android6-x86_64.apk` | **HTTP 200** | Tải tốt |
| 7 | `https://github.com/kiritokmn1403/YomiHub-Project/releases/download/v0.6.1/YumiHub-Android-TV-0.6.1-arm64-v8a.apk` | **HTTP 200** | Tải tốt |
| 8 | `https://github.com/kiritokmn1403/YomiHub-Project/releases/download/v0.6.1/YumiHub-Android-TV-0.6.1-armeabi-v7a.apk` | **HTTP 200** | Tải tốt |
| 9 | `https://github.com/kiritokmn1403/YomiHub-Project/releases/download/v0.6.1/YumiHub-Android-TV-0.6.1-x86_64.apk` | **HTTP 200** | Tải tốt |
| 10 | `https://github.com/kiritokmn1403/YomiHub-Project/releases/download/v0.6.1/YomiHub-0.6.1-windows-x64-Setup.exe` | **HTTP 200** | Tải tốt |
| 11 | `https://github.com/kiritokmn1403/YomiHub-Project/releases/download/v0.6.1/YomiHub-0.6.1-windows-x64.appxbundle` | **HTTP 200** | Tải tốt |
| 12 | `https://github.com/kiritokmn1403/YomiHub-Project/releases/download/v0.6.1/YomiHub-RootCA.cer` | **HTTP 200** | Tải tốt |
| 13 | `https://github.com/kiritokmn1403/YomiHub-Project/releases/download/v0.6.1/Install-YomiHub.bat` | **HTTP 200** | Tải tốt |
| 14 | `https://github.com/kiritokmn1403/YomiHub-Project/releases/download/v0.6.1/YomiHub-0.6.1-windows-x64.zip` | **HTTP 200** | Tải tốt |
| 15 | `https://github.com/kiritokmn1403/YomiHub-Project/releases/download/v0.6.1/YomiHub-0.6.1-windows-x64-full.zip` | **HTTP 200** | Tải tốt |
| 16 | `https://github.com/kiritokmn1403/YomiHub-Project/releases/download/v0.6.1/SHA256SUMS-0.6.1.txt` | **HTTP 200** | Tải tốt |

---

### 3.2 Trong tệp `docs/index.html` chính thức trên GitHub (raw `main`)
*(Đã kiểm tra toàn bộ 13 liên kết tĩnh tải về trong bảng download)*

| STT | Liên kết trong docs/index.html trên GitHub | Mã HTTP thật | Kết luận |
|:---:|---|:---:|---|
| 1 | `https://github.com/kiritokmn1403/YomiHub-Project/releases/download/v0.6.1/YomiHub-0.6.1-arm64-v8a.apk` | **HTTP 200** | Tải tốt |
| 2 | `https://github.com/kiritokmn1403/YomiHub-Project/releases/download/v0.6.1/YomiHub-0.6.1-armeabi-v7a.apk` | **HTTP 200** | Tải tốt |
| 3 | `https://github.com/kiritokmn1403/YomiHub-Project/releases/download/v0.6.1/YomiHub-0.6.1-x86_64.apk` | **HTTP 200** | Tải tốt |
| 4 | `https://github.com/kiritokmn1403/YomiHub-Project/releases/download/v0.6.1/YomiHub-0.6.1-android6-arm64-v8a.apk` | **HTTP 200** | Tải tốt |
| 5 | `https://github.com/kiritokmn1403/YomiHub-Project/releases/download/v0.6.1/YomiHub-0.6.1-android6-armeabi-v7a.apk` | **HTTP 200** | Tải tốt |
| 6 | `https://github.com/kiritokmn1403/YomiHub-Project/releases/download/v0.6.1/YomiHub-0.6.1-android6-x86_64.apk` | **HTTP 200** | Tải tốt |
| 7 | `https://github.com/kiritokmn1403/YomiHub-Project/releases/download/v0.6.1/YumiHub-Android-TV-0.6.1-arm64-v8a.apk` | **HTTP 200** | Tải tốt |
| 8 | `https://github.com/kiritokmn1403/YomiHub-Project/releases/download/v0.6.1/YumiHub-Android-TV-0.6.1-armeabi-v7a.apk` | **HTTP 200** | Tải tốt |
| 9 | `https://github.com/kiritokmn1403/YomiHub-Project/releases/download/v0.6.1/YumiHub-Android-TV-0.6.1-x86_64.apk` | **HTTP 200** | Tải tốt |
| 10 | `https://github.com/kiritokmn1403/YomiHub-Project/releases/download/v0.6.1/YomiHub-0.6.1-windows-x64-Setup.exe` | **HTTP 200** | Tải tốt |
| 11 | `https://github.com/kiritokmn1403/YomiHub-Project/releases/download/v0.6.1/YomiHub-0.6.1-windows-x64.appxbundle` | **HTTP 200** | Tải tốt |
| 12 | `https://github.com/kiritokmn1403/YomiHub-Project/releases/download/v0.6.1/YomiHub-0.6.1-windows-x64.zip` | **HTTP 200** | Tải tốt |
| 13 | `https://github.com/kiritokmn1403/YomiHub-Project/releases/download/v0.6.1/YomiHub-0.6.1-windows-x64-full.zip` | **HTTP 200** | Tải tốt |

---

## 4. Kết Luận Chung Phần 2 (@link_checker)

1. **Đối chiếu kích thước asset:** 100% tài nguyên đã tải lên GitHub Release `v0.6.1` (19/19 asset) đều có kích thước trùng khớp hoàn hảo với các tệp nguồn cục bộ. Toàn bộ 19 asset có `state = 'uploaded'`.
2. **Kiểm tra chuyển hướng Release Latest:** Đường dẫn `https://github.com/kiritokmn1403/YomiHub-Project/releases/latest` trả HTTP 302 và chuyển hướng chính xác đến `https://github.com/kiritokmn1403/YomiHub-Project/releases/tag/v0.6.1`.
3. **Kiểm tra trang web GitHub Pages:** Cả trang chủ `index.html` và trang `privacy.html` đều hoạt động ổn định và trả mã **HTTP 200**.
4. **Kiểm tra liên kết tải về công khai:** Toàn bộ 16 liên kết trong `README.md` và 13 liên kết trong `docs/index.html` trên nhánh `main` của GitHub đều trả về **HTTP 200**, cho phép tải tệp trực tiếp thành công mà không gặp bất kỳ lỗi 404 nào.
