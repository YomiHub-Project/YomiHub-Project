# Danh sách bài thử 0.7.7

Chủ dự án yêu cầu (01/01/2027 15:35): dùng lại các bài thử của phiên trước. Nguồn: `tests/0.7.6/RESULTS_076.md`, bổ sung bài của `tests/0.7.5`. Công cụ: `scripts/test/{avd,n9}_077.sh`, `tv_077_lib.sh`, `make_samples_077.py`, `tizen/tools/test/`. Cột "0.7.6" là kết quả lần trước; cột "0.7.7" chỉ điền sau khi thử trên gói cuối.

## A. Tự động
| # | Bài | 0.7.6 | 0.7.7 |
|---|---|---|---|
| A1 | Toàn bộ kiểm thử đơn vị | 1.730 đạt, 2 bỏ qua, 1 hỏng khi máy bận | Mã cuối 09:49: 1.932 đạt, 2 bỏ qua, 4 bài cũ đã sửa và đạt |
| A2 | `flutter analyze` | Không lỗi | |
| A3 | Samsung TV: `bridge`, `detail_cancel`, `source_errors`, `tv_e2e` | Đạt | |
| A4 | Nguồn phim Samsung TV với trang thật (`sources.mjs`) | 18/31 lấy được phim | |

## B. Galaxy Note 9 (Android 10, thư viện thật, chỉ cài đè)
| # | Bài | 0.7.6 | 0.7.7 |
|---|---|---|---|
| B1 | Cài đè giữ thư viện | Đạt | Đạt (bản thử 3): 4.377 mục truyện, bộ lọc và vị trí đọc còn nguyên |
| B2 | Phim AVSub phát tiếp đúng chỗ, tua, hình trong hình | Đạt | Đạt (bản thử 3): phát tiếp từ Lịch sử, tua 14:59 → 17:56, cửa sổ nhỏ trên màn hình chính |
| B3 | Anime47 sau khi đăng nhập | Đạt | Đạt (bản thử 4): tập 191 có hình sau khoảng 40 giây, hình chạy liên tục |
| B4 | Thanh điều khiển hiện 3 giây với bút, chuột | Đạt | Đạt (bản thử 4): hiện khoảng 2,5–3 giây, đo bằng `n9_do_thanh_dk.py` (cú chạm adb có kèm sự kiện rê như bút) |
| B5 | Đọc truyện tiếp, Thống kê, Lập chỉ mục tải xuống, chi tiết, lối tắt (0.7.5) | Đạt | Bản thử 3: Thống kê, chi tiết, đọc tiếp đạt; bản thử 4: lập chỉ mục tải xuống đạt (thư mục rỗng thì giữ bản ghi cũ). Lối tắt: mở nguội đạt, mở khi ứng dụng đang chạy **KHÔNG đạt** (về Thư viện); đã sửa cờ `flutter_deeplinking_enabled` trong AndroidManifest, chờ bản thử 6 |
| B6 | Tải và xem ngoại tuyến | Chưa thử | ĐẠT trên gói cuối, xem mục "Note 9, gói cuối" |

## C. Android 14 (máy ảo x86_64)
| # | Bài | 0.7.6 | 0.7.7 |
|---|---|---|---|
| C1 | Nâng cấp từ bản trước giữ thư viện | Đạt | Đạt (cài đè bản thử 0.7.7) |
| C2 | Ba bộ AVSub, hình trong hình, tua, tốc độ | Bản 15:49 đạt; gói cuối bị Cloudflare chặn máy ảo | Shinja Zero đạt: xem, tua, tải. Hình trong hình: không thử lại với gói cuối |
| C3 | Lời nhắc sau 15 giây, nút "Xem trang gốc" | Đạt | Android 10: đạt, sau 20 giây có lời nhắc và nút |
| C4 | 320 dp với cỡ chữ 1,5 lần; sao lưu, khôi phục; cập nhật tiện ích; Nguồn cục bộ (0.7.5) | Đạt | Không thử lại với gói cuối |

## D. Android 6.0 (máy ảo x86_64)
| # | Bài | 0.7.6 | 0.7.7 |
|---|---|---|---|
| D1 | Nâng cấp giữ dữ liệu (0.7.7: Isar 3.3.2 → 3.4.1 đã vá) | Đạt | Đạt (0.7.6 → 0.7.7) |
| D2 | Thời gian mở app, đọc CBZ, cập nhật tiện ích, phim trên máy | Đạt | Mở app, CBZ, phim trên máy: đạt. Cập nhật tiện ích: không thử lại |
| D3 | YouTube | Chưa đạt (403, phải bấm "Xem trang gốc") | Không thử lại |

## E. Android TV 14 (máy ảo armv7)
| # | Bài | 0.7.6 | 0.7.7 |
|---|---|---|---|
| E1 | Nâng cấp giữ dữ liệu; tên "YomiHub Android TV" | Đạt (tên đổi sau) | Đạt (cài đè bản thử 15) |
| E2 | Không có Comic, Novel, Google Play Books, Booru, Tủ Sách | Đạt | Đạt |
| E3 | Phát, tạm dừng, xem tiếp, tua, bảng cài đặt, tốc độ bằng phím điều khiển | Đạt | Phát, tua, bảng cài đặt: đạt |
| E4 | Đóng ô tìm về kính lúp; cửa sổ nhỏ ẩn khi vào Short; mở lại không đen màn (0.7.5) | Đạt | Không thử lại với gói cuối |

