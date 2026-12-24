# Note 9 (SM-N960N, Android 10) - so lieu truoc/sau 0.7.4
Cach do: `scripts/test/note9_074_lib.ps1` (khung hinh lay tu SurfaceFlinger). May tinh dang dung APK/chay test khi do moc, dien thoai khong bi anh huong.

| Man | 0.7.3.1 (moc) | 0.7.4 r1 |
|---|---|---|
| Khoi dong nguoi | 732 / 744 / 746 ms (luot dau tien 3124 ms) | 772 / 726 / 715 ms (luot dau sau khi cai 2590 ms) |
| Bo nho PSS sau khoi dong | 505 MB | 514 MB |
| Mo tab Them, khoang trong khung lon nhat | 117 ms | 100 ms |
| Mo tab Cap nhat, khoang trong khung lon nhat | 200 ms | 17 ms |
| Cuon Thu vien (6 vuot, app dang ranh) | 2 khung >100 ms, lon nhat 134 ms | 0 khung >33 ms, lon nhat 17 ms |
| Cuon Thu vien khi thu vien dang cap nhat nen (ngay sau khi roi trinh doc) | trung vi 33 ms, 20 khung >100 ms, lon nhat 468 ms | trung vi 33 ms, 18 khung >100 ms, lon nhat 384 ms |
| Cuon Cap nhat, 6 vuot dau | 2 khung >100 ms, lon nhat 134 ms | 0 khung >33 ms, lon nhat 17 ms |
| Cuon Cap nhat sau 20 vuot | 0 khung >33 ms | 0 khung >33 ms |
| Xem phim khi thu vien cap nhat (5 mau x 4 s) | 6 khung >100 ms, lon nhat 201 ms | 5 khung >100 ms, lon nhat 150 ms |
| Trinh doc, 6 vuot | 5 khung >100 ms, lon nhat 401 ms | 4 khung >100 ms, lon nhat 184 ms |
| Dong LocalLibraryScanner (logcat, 4 lan mo app) | 297 | 140 (35 dong moi lan mo) |

Ghi chu:
- Danh sach Cap nhat tren may chi co 128 dong, KHONG du 300 dong de thu dung ca "cuon qua 300 dong".
- Phim "Dao Hai Tac" tap 1180 phat duoc (co tieng, thoi gian chay, ~30 hinh/giay) nhung anh chup man hinh chi thay NEN DEN; chua ro la loi hien hinh hay do cach chup. Phai so lai tren r1 va nhin bang mat.
- 0.7.3.1 khong co chinh co luoi trong Mau Thu Vien / Mau Extension nen khong co moc.

- r1: 40-45 s dau sau moi lan mo app, cuon giat nang (Thu vien toi 652 ms, Them 501 ms, mo Cap nhat 568 ms; luong chinh 70-96% CPU). Chua co so 0.7.3.1 cung dieu kien. Dam may sua viec lam moi kho o 2c9b27b, do lai tren r2.
- Phan lon so do mot luot: chenh lech nho khong co y nghia.

## r2 (341742e, cai de 23:40, dung khi may tinh dang dung r3)
45 giay dau (`scripts/test/n9_do_mo_app_074.ps1`; r1 do tay, khong cung trinh tu nen chi so tuong doi):

| Muc | Luot 1 | Luot 2 | Luot 3 | r1 (1 luot) |
|---|---|---|---|---|
| Khoi dong nguoi | 781 ms | 708 ms | 727 ms | 772 / 726 / 715 |
| Cuon Thu vien o giay 3: lon nhat / so khung >100 ms | 367 / 23 | 367 / 19 | 351 / 20 | 652 |
| Mo Them: lon nhat | 317 ms | 301 ms | 334 ms | |
| Cuon Them: lon nhat / >100 ms | 434 / 13 | 384 / 12 | 350 / 14 | 501 |
| Mo Hoat dong (tab Thong bao): lon nhat | 250 ms | 418 ms | 350 ms | 568 |
| Cuon Thong bao: lon nhat / >100 ms | 351 / 21 | 368 / 20 | 317 / 21 | |
| Luong giao dien ban (>75% CPU) sau khi mo | ~40 s | ~40 s | (lan do dau >55 s) | 40-45 s |

