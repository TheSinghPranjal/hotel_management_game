import 'package:flutter/material.dart';

import '../../core/art/character_painter.dart';
import '../../core/art/furniture_painter.dart';
import '../../core/art/item_painter.dart';
import '../../core/art/palette.dart';
import '../../core/art/sketch.dart';
import '../../core/engine/enums.dart';
import '../../features/decoration/data/decor_catalog.dart';
import '../../features/guests/data/characters.dart';

/// A painted game item.
class ItemIcon extends StatelessWidget {
  const ItemIcon(
    this.item, {
    super.key,
    this.size = 48,
    this.dim = false,
    this.tint,
  });
  final ItemType item;
  final double size;
  final bool dim;
  final Color? tint;

  @override
  Widget build(BuildContext context) => SizedBox.square(
    dimension: size,
    child: RepaintBoundary(
      child: CustomPaint(
        painter: ItemPainter(item, dim: dim, tint: tint),
      ),
    ),
  );
}

class DecorIcon extends StatelessWidget {
  const DecorIcon(
    this.kind,
    this.color, {
    super.key,
    this.size = 56,
    this.selected = false,
  });
  final DecorKind kind;
  final Color color;
  final double size;
  final bool selected;
  @override
  Widget build(BuildContext context) => SizedBox.square(
    dimension: size,
    child: CustomPaint(painter: DecorPainter(kind, color, selected: selected)),
  );
}

/// An animated character. Each instance owns (and disposes) its ticker.
class CharacterView extends StatefulWidget {
  const CharacterView(
    this.characterId, {
    super.key,
    this.pose = Pose.idle,
    this.height = 120,
    this.flip = false,
    this.animate = true,
  });
  final String characterId;
  final Pose pose;
  final double height;
  final bool flip;
  final bool animate;

  @override
  State<CharacterView> createState() => _CharacterViewState();
}

class _CharacterViewState extends State<CharacterView>
    with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(
    vsync: this,
    duration: _durationFor(widget.pose),
  );

  static Duration _durationFor(Pose p) => switch (p) {
    Pose.walk || Pose.carrying => const Duration(milliseconds: 800),
    Pose.celebrating || Pose.happy => const Duration(milliseconds: 900),
    Pose.swimming => const Duration(milliseconds: 1600),
    Pose.sleeping => const Duration(milliseconds: 3200),
    _ => const Duration(milliseconds: 2400),
  };

  @override
  void initState() {
    super.initState();
    _c.value = (widget.characterId.hashCode % 100) / 100;
    if (widget.animate) _c.repeat();
  }

  @override
  void didUpdateWidget(CharacterView old) {
    super.didUpdateWidget(old);
    if (old.pose != widget.pose) {
      _c.duration = _durationFor(widget.pose);
      if (widget.animate) _c.repeat();
    }
    if (old.animate != widget.animate) widget.animate ? _c.repeat() : _c.stop();
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final def = characters[widget.characterId] ?? characters.values.first;
    return SizedBox(
      width:
          widget.height * CharacterPainter.designW / CharacterPainter.designH,
      height: widget.height,
      child: RepaintBoundary(
        child: AnimatedBuilder(
          animation: _c,
          builder: (_, _) => CustomPaint(
            painter: CharacterPainter(
              def,
              pose: widget.pose,
              phase: _c.value,
              flip: widget.flip,
            ),
          ),
        ),
      ),
    );
  }
}

/// Stat glyphs (coin, star, heart, moon, lock, check…).
enum Glyph {
  coin,
  star,
  heart,
  moon,
  lock,
  check,
  home,
  gear,
  back,
  play,
  sun,
  map,
  arrowUp,
  arrowDown,
  bell,
  sparkle,
  people,
  hammer,
  book,
  trophy,
  paint,
  magnifier,
  plus,
}

class GlyphIcon extends StatelessWidget {
  const GlyphIcon(this.glyph, {super.key, this.size = 28, this.color});
  final Glyph glyph;
  final double size;
  final Color? color;
  @override
  Widget build(BuildContext context) => SizedBox.square(
    dimension: size,
    child: CustomPaint(painter: _GlyphPainter(glyph, color)),
  );
}

