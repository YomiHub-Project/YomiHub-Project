import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:mangayomi/models/chapter.dart';
import 'package:mangayomi/models/manga.dart';
import 'package:mangayomi/repositories/source_repository.dart';
import 'package:mangayomi/utils/log/logger.dart';
import 'package:mangayomi/yomihub/i18n/yomi_tr.dart';

Future<void> pushMangaReaderView({
  required BuildContext context,
  required Chapter chapter,
}) async {
  final manga = chapter.manga.value;
  if (manga == null) {
    // 0.7.1: chương mất liên kết bộ – trước đây ném lỗi null check.
    _yhReaderNotice(
      context,
      tr('Không mở được: chương/tập này không còn thuộc bộ nào trong thư viện.'),
    );
    return;
  }
  final sourceExist = sourceRepository.isNotEmptyActiveByItemTypeLangName(
    manga.itemType,
    manga.lang ?? '',
    manga.source ?? '',
  );
  if (sourceExist || (manga.isLocalArchive ?? false)) {
    switch (manga.itemType) {
      case ItemType.manga:
        await context.push('/mangaReaderView', extra: chapter.id!);
        break;
      case ItemType.anime:
        await context.push('/animePlayerView', extra: chapter.id!);
        break;
      case ItemType.novel:
        await context.push('/novelReaderView', extra: chapter.id!);
        break;
    }
    return;
  }
  // 0.7.1 (việc tồn 0.7.0): nguồn chưa cài/chưa bật/đã gỡ → trước đây bấm
  // chương không có phản hồi gì. Nay báo rõ tên nguồn + cách xử lý.
  _yhReaderNotice(
    context,
    tr(
      'Nguồn "{source}" ({lang}) chưa được cài hoặc đang tắt nên không mở được chương. Vào Duyệt › Tiện ích để cài/bật lại nguồn, hoặc chuyển bộ sang nguồn khác.',
      {'source': manga.source ?? '?', 'lang': manga.lang ?? '?'},
    ),
  );
  AppLogger.log(
    '[Trình đọc] Bỏ qua mở chương "${chapter.name}" của "${manga.name}": nguồn ${manga.source} (${manga.lang}) chưa cài/đang tắt',
    logLevel: LogLevel.warning,
  );
}

/// 0.7.4: a SnackBar only goes to the bell (0.7.2), so a tap that opens nothing
/// looked dead. This answers the tap where it happened.
void _yhReaderNotice(BuildContext context, String message) {
  if (!context.mounted) return;
  showDialog<void>(
    context: context,
    builder: (ctx) => AlertDialog(
      content: Text(message),
      actions: [
        TextButton(
          autofocus: true,
          onPressed: () => Navigator.of(ctx).pop(),
          child: Text(tr('Đóng')),
        ),
      ],
    ),
  );
}

void pushReplacementMangaReaderView({
  required BuildContext context,
  required Chapter chapter,
}) {
  final manga = chapter.manga.value;
  final chapterId = chapter.id;
  if (manga == null || chapterId == null) {
    _yhReaderNotice(
      context,
      tr('Không mở được: chương/tập này không còn thuộc bộ nào trong thư viện.'),
    );
    return;
  }
  final sourceExist = sourceRepository.isNotEmptyActiveByItemTypeLangName(
    manga.itemType,
    manga.lang ?? '',
    manga.source ?? '',
  );
  if (!(sourceExist || (manga.isLocalArchive ?? false))) {
    _yhReaderNotice(
      context,
      tr(
        'Nguồn "{source}" ({lang}) chưa được cài hoặc đang tắt nên không mở được chương. Vào Duyệt › Tiện ích để cài/bật lại nguồn, hoặc chuyển bộ sang nguồn khác.',
        {'source': manga.source ?? '?', 'lang': manga.lang ?? '?'},
      ),
    );
    return;
  }
  if (!context.mounted) return;
  switch (manga.itemType) {
    case ItemType.manga:
      context.pushReplacement('/mangaReaderView', extra: chapterId);
      break;
    case ItemType.anime:
      context.pushReplacement('/animePlayerView', extra: chapterId);
      break;
    case ItemType.novel:
      context.pushReplacement('/novelReaderView', extra: chapterId);
      break;
  }
}