Khi ranh: cuon Thu vien 134 / 17 / 117 ms; mo Them 1036 (lan dau) / 200 / 100 ms; mo Hoat dong 117 / 117 / 150 ms; cuon Cap nhat (161 dong) 184 / 133 / 17 ms.
Cuon Thu vien khi dang cap nhat: 17 / 117 / 17 / 34 / 17 ms - NHUNG luc do cap nhat rat cham (18/4377 trong 3,5 phut, nguon dau danh sach het gio), tai nhe hon r1. Can do lai khi cap nhat chay nhanh.
Co luoi: Thu vien 3 / 5 / 7 / mac dinh dung; trang tien ich (TruyenQQ) 3 / 5 / 7 / mac dinh dung; da tra ve mac dinh.
Loi thay them: moi buoc "Dang cap nhat thu vien (n / 4377)" thanh mot dong trong Thong bao, day 300 dong va day het thong bao khac ra ngoai.

## r3 (794f346) – cài đè 00:24 ngày 24/12
| Việc thử | Kết quả |
|---|---|
| mpv.conf trước / sau khi phát (không sửa tay) | `glsl-shaders=""` / `# glsl-shaders=""` |
| Trùm Cuối 09, Đảo Hải Tặc 1180, mediacodec-copy | có hình, OMX.Exynos.avc.dec |
| Trùm Cuối, Đảo Hải Tặc, giải mã "no" | có hình, giải mã phần mềm |
| Thám Tử Conan (AnimeVietsub), mediacodec-copy | có hình |
| Lăng Thiên | không phát được: máy chủ phim trả HTTP 403 (không phải đen hình) |
| Bật AMD FSR → `glsl-shaders=""` → `change-list glsl-shaders clr ""` | đen → vẫn đen (danh sách 1 mục rỗng) → có hình (0 mục) |
| `gpu-dumb-mode=no`, không shader, 4 cấu hình | đen cả 4; 3 cấu hình có `after rendering: OpenGL error OUT_OF_MEMORY` |
| Xem phim khi thư viện cập nhật (3 lượt, mỗi lượt 5 mẫu x 4 s) | khung >100 ms: 7 / 4 / 4; lớn nhất 184 / 200 / 117 ms (r1: 5 khung, 150 ms; 1 lượt) |

### CPU profile r3 (bản profile, giây 2–45, luồng giao diện)
Lượt 1 (có nhiễu do lấy số giữa chừng) 36,3%; lượt 2 73,5%; lượt 3 74,9% số mẫu nằm trong `_sourceDeserialize`. Nơi gọi: `_ExtensionBadgeWidget` (main_screen.dart:1547) theo dõi cả bảng Source; `fetch_sources_list.dart:458` ghi lại versionLast từng tiện ích mỗi lần mở app; `getSource()` 4,4%. Chỉ thấy isolate main. File: evidence/note9/cpu_r3_lan1..3.txt.

## r4 (5085c21) – cài đè 01:53 ngày 24/12, sao lưu trong app trước khi cài
| 45 giây đầu | Lần mở đầu sau cài | Lượt 1 | Lượt 2 | Lượt 3 |
|---|---|---|---|---|
| Khởi động nguội | 1449 ms | 601 | 522 | 528 |
| Cuộn Thư viện, giây 3: lớn nhất / số khung >100 ms | 17 / 0 | 50 / 0 | 34 / 0 | 17 / 0 |
| Cuộn Thêm: lớn nhất / >100 ms | 17 / 0 | 33 / 0 | 33 / 0 | 17 / 0 |
| Mở Hoạt động: lớn nhất | 3021 ms (chưa rõ, xem dưới) | 334 | 300 | 284 |
| Cuộn Thông báo: lớn nhất / >100 ms | 17 / 0 | 17 / 0 | 17 / 0 | 17 / 0 |

