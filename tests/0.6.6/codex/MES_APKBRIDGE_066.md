# MES / ApkBridge — Phần B2, đợt 1

Ngày: 25/11/2026 (Asia/Saigon). Chỉ phân tích tĩnh; không sửa overlay, không biên dịch/chạy Flutter, Dart, Gradle, JVM hay thiết bị.

**Trạng thái quan trọng:** trong lúc phiên phân tích bị ngắt, Claude đã sửa overlay 0.6.6. Vì vậy báo cáo này đối chiếu log 0.6.4/0.6.5 với **snapshot hiện tại**, không trình bày lỗi cũ như thể chưa có sửa. Snapshot MES và SHA-256 nằm trong `research/yomi_mes.current_snapshot.dart`, `research/mes_snapshot_sha256.txt`. Bản diff cũ hỏng mã hóa/không còn áp dụng được đã chuyển sang `_to_delete/B2_01_mes_recovery_superseded.diff`; KHÔNG áp dụng bản đó.

## 1. Luồng thực tế

| Bước | Android | Windows 10/11 x64 | Bằng chứng |
|---|---|---|---|
| Cấu hình | Embedded mặc định; có remote do người dùng lưu | Embedded mặc định; JRE/JAR tùy chọn từ settings | `overlay/lib/yomihub/mes/yomi_mes.dart:86`, `overlay/lib/yomihub/mes/yomi_mes.dart:99`; `overlay/lib/services/m_extension_server.dart:67` |
| Tải/cài | Không cần tải ứng dụng MES riêng; dùng plugin nội bộ | Tìm bundle cạnh executable, thư mục app support, cuối cùng JRE/JAR cấu hình. API releases chọn `windows-x64-bundle.zip` | `overlay/lib/yomihub/mes/yomi_mes.dart:268`, `overlay/lib/yomihub/mes/yomi_mes.dart:386` |
| Khởi chạy | `MExtensionServer().startServer(port)`; tối đa 4 lần chọn cổng | `javaw.exe`/`java.exe`, `-Xmx768m`, UTF8, cờ verifier, proxy, `-jar`, cổng, data dir | `overlay/lib/yomihub/mes/yomi_mes.dart:208`, `overlay/lib/yomihub/mes/yomi_mes.dart:310` |
| Cổng/health | Ưu tiên 47321, rồi cổng tự do; `/capabilities` cần marker `mangayomiMihonBridge` | Cổng qua `WinProc.freePort`; tối đa 120 vòng health, mỗi vòng có delay 500 ms cộng thời gian HTTP (không phải deadline cứng 60 s) | `overlay/lib/yomihub/mes/yomi_mes.dart:134`, `overlay/lib/yomihub/mes/yomi_mes.dart:213`, `overlay/lib/yomihub/mes/yomi_mes.dart:307`, `overlay/lib/yomihub/mes/yomi_mes.dart:333` |
| Gọi tiện ích | POST `/dalvik` nội bộ; proxy mạng của tiện ích tách khỏi client loopback | Tương tự; server thiếu thì thử remote đã lưu, nếu không có thì khởi động cài nền | `overlay/lib/yomihub/mes/yomi_mes.dart:475`, `overlay/lib/yomihub/mes/yomi_mes.dart:487` |
| Khởi động lại | `ensure` chia sẻ `_starting`; lỗi kết nối thử restart và gửi lại một lần; timeout rethrow | Tương tự; đổi JVM proxy có thể restart | `overlay/lib/yomihub/mes/yomi_mes.dart:200`, `overlay/lib/yomihub/mes/yomi_mes.dart:525`, `overlay/lib/yomihub/mes/yomi_mes.dart:640` |
| ApkBridge | Có chế độ ngoài, URL tự nhập hoặc chọn từ quét LAN trong UI | `fallbackBridge` chỉ dùng URL đã lưu, cache 60 s và chia sẻ probe; khi JVM trả lỗi tương thích thử remote một lần | `overlay/lib/yomihub/mes/mes_section.dart:116`, `overlay/lib/yomihub/mes/mes_section.dart:122`, `overlay/lib/yomihub/mes/yomi_mes.dart:513`, `overlay/lib/yomihub/mes/yomi_mes.dart:599` |