class _GlyphPainter extends CustomPainter {
  _GlyphPainter(this.g, this.color);
  final Glyph g;
  final Color? color;

  @override
  void paint(Canvas canvas, Size size) {
    canvas.save();
    canvas.scale(size.width / 100, size.height / 100);
    final k = Sketch(canvas, seed: g.index + 1);
    final c = color;
    switch (g) {
      case Glyph.coin:
        k.shape(k.circle(const Offset(50, 50), 40), c ?? Palette.gold);
        k.outline(
          k.circle(const Offset(50, 50), 28),
          Palette.darken(Palette.gold, .15),
          width: 4,
        );
        k.sparkle(const Offset(36, 36), 7, Palette.cream);
      case Glyph.star:
        k.shape(
          k.star(const Offset(50, 54), 44),
          c ?? Palette.yellow,
          width: 3,
        );
      case Glyph.heart:
        k.shape(
          k.heart(const Offset(50, 54), 40),
          c ?? Palette.accent,
          width: 3,
        );
      case Glyph.moon:
        k.shape(
          k.blob(const [
            Offset(58, 10),
            Offset(22, 30),
            Offset(20, 70),
            Offset(58, 92),
            Offset(86, 74),
            Offset(52, 70),
            Offset(40, 44),
          ]),
          c ?? Palette.yellow,
          width: 3,
        );
        k.sparkle(const Offset(80, 26), 8, Palette.yellow);
      case Glyph.sun:
        k.glow(const Offset(50, 50), 48, Palette.yellow, alpha: .5);
        k.shape(
          k.circle(const Offset(50, 50), 28),
          c ?? Palette.yellow,
          width: 3,
        );
      case Glyph.lock:
        k.outline(
          k.rect(const Rect.fromLTWH(30, 12, 40, 50), radius: 20),
          Palette.inkSoft,
          width: 7,
        );
        k.shape(
          k.rect(const Rect.fromLTWH(20, 42, 60, 48), radius: 10),
          c ?? Palette.wood,
          width: 3,
        );
        k.dot(const Offset(50, 62), 6, Palette.ink);
      case Glyph.check:
        k.shape(
          k.circle(const Offset(50, 50), 42),
          c ?? Palette.garden,
          width: 3,
        );
        k.curve(
          const [Offset(30, 52), Offset(44, 66), Offset(70, 36)],
          Palette.cream,
          width: 9,
          opacity: 1,
        );
      case Glyph.home:
        k.shape(
          k.poly(const [Offset(10, 50), Offset(50, 12), Offset(90, 50)]),
          c ?? Palette.accent,
          width: 3,
        );
        k.shape(
          k.rect(const Rect.fromLTWH(22, 46, 56, 44), radius: 4),
          Palette.cream,
          width: 3,
        );
        k.shape(
          k.rect(const Rect.fromLTWH(42, 60, 16, 30), radius: 3),
          Palette.wood,
        );
      case Glyph.gear:
        for (var i = 0; i < 8; i++) {
          canvas.save();
          canvas.translate(50, 50);
          canvas.rotate(i * 3.14159 / 4);
          k.shape(
            k.rect(const Rect.fromLTWH(-8, -46, 16, 20), radius: 3),
            c ?? Palette.inkSoft,
            width: 1,
          );
          canvas.restore();
        }
        k.shape(
          k.circle(const Offset(50, 50), 32),
          c ?? Palette.inkSoft,
          width: 2,
        );
        k.shape(k.circle(const Offset(50, 50), 12), Palette.cream, width: 2);
      case Glyph.back:
        k.curve(
          const [Offset(64, 16), Offset(28, 50), Offset(64, 84)],
          c ?? Palette.ink,
          width: 12,
          opacity: 1,
        );
      case Glyph.play:
        k.shape(
          k.poly(const [Offset(28, 14), Offset(86, 50), Offset(28, 86)]),
          c ?? Palette.cream,
          width: 3,
        );
      case Glyph.map:
        k.shape(
          k.poly(const [
            Offset(10, 20),
            Offset(36, 10),
            Offset(64, 20),
            Offset(90, 10),
            Offset(90, 80),
            Offset(64, 90),
            Offset(36, 80),
            Offset(10, 90),
          ]),
          c ?? Palette.softGreen,
          width: 3,
        );
        k.curve(
          const [
            Offset(22, 70),
            Offset(44, 40),
            Offset(60, 60),
            Offset(78, 30),
          ],
          Palette.accent,
          width: 4,
        );
      case Glyph.arrowUp:
        k.shape(
          k.poly(const [Offset(50, 14), Offset(86, 64), Offset(14, 64)]),
          c ?? Palette.garden,
          width: 3,
        );
      case Glyph.arrowDown:
        k.shape(
          k.poly(const [Offset(50, 86), Offset(86, 36), Offset(14, 36)]),
          c ?? Palette.garden,
          width: 3,
        );
      case Glyph.bell:
        k.shape(
          k.blob(const [
            Offset(14, 76),
            Offset(24, 30),
            Offset(50, 14),
            Offset(76, 30),
            Offset(86, 76),
          ]),
          c ?? Palette.gold,
          width: 3,
        );
        k.shape(
          k.rect(const Rect.fromLTWH(8, 74, 84, 12), radius: 5),
          Palette.woodDark,
        );
        k.dot(const Offset(50, 12), 7, Palette.woodDark);
      case Glyph.sparkle:
        k.sparkle(const Offset(50, 50), 40, c ?? Palette.yellow);
        k.sparkle(const Offset(80, 20), 12, c ?? Palette.yellow);
      case Glyph.people:
        k.shape(
          k.circle(const Offset(34, 34), 16),
          c ?? Palette.accent,
          width: 3,
        );
        k.shape(
          k.blob(const [
            Offset(10, 86),
            Offset(16, 56),
            Offset(34, 52),
            Offset(52, 56),
            Offset(58, 86),
          ]),
          c ?? Palette.accent,
          width: 3,
        );
        k.shape(k.circle(const Offset(68, 38), 13), Palette.sky, width: 3);
        k.shape(
          k.blob(const [
            Offset(50, 86),
            Offset(54, 62),
            Offset(68, 58),
            Offset(84, 62),
            Offset(90, 86),
          ]),
          Palette.sky,
          width: 3,
        );
      case Glyph.hammer:
        k.shape(
          k.rect(const Rect.fromLTWH(44, 30, 12, 60), radius: 4),
          Palette.wood,
          width: 3,
        );
        k.shape(
          k.rect(const Rect.fromLTWH(20, 14, 60, 22), radius: 5),
          c ?? Palette.inkSoft,
          width: 3,
        );
      case Glyph.book:
        k.shape(
          k.rect(const Rect.fromLTWH(14, 18, 72, 66), radius: 6),
          c ?? Palette.lavender,
          width: 3,
        );
        k.line(
          const Offset(50, 20),
          const Offset(50, 82),
          Palette.ink,
          width: 3,
        );
        k.shape(k.heart(const Offset(32, 50), 10), Palette.accent, width: 1);
      case Glyph.trophy:
        k.shape(
          k.blob(const [
            Offset(24, 14),
            Offset(76, 14),
            Offset(70, 50),
            Offset(50, 62),
            Offset(30, 50),
          ]),
          c ?? Palette.gold,
          width: 3,
        );
        k.shape(
          k.rect(const Rect.fromLTWH(44, 60, 12, 16), radius: 2),
          Palette.gold,
          width: 2,
        );
        k.shape(
          k.rect(const Rect.fromLTWH(28, 76, 44, 12), radius: 4),
          Palette.wood,
          width: 3,
        );
      case Glyph.paint:
        k.shape(
          k.blob(const [
            Offset(12, 50),
            Offset(30, 16),
            Offset(72, 14),
            Offset(90, 44),
            Offset(70, 56),
            Offset(60, 80),
            Offset(26, 84),
          ]),
          c ?? Palette.cream,
          width: 3,
        );
        k.dot(const Offset(34, 36), 8, Palette.accent);
        k.dot(const Offset(56, 28), 8, Palette.sky);
        k.dot(const Offset(32, 62), 8, Palette.garden);
      case Glyph.magnifier:
        k.line(
          const Offset(62, 62),
          const Offset(88, 88),
          Palette.woodDark,
          width: 12,
          opacity: 1,
        );
        k.shape(k.circle(const Offset(42, 42), 30), c ?? Palette.sky, width: 6);
        k.sparkle(const Offset(36, 36), 8, Palette.cream);
      case Glyph.plus:
        k.shape(
          k.circle(const Offset(50, 50), 42),
          c ?? Palette.garden,
          width: 3,
        );
        k.line(
          const Offset(50, 28),
          const Offset(50, 72),
          Palette.cream,
          width: 9,
          opacity: 1,
        );
        k.line(
          const Offset(28, 50),
          const Offset(72, 50),
          Palette.cream,
          width: 9,
          opacity: 1,
        );
    }
    canvas.restore();
  }

