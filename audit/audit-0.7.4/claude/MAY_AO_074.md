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

Máy ảo không kiểm được: HDR, giải mã phần cứng thật, pin, cử chỉ thật.

## r15x (fa7364b), 11:12–12:34

| Mục | Kết quả | Số đo / ghi chú |
|---|---|---|
| Năm liên kết `mangayomi://` | ĐẠT | add-repo và add-button mở YomiHub, hiện hộp "Thêm kho tiện ích"; ba liên kết đăng nhập vào CallbackActivity, không hỏi |
| Mở lại phim (Vision 01) | ĐẠT | lưu 31:05, mở lại vào khoảng 31:00 |
| Luồng phim đứt giữa chừng | ĐẠT | tự nối lại sau 18 giây, chạy tiếp ở 29:49 |
| Tải phim (Vision 02) | LỖI | master có biến thể tương đối `3500kb/hls/index.m3u8` bị ghép vào 127.0.0.1 (404); sửa 513aac0. Một lần 404 thẳng từ máy chủ, chưa rõ nguyên nhân; 0cc7da5 thêm nghỉ giữa các lần thử |
| Ảnh cc3t.net | ĐẠT | trang 1 và 2 trên 30 hiện đủ |
| Tải chương 139, đọc khi tắt mạng | ĐẠT | 8 ảnh |
| Thông báo: thẻ "Lỗi" | ĐẠT | một dòng |
| WARP toàn thiết bị | ĐẠT | cổng 2408 không được, tự sang 500; Chrome đi qua Cloudflare; tắt sạch |
| Từ chối hộp quyền VPN | ĐẠT | báo "Bạn chưa cho phép", Tor trong app vẫn chạy |
| DNS-over-HTTPS | ĐẠT | bật, nguồn phim tải bình thường |
| Tiểu thuyết (Mọt Truyện) | ĐẠT | đọc, cuộn, mở lại đúng 41% |
| 10 trang con Cài đặt | ĐẠT (mở và hiển thị) | chưa đổi từng mục |
| NovelFull.Net | trang chặn | Cloudflare chặn hẳn, không vượt |

Chưa thử: WireGuard (không có tệp .conf), OpenVPN, YouTube.
Lưu ý khi thử: tắt máy ảo bằng `sync` rồi `reboot -p`; `emu kill` làm mất cài đặt vừa đổi.

## r16x (0cc7da5), 13:03–13:30

| Mục | Kết quả | Số đo / ghi chú |
|---|---|---|
| Tải phim (Vision 02) | ĐẠT qua máy chủ phụ | 686 đoạn, 617 MB, 24 phút; H.264 1080p và AAC, 45:06 |
| Tải phim bằng máy chủ chính | LỖI | 404: app gỡ địa chỉ cầu nội bộ và để lại đuôi `&h=…`; sửa c50196a, chờ r17 |
| Xem phim đã tải khi mất mạng | ĐẠT | tiếp gần mốc 1:33, có luồng âm thanh, tua tới 23:51 thấy hình |

## r17x Android 14 (c50196a, thử 14:22–14:35)

| Mục | Kết quả | Số đo / ghi chú | Bằng chứng (evidence/avd) |
|---|---|---|---|
| Tải phim bằng máy chủ chính (RoPhim, Vision tập 03) | ĐẠT | khoảng 1,5 phút, 579 MB, không có dòng "Máy chủ 1/2 không tải được" | r17_ct, r17_tai |
| Độ dài tệp tải | ĐẠT | ffprobe: H.264 1080p 3119,0 s, AAC 3118,8 s; trình phát ghi 51:59 | r17_off |
| Xem khi tắt mạng, tua | ĐẠT | tua tới khoảng 25:44 vẫn có hình | r17_off |
| YouTube bị ngắt thì sang trang YouTube | ĐẠT | ngắt 00:48, trang phát tiếp đúng cảnh; lần hai ngắt 01:10 | r17_w1, r17_pp |
| Tiếng trên trang YouTube | GIỚI HẠN | trang tự phát ở chế độ tắt tiếng, phải bấm nút loa trong trang; bấm xong nút biến mất | r17_pp |
| Thoát trang YouTube bằng mũi tên | ĐẠT | về trang chi tiết, mốc 0:01:10, không bị đánh dấu đã xem | r17_xx |
| Phím Back trên trang YouTube | ĐẠT | vào hình trong hình theo thiết lập có sẵn; mở lại app thì trang còn nguyên | r17_w7 |
| Hình trong hình, phim thường | ĐẠT | hình đủ khung, có phụ đề; mở lại phát tiếp | r17_nn |
| Hình trong hình, trang YouTube | LỖI NHỎ | nửa trái ô nhỏ màu xám, phần còn lại là trang bị cắt; vẫn vậy sau 9 giây | r17_pp, r17_qq |

