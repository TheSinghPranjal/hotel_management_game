import 'dart:math' as math;
import 'dart:ui';

import 'palette.dart';

/// Deterministic noise in [-1, 1] so wobbly lines are stable between frames.
double noise(int seed, int i) {
  var x = (seed * 374761393 + i * 668265263) & 0x7fffffff;
  x = (x ^ (x >> 13)) * 1274126177 & 0x7fffffff;
  x = x ^ (x >> 16);
  return (x % 20000) / 10000.0 - 1.0;
}

/// The shared hand-drawn toolkit: wobbly shapes, watercolour washes and
/// coloured-pencil outlines. Every painter in the game draws through this.
class Sketch {
  Sketch(this.canvas, {this.seed = 7, this.scale = 1});

  final Canvas canvas;
  int seed;

  /// Stroke scale (1 = designed for a ~100 px tall subject).
  final double scale;
  int _n = 0;

  int _next() => ++_n * 31 + seed;

  // ------------------------------------------------------------------ paths

  /// A rounded rectangle whose edges wobble slightly, like a hand drawing.
  Path rect(Rect r, {double radius = 6, double wobble = 1.0}) {
    final s = _next();
    final rr = RRect.fromRectAndRadius(r, Radius.circular(radius));
    return _wobble(Path()..addRRect(rr), wobble * scale, s, steps: 28);
  }

  Path oval(Rect r, {double wobble = 1.0}) {
    final s = _next();
    return _wobble(Path()..addOval(r), wobble * scale, s, steps: 26);
  }

  Path circle(Offset c, double radius, {double wobble = 1.0}) => oval(
    Rect.fromCircle(center: c, radius: radius),
    wobble: wobble,
  );

  Path poly(List<Offset> pts, {bool close = true, double wobble = .8}) {
    final s = _next();
    final p = Path()..moveTo(pts.first.dx, pts.first.dy);
    for (var i = 1; i < pts.length; i++) {
      p.lineTo(pts[i].dx, pts[i].dy);
    }
    if (close) p.close();
    return _wobble(p, wobble * scale, s, steps: 8 * pts.length);
  }

  /// Smooth closed blob through points (Catmull-Rom).
  Path blob(List<Offset> pts, {double wobble = .6}) {
    final s = _next();
    final p = Path();
    final n = pts.length;
    for (var i = 0; i < n; i++) {
      final p0 = pts[(i - 1 + n) % n];
      final p1 = pts[i];
      final p2 = pts[(i + 1) % n];
      final p3 = pts[(i + 2) % n];
      if (i == 0) p.moveTo(p1.dx, p1.dy);
      final c1 = p1 + (p2 - p0) / 6;
      final c2 = p2 - (p3 - p1) / 6;
      p.cubicTo(c1.dx, c1.dy, c2.dx, c2.dy, p2.dx, p2.dy);
    }
    p.close();
    return _wobble(p, wobble * scale, s, steps: 6 * n);
  }

  Path _wobble(Path src, double amount, int s, {int steps = 24}) {
    if (amount <= 0) return src;
    final out = Path();
    for (final m in src.computeMetrics()) {
      final len = m.length;
      final count = math.max(steps, (len / 6).round());
      for (var i = 0; i <= count; i++) {
        final d = len * i / count;
        final t = m.getTangentForOffset(math.min(d, len - .001));
        if (t == null) continue;
        final n = Offset(-t.vector.dy, t.vector.dx);
        final k = noise(s, i == count ? 0 : i) * amount;
        final pt = t.position + n * k;
        if (i == 0) {
          out.moveTo(pt.dx, pt.dy);
        } else {
          out.lineTo(pt.dx, pt.dy);
        }
      }
      if (m.isClosed) out.close();
    }
    return out;
  }

  // ---------------------------------------------------------------- drawing

  /// Watercolour wash: base fill, a soft bleed, a pooled darker edge and a
  /// light inner highlight.
  void wash(Path p, Color c, {double opacity = 1}) {
    final base = Paint()..color = c.withValues(alpha: .92 * opacity);
    canvas.drawPath(p, base);
    final bleed = Paint()
      ..color = c.withValues(alpha: .22 * opacity)
      ..maskFilter = MaskFilter.blur(BlurStyle.normal, 2.2 * scale);
    canvas.drawPath(p.shift(Offset(1.2 * scale, .8 * scale)), bleed);
    final edge = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3 * scale
      ..color = Palette.darken(c, .08).withValues(alpha: .28 * opacity)
      ..maskFilter = MaskFilter.blur(BlurStyle.normal, 1.6 * scale);
    canvas.save();
    canvas.clipPath(p);
    canvas.drawPath(p, edge);
    final b = p.getBounds();
    final hi = Paint()
      ..color = const Color(0xFFFFFFFF).withValues(alpha: .16 * opacity)
      ..maskFilter = MaskFilter.blur(
        BlurStyle.normal,
        b.shortestSide * .18 + 1,
      );
    canvas.drawOval(
      Rect.fromLTWH(
        b.left + b.width * .12,
        b.top + b.height * .08,
        b.width * .5,
        b.height * .4,
      ),
      hi,
    );
    canvas.restore();
  }

  /// Coloured-pencil outline: two slightly offset passes.
  void outline(Path p, Color c, {double width = 1.8, double opacity = .9}) {
    final paint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round
      ..strokeWidth = width * scale
      ..color = c.withValues(alpha: opacity);
    canvas.drawPath(p, paint);
    paint
      ..strokeWidth = width * .55 * scale
      ..color = c.withValues(alpha: opacity * .45);
    canvas.drawPath(p.shift(Offset(.7 * scale, -.5 * scale)), paint);
  }