## F. Windows 11 x64
| # | Bài | 0.7.6 | 0.7.7 |
|---|---|---|---|
| F1 | Setup.exe cài đè giữ dữ liệu, xoá tệp cũ còn sót | Đạt | Đạt (trên bản chép của 0.7.6) |
| F2 | Bản portable; nội dung và chữ ký gói AppX | Đạt | Đạt (nội dung); chưa cài trực tiếp |
| F3 | Phim AVSub trong trình phát của ứng dụng; trailer YouTube | Đạt | AVSub đạt; trailer YouTube không thử lại |
| F4 | Cửa sổ 800×600 trên 17 màn; thoát không còn tiến trình (0.7.5) | Đạt | Thoát không còn tiến trình: đạt; 17 màn không thử lại |
| F5 | Cài trực tiếp `.appxbundle` | Chưa thử | Chưa thử |

## G. Samsung TV (UA55MU6500, Tizen 3.0)
| # | Bài | 0.7.6 | 0.7.7 |
|---|---|---|---|
| G1 | Cài đè giữ thư viện, lịch sử, vị trí xem, cài đặt | Đạt | |
| G2 | Nạp đủ nguồn (0.7.7: 42), mở 9 màn chính, không nút nào vượt mép | 41/41, đạt | |
| G3 | Chạy từng nguồn không phải 18+ | 20/31 phát được | |
| G4 | AVSub: tua, tạm dừng, bảng máy chủ, xem tiếp | Đạt | |
| G5 | BLVietsub (HLS fMP4), YouTube, VTV1, HiHiPhim, HHPanda | Đạt; YouTube 403 khi tua tới cuối | |
| G6 | Tập không có bản tiếng Việt thì báo lỗi, không mở tiếng khác | Đạt | |
| G7 | Trang web của nguồn (`yhweb:`): chỉ còn phim đầy màn, không còn quảng cáo; mở con trỏ thì thấy lại trang; quảng cáo đầu phim không làm mất chỗ xem hay nhảy tập | Trang giả lập: đạt trên Chromium mới và Chromium 47. Chưa thử trên TV thật | |
| G8 | Quảng cáo ghép trong danh sách HLS bị cắt, tua qua chỗ cắt không lỗi | **ĐẠT trên TV thật 02/01/2027** (phim "Fail Safe", KKPhim): danh sách gốc 6763,86 giây, qua cầu nối còn 6704,12 giây; cắt 5 đoạn ở 176 giây và 1 đoạn 34,7 giây ở 900 giây; phát và tua qua hai chỗ nối 176 và 875 giây không lỗi | |

## H. Bài thêm cho phần mới của 0.7.7
| # | Bài | 0.7.7 |
|---|---|---|
| H1 | Booru, Tủ Sách, Play Books, VPN sau khi tách gói: mở được, cài đặt cũ còn nguyên | Đạt (Note 9, bản thử 3): mở được cả bốn; Tủ Sách trống từ trước khi nâng cấp |
| H2 | Chữ dọc kiểu Nhật: bật/tắt giữa chương giữ chỗ đọc | |
| H3 | Tạm dừng và tiếp tục hàng đợi tải; thẻ bộ lọc trong Thư viện; thẻ di cư | |
| H4 | HihiSex (Issue 11); nguồn vBook `210CB`; CBHentai | Windows 21:31: HihiSex phát được bằng trình phát của trang. CBHentai: không tải được danh sách (tiện ích APK, lỗi ClassCast trên máy chủ Java, ứng dụng có chỉ cách khắc phục). 210CB v3.0.5: danh sách rỗng, trang hentaicube.xyz chặn bằng Cloudflare (403), ứng dụng báo "403 Failed to bypass Cloudflare" và có nút mở trang xác minh; cần người dùng xác minh nên chưa kiểm được Popular/Latest |
| H6 | Màn Cập nhật gộp tập mới theo bộ trong ngày, mở và đóng nhóm | Đạt (Note 9, bản thử 3) |
| H5 | Video ngắn bỏ qua bài không có phim | |

