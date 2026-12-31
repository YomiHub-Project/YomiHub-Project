import 'package:mangayomi/models/source.dart';
import 'package:mangayomi/services/fetch_sources_list.dart'
    show YomiLoggedError, compareVersions;
import 'package:mangayomi/utils/log/logger.dart';
import 'package:mangayomi/yomihub/extensions/ext_errors.dart';
import 'package:mangayomi/yomihub/extensions/repo_log_format.dart';
import 'package:mangayomi/yomihub/vbook/vbook_bridge.dart'
    show VBookEncryptedException;

/// 0.7.5 (chủ dự án, 28/12/2026): tiện ích không cài được thì luôn có một dòng
/// trong Nhật ký ứng dụng, dù cài bằng đường nào (kho, Kotatsu, IReader, vBook)
/// và dù đây là lần bấm thứ mấy trong phiên. Trước đây Kotatsu, IReader và
/// vBook mã hoá chỉ hiện thông báo nổi, còn lỗi mạng chỉ ghi lần đầu.
class YomiExtInstallLog {
  YomiExtInstallLog._();

  /// Lý do dùng khi không kho nào báo lỗi mà tiện ích vẫn chưa có trong máy.
  static const notFound =
      'không kho nào đang bật có tiện ích này, hoặc kho không ghi địa chỉ tải mã';

  /// true khi [row] đã cài và không còn bản mới hơn đang chờ.
  static bool isInstalled(Source? row) =>
      row != null &&
      (row.isAdded ?? false) &&
      (row.sourceCode ?? '').isNotEmpty &&
      compareVersions(row.version ?? '0', row.versionLast ?? row.version ?? '0') >= 0;

  /// Lỗi của chính kho chứa tiện ích, nếu không có thì lỗi của kho đầu tiên.
  static Object pickCause(List<RepoRefreshFailure> failures, String? repoUrl) {
    if (failures.isEmpty) return notFound;
    final own = sanitizeRepoUrl(repoUrl);
    for (final f in failures) {
      if (own.isNotEmpty && f.repoUrl == own) return f.cause ?? f.shortReason;
    }
    final f = failures.first;
    return '${f.repoLabel}: ${f.cause ?? f.shortReason}';
  }

  static String format({
    String? name,
    String? lang,
    String? engine,
    String? version,
    String? repoName,
    String? repoUrl,
    bool update = false,
    required Object error,
  }) {
    final e = error is YomiLoggedError ? error.inner : error;
    var msg = YomiExtErrors.short(e);
    if (msg.isEmpty) msg = e.runtimeType.toString();
    if (msg.length > 300) msg = '${msg.substring(0, 300)}…';
    final hint = YomiExtErrors.hint(e);
    final url = sanitizeRepoUrl(repoUrl);
    final repo = [
      if ((repoName ?? '').trim().isNotEmpty) repoName!.trim(),
      if (url.isNotEmpty) '<$url>',
    ].join(' ');
    final meta = [
      if ((lang ?? '').isNotEmpty) lang!,
      if ((engine ?? '').isNotEmpty) engine!,
      if ((version ?? '').isNotEmpty) 'v$version',
    ].join(', ');
    return '[Cài tiện ích] ${update ? 'Không cập nhật được' : 'Không cài được'} '
        '"${(name ?? '').isEmpty ? '?' : name}"${meta.isEmpty ? '' : ' ($meta)'}'
        ' • kho: ${repo.isEmpty ? '?' : repo} • lỗi: $msg'
        '${hint == null || msg.contains(hint) ? '' : ' – $hint'}';
  }

  static void failed(Source? source, Object error, {String? engine}) => failedNamed(
        name: source?.name,
        lang: source?.lang,
        engine: engine ?? source?.sourceCodeLanguage.name,
        version: source?.versionLast ?? source?.version,
        repoName: source?.repo?.name,
        repoUrl: source?.repo?.jsonUrl,
        update: (source?.isAdded ?? false) && (source?.sourceCode ?? '').isNotEmpty,
        error: error,
      );

  static void failedNamed({
    String? name,
    String? lang,
    String? engine,
    String? version,
    String? repoName,
    String? repoUrl,
    bool update = false,
    required Object error,
  }) {
    final e = error is YomiLoggedError ? error.inner : error;
    AppLogger.log(
      format(
        name: name,
        lang: lang,
        engine: engine,
        version: version,
        repoName: repoName,
        repoUrl: repoUrl,
        update: update,
        error: e,
      ),
      // Lỗi mạng của trang hoặc tiện ích vBook bị mã hóa không phải lỗi app.
      logLevel: (e is VBookEncryptedException || YomiExtErrors.isNetworkError(e))
          ? LogLevel.warning
          : LogLevel.error,
    );
  }
}
