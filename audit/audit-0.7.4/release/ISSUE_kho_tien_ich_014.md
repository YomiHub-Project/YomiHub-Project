<!-- Tiêu đề: Kho tiện ích 0.1.4: phần đã sửa và nguồn còn lỗi (thử 24/12/2026) -->
Tình trạng kho tiện ích trước khi ra 0.1.4. Mã nằm ở #1, chưa phát hành.

Thử trên mạng thật ngày 24/12/2026, từ một mạng ở Việt Nam: **126/197 nguồn đạt** (Phim 25/45, Truyện tranh 30/37, Tiểu thuyết 71/115). Bộ thử đã đổi so với 0.1.3: chương chỉ có ảnh không còn bị tính là lỗi.

## Đã sửa trong 0.1.4
- [x] **RoPhim:** dùng tên miền `rophim.mobile`; phim đã lưu bằng link cũ tự đổi sang link mới; mỗi tập một mục, có đủ máy chủ.
- [x] **TruyenQQ:** hiện lại tên truyện ở trang chi tiết.
- [x] **Moyue:** truyện từ nguồn 番茄 hiện lại tên, tác giả và ảnh bìa.
- [x] Ô "Tên miền tuỳ chỉnh" không còn hiện hai lần (45 nguồn).

## Còn lỗi, cần xem lại (6)
- [ ] **Kwiky, MGTV, LoHi, TaoNovel, gongzicp:** danh sách trống.
- [ ] **Tiệm Truyện Chữ (Demo):** lỗi khi tải danh sách.

## Lỗi do trang hoặc cần thêm điều kiện (9)
- **Deqixs:** máy chủ của trang trả lỗi 500.
- **iQIYI:** không kết nối được từ mạng thử, chưa rõ nguyên nhân.
- **Anime47, Dưa Leo Truyện, Đọc Truyện Tranh BL, Minttea Novel, Tu Tiên (.pro), po18:** cần đăng nhập, mở khoá chương hoặc xác nhận tuổi trên trang.
- **Douyin:** cần máy chủ `DTK_SERVER` để lấy luồng phát.

## Trang có bảo vệ, mã hoá hoặc không cho đọc trực tiếp (31)
Phần lớn phải mở bằng WebView trong app và tự xác minh; một số không lấy được nội dung.
- **Phim:** FreeReels, GuPhim, HHPanda, HHTQHAY.VIP, xFree.
- **Truyện tranh:** HentaiCube, Mimimoe, MoeTruyen, My Reading Manga, SayHentai.
- **Tiểu thuyết:** 101kks, 101Minc, 69shuba (2 bản), 75zwcom, AliceSW, czbooks, Hameln, idejian, ixdzs8, LightNovel VN, Luvevaland, Mino Truyện, NovelFull.Net, Sonako, Truyen H, uukanshu, Web Truyện Dịch, Weibo, wodeshucheng5, YPShuo.

## Bị chặn từ mạng thử, có thể cần VPN/Tor (6)
AnimeHay, PornHub, Tik.Porn, NetTruyen (bản tiểu thuyết), Việt Nam Thư Quán, Wattpad.

## Ngừng hoạt động (19)
Vẫn giữ trong kho để không mất thư viện của người dùng cũ.
- **Phim:** AnimeVn.Net, Phim Nhựa, Phim4K, PhimMoiHD, Phimmoi, Showbox, Vfilm.
- **Tiểu thuyết:** Bạch Ngọc Sách (VIP), Boylove Bất Tử, La Cà Truyện, Langgee, LoppyToon, Mê Truyện CV (3 bản), quanwenyuedu, Sói Xám (Fanqie), TruyenChu, Truyện Mới KK.

## Còn phải làm trước khi phát hành 0.1.4
- [ ] Đóng gói và ký APK (Aniyomi, Tachiyomi, Nekoyomi).
- [ ] Tạo lại README theo kết quả thử mới.
