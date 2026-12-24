# PROGRESS 0.7.4

| Giờ (23/12) | Ai | Việc | Trạng thái |
|---|---|---|---|
| 21:38–21:43 | Claude trên máy | Khảo sát chỉ đọc, gửi báo cáo | XONG |
| 21:45 | Claude trên máy | Sao lưu 16 tệp chưa commit (SHA-256 khớp), kéo `a02ca6a`, tạo nhánh `wip/0.7.4-may` | XONG |
| 21:46 | Chủ dự án | Cấp quyền computer use 13 ứng dụng | XONG |
| – | Claude trên máy | `autosave_progress_074.ps1` (đẩy lên `wip/0.7.4-may`, không đẩy `main`; chặn commit khi nghi có bí mật) | ĐANG LÀM |
| – | Claude trên máy | Brief Antigravity r1 (S, F, T, I, W, R) | ĐANG LÀM |
| – | Claude trên máy | B sao lưu/khôi phục/đám mây | CHỜ |
| – | Claude trên máy | P kịch bản đồng bộ 7 repo plugin | CHỜ |

## Ghi chú
- Runner và tác vụ `YomiHub runners` vẫn TẮT: phiên này chạy lệnh Windows trực tiếp nên không cần.
- `audit/` bị `.gitignore`: tệp trong `audit/audit-0.7.4/` chỉ nằm trên máy.
- Second Brain 11 đang có thay đổi chưa commit từ 16/12 → autosave bỏ qua tệp này để giữ nguyên.

## Nhật ký tiếp (23/12, Claude trên máy)
| Giờ | Việc | Trạng thái |
|---|---|---|
| 21:59 | Antigravity r1: 6/6 nhóm, 15 bản vá | XONG (tự báo; Claude đã áp 4 bản nhóm R, F/W/T chưa áp) |
| 22:39 | r1 arm64 (`0.7.4+10069`) cài đè Note 9 | XONG, số đo ở `claude/NOTE9_truoc_sau_074.md` |
| 22:5x | Issue #3 mục 2, 4, 7, 8: `718d587`, `e0a9389`, `9927a1f`, `7078744` | XONG phần mã + test; chưa thử trên máy thật |
| 23:0x | Thứ tự tiêu điểm TV 0.7.3.1, trang tiện ích có Short | XONG, đã báo đám mây; ảnh `evidence/tv/` |
| 23:0x | Công tắc sao lưu kho tiện ích + nhóm hợp nhất: `8382a97` | XONG phần mã + test sao lưu/khôi phục; chưa thử trên máy thật |
| 23:0x | Gộp `2c9b27b` của đám mây, dựng r2 arm64 | ĐANG LÀM |

## CHỜ CHỦ DỰ ÁN QUYẾT ĐỊNH (không làm trong đợt này, KHÔNG phải đã bỏ)
Nguồn: `antigravity/S/STATUS_SHEETS_074.md` mục 5, nhóm B và C. Cột "Kiểm" ghi rõ ai xác nhận.

### Cần đổi kiến trúc
| Mục | Lý do chưa làm | Bằng chứng | Kiểm |
|---|---|---|---|
| Isar `^3.3.2` lên Isar 4/libmdbx | Đổi cơ sở dữ liệu của mọi người dùng, cần đường chuyển dữ liệu riêng | `overlay/pubspec.yaml:39` | Antigravity |
| Tách mã Dart của 7 plugin khỏi app | Flutter bản phát hành không nạp mã Dart lúc chạy; hiện tải dữ liệu từ repo plugin (Phương án A) | `overlay/lib/yomihub/plugins/plugin_manager.dart:75-81` | Antigravity |
| Tate-gaki của Yomihon, Nyora làm kho nguồn, port Houdoku/Tiyo/Akat | Mỗi mục là một phần đọc/nguồn mới | STATUS_SHEETS_074 `FC #1, #5`, `Update R6, R17` | Antigravity |
| Thay nguyên khối bằng Mangayomi v0.9.96 | Bản gốc đòi Flutter 3.50 | STATUS_SHEETS_074 `Update R25` | Antigravity |
| Windows ARM64 gốc | Flutter chưa biên dịch chéo; đợt này chủ dự án duyệt "Windows 10/11 x64" | thẻ duyệt 21:41 | Chủ dự án (x64) |

### Vướng bên ngoài
| Mục | Lý do | Bằng chứng | Kiểm |
|---|---|---|---|
| `upload.truyenhentaivn.store` 522, `hentaivn.show` hết giờ | Máy chủ nguồn | `input/YomiHub-log_8_23122026.txt` | Antigravity |
| 3 kho `m2k3a` 404 | Kho gốc đã xoá | `FC #6`; app gom cảnh báo ở `dead_repos.dart` | Antigravity |
| 234 tiện ích vBook mã hoá | Không có khoá giải mã | `FC #9` | Antigravity |
| Cloudflare Turnstile/CAPTCHA | Người dùng phải tự giải trong app | `FC #19` | Antigravity |
| OneDrive, Dropbox, TeraBox đăng nhập không cần Client ID riêng | Cần chủ dự án đăng ký ứng dụng với từng hãng | `Update R31–R33` | Antigravity |
| Nhân trình duyệt riêng; TLS WebView Android 6 | Giới hạn nền tảng | `FC #11`, `Update R24` | Antigravity |
| AirDrop | Giao thức riêng của Apple | `FC #24` | Antigravity |
| TeraBox chỉ liệt kê được 200 tệp mỗi lần | Giới hạn API, chưa có phân trang | `cloud_backup_service.dart` | Claude |

