# Kiểm chứng Phần B 0.6.6 — đợt 1

Ngày 25/11/2026, giờ Việt Nam. Trạng thái: B1 và diff đã kiểm tĩnh; chờ kiểm citation B2 cuối. Không có kết quả biên dịch hoặc kiểm thử runtime.

## Kết quả B1

- Đếm lại 272 header đúng phiên bản: 191 bản 0.6.4 (57), 81 bản 0.6.5 (58); 38 ERROR, 112 WARNING, 122 INFO. Không tính mỗi dòng stack như sự cố mới. Các nhóm chồng nhau nên không cộng thành tổng lỗi độc lập.
- Tất cả nhóm bắt buộc có trong báo cáo. Bad type có 4 header nhưng chỉ 2 chứa literal VerifyError. Tor bootstrap14% thuộc dòng2169 trước phạm vi, không gán cho bản mới.
- Đã kiểm 119 tham chiếu đầy đủ của B1: đường dẫn và số dòng tồn tại. Đọc ngữ nghĩa các tham chiếu mã; sửa các dòng bị dịch do Claude cập nhật nguồn đồng thời.
- Đã sửa diễn giải MES, vBook, Hako, cache count kho, route Windows: phân biệt lỗi log lịch sử và thay đổi 0.6.6 đã có trong nguồn. Không coi thiếu lỗi trong log là bằng chứng hết lỗi; không coi bình luận trong mã là kiểm thử.
- Các suy luận chưa đủ bằng chứng vẫn ghi rõ: codec/video HTML, nguyên nhân chính xác CPU freeze, tên biến lexical trùng, plugin Hako thực thi, API ActivityThread cụ thể.

## Kiểm diff đang hoạt động

`patches_066/B2_01_mes_recovery.diff`: git apply --check exit 0. Một diff nên kiểm từng tệp và cả bộ là cùng một lệnh. Chỉ check, không áp dụng.

- Guard generation tránh probe URL cũ ghi đè cache sau setRemoteUrl; completion cũ không clear probe mới.
- Loại userInfo/query/fragment khỏi remote tự fallback; bỏ URL remote khỏi thông báo fallback để giảm rò thông tin.
- Không thêm đổi cờ verifier hoặc stub Android theo phỏng đoán.
- Diff cũ được giữ riêng `_to_delete`, không thuộc bộ áp dụng. Không dùng kết quả kiểm cũ cho diff mới.

Giới hạn: generation không hủy request /dalvik đã gửi; aliveAny vẫn chấp nhận GET / HTTP200; diff không biến health này thành xác minh giao thức. Các vấn đề download/timeout/start/retry/dedupe UI ngoài diff phải theo báo cáo B2 và kiểm runtime của Claude.

## Bằng chứng tái tạo

- `review_evidence/check_citations.ps1`, `citations.csv`: kiểm path/range; đã sửa repo root lên4 cấp và thêm đuôi .js. Máy chỉ kiểm phạm vi, nội dung do reviewer đọc riêng.
- `review_evidence/counts_rechecked.txt`: kết quả chạy lại count_logs_066.ps1; `log_header_counts.csv`: đếm độc lập vòng đầu.
- `review_evidence/patch_check.txt`: lệnh và exit code.
- `review_evidence/source_hashes.csv`: SHA256, thời gian nguồn đọc để phát hiện thay đổi sau kiểm.

Không chạy flutter/dart/gradle, không cài ứng dụng/Java, không đăng nhập, không mở bí mật/Excel. Chỉ ghi trong codex. Claude cần chạy lại git apply --check ngay trước áp dụng vì overlay có thể đổi tiếp.