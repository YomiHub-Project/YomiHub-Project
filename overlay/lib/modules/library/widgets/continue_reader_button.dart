import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mangayomi/models/manga.dart';
import 'package:mangayomi/models/settings.dart';
import 'package:mangayomi/repositories/history_repository.dart';
import 'package:mangayomi/modules/more/providers/incognito_mode_state_provider.dart';
import 'package:mangayomi/utils/extensions/build_context_extensions.dart';
import 'package:mangayomi/utils/extensions/chapter_extensions.dart';
import 'package:mangayomi/utils/extensions/manga_extensions.dart';
import 'package:mangayomi/yomihub/library/library_badge_stats.dart';

class ContinueReaderButton extends ConsumerWidget {
  final Manga entry;

  final Settings settings;

  const ContinueReaderButton({
    super.key,
    required this.entry,
    required this.settings,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // Nothing left to read: no button. Same background count as the unread
    // badge, so the two agree; while it is still counting the button stays.
    final caughtUp = ref.watch(
      libraryBadgeStatsProvider.select((sa) {
        final st = sa.asData?.value;
        final id = entry.id;
        if (id == null || st == null || !st.covers(id)) return false;
        // With a scanlator filter the count loads chapters on the UI thread:
        // not worth it for a button.
        final filtered =
            settings.filterScanlatorList?.any(
              (e) => e.mangaId == id && (e.scanlators?.isNotEmpty ?? false),
            ) ??
            false;
        if (filtered) return false;
        return libraryUnreadCount(entry, settings, st) == 0;
      }),
    );
    if (caughtUp) return const SizedBox.shrink();
    // The button looks the same regardless of history, so the last-read
    // chapter is resolved on tap — a live watch per grid cell made scrolling
    // large libraries churn dozens of query subscriptions.
    return GestureDetector(
      onTap: () {
        if (entry.id == null) return;
        final incognitoMode = ref.read(incognitoModeStateProvider);
        final history = incognitoMode
            ? null
            : historyRepository.findByMangaId(entry.id!);
        if (history != null && !history.chapter.isLoaded) {
          history.chapter.loadSync();
        }
        final lastReadChapter = history?.chapter.value;
        if (lastReadChapter != null && !(lastReadChapter.isRead ?? false)) {
          lastReadChapter.pushToReaderView(context);
          return;
        }
        // Finished that one, or no history: the first unread chapter, not the
        // last page of a read one nor the newest chapter of the list.
        final ordered = entry.getChapterListForReading();
        final next =
            ordered.where((c) => !(c.isRead ?? false)).firstOrNull ??
            lastReadChapter ??
            ordered.firstOrNull ??
            entry.chapters.firstOrNull;
        next?.pushToReaderView(context);
      },
      child: Container(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(5),
          color: context.primaryColor.withValues(alpha: 0.9),
        ),
        child: const Padding(
          padding: EdgeInsets.all(7),
          child: Icon(Icons.play_arrow, size: 19, color: Colors.white),
        ),
      ),
    );
  }
}