## r18x Android 14 (7d3e4588, thử 16:00–16:20)

| Mục | Kết quả | Số đo / ghi chú | Bằng chứng (evidence/avd) |
|---|---|---|---|
| Nguồn cục bộ Truyện, Phim, Tiểu thuyết: hiện, mở, đọc hoặc phát, Back về Nguồn | ĐẠT | mỗi loại một tệp thử | r18_c, r18_d, r18_e |
| Trang YouTube tự phát, có tiếng | ĐẠT | `video.muted=false`, âm lượng 1; `dumpsys audio`: AAudio `state:started` | r18_f |
| Hình trong hình, trang YouTube: hình đủ ô | ĐẠT | hết phần xám ở r17 | r18_h, r18_v |
| Hình trong hình, trang YouTube: phim chạy tiếp | GIỚI HẠN | trình phát YouTube tự gọi dừng khi khung còn 228x128, 3/3 lần; mở lại phải bấm Phát. a3d4426 sửa phần mở lại, chưa thử | r18_v, r18_y, r18_z |
| Phím tắt tiếng trong trang YouTube | KHÔNG THỬ | trang di động không hiện nút này | r18_g |
| Back ở ô tìm ngôn ngữ | ĐẠT | đóng bàn phím, đóng ô tìm, rồi mới về Tiện ích | r18_m |
| Tên máy chủ có dấu | ĐẠT | "Vietsub (Relay dự phòng)", mã RoPhim 0.6.9 do r18 tải | r18_ee |
| RoPhim, Vision tập 04 qua mạng | ĐẠT | có hình sau 14–21 giây | r18_bb |

Đã thấy một lần: ngay sau khi cài lại RoPhim, tập 04 quay hơn 35 giây chưa có hình; lần mở sau thì phát được. Chưa rõ nguyên nhân.

## r18 Android 6 (API 23, x86_64, nhân 3.10; thử 16:22–16:46)

| Mục | Kết quả | Số đo / ghi chú | Bằng chứng (evidence/avd) |
|---|---|---|---|
| Cài đè lên 0.7.3.1, dữ liệu còn nguyên | ĐẠT | | |
| Mở app, Back, mở lại | ĐẠT | mở 826 ms, mở lại 87 ms; logcat không có VerifyError, UnsatisfiedLinkError, NoSuchMethodError | |
| Tải kho, cài tiện ích | ĐẠT | client Dart | |
| Nguồn mạng (RoPhim, YouTube) | **LỖI CHẶN** | quay mãi rồi "Không tải được danh sách". aws-lc chờ `RNDGETENTCNT >= 256`, máy đo được 153–190. Nạp đủ ngẫu nhiên thì danh sách YouTube hiện sau 14 giây | a6_24, a6_25 |
| RoPhim: danh sách, phát, tua, cửa sổ nhỏ trong app, vào lại | ĐẠT (kho ngẫu nhiên được nạp bằng tay) | bật DoH, tắt VPN; tua từ 0:33 tới giữa phim 1:18:28 | a6_v, a6_w, a6_x, a6_y |
| YouTube ngắt giữa chừng thì sang trang YouTube | ĐẠT một phần | ngắt ở 0:04 với HTTP 403, trang mở ra; WebView cũ không tự phát, phải bấm Phát | a6_j, a6_k |
| Tor trong app | ĐẠT | "Đã kết nối", HTTP 8118, SOCKS 9050 trong 45 giây | a6_n2 |
| WARP | ĐẠT | có tun0, bắt tay xong, nguồn YouTube tải qua WARP | a6_q |
| RoPhim khi bật WARP | GHI NHẬN | "Không có kết quả"; tắt WARP, bật DoH thì có danh sách. Chưa xem nội dung trang trả về | a6_r, a6_v |
| Tiếng của phim | KHÔNG KIỂM ĐƯỢC | media_kit đặt `ao=null` cho máy ảo API 25 trở xuống; máy thật dùng `opensles` | |
| Tor cho toàn thiết bị, phim và truyện cục bộ | CHƯA THỬ | thử trên r19 | |

