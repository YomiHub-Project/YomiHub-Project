# Codex — YomiHub 0.6.5, đợt 3 (giao lúc 00:50 25/11/2026)

## Việc
1. **Changelog** `codex/CHANGELOG_065_draft.md`: so với 0.6.4 (xem `TECHNICAL_UPDATE_NOTES.md`, `codex/FEATURE_CHECK_065.md`, `codex/LOG_COVERAGE_065.md`, `codex/INTEGRATION_GAP_065.md`). Hai phần "Tính năng mới" và "Lỗi đã sửa", có bảng thống kê số lượng. Mỗi dòng ghi tệp/hàm bằng chứng (đọc `overlay/lib/...` chỉ để đối chiếu, không sửa). Danh sách đã làm (Claude xác nhận): đổi kho GitHub sang tổ chức YomiHub-Project + tự chuyển địa chỉ kho cũ; thêm nhiều kho bằng dán nhiều URL; sửa Stack Overflow trang Cập nhật (yomiSwitchMap); sửa tạo WebView thất bại trên Windows (gợi ý WebView2); sửa VerifyError M-Extension-Server (-XX:-BytecodeVerificationRemote) + nhãn log [Lỗi Nguồn]/[Lỗi Mạng]; Tor chỉ tắt ở lần lỗi thứ 2; sao lưu Lịch sử trình duyệt & VPN/DNS (bật/tắt); nút Sao lưu nhanh ở Thư viện; gộp công cụ "Hợp Nhất Các Bộ" thành màn riêng; đám mây: OneDrive/Dropbox dùng sẵn (không cần tự tạo app), xoá bản cũ trên đám mây theo số bản giữ lại, biểu tượng nhà cung cấp; dấu "đã thêm vào Danh Mục" ở cả lưới và danh sách; bộ lọc Quốc Gia Phát Hành; logo mới; QR thêm mã vạch; Tìm ảnh ngược (Google Lens/SauceNAO); dịch i18n 66 ngôn ngữ cho khoá mới. Còn mở (ghi "Đã biết"): sao lưu cách hiển thị/sắp xếp từng Danh Mục; Danbooru Cloudflare; "Failed to recognize file format" (yh_hls); TeraBox không hỗ trợ.
2. **README**: cập nhật `codex/README_065_draft.md` theo mẫu Standard, link tải trỏ `https://github.com/YomiHub-Project/YomiHub-Project/releases/tag/v0.6.5`, Pages mới `https://yomihub-project.github.io/YomiHub-Project/`; bỏ mọi link `kiritokmn1403.github.io`. Bảng tệp tải: APK chính (arm64-v8a/armeabi-v7a/x86_64), APK android6 (3 ABI), APK TV, Windows Setup.exe, .appxbundle, portable .zip + -full.zip. Đánh dấu "(cần xác nhận tên tệp)" chỗ chưa chắc.
3. **docs 4 trang VI** vào `audit/audit-0.6.5/release/docs_065/`: chép bản hiện tại trong `docs/` (chỉ đọc) và sửa link sang Pages/repo mới + link v0.6.5. Ghi danh sách tệp và từng thay đổi vào `codex/DOCS_065_CHANGES.md`.

## Quy tắc chung (bắt buộc)
- KHÔNG sửa `overlay/`, `docs/`, `src/`, các thư mục build; chỉ ghi vào thư mục của mình trong `audit/audit-0.6.5/<tác nhân>/` (và `audit/audit-0.6.5/release/docs_065/` nếu được giao).
- KHÔNG đưa mật khẩu, token, Client Secret, keystore, `secrets/`, tài khoản trong sheet vào bất kỳ tệp nào.
- KHÔNG xoá tệp; tệp bỏ đi thì chuyển vào `_to_delete/`.
- KHÔNG ls -R / tìm đệ quy trên `D:\A.I Project`, `D:\yh`, `src\`.
- Không ghi "ĐẠT" nếu chưa có bằng chứng (lệnh đã chạy, dòng code, ảnh).
- **Mỗi 5 phút** ghi tiến độ vào `NOTES_r3.md` (thời gian, đã xong, đang làm, còn lại).
- Khi xong toàn bộ: tạo tệp `DONE_r3.txt` (1 dòng tóm tắt + danh sách tệp kết quả).
- Trả lời và viết bằng tiếng Việt (trừ bản tiếng Anh được yêu cầu).

## Bổ sung 02:25 (Claude)
4. **Sửa 6 điểm sai/yếu** mà `codex/REVIEW_065.md` (mục 2, R1–R6) chỉ ra: cập nhật `LOG_COVERAGE_065.md` và `FEATURE_CHECK_065.md` (R1 ≈2 330 chu kỳ + log đã lược khung; R2 thêm `browser_screen.dart:492` — Claude đã sửa cả 2 nơi; R3 Danbooru: nguyên nhân [CHẮC] WebView qua proxy 127.0.0.1:10809 còn tiện ích đi thẳng, log14:2965; R4 VerifyError ≥3 tiện ích — Claude đã sửa (`-XX:-BytecodeVerificationRemote` + `_incompatible`); R5 đường dẫn đủ `overlay/lib/modules/widgets/manga_image_card_widget.dart:75-98`; R6 bỏ "còn thiếu" mikkiio/kotatsu). Ghi thay đổi ở cuối mỗi tệp (mục "Đính chính 0.6.5 r3").
5. **README – Update 27**: bản README phải đủ các mục của mẫu Standard: Giới thiệu, Tính năng, Tải về, Yêu cầu hệ thống, **Sử dụng, Lộ trình, Đóng góp, Giấy phép, Liên hệ, Lời cảm ơn**, Liên kết; trang chủ/chính sách (docs_065) thống nhất nội dung với README.
6. Ghi chú cho changelog: Claude đã thêm (a) che `api_key`/`login`/`token` trong mọi dòng log (`AppLogger.redactSecrets`, log Danbooru), (b) sao lưu gửi lên đám mây/chia sẻ không còn kèm mục cài đặt nhạy cảm, khoá SauceNAO không vào bản sao lưu, (c) đo dung lượng bộ đệm chạy trong Isolate (màn Sao Lưu & Đồng Bộ hết giật), (d) trình duyệt trong app dùng chung WebView2 environment trên Windows.
