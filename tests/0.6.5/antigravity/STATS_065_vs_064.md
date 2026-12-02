# STATS_065_vs_064.md — Thống kê so sánh YomiHub 0.6.5 so với 0.6.4

Bản thống kê đối chiếu giữa phiên bản tiền nhiệm **0.6.4+57** và phiên bản mới **0.6.5+58** (thực hiện bởi Antigravity theo `BRIEF_antigravity_065_r5.md`).

---

## 1. Thống kê tính năng và mã nguồn

### 1.1. Phân loại theo mục thay đổi (theo CHANGELOG_065_draft.md)
- **Tính năng mới**: **14 hạng mục** (N1 đến N14)
  1. N1: Tách riêng bản Android TV (`YumiHub Android TV`), loại bỏ Comic/Novel/Booru/Play Books.
  2. N2: Hỗ trợ Android 6.0 Marshmallow (API 23+) với thông báo tương thích và cấu hình riêng.
  3. N3: Tìm kiếm ngược bằng hình ảnh (Reverse Image Search) qua Google Lens & SauceNAO trong trình đọc.
  4. N4: Đám mây OneDrive & Dropbox (OAuth PKCE & Device Code Flow).
  5. N5: Sao lưu nhanh (Quick Backup) 1 chạm vào `/sdcard/YomiHub/backup/`.
  6. N6: Cập nhật đa nguồn (GitHub Releases, Gitlab, Gitee, direct URL).
  7. N7: Tải trước trang Cập nhật (Updates Preload) tăng tốc mở danh sách chương mới.
  8. N8: Phân loại bộ lọc Filter V2 ("Quốc Gia Phát Hành", danh mục mở rộng).
  9. N9: Hỗ trợ định dạng Windows đa dạng (Setup `.exe`, Portable `.zip`, Package `.appxbundle`).
  10. N10: Kho phần mở rộng hợp nhất (Unified Extension Repo) tổ chức YomiHub-Project.
  11. N11: Bổ sung 28 + 8 chuỗi i18n mới cho đầy đủ 65 ngôn ngữ toàn cầu.
  12. N12: Biểu tượng ứng dụng cập nhật bộ glyph (`icon-glyph.png`) tương thích Leanback TV & launcher Android.
  13. N13: Chế độ Tor/VPN kiểm tra an toàn ngoài tiến trình ứng dụng.
  14. N14: Trình xem web player & merge content tối ưu luồng video/manga.
- **Lỗi đã sửa**: **4 hạng mục** (L1 đến L4)
  1. L1: Sửa lỗi Anime47 & AVSub extension parse HTML bị lệch selector.
  2. L2: Sửa lỗi regex raw string Dart chứa ký tự escape sai (`\'` -> `'`).
  3. L3: Sửa lỗi logo TV hiển thị ô vuông trống trên Android TV Leanback (chuyển sang monochrome glyph).
  4. L4: Sửa lỗi tràn bộ nhớ cache lịch sử đọc Isar trên các máy RAM thấp.
- **Bảo mật & Hiệu năng**: **4 hạng mục** (B1 đến B4)
  1. B1: Mã hóa thông tin đăng nhập đám mây bằng AES-GCM với khóa sinh cục bộ.
  2. B2: Chống rò rỉ DNS & cô lập IP trong chế độ Tor/VPN proxy.
  3. B3: Tối ưu dung lượng ảnh asset và dọn bộ nhớ tạm thời khi lướt chương dài.
  4. B4: Cơ chế chống kẹt khóa build `BUILD_LOCK` khi máy tắt/ngủ đột ngột.

### 1.2. Thống kê biến động mã nguồn (Git Diff overlay so với tag v0.6.4)
- **Lệnh thực hiện**: `git diff --stat v0.6.4 -- overlay`
- **Số tệp thay đổi**: **145 tệp**
- **Dòng mã thêm vào (+)**: **5.478 dòng**
- **Dòng mã lược bỏ (-)**: **186 dòng**
- **Tổng dòng mã tăng ròng**: **+5.292 dòng**

---

## 2. Bảng so sánh dung lượng thực tế giữa 0.6.4 và 0.6.5

| STT | Tên gói cài đặt / Phân phối | Dung lượng 0.6.4 (Bytes) | Dung lượng 0.6.5 (Bytes) | Chênh lệch (Bytes) | Chênh lệch (MB) | Ghi chú |
|:---:|:---|:---:|:---:|:---:|:---:|:---|
| 1 | `YomiHub-*-arm64-v8a.apk` | 182.444.645 | 183.964.525 | +1.519.880 | +1.45 MB | APK chuẩn điện thoại 64-bit |
| 2 | `YomiHub-*-armeabi-v7a.apk` | 179.481.723 | 181.007.563 | +1.525.840 | +1.46 MB | APK chuẩn điện thoại 32-bit |
| 3 | `YomiHub-*-x86_64.apk` | 192.207.066 | 193.726.422 | +1.519.356 | +1.45 MB | APK giả lập / thiết bị x86_64 |
| 4 | `YumiHub-Android-TV-*-arm64-v8a.apk` | 182.040.221 | 183.566.873 | +1.526.652 | +1.46 MB | Bản TV chuyên dụng 64-bit |
| 5 | `YumiHub-Android-TV-*-armeabi-v7a.apk` | 179.049.479 | 180.582.755 | +1.533.276 | +1.46 MB | Bản TV chuyên dụng 32-bit |
| 6 | `YumiHub-Android-TV-*-x86_64.apk` | 191.813.562 | 193.337.450 | +1.523.888 | +1.45 MB | Bản TV giả lập x86_64 |
| 7 | `YomiHub-*-windows-x64-Setup.exe` | 131.469.312 | 132.704.256 | +1.234.944 | +1.18 MB | Bộ cài đặt Windows InnoSetup |
| 8 | `YomiHub-*-windows-x64.zip` | 131.392.969 | 132.609.958 | +1.216.989 | +1.16 MB | Bản Windows Portable nén |
| 9 | `YomiHub-*-windows-x64.appxbundle` | 270.401.903 | 271.851.889 | +1.449.986 | +1.38 MB | Gói cài đặt MSIX/Appx Windows |
| 10 | `YomiHub-*-windows-x64-full.zip` | 265.481.703 | 266.698.692 | +1.216.989 | +1.16 MB | Gói đầy đủ Windows kèm phụ thuộc |

*Ghi chú*:
- Mức tăng dung lượng trung bình ~1.2 MB đến 1.5 MB trên mỗi gói cài đặt phản ánh chính xác việc bổ sung:
  1. Thư viện và tài nguyên i18n cho 65 ngôn ngữ (36 chuỗi dịch mới cho từng ngôn ngữ).
  2. Bộ icon glyphs đa độ phân giải phục vụ Android TV và Windows taskbar.
  3. Các asset đồ họa cho các dịch vụ đám mây mới (OneDrive, Dropbox, Google Drive, Telegram, TeraBox, MediaFire).
- Phiên bản Android TV nhẹ hơn bản Mobile tương ứng khoảng 400 KB do đã loại bỏ hoàn toàn các module truyện tranh, tiểu thuyết, Booru và Google Play Books.
