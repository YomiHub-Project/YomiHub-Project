import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mangayomi/modules/widgets/custom_extended_image_provider.dart';
import 'package:mangayomi/modules/widgets/progress_center.dart';
import 'package:mangayomi/utils/cached_network.dart';
import 'package:mangayomi/utils/constant.dart';
import 'package:marquee/marquee.dart';
import 'package:mangayomi/models/chapter.dart';
import 'package:mangayomi/models/manga.dart';
import 'package:mangayomi/models/settings.dart';
import 'package:mangayomi/providers/l10n_providers.dart';
import 'package:mangayomi/utils/date.dart';
import 'package:mangayomi/utils/log/logger.dart';
import 'package:mangayomi/utils/extensions/build_context_extensions.dart';
import 'package:mangayomi/utils/extensions/chapter_extensions.dart';
import 'package:mangayomi/utils/extensions/string_extensions.dart';
import 'package:mangayomi/modules/library/providers/library_filter_provider.dart';
import 'package:mangayomi/modules/manga/detail/providers/state_providers.dart';
import 'package:mangayomi/modules/manga/download/download_page_widget.dart';
import 'package:mangayomi/modules/manga/download/providers/download_gate.dart';
import 'package:mangayomi/modules/manga/download/providers/download_provider.dart';
import 'package:mangayomi/modules/more/settings/reader/providers/reader_state_provider.dart';
import 'package:mangayomi/repositories/chapter_repository.dart';
import 'package:mangayomi/repositories/download_repository.dart';
import 'package:photo_view/photo_view.dart';
import 'package:photo_view/photo_view_gallery.dart';
import 'package:mangayomi/utils/platform_utils.dart';
import 'package:mangayomi/yomihub/share/share_link.dart';

