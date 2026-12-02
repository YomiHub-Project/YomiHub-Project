# BẰNG CHỨNG ĐỐI CHIẾU MÃ NGUỒN — TÀI LIỆU HƯỚNG DẪN YOMIHUB 0.6.4
**Người lập**: @doc_writer (Antigravity Swarm 5)  
**Ngày lập**: 21/11/2026  
**Mục đích**: Cung cấp bằng chứng `tệp:dòng` chính xác trong `overlay/lib/` và `overlay/assets/yomihub_i18n/en.json` cho các mục hướng dẫn trong `guide_064_vi.html` và `guide_064_en.html`.

---

## 1. TỦ SÁCH CÁ NHÂN — THANH GỢI Ý & NGUỒN TIN NXB (FN-16, FN-29)

| Thành phần giao diện / Chuỗi văn bản | Bản dịch tiếng Anh (`en.json`) | Vị trí mã nguồn (`overlay/lib/`) | Diễn giải & Ghi chú |
|---|---|---|---|
| **Tủ Sách** | Bookshelf | `overlay/lib/router.dart` (navigation items)<br>`overlay/lib/yomihub/bookshelf/ui/bookshelf_home_screen.dart:187` | Nút tab trên thanh điều hướng & tiêu đề màn hình Tủ Sách. |
| **Ấn phẩm liên quan tủ sách của bạn** | Releases related to your bookshelf | `overlay/lib/yomihub/bookshelf/ui/bookshelf_feed_ui.dart:48`<br>`overlay/lib/yomihub/bookshelf/bookshelf_feed.dart:4` | Thanh tin tức ấn phẩm xuất hiện trên đầu màn hình Tủ Sách. Tự động khớp tên các bộ trong tủ. |
| **Cài đặt thanh gợi ý & nguồn tin** | Suggestion bar & news sources | `overlay/lib/yomihub/bookshelf/ui/bookshelf_feed_ui.dart:63, 167`<br>`overlay/lib/yomihub/bookshelf/ui/bookshelf_home_screen.dart:266` | Tooltip biểu tượng ⚙ trên thanh tin và mục menu trong Tuỳ chọn (⋮) của Tủ Sách. |
| **Hiện thanh "Ấn phẩm liên quan tủ sách của bạn"** | Show the "Releases related to your bookshelf" bar | `overlay/lib/yomihub/bookshelf/ui/bookshelf_feed_ui.dart:175` | Công tắc bật/tắt toàn bộ thanh tin trên đầu màn hình Tủ Sách. |
| **Nhà xuất bản** & danh sách nguồn | Publishers | `overlay/lib/yomihub/bookshelf/ui/bookshelf_feed_ui.dart:179-197`<br>`overlay/lib/yomihub/bookshelf/bookshelf_feed.dart:55-80` | Checkbox và TextField URL cho 5 NXB: Kim Đồng, Trẻ, IPM, AMAK, Hikari. |
| **Địa chỉ trang sách mới / RSS** | New book page / RSS address | `overlay/lib/yomihub/bookshelf/ui/bookshelf_feed_ui.dart:192` | Nhãn trường nhập liệu URL trang mới hoặc RSS cho từng NXB. |
| **Loại tin quan tâm (không chọn = tất cả)** | Release kinds (unselected = all) | `overlay/lib/yomihub/bookshelf/ui/bookshelf_feed_ui.dart:199-206` | Danh sách Checkbox loại ấn phẩm: Limited/đặc biệt, Artbook, Poster, ColorWalk, DataBook/Fanbook, Boxset. |
| **Số tin tối đa trên thanh: {p0}** | Maximum cards on the bar: {p0} | `overlay/lib/yomihub/bookshelf/ui/bookshelf_feed_ui.dart:208-209` | Thanh trượt Slider từ 1 đến 20 tin. |
| **Hiện lại tin đã ẩn và các bộ đã bỏ quan tâm** | Restore hidden news and muted series | `overlay/lib/yomihub/bookshelf/ui/bookshelf_feed_ui.dart:212` | Nút khôi phục các tin và bộ truyện đã bị người dùng chọn ẩn trước đó (`feed.unmuteAll()`). |

---

## 2. TỦ SÁCH CÁ NHÂN — NHẬN DIỆN BÌA BẰNG ẢNH (FN-22)

