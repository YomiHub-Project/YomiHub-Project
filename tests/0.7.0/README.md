# Kiểm thử YomiHub 0.7.0 (10–11/12/2026)

## Tệp trong thư mục
- `RESULTS_070_claude.md`: kết quả tổng hợp do Claude thực hiện trên Note 9 (Android 10), AVD Android 6, AVD Android TV và Windows 11.
- `evidence/note9/`: ảnh và video trên Note 9 (sao lưu Google Drive sau khi sửa, trình đọc TruyenQQ, nguồn).
- `evidence/note9_backup/`: màn Sao lưu đám mây trước khi sửa lỗi `invalid_grant`.
- `evidence/android6/`, `evidence/android_tv/`: ảnh và cây giao diện (XML) trên AVD.
- `evidence/logo/`: so sánh logo cũ và mới.
- `evidence/*.log`: log chạy kịch bản AVD.

## Kết quả chính
- Note 9: cài đè 0.6.9 giữ dữ liệu, logo mới, đọc truyện TruyenQQ đạt. Lỗi sao lưu Google Drive `invalid_grant` đã sửa (app xóa phiên và yêu cầu kết nối lại).
- AVD Android 6: mở app và đọc truyện cục bộ đạt.
- AVD Android TV: ẩn Truyện tranh, Tiểu thuyết, Play Books, Booru, Ebook.
- Windows 11:
  - Setup cài đè đạt; Cài đặt › Ứng dụng hiện 0.7.0.
  - Đóng app thoát sau 0,1–0,2 s, không còn tiến trình phụ (đã sửa lỗi tiến trình treo chiếm CPU).
  - Zip portable đạt.
  - Google Drive mở trình duyệt để đăng nhập.
  - Appx cần quyền admin để tin cậy chứng chỉ gốc.
- Samsung TV: không có TV trong mạng lúc thử, chưa cài `.wgt`.

## Những gì không đưa lên GitHub
Các tệp sau chỉ giữ trên máy, đặt tên `PRIVATE_*`:
- ảnh hoặc video có thư viện riêng hay nội dung 18+ của chủ dự án
- ảnh có tên tài khoản
- log thô của điện thoại

Video quay màn hình Windows thuộc nhóm này vì có thư viện riêng. Không có mật khẩu, token hay tài khoản nào trong các tệp ở đây.
