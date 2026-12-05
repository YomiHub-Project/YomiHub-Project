import 'package:flutter/material.dart';
import 'package:mangayomi/yomihub/i18n/yomi_tr.dart';
import 'package:mangayomi/yomihub/prefs/yomi_prefs.dart';

/// Page-turning animation modes for horizontal paged manga and paged novel
/// reading. Vertical / webtoon / continuous scroll modes do not use this.
enum PageFlipEffect {
  none('none'),
  slide('slide'),
  book3d('book3d'),
  curl('curl');

  final String key;
  const PageFlipEffect(this.key);

  static PageFlipEffect fromKey(String? raw) {
    for (final v in values) {
      if (v.key == raw) return v;
    }
    return PageFlipEffect.slide;
  }

  String get label => switch (this) {
    PageFlipEffect.none => tr('Không'),
    PageFlipEffect.slide => tr('Trượt'),
    PageFlipEffect.book3d => tr('Lật sách 3D'),
    PageFlipEffect.curl => tr('Cuộn góc trang'),
  };

  String get description => switch (this) {
    PageFlipEffect.none => tr('Chuyển trang tức thì không hiệu ứng'),
    PageFlipEffect.slide => tr('Trượt trang ngang mặc định'),
    PageFlipEffect.book3d => tr('Xoay trang quanh trục gáy sách kèm bóng đổ 3D'),
    PageFlipEffect.curl => tr('Uốn cong và cuộn góc trang giấy kèm bóng mép'),
  };

  IconData get icon => switch (this) {
    PageFlipEffect.none => Icons.flash_on_outlined,
    PageFlipEffect.slide => Icons.swipe_outlined,
    PageFlipEffect.book3d => Icons.menu_book_outlined,
    PageFlipEffect.curl => Icons.auto_stories_outlined,
  };
}

/// Shared helpers for reading/saving the page-flip preference and driving a
/// [PageController] consistently with the selected [PageFlipEffect].
class PageFlipHelper {
  PageFlipHelper._();

  static const Duration animatedFlipDuration = Duration(milliseconds: 380);
  static const Curve animatedFlipCurve = Curves.easeInOutCubic;

  static PageFlipEffect get mangaEffect =>
      PageFlipEffect.fromKey(YomiPrefs.mangaPageFlipEffect);

  static PageFlipEffect get novelEffect =>
      PageFlipEffect.fromKey(YomiPrefs.novelPageFlipEffect);

  static PageFlipEffect effectFor({required bool isNovel}) =>
      isNovel ? novelEffect : mangaEffect;

  static Future<void> setEffect(
    PageFlipEffect effect, {
    required bool isNovel,
  }) {
    return YomiPrefs.set(
      isNovel ? YomiPrefs.novelPageFlipKey : YomiPrefs.mangaPageFlipKey,
      effect.key,
    );
  }

  /// Navigates [controller] to [pageIndex] honoring [effect].
  static void animateOrJumpToPage(
    PageController controller,
    int pageIndex, {
    required PageFlipEffect effect,
    bool animateSlide = true,
    Duration slideDuration = const Duration(milliseconds: 250),
    Curve slideCurve = Curves.easeOut,
  }) {
    if (!controller.hasClients) return;
    switch (effect) {
      case PageFlipEffect.none:
        controller.jumpToPage(pageIndex);
      case PageFlipEffect.book3d:
      case PageFlipEffect.curl:
        controller.animateToPage(
          pageIndex,
          duration: animatedFlipDuration,
          curve: animatedFlipCurve,
        );
      case PageFlipEffect.slide:
        if (animateSlide) {
          controller.animateToPage(
            pageIndex,
            duration: slideDuration,
            curve: slideCurve,
          );
        } else {
          controller.jumpToPage(pageIndex);
        }
    }
  }

  /// Steps one page [forward] or backward honoring [effect].
  static void turnPage(
    PageController controller, {
    required bool forward,
    required PageFlipEffect effect,
    bool animateSlide = true,
    Duration slideDuration = const Duration(milliseconds: 250),
    Curve slideCurve = Curves.easeOut,
  }) {
    if (!controller.hasClients) return;
    if (effect == PageFlipEffect.none ||
        (effect == PageFlipEffect.slide && !animateSlide)) {
      final pos = controller.position;
      final cur = controller.page?.round() ?? controller.initialPage;
      final maxIdx = pos.hasViewportDimension && pos.viewportDimension > 0
          ? (pos.maxScrollExtent / pos.viewportDimension).round()
          : cur;
      final target = (forward ? cur + 1 : cur - 1).clamp(
        0,
        maxIdx < 0 ? 0 : maxIdx,
      );
      if (target != cur) {
        controller.jumpToPage(target);
      }
      return;
    }

    final Duration duration;
    final Curve curve;
    if (effect == PageFlipEffect.book3d || effect == PageFlipEffect.curl) {
      duration = animatedFlipDuration;
      curve = animatedFlipCurve;
    } else {
      duration = slideDuration;
      curve = slideCurve;
    }
    if (forward) {
      controller.nextPage(duration: duration, curve: curve);
    } else {
      controller.previousPage(duration: duration, curve: curve);
    }
  }
}