`aliveAny` chấp nhận cả GET `/` trả 200 để hỗ trợ ApkBridge cũ (`overlay/lib/yomihub/mes/yomi_mes.dart:147`). Đây là kiểm tra tương thích đơn giản, không chứng minh đầy đủ dịch vụ là cầu nối Android hay giao thức `/dalvik` hoạt động. Không tự quét LAN trong luồng fallback.

## 2. MES chưa cài: lỗi lịch sử và thay đổi hiện tại

Log 0.6.5 có lời gọi thất bại vì MES thiếu, xem `audit/audit-0.6.6/input/logs_16.txt:3153`; số đếm và toàn bộ nhóm ở LOG_COVERAGE_066.md. Trước đây `_startWindows` chỉ locate rồi trả null, còn `dalvik` ném lỗi trước khi dùng remote. Nút cài thủ công ở `overlay/lib/yomihub/mes/mes_section.dart:85` là lối vào installer.

Snapshot 0.6.6 hiện tại đã có:

- `dalvik` thử cầu nối đã lưu; nếu thiếu JAR và chưa thất bại cài tự động thì gọi `unawaited(autoInstallWindows())`, trả ngoại lệ có `installing: true` để người dùng biết đang chuẩn bị (`overlay/lib/yomihub/mes/yomi_mes.dart:487`).
- Cài thủ công và tự động dùng chung `_installing` và listener tiến độ (`overlay/lib/yomihub/mes/yomi_mes.dart:374`); `_autoInstall` gom lời gọi đồng thời, `_autoInstallFailed` ngăn tải lại sau thất bại trong phiên (`overlay/lib/yomihub/mes/yomi_mes.dart:560`). Không có vòng ensure→installer→ensure tự chờ chính mình: cài nền được gọi sau ensure đã kết thúc.
- HTTP metadata/header có timeout 30 giây; stream có timeout 45 giây không nhận dữ liệu và sink đóng trong finally (`overlay/lib/yomihub/mes/yomi_mes.dart:386`). Đây là timeout từng giai đoạn/idle, không phải ngân sách tổng thời gian tải.
- Ngoại lệ có kiểu riêng và `firstInSession` (`overlay/lib/yomihub/mes/yomi_mes.dart:25`). Caller chính gom log một lần (`overlay/lib/services/isolate_service.dart:252`); Đề Xuất bỏ qua thay vì log thêm (`overlay/lib/yomihub/browse/yomi_suggestions.dart:225`). Đây là bằng chứng xử lý log; chưa chứng minh mọi màn UI chỉ hiện thông báo một lần, và static flag không dùng chung giữa isolate khác nhau.

Không tạo lại bản vá lớn trùng các sửa này. Cần Claude kiểm thử trên bản dựng của mình trước khi ghi nhận đã hết lỗi.

## 3. VerifyError, ClassCastException và ActivityThread

| Hiện tượng | Kết luận có căn cứ | Hướng xử lý |
|---|---|---|
| `VerifyError: Bad type on operand stack` | Cờ `-XX:-BytecodeVerificationRemote` thực sự nằm trước `-jar` tại `overlay/lib/yomihub/mes/yomi_mes.dart:318`; `WinProc.start` truyền danh sách nguyên vào `Process.start` tại `overlay/lib/yomihub/win/win_process.dart:44`. Không thấy lỗi ghép command string trong đường này. | Phải ghi Java version/vendor, stderr khởi động, hash JAR/APK trên bản dựng để biết JVM chấp nhận cờ và có chạy đúng binary không. Không thể lấy việc log 0.6.5 thiếu MES làm bằng chứng VerifyError đã hết. |
| `class x2 cannot be cast to class d0` | Đây là lỗi kiểu runtime; tắt verifier không tự sửa quan hệ kiểu/classloader. Log chi tiết thuộc nhóm B1; bộ nhận diện hiện có tại `overlay/lib/yomihub/mes/yomi_mes.dart:621`. | Giữ lớp lỗi gốc; kiểm dex2jar và bộ stub/classloader đúng phiên bản của MES, tạo fixture từ APK lỗi. Có thể dùng Android bridge đã cấu hình và xác nhận tương thích. Không khẳng định classloader là nguyên nhân duy nhất khi chưa có JAR/APK để kiểm. |
| `android.app.ActivityThread` | Nhóm lỗi JVM desktop cần API Android; Dart chỉ có thể chọn backend khác, không cung cấp Android runtime bằng một cờ Java. `needsAndroidRuntime` nhận diện nhóm Android tại `overlay/lib/yomihub/mes/yomi_mes.dart:621`. | Android bridge là đường dự phòng thích hợp để thử. Nếu vá upstream stub, phải biết chính xác class/method/field được gọi và semantics, không tạo stub rỗng trả null tùy tiện. Chưa kiểm nội dung binary MES nên chưa chứng minh class hoàn toàn vắng thay vì lỗi khởi tạo/phụ thuộc. |

