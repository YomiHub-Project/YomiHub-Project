import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/material.dart';

/// Geometric solver for a pure-Flutter paper page curl over a rectangle of
/// [size].
///
/// The fold line `p · normal = threshold` sweeps smoothly across all 4 corners
/// as [progress] goes from `0.0` (flat front page) to `1.0` (fully turned,
/// revealing the next page underneath).
class PageCurlGeometry {
  final Size size;
  final double progress;
  final bool reverse;
  final double dragYFraction;

  late final Offset normal;
  late final double threshold;
  late final List<Offset> frontPolygon;
  late final List<Offset> awayPolygon;
  late final List<Offset> curledFlapPolygon;

  PageCurlGeometry({
    required this.size,
    required this.progress,
    required this.reverse,
    required this.dragYFraction,
  }) {
    final t = progress.clamp(0.0, 1.0);
    final double rawTilt;
    if (dragYFraction > 0.6) {
      rawTilt = 0.28 * (1.0 - t * 0.45);
    } else if (dragYFraction < 0.4) {
      rawTilt = -0.28 * (1.0 - t * 0.45);
    } else {
      rawTilt = 0.08 * (1.0 - t);
    }
    final nx = (reverse ? -1.0 : 1.0) * math.cos(rawTilt);
    final ny = math.sin(rawTilt);
    normal = Offset(nx, ny);

    final rectPoly = <Offset>[
      Offset.zero,
      Offset(size.width, 0),
      Offset(size.width, size.height),
      Offset(0, size.height),
    ];

    double minProj = double.infinity;
    double maxProj = double.negativeInfinity;
    for (final c in rectPoly) {
      final p = c.dx * normal.dx + c.dy * normal.dy;
      if (p < minProj) minProj = p;
      if (p > maxProj) maxProj = p;
    }

    threshold = maxProj + 2.0 - (maxProj - minProj + 4.0) * t;
    frontPolygon = _clipHalfPlane(
      rectPoly,
      normal,
      threshold,
      keepLessOrEqual: true,
    );
    awayPolygon = _clipHalfPlane(
      rectPoly,
      normal,
      threshold,
      keepLessOrEqual: false,
    );
    curledFlapPolygon = [
      for (final v in awayPolygon) _reflect(v, normal, threshold),
    ];
  }

  bool get hasFront => frontPolygon.length >= 3;
  bool get hasAway => awayPolygon.length >= 3;
  bool get hasFlap => curledFlapPolygon.length >= 3;

  Path buildFrontPath() {
    if (!hasFront) return Path();
    return Path()..addPolygon(frontPolygon, true);
  }

  Path buildAwayPath() {
    if (!hasAway) return Path();
    return Path()..addPolygon(awayPolygon, true);
  }

  Path buildFlapPath() {
    if (!hasFlap) return Path();
    return Path()..addPolygon(curledFlapPolygon, true);
  }

  static Offset _reflect(Offset p, Offset n, double c) {
    final dist = p.dx * n.dx + p.dy * n.dy - c;
    return Offset(p.dx - 2.0 * dist * n.dx, p.dy - 2.0 * dist * n.dy);
  }

  static List<Offset> _clipHalfPlane(
    List<Offset> poly,
    Offset n,
    double c, {
    required bool keepLessOrEqual,
  }) {
    if (poly.isEmpty) return const [];
    bool inside(Offset p) {
      final d = p.dx * n.dx + p.dy * n.dy - c;
      return keepLessOrEqual ? d <= 0.0 : d >= 0.0;
    }

    Offset intersect(Offset a, Offset b) {
      final da = a.dx * n.dx + a.dy * n.dy - c;
      final db = b.dx * n.dx + b.dy * n.dy - c;
      final denom = da - db;
      if (denom.abs() < 1e-6) return a;
      final u = (da / denom).clamp(0.0, 1.0);
      return Offset(a.dx + (b.dx - a.dx) * u, a.dy + (b.dy - a.dy) * u);
    }

    final out = <Offset>[];
    var prev = poly.last;
    var prevIn = inside(prev);
    for (final curr in poly) {
      final currIn = inside(curr);
      if (currIn) {
        if (!prevIn) out.add(intersect(prev, curr));
        out.add(curr);
      } else if (prevIn) {
        out.add(intersect(prev, curr));
      }
      prev = curr;
      prevIn = currIn;
    }
    return out;
  }
}

/// Clips the front (turning) page along the paper curl fold line.
class PageCurlClipper extends CustomClipper<Path> {
  final double progress;
  final bool reverse;
  final double dragYFraction;

  const PageCurlClipper({
    required this.progress,
    required this.reverse,
    required this.dragYFraction,
  });

  @override
  Path getClip(Size size) {
    if (progress <= 0.0005) {
      return Path()..addRect(Offset.zero & size);
    }
    if (progress >= 0.9995) {
      return Path();
    }
    final geo = PageCurlGeometry(
      size: size,
      progress: progress,
      reverse: reverse,
      dragYFraction: dragYFraction,
    );
    return geo.buildFrontPath();
  }

  @override
  bool shouldReclip(covariant PageCurlClipper oldClipper) {
    return oldClipper.progress != progress ||
        oldClipper.reverse != reverse ||
        oldClipper.dragYFraction != dragYFraction;
  }
}

/// Paints the cast shadow on the revealed underneath page along the fold edge.
class PageCurlUnderShadowPainter extends CustomPainter {
  final double progress;
  final bool reverse;
  final double dragYFraction;

