# Kết quả kiểm thử 0.7.5 (28/12/2026, trên gói phát hành)

## Tự động
| Bài | Kết quả |
|---|---|
| Kiểm thử đơn vị | 1.557 đạt, 2 bỏ qua, 0 hỏng |
| `dart analyze` (`lib`, `test`) | 0 lỗi, 191 cảnh báo nhẹ, 77 gợi ý |
| Samsung TV `bridge.test.mjs`, `detail_cancel.test.mjs`, `source_errors.test.mjs` | Đạt (cầu mạng 20/20) |
| Samsung TV `tv_e2e.mjs` (nhân Chrome hiện hành) | Bản phát hành 14/14 bước; bản sửa đạt hết, thêm bước kiểm lớp che hình |
| Nguồn phim Samsung TV với trang thật, đo trên máy tính | 22/31 nguồn không phải 18+ lấy được phim |
| Samsung TV thật (UA55MU6500, Tizen 3.0), bản sửa sau phát hành | Cài đè được; nạp 41/41 nguồn (gói trên Release lúc 20:51 nạp 0/41 do thiếu CSP); sửa lỗi có tiếng không có hình do nền app che trình phát |

## Galaxy Note 9 (Android 10, arm64)
Đạt: cài đè 0.7.4 giữ dữ liệu, Thư viện, đọc truyện tiếp, Thống kê, Lập chỉ mục tải xuống, phim có hình, tiếng và phụ đề, cửa sổ nhỏ, trang chi tiết, lối tắt.

## Android 14 (máy ảo x86_64)
Đạt: 320 dp với cỡ chữ 1,5 lần, 6 công tắc sao lưu, khôi phục "Thay thế", cập nhật tất cả tiện ích khi đổi tab, Nguồn cục bộ. Không ghi nhận văng ứng dụng.
Không phát được: NguonC (máy chủ `streamc.xyz` chặn địa chỉ mạng đang thử; app báo đúng lý do).

## Android 6.0 (máy ảo x86_64)
Đạt: nâng cấp từ 0.7.4 giữ dữ liệu, mở app 1,6 giây, đọc CBZ, Duyệt, Thêm, danh sách và chi tiết YouTube, phát YouTube sau một lần chạm.
Chưa đạt: danh sách RoPhim qua Tor chưa hiện sau 20 giây.

## Android TV 14 (máy ảo armv7)
Đạt: không có mục Comic, Novel, Booru, Tủ Sách; 4 công tắc sao lưu; đóng ô tìm về kính lúp; phát, tua, xem tiếp phim trên máy; cửa sổ nhỏ ẩn khi vào Short; trình phát web; về màn chính rồi mở lại không đen màn; báo thiếu quyền bộ nhớ.

## Windows 11 x64
Đạt: Setup.exe cài đè 0.7.4 (chế độ im lặng, 10 giây) giữ dữ liệu; bản zip; phim trên tên miền bị nhà mạng chặn (bắt đầu sau khoảng 11 giây); trailer YouTube; Lập chỉ mục tải xuống; cửa sổ 800×600 trên 17 màn; thoát không còn tiến trình.
Gói appxbundle: chữ ký khớp `YomiHub-RootCA.cer`.

## Chưa thử
Tải và xem ngoại tuyến trên Note 9; nút trong cửa sổ Setup.exe; cài appxbundle (cần quyền quản trị); quét QR; VPN WARP, WireGuard, OpenVPN; phụ đề TheSubtitleDB trong trình phát (API trả đúng dữ liệu); TV Android thật; Samsung TV đời khác Tizen 3.0; Windows ARM64 (chưa dựng được).
