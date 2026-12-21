import 'dart:math' as math;

import 'package:flutter/rendering.dart';

import '../../features/decoration/data/decor_catalog.dart';
import 'palette.dart';
import 'sketch.dart';

/// Furniture & decorations, drawn into a 100×100 box (bottom-centred).
class DecorPainter extends CustomPainter {
  const DecorPainter(this.kind, this.color, {this.selected = false});
  final DecorKind kind;
  final Color color;
  final bool selected;

  @override
  void paint(Canvas canvas, Size size) {
    final s = math.min(size.width, size.height) / 100;
    canvas.save();
    canvas.translate((size.width - 100 * s) / 2, size.height - 100 * s);
    canvas.scale(s);
    final k = Sketch(canvas, seed: kind.index * 11 + color.toARGB32() % 97);
    if (selected) k.glow(const Offset(50, 60), 60, Palette.yellow, alpha: .45);
    drawDecor(k, kind, color);
    canvas.restore();
  }

  @override
  bool shouldRepaint(DecorPainter old) =>
      old.kind != kind || old.color != color || old.selected != selected;
}

void drawPlant(
  Sketch k,
  Offset base,
  double h, {
  Color pot = Palette.accent,
  Color leaf = Palette.leaf,
  bool palm = false,
}) {
  k.groundShadow(base + const Offset(0, 2), h * .5);
  final w = h * .32;
  for (var i = 0; i < (palm ? 6 : 7); i++) {
    final a = -math.pi / 2 + (i - 3) * (palm ? .5 : .42);
    final tip =
        base + Offset(math.cos(a) * h * .55, -h * .3 + math.sin(a) * h * .6);
    final p = k.blob([
      base + Offset(0, -h * .28),
      Offset.lerp(base + Offset(0, -h * .28), tip, .5)! +
          Offset(-math.sin(a) * h * .1, math.cos(a) * h * .05),
      tip,
      Offset.lerp(base + Offset(0, -h * .28), tip, .5)! +
          Offset(math.sin(a) * h * .1, -math.cos(a) * h * .05),
    ]);
    k.shape(p, i.isEven ? leaf : Palette.darken(leaf, .06), width: 1.2);
  }
  k.shape(
    k.poly([
      base + Offset(-w / 2, -h * .3),
      base + Offset(w / 2, -h * .3),
      base + Offset(w * .38, 0),
      base + Offset(-w * .38, 0),
    ]),
    pot,
  );
}

void drawLamp(
  Sketch k,
  Offset base,
  double h,
  Color shade, {
  bool on = true,
  bool floor = false,
}) {
  if (on) k.glow(base + Offset(0, -h * .8), h * .9, Palette.yellow, alpha: .35);
  k.groundShadow(base, h * .4);
  k.line(
    base + Offset(0, -h * .62),
    base,
    Palette.woodDark,
    width: floor ? 3 : 4,
  );
  k.shape(
    k.oval(Rect.fromCenter(center: base, width: h * .35, height: h * .08)),
    Palette.woodDark,
  );
  k.shape(
    k.poly([
      base + Offset(-h * .22, -h * .58),
      base + Offset(h * .22, -h * .58),
      base + Offset(h * .14, -h * .95),
      base + Offset(-h * .14, -h * .95),
    ]),
    shade,
  );
}

