<!-- NHÁP 24/12/2026. Trước khi phát hành: bỏ mục nào chưa thử đạt, rồi xoá dòng này. -->
# YomiHub 0.7.4 (0.7.4+10069) – Nhật ký thay đổi / Changelog

## Tiếng Việt

### Nhanh hơn, bớt giật
1. **40 giây đầu sau khi mở app không còn khựng.** Note 9: khung hình lâu nhất lúc cuộn Thư viện từ 351–367 ms còn 17–50 ms, khởi động từ 708–781 ms còn 522–601 ms.
2. **Trang Cập nhật không còn treo khi có nhiều chương** (Issue #4): nạp 300 dòng mới nhất, cuộn tới đâu nạp thêm tới đó.
3. Lưu lịch sử, làm mới kho tiện ích và cập nhật thư viện chạy nền không còn chặn giao diện.

### Xem phim
4. **Phim có tiếng nhưng đen hình** do cấu hình mpv đi kèm: đã sửa, tệp cũ trên máy được sửa tự động. Cấu hình bạn tự đặt vẫn giữ nguyên.
5. **Shader:** app hỏi "Giữ shader này?" và tự tắt sau 10 giây nếu không trả lời; nút xoá shader trả lại hình; bộ nhiều tệp như Anime4K dùng được trên Android.
6. **Giữ đúng chỗ đang xem** khi đổi máy chủ, khi phim lỗi giữa chừng, khi máy chủ mới ngắn hơn, và khi thoát lúc đang lỗi. Tập dừng sát cuối thì lần sau phát lại từ đầu.
7. **Phim bị ngắt giữa chừng không còn bị đánh dấu đã xem.** YouTube bị ngắt sau khoảng một phút thì mở tiếp bằng trang YouTube, đúng giây đang xem.
8. Nguồn dùng `streamc.xyz` phát được trọn phim (Issue #3). Máy chủ phim bị nhà mạng chặn tên miền thì app tự tìm đường khác.
9. **RoPhim** dùng lại được: tên miền mới, phim đã lưu tự đổi sang link mới, mỗi tập có đủ máy chủ.
10. Nút Thử lại dễ thấy và luôn bấm được; có vòng xoay khi hình đứng; khung báo lỗi tự ẩn khi phim đã chạy.
11. Windows: thanh điều khiển luôn hiện lại sau khi tua bằng chuột; cửa sổ video nhỏ đi đúng theo chuột.

### Android TV
12. Không còn treo khi mở phim (thử trên máy ảo). Viền tiêu điểm rõ hơn, Back trong bảng cài đặt không thoát phim, hộp chọn chỉ chọn khi bấm OK, thanh trượt không giữ phím Lên/Xuống.

### Khác
13. Tor trên Windows chạy được khi app nằm trong thư mục có dấu cách. Trang bị chặn kiểu treo kết nối cũng tự thử qua Tor.
14. Thẻ SD không đọc được không còn bị coi là thư mục rỗng; thẻ đã tháo được bỏ qua ngay.
15. Sao lưu có công tắc riêng cho kho tiện ích và nhóm tiện ích đã hợp nhất.
16. Bấm chương hoặc tập có nguồn đang tắt thì app báo rõ. Bộ lọc kết quả ghi số mục đang ẩn.
17. "Kích thước lưới" áp dụng cho hàng Lịch sử, Phổ biến và Mới nhất. Đóng ô tìm kiếm Thư viện thì bỏ lọc.
18. Bổ sung bản dịch còn thiếu cho 66 ngôn ngữ.
19. Cài đặt Wi-Fi trên Android không còn hiện mạng bịa; có nút mở cài đặt hệ thống.

### Giới hạn đã biết
- YouTube từ chối phần sau của video với trình phát ngoài, nên tải video YouTube dài có thể hỏng.
- Trang có CAPTCHA/Cloudflare Turnstile: bạn tự giải trong app. Anime47 cần đăng nhập.
- 234 tiện ích vBook mã hoá không chạy được.
- Một số máy chủ phim từ chối Tor; app tự sang máy chủ khác, có thể chờ khoảng nửa phút.
- Windows 10/11 x64. ARM64 chưa kiểm trên máy thật; không có bản Windows 7, x86, ARM 32-bit.

## English

### Faster, smoother
1. **No more stutter in the first 40 seconds after launch.** Galaxy Note 9: longest frame while scrolling the Library went from 351–367 ms to 17–50 ms, start-up from 708–781 ms to 522–601 ms.
2. **The Updates page no longer freezes with many chapters** (Issue #4): it loads the newest 300 rows, then more as you scroll.
3. Saving history, refreshing extension repos and updating the library no longer block the interface.

### Video
4. **Sound but a black picture**, caused by the bundled mpv config: fixed, and an existing file is repaired automatically. Your own settings are kept.
5. **Shaders:** the app asks "Keep this shader?" and turns it off after 10 seconds without an answer; clearing shaders brings the picture back; multi-file sets such as Anime4K work on Android.
6. **Your place is kept** when switching servers, when a video fails midway, when the new server's copy is shorter, and when leaving during an error. An episode stopped right at the end starts over next time.
7. **A video cut off midway is no longer marked as watched.** When YouTube cuts playback after about a minute, the app continues on the YouTube page at the same second.
8. Sources on `streamc.xyz` play in full (Issue #3). When a provider blocks a video host's name, the app finds another route.
9. **RoPhim** works again: new domain, saved films move to the new links, every episode lists all its servers.
10. Retry is easier to see and always usable; a spinner shows while the picture is stuck; the error panel hides once the film plays.
11. Windows: the controls always come back after seeking with the mouse; the floating video follows the pointer.

### Android TV
12. No more freeze when opening a film (tested on an emulator). Clearer focus outline, Back in the settings panel no longer leaves the film, choice lists select only on OK, sliders no longer trap Up/Down.

### Other
13. Tor on Windows works when the app sits in a folder with spaces. Sites blocked by stalled connections are also retried through Tor.
14. An unreadable SD card is no longer treated as an empty folder; a removed card is skipped at once.
15. Backup has separate switches for extension repos and merged extension groups.
16. Opening a chapter or episode whose source is turned off now says so. The result filter shows how many items it hides.
17. "Grid size" also applies to the History, Popular and Latest rows. Closing Library search clears the filter.
18. Missing translations added for 66 languages.
19. Wi-Fi settings on Android no longer list made-up networks; a button opens the system settings.

### Known limits
- YouTube refuses the later part of a video to outside players, so downloading long YouTube videos may fail.
- Pages with a CAPTCHA/Cloudflare Turnstile must be solved by you in the app. Anime47 needs a login.
- 234 encrypted vBook extensions cannot run.
- Some video hosts refuse Tor; the app moves to another server, which can take about half a minute.
- Windows 10/11 x64. ARM64 not tested on real hardware; no Windows 7, x86 or ARM32 build.
