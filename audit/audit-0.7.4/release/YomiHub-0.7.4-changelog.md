# YomiHub 0.7.4 (0.7.4+10069) – Nhật ký thay đổi / Changelog

## Tiếng Việt

### Nhanh hơn, bớt giật
1. **40 giây đầu sau khi mở app không còn khựng.** Đo trên bản thử 0.7.4, Note 9: khung hình lâu nhất lúc cuộn Thư viện từ 351–367 ms còn 17–50 ms, khởi động từ 708–781 ms còn 522–601 ms.
2. **Trang Cập nhật không còn treo khi có nhiều chương** (Issue #4): nạp 300 dòng mới nhất, cuộn tới đâu nạp thêm tới đó.
3. Lưu lịch sử, làm mới kho tiện ích và cập nhật thư viện chạy nền không còn chặn giao diện.

### Xem phim
4. **Phim có tiếng nhưng đen hình** do cấu hình mpv đi kèm: đã sửa, tệp cũ trên máy được sửa tự động. Cấu hình bạn tự đặt vẫn giữ nguyên.
5. **Shader:** app hỏi "Giữ shader này?" và tự tắt sau 10 giây nếu không trả lời; nút xoá shader trả lại hình; bộ nhiều tệp như Anime4K dùng được trên Android.
6. **Giữ đúng chỗ đang xem** khi đổi máy chủ, khi phim lỗi giữa chừng, khi máy chủ mới ngắn hơn, và khi thoát lúc đang lỗi. Tập dừng sát cuối thì lần sau phát lại từ đầu; tự tua về phút đầu thì lần sau mở lại đúng chỗ đó.
7. **Phim bị ngắt giữa chừng không còn bị đánh dấu đã xem.** YouTube bị ngắt sau khoảng một phút thì mở tiếp bằng trang YouTube, đúng giây đang xem; Quay lại từ trang đó về đúng màn trước.
8. Nguồn dùng `streamc.xyz` phát được trọn phim (Issue #3). Máy chủ phim bị nhà mạng chặn tên miền thì app tự tìm đường khác.
9. **RoPhim** xem lại được khi chọn tên miền `rophim.mobile`: mở RoPhim › Cài đặt › chạm `https://rophim.mobile`. Bản RoPhim tự dùng tên miền mới sẽ có trong bản cập nhật kho tiện ích sau.
10. Nút Thử lại dễ thấy và luôn bấm được; có vòng xoay khi hình đứng; khung báo lỗi tự ẩn khi phim đã chạy.
11. Windows: thanh điều khiển luôn hiện lại sau khi tua bằng chuột; cửa sổ video nhỏ đi đúng theo chuột.
12. **Tải phim:** phim xem được mà tải báo "Failed to load m3u8 body" nay tải được; máy chủ này hỏng thì app thử máy chủ kế tiếp. Máy chủ chính của một số phim RoPhim trước đây báo 404 khi tải, nay tải được.

### Android TV
13. Không còn treo khi mở phim (thử trên máy ảo). Viền tiêu điểm rõ hơn, Back trong bảng cài đặt không thoát phim, hộp chọn chỉ chọn khi bấm OK, thanh trượt không giữ phím Lên/Xuống, điều khiển từ xa dùng được trong trang YouTube và Shorts. Back ở trang chi tiết phim về màn trước thay vì thoát app.

### Khác
14. Tor trên Windows chạy được khi app nằm trong thư mục có dấu cách. Trang bị chặn kiểu treo kết nối cũng tự thử qua Tor.
15. Thẻ SD không đọc được không còn bị coi là thư mục rỗng; thẻ đã tháo được bỏ qua ngay.
16. Sao lưu có công tắc riêng cho kho tiện ích và nhóm tiện ích đã hợp nhất.
17. Bấm chương hoặc tập có nguồn đang tắt thì app báo rõ. Bộ lọc kết quả ghi số mục đang ẩn.
18. "Kích thước lưới" áp dụng cho hàng Lịch sử, Phổ biến và Mới nhất. Đóng ô tìm kiếm Thư viện thì bỏ lọc.
19. Bổ sung bản dịch còn thiếu cho 66 ngôn ngữ.
20. Cài đặt Wi-Fi trên Android không còn hiện mạng bịa; có nút mở cài đặt hệ thống.
21. Ảnh truyện ở máy chủ có tên như `s34.cc3t.net` tải được. Thẻ "Lỗi" trong Thông báo hiện lại các lần tải hỏng.
22. Liên kết thêm kho tiện ích mở thẳng YomiHub, không còn hỏi chọn giữa hai mục trùng tên. Back ở ô tìm ngôn ngữ của tiện ích đóng ô tìm thay vì thoát trang. Tên máy chủ có dấu tiếng Việt trong tiện ích không còn bị vỡ chữ (tiện ích đã cài thì cài lại).
23. Nguồn cục bộ của Truyện tranh, Phim và Tiểu thuyết mở được, không còn trang xám.
24. Tiện ích chưa cài hiện đúng tên và phiên bản mới của kho, không còn kẹt ở tên cũ như "(Ngừng hoạt động)".
25. Back ở ô tìm trong trang Duyệt đóng ô tìm trước, không thoát app.
26. Android 6 và máy có nhân cũ: nguồn phim, truyện không còn quay mãi.
27. Android: mở lại app sau khi bấm Back, hoặc khi hệ thống đã đóng màn hình app mà VPN hay lượt tải còn chạy, không còn kẹt ở logo.
28. Tải phim: ghép xong đoạn nào xoá đoạn đó nên không còn cần gấp đôi bộ nhớ; hết bộ nhớ thì báo lỗi. Phim NguonC (streamc.xyz) tải về là phim thật, không còn là tệp hỏng mà vẫn báo tải xong.

### Giới hạn đã biết

- RoPhim để tên miền mặc định có thể báo "Không có kết quả" vì nhà mạng chặn: đổi sang `rophim.mobile` như mục 9. Mục Mới Nhất của NguonC còn trống; Phổ Biến và tìm kiếm vẫn dùng được. Cả hai sẽ được sửa trong bản cập nhật kho tiện ích sau.
- Nếu trang YouTube trong app không có tiếng, chạm biểu tượng loa ở góc trên bên trái video. Trên Android 6, trang này cần chạm nút phát một lần.
- Phim NguonC tải bằng bản cũ có thể là tệp hỏng. App không tự sửa tệp này: hãy xoá rồi tải lại.
- YouTube từ chối phần sau của video với trình phát ngoài, nên tải video YouTube dài có thể hỏng.
- Trang có CAPTCHA/Cloudflare Turnstile: bạn tự giải trong app. Anime47 cần đăng nhập.
- 234 tiện ích vBook mã hoá không chạy được.
- Một số máy chủ phim từ chối Tor; app tự sang máy chủ khác, có thể chờ khoảng nửa phút.
- Hình trong hình ở trang YouTube: YouTube tự dừng phim khi ô quá nhỏ; mở lại toàn màn hình thì phim chạy tiếp.
- Windows 10/11 x64. ARM64 chưa kiểm trên máy thật; không có bản Windows 7, x86, ARM 32-bit.
- Bản cuối đã thử trên Galaxy Note 9 (Android 10) và máy ảo Android; Android TV chỉ thử trên máy ảo.

## English

### Faster, smoother
1. **No more stutter in the first 40 seconds after launch.** Measured on a 0.7.4 test build, Galaxy Note 9: longest frame while scrolling the Library went from 351–367 ms to 17–50 ms, start-up from 708–781 ms to 522–601 ms.
2. **The Updates page no longer freezes with many chapters** (Issue #4): it loads the newest 300 rows, then more as you scroll.
3. Saving history, refreshing extension repos and updating the library no longer block the interface.

### Video
4. **Sound but a black picture**, caused by the bundled mpv config: fixed, and an existing file is repaired automatically. Your own settings are kept.
5. **Shaders:** the app asks "Keep this shader?" and turns it off after 10 seconds without an answer; clearing shaders brings the picture back; multi-file sets such as Anime4K work on Android.
6. **Your place is kept** when switching servers, when a video fails midway, when the new server's copy is shorter, and when leaving during an error. An episode stopped right at the end starts over next time; if you seek back to the first minute yourself, it reopens right there.
7. **A video cut off midway is no longer marked as watched.** When YouTube cuts playback after about a minute, the app continues on the YouTube page at the same second, and Back returns to the previous screen.
8. Sources on `streamc.xyz` play in full (Issue #3). When a provider blocks a video host's name, the app finds another route.
9. **RoPhim** plays again once you choose the `rophim.mobile` address: open RoPhim › Settings › tap `https://rophim.mobile`. A RoPhim that uses the new address by itself comes with a later extension repo update.
10. Retry is easier to see and always usable; a spinner shows while the picture is stuck; the error panel hides once the film plays.
11. Windows: the controls always come back after seeking with the mouse; the floating video follows the pointer.
12. **Film downloads:** films that played but failed to download with "Failed to load m3u8 body" now download; when one server fails, the app tries the next. The main server of some RoPhim films, which used to answer 404 to downloads, now works.

### Android TV
13. No more freeze when opening a film (tested on an emulator). Clearer focus outline, Back in the settings panel no longer leaves the film, choice lists select only on OK, sliders no longer trap Up/Down, and the remote works in the YouTube page and Shorts. Back on a film's detail page returns to the previous screen instead of leaving the app.

### Other
14. Tor on Windows works when the app sits in a folder with spaces. Sites blocked by stalled connections are also retried through Tor.
15. An unreadable SD card is no longer treated as an empty folder; a removed card is skipped at once.
16. Backup has separate switches for extension repos and merged extension groups.
17. Opening a chapter or episode whose source is turned off now says so. The result filter shows how many items it hides.
18. "Grid size" also applies to the History, Popular and Latest rows. Closing Library search clears the filter.
19. Missing translations added for 66 languages.
20. Wi-Fi settings on Android no longer list made-up networks; a button opens the system settings.
21. Comic images on hosts named like `s34.cc3t.net` load. The "Errors" tab in Notifications lists failed downloads again.
22. Add-repo links open YomiHub directly instead of asking between two identical entries. Back in the extension language search closes the search instead of leaving the page. Accented server names in extensions are no longer garbled (reinstall an extension you already have).
23. The local sources for Comics, Films and Novels open again instead of a grey page.
24. Extensions you have not installed show the repository's current name and version instead of an old one such as "(Ngừng hoạt động)".
25. Back in the Browse search closes the search first instead of leaving the app.
26. Android 6 and devices with an old kernel: film and comic sources no longer load forever.
27. Android: reopening the app after Back, or after the system closed its screen while a VPN or a download kept running, no longer hangs at the logo.
28. Film downloads: each piece is removed as soon as it is merged, so a film no longer needs twice its size in storage; running out of space now shows an error. NguonC films (streamc.xyz) are saved as real films instead of a broken file marked as downloaded.

### Known limits

- With its default address RoPhim may show "Không có kết quả" (no results) where a provider blocks it: switch to `rophim.mobile` as in item 9. NguonC's Latest list is still empty; Popular and search work. Both will be fixed in a later extension repo update.
- If the YouTube page inside the app has no sound, tap the speaker icon at the top left of the video. On Android 6 the page needs one tap on Play.
- NguonC films downloaded with an older version may be broken files. The app does not repair them: delete them and download again.
- YouTube refuses the later part of a video to outside players, so downloading long YouTube videos may fail.
- Pages with a CAPTCHA/Cloudflare Turnstile must be solved by you in the app. Anime47 needs a login.
- 234 encrypted vBook extensions cannot run.
- Some video hosts refuse Tor; the app moves to another server, which can take about half a minute.
- Picture-in-picture on the YouTube page: YouTube pauses the video when the window is too small; it goes on when you open it full size again.
- Windows 10/11 x64. ARM64 not tested on real hardware; no Windows 7, x86 or ARM32 build.
- The final build was tested on a Galaxy Note 9 (Android 10) and on Android emulators; Android TV on an emulator only.