## I. Trình phát của AVSub và HihiSex (chủ dự án thêm ngày 01/01/2027)
Tiện ích AVSub trong Yomi-Extension Repo. Mỗi bộ: mở chi tiết, phát tập đầu và một tập giữa, tua, đổi máy chủ; rồi bấm WebView ở màn chi tiết và trong trình phát, trang mở ra phải đúng bộ và đúng tập.
| # | Bộ | Phát | WebView đúng trang | Bản thử mới (Note 9) | Bản thử mới (Windows) | Gói cuối (Note 9) | Gói cuối (Windows) |
|---|---|---|---|---|---|---|---|
| I1 | Shinja Zero no Megami-sama to Hajimeru Isekai Kouryaku | 0.7.6 và 0.7.7 (bản thử 3) + AVSub 0.7.11: tập 12 đạt (Note 9) | Đạt trên cả hai bản: màn chi tiết ra đúng phim, trong trình phát ra đúng tập 12 | Đạt (bản thử 5): tập 12 phát, trang trong trình phát đúng tập 12 | | | |
| I2 | Kyouran Reijou Nia Liston: Byoujaku Reijou ni Tensei shita Kamigoroshi no Bujin no Karei Naru Musouroku | 0.7.6: tập 8 đạt; 0.7.7 (bản thử 3): tập 12 đạt (Note 9) | Đạt trên cả hai bản: đúng phim, đúng tập | Đạt (bản thử 5): tập 12 phát, có phụ đề, đúng trang; hơn 18 giây mới có máy chủ | | | |
| I3 | Dark Summoner to Dekiteiru | 0.7.6 và 0.7.7 (bản thử 3) + AVSub 0.7.11: tập 7 đạt (Note 9); tập 8 trang chưa có (đã xem trang bằng Chrome 01/01/2027), báo đúng lý do, không còn dòng kỹ thuật | Đạt trên cả hai bản: đúng phim, đúng tập 7 | Đạt (bản thử 5): tập 7 có hình sau 20 giây, đúng trang tập 7 | | | |
| I4 | Seitokai ni mo Ana wa Aru! | 0.7.6 và 0.7.7 (bản thử 3) + AVSub 0.7.11: tập 12 đạt (Note 9), lần đầu chờ hơn 20 giây | 0.7.7: đúng phim, đúng tập 12. 0.7.6: LỖI ở ứng dụng: bấm WebView khi trang phim chưa tải xong (0 tập) mở trang 404; sửa trong 0.7.7 | Đạt (bản thử 5): tập 12 có hình sau 17 giây, xem tiếp đúng chỗ, đúng trang | | | |
| I5 | Vài video của nguồn HihiSex (ảnh làm mờ phần phim, chỉ đưa lên kho riêng tư) | Đạt với 2 video trên máy ảo Android 14, bản thử 4, HihiSex 0.7.11: phát bằng trình phát của trang, thời gian chạy đều | Đạt: trang chi tiết mở đúng trang từng video; quả địa cầu trong trình phát hiện đúng trang | HihiSex chưa cài trên máy này; thử trên máy ảo | | | |
| I6 | Tải xuống từng bộ ở I1–I5, tắt mạng rồi xem lại (gồm phim chỉ phát trong WebView) | BẮT BUỘC để phát hành (chủ dự án 01/01/2027 20:35). Đạt khi: tải đúng máy chủ WebView đang xem, lệch độ dài không quá 2 giây, đúng tiếng và phụ đề, ngắt mạng rồi tua đầu, giữa, cuối đều chạy. Cần cả I1–I4 và ít nhất 1 video HihiSex | – | | Dark Summoner tập 7 (bản 21:04): ĐẠT. Máy chủ trang web abyssplayer, 1080p, 257.242.612 byte, 722,73 giây = phim gốc, tiếng Nhật (theo thẻ trong tệp), phụ đề Việt trong hình, tua 0:21, 6:05, 11:33 chạy, lúc phát không có kết nối ra ngoài (chưa ngắt mạng thật). Shinja Zero tập 11 (bản 21:31): TỆP TẢI ĐẠT. Máy chủ "AnimeVietsub (web)" đang xem, 720p, 242.256.510 byte, 1.420,14 giây = 23:40 của phim gốc, có tiếng ở đầu, giữa, cuối (đo âm lượng, chưa nghe, tệp không ghi ngôn ngữ), phụ đề Việt trong hình; phát lại trong ứng dụng, tua đầu, giữa, cuối chạy; chưa ngắt mạng thật. Nia Liston tập 11 (bản 21:31): ĐẠT như Shinja Zero, 720p, 258.466.417 byte, 1.442,48 giây = 24:02, phụ đề Việt trong hình; lúc mở ứng dụng tự chọn BiliBili, đổi tay sang "AnimeVietsub (web)" rồi tải; chưa ngắt mạng thật. Seitokai tập 12 (bản 21:31): tệp tải đủ, 1080p, 433.129.694 byte, 1.419,97 giây, tiếng Nhật theo thẻ; phát lại trong ứng dụng, tua giữa, cuối, đầu chạy, phụ đề Việt trong hình; chưa ngắt mạng thật. HihiSex: 1 video 1.383.368.108 byte, 1080p, 3.581,89 giây = 59:42 (trình phát ghi 59:41), có luồng hình và tiếng; chỉ kiểm bằng số liệu, không mở hay trích khung hình, phần hình để chủ dự án tự xem; 2 video khác tải hỏng vì máy chủ ảnh fqcdn.top/TikTok nén lại làm mất nhiều đoạn (mẫu 36 video: 31 mất đoạn, 5 nguyên ở các đoạn đã thử) | | |

**Phạm vi thử HihiSex (chủ dự án 02/01/2027 09:07):** không thử trên Note 9, máy ảo là đủ. Không cài HihiSex, không bật nguồn 18+ trên máy đó.

**Ngắt mạng trên Windows:** bỏ qua theo yêu cầu chủ dự án 02/01/2027. Không tính là đạt. Phần tải và phát lại trên Windows ở I6 vẫn giữ kết quả cũ.

**Phạm vi thử Samsung TV (chủ dự án 01/01/2027):** không thử các nguồn 18+ trên bản Samsung TV, chỉ thử nguồn thường như 4 bộ AVSub. Không gỡ nguồn nào khỏi bản TV. Trên các nền tảng khác, phim 18+ chỉ kiểm bằng số liệu tệp (độ dài, kích thước hình, có hình và tiếng, giải mã không lỗi), không mở hay trích khung hình.

## Kết quả 01/01/2027, 22:40–23:40

**Note 9, bản thử 7, I6 (tải từ máy chủ trang web, bật chế độ máy bay, mạng báo "Network is unreachable"):**

