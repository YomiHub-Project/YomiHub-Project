# C2 – Rà mã 0.7.3 r1

Đối chiếu `git diff v0.7.2` với overlay hiện tại; chỉ rà tĩnh, không chạy Flutter hoặc sửa overlay. Các bản vá ở `C2/patches/C2/` dùng đường dẫn `overlay/...`.

## Phát hiện

### TB – Chương rỗng vẫn tự nạp và hiện chương tiếp theo

- `overlay/lib/modules/manga/reader/reader_view.dart:338-356,553,1225-1265,1274-1289`: `_initCurrentIndex` gọi `_proactivePreload` trước khi khung rỗng ngăn widget con. Khi chương hiện tại không có trang, chương kế tiếp có thể được nối vào danh sách; `setState` dựng lại và khung “không có trang” biến mất.
- Tái hiện: mở chương local archive không có ảnh nhưng có chương kế tiếp hợp lệ; để tải trước hoàn tất. `reader_view.dart:96-100` vẫn cho archive vào gallery; `services/get_chapter_pages.dart:110-125,160-178` cho phép danh sách ảnh rỗng; `managers/chapter_preload_manager.dart:128-159` nối trang chuyển tiếp và chương kế.
- Vá `01_reader_empty_no_adjacent.patch`: sau khởi tạo preload manager, thoát sớm nếu không có trang, không khởi động preload/tự bật fullscreen.
- Test widget trong `C2/test overlay/test/yh_073_c2_reader_empty_test.dart` kiểm tra nhánh chương remote 0 trang và nút quay lại, **chưa** tái hiện nhánh gallery local/preload ở trên. Cần bổ sung widget/integration test với archive rỗng và chương kế được mock; không thể xác nhận runtime trong lượt cấm Flutter.

### TB – Kết quả AniList không liên quan chặn thử biến thể tên sạch

- `overlay/lib/services/anilist_discovery.dart:243-261,269-284`: `bestTitleMatch` trả null khi không đủ giống (`overlay/lib/services/discovery/title_match.dart:43-67`), nhưng `pickBestDiscoveryMediaId` lại lấy ứng viên đầu tiên. Bất kỳ kết quả nhiễu nào cho chuỗi gốc khiến vòng lặp trả ngay, không thử biến thể đã làm sạch và có thể gán nhầm ID.
- Tái hiện: `pickBestDiscoveryMediaId('Solo Leveling', [DiscoveryMedia(id: 1, english: 'Unrelated Series')])` trả 1 thay vì null; khi tìm mạng, kết quả đầu không liên quan cũng ngăn thử biến thể kế tiếp.
- Vá và test trong `03_anilist_reject_unrelated.patch`: chỉ nhận kết quả vượt ngưỡng, cho vòng tìm thử biến thể kế tiếp. Đánh đổi: có thể bỏ sót alias không có trong các tên AniList; cần kiểm thử dữ liệu thực.

### TB – Chỉ số spread cũ có thể bị lưu thành tiến độ sai

- `overlay/lib/modules/manga/reader/reader_view.dart:1827-1833` kiểm biên *sau* chuyển đổi; ở chế độ hai trang, `overlay/lib/modules/manga/reader/utils/reader_page_index_math.dart:183-191` kẹp chỉ số spread vào phạm vi hợp lệ. Vì vậy chỉ số cũ vượt biên không trả null như ý định mà trở thành trang cuối; chỉ số âm trở thành trang đầu.
- Tái hiện logic: danh sách 4 trang, hai spread, gọi chuyển đổi với chỉ số 2; kết quả là chỉ số trang 2 thay vì từ chối. Nếu `_currentIndex` cũ tới lúc pause/dispose (`reader_view.dart:220-222,243-245`), tiến độ sai có thể được ghi. Chưa xác minh tần suất xuất hiện chỉ số cũ ngoài đời.
- Vá và test `04_reader_stale_spread.patch`: kiểm biên spread trước khi chuyển đổi, giữ nguyên phép kẹp tại các call site khác.

### Thấp – Mốc log trong bộ nhớ bị thay bởi mốc Hive cũ

- `overlay/lib/yomihub/repos/dead_repos.dart:146-163`: mốc đã ghi trong phiên bị ghi đè khi hộp prefs mở ra có timestamp cũ. `overlay/lib/services/fetch_sources_list.dart:55-59` cho phép tiếp tục sau timeout 5 giây.
- Tái hiện: prefs chưa mở, gọi `consumeDailyDeadLog(now: t)` được true; prefs mở với mốc t−2 ngày; gọi lại lúc t+1 phút sẽ lại được true. Có thể phát hai dòng trong 24 giờ khi khởi tạo prefs chậm.
- Vá và test `02_dead_log_keep_newest.patch`: dùng mốc mới hơn giữa RAM và Hive, đồng bộ lại Hive khi RAM mới hơn; test mô phỏng Hive cũ sau lần ghi đầu.