  const PageCurlUnderShadowPainter({
    required this.progress,
    required this.reverse,
    required this.dragYFraction,
  });

  @override
  void paint(Canvas canvas, Size size) {
    if (progress <= 0.0005 || progress >= 0.9995 || size.isEmpty) return;
    final geo = PageCurlGeometry(
      size: size,
      progress: progress,
      reverse: reverse,
      dragYFraction: dragYFraction,
    );
    final strength = math.sin(progress * math.pi).clamp(0.0, 1.0);
    final shadowWidth = math.max(24.0, size.width * 0.12);
    final p0 = geo.normal * geo.threshold;
    final p1 = p0 + geo.normal * shadowWidth;

    final rect = Offset.zero & size;
    if (!geo.hasAway) return;
    final awayPath = geo.buildAwayPath();

    canvas.save();
    canvas.clipPath(awayPath);
    final paint = Paint()
      ..shader = ui.Gradient.linear(p0, p1, [
        Colors.black.withValues(alpha: 0.42 * strength),
        Colors.black.withValues(alpha: 0.14 * strength),
        Colors.transparent,
      ], const [0.0, 0.45, 1.0]);
    canvas.drawRect(rect, paint);
    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant PageCurlUnderShadowPainter oldDelegate) {
    return oldDelegate.progress != progress ||
        oldDelegate.reverse != reverse ||
        oldDelegate.dragYFraction != dragYFraction;
  }
}

/// Paints the curled back-side flap and its drop shadow over the front page.
class PageCurlFlapPainter extends CustomPainter {
  final double progress;
  final bool reverse;
  final double dragYFraction;
  final Color paperColor;

  const PageCurlFlapPainter({
    required this.progress,
    required this.reverse,
    required this.dragYFraction,
    required this.paperColor,
  });

  @override
  void paint(Canvas canvas, Size size) {
    if (progress <= 0.0005 || progress >= 0.9995 || size.isEmpty) return;
    final geo = PageCurlGeometry(
      size: size,
      progress: progress,
      reverse: reverse,
      dragYFraction: dragYFraction,
    );
    if (!geo.hasFlap) return;

    final flapAlpha = progress <= 0.82
        ? 1.0
        : (1.0 - (progress - 0.82) / 0.18).clamp(0.0, 1.0);
    if (flapAlpha <= 0.01) return;

    final flapPath = geo.buildFlapPath();
    final rect = Offset.zero & size;
    final p0 = geo.normal * geo.threshold;

    // 1. Subtle crease gradient on the front page right along the fold line.
    if (geo.hasFront) {
      final frontPath = geo.buildFrontPath();
      final creaseWidth = math.max(12.0, size.width * 0.045);
      canvas.save();
      canvas.clipPath(frontPath);
      final creasePaint = Paint()
        ..shader = ui.Gradient.linear(p0, p0 - geo.normal * creaseWidth, [
          Colors.black.withValues(alpha: 0.18 * flapAlpha),
          Colors.transparent,
        ]);
      canvas.drawRect(rect, creasePaint);
      canvas.restore();
    }

    // 2. Soft drop shadow cast by the curled flap onto the front page.
    canvas.save();
    canvas.clipRect(rect);
    final shadowShift = Offset(-geo.normal.dx * 5.0, -geo.normal.dy * 5.0 + 3.0);
    final dropPaint = Paint()
      ..color = Colors.black.withValues(alpha: 0.28 * flapAlpha)
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 10.0);
    canvas.drawPath(flapPath.shift(shadowShift), dropPaint);

    // 3. Curled paper back-side with cylindrical highlight & edge shade.
    final isDarkPaper = paperColor.computeLuminance() < 0.35;
    final baseBack = isDarkPaper
        ? Color.lerp(paperColor, Colors.white, 0.12)!
        : Color.lerp(paperColor, const Color(0xFFE9E2D4), 0.35)!;
    final highlightBack = isDarkPaper
        ? Color.lerp(baseBack, Colors.white, 0.16)!
        : Color.lerp(baseBack, Colors.white, 0.55)!;
    final edgeBack = isDarkPaper
        ? Color.lerp(baseBack, Colors.black, 0.25)!
        : Color.lerp(baseBack, Colors.black, 0.12)!;

    final flapExtent = math.max(36.0, size.width * 0.45 * progress);
    final flapPaint = Paint()
      ..shader = ui.Gradient.linear(
        p0,
        p0 - geo.normal * flapExtent,
        [
          edgeBack.withValues(alpha: flapAlpha),
          highlightBack.withValues(alpha: flapAlpha),
          baseBack.withValues(alpha: flapAlpha),
          edgeBack.withValues(alpha: flapAlpha),
        ],
        const [0.0, 0.14, 0.55, 1.0],
      );
    canvas.drawPath(flapPath, flapPaint);

    // 4. Crisp paper-edge hairline so the curl boundary reads on any theme.
    final borderPaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 0.75
      ..color = (isDarkPaper ? Colors.white : Colors.black).withValues(
        alpha: 0.22 * flapAlpha,
      );
    canvas.drawPath(flapPath, borderPaint);
    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant PageCurlFlapPainter oldDelegate) {
    return oldDelegate.progress != progress ||
        oldDelegate.reverse != reverse ||
        oldDelegate.dragYFraction != dragYFraction ||
        oldDelegate.paperColor != paperColor;
  }
}
