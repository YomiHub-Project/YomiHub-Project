import 'dart:math' as math;

import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:mangayomi/yomihub/reader/page_flip/page_curl_painter.dart';
import 'package:mangayomi/yomihub/reader/page_flip/page_flip_effect.dart';

/// Pure-Flutter paged viewport supporting 4 horizontal page-flip effects
/// ([PageFlipEffect.none], [PageFlipEffect.slide], [PageFlipEffect.book3d],
/// [PageFlipEffect.curl]) driven by an existing [PageController].
///
/// Non-horizontal scroll directions always fall back to standard
/// [PageView.builder] so vertical / webtoon modes are never affected.
class YomiPageFlipView extends StatefulWidget {
  final PageFlipEffect effect;
  final PageController controller;
  final int itemCount;
  final IndexedWidgetBuilder itemBuilder;
  final ValueChanged<int>? onPageChanged;
  final Axis scrollDirection;
  final bool reverse;
  final ScrollPhysics? physics;
  final Color? paperColor;

  const YomiPageFlipView({
    super.key,
    required this.effect,
    required this.controller,
    required this.itemCount,
    required this.itemBuilder,
    this.onPageChanged,
    this.scrollDirection = Axis.horizontal,
    this.reverse = false,
    this.physics,
    this.paperColor,
  });

  @override
  State<YomiPageFlipView> createState() => _YomiPageFlipViewState();
}

class _YomiPageFlipViewState extends State<YomiPageFlipView> {
  Drag? _activeDrag;
  double _noneDragDelta = 0.0;
  double _dragYFraction = 0.8;

  bool get _canUserScroll =>
      widget.itemCount > 1 && widget.physics is! NeverScrollableScrollPhysics;

  void _disposeDrag() {
    _activeDrag = null;
  }

  @override
  void didUpdateWidget(covariant YomiPageFlipView oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (!_canUserScroll ||
        widget.effect != oldWidget.effect ||
        widget.controller != oldWidget.controller) {
      _activeDrag?.cancel();
      _activeDrag = null;
    }
  }

  @override
  void dispose() {
    _activeDrag?.cancel();
    _activeDrag = null;
    super.dispose();
  }

  void _handleNoneDragStart(DragStartDetails details) {
    _noneDragDelta = 0.0;
  }

  void _handleNoneDragUpdate(DragUpdateDetails details) {
    _noneDragDelta += details.delta.dx;
  }

  void _handleNoneDragEnd(DragEndDetails details) {
    if (!widget.controller.hasClients || widget.itemCount <= 1) return;
    final vx = details.primaryVelocity ?? 0.0;
    int step = 0;
    if (_noneDragDelta < -32.0 || vx < -250.0) {
      step = widget.reverse ? -1 : 1;
    } else if (_noneDragDelta > 32.0 || vx > 250.0) {
      step = widget.reverse ? 1 : -1;
    }
    if (step == 0) return;

    final cur =
        widget.controller.page?.round() ?? widget.controller.initialPage;
    final target = (cur + step).clamp(0, widget.itemCount - 1);
    if (target != cur) {
      widget.controller.jumpToPage(target);
    }
  }

  void _handleStageDragStart(DragStartDetails details, double viewportHeight) {
    if (!_canUserScroll ||
        !widget.controller.hasClients ||
        widget.controller.positions.length != 1 ||
        !widget.controller.position.haveDimensions) {
      return;
    }
    if (viewportHeight > 0) {
      setState(() {
        _dragYFraction = (details.localPosition.dy / viewportHeight).clamp(
          0.1,
          0.9,
        );
      });
    }
    _activeDrag?.cancel();
    _activeDrag = widget.controller.position.drag(details, _disposeDrag);
  }

  void _handleStageDragUpdate(DragUpdateDetails details) {
    _activeDrag?.update(details);
  }

  void _handleStageDragEnd(DragEndDetails details) {
    _activeDrag?.end(details);
    _activeDrag = null;
  }

  void _handleStageDragCancel() {
    _activeDrag?.cancel();
    _activeDrag = null;
  }