### Chưa kiểm được trong đợt này
- Cập nhật trên 300 dòng: Note 9 chỉ có 128 dòng.
- Phim "Đảo Hải Tặc" tập 1180 đen hình trong ảnh chụp ở cả 0.7.3.1 và r1: cần nhìn trực tiếp hoặc thử phim khác.

### 24/12 01:07 – r3
- Note 9: r3 cài đè 00:24, profile 00:54, r3 lại 01:03. Kết quả ở claude/NOTE9_truoc_sau_074.md. Đã trả `svc power stayon false`, mediacodec-copy, script và mpv.conf (giữ dòng r3 tự sửa).
- Shader trên Mali-G72 vẫn đen; clear đúng là `change-list glsl-shaders clr ""` (cloud: e91e533, vào r4).
- Đang dựng: TV (job 25300), rồi Windows (job 16272, dữ liệu riêng Documents\YomiHub-QA074, bản chép của tôi).

## 24/12 03:08 (máy của chủ dự án)
- r4 (5085c21) và r5 (87c5ee1) đã cài đè và đo trên Note 9: xem `claude/NOTE9_truoc_sau_074.md`. App trên máy hiện là r5.
- wip/0.7.4-may đã trộn f1a2509 và c8eba9a (mã r6), đẩy tới 26a1688a (kèm kết quả nhóm I).
- r5: APK arm64 02:36, APK TV armeabi-v7a 02:58 xong; Windows (dữ liệu riêng YomiHub-QA074) đang dựng từ 02:59.
- Tiếp theo: `jobs/run_r6_074.ps1` (chỉ chạy khi r5 Windows xong, vì chép mã ghi vào bản dựng) → Note 9 → máy ảo TV (không dựng cùng lúc) → Windows khi chủ dự án cấp quyền.
- Còn phải trả lại cuối cùng: xoá bản sao `Documents\YomiHub-QA074`. Máy Note 9: giữ sáng màn hình đã tắt lúc 03:08, bật lại khi thử r6 rồi tắt.

## 24/12 04:58 (máy của chủ dự án)
- r6: Note 9 và máy ảo TV thử xong, xem `claude/NOTE9_truoc_sau_074.md`, `claude/TV_r6_074.md`. Đã gửi 11 lỗi gộp cho cloud.
- r7 (đã trộn b745efa): `jobs/run_r7_074.ps1` chỉ dựng APK arm64, bắt đầu 04:52. TV và Windows đợi bản sửa lỗi TV.
- Tiếp theo: Note 9 với r7 (streamc.xyz phát/tua/tải, Thử lại khi ngắt mạng), rồi trộn bản sửa TV và dựng đủ ba bản.

## 24/12 08:44 (máy của chủ dự án)
- Windows r11, r12, r13: xem `claude/WINDOWS_r8_r11_074.md`. r13 đạt phần thanh điều khiển và mốc xem gần cuối.
- r14 (`jobs/run_r14_074.ps1`): điện thoại và TV từ 6f49fb6, Windows từ 6bf9607. Điện thoại dựng từ 08:39.
- Nhật ký thay đổi bản nháp: `release/YomiHub-0.7.4-changelog.md`; bỏ mục chưa thử đạt trước khi phát hành.
- Tự lưu chỉ đẩy khi nó tự commit: sau mỗi lần gộp phải tự đẩy nhánh wip/0.7.4-may.
- Còn lại: r14 Windows (YouTube, khung báo lỗi), bản cài, Note 9 (chưa thấy qua adb), máy ảo TV, Android 6, toàn bộ test, dây chuyền phát hành.

## 24/12 09:17
- Chủ dự án (09:16): không thử trên Note 9 nữa, thử trên trình mô phỏng. Note 9 lúc đó: Windows thấy đủ, adb báo offline.
- Máy ảo điện thoại: `YomiHub056_Phone_API34` (chạy được APK arm64 qua lớp dịch), `YH_Android10_API29` (cần APK x86_64).

## 24/12 14:36–15:00 (máy)
- r17 (c50196a): máy ảo Android 14 và TV đã thử, kết quả ở `claude/MAY_AO_074.md`, `claude/TV_r6_074.md`.
- Lỗi tìm ra: Back ở trang chi tiết TV thoát app (sửa f1663ab); Nguồn cục bộ ra màn xám (sửa 0f29ad9).
- r18 = 7d3e4588, dựng từ 14:54 bằng `jobs/run_r18_074.ps1`: APK x86_64, TV armeabi-v7a, Android 6 x86_64; không dựng Windows (phần chuột dồn vào bản cuối). Trạng thái: `logs/r18_074_status.txt`.
- Tệp thử Nguồn cục bộ: `%TEMP%\b074\local` (phim 90 s, CBZ 4 trang, EPUB).
- Kho tiện ích 0.1.4: chưa đóng gói APK, chờ chủ dự án trả lời về khoá ký. Không chạy `android/build_apks.ps1` trong thư mục không có khoá: script tự tạo khoá mới.

## 24/12 16:12 (máy): phần để sau 0.7.4
- TV: khung phim nhỏ che vài nút của Short; chưa thử đóng khung bằng điều khiển.
- TV: đóng ô tìm kiếm Lịch sử thì tiêu điểm rơi vào "Xoá tất cả".
- Nguồn cục bộ: thiếu quyền truy cập tệp chỉ ghi "Không có kết quả"; chép phim lúc app đang mở phải mở lại app mới thấy.
Bản dựng cuối thử thêm (a3d4426): mở lại từ ô nhỏ thì YouTube chạy tiếp; đóng ô nhỏ bằng nút X thì không còn tiếng chạy nền.
