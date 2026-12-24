# Kết quả chạy thử YomiHub 0.7.4 trên Windows (r8, r11)

Ngày thử: 24/12/2026. Máy: Windows 11 x64 (build 26300). Dữ liệu thử nằm riêng ở `Documents\YomiHub-QA074`, không dùng dữ liệu thật của app đã cài. Bản thử này không phát hành.

"Đạt" là đã thấy trên màn hình hoặc trong nhật ký. "Chưa thử" là chưa có kết quả.

| Mục | Bản | Kết quả | Bằng chứng |
|---|---|---|---|
| Mở app, thư viện truyện và phim | r8 | Đạt | Danh sách và bìa hiện đủ |
| Đóng app | r8 | Đạt | Không còn tiến trình nào, kể cả khi video nhỏ đang phát |
| Shader: hộp giữ tự tắt sau 6 giây; bấm Giữ nguyên | r8 | Đạt | Giữ được "Anime4K: Mode A (HQ)" |
| Kéo cửa sổ video nhỏ | r8 | Lỗi | Chỉ đi được khoảng nửa quãng chuột; 009ccce sửa, thử lại ở r12 |
| Tor khi app nằm trong thư mục có dấu cách | r8 | Lỗi | `Managed proxy at 'D:\A.I' failed at launch` |
| Tor khi app nằm trong thư mục có dấu cách | r11 | Đạt | "Đã kết nối", HTTP 10809, SOCKS 9150, trong 70 giây |
| Hình đứng sau khi tua xa (lỗi C) | r8 | Lỗi | Đứng ít nhất 25 giây, không có vòng xoay; lúc đó máy đang dựng; đo lại khi máy rảnh |
| Bản cài (Setup) | | Chưa thử | |
| Kéo thả tệp | | Chưa thử | |

## RoPhim

Nhà mạng chặn `www.rophimhd.com`, `www.rophim.info`, `rophim.me`. `rophim.mobile` vào thẳng được.

Tiện ích 0.6.9 trên r8: 4 phim đã lưu đều báo danh sách video trống sau 90–105 giây.

Tiện ích 0.7.0 (nhánh `claude/project-thread-iwm7v2`, commit 8f169099) trên r11, đang bật Tor:

| Phim đã lưu | Kết quả |
|---|---|
| Vision, tập 01 | Phát, tự tiếp tục ở 877 giây |
| Tên Cậu Là Gì?, Full | Phát trong vòng 16 giây sau khi bấm |
| Dược Sư Tự Sự (Phần 3), tập 05 | Phát, tự tiếp tục ở 1339 giây |
| Trùm Cuối (Phần 2), tập 05 | Phát sau khoảng 40 giây; lần đầu lỗi `Failed to resolve hostname a.kvp726.com`, app tự thử lại một lần |

- Làm mới Trùm Cuối: từ 5 lên 10 tập, không nhân đôi, tập 01–05 vẫn giữ dấu đã xem.
- Nút Webview: lỗi, mở ra trang tìm Google "www.rophimhd.com" thay vì trang phim.
- Nút Chia sẻ: bảng chia sẻ mở được. Theo mã, link dùng địa chỉ cũ `www.rophimhd.com`.

Tiện ích ở commit 0d0d923 trên r11, đã tắt Tor:

| Phim đã lưu | Kết quả |
|---|---|
| Vision, tập 01 | Phát trong vòng 7 giây |
| Tên Cậu Là Gì?, Full | Phát, tiếp tục ở 31 giây |
| Dược Sư Tự Sự (Phần 3), tập 05 | Phát, tiếp tục ở 1363 giây |
| Trùm Cuối (Phần 2), tập 05 | Phát sau khoảng 30 giây; máy chủ đầu chậm quá 12 giây, app tự đổi máy chủ và tiếp tục ở 1397 giây |

- Làm mới Vision: 8 tập, không nhân đôi. Nút Webview: đạt, mở đúng trang phim trên `rophim.mobile`.
- Nút Chia sẻ với link mới: chưa bấm lại.
- Sau Làm mới, Vision chỉ còn một máy chủ "Server Embed"; trang web có hai nhóm máy chủ.

## Lỗi chưa lặp lại được: mất mốc xem

Vision tập 01 tiếp tục ở 877 giây lúc 07:45:11 và chạy tới 14:56. Lúc 08:01 mốc lưu chỉ còn 8 giây. Khi đó có bật Tor, máy chủ "Vietsub", nhật ký không có dòng nào. Hai lần thử sau, với máy chủ khác và không Tor, lưu đúng.

## r12 Windows (dựng 08:12:58, thư mục dữ liệu thử riêng, không Tor)