Không thêm `-Xverify:none`/`-noverify` trong diff. Tài liệu chính thức Oracle JDK 13 ghi hai lựa chọn đã deprecated; mở rộng tắt verifier không sửa ClassCastException hoặc cung cấp ActivityThread. Nguồn: https://www.oracle.com/java/technologies/javase/13-relnote-issues.html (mục Deprecated Java Options). Cờ hiện tại cũng chưa được xác nhận runtime trong phạm vi này.

Snapshot đã thử remote một lần khi response chứa lỗi JVM/Android (`overlay/lib/yomihub/mes/yomi_mes.dart:513`). Marker capabilities không chứng minh remote là Android; remote có thể là MES desktop khác và vẫn trả cùng lỗi. Không được ghi “đã sửa mọi tiện ích Keiyoushi”.

## 4. Các điểm còn hỏng/rủi ro cần kiểm

| ID / mức | Bằng chứng | Phát hiện và đề xuất |
|---|---|---|
| B2-R1 / TB | `overlay/lib/yomihub/mes/yomi_mes.dart:88`, `overlay/lib/yomihub/mes/yomi_mes.dart:599` | Đổi remote xóa `_altProbe`, nhưng probe cũ đang await vẫn có thể ghi lại URL/cache cũ và `whenComplete` xóa probe mới. Diff thêm generation guard: kết quả cũ trả null, không ghi cache/khóa của thế hệ mới. |
| B2-R2 / TB | `overlay/lib/yomihub/mes/yomi_mes.dart:607`, `overlay/lib/yomihub/mes/yomi_mes.dart:519` | Auto-fallback chấp nhận URL có userInfo/query/fragment, còn log chèn toàn remote. Diff không tự dùng các URL này và bỏ URL khỏi log. Không kiểm hay đưa thông tin đăng nhập thật vào báo cáo. Chế độ remote thủ công giữ nguyên; nếu cần auth phải thiết kế kênh cấu hình riêng. |
| B2-R3 / TB | `overlay/lib/yomihub/mes/yomi_mes.dart:427`, `overlay/lib/yomihub/mes/yomi_mes.dart:435` | Installer xóa runtime cũ trước khi giải nén/xác nhận bundle mới. Zip hỏng có thể làm mất bản MES đang dùng. Đề xuất extract vào staging, kiểm JRE/JAR, sau đó đổi thư mục và rollback; chưa đưa vào diff nhỏ này vì cần thiết kế giao dịch và test lỗi file-lock. |
| B2-R4 / TB | `overlay/lib/yomihub/mes/mes_section.dart:49`, `overlay/lib/yomihub/mes/mes_section.dart:55` | Fallback theo request không thay embedded/baseUrl; UI `_check` khi embedded chỉ kiểm local. Có thể hiện local chết dù request dùng remote thành công. Đề xuất hiển thị backend hiệu lực riêng, không âm thầm sửa tùy chọn người dùng; cần test widget. |
| B2-R5 / TB | `overlay/lib/yomihub/mes/yomi_mes.dart:121`, `overlay/lib/yomihub/mes/yomi_mes.dart:300`, `overlay/lib/yomihub/mes/yomi_mes.dart:333` | Người dùng tắt embedded khi start đang await locate/health: luồng start chưa kiểm lại lựa chọn trước khi gán `_base/onUrl`. Đề xuất generation lifecycle và hủy/stop kết quả khởi động lỗi thời; không nhầm một `if` với hủy mọi race. |
| B2-R6 / Thấp | `overlay/lib/yomihub/mes/yomi_mes.dart:560`, `overlay/lib/yomihub/mes/yomi_mes.dart:571` | “Một lần” hiện là single-flight + chặn sau thất bại; thành công không có cờ attempted vĩnh viễn trong phiên. Nếu runtime bị xóa/locate lại không thấy, có thể tải lại. Nếu yêu cầu đúng một lần/phiên tuyệt đối, cần cờ attempted riêng và thao tác retry thủ công rõ ràng. |
| B2-R7 / TB | `overlay/lib/yomihub/mes/yomi_mes.dart:147`, `overlay/lib/yomihub/mes/yomi_mes.dart:607` | Health `/` 200 của URL do người dùng nhập chưa chứng minh là bridge. Cần probe giao thức không gây tác dụng phụ hoặc ghi rõ trạng thái “HTTP sống, chưa xác nhận bridge”; giữ tương thích ApkBridge cũ. |