Hai lỗi khác thấy ở đây, có trên mọi máy, đã sửa ở 18165e93: tiện ích chưa cài giữ tên và phiên bản cũ; Back ở ô tìm trong Duyệt thoát app.
Bản sửa lỗi chặn: 4b49c8f4 (Android dùng ring), chưa thử.

## r20 Android 6 (615afdc9, thử 17:48–17:58, khởi động lạnh, không nạp ngẫu nhiên)

Gói Android 6 của r20 vẫn mang librust cũ (job quên chạy `scripts/build/a6/update_rust_a6.py`), nên đã thay riêng tệp `librust_lib_mangayomi.so` mới (14.008.280 byte, không còn "aws_lc", "RNDGETENTCNT") vào app trên máy ảo. Gói đúng sẽ có ở bản ứng viên cuối.

| Mục | Kết quả | Số đo / ghi chú | Bằng chứng (evidence/avd) |
|---|---|---|---|
| YouTube, librust cũ | LỖI | quay mãi; entropy 130 | |
| YouTube, librust mới (ring) | ĐẠT | danh sách hiện trong 9 giây; entropy 130–174, ngưỡng đọc 64 | a6r20_a |
| RoPhim, librust mới, DoH bật | ĐẠT | có danh sách, có bìa, phim phát | a6r20_b, a6r20_c |
| Truyện cục bộ (cbz), phim cục bộ (mp4) | ĐẠT | | a6r20_d |
| Tor cho toàn thiết bị | ĐẠT | tun0; tiến trình ngoài app ra mạng bằng 185.220.100.249, có trong danh sách nút Tor; tắt thì về mạng thường | a6r20_e2 |
| logcat: FATAL, VerifyError, UnsatisfiedLinkError | ĐẠT | 0 dòng | |

r19 bị bỏ: cargokit lỗi liên kết (gcc nằm trong đường dẫn có dấu cách) mà Gradle vẫn ra APK mang librust cũ. `build_074_android.ps1` nay dừng khi gặp lỗi này.

## r20x Android 14 (API 34, x86_64; thử 17:59–18:27)

| Mục | Kết quả | Số đo / ghi chú | Bằng chứng (evidence/avd) |
|---|---|---|---|
| YouTube: danh sách | ĐẠT | dưới 9 giây | |
| RoPhim 0.6.9: danh sách | ĐẠT | tắt VPN: 15 giây (DoH tắt), 21 giây (DoH bật); tên miền đầu bị nhà mạng làm treo nên tiện ích chuyển sang tên khác | a14_rp_tatca |
| RoPhim 0.6.9 khi bật WARP | LỖI TIỆN ÍCH | "Không có kết quả", DoH bật hay tắt đều vậy. www.rophimhd.com trả HTTP 200, không chuyển hướng, là trang giới thiệu không có phim; không phải trang chặn hay trang kiểm tra Cloudflare | a14_rp_warp_doh_web, a14_rp_warp_khongdoh, a14_rp_mobile |
| RoPhim sửa ở kho tiện ích (16e8098e), giữ cài đặt cũ, bật WARP | ĐẠT | danh sách ra sau 6 giây | a14_rp_warp_moi (chỉ giữ trên máy) |
| RoPhim: phát phim | ĐẠT | có hình, có tiếng (OpenSL ES started), phụ đề | a14_t |
| NguonC (embed*.streamc.xyz, đi qua /yh_h2) | ĐẠT | có hình, có tiếng; mục Mới Nhất của tiện ích trống | a14_n4, a14_h |
| Tải phim | ĐẠT một phần | tải đủ 1.383 đoạn; máy ảo hết bộ nhớ lúc ghép (cần chỗ gấp đôi), hàng đợi đứng ở 100% và không báo gì | a14_ket3 |
| Back ở ô tìm trong Duyệt | ĐẠT | đóng ô tìm, không thoát app | a14_n3 |
| WARP không nối được | ĐẠT | báo rõ các cổng UDP đã thử; lần sau nối được qua cổng 2408 | a14_v3 |
| Back ở màn hình chính, mở lại app | **LỖI NẶNG** | kẹt ở logo, lần nào cũng bị; r18x và 0.7.3.1 đã phát hành cũng bị. Khởi động dừng ở `Isar.open`: không tệp cơ sở dữ liệu nào được mở, luồng isarworker rảnh | a14_k, ml_r18x, ml_0731, ml_fd |