| Thành phần giao diện / Chuỗi văn bản | Bản dịch tiếng Anh (`en.json`) | Vị trí mã nguồn (`overlay/lib/`) | Diễn giải & Ghi chú |
|---|---|---|---|
| **Tuỳ chọn (⋮)** | Options (⋮) | `overlay/lib/yomihub/bookshelf/ui/bookshelf_home_screen.dart:240-285` | PopupMenuButton trên AppBar màn hình Tủ Sách. |
| **Nhận diện bìa bằng ảnh** | Recognise a cover from a photo | `overlay/lib/yomihub/bookshelf/ui/bookshelf_home_screen.dart:257`<br>`overlay/lib/yomihub/bookshelf/ui/bookshelf_feed_ui.dart:257` | Mục trong menu Tuỳ chọn (icon `image_search_outlined`) mở bộ chọn ảnh hệ thống. |
| **Thuật toán dHash 64-bit on-device** | (Perceptual hash matcher) | `overlay/lib/yomihub/bookshelf/bookshelf_cover_match.dart:1-120` | Tính toán mã băm cảm nhận 64-bit trực tiếp trên thiết bị, có bù lề viền ảnh, so khớp khoảng cách Hamming. Không cần mạng/ML. |
| **Đang so ảnh với bìa các bộ trong tủ sách…** | Comparing the photo with the covers on your shelf… | `overlay/lib/yomihub/bookshelf/ui/bookshelf_feed_ui.dart:268` | Tiến trình chờ trong hộp thoại khi tính toán độ tương đồng. |
| **Mở bộ trong tủ sách** | Open the series in the bookshelf | `overlay/lib/yomihub/bookshelf/ui/bookshelf_feed_ui.dart:288` | Nút bấm mở thẳng vào chi tiết bộ truyện khớp nhất tìm được. |

---

## 3. TRÌNH ĐỌC — DỊCH ẢNH & FRANK YOMIK

| Thành phần giao diện / Chuỗi văn bản | Bản dịch tiếng Anh (`en.json`) | Vị trí mã nguồn (`overlay/lib/`) | Diễn giải & Ghi chú |
|---|---|---|---|
| **Nút Dịch ảnh trên thanh ReaderAppBar** | Image translation | `overlay/lib/modules/manga/reader/widgets/reader_app_bar.dart:135-141` | Biểu tượng nút dịch ảnh (`Icons.translate`) trên AppBar của trình đọc truyện tranh (`tooltip: tr('Dịch ảnh')`). |
| **Dịch ảnh** (Hộp thoại thiết lập) | Image translation | `overlay/lib/yomihub/reader/image_translate.dart:415` | Tiêu đề bảng cài đặt cấu hình dịch ảnh `ImageTranslate.showSettings`. |
| **Dịch chữ trong ảnh** | Translate text in images | `overlay/lib/yomihub/reader/image_translate.dart:417` | Công tắc bật/tắt tính năng dịch đè chữ trên trang truyện. |
| **Bộ máy dịch ảnh** | Image translation engine | `overlay/lib/yomihub/reader/image_translate.dart:433` | Dropdown lựa chọn giữa bộ máy cục bộ và máy chủ tự dựng. |
| **Có sẵn (OCR + dịch máy)** | Built-in (OCR + machine translation) | `overlay/lib/yomihub/reader/image_translate.dart:437` | Lựa chọn sử dụng bộ OCR tích hợp trên máy (Android/Windows) và Google Translate. |
| **Frank Yomik (máy chủ tự dựng)** | Frank Yomik (self-hosted server) | `overlay/lib/yomihub/reader/image_translate.dart:438`<br>`overlay/lib/yomihub/reader/frank_yomik.dart:13` | Lựa chọn kết nối tới máy chủ AI chuyên dịch manga Frank Yomik. |
| **Địa chỉ máy chủ Frank Yomik** | Frank Yomik server address | `overlay/lib/yomihub/reader/image_translate.dart:452` | Trường nhập URL máy chủ (mặc định gợi ý `http://192.168.1.10:8080`). |
| **Token (Authorization: Bearer)** | Token (Authorization: Bearer) | `overlay/lib/yomihub/reader/image_translate.dart:461` | Trường nhập mã token xác thực (ẩn ký tự mật khẩu). |
| **Chế độ xử lý** | Processing mode | `overlay/lib/yomihub/reader/image_translate.dart:466` | Dropdown chọn pipeline xử lý (mặc định: *Dịch truyện tranh (Nhật → ngôn ngữ của máy chủ)*). |
| **Kiểm tra kết nối máy chủ** | Test the server connection | `overlay/lib/yomihub/reader/image_translate.dart:482` | Nút kích hoạt gửi ping `/health` tới máy chủ và báo SnackBar kết quả. |
| **Cơ chế tự động dự phòng bộ dịch** | (Automatic fallback mechanism) | `overlay/lib/yomihub/reader/image_translate.dart:146` | Khi Frank Yomik lỗi hoặc mất mạng, tự động dự phòng sang bộ dịch có sẵn để không làm gián đoạn việc đọc. |

---

*Xác nhận*: Mọi chuỗi giao diện, tên menu, đường dẫn thao tác trong tài liệu hướng dẫn đều có đối chiếu `tệp:dòng` cụ thể và khớp 100% với mã nguồn `overlay/lib/` của YomiHub 0.6.4.