void drawBed(
  Sketch k,
  Rect r, {
  Color blanket = Palette.sky,
  bool made = true,
  int pillows = 2,
  int style = 0,
}) {
  k.groundShadow(Offset(r.center.dx, r.bottom), r.width * .95);
  // canopy drape above the headboard (premium beds)
  if (style >= 2) {
    final cx = r.left + r.width * .1;
    final top = r.top - r.height * .7;
    k.shape(
      k.blob([
        Offset(cx - r.width * .14, top),
        Offset(cx + r.width * .14, top),
        Offset(cx + r.width * .2, r.top + r.height * .2),
        Offset(cx + r.width * .1, r.top + r.height * .1),
        Offset(cx, top + r.height * .3),
        Offset(cx - r.width * .1, r.top + r.height * .1),
        Offset(cx - r.width * .16, r.top + r.height * .2),
      ]),
      Palette.rose,
      opacity: .9,
    );
    k.shape(
      k.oval(
        Rect.fromCenter(
          center: Offset(cx, top),
          width: r.width * .3,
          height: r.height * .14,
        ),
      ),
      Palette.gold,
    );
  }
  // headboard
  final hb = Rect.fromLTWH(
    r.left,
    r.top - r.height * .3,
    r.width * .12,
    r.height * 1.15,
  );
  k.shape(
    k.rect(hb, radius: style >= 1 ? 18 : 8),
    style >= 1 ? Palette.woodDark : Palette.wood,
  );
  if (style >= 1) {
    k.outline(k.rect(hb.deflate(8), radius: 12), Palette.woodLight, width: 1.6);
  }
  // foot board
  k.shape(
    k.rect(
      Rect.fromLTWH(
        r.right - r.width * .05,
        r.top + r.height * .22,
        r.width * .05,
        r.height * .7,
      ),
      radius: 6,
    ),
    style >= 1 ? Palette.woodDark : Palette.wood,
  );
  // mattress
  final m = Rect.fromLTWH(
    r.left + r.width * .1,
    r.top + r.height * .22,
    r.width * .86,
    r.height * .55,
  );
  k.shape(k.rect(m, radius: 10), Palette.cream);
  // legs
  k.shape(
    k.rect(
      Rect.fromLTWH(m.left + 6, m.bottom - 2, 10, r.height * .2),
      radius: 3,
    ),
    Palette.woodDark,
  );
  k.shape(
    k.rect(
      Rect.fromLTWH(m.right - 16, m.bottom - 2, 10, r.height * .2),
      radius: 3,
    ),
    Palette.woodDark,
  );
  // pillows at the head
  for (var i = 0; i < pillows; i++) {
    k.shape(
      k.blob([
        Offset(m.left + 6, m.top - 4 - i * 6.0),
        Offset(m.left + r.width * .24, m.top - 8 - i * 6.0),
        Offset(m.left + r.width * .26, m.top + 12 - i * 6.0),
        Offset(m.left + 4, m.top + 14 - i * 6.0),
      ]),
      const Color(0xFFFFFFFF),
    );
  }
  if (made) {
    final b = k.rect(
      Rect.fromLTWH(
        m.left + r.width * .22,
        m.top - 2,
        m.width - r.width * .2,
        m.height + 10,
      ),
      radius: 8,
    );
    k.shape(b, blanket);
    k.shape(
      k.rect(
        Rect.fromLTWH(
          m.left + r.width * .22,
          m.top - 2,
          r.width * .1,
          m.height + 10,
        ),
        radius: 4,
      ),
      Palette.cream,
    );
    if (style >= 1) {
      k.hatch(
        b,
        Palette.pencil(blanket),
        spacing: 10,
        angle: .78,
        opacity: .25,
      );
    }
  } else {
    final b = k.blob([
      Offset(m.left + r.width * .3, m.top + 6),
      Offset(m.center.dx + 10, m.top - 12),
      Offset(m.right + 8, m.top + 10),
      Offset(m.right - 6, m.bottom + 12),
      Offset(m.center.dx, m.bottom + 4),
      Offset(m.left + r.width * .45, m.bottom + 16),
    ]);
    k.shape(b, blanket);
    k.curve(
      [
        Offset(m.center.dx - 10, m.top + 8),
        Offset(m.center.dx + 6, m.top + 20),
        Offset(m.right - 10, m.top + 10),
      ],
      Palette.pencil(blanket),
      width: 1.4,
    );
  }
}