| Tập | Máy chủ, tiếng, phụ đề | Tệp | Ngắt mạng: mở, tua đầu, giữa, cuối |
|---|---|---|---|
| Dark Summoner tập 7 | AnimeVietsub (web); tiếng Nhật; phụ đề Việt trong hình | 257.242.612 byte, 1080p, 722,73 giây = 12:02, tiếng trung bình -22,5 dB | Đạt (0:35, 6:07, 11:38) |
| Nia Liston tập 12 | AnimeVietsub (web); thẻ tiếng không ghi (und); phụ đề Việt | 219.564.577 byte, 720p, 1.442,46 giây = 24:02, tiếng trung bình -28,0 dB | Đạt (1:05, 12:07, 23:09) |
| Shinja Zero tập 12 | AnimeVietsub (web); tiếng Nhật; phụ đề Việt | 269.622.536 byte, 1080p, 1.420,05 giây = 23:40, tiếng trung bình -23,2 dB | Đạt (1:04, 11:56, 22:47) |
| Seitokai tập 12 | AnimeVietsub (web); tiếng Nhật; phụ đề Việt | 433.129.694 byte (bằng đúng bản tải trên Windows), 1080p, 1.419,97 giây = 23:39, tiếng trung bình -25,1 dB | Đạt (1:04, 11:56, 22:48) |

- Khi ngắt mạng, thẻ Lịch sử Xem mở tập kế chưa tải (tập vừa tải đã chạy hết) và báo "danh sách phim công khai không trả lời"; cần báo rõ là không có mạng.

**Samsung TV UA55MU6500 (Tizen 3.0), bản 0.7.7 cài đè, thư viện và lịch sử còn nguyên; điều khiển bằng phím giả lập qua CDP, chưa nhìn hình hay nghe tiếng:**

| Bài | Kết quả |
|---|---|
| Shinja Zero tập 1, 2 (AnimeVietsub Vietsub, AVPlay) | Phát, tạm dừng, tua, đổi tập đạt; tập 2 chờ hơn 20 giây |
| Đổi máy chủ web rồi về máy chủ chính | Giữ vị trí 03:30, phim cũ dừng hẳn |
| Nia Liston tập 11 (BiliBili Vietsub, HTML5) | Phát, tua tới 711 và 1321/1442 giây, thoát sạch: đạt |
| Dark Summoner tập 7, Seitokai tập 12 (chỉ có máy chủ web) | Không phát được: trình duyệt Tizen 3.0 báo SyntaxError ở `pl.watchbk2.js` (khai báo `let`/`class`) và `jwplayer.js` 8.38.2 của trang |
| HHPanda | Trang từ chối nhúng (X-Frame-Options: SAMEORIGIN) |
| RoPhim | Trang từ chối nhúng (CSP frame-ancestors) |
| Anime47 | Phim đầu danh sách đòi đăng nhập; Naruto Movie 1 phát qua KKPhim |
| HotPhim, PhimMoiHD, XemPhimGi, HiHiPhim, PhimTV (trang web) | Không phát: trình phát của trang (ArtPlayer, JW Player, `streamLib.js`) báo SyntaxError vì dùng cú pháp mới. Tắt webclean thử lại PhimTV: y hệt, nên không phải do phần bỏ quảng cáo |
| PhimTV, khung cao 0 | Trang đặt chiều cao khung bằng lớp `.ratio` của Bootstrap 5 dựa trên biến CSS; trình duyệt của TV (Chromium 47) không có biến CSS |

### Samsung TV, 02/01/2027, sau PR 16
- PhimTV: khung phim từ cao 0 thành 1050x591 ở cả hai tầng, nhưng phim vẫn không phát vì tệp `streamLib.js` của trang dùng `import`. Đây là giới hạn của Tizen 3.0, dừng ở đây.
- Thử xong đã xoá 7 mục lịch sử, 4 vị trí xem và 64 dòng nhật ký do bài thử tạo ra; 9 mục lịch sử cũ, thư viện và cài đặt giữ nguyên.

### Tiện ích AVSub 0.7.12 (kho 0.1.7.2), máy ảo Android 14, bản thử 7, 02/01/2027
| Phim | Kết quả |
|---|---|
| Mizu Zokusei no Mahoutsukai | AVSub 0.7.9 và 0.7.11: WebView mở nhầm AnimeHay hoặc trang tìm kiếm. 0.7.12: đúng `…-a5685/`; tập 1 `tap-01-107209.html` và tập 12 `tap-12-108879.html` phát đúng bằng máy chủ web |
| Shinja Zero, Nia Liston, Dark Summoner, Seitokai | WebView mở đúng trang phim (a6137, a6122, a6142, a6109) |

Chưa thử 0.7.12 trên Note 9 và Windows.

### Samsung TV với AVSub 0.7.12, 02/01/2027 02:28
- Gói wgt sha256 `b0637c6fd858df22…`, cài đè, dữ liệu cũ giữ nguyên.
- Mizu Zokusei (a5685), Shinja Zero (a6137), Nia Liston (a6122), Dark Summoner (a6142), Seitokai (a6109): nguồn trả đúng trang phim, 4–6 giây mỗi bộ.
- Mizu Zokusei tập 1, máy chủ AnimeVietsub #Hà Nội (Vietsub): chạy và tua tới 700/1434 giây, 1920x1080. Danh sách máy chủ mất hơn 22 giây mới có.
- Máy chủ web có đúng địa chỉ tập 1, nhưng trang này không phát được trên Tizen 3.0 (đã biết). Không thêm mục nào vào lịch sử.

