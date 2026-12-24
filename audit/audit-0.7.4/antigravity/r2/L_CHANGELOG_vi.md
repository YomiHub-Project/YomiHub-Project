<!-- NHÁP 24/12/2026. Chưa phát hành. Trước khi phát hành: rà lại và bỏ mục chưa đạt, sửa lỗi chặn, rồi xoá dòng này. -->
# YomiHub 0.7.4 (0.7.4+10069) – Nhật ký thay đổi

> **Ghi chú bản nháp:** Các mục gắn `[CHƯA THỬ]` là chưa có kết quả chạy thử trong đợt kiểm thử hiện tại trên Windows, máy ảo Android 14 và máy ảo Android TV (hoặc còn phần/nền tảng chưa thử, hay đã sửa nhưng chưa thử lại). Không coi bản nháp này là xác nhận phát hành.

## Tính năng mới

1. **Hộp hỏi giữ shader:** khi bật shader, app hỏi "Giữ shader này?" và tự tắt sau 10 giây nếu bạn không trả lời, giúp tránh màn đen. `[CHƯA THỬ]` (đã thử giữ shader trên Windows; chưa thử trên Android và chưa kết luận trên Android TV).
2. **Tuỳ chọn sao lưu riêng:** thêm công tắc riêng cho kho tiện ích và nhóm tiện ích đã hợp nhất. `[CHƯA THỬ]`
3. **Kích thước lưới đồng bộ hơn:** tuỳ chọn "Kích thước lưới" áp dụng thêm cho các hàng Lịch sử, Phổ biến và Mới nhất. `[CHƯA THỬ]`
4. **Đếm số mục bị ẩn bởi bộ lọc:** bộ lọc kết quả hiển thị rõ đang ẩn bao nhiêu mục. `[CHƯA THỬ]`
5. **Bổ sung bản dịch cho 66 ngôn ngữ:** thêm các chuỗi còn thiếu và sửa các nút còn sót tiếng Việt ở nhiều ngôn ngữ. `[CHƯA THỬ]`
6. **Cài đặt Wi-Fi trên Android rõ ràng hơn:** không còn hiện mạng giả; giải thích giới hạn hệ thống và thêm nút mở cài đặt Wi-Fi của máy. `[CHƯA THỬ]`
7. **Báo rõ khi nguồn tắt hoặc chưa cài:** bấm chương hoặc tập có nguồn đang tắt hay chưa cài sẽ hiện hộp thoại thông báo rõ ràng. `[CHƯA THỬ]`

## Sửa lỗi & Cải tiến