  @override
  bool shouldRepaint(_GlyphPainter o) => o.g != g || o.color != color;
}

/// Squishes when pressed: every tappable thing in the game uses it.
class Bouncy extends StatefulWidget {
  const Bouncy({
    super.key,
    required this.child,
    this.onTap,
    this.enabled = true,
    this.semantics,
  });
  final Widget child;
  final VoidCallback? onTap;
  final bool enabled;
  final String? semantics;
  @override
  State<Bouncy> createState() => _BouncyState();
}

class _BouncyState extends State<Bouncy> {
  bool _down = false;
  @override
  Widget build(BuildContext context) {
    final active = widget.enabled && widget.onTap != null;
    return Semantics(
      button: true,
      label: widget.semantics,
      enabled: active,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTapDown: active ? (_) => setState(() => _down = true) : null,
        onTapCancel: active ? () => setState(() => _down = false) : null,
        onTapUp: active ? (_) => setState(() => _down = false) : null,
        onTap: active ? widget.onTap : null,
        child: AnimatedScale(
          scale: _down ? .9 : 1,
          duration: const Duration(milliseconds: 90),
          child: Opacity(
            opacity: widget.enabled ? 1 : .45,
            child: widget.child,
          ),
        ),
      ),
    );
  }
}

/// A soft, hand-drawn panel.
class PaperCard extends StatelessWidget {
  const PaperCard({
    super.key,
    required this.child,
    this.color = Palette.cream,
    this.padding = const EdgeInsets.all(12),
    this.border,
    this.radius = 18,
  });
  final Widget child;
  final Color color;
  final EdgeInsetsGeometry padding;
  final Color? border;
  final double radius;
  @override
  Widget build(BuildContext context) => Container(
    padding: padding,
    decoration: BoxDecoration(
      color: color,
      borderRadius: BorderRadius.circular(radius),
      border: Border.all(color: border ?? Palette.pencil(color), width: 2),
      boxShadow: const [
        BoxShadow(
          color: Color(0x22000000),
          blurRadius: 8,
          offset: Offset(0, 3),
        ),
      ],
    ),
    child: child,
  );
}