- Luồng giao diện theo 5 giây (1 lượt): 11 / 36 / 30 / 7 / 0 % rồi rảnh (r2: 78–89% tới giây 35–40).
- Phép đo "mở Thêm" (~1050 ms) tính cả khoảng màn hình đứng yên trước khi dòng gợi ý hiện, nên không phải khựng. Phép đo "mở Hoạt động" cùng kiểu, có thể cũng bị như vậy; 3021 ms ở lần mở đầu chưa kiểm.
- CPU profile lần đầu mở Thêm lúc máy rảnh (giây 46–56): 171 mẫu 1 ms trong 10 giây, không hàm nào nổi bật. Không tái hiện được 882 ms của máy Xiaomi.
- Huy hiệu 583 / 178, bằng r3. Tìm kiếm rồi đóng: lưới đủ. "Bỏ qua bộ lọc" chạy. Cỡ lưới 4 mỗi hàng chạy, đã trả về Mặc định.
- Tiến độ cập nhật thư viện: một dòng trong Thông báo.
- Xem phim khi đang cập nhật (3 lượt x 5 mẫu x 4 s): khung >100 ms 3 / 0 / 5; lớn nhất 134 / 84 / 117 ms. Cập nhật có chạy trong lúc đo (log 02:08–02:11).
- Shader: FSR đen, mpv không ghi lỗi nào nên r4 không tự tắt; clear_anime có hình lại 2/2 lần. Anime4K A và Luma: "Cannot open file" vì chuỗi nối bằng ";" (chỉ đúng trên Windows). Đặt danh sách thật cho Luma: nhận 2 tệp, vẫn đen.
- Mở lại tập ở 24:24/24:40: xoay mãi trên 2 phút, không phát (1 lần, bản profile). Cần thử lại.
- Khung "Không phát được video": nút Thử lại gần như chìm vào nền đen.

## r5 (87c5ee1 = f1a2509 + ba9378a) – cài đè 02:39 ngày 24/12, sao lưu trong app trước khi cài
| Việc thử | Kết quả |
|---|---|
| FSR, không bấm gì (qua script và qua bảng Cài đặt) | hộp "Giữ shader này?" đếm 10 giây, shader tắt (n=0), hình trở lại |
| FSR rồi clear_anime khi hộp đang mở | hộp tự đóng, vẫn ở trình phát, có hình |
| Anime4K Mode A (Fast) | nhận đủ 6 tệp, không còn "Cannot open file"; vẫn đen trên Mali-G72, tự tắt |
| Giữ nguyên rồi chọn lại cùng shader | không hỏi lại |
| Script shader cũ trên máy | app tự sửa: 0 dòng `;~~`, 16 set_property_native |
| Bộ lọc MangaDex | sắp xếp chỉ giữ 1 ô; Tình Trạng giữ được 2 ô |
| Ẩn mục đã có trong thư viện (MangaDex) | Slime, Chainsaw Man biến mất; tắt thì hiện lại. Chỉ xét mục cùng nguồn |
| Đề xuất: nhấn giữ thẻ / nhấn giữ lần nữa | dấu hiện ngay / mất, mục đã gỡ |
| Lăng Thiên (embed15.streamc.xyz) | vẫn 403; máy chủ trả trang 403 Cloudflare cho cả máy tính |

- MangaDex đang có từ khoá "romance" của chủ dự án: lưới chỉ còn ô "Tải thêm", không có lời giải thích. Đã xoá tạm để thử và gõ lại đúng như cũ.
- Bấm phát một phim có nguồn chưa cài/đang tắt (AnimeOnsen): chỉ ghi log, màn hình không báo gì.

