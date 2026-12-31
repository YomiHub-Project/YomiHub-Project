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

## Samsung TV thật (UA55MU6500, Tizen 3.0), 31/12/2026 22:33–22:58
Gói trên Release (`624d5e1a…`): cài đè 0.7.5 → 0.7.6 giữ nguyên thư viện, lịch sử, vị trí xem, cài đặt; nạp 41/41 nguồn; mở đủ 9 màn chính, không lỗi JavaScript, không nút nào vượt mép ngang.

31 nguồn không phải 18+, chạy ngay trên TV: 22 nguồn lấy được máy chủ, 20 nguồn phát được (trình phát chạy và thời gian tăng): AVSub, VTVgo (VTV1 trực tiếp), Bilibili, Dailymotion, AnimeHay, HiHiPhim, HotPhim, HHPanda, NextPhim, Phimmoi, RoPhim, Anime47, GuPhim, LuPhim, XemPhimGi, PhimMoiHD, PhimTV, Hồng Quả, Twitch, TikTok. Riêng tập Bilibili được thử chỉ dài 5 giây.
- AVSub 1080p: tua, tạm dừng, phát tiếp, mở bảng máy chủ, xem tiếp đúng chỗ (609 giây).
- Không phát được trên TV này: BLVietsub (HLS cắt khúc fMP4) và YouTube (MP4 kiểu DASH, không có tiếng). Máy chủ trả dữ liệu, nhưng cả AVPlay và `<video>` đều không mở.
- Không lấy được phim: MGTV, FreeReels, iQIYI (cần ứng dụng chính thức), HHTQHAY.VIP (Cloudflare), Douyin (cần máy chủ riêng), HayChill và NguonC (trang phim không trả lời), MotPhim (quá 75 giây), Xôi Lạc TV (không có máy chủ).

Hai lỗi tìm thấy, đã sửa trong mã **sau** khi phát hành (gói thử `999ad08c…`, chưa thay gói trên Release): máy chủ im lặng thì trình phát chờ mãi, nay quá 20 giây thì chuyển máy chủ hoặc báo lỗi; TV nâng cấp vẫn hiện thông báo "YumiHub TV 0.7.5". Bản sửa đã cài lên TV: AVSub, VTV1, HiHiPhim vẫn phát; BLVietsub báo lỗi sau 20 giây. `tv_e2e.mjs` đạt hết, cầu mạng 20/20.

Hình: chủ dự án xem trực tiếp trên TV và xác nhận Shinja Zero tập 8 (AVSub) kín màn hình, đủ hình. Tiếng: chưa có xác nhận riêng.

### Bản nguồn mới và tập chỉ có trên trang web (31/12/2026 23:00–23:30)
- Gói TV 0.7.6 trên Release mang 41 nguồn **bản cũ** (AVSub 0.7.0, kho đã có 0.7.9). Dựng lại `tizen/ext` từ kho tiện ích 0.1.6.2 (gói thử `f855c4d4…`, chưa thay trên Release): AVSub hiện đủ 12 tập mỗi bộ thay vì 7–8; NguonC, HayChill phát được. Bài thử tự động đạt hết.
- Phát được: Shinja Zero tập 1 và 8, Nia Liston tập 1 (1080p), NguonC, HayChill, VTV1, HiHiPhim, HHPanda.
- Không phát được ở bản này (xem mục dưới cho bản sau): tập 12 của Shinja Zero, Nia Liston, Dark Summoner. Nguồn trực tiếp cần `vsmov.com` hoặc NguonC, lúc thử không trả lời; máy chủ web của AnimeVietsub không chạy trên TV này (xem Brain 04).

### Trình phát MSE, tìm tập tiếng Việt, đổi tên YomiHub (31/12/2026 23:20–23:50, gói thử `tv_sua3`)
| Thử trên TV thật, trong trình phát của ứng dụng | Kết quả |
|---|---|
| AVSub, Nia Liston tập 12 | Phát, 720p; tua 10 phút, tạm dừng, xem tiếp đạt |
| AVSub, Shinja Zero tập 11 | Phát, 720p, bản tiếng Việt; tua, tạm dừng đạt |
| AVSub, Shinja Zero tập 12 | **Không phát**, báo lỗi. Không mở bản tiếng nước khác |
| AVSub, Dark Summoner tập 12 | **Không phát**, báo `vsmov.com` không trả lời. Bản tiếng Indonesia trên BiliBili bị loại đúng luật |
| BLVietsub tập 1 (HLS fMP4) | Phát, 1080p; trước đây không phát được |
| YouTube | Phát đoạn đầu; tua tới gần cuối bị máy chủ trả HTTP 403 |
| HiHiPhim, VTV1, HHPanda | Phát (HHPanda có lần trả lời chậm, tự lấy bản trên RoPhim) |

Luật ngôn ngữ còn được kiểm bằng `source_errors.test.mjs`. Tiếng chỉ đo qua trạng thái trình phát, chưa có người nghe xác nhận. Bản Android TV đổi tên trong mã, chưa dựng lại.

## Chưa thử
Cài trực tiếp tệp `.appxbundle`; Windows 10; Windows ARM64; Android TV thật; tải và xem ngoại tuyến trên Note 9; quét QR; VPN WARP, WireGuard, OpenVPN.

**01/01/2027 – đăng lại gói TV 0.7.6:** chủ dự án yêu cầu tên hiển thị là YomiHub và cập nhật Release. Samsung TV: `YomiHub-SamsungTV-0.7.6.wgt` (`b0df9477…`), 41 nguồn từ kho 0.1.6.2, thêm `tizen/js/mse.js`, đã cài và thử trên TV thật. Android TV: ba APK dựng lại, so với thẻ `v0.7.6` chỉ khác chuỗi tên; kiểm nhãn, phiên bản, chữ ký; **không thử máy ảo theo lời chủ dự án, chỉ lần này**. Tệp `YumiHub-*` đã gỡ khỏi Release, bản cũ còn ở `output/0.7.6_ten_cu/` trên máy. Phiên bản giữ 0.7.6 nên TV đã cài không tự báo có bản mới.