/// Big friendly button with a painted icon.
class StoryButton extends StatelessWidget {
  const StoryButton({
    super.key,
    required this.label,
    this.icon,
    this.onTap,
    this.color = Palette.accent,
    this.enabled = true,
    this.compact = false,
  });
  final String label;
  final Widget? icon;
  final VoidCallback? onTap;
  final Color color;
  final bool enabled;
  final bool compact;
  @override
  Widget build(BuildContext context) => Bouncy(
    onTap: onTap,
    enabled: enabled,
    semantics: label,
    child: Container(
      constraints: BoxConstraints(
        minHeight: compact ? 40 : 52,
        minWidth: compact ? 48 : 64,
      ),
      padding: EdgeInsets.symmetric(
        horizontal: compact ? 12 : 18,
        vertical: compact ? 6 : 10,
      ),
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(compact ? 16 : 22),
        border: Border.all(color: Palette.pencil(color), width: 2.5),
        boxShadow: [
          BoxShadow(
            color: Palette.darken(color, .2),
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (icon != null) ...[icon!, const SizedBox(width: 8)],
          Flexible(
            child: Text(
              label,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontSize: compact ? 15 : 19,
                fontWeight: FontWeight.w800,
                color: Palette.ink,
              ),
            ),
          ),
        ],
      ),
    ),
  );
}