## Các điểm yêu cầu kiểm tra

- **Trình đọc:** `reader_view.dart:217-220,240-245,1395-1400,1536-1539,1577-1580,1827-1833` đã chặn null/rỗng/biên ở các điểm tương ứng, trừ giới hạn đã bị kẹp trước kiểm tra như nêu trên. `reader_page_content.dart:189-204,249-252` dùng `itemCount` và index của builder; `image_view_webtoon.dart:480-495,506-511,548-558,643-660` tương tự, riêng spread kiểm biên trên. Không thấy đường builder thông thường truy cập `pages[0]` khi itemCount bằng 0; đây là kết luận tĩnh, không chứng minh mọi callback sau thay đổi danh sách. Lỗi preload rỗng nêu ở trên vẫn tồn tại.
- **Hive:** toàn bộ các tham chiếu tên hộp trong `overlay/lib` được rà; `browser_screen.dart:35-40` mở `Box<String>`, `yomi_backup_extras.dart:130-140` mở `<String>` khi chưa mở; restore đi qua `BrowserHistory.replaceAll` tại `yomi_backup_extras.dart:275-294`, không mở dynamic nhánh này. Chưa chạy test Hive thực tế.
- **Dead repos:** ngoài lỗi chuyển từ RAM sang prefs kể trên, trường hợp prefs đã mở và `put` thành công có mốc được ghi vào bộ nhớ Hive trước lần gọi kế tiếp (`dead_repos.dart:146-163`, `yomi_prefs.dart:37-45`). Chưa chứng minh hành vi khi lỗi ghi đĩa hoặc đồng hồ hệ thống lùi.
- **AniList:** `anilist_discovery.dart:216-238` tách `|`, `/`, `;` trước khi làm sạch hậu tố theo từng phần, khắc phục việc mất tên phụ. Test hiện tại `overlay/test/yh_073_recommendations_test.dart:11-18` kiểm ví dụ này; vấn đề chọn nhầm kết quả ở trên chưa được test đó bao phủ.
- **HTTP/2:** `player_net.dart:115-124` chỉ công nhận status khác null và dưới 400; timeout/lỗi không bị xem là thành công. `http2_proxy.dart:165-185` thăm dò HTTP/2 riêng, cho phép redirect; chưa kiểm mạng thực.
- **TV:** `main.dart:781-793,834-839` lọc chỉ URL anime khi TV và chỉ thêm anime; danh sách rỗng hiện unsupported. Chưa kiểm thực tế route/deep link hoặc thiết bị.
- **Cloud và lựa chọn nhạy cảm:** `backup.dart:69-74,188-212,229-245` tải đúng file đã tạo theo lựa chọn mục 8; cookies, tracker và một số khóa extras được lọc khi bỏ chọn (`yomi_backup_extras.dart:141-148`). Nhưng mã hóa là tùy chọn, nên chọn mục 8 đồng nghĩa dữ liệu nhạy cảm có thể nằm trong bản cloud không mã hóa; không thể kết luận bảo mật tuyệt đối hoặc sự đồng ý cloud từ việc chọn mục 8. Đáng chú ý đường upload thủ công vẫn chủ động bỏ 8 (`cloud_backup_screen.dart:58-70,231-235`), khác đường tự động và không phản ánh cùng lựa chọn; cùng hàm còn dùng cho chia sẻ (`cloud_backup_screen.dart:399`). Đây là chính sách bảo mật cũ có chủ ý, không tự bỏ bộ lọc vì sẽ thay đổi cả chia sẻ/tiết lộ dữ liệu; coordinator cần quyết định và thông báo rõ cho người dùng. `overlay/test/yh_073_backup_security_and_merge_test.dart:216-226` chỉ kiểm chuỗi nguồn, không kiểm nội dung thực trên cloud.

## Kiểm chứng

- Các patch LF; từng bản kiểm tra `git -c core.autocrlf=false apply --check` từ root: xem NOTES để biết kết quả từng bản.
- Không chạy Flutter test/build, không chạy adb, không commit/push. Widget test và regression test trong patch chưa được chạy; chưa có bằng chứng vận hành trên thiết bị.
