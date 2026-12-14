# Kết quả kiểm thử YomiHub 0.7.2+10066 – Claude (14/12/2026)

Bản kiểm: dây chuyền dựng lần 4 (20:46–22:28) + đóng gói lại 22:39 (changelog). Release `v0.7.2` 20 tệp, kích thước khớp, `releases/latest` = v0.7.2.

## Galaxy Note 9 (SM-N960N, Android 10) – APK arm64-v8a
| # | Ca | Kết quả |
|---|---|---|
| N1 | Cài đè 0.7.1 (12065) → 0.7.2 (12066), mở app | ĐẠT |
| N2 | Mẫu Thư Viện: Bộ lọc → hàng Lịch Sử Đọc + "Xem thêm →" → lưới bìa | ĐẠT |
| N3 | Nút Thông báo (chuông) ngay sau Thư viện; màn Thông báo lọc Tất cả/Lỗi/Cảnh báo/Thông tin; thanh điều hướng vẫn hiện | ĐẠT |
| N4 | "Xem thêm" mở Lịch sử đúng tab Truyện tranh | ĐẠT |
| N5 | Phát phim từ Lịch sử, tua giữa tập, vị trí phát tăng, có âm thanh | ĐẠT (lớp video mpv không chụp được bằng screencap) |
| N6 | Phát nền khi ra màn hình chính; mở lại vào đúng trình phát | ĐẠT |
| N7 | Thông báo vào chuông (huy hiệu), không hiện đè lên phim | ĐẠT |
| N8 | Cài đặt › Giao diện có công tắc "Bố cục Thư viện & Tiện ích theo mẫu mới" (mặc định bật) | ĐẠT |
| N9 | Thông báo giữ nút hành động gốc ("Xem") | ĐẠT |
| N10–N12 | Cài đè bản dựng cuối: Thông báo (giữ thông báo cũ), Lịch sử, mở phim | ĐẠT |

## Windows 11 x64
| Ca | Kết quả |
|---|---|
| SHA-256 13/13 tệp gói khớp `SHA256SUMS-0.7.2.txt` | ĐẠT |
| Setup.exe `/quiet` cài đè 0.7.2 (14 s), `yomihub_bin\bridge`, `mes`, `tor`, `flutter_assets` có đủ | ĐẠT |
| Portable `.zip` (0.7.2+10066, đủ bridge/mes/tor) | ĐẠT |
| `.appxbundle` phiên bản 0.7.2.0, ký `CN=YomiHub` (cần cài `YomiHub-RootCA.cer` bằng quyền quản trị) | ĐẠT (giới hạn đã biết) |
| Chuông Thông báo dưới Thư viện ở thanh dọc, Mẫu Thư Viện có hàng Danh mục, Lịch sử theo từng thư viện | ĐẠT |
| Nguồn Anime47 cần đăng nhập → khung lỗi rõ ràng + nút Thử lại | ĐẠT |
| Nguồn RoPhim khi app tự chuyển qua Tor → "Danh sách video trống", nhật ký `Stack Overflow` | **LỖI – Đã biết, điều tra ở 0.7.3** |

## Lỗi tìm thấy khi kiểm và đã sửa trong 0.7.2
- Nhật ký tự gây lỗi `FormatException: Stack overflow` (regex chạy trên thông điệp ~700 000 ký tự) → che mất lỗi gốc. Sửa: cắt dòng trước regex, chỉ dò 4 000 ký tự đầu, logger không bao giờ ném lỗi (test `yh_072_logger_long_message_test.dart`).
- 7 provider dữ liệu bỏ dạng `async*` (giảm nguy cơ tràn ngăn xếp trên Windows).

## AVD (Google Antigravity r5 chạy sau tín hiệu GO 22:39; Claude đã mở xem ảnh)
| Nền tảng | APK | Ca | Kết quả |
|---|---|---|---|
| Android 6 (API 23, x86_64) | `YomiHub-0.7.2-android6-x86_64.apk` (14066) | Logo A, Mẫu Thư Viện (Bộ lọc → Lịch Sử Đọc + Xem thêm → lưới), chuông Thông báo sau Thư viện mở đúng màn, tab Duyệt, widget | ĐẠT (nhãn "Thông báo" bị rút gọn khi thanh dưới có 7 mục; công tắc bố cục chưa kiểm trên AVD – đã kiểm trên Note 9) |
| Android TV (API 34) | `YumiHub-Android-TV-0.7.2-armeabi-v7a.apk` (11066) | Thanh dọc chỉ Thư viện · Thông báo · Cập nhật · Duyệt · Thêm (ẩn Truyện tranh/Tiểu thuyết/Play Books/Booru/Tủ Sách), phát video bằng D-pad, 0 FATAL/ANR | ĐẠT |

## Nguyên nhân lỗi RoPhim trên Windows (tìm sau phát hành – sửa ở 0.7.3)
`flutter_qjs` `HandlePromises._doHandlePromise` (`lib/extensions/handle_promises.dart`) cứ 20 ms lại `await Future.delayed(..., () => fnEvaluatePromise())` – mỗi vòng lồng thêm một tầng. Promise của tiện ích JS RoPhim kéo dài ~46 s (DNS/Tor) → ~2 300 tầng; khi Promise xong, cả chuỗi giải phóng đồng bộ và vượt ngăn xếp 1 MB của luồng chính Windows (Android 8 MB nên không lỗi). Bản vá dùng `Timer.periodic` (không lồng) đã soạn cho 0.7.3.
