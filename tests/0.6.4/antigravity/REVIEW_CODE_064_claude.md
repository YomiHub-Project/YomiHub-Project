# REVIEW_CODE_064 – Claude Opus 5.5 rà mã 0.6.4 (thay Codex – chủ dự án bỏ Codex 21/11 19:55)
Phạm vi: `git diff v0.6.3..HEAD -- overlay` (36 tệp, +2115/−31). Mã đã dựng = HEAD (dây chuyền lần 2 sync 17:49, không có sửa overlay sau đó).

## Kết luận
Không có lỗi mức Cao/Trung bình (không văng, không rò rỉ dữ liệu, token Frank Yomik không ghi log, i18n đủ 18 tệp). 6 điểm mức Thấp – không chặn phát hành, đưa vào `pending_065` (quy tắc 21: không sửa overlay sau sync khi không dựng lại).

| # | Tệp:dòng | Mức | Mô tả | Đề xuất |
|---|---|---|---|---|
| 1 | `lib/eval/mihon/service.dart` (`_dalvikCf`, nhánh `on TimeoutException`) | Thấp | Lần thử lại qua Tor nếu vẫn hết giờ ném `TimeoutException` gốc (chuỗi tiếng Anh "Future not completed") thay vì thông báo tiếng Việt có hướng dẫn. | Bọc lần gọi thứ 2 trong try/on TimeoutException → cùng thông báo `tr('Trang của tiện ích không phản hồi sau {p0} giây…')`. |
| 2 | `android/.../YomiVpn.kt` `scheduleTorWaiterTimeout` | Thấp | `torStatus` được gán trên luồng `io` còn đọc ở luồng chính (không `@Volatile`). | Gán `torStatus` trong `main.post {}` hoặc đánh dấu `@Volatile`. |
| 3 | `lib/yomihub/net/chunk_proxy.dart` `YomiHlsAdFilter.handle` catch | Thấp | Mỗi lần playlist lỗi ghi 1 cảnh báo – playlist đa biến thể/làm mới live có thể lặp nhiều dòng. | `AppLogger.logOnce('hls-fallback:${origin.host}', …)`. |
| 4 | `lib/yomihub/bookshelf/bookshelf_feed.dart` `refresh` | Thấp | Đọc trang NXB bằng `http.Client()` thường – không đi qua VPN/auto-Tor; nếu nhà mạng chặn trang NXB thì chỉ có cảnh báo. | Dùng client của app (`MClient`) để hưởng proxy/auto-Tor. |
| 5 | `bookshelf_feed.dart` `parseFeed` | Thấp | So khớp `javascript`/`mailto` phân biệt hoa thường; `title.length < 6` bỏ tiêu đề rất ngắn. | `toLowerCase()` trước khi so; giữ ngưỡng 6 (tránh nút menu). |
| 6 | `lib/yomihub/bookshelf/bookshelf_cover_match.dart` `_coverBytes` | Thấp | Tải ảnh bìa không kèm Referer – bìa từ CDN chặn hotlink bị bỏ qua (không lỗi, chỉ không gợi ý). | Dùng `custom_extended_image_provider`/Referer theo host như ảnh bìa thư viện. |

## Đã kiểm, không có vấn đề
- Tor muộn: `_scheduleTorRecheck` chỉ nhận Tor khi native báo `status == 'ON'` + cổng HTTP > 0 (`_onTorLateOn`), có kiểm `generation` – không nhận nhầm.
- Proxy HLS: 302 về gốc chỉ khi URL hợp lệ; ghi `statusCode` sau khi đã gửi phần thân được bọc try.
- `dalvikTimeoutFor`: thân JSON có `"method": "getPopular$name"` … (service.dart:66/105/144/184) – regex khớp.
- Kho chết: `YomiLoggedError` được rethrow trước `catch (e, st)` chung → không ghi ERROR trùng.
- Frank Yomik: client đóng trong `finally`; token chỉ ở header; lỗi → bộ dịch có sẵn.
- Tủ Sách: danh sách `dismissed` giới hạn 500; cache 400 mục; `compute(hashes)` chạy isolate; `decodeImage` bọc try.
