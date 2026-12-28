# Tri thức dự án YomiHub

Những điều cần biết để hiểu dự án trước khi đụng vào mã: sản phẩm là gì, giới hạn nào là thật, quyết định nào đã chốt. Kiến trúc mã ở 01, bài học lỗi ở 04, quy tắc ở 07. Tệp này viết lần đầu ngày 23/12/2026 (0.7.4).

## 1. Sản phẩm
| Tên gói | Nền tảng | Phạm vi |
|---|---|---|
| YomiHub | Android 7.0+, Android 6.0 (APK `android6` riêng), Windows 10/11 x64 | Đầy đủ: Truyện, Phim, Tiểu thuyết, Google Play Books, Booru, Tủ Sách |
| YumiHub Android TV | Android TV 7.0+ | Chỉ phim/anime. Không có Comic, Novel, Google Play Books, Booru, Ebook & PDF, Tủ Sách |
| YumiHub Samsung TV | Tizen 3.0+ (TV đời 2017+), web app `.wgt` viết ES5 | Chỉ phim/anime, mã riêng ở `tizen/`, không dùng mã Flutter |

Tên trên TV là **YumiHub**, không phải lỗi gõ. Ứng dụng không kèm sẵn nội dung: người dùng tự thêm kho tiện ích.

## 2. Quyết định của chủ dự án còn hiệu lực
- Windows chỉ dựng **10/11 x64** (chốt lại 23/12/2026). Windows 7/8, x86, ARM ghi là giới hạn trong README.
- Bản TV khoá cứng phần không phải phim. Riêng APK điện thoại chạy trên TV **giữ** công tắc "Anime-only TV layout", vì máy có thể bị nhận nhầm là TV. Không áp bản vá `c4_runtime_tv_hide.patch`.
- Logo là ảnh gốc của chủ dự án, giữ tấm nền trắng. Không vẽ lại, không xoá nền.
- Mọi lựa chọn trong bộ lọc tiện ích là ô chọn.
- "Mẫu Thư Viện" và "Mẫu Extension" bật mặc định ở cả 3 kiểu giao diện, có công tắc về bố cục cũ.
- 0.7.4: không dùng GitHub Copilot; Google Antigravity chỉ điều khiển qua cửa sổ ứng dụng, không qua dòng lệnh.

## 3. Giới hạn thật, không phải việc bỏ sót
| Việc | Vì sao chưa làm được |
|---|---|
| Đăng nhập OneDrive/Dropbox/TeraBox không cần Client ID | Chờ nhà cung cấp duyệt ứng dụng của chủ dự án |
| Tiện ích vBook mã hóa | Tác giả mã hóa để chỉ chạy trong ứng dụng vBook |
| CAPTCHA của Cloudflare | Người dùng tự giải trong WebView; ứng dụng không vượt hộ |
| AirDrop thật | Giao thức riêng của Apple; YomiHub chỉ có chia sẻ qua mạng LAN |
| Một số nguồn trên Android 6 | TLS của hệ điều hành quá cũ |
| Samsung TV chưa có trên Samsung Apps | `.wgt` chỉ cài được trên TV có DUID trong chứng chỉ ký |
| Giao diện Mangayomi 0.9.96 nguyên khối | Cần Flutter 3.50 |

## 4. Dữ liệu và luồng nền
- **Isar** giữ truyện, chương, lịch sử, cập nhật, nguồn. **Hive** (`yomihub_prefs`…) giữ cài đặt riêng của YomiHub.
- Isar chỉ có một khoá ghi cho mọi isolate. `writeTxnSync` trên luồng giao diện sẽ đứng chờ nếu isolate khác đang ghi; dùng `isar.writeTxnQ`.
- `watch()` của Isar đọc lại **toàn bộ** kết quả sau mỗi lần ghi. Danh sách lớn cần gộp thay đổi (`yhCoalescedWatch`) hoặc đọc theo cửa sổ.
- Không truy vấn CSDL trong `build()`.
- Tiện ích gồm nhiều loại (Mangayomi JS/Dart, Mihon/Aniyomi APK, Kotatsu, vBook, LNReader, IReader, Aidoku), mỗi loại một bộ chạy trong `lib/eval/`. Lỗi của một nguồn thường nằm ở trang web nguồn: thử nguồn khác cùng loại trước khi sửa bộ chạy.

## 5. Chữ và ngôn ngữ
- Chuỗi mới dùng `tr('…')` với khoá là câu tiếng Việt, và phải có trong **mọi** tệp `overlay/assets/yomihub_i18n/*.json` (66 tệp ngày 23/12/2026; con số 18 trong tệp 01 là của 0.5.9).
- Giữ nguyên tham số `{p0}`, `{p1}` trong bản dịch.

## 6. Repo liên quan (tổ chức `YomiHub-Project`)
- `YomiHub-Project`: mã chính và Release. `Yomi-Website`: trang giới thiệu, tải về, hướng dẫn. `Yomi-Logo`: ảnh gốc.
- 7 repo plugin tính năng: Bộ lọc, Truyện tranh, Phim, Tiểu thuyết, Booru, Tủ Sách, Yomi-VPN. Ứng dụng vẫn dựng từ mã chính.
- `Yomi-VPN` nay cũng là ứng dụng riêng: khi đồng bộ plugin chỉ được động vào `source/` và `SOURCE_MAP.md`.

## 7. Tìm yêu cầu ở đâu
1. Yêu cầu trực tiếp của chủ dự án trong phiên.
2. Hai Google Sheet: "Feature Check" (tính năng cần có) và "YomiHub Update" (việc mỗi bản).
3. GitHub Issues, thường kèm nhật ký ứng dụng.
4. Mục bàn giao mới nhất trong 11 và mục 1 của `TECHNICAL_UPDATE_NOTES.md`.

Trước khi kết luận "chưa có", hãy xem danh sách tính năng ở 18 rồi tìm trong mã: nhiều dòng trong sheet đã làm từ bản trước.