  /// Wash + pencil outline in one go.
  void shape(
    Path p,
    Color fill, {
    Color? line,
    double width = 1.8,
    double opacity = 1,
  }) {
    wash(p, fill, opacity: opacity);
    outline(
      p,
      line ?? Palette.pencil(fill),
      width: width,
      opacity: .85 * opacity,
    );
  }

  void shadow(
    Path p, {
    double blur = 6,
    Offset offset = const Offset(2, 4),
    double alpha = .14,
  }) {
    canvas.drawPath(
      p.shift(offset * scale),
      Paint()
        ..color = Palette.shadow.withValues(alpha: alpha)
        ..maskFilter = MaskFilter.blur(BlurStyle.normal, blur * scale),
    );
  }

  /// Soft contact shadow under an object.
  void groundShadow(
    Offset center,
    double w, {
    double h = 0,
    double alpha = .16,
  }) {
    canvas.drawOval(
      Rect.fromCenter(center: center, width: w, height: h == 0 ? w * .22 : h),
      Paint()
        ..color = Palette.shadow.withValues(alpha: alpha)
        ..maskFilter = MaskFilter.blur(BlurStyle.normal, 4 * scale),
    );
  }

  void line(
    Offset a,
    Offset b,
    Color c, {
    double width = 1.6,
    double opacity = .85,
  }) {
    final s = _next();
    final mid =
        Offset.lerp(a, b, .5)! +
        Offset(noise(s, 1), noise(s, 2)) * (1.2 * scale);
    final p = Path()
      ..moveTo(a.dx, a.dy)
      ..quadraticBezierTo(mid.dx, mid.dy, b.dx, b.dy);
    outline(p, c, width: width, opacity: opacity);
  }

  void curve(
    List<Offset> pts,
    Color c, {
    double width = 1.6,
    double opacity = .85,
  }) {
    final p = Path()..moveTo(pts.first.dx, pts.first.dy);
    if (pts.length == 3) {
      p.quadraticBezierTo(pts[1].dx, pts[1].dy, pts[2].dx, pts[2].dy);
    } else if (pts.length == 4) {
      p.cubicTo(
        pts[1].dx,
        pts[1].dy,
        pts[2].dx,
        pts[2].dy,
        pts[3].dx,
        pts[3].dy,
      );
    } else {
      for (final q in pts.skip(1)) {
        p.lineTo(q.dx, q.dy);
      }
    }
    outline(p, c, width: width, opacity: opacity);
  }

  /// Pencil hatching inside a rect (texture for wood, fabric, grass).
  void hatch(
    Path clip,
    Color c, {
    double spacing = 7,
    double angle = -.6,
    double opacity = .18,
  }) {
    final b = clip.getBounds();
    canvas.save();
    canvas.clipPath(clip);
    final paint = Paint()
      ..color = c.withValues(alpha: opacity)
      ..strokeWidth = .9 * scale
      ..strokeCap = StrokeCap.round;
    final dx = math.cos(angle), dy = math.sin(angle);
    final diag = b.longestSide * 1.5;
    final s = _next();
    var i = 0;
    for (var o = -diag; o < diag; o += spacing * scale) {
      final cx = b.center.dx + -dy * o;
      final cy = b.center.dy + dx * o;
      final j = noise(s, i++) * 1.5;
      canvas.drawLine(
        Offset(cx - dx * diag + j, cy - dy * diag),
        Offset(cx + dx * diag, cy + dy * diag + j),
        paint,
      );
    }
    canvas.restore();
  }

  void glow(Offset c, double r, Color color, {double alpha = .35}) {
    canvas.drawCircle(
      c,
      r,
      Paint()
        ..shader = Gradient.radial(c, r, [
          color.withValues(alpha: alpha),
          color.withValues(alpha: 0),
        ]),
    );
  }

  void dot(Offset c, double r, Color color, {double opacity = 1}) => canvas
      .drawCircle(c, r, Paint()..color = color.withValues(alpha: opacity));

  /// Little 4-point sparkle.
  void sparkle(Offset c, double r, Color color, {double opacity = 1}) {
    final p = Path()
      ..moveTo(c.dx, c.dy - r)
      ..quadraticBezierTo(c.dx, c.dy, c.dx + r, c.dy)
      ..quadraticBezierTo(c.dx, c.dy, c.dx, c.dy + r)
      ..quadraticBezierTo(c.dx, c.dy, c.dx - r, c.dy)
      ..quadraticBezierTo(c.dx, c.dy, c.dx, c.dy - r)
      ..close();
    canvas.drawPath(p, Paint()..color = color.withValues(alpha: opacity));
  }

  /// Five-point star.
  Path star(Offset c, double r, {double inner = .45}) {
    final pts = <Offset>[];
    for (var i = 0; i < 10; i++) {
      final a = -math.pi / 2 + i * math.pi / 5;
      final rr = i.isEven ? r : r * inner;
      pts.add(c + Offset(math.cos(a), math.sin(a)) * rr);
    }
    return poly(pts, wobble: .4);
  }

  Path heart(Offset c, double r) {
    final p = Path()
      ..moveTo(c.dx, c.dy + r * .9)
      ..cubicTo(
        c.dx - r * 1.4,
        c.dy - r * .1,
        c.dx - r * .7,
        c.dy - r * 1.2,
        c.dx,
        c.dy - r * .45,
      )
      ..cubicTo(
        c.dx + r * .7,
        c.dy - r * 1.2,
        c.dx + r * 1.4,
        c.dy - r * .1,
        c.dx,
        c.dy + r * .9,
      )
      ..close();
    return _wobble(p, .4 * scale, _next(), steps: 20);
  }
}