### streamc.xyz (24/12 03:14): 403 là do app đi HTTP/1.1
HTTP/2 + Referer + User-Agent trình duyệt = 200 (#EXTM3U); HTTP/1.1 cùng header = 403; thiếu Referer hoặc UA Lavf = 403. Cầu /yh_h2 của app trên Note 9: cdn-cgi/trace báo http=http/1.1. Gốc: rust/src/api/rhttp/client.rs `webpki_tls_config()` không đặt alpn_protocols (reqwest 0.13.2 không tự thêm ở nhánh BuiltRustls).

## r6 trên Note 9 (24/12 03:58–04:18)
| Việc | Kết quả |
|---|---|
| Cầu /yh_h2 | http=http/2 (cloudflare trace, 2 máy chủ) |
| Phim streamc.xyz | danh sách phát tải được; đoạn phim ở indoss15.amass15.top bị 403 vì mở thẳng HTTP/1.1 (H2+Referer = 200) → sửa ở b745efa |
| Nút Thử lại | bị vô hiệu hoá (retry rỗng khi chỉ 1 máy chủ) → sửa ở b745efa |
| Conan 1221 | rời sau 24:10 (30 s cuối): phát từ đầu; rời khoảng 23:50: phát tiếp đúng chỗ |
| Nguồn đang tắt (tắt tạm AVSub – AnimeVietsub, đã bật lại) | hiện hộp thoại, có dòng nhật ký |
| MangaDex Phổ biến | "Bộ lọc kết quả đang ẩn 20 mục." |
| Tiếng Anh (đã trả về Tiếng Việt) | Cài đặt trình phát + 5 trang con, Giới thiệu, Dự án GitHub, Play Books: không còn chữ Việt của app |

Lỗi nhỏ: hộp thoại nguồn tắt nói "chương" cho phim và chỉ Duyệt › Tiện ích (ô bật ở Duyệt › Nguồn › nút lọc); Play Books › Yêu thích mở /store/wishlist (400), đúng là /wishlist; "Category 564 of integrated…" dịch sai; "Preferred langauages" sai chính tả; mục YomiHub trong Dự án GitHub còn ghi "(0.5.2)".

## r7 trên Note 9 (24/12 05:10–05:21)
| Việc | Kết quả |
|---|---|
| Sao lưu trong app trước khi cài | 04:55, 24,7 MB, zip nguyên vẹn, đã chép về máy tính |
| Phim nguồn thường (Conan 1221) | phát tốt |
| Phim streamc.xyz | có hình nhưng luôn hết ở giây 6 (2/2 lần). Cầu trả danh sách phát 64193 byte kèm `Content-Range: bytes 0-994/995` khi mpv gửi Range → mpv chỉ đọc 32 KB (75/149 đoạn, mất ENDLIST) → sửa ở b91f992 |
| Nút Thử lại, tải tập streamc.xyz | chưa thử, chuyển sang r8 |

Đã trả lại: mpv.conf (md5 18f544e6…, như trước khi bật log-file tạm), giữ sáng màn hình tắt.

## r8 (cài 05:42 ngày 24/12, cập nhật đè, dữ liệu còn nguyên)

| Mục | Kết quả | Chứng cứ |
|---|---|---|
| streamc.xyz (Lăng Thiên, tập 68): tổng thời lượng | ĐẠT, 10:08 (r7 chỉ 0:06) | ảnh 05:47 |
| streamc.xyz: phát quá 1 phút | ĐẠT (1:09) | ảnh 05:48 |
| streamc.xyz: tua tới giữa | ĐẠT (tới khoảng 5:10, phát tiếp 5:29) | ảnh 05:48 |
| streamc.xyz: mở lại xem tiếp | ĐẠT (5:56, có hình sau 6 giây) | ảnh 05:49 |
| streamc.xyz: tải một tập | CHƯA THỬ ĐƯỢC: thư mục tải trỏ tới thẻ nhớ 7563-670C không có trong máy, app báo PathAccessException, chưa tới bước tải nên chưa biết còn 403 hay không | nhật ký app 05:51:24 |
| Nguồn thường (Conan 1221) | ĐẠT, phát liên tục hơn 7 phút | ảnh 05:54–06:05 |
| Back khi đang phát → cửa sổ nổi (PiP), mở lại app | ĐẠT | ảnh 06:03 |
| Đổi máy chủ giữa phim | CHƯA THỬ: cả hai phim chỉ có một máy chủ | |
| Treo lúc đóng phim | không gặp, nhưng phim được đóng bằng buộc dừng app nên chưa kiểm được | |

Quan sát thêm:
- Thời gian mở phim streamc.xyz: khoảng 144 giây, 95 giây, 6 giây và dưới 46 giây trong bốn lần mở. Hai lần đầu chỉ có vòng xoay, nhật ký app không ghi gì. Chưa rõ nguyên nhân.
- Chạm để hiện thanh điều khiển lúc được lúc không: có loạt 5/5 đúng (06:13:42–06:14:12, ẩn sau 3,3 giây), có loạt hỏng liên tiếp (06:08:22–06:10:20 và 06:11:20–06:12:08), lệnh ẩn chạy 0,32 giây sau cú chạm. Chạm bằng `adb input tap`, chưa kiểm được với ngón tay thật. `mobile.dart` không đổi từ 0.7.2.
- Bảng Phụ đề trên giao diện sáng: tiêu đề "Độ trễ phụ đề" chữ trắng trên nền sáng, gần như không đọc được.
- Sau khi phim chạy hết rồi tua lùi, phim đứng yên (tạm dừng), không tự phát tiếp.