  double _readCurrentPage() {
    if (widget.itemCount <= 0) return 0.0;
    if (widget.controller.hasClients &&
        widget.controller.positions.length == 1 &&
        widget.controller.position.haveDimensions) {
      final p =
          widget.controller.page ?? widget.controller.initialPage.toDouble();
      return p.clamp(0.0, (widget.itemCount - 1).toDouble());
    }
    return widget.controller.initialPage.toDouble().clamp(
      0.0,
      (widget.itemCount - 1).toDouble(),
    );
  }

  @override
  Widget build(BuildContext context) {
    // Only horizontal paged reading uses custom flip transitions.
    if (widget.scrollDirection != Axis.horizontal ||
        widget.effect == PageFlipEffect.slide) {
      return PageView.builder(
        controller: widget.controller,
        scrollDirection: widget.scrollDirection,
        reverse: widget.reverse,
        physics: widget.physics,
        itemCount: widget.itemCount,
        onPageChanged: widget.onPageChanged,
        itemBuilder: widget.itemBuilder,
      );
    }

    if (widget.effect == PageFlipEffect.none) {
      return GestureDetector(
        behavior: HitTestBehavior.translucent,
        onHorizontalDragStart: _canUserScroll ? _handleNoneDragStart : null,
        onHorizontalDragUpdate: _canUserScroll ? _handleNoneDragUpdate : null,
        onHorizontalDragEnd: _canUserScroll ? _handleNoneDragEnd : null,
        child: PageView.builder(
          controller: widget.controller,
          scrollDirection: Axis.horizontal,
          reverse: widget.reverse,
          physics: const NeverScrollableScrollPhysics(),
          itemCount: widget.itemCount,
          onPageChanged: widget.onPageChanged,
          itemBuilder: widget.itemBuilder,
        ),
      );
    }

    final Color effectivePaper =
        widget.paperColor ?? Theme.of(context).scaffoldBackgroundColor;

    return LayoutBuilder(
      builder: (context, constraints) {
        final width = constraints.maxWidth;
        final height = constraints.maxHeight;

        return Stack(
          fit: StackFit.expand,
          children: [
            // Hidden PageView owns the PageController's ScrollPosition,
            // PageScrollPhysics, viewport metrics, and onPageChanged callback.
            Positioned.fill(
              child: IgnorePointer(
                child: Opacity(
                  opacity: 0.0,
                  child: PageView.builder(
                    controller: widget.controller,
                    scrollDirection: Axis.horizontal,
                    reverse: widget.reverse,
                    physics: widget.physics,
                    itemCount: widget.itemCount,
                    onPageChanged: widget.onPageChanged,
                    itemBuilder: (_, _) => const SizedBox.expand(),
                  ),
                ),
              ),
            ),
            if (widget.itemCount > 0)
              Positioned.fill(
                child: GestureDetector(
                  behavior: HitTestBehavior.translucent,
                  onHorizontalDragStart: _canUserScroll
                      ? (d) => _handleStageDragStart(d, height)
                      : null,
                  onHorizontalDragUpdate: _canUserScroll
                      ? _handleStageDragUpdate
                      : null,
                  onHorizontalDragEnd: _canUserScroll
                      ? _handleStageDragEnd
                      : null,
                  onHorizontalDragCancel: _canUserScroll
                      ? _handleStageDragCancel
                      : null,
                  child: AnimatedBuilder(
                    animation: widget.controller,
                    builder: (context, _) {
                      final page = _readCurrentPage();
                      final int floorIdx = page.floor().clamp(
                        0,
                        widget.itemCount - 1,
                      );
                      final int ceilIdx = page.ceil().clamp(
                        0,
                        widget.itemCount - 1,
                      );
                      final double t = (page - floorIdx).clamp(0.0, 1.0);
                      final bool active =
                          floorIdx != ceilIdx && t > 0.0005 && t < 0.9995;
                      final int settledIdx = t >= 0.9995 ? ceilIdx : floorIdx;

                      if (!active) {
                        return Stack(
                          fit: StackFit.expand,
                          children: [
                            _buildStagePage(
                              context,
                              index: settledIdx,
                              progress: 0.0,
                              isUnder: false,
                              width: width,
                              paperColor: effectivePaper,
                            ),
                          ],
                        );
                      }

                      return Stack(
                        fit: StackFit.expand,
                        children: [
                          _buildStagePage(
                            context,
                            index: ceilIdx,
                            progress: t,
                            isUnder: true,
                            width: width,
                            paperColor: effectivePaper,
                          ),
                          _buildStagePage(
                            context,
                            index: floorIdx,
                            progress: t,
                            isUnder: false,
                            width: width,
                            paperColor: effectivePaper,
                          ),
                          if (widget.effect == PageFlipEffect.curl)
                            Positioned.fill(
                              child: IgnorePointer(
                                child: CustomPaint(
                                  painter: PageCurlFlapPainter(
                                    progress: t,
                                    reverse: widget.reverse,
                                    dragYFraction: _dragYFraction,
                                    paperColor: effectivePaper,
                                  ),
                                ),
                              ),
                            ),
                        ],
                      );
                    },
                  ),
                ),
              ),
          ],
        );
      },
    );
  }