Các rủi ro R3–R7 được bàn giao rõ là chưa vá/chưa kiểm runtime, không phủ nhận các sửa Claude đã có.

## 5. Diff và kiểm chứng

- Bản đề xuất duy nhất đang dùng: `patches_066/B2_01_mes_recovery.diff`, chỉ sửa logic cache fallback và log/URL; không đổi cờ JVM, không thêm dependency, không sửa nguồn trực tiếp.
- Đã chạy từ gốc dự án: `git apply --check audit/audit-0.6.6/codex/patches_066/B2_01_mes_recovery.diff` → **exit 0** sau khi tái tạo UTF-8. Reviewer phải kiểm lại vì Claude đang sửa đồng thời.
- Script tạo diff: `research/refresh_mes_diff.cjs`; chỉ đọc overlay, ghi snapshot/proposed/diff trong codex. Không dùng script cũ `prepare_mes_diff.cjs` để tái áp bản lịch sử.
- Không chạy `git apply` thật; không chạy analyze/test/build. Exit 0 chỉ chứng minh patch khớp snapshot.

## 6. Test đề xuất cho Claude/Copilot (chưa chạy)

| Tệp đề xuất | Ca cần xác nhận |
|---|---|
| `overlay/test/yh_066_mes_fallback_race_test.dart` | Fake health bằng Completer: probe A chờ; người dùng đổi B; probe B chờ; A hoàn tất → không cache A, không clear future B; B hoàn tất → cache B. Kiểm cả A thất bại và thành công, đổi URL trống, nhiều lời gọi cùng thế hệ chỉ một probe. Cần seam inject health để kiểm hành vi, không test grep chuỗi mã. |
| `overlay/test/yh_066_mes_fallback_url_test.dart` | URL saved http/https bình thường được probe; URL userInfo/query/fragment không được auto-probe; trailing slash chuẩn hóa; log fallback không chứa URL. Fixture giả không dùng secret thật. |
| `overlay/test/yh_066_mes_install_test.dart` | N lời gọi đồng thời manual+auto chỉ một tải và một ghi zip; listener nhận tiến độ; timeout metadata/header/idle stream đóng sink/client; lỗi cài không tự lặp; người dùng retry thủ công được; cài không block UI. |
| `overlay/test/yh_066_mes_runtime_fallback_test.dart` | JSON lỗi VerifyError/ClassCast/ActivityThread thử remote tối đa một lần; JSON success hoặc JSON malformed không tự chuyển; remote chết giữ lỗi gốc; remote JVM vẫn lỗi không lặp vô hạn. |
| `overlay/test/yh_066_mes_notice_test.dart` | MES chưa cài qua nhiều nguồn chỉ một log cảnh báo trong cùng isolate; installing không đánh dấu nguồn chậm; Đề Xuất không log lại; kiểm mọi UI caller và ranh giới isolate. |
| `overlay/test/yh_066_mes_settings_status_test.dart` | Local chết/remote sống hiển thị đúng backend hiệu lực; đổi/tắt embedded giữa start không gọi onUrl kết quả cũ; tiến độ cài nền cập nhật trên màn Duyệt. |

Kiểm tích hợp sau này: Windows sạch không bundle, bundle hợp lệ, bundle hỏng, offline, HTTP 429, cổng bị chiếm; CBHentai/Manga Ball/DamCoNuong/AVSub qua JVM và Android bridge cùng APK/version. Thu stderr JVM, response đã che bí mật, ảnh UI đúng bản dựng. Không thực hiện những ca đó trong Phần B này.
