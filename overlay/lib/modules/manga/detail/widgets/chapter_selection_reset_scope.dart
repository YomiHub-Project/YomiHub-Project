import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mangayomi/modules/manga/detail/providers/state_providers.dart';

/// Ends the chapter selection when the page goes, so the top and bottom bars
/// don't bleed into the library screen.
///
/// A page the router removes, as searching a genre in the library does, pops
/// while the navigator builds, when a provider can't change: the reset waits
/// until that build is over, by when this page's own ref may be gone.
///
/// It also ends a selection left open on the page below when a second detail
/// page opens over it: both share one selection, so the new page's buttons
/// would act on the other title's chapters.
class ChapterSelectionResetScope extends StatefulWidget {
  const ChapterSelectionResetScope({super.key, required this.child});

  final Widget child;

  @override
  State<ChapterSelectionResetScope> createState() =>
      _ChapterSelectionResetScopeState();
}

class _ChapterSelectionResetScopeState
    extends State<ChapterSelectionResetScope> {
  void _reset() {
    final container = ProviderScope.containerOf(context, listen: false);
    Future(() {
      try {
        container.read(isLongPressedStateProvider.notifier).update(false);
        container.read(chaptersListStateProvider.notifier).clear();
      } catch (_) {
        // The provider container was already disposed (e.g. app closed).
      }
    });
  }

  @override
  void initState() {
    super.initState();
    _reset();
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      onPopInvokedWithResult: (didPop, result) {
        if (didPop) _reset();
      },
      child: widget.child,
    );
  }
}