  Widget _buildStagePage(
    BuildContext context, {
    required int index,
    required double progress,
    required bool isUnder,
    required double width,
    required Color paperColor,
  }) {
    final Widget pageContent = ColoredBox(
      color: paperColor,
      child: SizedBox.expand(child: widget.itemBuilder(context, index)),
    );

    if (widget.effect == PageFlipEffect.book3d) {
      final bool isTurningTop = !isUnder && progress > 0.0;
      final bool isRevealingUnder = isUnder && progress > 0.0;
      final double perspective = 0.45 / math.max(width, 320.0);
      final double angle = isTurningTop
          ? (widget.reverse ? -1.0 : 1.0) * progress * (math.pi * 0.5)
          : 0.0;
      final Matrix4 matrix = Matrix4.identity()
        ..setEntry(3, 2, perspective)
        ..rotateY(angle);

      return Positioned.fill(
        key: ValueKey<int>(index),
        child: IgnorePointer(
          ignoring: isUnder,
          child: Transform(
            alignment: widget.reverse
                ? Alignment.centerRight
                : Alignment.centerLeft,
            transform: matrix,
            child: Stack(
              fit: StackFit.expand,
              children: [
                pageContent,
                if (isTurningTop)
                  Positioned.fill(
                    child: IgnorePointer(
                      child: DecoratedBox(
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            begin: widget.reverse
                                ? Alignment.centerRight
                                : Alignment.centerLeft,
                            end: widget.reverse
                                ? Alignment.centerLeft
                                : Alignment.centerRight,
                            colors: [
                              Colors.black.withValues(
                                alpha: 0.08 * math.sin(progress * math.pi * 0.5),
                              ),
                              Colors.black.withValues(
                                alpha: 0.28 * math.sin(progress * math.pi * 0.5),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                if (isRevealingUnder)
                  Positioned.fill(
                    child: IgnorePointer(
                      child: DecoratedBox(
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            begin: widget.reverse
                                ? Alignment.centerRight
                                : Alignment.centerLeft,
                            end: widget.reverse
                                ? Alignment.centerLeft
                                : Alignment.centerRight,
                            colors: [
                              Colors.black.withValues(
                                alpha: 0.52 * (1.0 - progress),
                              ),
                              Colors.black.withValues(
                                alpha: 0.26 * (1.0 - progress),
                              ),
                              Colors.black.withValues(
                                alpha: 0.12 * (1.0 - progress),
                              ),
                            ],
                            stops: const [0.0, 0.22, 1.0],
                          ),
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ),
      );
    }

    // PageFlipEffect.curl: maintain uniform widget tree depth across states
    // so child controllers and image decoding states never reset mid-turn.
    return Positioned.fill(
      key: ValueKey<int>(index),
      child: IgnorePointer(
        ignoring: isUnder,
        child: ClipPath(
          clipper: (!isUnder && progress > 0.0)
              ? PageCurlClipper(
                  progress: progress,
                  reverse: widget.reverse,
                  dragYFraction: _dragYFraction,
                )
              : null,
          child: Stack(
            fit: StackFit.expand,
            children: [
              pageContent,
              if (isUnder && progress > 0.0)
                Positioned.fill(
                  child: IgnorePointer(
                    child: CustomPaint(
                      painter: PageCurlUnderShadowPainter(
                        progress: progress,
                        reverse: widget.reverse,
                        dragYFraction: _dragYFraction,
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