### Máy ảo Android 14, bản thử 8, 02/01/2027 02:35–02:55
| Việc | Kết quả |
|---|---|
| Cài đè lên hồ sơ cũ | Đạt: thư viện, lịch sử còn nguyên |
| Cập nhật AVSub 0.7.9 và HihiSex 0.7.11 lên 0.7.12 từ kho chính | Đạt |
| PR 16: phim lưu bằng AVSub 0.7.9 (link cũ), bấm WebView | Đạt: tự tìm lại, ra `…/mizu-zokusei-no-mahoutsukai-a5685/` sau khoảng 40 giây |
| PR 17: mở tập chưa tải khi bật chế độ máy bay | KHÔNG đạt: hiện "Không phát được video". Đã sửa mã, chờ bản thử 9 |
| Huỷ tải giữa chừng (34%, 1,1 GB) | Đạt: trả lại hết dung lượng, không còn tệp tạm |
| HihiSex, tải từ máy chủ WebView | KHÔNG đạt ở 1 trong 2 video: lưu nhầm quảng cáo 10 giây. Đã sửa mã, chờ bản thử 9. Video kia tải đều tới 34% rồi dừng vì máy ảo thiếu chỗ |
| CBHentai 0.7.12, CBHentai (Kotatsu) 0.1.9 | Chưa kiểm được: hentaicube.xyz chặn bằng Cloudflare (403). 210CB dùng cùng trang |

**Bản thử 9 (APK 03:23, 02/01/2027), chạy trên máy ảo Android 14, không phải Note 9:**

| Bài thử | Kết quả |
|---|---|
| HihiSex: tải từ máy chủ WebView, ngắt mạng, mở và tua | ĐẠT. 947.168.252 byte, 1080p, 1.978,06 giây = phim trên trang (1.978); giải mã hết tệp không hỏng. Chế độ máy bay, không có đường ra mạng: tua 16:48, 31:08, 01:35, đồng hồ chạy tiếp. Chỉ kiểm số liệu, không xem hình |
| HihiSex: phim hỏng sẵn trên trang | ĐẠT. 1 phim trang tự ghi "đang lỗi", 2 phim mất đoạn; ứng dụng không lưu tệp hỏng, với phim mất đoạn thì báo thiếu từ giây nào |
| Mở tập chưa tải khi không có mạng | ĐẠT: "Không có mạng, và tập này chưa được tải về máy" |

**Bản thử 9 trên Note 9 (Android 10), AVSub cập nhật 0.7.11 → 0.7.12 từ kho chính:**

| Bài thử | Kết quả |
|---|---|
| Cài đè, thư viện còn nguyên | ĐẠT |
| Nút WebView của "Shinja Zero" đã có trong lịch sử từ trước | ĐẠT, mở đúng trang phim trên AnimeVietsub sau khoảng 30 giây |
| Mở tập chưa tải (Shinja Zero tập 10) khi bật chế độ máy bay | ĐẠT, báo sau vài giây; đã tắt chế độ máy bay |
| Ghi phim từ trang web, chuyển ứng dụng ra nền khi đang ghi (Shinja Zero tập 11) | ĐẠT: 242.256.510 byte, bằng tệp đã kiểm trên Windows (1.420,14 giây); xong lúc 04:22 khi ứng dụng ở nền |
| Bấm tải rồi ra nền ngay | KHÔNG đạt ở bản thử 9 (báo "Không tìm thấy phim" sau 75 giây); đã sửa, chờ bản thử 10 |
| Tải từ máy chủ BiliBili có phụ đề đưa thẳng nội dung | KHÔNG đạt ở bản thử 9 (mất phim, chuyển sang máy chủ khác); đã sửa, chờ bản thử 10 |

**Bản thử 10 (APK 04:37, 02/01/2027):**

| Bài thử | Máy | Kết quả |
|---|---|---|
| Phim hợp nhất 2 nguồn (Mizu Zokusei, AVSub + NguonC), nút WebView khi "Nguồn đọc" là NguonC | Máy ảo Android 14 | ĐẠT: `phim.nguonc.com/phim/mizu-zokusei-no-mahoutsukai` |
| Như trên, "Nguồn đọc" là AVSub | Máy ảo Android 14 | ĐẠT: `animevietsub.zone/phim/mizu-zokusei-no-mahoutsukai-a5685/` |
| AVSub, máy chủ BiliBili, phụ đề đưa thẳng nội dung (Shinja Zero tập 10) | Note 9 | ĐẠT: phim 1.419,96 giây, 360p, phụ đề tiếng Việt 332 câu |
| Bấm tải rồi ra nền ngay | Note 9 | KHÔNG đạt: quay lại ứng dụng thì trang không tự phát, 75 giây sau báo lỗi. Sửa lần 2: chờ ứng dụng hiện rồi mới mở trang, và tải lại trang khi quay lại; chờ bản thử 11 |

**Bản thử 11 và 12 (02/01/2027, Note 9):**

| Bài thử | Bản | Kết quả |
|---|---|---|
| Bấm tải rồi ra nền ngay, tập 09 (AVSub) | 11 | KHÔNG đạt: quay lại, trang mở lại 75 giây vẫn không có phim |
| Cùng tập, bấm "Thử lại" khi ứng dụng đang mở | 11 | ĐẠT: 121.308.267 byte từ BiliBili |
| Tải thường tập 08 | 11 | ĐẠT: 283.751.596 byte |
| Bấm tải rồi ra nền ngay, tập 07 (máy chủ HLS) | 12 | ĐẠT: 254.796.776 byte, xong ngay khi ở nền |
| Bấm tải rồi ra nền ngay, tập 09 | 12 | ĐẠT: quay lại thì tự tải lại, 121.308.267 byte |
| RoPhim, Conan 26 (Vietsub + Lồng Tiếng) | 11, 12 | KHÔNG đạt: 3/3 lần chờ 120 giây rồi báo lỗi. vsmov.com nhận kết nối rồi im lặng. Hai nguyên nhân: tiện ích trên máy là bản cũ 0.7.1, chưa có giới hạn 9 giây; và ứng dụng không chuyển giới hạn đó xuống lớp mạng |
| Quay lại từ "Đề xuất"/"Thứ tự xem" | 11 | Một lần phải lùi khoảng 15 lần; thử lại có kiểm soát 1 lần thì bình thường. Chưa rõ nguyên nhân |