Mục mở lại trên Android 6: đã thử lại 6 lần liền, đều được (ml_a6, ml_a6_6). Gói Android 6 có sẵn đoạn vá đưa app xuống nền khi Back (build_074_android6.ps1, "A6 finish"), chỉ bật cho Android dưới 7; các gói khác không có.

## r20x Android 10 (API 29, x86_64, nhân 4.14; thử 18:28–18:34)

Ảnh của máy này có thư viện riêng nên chỉ giữ trên máy (tệp PRIVATE_a10_*, PRIVATE_ml_a10_*).

| Mục | Kết quả | Số đo / ghi chú |
|---|---|---|
| Cài đè 0.5.7 lên thẳng 0.7.4 | ĐẠT | thư viện, lịch sử, nguồn đã cài còn nguyên |
| RoPhim (từ 0.1.4 lên bản ở main): danh sách | ĐẠT, chậm | khoảng 50 giây, không VPN |
| RoPhim: phát phim | ĐẠT | có hình, tiếng `state:started` |
| logcat: FATAL, VerifyError, UnsatisfiedLinkError | ĐẠT | 0 dòng |
| Back ở màn hình chính, mở lại app | **LỖI NẶNG** | lần mở lại thứ nhất được, lần thứ hai kẹt ở logo, dừng cùng chỗ với Android 14 |

## r21 (mã 62a68de5, gộp ở wip/0.7.4-may): trạng thái dựng 24/12

| Gói | Kết quả | Giờ |
|---|---|---|
| Điện thoại x86_64 | XONG, librust 14.008.280 byte, không còn aws-lc | 18:40–19:04 |
| Android 6 x86_64 (đã chạy update_rust_a6.py) | XONG | 19:04–19:25 |
| TV x86_64 | XONG | 19:25–19:41 |
| Điện thoại arm64 (Note 9) | XONG | 19:41–20:06 |

## r21x trên Android 14 (24/12, 20:07 trở đi)

| Mục | Kết quả | Chi tiết |
|---|---|---|
| Back ở màn hình chính, mở lại từ biểu tượng, 6 lần | ĐẠT 6/6 | cùng tiến trình 4062, không lần nào kẹt ở logo |
| Mở lại bằng `am start` và từ danh sách gần đây | ĐẠT | |
| "Don't keep activities", mở lại 3 lần | ĐẠT 3/3 | logcat có "engine was destroyed, restarting the process" cả 3 lần; cài đặt đã trả về 0. `settings put` chỉ có hiệu lực sau khi khởi động lại máy ảo |
| WARP toàn thiết bị, vuốt app khỏi danh sách gần đây, mở lại 3 lần | ĐẠT 3/3 | tiến trình cũ còn sống vì VPN, app tự khởi động lại; WARP tự nối lại; trang VPN hiện đúng "Đã kết nối" |
| Mở từ liên kết trong Chrome, Back | ĐẠT | app tắt hay đang chạy đều về Chrome; mở lại từ biểu tượng vào được |
| Back đóng trang con, ô tìm ở Duyệt | ĐẠT | |
| NguonC 0.5.15 (18c79257): Mới Nhất | ĐẠT | có phim |
| NguonC: tải Ultraman Orb tập 4 | **KHÔNG ĐẠT** | app báo tải xong nhưng `Tập 4.mp4` 323.472 byte là văn bản #EXTM3U (752 đoạn), không phải phim |
| RoPhim: tải Ebenezer 1,64 GB, đo lúc ghép | ĐẠT | ổ trống giữ 0,95–1,0 GB suốt lúc ghép, đoạn tạm được dọn |
| Phát ngoại tuyến phim đó, không mạng | ĐẠT | có hình, tiếng, tua giữa và gần cuối phim |
| Hình trong hình với phim | ĐẠT | mở lại chạy tiếp; đóng X hết tiếng; mở lại app được |
| Hình trong hình với YouTube: đóng X | ĐẠT | hết tiếng, trang không phát ngầm |
| Hình trong hình với YouTube: mở lại chạy tiếp | **KHÔNG ĐẠT 3/3** | app không gửi lệnh "play" sau khi mở lại. d29f264b sửa, thử ở r22 |
| Hàng đợi báo lỗi khi hết hẳn bộ nhớ | CHƯA THỬ | thử ở r22 |

## r21 trên Android 10, Android 6, TV