void drawDecor(Sketch k, DecorKind kind, Color c) {
  switch (kind) {
    case DecorKind.bed:
      drawBed(k, const Rect.fromLTWH(6, 54, 88, 36), blanket: c, style: 2);
    case DecorKind.sofa:
      k.groundShadow(const Offset(50, 92), 90);
      k.shape(k.rect(const Rect.fromLTWH(10, 40, 80, 34), radius: 12), c);
      k.shape(
        k.rect(const Rect.fromLTWH(14, 60, 72, 22), radius: 8),
        Palette.lighten(c, .06),
      );
      k.shape(k.rect(const Rect.fromLTWH(4, 54, 16, 30), radius: 8), c);
      k.shape(k.rect(const Rect.fromLTWH(80, 54, 16, 30), radius: 8), c);
      k.shape(
        k.rect(const Rect.fromLTWH(14, 84, 6, 8), radius: 2),
        Palette.woodDark,
      );
      k.shape(
        k.rect(const Rect.fromLTWH(80, 84, 6, 8), radius: 2),
        Palette.woodDark,
      );
    case DecorKind.armchair:
      k.groundShadow(const Offset(50, 92), 70);
      k.shape(k.rect(const Rect.fromLTWH(22, 30, 56, 46), radius: 14), c);
      k.shape(
        k.rect(const Rect.fromLTWH(26, 60, 48, 22), radius: 8),
        Palette.lighten(c, .06),
      );
      k.shape(k.rect(const Rect.fromLTWH(14, 52, 16, 32), radius: 8), c);
      k.shape(k.rect(const Rect.fromLTWH(70, 52, 16, 32), radius: 8), c);
      k.shape(
        k.rect(const Rect.fromLTWH(24, 84, 6, 8), radius: 2),
        Palette.woodDark,
      );
      k.shape(
        k.rect(const Rect.fromLTWH(70, 84, 6, 8), radius: 2),
        Palette.woodDark,
      );
    case DecorKind.chair:
      k.groundShadow(const Offset(50, 94), 50);
      k.shape(k.rect(const Rect.fromLTWH(30, 20, 40, 40), radius: 6), c);
      k.shape(
        k.rect(const Rect.fromLTWH(26, 58, 48, 10), radius: 3),
        Palette.darken(c, .05),
      );
      k.line(
        const Offset(32, 68),
        const Offset(30, 94),
        Palette.pencil(c),
        width: 4,
      );
      k.line(
        const Offset(68, 68),
        const Offset(70, 94),
        Palette.pencil(c),
        width: 4,
      );
    case DecorKind.table:
      k.groundShadow(const Offset(50, 94), 80);
      k.shape(k.rect(const Rect.fromLTWH(10, 52, 80, 10), radius: 4), c);
      k.shape(
        k.rect(const Rect.fromLTWH(16, 60, 8, 34), radius: 2),
        Palette.darken(c, .08),
      );
      k.shape(
        k.rect(const Rect.fromLTWH(76, 60, 8, 34), radius: 2),
        Palette.darken(c, .08),
      );
    case DecorKind.lamp:
      drawLamp(k, const Offset(50, 94), 88, c, floor: true);
    case DecorKind.curtain:
      k.shape(
        k.rect(const Rect.fromLTWH(6, 6, 88, 6), radius: 3),
        Palette.woodDark,
      );
      for (final x in const [8.0, 62.0]) {
        final p = k.blob([
          Offset(x, 10),
          Offset(x + 30, 10),
          Offset(x + 24, 60),
          Offset(x + 30, 96),
          Offset(x, 96),
        ]);
        k.shape(p, c);
        k.curve(
          [Offset(x + 10, 14), Offset(x + 8, 50), Offset(x + 10, 92)],
          Palette.pencil(c),
          width: 1.2,
          opacity: .5,
        );
      }
    case DecorKind.rug:
      k.shape(k.oval(const Rect.fromLTWH(4, 70, 92, 26)), c);
      k.outline(
        k.oval(const Rect.fromLTWH(14, 74, 72, 18)),
        Palette.cream,
        width: 2,
      );
    case DecorKind.picture:
      k.shadow(k.rect(const Rect.fromLTWH(14, 14, 72, 58)), blur: 4);
      k.shape(
        k.rect(const Rect.fromLTWH(14, 14, 72, 58), radius: 3),
        Palette.wood,
      );
      k.shape(
        k.rect(const Rect.fromLTWH(22, 22, 56, 42), radius: 2),
        Palette.sky,
      );
      k.shape(
        k.blob(const [
          Offset(22, 64),
          Offset(36, 44),
          Offset(52, 56),
          Offset(66, 40),
          Offset(78, 64),
        ]),
        c,
      );
      k.shape(k.circle(const Offset(66, 32), 5), Palette.yellow, width: 1);
    case DecorKind.mirror:
      k.shape(k.oval(const Rect.fromLTWH(24, 6, 52, 76)), c);
      k.shape(
        k.oval(const Rect.fromLTWH(30, 12, 40, 64)),
        const Color(0xFFE4F1F5),
      );
      k.line(
        const Offset(40, 26),
        const Offset(50, 18),
        const Color(0xFFFFFFFF),
        width: 3,
      );
    case DecorKind.plant:
      drawPlant(k, const Offset(50, 94), 90, pot: c);
    case DecorKind.shelf:
      k.groundShadow(const Offset(50, 96), 80);
      k.shape(k.rect(const Rect.fromLTWH(14, 10, 72, 86), radius: 4), c);
      for (final y in const [36.0, 64.0]) {
        k.line(Offset(16, y), Offset(84, y), Palette.pencil(c), width: 2);
      }
      for (var i = 0; i < 5; i++) {
        k.shape(
          k.rect(Rect.fromLTWH(20.0 + i * 11, 14, 9, 22), radius: 1),
          [
            Palette.accent,
            Palette.sky,
            Palette.garden,
            Palette.yellow,
            Palette.lavender,
          ][i],
          width: 1,
        );
      }
      k.shape(k.circle(const Offset(40, 54), 8), Palette.rose);
      drawPlant(k, const Offset(66, 64), 24);
    case DecorKind.teddy:
      k.groundShadow(const Offset(50, 94), 60);
      k.shape(k.oval(const Rect.fromLTWH(28, 52, 44, 42)), c);
      k.shape(k.circle(const Offset(50, 40), 20), c);
      k.shape(k.circle(const Offset(34, 24), 8), c);
      k.shape(k.circle(const Offset(66, 24), 8), c);
      k.shape(
        k.oval(const Rect.fromLTWH(42, 42, 16, 11)),
        Palette.lighten(c, .12),
      );
      k.dot(const Offset(43, 36), 2.4, Palette.ink);
      k.dot(const Offset(57, 36), 2.4, Palette.ink);
      k.dot(const Offset(50, 45), 2, Palette.ink);
      k.shape(
        k.poly(const [
          Offset(40, 58),
          Offset(50, 63),
          Offset(60, 58),
          Offset(50, 68),
        ]),
        Palette.accent,
      );
    case DecorKind.toyTrain:
      k.groundShadow(const Offset(50, 92), 90);
      k.shape(k.rect(const Rect.fromLTWH(10, 50, 34, 30), radius: 4), c);
      k.shape(
        k.rect(const Rect.fromLTWH(14, 36, 20, 16), radius: 3),
        Palette.darken(c, .06),
      );
      k.shape(
        k.rect(const Rect.fromLTWH(50, 58, 38, 22), radius: 4),
        Palette.sky,
      );
      for (final x in const [18.0, 36.0, 58.0, 80.0]) {
        k.shape(k.circle(Offset(x, 84), 7), Palette.ink);
      }
      k.shape(
        k.rect(const Rect.fromLTWH(30, 26, 8, 12), radius: 2),
        Palette.ink,
      );
    case DecorKind.vase:
      k.groundShadow(const Offset(50, 94), 40);
      k.line(
        const Offset(42, 52),
        const Offset(36, 20),
        Palette.leaf,
        width: 2,
      );
      k.line(
        const Offset(50, 52),
        const Offset(52, 14),
        Palette.leaf,
        width: 2,
      );
      k.line(
        const Offset(58, 52),
        const Offset(66, 22),
        Palette.leaf,
        width: 2,
      );
      _bloom(k, const Offset(36, 18), Palette.accent);
      _bloom(k, const Offset(52, 12), Palette.yellow);
      _bloom(k, const Offset(66, 20), Palette.lavender);
      k.shape(
        k.blob(const [
          Offset(36, 52),
          Offset(64, 52),
          Offset(70, 78),
          Offset(58, 94),
          Offset(42, 94),
          Offset(30, 78),
        ]),
        c,
      );
    case DecorKind.clock:
      k.shape(k.circle(const Offset(50, 46), 34), c);
      k.shape(k.circle(const Offset(50, 46), 27), Palette.cream);
      k.line(
        const Offset(50, 46),
        const Offset(50, 26),
        Palette.ink,
        width: 2.4,
      );
      k.line(
        const Offset(50, 46),
        const Offset(64, 50),
        Palette.ink,
        width: 2.4,
      );
      for (var i = 0; i < 12; i++) {
        final a = i * math.pi / 6;
        k.dot(
          const Offset(50, 46) + Offset(math.cos(a), math.sin(a)) * 22,
          1.4,
          Palette.inkSoft,
        );
      }
    case DecorKind.bunting:
      k.curve(
        const [Offset(2, 16), Offset(50, 40), Offset(98, 16)],
        Palette.inkSoft,
        width: 1.4,
      );
      for (var i = 0; i < 6; i++) {
        final x = 10.0 + i * 16;
        final y = 16 + 24 * math.sin(math.pi * (x - 2) / 96);
        k.shape(
          k.poly([
            Offset(x - 6, y - 2),
            Offset(x + 6, y - 2),
            Offset(x, y + 16),
          ]),
          i.isEven ? c : Palette.cream,
        );
      }
    case DecorKind.lantern:
      k.line(
        const Offset(50, 0),
        const Offset(50, 20),
        Palette.inkSoft,
        width: 1.4,
      );
      k.glow(const Offset(50, 50), 40, Palette.yellow, alpha: .4);
      k.shape(k.oval(const Rect.fromLTWH(26, 20, 48, 60)), c);
      k.shape(
        k.rect(const Rect.fromLTWH(40, 16, 20, 6), radius: 2),
        Palette.woodDark,
      );
    case DecorKind.fishbowl:
      k.groundShadow(const Offset(50, 94), 60);
      final bowl = k.circle(const Offset(50, 60), 32);
      k.wash(bowl, Palette.water, opacity: .6);
      k.shape(
        k.blob(const [
          Offset(40, 60),
          Offset(54, 52),
          Offset(62, 60),
          Offset(54, 68),
        ]),
        c,
      );
      k.shape(
        k.poly(const [Offset(40, 60), Offset(30, 52), Offset(30, 68)]),
        c,
      );
      k.outline(bowl, Palette.inkSoft, width: 1.6);
    case DecorKind.rockingHorse:
      k.groundShadow(const Offset(50, 94), 80);
      k.curve(
        const [Offset(10, 80), Offset(50, 96), Offset(90, 80)],
        Palette.woodDark,
        width: 5,
      );
      k.shape(k.rect(const Rect.fromLTWH(26, 48, 46, 20), radius: 9), c);
      k.shape(
        k.blob(const [
          Offset(62, 52),
          Offset(76, 22),
          Offset(90, 26),
          Offset(84, 40),
          Offset(72, 56),
        ]),
        c,
      );
      k.line(
        const Offset(32, 66),
        const Offset(26, 86),
        Palette.woodDark,
        width: 4,
      );
      k.line(
        const Offset(66, 66),
        const Offset(72, 86),
        Palette.woodDark,
        width: 4,
      );
      k.dot(const Offset(82, 30), 2, Palette.ink);
  }
}

void _bloom(Sketch k, Offset c, Color petal) {
  for (var i = 0; i < 5; i++) {
    final a = i * 2 * math.pi / 5;
    k.shape(
      k.circle(c + Offset(math.cos(a), math.sin(a)) * 4, 3.4),
      petal,
      width: .8,
    );
  }
  k.dot(c, 2.2, Palette.yellow);
}
