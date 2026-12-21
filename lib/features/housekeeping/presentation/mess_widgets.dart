import 'package:flutter/material.dart';

import '../../../core/art/palette.dart';
import '../../../core/art/sketch.dart';

/// Rub (swipe back and forth) or tap to clean. Fades as it gets cleaner.
class RubSpot extends StatefulWidget {
  const RubSpot({
    super.key,
    required this.onCleaned,
    this.color = const Color(0xFFB8A896),
    this.needed = 220,
  });
  final VoidCallback onCleaned;
  final Color color;

  /// Logical pixels of rubbing needed.
  final double needed;
  @override
  State<RubSpot> createState() => _RubSpotState();
}

class _RubSpotState extends State<RubSpot> {
  double _done = 0;
  bool _fired = false;

  void _add(double v) {
    if (_fired) return;
    setState(() => _done = (_done + v).clamp(0, widget.needed));
    if (_done >= widget.needed) {
      _fired = true;
      widget.onCleaned();
    }
  }

  @override
  Widget build(BuildContext context) {
    final left = 1 - _done / widget.needed;
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onPanUpdate: (d) => _add(d.delta.distance),
      onTap: () => _add(widget.needed * .34),
      child: Semantics(
        button: true,
        label: 'Rub to clean',
        child: Opacity(
          opacity: (0.25 + left * .75).clamp(0, 1),
          child: CustomPaint(painter: _DustPainter(widget.color, _done)),
        ),
      ),
    );
  }
}

class _DustPainter extends CustomPainter {
  _DustPainter(this.color, this.done);
  final Color color;
  final double done;
  @override
  void paint(Canvas canvas, Size size) {
    canvas.save();
    canvas.scale(size.width / 100, size.height / 100);
    final k = Sketch(canvas, seed: color.toARGB32() % 31);
    k.wash(
      k.blob(const [
        Offset(10, 60),
        Offset(26, 26),
        Offset(60, 18),
        Offset(90, 44),
        Offset(80, 82),
        Offset(30, 88),
      ]),
      color,
      opacity: .7,
    );
    for (final o in const [
      Offset(36, 46),
      Offset(60, 60),
      Offset(50, 34),
      Offset(70, 38),
    ]) {
      k.dot(o, 4, Palette.darken(color, .15), opacity: .6);
    }
    if (done > 0) k.sparkle(const Offset(80, 20), 10, Palette.yellow);
    canvas.restore();
  }

  @override
  bool shouldRepaint(_DustPainter o) => o.done != done || o.color != color;
}

/// Swipe across (or tap) once — e.g. pulling the blanket straight.
class SwipeSpot extends StatelessWidget {
  const SwipeSpot({
    super.key,
    required this.onSwipe,
    required this.child,
    this.label = 'Swipe',
  });
  final VoidCallback onSwipe;
  final Widget child;
  final String label;
  @override
  Widget build(BuildContext context) => Semantics(
    button: true,
    label: label,
    child: GestureDetector(
      behavior: HitTestBehavior.opaque,
      onHorizontalDragEnd: (d) {
        if ((d.primaryVelocity ?? 0).abs() > 50) onSwipe();
      },
      onTap: onSwipe,
      child: child,
    ),
  );
}

/// A soft pulsing glow that says "do something here".
class PulseGlow extends StatefulWidget {
  const PulseGlow({super.key, this.child, this.color = Palette.yellow});
  final Widget? child;
  final Color color;
  @override
  State<PulseGlow> createState() => _PulseGlowState();
}

class _PulseGlowState extends State<PulseGlow>
    with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1200),
  )..repeat(reverse: true);
  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => AnimatedBuilder(
    animation: _c,
    builder: (_, child) => DecoratedBox(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(24),
        border: Border.all(
          color: widget.color.withValues(alpha: .4 + _c.value * .6),
          width: 3,
        ),
        color: widget.color.withValues(alpha: .08 + _c.value * .14),
      ),
      child: child,
    ),
    child: widget.child ?? const SizedBox.expand(),
  );
}

/// Sparkles that pop once (room ready, item delivered).
class SparkleBurst extends StatefulWidget {
  const SparkleBurst({super.key, this.onDone});
  final VoidCallback? onDone;
  @override
  State<SparkleBurst> createState() => _SparkleBurstState();
}

class _SparkleBurstState extends State<SparkleBurst>
    with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1400),
  )..forward().whenComplete(() => widget.onDone?.call());
  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => IgnorePointer(
    child: AnimatedBuilder(
      animation: _c,
      builder: (_, _) => CustomPaint(painter: _SparklePainter(_c.value)),
    ),
  );
}

class _SparklePainter extends CustomPainter {
  _SparklePainter(this.t);
  final double t;
  @override
  void paint(Canvas canvas, Size size) {
    final k = Sketch(canvas, seed: 9);
    for (var i = 0; i < 18; i++) {
      final x = (noise(3, i) * .5 + .5) * size.width;
      final y = (noise(7, i) * .5 + .5) * size.height - t * 60;
      final r = 6 + 14 * (1 - (t - (i % 5) * .08).abs().clamp(0.0, 1.0));
      k.sparkle(
        Offset(x, y),
        r,
        i.isEven ? Palette.yellow : Palette.cream,
        opacity: (1 - t).clamp(0.0, 1.0),
      );
    }
  }

  @override
  bool shouldRepaint(_SparklePainter o) => o.t != t;
}