class CountBadge extends StatelessWidget {
  const CountBadge(this.count, {super.key, this.color = Palette.accent});
  final int count;
  final Color color;
  @override
  Widget build(BuildContext context) => count <= 0
      ? const SizedBox.shrink()
      : Container(
          padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 1),
          decoration: BoxDecoration(
            color: color,
            borderRadius: BorderRadius.circular(10),
            border: Border.all(color: Palette.cream, width: 1.5),
          ),
          child: Text(
            '$count',
            style: const TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w800,
              color: Palette.ink,
            ),
          ),
        );
}

/// Small numbered pips: "how many of this step are done".
class ProgressPips extends StatelessWidget {
  const ProgressPips({
    super.key,
    required this.done,
    required this.total,
    this.size = 14,
  });
  final int done;
  final int total;
  final double size;
  @override
  Widget build(BuildContext context) => Wrap(
    spacing: 3,
    runSpacing: 3,
    children: [
      for (var i = 0; i < total; i++)
        Container(
          width: size,
          height: size,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: i < done ? Palette.garden : Palette.cream,
            border: Border.all(color: Palette.inkSoft, width: 1.4),
          ),
        ),
    ],
  );
}

/// A drag payload: an item from a tray, or a game object by id.
class DragItem {
  const DragItem.item(this.item) : id = null, kind = 'item';
  const DragItem.id(this.kind, this.id) : item = null;
  final ItemType? item;
  final String? id;
  final String kind;
}

/// Something that can be dragged (with a lifted preview) or tapped.
class DraggableThing extends StatelessWidget {
  const DraggableThing({
    super.key,
    required this.data,
    required this.child,
    this.feedbackScale = 1.15,
    this.onTap,
    this.enabled = true,
  });
  final DragItem data;
  final Widget child;
  final double feedbackScale;
  final VoidCallback? onTap;
  final bool enabled;

  @override
  Widget build(BuildContext context) {
    if (!enabled) return Opacity(opacity: .45, child: child);
    return Draggable<DragItem>(
      data: data,
      feedback: Transform.scale(
        scale: feedbackScale,
        child: Material(type: MaterialType.transparency, child: child),
      ),
      childWhenDragging: Opacity(opacity: .35, child: child),
      child: Bouncy(onTap: onTap, child: child),
    );
  }
}

/// A drop zone that glows when a matching drag hovers.
class DropSpot extends StatelessWidget {
  const DropSpot({
    super.key,
    required this.child,
    required this.onDrop,
    this.accepts,
    this.radius = 20,
    this.showIdle = false,
  });
  final Widget child;
  final void Function(DragItem d) onDrop;
  final bool Function(DragItem d)? accepts;
  final double radius;
  final bool showIdle;

  @override
  Widget build(BuildContext context) => DragTarget<DragItem>(
    onWillAcceptWithDetails: (d) => accepts?.call(d.data) ?? true,
    onAcceptWithDetails: (d) => onDrop(d.data),
    builder: (context, cand, _) {
      final hot = cand.isNotEmpty;
      return AnimatedContainer(
        duration: const Duration(milliseconds: 150),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(radius),
          color: hot
              ? Palette.yellow.withValues(alpha: .45)
              : (showIdle ? Palette.cream.withValues(alpha: .35) : null),
          border: hot || showIdle
              ? Border.all(
                  color: hot
                      ? Palette.gold
                      : Palette.inkSoft.withValues(alpha: .5),
                  width: hot ? 3 : 1.5,
                )
              : null,
        ),
        child: child,
      );
    },
  );
}
