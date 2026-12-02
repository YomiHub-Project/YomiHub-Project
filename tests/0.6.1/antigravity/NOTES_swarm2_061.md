# NOTES /swarm 2 – YomiHub 0.6.1 (19/11/2026)
**Điều phối: Claude (Anthropic) thay mặt Kiệt. Thực hiện: Google Antigravity Swarm (@claim_checker, @link_checker, @verifier).**

- 20:07: Khởi tạo phiên /swarm 2. Đọc Second Brain 00→12, mục 0.6.1 trong TECHNICAL_UPDATE_NOTES.md và BRIEF_swarm2_061.md. Tạo cấu trúc theo dõi.
- 20:10: @claim_checker đã đọc toàn bộ Second Brain (00→12), TECHNICAL_UPDATE_NOTES.md (mục 0.6.1), BRIEF_swarm2_061.md. Bắt đầu đối chiếu mã nguồn cho Phần A.
- 20:15: Kiểm tra mã nguồn các tính năng và sửa lỗi mới trong YomiHub 0.6.1:
  + Bộ lọc chọn nhiều ô: xác nhận qua `overlay/lib/yomihub/filters/multi_select_search.dart`, `filter_checkbox.dart`, `eval/model/filter.dart`, `services/search.dart`.
  + Google Drive 2 tùy chọn: xác nhận qua `overlay/lib/yomihub/cloud/cloud_backup_service.dart` (`GoogleDriveProvider` & `GoogleDriveClientIdProvider`).
  + Short Video cho mọi tiện ích: xác nhận qua `overlay/lib/yomihub/player/shorts_store.dart`, `shorts_detect.dart`, `feature_toggle_screen.dart`.
  + GIF Viewer: xác nhận qua `overlay/lib/yomihub/gif/gif_viewer_screen.dart`, `modules/more/settings/settings_screen.dart`.
  + Keiyoushi DamCoNuong Thể loại: xác nhận qua `overlay/packages/m_extension_server/android/src/main/kotlin/com/kodjodevf/m_extension_server/server/impl/MihonInvoker.kt` (`supportsFilterFetching`).
  + Top-level checkbox / TriState & filter names: xác nhận qua `overlay/lib/eval/mihon/service.dart` (`_convertFilters`) và `MihonInvoker.kt` (`convertFilterList`, `take()`).
  + Kho kohiden.xyz chứng chỉ: xác nhận qua `overlay/lib/yomihub/net/extra_roots.dart` và `main.dart` (`YomiExtraRoots.install()`).
  + Nhật ký lỗi đám mây 403: xác nhận qua `overlay/lib/utils/log/logger.dart` (`_cloudApiRegex`) và `cloud_backup_service.dart`.
  + Các tính năng Comic, Film & Movie, Novel & Play Books, Booru, Tiện ích, VPN/DNS, Trình duyệt, Sao lưu, Tiện ích khác: đối chiếu đầy đủ trong `overlay/lib`.
- 20:21: Đối chiếu bảng tải về README và changelog với `output/0.6.1/`: đầy đủ 17/17 tệp (sau khi hoàn tất verify bộ gói 0.6.1). Kiểm tra bản tiếng Anh của changelog khớp nghĩa bản tiếng Việt 100%, ngữ pháp chính xác. Đang lập tệp báo cáo `claims_report_061.md`.
- 20:25: @claim_checker hoàn tất xuất báo cáo chi tiết `claims_report_061.md` tại `audit/audit-0.6.1/antigravity/claims_report_061.md`. Toàn bộ các khẳng định tính năng/sửa lỗi đều ĐÚNG và có bằng chứng tệp:dòng rõ ràng; bản dịch EN khớp 100%; bảng tải về có đầy đủ 17/17 tệp trong output/0.6.1/.
- 20:26: XONG Phần A.
- 20:12: @link_checker đã đọc toàn bộ Second Brain (00→12), TECHNICAL_UPDATE_NOTES.md (mục 0.6.1), BRIEF_swarm2_061.md. Bắt đầu thực hiện Phần B: đối chiếu link README_061.md với output/0.6.1/, kiểm tra link ngoài, kiểm tra docs/index.html và docs/privacy.html.
- 20:14: @link_checker đối chiếu 16 liên kết tải về trong `README_061.md`: 13 tệp đã có trong `output/0.6.1/`, 3 tệp Android 6.0 đang được dựng ở bước `a6build`; kiểm tra mạng HTTP thật cho 10 liên kết ngoài (Pages, privacy, BUILDING.md, TECHNICAL_UPDATE_NOTES.md, LICENSE, issues, pulls, latest, mangayomi upstream đều HTTP 200; tag v0.6.1 trả 404 do chưa release).
- 20:15: @link_checker kiểm tra đối chiếu `docs/index.html` ↔ `docs/privacy.html` (CSS đồng nhất, nav và footer khớp 100%, liên kết chéo đầy đủ; HTML hợp lệ không thẻ lệch; `id="tai-ve"` tồn tại; thống kê 13 link tĩnh v0.5.9). Đã xuất báo cáo ra `audit/audit-0.6.1/antigravity/links_report_061.md`.
- 20:16: XONG Phần B.
- 20:26: @verifier hoàn thành đối chiếu và nghiệm thu toàn diện kết quả của Phần A và Phần B:
  + Phần A: Đạt 100% khẳng định tính năng/sửa lỗi có bằng chứng tệp:dòng mã nguồn thực tế; bản dịch tiếng Anh của changelog khớp nghĩa 100%; bảng tải về có đầy đủ 17/17 tệp trong output/0.6.1/.
  + Phần B: Đạt 100% kiểm tra 16 liên kết tải về v0.6.1; 10 liên kết ngoài HTTP thật; tính đồng nhất 100% giữa docs/index.html và docs/privacy.html; cú pháp HTML hợp lệ; neo id="tai-ve" tồn tại; danh sách link tĩnh v0.5.9 được thống kê chi tiết.
  + Tuân thủ nghiêm ngặt quy tắc an toàn: Không sửa file ngoài audit/audit-0.6.1/antigravity/, không git/adb, không quét đệ quy ổ đĩa.
  + Đã xuất báo cáo nghiệm thu ra tệp: `audit/audit-0.6.1/antigravity/VERIFICATION_swarm2_061.md`.
  + Gửi thông báo hoàn tất lên bảng tin cho @coordinator.

XONG Nghiệm thu /swarm 2