8. **Giảm khựng trong 40 giây đầu sau khi mở app:** tối ưu lưu lịch sử, đếm huy hiệu, làm mới kho tiện ích và cập nhật thư viện chạy nền để không chặn giao diện. `[CHƯA THỬ]`
9. **Trang Cập nhật không còn treo khi có nhiều chương (Issue #4):** chỉ nạp 300 dòng mới nhất trước, cuộn tới đâu nạp thêm tới đó; mỗi tab có bộ nhớ đệm riêng. `[CHƯA THỬ]`
10. **Thư viện và tìm kiếm mượt hơn:** gộp việc làm mới giao diện khi đang cập nhật thư viện; đóng ô tìm kiếm Thư viện thì bỏ lọc. `[CHƯA THỬ]`
11. **Làm mới kho tiện ích nhanh hơn:** so phiên bản gọn hơn và không để kho khác xoá nhầm dấu "lỗi thời". `[CHƯA THỬ]`
12. **Thông báo cập nhật thư viện gọn hơn:** tiến độ cập nhật chỉ hiển thị trong một dòng thay vì nhiều dòng lặp. `[CHƯA THỬ]`
13. **An toàn hơn với thẻ nhớ SD:** thẻ không đọc được không còn bị coi là thư mục rỗng; thẻ đã tháo được bỏ qua ngay. `[CHƯA THỬ]`
14. **RoPhim dùng lại được:** chuyển sang tên miền mới (`rophim.mobile`), phim đã lưu tự đổi sang liên kết mới, làm mới không nhân đôi tập và giữ dấu đã xem, mỗi tập giữ đủ máy chủ (đã thử trên Windows và máy ảo Android 14). `[CHƯA THỬ]` (nội dung liên kết Chia sẻ sau khi đổi tên miền chưa kiểm lại).
15. **Đọc truyện giữ đúng trang đã xem:** mở lại chương truyện quay đúng trang trước đó (đã thử trên máy ảo Android 14). `[CHƯA THỬ]` (chưa thử trên Windows).
16. **Sửa bộ lọc, Đề xuất và Lịch sử:** giữ đúng kiểu bộ lọc khi lưu; ô sắp xếp và "tìm theo" chỉ chọn một; "Ẩn mục đã có trong thư viện" khớp cả liên kết lẫn tên; Đề xuất hiện đúng dấu đã thêm; "Xoá tất cả" lịch sử xoá cả dòng có chương đã bị xoá; lời gọi tiện ích JS tự dừng sau 120 giây. `[CHƯA THỬ]`
17. **Tor cho toàn thiết bị trên Android:** kết nối khoảng 40 giây, ứng dụng ngoài đi qua Tor và tắt xong quay về mạng gốc bình thường (đã thử trên máy ảo Android 14).
18. **Thêm kho bằng liên kết (`mangayomi://add-repo`):** sửa lỗi hiện hộp chọn hai mục YomiHub trùng nhau. `[CHƯA THỬ]` (đã gặp lỗi trước khi sửa, chưa thử lại).
19. **Sửa lỗi ảnh từ một số máy chủ truyện:** khắc phục lỗi chèn nhầm dấu `/` vào tên miền làm ảnh không tải được. `[CHƯA THỬ]` (đã gặp lỗi trước khi sửa, chưa thử lại).
20. **Sửa thẻ "Lỗi" trong Thông báo:** hiển thị lại các lần tải thất bại thay vì để trống. `[CHƯA THỬ]` (đã gặp lỗi trước khi sửa, chưa thử lại).

## Tải xuống & Trình phát

21. **Sửa phim có tiếng nhưng đen hình:** khắc phục lỗi cấu hình mpv đi kèm; tệp mặc định cũ được sửa tự động, còn cấu hình bạn tự đặt vẫn giữ nguyên. `[CHƯA THỬ]`
22. **Cải thiện shader:** nút xoá shader trả lại hình; tự tắt nếu hết bộ nhớ; hỗ trợ bộ nhiều tệp như Anime4K trên Android; lỗi mở tệp shader không còn bị báo nhầm là lỗi video; TV dùng thư mục riêng của app khi thiếu quyền tệp. `[CHƯA THỬ]` (mới thử giữ Anime4K trên Windows; các nhánh còn lại chưa thử).
23. **Giữ đúng chỗ đang xem:** giữ mốc khi đổi máy chủ, đổi chất lượng và khi gặp lỗi; nếu máy chủ mới ngắn hơn mốc cũ thì lùi về 35 giây trước cuối; tập dừng trong 30 giây cuối (với video từ 5 phút trở lên) sẽ phát lại từ đầu ở lần mở sau; vẫn lưu mốc khi thoát lúc đang lỗi (đã thử đổi máy chủ, máy chủ ngắn hơn và lưu khi thoát trên Windows; đổi chất lượng trên máy ảo Android TV; đổi máy chủ trên máy ảo Android 14). `[CHƯA THỬ]` (thoát rồi mở lại trên Android sau khi sửa lỗi lệch 12–20 giây, và trường hợp dừng trong 30 giây cuối).
24. **Vòng xoay chờ và báo lỗi rõ hơn:** hiện vòng xoay khi hình đứng quá 1,5 giây; nút Thử lại dễ thấy và luôn bấm được (kể cả khi chỉ có một máy chủ hoặc danh sách trống); khung báo lỗi tự ẩn khi phim đã chạy; tua lùi ở cuối phim phát tiếp; nhãn "Độ trễ phụ đề" rõ hơn trên nền sáng (đã thử tua xa hồi phục trong ~1,5–2,5 giây trên Windows lúc máy rảnh). `[CHƯA THỬ]` (khung lỗi tự ẩn sau khi sửa, vòng xoay khi đứng hình và các mục giao diện còn lại).
25. **Phát nguồn `streamc.xyz` (Issue #3) và máy chủ bị chặn DNS:** nguồn `streamc.xyz` dùng HTTP/2 và đi qua cầu phát trọn phim; tự chuyển HTTP/2 khi gặp lỗi 403; cầu phát tự thử lại danh sách phát bị chặn DNS tối đa 3 lần; sửa lặp dữ liệu khi đứt giữa chừng; giảm lặp nhật ký lỗi từng đoạn phim (đã thử phần cầu phát cho danh sách bị chặn DNS trên Windows). `[CHƯA THỬ]` (`streamc.xyz`, chuyển HTTP/2 khi 403 và các nhánh còn lại).
26. **Tự thử qua Tor khi kết nối bị treo:** giới hạn thời gian chờ 15 giây (60 giây qua Tor/VPN) và tự thử qua Tor khi không mở được kết nối. `[CHƯA THỬ]`
27. **Xử lý YouTube bị ngắt sau khoảng 1 phút:** giữ mốc xem, không còn đánh dấu nhầm là đã xem, và tự chuyển sang phát trên trang YouTube đúng giây đang xem (trên Windows đã giữ mốc, không đánh dấu đã xem và tự phát phần hình; chưa kiểm tiếng thật và đang có lỗi chặn khi thoát trang web). `[CHƯA THỬ]` (chưa thử trên Android 14; đã gặp lỗi trước khi sửa trên Android TV, chưa thử lại).
28. **Sửa lỗi tải phim HLS:** khắc phục lỗi báo không tải được danh sách phát dù phim vẫn xem bình thường. `[CHƯA THỬ]` (đã gặp lỗi trước khi sửa, chưa thử lại).

## Android TV & Samsung TV

29. **Android TV — Mở phim ổn định hơn:** không còn treo khi mở phim với bộ giải mã "auto" (6 lần liên tiếp trên máy ảo) và đổi chất lượng giữa phim giữ đúng vị trí (đã thử trên máy ảo Android TV).
30. **Android TV — Điều khiển từ xa (D-pad):** viền tiêu điểm rõ trên hầu hết màn hình chính, Thông báo và Báo cáo lỗi; bấm Back trong bảng cài đặt trình phát hoặc trang Shader không thoát phim; thanh trượt không giữ phím Lên/Xuống; Back đóng ô tìm kiếm ở Cập nhật/Lịch sử; Lên từ Bộ lọc tới Tìm kiếm trên tổng quan nguồn (đã thử trên máy ảo Android TV cùng 9 trang con Cài đặt). `[CHƯA THỬ]` (hộp chọn chỉ chọn khi bấm OK sau khi sửa, hộp giữ shader bằng OK, tab Tiện ích, tab Đề xuất và các trang con Cài đặt còn lại).
31. **Android TV — Hoàn thiện nội dung nhỏ:** sửa các câu còn tiếng Anh, liên kết Yêu thích Play Books và câu báo nguồn đang tắt. `[CHƯA THỬ]`
32. **Samsung TV (Tizen):** đổi cỡ lưới ngay trong Thư viện/Duyệt, giữ ô đang chọn sau khi bấm và không cắt logo. `[CHƯA THỬ]`

## Windows

33. **Tor chạy trong thư mục có dấu cách:** kết nối được bình thường và báo lỗi ngay nếu cầu nối không khởi động được (đã thử trên Windows).
34. **Thanh điều khiển sau khi tua bằng chuột:** luôn hiện lại đầy đủ, kể cả khi bật hoặc tắt toàn màn hình bằng phím F (đã thử 5/5 lần trên Windows).
35. **Cửa sổ video nhỏ:** kéo đi đúng theo chuột và thả ra tự hít mép (đã thử trên Windows).
36. **Mở và đóng app sạch sẽ:** hiển thị đủ thư viện truyện và phim; đóng app không còn tiến trình chạy ngầm kể cả khi video nhỏ đang phát (đã thử trên Windows).
37. **Báo rõ khi thiếu tệp cầu nối:** thông báo rõ nếu thư mục app thiếu thành phần cầu nối. `[CHƯA THỬ]`
38. **Bộ cài đặt (Setup) và kéo thả tệp:** `[CHƯA THỬ]`

## Đã biết & Giới hạn

- **Lỗi chặn trên Windows khi thoát trang YouTube nhúng:** sau khi app tự chuyển sang trang YouTube rồi thoát ra, thanh điều hướng có thể mất và kẹt ở màn Lịch sử; mở phim khác rồi thoát có thể làm phim cũ mở lại. Âm thanh thực tế khi trang YouTube tự phát cũng chưa được nghe kiểm trực tiếp.
- **Lệch mốc xem trên Android (đã sửa, chờ thử lại):** trong lượt thử trên máy ảo Android 14, thoát rồi mở lại phim từng phát sau mốc đã lưu 12–20 giây.
- **Mất mốc xem hiếm gặp khi bật Tor (Windows):** từng gặp một lần (giá trị lưu quay về đầu phim), chưa tái hiện lại được ở các lần thử sau.
- **Android TV:** ở trang danh sách nguồn, bấm Lên từ Bộ lọc còn nhảy tới nút Quay lại. Trên máy ảo x86 dịch mã ARM từng ghi nhận một lần treo khi đóng trình phát mpv với bộ giải mã "no"; chưa rõ TV thật có gặp không.
- **YouTube hạn chế trình phát ngoài:** YouTube từ chối phần sau của video khi không có mã chứng thực, nên tải video YouTube dài có thể hỏng.
- **CAPTCHA và đăng nhập:** trang có CAPTCHA/Cloudflare Turnstile cần tự giải trong app. Anime47 yêu cầu đăng nhập.
- **Tiện ích vBook mã hoá:** 234 tiện ích mã hoá không chạy được.
- **Một số máy chủ phim từ chối Tor:** app tự chuyển sang máy chủ dự phòng, có thể chờ khoảng nửa phút.
- **Phạm vi chưa kiểm:** tiểu thuyết, hầu hết mục Cài đặt, WARP, WireGuard, OpenVPN, DNS và YouTube trên máy ảo Android 14; HDR, giải mã phần cứng thật, pin và cử chỉ thật (máy ảo không kiểm được). Các thay đổi mới nhất chưa thử lại trên điện thoại Android thật. Windows hỗ trợ 10/11 x64; ARM64 chưa kiểm trên máy thật; không có bản Windows 7, x86 hoặc ARM 32-bit.