| Máy | Mục | Kết quả |
|---|---|---|
| Android 10 (r21x) | Back rồi mở lại 6 lần; `am start`; danh sách gần đây | ĐẠT (ảnh riêng tư, không đưa lên) |
| Android 10 | "Don't keep activities", mở lại 3 lần | ĐẠT 3/3, có đủ dòng log |
| Android 6 (r21) | Back rồi mở lại 6 lần | ĐẠT 6/6 |
| Android 6 | "Don't keep activities", mở lại 3 lần | ĐẠT 3/3, có đủ dòng log |
| TV | r21 | CHƯA THỬ: gói r21 dựng nhầm loại x86_64, máy ảo TV chỉ chạy armeabi-v7a. Bản r18 cũ mở lại 2/2 không kẹt. Thử ở r22 |

## r22 (code d29f264b), bản ứng viên cuối – 24/12/2026

| Máy | Mục | Kết quả |
|---|---|---|
| Note 9 (Android 10, máy thật) | Cài đè, giữ dữ liệu; Back rồi mở lại | ĐẠT 6/6 |
| Note 9 | NextPhim: hình, tiếng, phụ đề, hình trong hình | ĐẠT |
| Note 9 | YouTube: hình, ô nhỏ, mở lại chạy tiếp | ĐẠT. Trang YouTube không có tiếng tới khi chạm biểu tượng loa (2/2): giới hạn đã biết |
| Note 9 | Cuộn thư viện | ĐẠT: trung vị 16,7 ms, p95 17 ms |
| Note 9 | Tải và phát ngoại tuyến | CHƯA THỬ: thư mục tải trong app trỏ vào thẻ nhớ đã tháo |
| Android 14 (máy ảo) | NguonC 0.5.14 tải tập 4 Ultraman Orb (387 MB) | ĐẠT; phát ngoại tuyến đã thử với tệp cùng cỡ tải bằng NguonC 0.5.15, chưa phát lại tệp 0.5.14 |
| Android 14 | RoPhim 0.6.9 sau khi chọn rophim.mobile | ĐẠT: hình, tiếng, phụ đề. Tên miền mặc định bị nhà mạng chặn |
| Android 14 | YouTube, ô nhỏ, mở lại chạy tiếp, X tắt tiếng | ĐẠT |
| Android 14 | Hết hẳn bộ nhớ khi đang tải | ĐẠT: còn 0 KB, app không sập, tập báo lỗi đỏ, tệp dở tự dọn |
| Android TV (máy ảo, armeabi-v7a) | Back rồi mở lại; YouTube; AnimeVietsub | ĐẠT 6/6; cả hai có hình và luồng tiếng |
| Android 6 (máy ảo) | Back rồi mở lại; YouTube | ĐẠT 4/4; YouTube cần chạm nút phát một lần. Tiếng không kiểm được trên máy ảo này |
| Windows 11 | Setup.exe cài đè 0.7.3.1 | ĐẠT: 0.7.4+10069, thư viện còn nguyên |
| Windows 11 | Bản cài: phát phim, đóng bằng X, mở lại | ĐẠT, có hình; chưa đo tiếng |
| Windows 11 | Bản portable: mở, xem tiếp đúng 53 giây, đóng | ĐẠT, có hình; chưa đo tiếng |
| Windows 11 | appxbundle | Chữ ký khớp YomiHub-RootCA.cer kèm theo. CHƯA CÀI: phải thêm chứng chỉ gốc vào kho tin cậy của Windows |
| Samsung TV | .wgt 0.7.4 | Đã ký, đúng phiên bản; CHƯA THỬ trên TV |

## Để sau 0.7.4

- **YouTube trên Note 9 không có tiếng tới khi chạm loa.** Lặp lại: mở một video YouTube, app chuyển sang trang YouTube, hình chạy mà không có tiếng. Giả thuyết: `web_player.dart` đặt `soundAsked` ngay lần gọi đầu, kể cả khi video chưa bị tắt tiếng; hoặc `soundOn` bỏ cuộc khi trình duyệt dừng phim sau khi bật tiếng. Cần đo nhánh nào chạy.
- Thư mục tải trỏ vào thẻ nhớ đã tháo thì tải lỗi `PathAccessException`; nên báo rõ và gợi ý chọn thư mục khác.
- Android 6: trang YouTube không tự phát.
- HayChill: ô tìm bỏ qua từ khoá.
