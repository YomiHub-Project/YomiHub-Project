# YomiHub 0.4.7 (0.4.7+39) — Release Changelog

Phiên bản phát hành chính thức **0.4.7** của dự án YomiHub (Ngày 01/11/2026).

---

## 🌟 Điểm nổi bật & Tính năng mới

1. **Khắc phục triệt để lỗi Font chữ & Vỡ khung hiển thị mục "Đề Xuất":**
   - Viết mới toàn bộ widget `_SuggestionCard` chuyên biệt cho grid đề xuất nội dung đọc/xem trong `yomi_suggestions.dart`.
   - Chuyển cơ chế hiển thị từ khung cứng 150x220px sang tỷ lệ co giãn động `Expanded` kèm badge nguồn góc ảnh bán trong suốt, loại bỏ hoàn toàn lỗi tràn layout (`RenderFlex overflow 34px`) và lệch viền.
   - Nâng cấp `BottomTextWidget` và `RecommendationScreen` kế thừa trực tiếp font typography từ `Theme.of(context).textTheme`, kích hoạt `fontFamilyFallback` của hệ thống để hiển thị chuẩn xác 100% tiếng Việt có dấu (`ắ`, `ặ`, `ễ`, `ở`, `ĩ`, `ữ`...) và ký tự CJK (tên tác phẩm gốc Nhật/Hàn/Trung), không bao giờ bị lỗi font (tofu) hay lệch chân chữ.

2. **Tách riêng bản cài đặt cho Android TV — `YumiHub Android TV`:**
   - Đóng gói 3 file APK riêng biệt cho Android TV (`arm64-v8a`, `armeabi-v7a`, `x86_64`) mang tên chính thức **YumiHub Android TV**.
   - Loại bỏ hoàn toàn tính năng Truyện tranh (Comic) và Tiểu thuyết (Novel) trên Android TV, tập trung tối ưu hóa 100% trải nghiệm Phim & Điện ảnh (Film & Movie), điều khiển điều hướng từ xa bằng Remote D-Pad mượt mà.

3. **Nâng cấp hiệu ứng Splash Screen (5 giây):**
   - Tối ưu hóa hiệu ứng biến đổi hình học (morphing animation): Biến đổi sắc nét từ hình vuông hoàn chỉnh (`radius = 0`) sang hình tròn hoàn hảo (`radius = size / 2`) trong 5 giây khởi động cùng hiệu ứng cực quang (aurora background).

4. **Bổ sung cài đặt Trình phát video — "Tiếp tục phát video từ vị trí đã xem":**
   - Thêm công tắc bật/tắt trong *Cài đặt > Trình phát* (`YomiPrefs.resumeVideoPosition`, mặc định bật).
   - Tự động tua đến thời điểm đang xem dở của tập video khi mở lại. Người dùng có thể chủ động tắt nếu muốn mọi tập video luôn bắt đầu từ 00:00.

5. **Sửa lỗi đọc Novel Hako (`hako.js`):**
   - Khắc phục lỗi đọc các chương tiểu thuyết minh họa (chỉ chứa thẻ ảnh `<img>`): Regex nhận diện chương có hình ảnh tránh việc nhận nhầm là chương rỗng và không bị ghi đè thành lỗi *"Không đọc được chương này"*.
   - Bọc an toàn hàm `evaluateJavascriptViaWebview`.

6. **Sửa lỗi phát luồng Video trực tiếp (`anime_player_view.dart`):**
   - Bổ sung cấu hình `"force-seekable": "yes"` vào `PlayerConfiguration.options`.
   - Xử lý an toàn khi seek trên luồng trực tiếp không có thanh thời gian (như VTV Go), không còn bị văng lỗi hoặc chuyển nhầm server phát.

7. **Xử lý Telegram Cloud Backup:**
   - Validate thông tin Chat ID trước khi gửi; hiển thị thông báo hướng dẫn cụ thể khi người dùng để trống Chat ID, ngăn chặn lỗi HTTP 400 `chat_id is empty`.

---

## 📦 Danh sách bộ cài đặt phát hành

### Android (Mobile & Tablet - Android 6.0+)
- `YomiHub-0.4.7-arm64-v8a.apk` (168.7 MB) — Thiết bị Android 64-bit hiện đại.
- `YomiHub-0.4.7-armeabi-v7a.apk` (165.5 MB) — Thiết bị Android 32-bit / thiết bị đời cũ.
- `YomiHub-0.4.7-x86_64.apk` (178.0 MB) — Máy ảo Android Emulator / ChromeOS.

### Android TV (YumiHub Android TV - Chuyên dụng cho Smart TV & TV Box)
- `YumiHub-Android-TV-0.4.7-arm64-v8a.apk` — Dành cho Smart TV 64-bit.
- `YumiHub-Android-TV-0.4.7-armeabi-v7a.apk` — Dành cho Smart TV / TV Box 32-bit.
- `YumiHub-Android-TV-0.4.7-x86_64.apk` — Dành cho Android TV x86_64.

### Windows (Windows 7 / 8.1 / 10 / 11)
- `YomiHub-0.4.7-windows-x64-Setup.exe` — Bộ cài đặt tự động có giao diện GUI tiếng Việt.
- `YomiHub-0.4.7-windows-x64.appxbundle` — Gói cài đặt hiện đại Windows Store / AppX (kèm chứng chỉ số RootCA).
- `YomiHub-0.4.7-windows-x64.zip` — Bản Portable gọn nhẹ (giải nén dùng ngay).
- `YomiHub-0.4.7-windows-x64-full.zip` — Bản Portable đầy đủ (tích hợp sẵn M-Extension-Server JRE + JAR).

---

## 🧪 Kết quả kiểm thử thực tế

- **Kiểm thử tự động:** Toàn bộ 56 bài test unit & regression test đạt **PASS 100%**.
- **Kiểm thử phân tích tĩnh:** `dart analyze` đạt **0 error, 0 warning**.
- **Kiểm thử thực tế trên thiết bị ngoại vi:** Đã cài đặt và kiểm thử trực tiếp trên điện thoại **Samsung Galaxy Note 9 (`SM-N960N`)**, Android 10, màn hình 1440x2960. Mọi tính năng hoạt động trơn tru, màn hình Đề Xuất hiển thị sắc nét và mượt mà.
- **Minh chứng kiểm thử:** Bộ ảnh chụp màn hình độ phân giải 1440x2960 (`01_splash_morph.png` đến `09_player_settings_resume_switch.png`) và video toàn bộ quá trình (`yomihub_047_walkthrough.mp4`) được lưu trữ tại `output/0.4.7/qa/`.