**Bản thử 13 (06:40, 02/01/2027, Note 9), phim Conan 26 của RoPhim:**

| Bài thử | Kết quả |
|---|---|
| Tiện ích RoPhim 0.7.1 (cũ) | KHÔNG đạt: vẫn chờ 120 giây. Người dùng cần cập nhật tiện ích |
| Tiện ích RoPhim 0.7.12 | ĐẠT: 12 giây có danh sách máy chủ, vào phim ngay |
| Máy chủ Vietsub | ĐẠT: tiếng Nhật, phụ đề Việt gắn sẵn trong hình |
| Đổi sang Lồng Tiếng | ĐẠT: âm thanh [Vietnamese] |
| Tải khi đang xem Lồng Tiếng | ĐẠT: 1.110.330.068 byte, 1080p, 157.236 khung hình, không dính quảng cáo |
| Ngắt mạng (chế độ máy bay), mở phim và tua 52:35, 1:42:55, 19:01 | ĐẠT: âm thanh [Vietnamese], đồng hồ chạy |
| Chạy qua chỗ quảng cáo bị cắt (3:08) | ĐẠT: không đứng hình; đồng hồ nhảy 22,6 giây, nên tổng thời gian hiện 1:49:40 thay vì 1:49:18 |

**Bản thử 13, máy ảo Android 10 (WebView 74, 02/01/2027):**

| Bài thử | Kết quả |
|---|---|
| Cài đè 0.7.7 lên 0.7.4, mở ứng dụng | ĐẠT: không sập, thư viện và lịch sử còn nguyên |
| Thư mục tải nằm trên thẻ nhớ không còn gắn | ĐẠT: báo đúng lý do; chọn lại bộ nhớ trong được |
| AVSub 0.7.12, Dark Summoner, nút WebView | ĐẠT: mở đúng trang phim |
| AVSub, tải tập 7 (chỉ có trong trang web) | KHÔNG tải được: Chromium 74 chặn yêu cầu có phần đầu `Range` sang máy chủ khác, trình phát của trang cũng bị chặn. Cần cập nhật WebView. Đã thêm câu nhắc, chờ bản thử 14 |
| RoPhim 0.7.12, Conan 26: tải | ĐẠT: 1.132.140.136 byte |
| Ngắt mạng, mở và tua tới 1:36:31 | ĐẠT |

**Bản thử 14, máy ảo Android TV 14 (arm32, 02/01/2027):**

| Bài thử | Kết quả |
|---|---|
| Cài đè 0.7.7 lên 0.7.6 | ĐẠT: dữ liệu còn nguyên |
| Phát, dừng, tua bằng điều khiển | ĐẠT |
| AVSub, Dark Summoner tập 7 (chỉ có trong trang web) | ĐẠT: có hình trong 38 giây |
| Phím lùi khi phim đang chạy | KHÔNG đạt: không thoát trình phát. Đã sửa, chờ bản thử 15 |
| Khung phim trong trang web | KHÔNG đạt: mất một phần tư phía dưới do co giãn giao diện. Đã sửa, chờ bản thử 15 |

**Samsung TV UA55MU6500 (Tizen 3.0), 02/01/2027 08:40–09:05, AVSub 0.7.12:**
Dừng giữa chừng vì chủ dự án có việc; TV đã tắt. Kết luận dựa trên số liệu của trình phát; chưa xem và nghe trực tiếp tiếng, phụ đề trên TV.

| Bài thử | Kết quả |
|---|---|
| Cài đè gói 05:02, rồi gói 08:51 (sha256 `8c4086c1be13eab1…`) | ĐẠT: cài được. Dữ liệu đã so sau gói 05:02, còn nguyên; chưa so sau gói 08:51 |
| Dark Summoner tập 7, máy chủ web, gói 05:02 | KHÔNG đạt: không có hình; mở lại thì chọn nhầm máy chủ web của RoPhim rồi dừng |
| Dark Summoner tập 7, gói 08:51 | ĐẠT: trình phát của TV, 1080p, 723 giây, có hình sau 68 giây, tua 415 và 700 chạy |
| Seitokai tập 12, gói 08:51 | Lần 1 KHÔNG đạt: trang báo "Không tải được video". Lần 2 ĐẠT: 22 giây, 1420 giây, tua 1387 chạy |
| Shinja Zero tập 9, gói 08:51 | ĐẠT: 30 giây, 1080p, 1420 giây, tua 707 và 1392 chạy |
| Tự nạp lại trang một lần khi trang lỗi | CHƯA THỬ: viết sau gói 08:51 |
| PhimTV, HotPhim | CHƯA CÓ KẾT QUẢ: mất kết nối khi đang mở |
| Xoá lịch sử thử và mục VTV10 | ĐẠT lúc 11:30: sao lưu trước, xoá 5 mục thử và VTV10, 8 mục của chủ dự án còn nguyên |

