# Kết quả kiểm thử 0.7.6 (31/12/2026)

## Tự động
| Bài | Kết quả |
|---|---|
| Kiểm thử đơn vị | 1.730 đạt, 2 bỏ qua, 1 hỏng khi máy bận (đo tốc độ chặn quảng cáo; chạy riêng 14/14 đạt) |
| `flutter analyze` | Không có lỗi |
| Samsung TV `bridge.test.mjs`, `detail_cancel.test.mjs`, `tv_e2e.mjs` | Đạt (cầu mạng 20/20) |
| Nguồn phim Samsung TV với trang thật, đo trên máy tính | 18/31 nguồn lấy được phim |

## Galaxy Note 9 (Android 10, arm64), gói cuối
Đạt: cài đè giữ thư viện, phim AVSub phát tiếp đúng chỗ xem dở, Anime47 sau khi đăng nhập, thanh điều khiển hiện 3 giây khi dùng bút hoặc chuột (trước là 0,4 giây).

## Android 14 (máy ảo x86_64)
Đạt trên bản dựng 15:49: ba bộ AVSub, hình trong hình, tua, tốc độ. Đạt trên gói cuối: nâng cấp giữ thư viện, lời nhắc sau 15 giây, nút "Xem trang gốc".
Không lên hình trên gói cuối: phim AVSub, vì máy chủ video đòi máy ảo xác minh Cloudflare. Cùng lúc đó Windows và Note 9 phát được.

## Android 6.0 (máy ảo x86_64), gói cuối
Đạt: nâng cấp từ 0.7.5 giữ dữ liệu, mở app dưới 1 giây, đọc CBZ, cập nhật tiện ích, phim trên máy.
Chưa đạt: YouTube bị máy chủ ngắt (HTTP 403) sau 10 giây rồi chuyển sang trang web; với WebView gốc Chromium 44, phải bấm "Xem trang gốc" và điều khiển ngay trong trang.

## Android TV 14 (máy ảo armv7), gói cuối
Đạt: nâng cấp giữ dữ liệu, phát, tạm dừng, xem tiếp bằng phím điều khiển. Tua, bảng cài đặt và tốc độ đạt trên bản dựng 18:13.

## Windows 11 x64, gói cuối
Đạt: Setup.exe cài đè giữ dữ liệu và xoá tệp máy chủ tiện ích cũ còn sót; bản portable; nội dung gói AppX; phim AVSub trong trình phát của ứng dụng.

## Chưa thử
Cài trực tiếp tệp `.appxbundle`; Windows 10; Windows ARM64; TV Samsung và Android TV thật; tải và xem ngoại tuyến trên Note 9; quét QR; VPN WARP, WireGuard, OpenVPN.
