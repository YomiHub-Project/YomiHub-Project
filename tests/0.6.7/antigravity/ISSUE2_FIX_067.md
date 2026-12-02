# YomiHub 0.6.7 — Sửa Issue #2 phía ứng dụng (Phần E1, Đợt 2)

Căn cứ: `audit/audit-0.6.7/codex/ISSUES_067.md` (dòng 17, 19) và `audit/audit-0.6.7/antigravity/BRIEF_antigravity_067_r2.md`.

## Tóm tắt thay đổi & lý do

1. **`overlay/lib/yomihub/extensions/repo_log_format.dart` (tạo mới, thuần Dart)**
   - `sanitizeRepoUrl(String? raw)`: loại bỏ `userInfo` (`user:pass@`), `query` (`?...`), và `fragment` (`#...`), giữ `scheme`, `host`, `port` (nếu khác cổng mặc định 80/443) và `path`; có regex dự phòng khi `Uri.tryParse` không phân tích được. Mục tiêu: tránh lộ thông tin xác thực/token trong log lỗi.
   - `formatExtensionLogHeader(...)`: dựng chuỗi `where` có đủ tên nguồn, `id: <id>` (nếu có), `v<version>` (nếu có), `lang`, `engine`, `repo` (URL đã qua `sanitizeRepoUrl` hoặc `Built-in/Local`), `serviceType` và `target`. Giải quyết mục còn thiếu ở `ISSUES_067.md:17`.
   - `RepoFailureKind`, `RepoRefreshFailure`, `classifyRepoError(Object error)`: phân loại lỗi kho thành `DNS`, `hết thời gian`, `HTTP <code>`, `định dạng sai`, `lỗi mạng`, hoặc `error.runtimeType.toString()`. Kiểm tra DNS/Timeout trước SocketException và HTTP status trước FormatException để không phân loại sai thông điệp lồng ghép (như `FormatException('Không đọc được kho ...: máy chủ trả về HTTP 503')`).
   - `findDuplicateRepoHosts(...)` & `repoDisplayLabel(...)`: phát hiện host xuất hiện ≥ 2 lần và giữ nhãn tách biệt (kèm `host/path` sạch) để hai kho dùng chung host (vd. `raw.githubusercontent.com`) không bị gộp chung.

2. **`overlay/lib/services/isolate_service.dart` (sửa vùng dòng 243–251)**
   - Import `repo_log_format.dart` và dùng `formatExtensionLogHeader(...)` truyền `source?.name`, `source?.id`, `source?.version`, `source?.lang`, `langEngine`, `source?.repo?.name`, `source?.repo?.jsonUrl`, `serviceType`, và `target` (`url ?? q ?? page ?? ''`, giữ cắt `query` 80 ký tự). Mọi URL kho trong log đều đi qua `sanitizeRepoUrl`.

3. **`overlay/lib/services/fetch_item_sources.dart` (sửa)**
   - Thêm `RepoRefreshResult` và `refreshExtensionReposDetailed(Iterable<Repo> repos, Future<void> Function(Repo) fetch)`: phát hiện `duplicateHosts`, mở bọc `YomiLoggedError.inner`, phân loại lỗi qua `classifyRepoError`, tạo `RepoRefreshFailure` với nhãn tách biệt và URL sạch, ghi log lỗi khi `e is! YomiLoggedError`.
   - Giữ nguyên chữ ký `Future<({int ok, int failed})> refreshExtensionRepos(...)` (gọi `refreshExtensionReposDetailed` bên trong) để tương thích ngược hoàn toàn với `overlay/test/yh_056_part_c_test.dart:23-25`.

4. **`overlay/lib/modules/browse/browse_screen.dart` (sửa vùng dòng 226–232)**
   - Gọi `refreshExtensionReposDetailed(...)`.
   - Khi `result.failures.isEmpty`: giữ nguyên `tr('Kho thành công: {p0}. Kho lỗi: {p1}.', ...)`.
   - Khi `result.failures.isNotEmpty`: ghi 1 dòng log đầy đủ tất cả kho lỗi qua `AppLogger.log(..., logLevel: LogLevel.warning)` và hiển thị toast 5 giây (`duration: const Duration(seconds: 5)`) tối đa 3 kho đầu kèm `+{p3} kho khác` nếu nhiều hơn 3, mỗi nhánh chỉ dùng đúng 1 literal `tr(...)`.
   - Các khóa `tr()` mới đã được ghi tại `audit/audit-0.6.7/antigravity/I18N_KEYS_067_r2.md` (không sửa `assets/yomihub_i18n/*.json`).

5. **`overlay/test/yh_067_issue2_test.dart` (tạo mới)**
   - Kiểm thử `sanitizeRepoUrl`, `formatExtensionLogHeader`, `classifyRepoError` (DNS/timeout/HTTP/format/network/other), `refreshExtensionReposDetailed` với 2 kho cùng host lỗi khác nhau + 1 kho thành công, và kiểm tra tương thích ngược `refreshExtensionRepos`.

## Kiểm tra đã thực hiện
- Kiểm tra cân bằng ngoặc `()[]{}`, chuỗi/comment và quét từ khóa tên kho cũ bị cấm hoặc secret trên cả 5 tệp Dart bằng script Node.js (không chạy `flutter`/`dart`/build theo quy tắc).