| Mục | Kết quả | Số đo / ghi chú |
|---|---|---|
| Tua xa, Rìu Vàng tập 10, 5 lần | ĐẠT | hình mới trong ~1,5 giây cả 5 lần |
| Tua xa, Vision tập 01 "Server Embed", 5 lần | ĐẠT | lần 1 ~2,5 giây, 4 lần sau ~1,5 giây |
| Kéo cửa sổ video nhỏ | ĐẠT | đi theo chuột, thả ra hít mép |
| Trùm Cuối tập 05, danh sách phát bị chặn DNS | ĐẠT phần cầu | không còn dòng "Mở qua proxy cục bộ lỗi lần đầu" |
| Trùm Cuối tập 05, mốc cũ dài hơn máy chủ đang mở | LỖI | nhảy tới 23:16/23:18 rồi đứng; sửa ở afb75ec, chờ thử r13 |
| Thanh điều khiển sau khi tua bằng chuột | LỖI | không hiện lại, 2/2 lần chạy app; sửa ở afb75ec, chờ thử r13 |
| YouTube quá 1 phút | LỖI | ngắt ở 0:50, không sang trình phát web; url tập là mã trần 11 ký tự nên youtubeWatchUrl trả null |
| YouTube: mốc xem và dấu đã xem khi bị ngắt | ĐẠT | mốc 0:00:50 còn, không bị đánh dấu đã xem |
| RoPhim c931045, Vision tập 01 | ĐẠT | có "Vietsub" và "Vietsub #1 (NguonC)" trước và sau Làm mới; đổi máy chủ giữ chỗ; mốc cũ còn |

Sai số các số đo tua xa khoảng 1 giây (chụp ở 1,5 và 2,5 giây).

## r12 (tiếp) và r13 Windows

| Mục | Bản | Kết quả | Số đo / ghi chú |
|---|---|---|---|
| Trùm Cuối tập 05 khi bật Tor | r12 | GIỚI HẠN | a.kvp726.com trả 404 qua Tor, tự sang máy chủ dự phòng, tổng ~35 giây |
| Khung "Không phát được video" khi phim đã chạy | r12 | LỖI | khung nằm lại giữa hình; sửa ở 6bf9607, chờ thử r14 |
| Bảng Chia sẻ | r12 | ĐẠT phần mở | mở rồi đóng, không gửi; nội dung link không hiện trong bảng |
| Thanh điều khiển sau khi tua | r13 | ĐẠT | 5/5 lần, cả khi bật/tắt toàn màn hình bằng F |
| Mốc cũ dài hơn máy chủ đang mở | r13 | ĐẠT | "Máy chủ này chỉ dài 23:16: phát tiếp từ 22:41 thay cho 23:18", chạy sau ~6 giây |
| Dòng "Đã lưu vị trí … khi thoát" | r13 | ĐẠT | đúng 06:46 và 23:18 |

## r14 Windows (6bf9607, dựng 09:20)

| Mục | Kết quả | Số đo / ghi chú |
|---|---|---|
| YouTube quá 1 phút | LỖI | trang YouTube mở đúng phim, không có hộp cookie, nhưng không tự phát; trình phát gốc còn sống bên dưới và mở trang lần hai, màn đen; Quay lại ra trình phát gốc |
| YouTube: mốc xem, dấu đã xem | ĐẠT | 0:00:51–0:00:52, không bị đánh dấu đã xem |

Lưu ý: công cụ chụp màn hình từng ẩn cửa sổ WebView2; chỉ lượt 09:28 (đã được phép nhìn) là tính.

## r15 Windows (fa7364b, dựng 10:41)

| Mục | Kết quả | Số đo / ghi chú |
|---|---|---|
| YouTube mở lại từ mốc, sang trang web, tự phát | ĐẠT | bấm khoảng 10:42:39, trang phát 10:42:54 ở 00:58; chưa nghe được tiếng thật |
| Mốc xem YouTube | ĐẠT | mở lại từ 1:23, trang phát ở 01:28 |
| Thoát khỏi trang web | LỖI CHẶN | mất thanh điều hướng, kẹt ở Lịch sử; mở phim khác rồi thoát thì phim cũ mở lại |

## r16 Windows (0cc7da5, thử 13:51–13:57)

| Mục | Kết quả | Số đo / ghi chú |
|---|---|---|
| YouTube chạy rồi tự sang trang web | ĐẠT | trang phát tiếp ở 01:38 (ngắt 01:33) và 02:12 (ngắt 02:07) |
| Thoát trang YouTube về Lịch sử (hai lượt, cửa sổ thường) | ĐẠT | đủ thanh điều hướng |
| Mở phim khác rồi Quay lại | ĐẠT | Rìu Vàng tập 10, YouTube không tự mở lại |
| Thoát trang YouTube khi đang toàn màn hình | ĐẠT | cửa sổ về cỡ cũ, đủ thanh điều hướng, một lượt |
| Tua tay 10:06 về khoảng 0:20, thoát, mở lại | ĐẠT | lưu 00:31, mở lại ở 31 giây (nhật ký 13:55:14 và 13:55:31) |
| Tên máy chủ RoPhim | LỖI NHỎ | "Relay dự phòng" bị vỡ dấu; mã nguồn tiện ích đúng dấu |

Hình trong trang web không kiểm được ở lượt này: công cụ chụp ẩn cửa sổ WebView2, chỉ dựa vào nhật ký. Chưa nghe tiếng.