class ChapterListTileWidget extends ConsumerWidget {
  final Chapter chapter;
  final Manga manga;
  final List<Chapter> chapterList;
  final List<Chapter> allChapters;
  final bool sourceExist;
  final bool? isSelected;
  const ChapterListTileWidget({
    required this.chapterList,
    required this.chapter,
    required this.manga,
    required this.allChapters,
    required this.sourceExist,
    this.isSelected,
    super.key,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = l10nLocalizations(context)!;
    final isLongPressed = ref.watch(isLongPressedStateProvider);
    final swipeStartAction = ref.watch(chapterSwipeStartActionStateProvider);
    final swipeEndAction = ref.watch(chapterSwipeEndActionStateProvider);

    DismissDirection dismissDirection;
    if (isLongPressed) {
      dismissDirection = DismissDirection.none;
    } else if (swipeStartAction == ChapterSwipeAction.disabled &&
        swipeEndAction == ChapterSwipeAction.disabled) {
      dismissDirection = DismissDirection.none;
    } else if (swipeStartAction == ChapterSwipeAction.disabled) {
      dismissDirection = DismissDirection.endToStart;
    } else if (swipeEndAction == ChapterSwipeAction.disabled) {
      dismissDirection = DismissDirection.startToEnd;
    } else {
      dismissDirection = DismissDirection.horizontal;
    }

    final isSwipeDownload = !isLongPressed &&
        (swipeStartAction == ChapterSwipeAction.download ||
            swipeEndAction == ChapterSwipeAction.download);
    final isDownloadedForSwipe = isSwipeDownload
        ? ref.watch(
            downloadedChapterIdsProvider.select(
              (a) => a.asData?.value.contains(chapter.id) ?? false,
            ),
          )
        : false;
    final selected = isSelected ?? chapterList.contains(chapter);

    StateSetter? redraw;
    return Dismissible(
      key: ValueKey('chapter_swipe_${chapter.id}'),
      direction: dismissDirection,
      confirmDismiss: (direction) async {
        final action = direction == DismissDirection.startToEnd
            ? swipeStartAction
            : swipeEndAction;
        // Read and bookmark change the chapter before it is saved: the row
        // shows it now and snaps back without waiting for the save.
        unawaited(
          _performSwipeAction(action, context, ref).catchError((Object e) {
            AppLogger.log(
              '[Chương] Không thực hiện được thao tác vuốt: $e',
              logLevel: LogLevel.error,
            );
          }),
        );
        redraw?.call(() {});
        return false; // Don't dismiss, snap back
      },
      background: dismissDirection == DismissDirection.none ||
              swipeStartAction == ChapterSwipeAction.disabled
          ? const SizedBox.shrink()
          : _buildSwipeBackground(
              swipeStartAction,
              context,
              Alignment.centerLeft,
              isDownloadedForSwipe,
            ),
      secondaryBackground: dismissDirection == DismissDirection.none ||
              swipeEndAction == ChapterSwipeAction.disabled
          ? const SizedBox.shrink()
          : _buildSwipeBackground(
              swipeEndAction,
              context,
              Alignment.centerRight,
              isDownloadedForSwipe,
            ),
      child: StatefulBuilder(
        builder: (context, setRow) {
          redraw = setRow;
          return Material(
        color: selected
            ? context.primaryColor.withValues(alpha: 0.4)
            : (chapter.isFiller ?? false)
            ? context.primaryColor.withValues(alpha: 0.15)
            : Colors.transparent,
        child: InkWell(
          onTap: () async => _handleInteraction(ref, context),
          onLongPress: () => _handleInteraction(ref),
          onSecondaryTap: () => _handleInteraction(ref),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 12),
            child: Row(
              children: [
                Container(
                  width: 2,
                  height: 40,
                  decoration: BoxDecoration(
                    color: chapter.isRead!
                        ? Colors.grey.withValues(alpha: 0.3)
                        : context.primaryColor,
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
                const SizedBox(width: 13),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          if (chapter.thumbnailUrl != null)
                            _thumbnailPreview(context, chapter.thumbnailUrl),
                          if (chapter.isBookmarked!)
                            Padding(
                              padding: const EdgeInsets.only(right: 4),
                              child: Icon(
                                Icons.bookmark,
                                size: 16,
                                color: context.primaryColor,
                              ),
                            ),
                          chapter.description != null
                              ? Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      _buildTitle(chapter.name!, context),
                                      Text(
                                        chapter.description!,
                                        style: TextStyle(
                                          fontSize: 11,
                                          color: chapter.isRead!
                                              ? context.isLight
                                                    ? Colors.black.withValues(
                                                        alpha: 0.4,
                                                      )
                                                    : Colors.white.withValues(
                                                        alpha: 0.3,
                                                      )
                                              : context.secondaryColor,
                                        ),
                                        overflow: TextOverflow.ellipsis,
                                      ),
                                    ],
                                  ),
                                )
                              : Expanded(
                                  child: _buildTitle(chapter.name!, context),
                                ),
                        ],
                      ),
                      const SizedBox(height: 3),
                      DefaultTextStyle(
                        style: TextStyle(
                          fontSize: 11,
                          color: chapter.isRead!
                              ? context.isLight
                                    ? Colors.black.withValues(alpha: 0.4)
                                    : Colors.white.withValues(alpha: 0.3)
                              : context.secondaryColor,
                        ),
                        child: Row(
                          children: [
                            if (chapter.isFiller ?? false)
                              Row(
                                children: [
                                  Icon(
                                    Icons.label,
                                    size: 16,
                                    color: context.primaryColor,
                                  ),
                                  Text(
                                    " Filler ",
                                    style: TextStyle(
                                      fontSize: 11,
                                      color: context.primaryColor,
                                    ),
                                  ),
                                ],
                              ),
                            if ((manga.isLocalArchive ?? false) == false)
                              Text(
                                chapter.dateUpload == null ||
                                        chapter.dateUpload!.isEmpty
                                    ? ""
                                    : dateFormat(
                                        chapter.dateUpload!,
                                        ref: ref,
                                        context: context,
                                      ),
                              ),
                            if (!chapter.isRead!)
                              if (chapter.lastPageRead!.isNotEmpty &&
                                  chapter.lastPageRead != "1")
                                Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    const Text(' • '),
                                    Text(
                                      manga.itemType == ItemType.anime
                                          ? l10n.episode_progress(
                                              Duration(
                                                milliseconds: int.parse(
                                                  chapter.lastPageRead!,
                                                ),
                                              ).toString().substringBefore("."),
                                            )
                                          : l10n.page(
                                              manga.itemType == ItemType.manga
                                                  ? chapter.lastPageRead!
                                                  : "${((double.tryParse(chapter.lastPageRead!) ?? 0) * 100).toStringAsFixed(0)} %",
                                            ),
                                    ),
                                  ],
                                ),
                            if (chapter.scanlator?.isNotEmpty ?? false)
                              Flexible(
                                child: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    const Text(' • '),
                                    Flexible(
                                      child: Text(
                                        chapter.scanlator!,
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            if (chapter.downloadSize != null)
                              Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  const Text(' • '),
                                  Text(chapter.downloadSize!),
                                ],
                              ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                // YomiHub 0.2.0: share button for every chapter / episode
                if (!isTv &&
                    !isLongPressed &&
                    (chapter.url ?? '').isNotEmpty &&
                    !(manga.isLocalArchive ?? false))
                  YomiShareButton(
                    title: '${manga.name ?? ''} – ${chapter.name ?? ''}',
                    url: () => YomiShareLink.webUrl(
                      YomiShareLink.sourceOf(manga.lang, manga.source, manga.sourceId),
                      chapter.url,
                    ),
                  ),
                if (!isTv &&
                    sourceExist &&
                    !(manga.isLocalArchive ?? false)) ...[
                  const SizedBox(width: 4),
                  ChapterPageDownload(chapter: chapter),
                ],
              ],
            ),
          ),
        ),
      );
        },
      ),
    );
  }

  void _handleInteraction(WidgetRef ref, [BuildContext? context]) {
    final isLongPressed = ref.read(isLongPressedStateProvider);
    if (isLongPressed) {
      // Shift-click range selection on desktop
      if (HardwareKeyboard.instance.isShiftPressed) {
        ref
            .read(chaptersListStateProvider.notifier)
            .selectRange(chapter, allChapters);
      } else {
        ref.read(chaptersListStateProvider.notifier).update(chapter);
      }
    } else {
      if (context != null) {
        chapter.pushToReaderView(context, ignoreIsRead: true);
      } else {
        ref.read(chaptersListStateProvider.notifier).update(chapter);
        ref.read(isLongPressedStateProvider.notifier).update(!isLongPressed);
      }
    }
  }

  Widget _buildTitle(String text, BuildContext context) {
    final titleColor = chapter.isRead!
        ? context.isLight
              ? Colors.black.withValues(alpha: 0.4)
              : Colors.white.withValues(alpha: 0.3)
        : null;
    return _OverflowMarqueeText(
      text: text,
      style: TextStyle(fontSize: 13, color: titleColor),
    );
  }

  Widget _thumbnailPreview(BuildContext context, String? imageUrl) {
    final imageProvider = CustomExtendedNetworkImageProvider(
      toImgUrl(imageUrl ?? ""),
    );
    // Decode the 50x65 preview at thumbnail resolution; the full-resolution
    // provider is only handed to the zoom dialog.
    final thumbnailProvider = coverProvider(toImgUrl(imageUrl ?? ""));
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 8),
      child: GestureDetector(
        onTap: () {
          _openImage(context, imageProvider);
        },
        child: SizedBox(
          width: 50,
          height: 65,
          child: Container(
            decoration: BoxDecoration(
              borderRadius: const BorderRadius.all(Radius.circular(5)),
              image: DecorationImage(
                image: thumbnailProvider,
                fit: BoxFit.cover,
              ),
            ),
          ),
        ),
      ),
    );
  }

  Future<void> _performSwipeAction(
    ChapterSwipeAction action,
    BuildContext context,
    WidgetRef ref,
  ) async {
    switch (action) {
      case ChapterSwipeAction.toggleBookmark:
        final chap = chapter;
        chap.isBookmarked = !chap.isBookmarked!;
        await chapterRepository.save(chap);
        break;
      case ChapterSwipeAction.toggleRead:
        final chap = chapter;
        chap.isRead = !chap.isRead!;
        if (!chap.isRead!) {
          chap.lastPageRead = "1";
        }
        await chapterRepository.save(chap);
        break;
      case ChapterSwipeAction.download:
        final download = downloadRepository.getByChapterId(chapter.id);
        if (download != null && download.isDownload == true) {
          await chapter.deleteDownloadedFiles();
        } else {
          if (!isDownloadScheduled(chapter.id)) {
            await downloadRepository.enqueue(chapter);
            if (ref.context.mounted) {
              ref.invalidate(downloadChapterProvider(chapter: chapter));
              ref.read(downloadChapterProvider(chapter: chapter));
            }
          }
        }
        break;
      case ChapterSwipeAction.disabled:
        break;
    }
  }

  Widget _buildSwipeBackground(
    ChapterSwipeAction action,
    BuildContext context,
    Alignment alignment,
    bool isDownloaded,
  ) {
    if (action == ChapterSwipeAction.disabled) {
      return const SizedBox.shrink();
    }
    Color color;
    IconData icon;
    switch (action) {
      case ChapterSwipeAction.toggleBookmark:
        color = context.primaryColor;
        icon = chapter.isBookmarked!
            ? Icons.bookmark_remove
            : Icons.bookmark_add;
        break;
      case ChapterSwipeAction.toggleRead:
        color = chapter.isRead! ? Colors.grey : Colors.green;
        icon = chapter.isRead! ? Icons.remove_done_sharp : Icons.done_all;
        break;
      case ChapterSwipeAction.download:
        color = isDownloaded ? Colors.red : context.primaryColor;
        icon = isDownloaded ? Icons.delete_outline : Icons.download;
        break;
      case ChapterSwipeAction.disabled:
        return const SizedBox.shrink();
    }

    return Container(
      color: color,
      alignment: alignment,
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Icon(icon, color: Colors.white),
    );
  }

  void _openImage(BuildContext context, ImageProvider imageProvider) {
    showDialog(
      context: context,
      builder: (context) {
        return Scaffold(
          backgroundColor: Colors.transparent,
          body: Stack(
            children: [
              GestureDetector(
                onTap: () => Navigator.pop(context),
                child: PhotoViewGallery.builder(
                  backgroundDecoration: const BoxDecoration(
                    color: Colors.transparent,
                  ),
                  itemCount: 1,
                  builder: (context, index) {
                    return PhotoViewGalleryPageOptions(
                      imageProvider: imageProvider,
                      minScale: PhotoViewComputedScale.contained,
                      maxScale: 2.0,
                    );
                  },
                  loadingBuilder: (context, event) {
                    return const ProgressCenter();
                  },
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

class _OverflowMarqueeText extends StatefulWidget {
  final String text;
  final TextStyle style;

  const _OverflowMarqueeText({
    required this.text,
    required this.style,
  });

  @override
  State<_OverflowMarqueeText> createState() => _OverflowMarqueeTextState();
}

class _OverflowMarqueeTextState extends State<_OverflowMarqueeText> {
  String? _measuredText;
  int? _measuredWidthKey;
  double? _measuredFontSize;
  bool _isOverflowing = false;

  bool _checkOverflow(double availableWidth) {
    final widthKey = (availableWidth * 2).round();
    final fontSize = widget.style.fontSize;
    if (_measuredText == widget.text &&
        _measuredWidthKey == widthKey &&
        _measuredFontSize == fontSize) {
      return _isOverflowing;
    }
    final textPainter = TextPainter(
      text: TextSpan(text: widget.text, style: widget.style),
      maxLines: 1,
      textDirection: TextDirection.ltr,
    )..layout(maxWidth: availableWidth);
    final overflowing = textPainter.didExceedMaxLines;
    textPainter.dispose();
    _measuredText = widget.text;
    _measuredWidthKey = widthKey;
    _measuredFontSize = fontSize;
    _isOverflowing = overflowing;
    return overflowing;
  }

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final double availableWidth = constraints.maxWidth;
        if (availableWidth <= 0) return const SizedBox.shrink();
        if (_checkOverflow(availableWidth) && availableWidth > 50) {
          return SizedBox(
            height: 20,
            child: Marquee(
              text: widget.text,
              style: widget.style,
              blankSpace: 40.0,
              velocity: 30.0,
              pauseAfterRound: const Duration(seconds: 1),
              startPadding: 10.0,
            ),
          );
        }
        return Text(
          widget.text,
          style: widget.style,
          overflow: TextOverflow.ellipsis,
        );
      },
    );
  }
}