**Samsung TV, GÓI CUỐI (sha256 `d340cb77cded2c3d…`), 02/01/2027 11:33–11:50, AVSub 0.7.12:**

| Bài thử | Kết quả |
|---|---|
| Cài đè gói cuối | ĐẠT: dữ liệu còn nguyên (chỉ thêm dòng nhật ký). Hai lần đầu trình cài treo vì ứng dụng đang mở ở chế độ gỡ lỗi; đóng ứng dụng thì cài xong trong 14 giây |
| Seitokai tập 12 | ĐẠT: chạy ngay lần đầu sau 48 giây, 1080p, tiếng 2 kênh, tua 700 và 1380 |
| Dark Summoner tập 7 | Lần 1 KHÔNG đạt: trang dừng ở "Đang tải phim", ứng dụng nạp lại trang một lần vẫn không có phim. Lần 2 ĐẠT: 46 giây, 1080p, tua 415 |
| Shinja Zero tập 9 | ĐẠT: 1080p, tua 707. Chủ dự án nhìn và nghe trực tiếp: có hình, phụ đề Việt, tiếng |
| PhimTV "Cùng Nhau" tập 1 | ĐẠT: 1080p, 2398 giây, tua 1200 |
| HotPhim "Kungfu Nữ Túc" | ĐẠT phát, 1080p, 5922 giây; tua 100, 500, 1300, 2000, 3000 đúng; tua 900 KHÔNG đạt (2 lần đều tới khoảng 1595) |
| RoPhim Conan 26 | ĐẠT phát, 6346 giây; chưa thử tua |
| RoPhim, 2 phim chỉ có máy chủ web | KHÔNG xem được trong ứng dụng: trang từ chối nhúng; ứng dụng báo và gợi ý trình duyệt TV |
| Xoá lịch sử đợt thử | ĐẠT: lịch sử và vị trí xem giống hệt trước khi thử; âm lượng vẫn mức 1 |

**Bản thử 15, máy ảo Android TV 14 (arm32, 02/01/2027 09:30–09:42):**

| Bài thử | Kết quả |
|---|---|
| Cài đè bản thử 15 | ĐẠT |
| Bấm lùi một lần khi phim đang chạy (YouTube và phim web của AVSub) | ĐẠT: thoát trình phát, tiếng tắt |
| Dark Summoner tập 7, phim trong trang web | ĐẠT: có hình sau khoảng 32 giây, đủ khung hình, phụ đề Việt trong hình |
| Nút Tải xuống bằng phím mũi tên | ĐẠT: lần đầu Android mở trang xin quyền tệp, từ chối thì phim vẫn chạy. Quyền trên máy ảo cấp qua adb |
| Tải tập 7 | ĐẠT: 257.194.121 byte |
| Chế độ máy bay, mở và tua 8:31, 0:39 | ĐẠT: hình, tiếng, phụ đề còn đủ |

## Bộ kiểm thử tự động trên mã cuối (02/01/2027, 09:49)

| Bài thử | Kết quả |
| --- | --- |
| Toàn bộ `flutter test` | 1.932 đạt, 2 bỏ qua, 4 không đạt |
| 4 bài không đạt (`yh_057_p2` hai bài, `yh_057_p5b`, `yh_059_github_projects`) | Bài thử đã cũ so với mã: phím tắt cần khởi tạo khung thử, lời gọi báo lỗi tải đã xuống hàng, danh sách dự án có thêm 4 liên kết. Sửa bài thử, không sửa ứng dụng |
| Chạy lại 3 tệp đó | ĐẠT 22/22 |
| Phân tích tĩnh | 0 lỗi, 35 nhắc nhở |

## Note 9, bản thử 15 (02/01/2027, 09:49 trở đi)

| Bài thử | Kết quả |
| --- | --- |
| Cài đè, mở ứng dụng | ĐẠT |
| Liên kết mở nhanh: lịch sử, cập nhật, duyệt, ba thư viện, trình duyệt, hàng đợi tải | ĐẠT: đúng màn |
| AVSub, Seitokai tập 11: đổi từ BiliBili thuyết minh sang máy chủ web | ĐẠT: có hình, phụ đề Việt |
| Tải Seitokai tập 11 từ máy chủ web (720p) | ĐẠT: 227.779.090 byte, 1.420,06 giây, tiếng và hình giải mã hết, khoảng 14 phút vì máy chủ nguồn chậm |
| Mở liên kết lịch sử ngay lúc trình phát đang mở | Chưa đúng: về tủ truyện. Bấm lại thì đúng. Lỗi nhỏ, để bản sau |

## Note 9, gói cuối (02/01/2027, 10:27 trở đi)

`YomiHub-0.7.7-arm64-v8a.apk` 185.540.661 byte.

| Bài thử | Kết quả |
| --- | --- |
| Cài đè lên bản thử 15 | ĐẠT: thư viện và lịch sử còn nguyên |
| Chế độ máy bay, mở Seitokai tập 11 đã tải, tua 1:26, 11:58, 22:30 | ĐẠT: có hình, phụ đề Việt, tổng 23:40 |
| AVSub, Seitokai tập 10: đổi sang máy chủ web, bấm Tải xuống trong trình phát | ĐẠT: 230.295.258 byte, 720p, 1.420,06 giây, xong dưới 1 phút; tiếng giải mã hết, hình kiểm 3 đoạn |
| Chế độ máy bay, mở tập 10 vừa tải, tua 1:40, 12:26, 22:16 | ĐẠT: có hình, phụ đề Việt |
| Chế độ máy bay, mở Nia Liston tập 12 (12:09) và Shinja Zero tập 12 (11:58), tải từ các bản thử trước | ĐẠT: có hình; Shinja Zero thấy phụ đề Việt, Nia Liston dừng ở cảnh không có thoại |

