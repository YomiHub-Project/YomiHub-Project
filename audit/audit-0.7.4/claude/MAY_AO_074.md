# Thử 0.7.4 trên máy ảo điện thoại (24/12/2026)

Máy ảo: YomiHub056_Phone_API34, Android 14, x86_64, 1080x1920. Bản: r14x (6bf9607). Ảnh: `evidence/avd/` (chưa rà để công khai).
Không dùng Note 9 nữa theo yêu cầu của chủ dự án lúc 09:16.

| Mục | Kết quả r14x | Số đo / ghi chú |
|---|---|---|
| Cài đè 0.6.2 lên 0.7.4, mở app | ĐẠT | mở lạnh 2,6–4,2 giây; thư viện trống |
| Thêm kho bằng liên kết `mangayomi://add-repo` | LỖI | hiện hộp chọn hai mục YomiHub; sửa 3652360 |
| RoPhim Vision 01: phát, phụ đề, tua, xoay ngang, PiP | ĐẠT | tua tới giữa phim xong trong 7 giây |
| Đổi máy chủ (Vietsub → NguonC) | ĐẠT | phát tiếp ở 28:06 |
| Thoát rồi mở lại | LỖI | mốc lưu đúng nhưng phát từ sau mốc 12–20 giây; sửa 3652360 |
| Tải phim (Vision 02) | LỖI | "Failed to load m3u8 body", xem thì được; sửa a57b954 |
| Đọc truyện LuotTruyen, giữ trang | ĐẠT | chương 140, mở lại đúng trang 2/8 |
| Ảnh từ sNN.cc3t.net | LỖI | app chèn "/" vào tên miền; sửa fa7364b |
| Thông báo: thẻ "Lỗi" | LỖI | trống dù có hai lần tải lỗi; sửa fa7364b |
| Tor cho toàn thiết bị | ĐẠT | nối khoảng 40 giây; Chrome ngoài app đi qua Tor; tắt xong về VNPT |

Chưa thử: tiểu thuyết, cài đặt, WARP, WireGuard, OpenVPN, DNS, YouTube.
Máy ảo không kiểm được: HDR, giải mã phần cứng thật, pin, cử chỉ thật.