## Windows, gói cuối (02/01/2027, 11:52 trở đi)

Chạy bằng hồ sơ thử `YomiHub-QA074`, thư viện thật của chủ dự án không mở.

| Bài thử | Kết quả |
|---|---|
| Bản portable giải nén từ zip (sha256 `5fd323b37b7ebab8…`) | ĐẠT: mở được. Lần đầu lâu hơn 1 phút vì ổ đĩa đang bận dựng gói khác |
| Xem Shinja Zero tập 10 (AVSub, máy chủ web) | ĐẠT: 25 giây có hình, 1920x1080 lấp đầy khung, trang không tắt tiếng (không nghe trực tiếp) |
| Tua tới 13:43 | ĐẠT: trang phát tiếp đúng chỗ |
| Tải Shinja Zero tập 10 từ trình phát web | ĐẠT: 223.674.191 byte trong 9 phút, 1420,01 giây, 1920x1080 h264, tiếng aac giải mã hết không lỗi, hình đạt ở 3 đoạn (30, 700, 1390 giây). Mở lại thì phát từ tệp trong máy, nối đúng 14:12, tua tới 7:50, có phụ đề tiếng Việt |
| Setup.exe (sha256 `4802f6ffbda6f874…`) nâng cấp một bản chép của 0.7.6 | Cài im lặng 25 giây, mã 0, phiên bản 0.7.7+10072. ĐẠT: đủ 500 tệp, không tệp nào khác nội dung, không còn tệp cũ của 0.7.6; bộ đệm ảnh bìa được giữ. Khoá gỡ cài đặt thật đã trả lại như trước |
| Nội dung gói AppX (sha256 `32e9ff4b56f5ca44…`) | ĐẠT: đủ 500 tệp của zip, không tệp nào khác nội dung, Version 0.7.7.0. Chưa cài trực tiếp `.appxbundle` |
| Xem khi ngắt mạng | BỎ QUA theo chủ dự án |

## Máy ảo, gói cuối (02/01/2027, 12:14 trở đi)

**Android 14 (x86_64, sha256 `63eb3fd2fabf00a6…`):**

| Bài thử | Kết quả |
|---|---|
| Cài đè bản thử trước | ĐẠT: dữ liệu còn, mở nguội 2,1 giây |
| Shinja Zero tập 11, máy chủ BiliBili rồi đổi sang máy chủ web | ĐẠT: cả hai có phụ đề tiếng Việt; trang web đúng tập 11 |
| Tải từ trình phát web | ĐẠT: máy chủ video từ chối lần mở trực tiếp đầu, ứng dụng tự chuyển cách tải. 215.036.098 byte trong gần 6 phút, 1420,12 giây, 1920x1080, tiếng giải mã hết không lỗi, hình đạt ở 3 đoạn, đúng bản AnimeVietsub |
| Bật chế độ máy bay, khởi động lại ứng dụng, xem và tua | ĐẠT: phát từ tệp, tua chạy, có phụ đề tiếng Việt |

**Android 10 (x86_64, WebView 74 đời 2019, cùng gói với Android 14):**

| Bài thử | Kết quả |
|---|---|
| Cài đè bản thử trước | ĐẠT: dữ liệu còn, mở nguội 2,9 giây |
| Tắt mạng, mở Conan 26 đã tải | ĐẠT: phát từ tệp |
| Xem Dark Summoner tập 7 (chỉ có trong trang web) | Không phát được với WebView 74 (đã biết). Ứng dụng báo "Trang web tải lâu…" và có nút "Xem trang gốc" |
| Tải Dark Summoner tập 7 | Không tải được (đã biết). ĐẠT phần thông báo: sau khoảng 2 phút báo "Bản WebView đã cũ… Hãy cập nhật Android System WebView / Chrome" |

**Android 6.0 (x86_64, gói android6, sha256 `5e4b642e4cf4c287…`):**

| Bài thử | Kết quả |
|---|---|
| Cài đè 0.7.6 (14071) lên 0.7.7 (14072) | ĐẠT: thư viện và lịch sử giữ nguyên, cơ sở dữ liệu Isar đã vá mở được, không sập |
| Đọc truyện CBZ trong máy | ĐẠT |
| Phim trong máy: phát và tua | ĐẠT |
| YouTube | Không thử lại. 0.7.6 đã biết phải bấm "Xem trang gốc" |

**Android TV 14 (armeabi-v7a, sha256 `613add856b27f8ec…`):**

| Bài thử | Kết quả |
|---|---|
| Cài đè bản thử 15 | ĐẠT: lịch sử còn, mở nguội 5,2 giây |
| Ngắt mạng, mở Dark Summoner tập 7 đã tải bằng nút OK, tua bằng phím phải | ĐẠT: có phụ đề tiếng Việt |
| Shinja Zero tập 10: máy chủ BiliBili rồi đổi sang máy chủ web trong bảng cài đặt | ĐẠT: trang web phát đầy khung, có luồng tiếng |
| Lùi một lần khi đang xem (tệp đã tải và trang web) | ĐẠT: về đúng trang trước, tiếng dừng hẳn |
| Tải từ trình phát web | Không thử lại với gói cuối; bản thử 15 đã đạt |
