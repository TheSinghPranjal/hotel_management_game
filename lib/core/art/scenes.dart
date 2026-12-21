import 'dart:ui' as ui;

import 'package:flutter/rendering.dart';

import '../../features/decoration/data/decor_catalog.dart';
import 'furniture_painter.dart';
import 'palette.dart';
import 'sketch.dart';

/// All scenes are designed on a 1600×900 (16:9) canvas.
const double kSceneW = 1600;
const double kSceneH = 900;

/// Base class: scales the 1600×900 design onto the given (16:9) size.
abstract class ScenePainter extends CustomPainter {
  const ScenePainter({this.seed = 5, super.repaint});
  final int seed;

  void draw(Sketch k);

  @override
  void paint(Canvas canvas, Size size) {
    canvas.save();
    canvas.scale(size.width / kSceneW, size.height / kSceneH);
    canvas.clipRect(const Rect.fromLTWH(0, 0, kSceneW, kSceneH));
    draw(Sketch(canvas, seed: seed, scale: 1.6));
    canvas.restore();
  }
}

// ------------------------------------------------------------ shared pieces

void interior(
  Sketch k, {
  Color wall = Palette.wall,
  Color floor = Palette.woodLight,
  double floorY = 640,
  bool tiles = false,
}) {
  final c = k.canvas;
  c.drawRect(
    const Rect.fromLTWH(0, 0, kSceneW, kSceneH),
    Paint()..color = Palette.paper,
  );
  final w = k.rect(
    Rect.fromLTWH(-10, -10, kSceneW + 20, floorY + 10),
    radius: 0,
    wobble: 0,
  );
  k.wash(w, wall);
  k.hatch(w, Palette.pencil(wall), spacing: 26, angle: 1.57, opacity: .08);
  // wainscot
  final wain = k.rect(
    Rect.fromLTWH(-10, floorY - 130, kSceneW + 20, 130),
    radius: 0,
    wobble: .6,
  );
  k.wash(wain, Palette.darken(wall, .04));
  k.line(
    Offset(0, floorY - 130),
    Offset(kSceneW, floorY - 130),
    Palette.pencil(wall),
    width: 2,
  );
  final f = k.rect(
    Rect.fromLTWH(-10, floorY, kSceneW + 20, kSceneH - floorY + 10),
    radius: 0,
    wobble: 0,
  );
  k.wash(f, floor);
  if (tiles) {
    for (var x = 0.0; x < kSceneW; x += 110) {
      k.line(
        Offset(x, floorY),
        Offset(x - 60, kSceneH),
        Palette.pencil(floor),
        width: 1,
        opacity: .35,
      );
    }
    for (var y = floorY + 50; y < kSceneH; y += 60) {
      k.line(
        Offset(0, y),
        Offset(kSceneW, y),
        Palette.pencil(floor),
        width: 1,
        opacity: .3,
      );
    }
  } else {
    for (var y = floorY + 34; y < kSceneH; y += 36) {
      k.line(
        Offset(0, y),
        Offset(kSceneW, y + 3),
        Palette.pencil(floor),
        width: 1,
        opacity: .35,
      );
    }
    k.hatch(f, Palette.woodDark, spacing: 14, angle: 0.05, opacity: .06);
  }
  k.line(
    Offset(0, floorY),
    Offset(kSceneW, floorY),
    Palette.woodDark,
    width: 3,
  );
}

void window(
  Sketch k,
  Rect r, {
  Color sky = Palette.sky,
  Color? curtain,
  bool night = false,
}) {
  k.shadow(k.rect(r, radius: 10), blur: 6);
  k.shape(k.rect(r.inflate(10), radius: 12), Palette.cream);
  final glass = k.rect(r, radius: 8);
  k.wash(glass, night ? Palette.night : sky);
  k.canvas.save();
  k.canvas.clipPath(glass);
  k.shape(
    k.blob([
      Offset(r.left - 10, r.bottom),
      Offset(r.left + r.width * .3, r.bottom - r.height * .35),
      Offset(r.center.dx, r.bottom - r.height * .2),
      Offset(r.right - r.width * .2, r.bottom - r.height * .42),
      Offset(r.right + 10, r.bottom),
    ]),
    Palette.garden,
  );
  k.shape(
    k.oval(
      Rect.fromCenter(
        center: Offset(r.left + r.width * .3, r.top + r.height * .3),
        width: r.width * .3,
        height: r.height * .14,
      ),
    ),
    Palette.cream,
    opacity: .9,
  );
  k.canvas.restore();
  k.line(
    Offset(r.center.dx, r.top),
    Offset(r.center.dx, r.bottom),
    Palette.cream,
    width: 6,
  );
  k.line(
    Offset(r.left, r.center.dy),
    Offset(r.right, r.center.dy),
    Palette.cream,
    width: 6,
  );
  if (curtain != null) {
    for (final left in [true, false]) {
      final x = left ? r.left - 26 : r.right - 30;
      k.shape(
        k.blob([
          Offset(x, r.top - 20),
          Offset(x + 56, r.top - 20),
          Offset(x + 40, r.center.dy),
          Offset(x + 56, r.bottom + 30),
          Offset(x, r.bottom + 30),
        ]),
        curtain,
      );
    }
    k.shape(
      k.rect(
        Rect.fromLTWH(r.left - 40, r.top - 32, r.width + 80, 12),
        radius: 6,
      ),
      Palette.woodDark,
    );
  }
}

void picture(Sketch k, Rect r, Color hill) {
  k.shadow(k.rect(r), blur: 5);
  k.shape(k.rect(r, radius: 4), Palette.wood);
  final inner = r.deflate(12);
  k.shape(k.rect(inner, radius: 2), Palette.sky);
  k.shape(
    k.blob([
      inner.bottomLeft,
      Offset(inner.left + inner.width * .35, inner.top + inner.height * .4),
      Offset(inner.center.dx, inner.bottom - inner.height * .3),
      Offset(inner.right - inner.width * .25, inner.top + inner.height * .35),
      inner.bottomRight,
    ]),
    hill,
  );
}

void rug(Sketch k, Rect r, Color c) {
  k.shape(k.oval(r), c);
  k.outline(k.oval(r.deflate(r.height * .18)), Palette.cream, width: 3);
}

void elevator(Sketch k, Rect r, {double open = 0}) {
  k.shape(k.rect(r.inflate(14), radius: 10), Palette.woodDark);
  final inside = k.rect(r, radius: 4);
  k.wash(inside, Palette.yellow);
  final half = r.width / 2 * (1 - open);
  k.shape(
    k.rect(Rect.fromLTWH(r.left, r.top, half, r.height), radius: 2),
    const Color(0xFFC9C3BC),
  );
  k.shape(
    k.rect(Rect.fromLTWH(r.right - half, r.top, half, r.height), radius: 2),
    const Color(0xFFC9C3BC),
  );
  k.shape(
    k.rect(Rect.fromLTWH(r.right + 26, r.center.dy - 30, 26, 60), radius: 6),
    Palette.cream,
  );
  k.dot(Offset(r.right + 39, r.center.dy - 12), 6, Palette.accent);
  k.dot(Offset(r.right + 39, r.center.dy + 12), 6, Palette.garden);
  k.shape(
    k.rect(Rect.fromLTWH(r.center.dx - 40, r.top - 52, 80, 28), radius: 8),
    Palette.ink,
  );
}

void sky(Sketch k, Color top, Color bottom, {double h = kSceneH}) {
  k.canvas.drawRect(
    Rect.fromLTWH(0, 0, kSceneW, h),
    Paint()
      ..shader = ui.Gradient.linear(Offset.zero, Offset(0, h), [top, bottom]),
  );
  for (final (x, y, w) in const [
    (220.0, 110.0, 220.0),
    (900.0, 70.0, 260.0),
    (1340.0, 140.0, 200.0),
  ]) {
    final cl = k.blob([
      Offset(x - w / 2, y + 20),
      Offset(x - w / 3, y - 18),
      Offset(x, y - 30),
      Offset(x + w / 3, y - 16),
      Offset(x + w / 2, y + 20),
    ]);
    k.wash(cl, Palette.cream, opacity: .85);
  }
}

void tree(
  Sketch k,
  Offset base,
  double h, {
  Color leaf = Palette.garden,
  bool pine = false,
}) {
  k.groundShadow(base, h * .5);
  k.shape(
    k.rect(
      Rect.fromLTWH(base.dx - h * .05, base.dy - h * .45, h * .1, h * .45),
      radius: 4,
    ),
    Palette.wood,
  );
  if (pine) {
    for (var i = 0; i < 3; i++) {
      final y = base.dy - h * (.3 + i * .22);
      final w = h * (.5 - i * .12);
      k.shape(
        k.poly([
          Offset(base.dx - w / 2, y),
          Offset(base.dx + w / 2, y),
          Offset(base.dx, y - h * .34),
        ]),
        Palette.darken(leaf, i * .03),
      );
    }
    return;
  }
  final top = base.dy - h * .65;
  k.shape(
    k.blob([
      Offset(base.dx - h * .34, top + h * .1),
      Offset(base.dx - h * .3, top - h * .2),
      Offset(base.dx, top - h * .34),
      Offset(base.dx + h * .3, top - h * .2),
      Offset(base.dx + h * .36, top + h * .12),
      Offset(base.dx, top + h * .26),
    ]),
    leaf,
  );
  k.hatch(
    k.circle(Offset(base.dx, top - h * .02), h * .26),
    Palette.pencil(leaf),
    spacing: 9,
    opacity: .15,
  );
}

void bush(Sketch k, Offset c, double r, Color leaf, {Color? flower}) {
  k.shape(
    k.blob([
      c + Offset(-r, 0),
      c + Offset(-r * .7, -r * .7),
      c + Offset(0, -r),
      c + Offset(r * .7, -r * .7),
      c + Offset(r, 0),
      c + Offset(0, r * .25),
    ]),
    leaf,
  );
  if (flower != null) {
    for (var i = 0; i < 5; i++) {
      k.dot(
        c + Offset(-r * .6 + i * r * .3, -r * .4 + (i.isEven ? 0 : r * .25)),
        r * .1,
        flower,
      );
    }
  }
}

// -------------------------------------------------------------------- scenes

class LobbyPainter extends ScenePainter {
  const LobbyPainter({
    this.level = 0,
    this.accent = Palette.accent,
    this.wall = Palette.wall,
  });
  final int level;
  final Color accent;
  final Color wall;

  @override
  void draw(Sketch k) {
    interior(k, wall: wall, floor: const Color(0xFFE6CFAF), tiles: true);
    // entrance door (left)
    k.shape(
      k.rect(const Rect.fromLTWH(40, 250, 200, 390), radius: 14),
      Palette.woodDark,
    );
    final glass = k.rect(const Rect.fromLTWH(62, 272, 156, 300), radius: 10);
    k.wash(glass, Palette.sky);
    k.line(
      const Offset(140, 272),
      const Offset(140, 572),
      Palette.cream,
      width: 5,
    );
    k.shape(k.rect(const Rect.fromLTWH(30, 220, 220, 36), radius: 10), accent);
    window(k, const Rect.fromLTWH(330, 130, 220, 200), curtain: accent);
    // key rack + sign behind the desk
    k.shape(k.rect(const Rect.fromLTWH(640, 120, 320, 70), radius: 16), accent);
    final tp = TextPainter(
      text: const TextSpan(
        text: 'RECEPTION',
        style: TextStyle(
          fontSize: 34,
          fontWeight: FontWeight.w800,
          color: Palette.cream,
          letterSpacing: 4,
        ),
      ),
      textDirection: TextDirection.ltr,
    )..layout();
    tp.paint(k.canvas, Offset(800 - tp.width / 2, 155 - tp.height / 2));
    k.shape(
      k.rect(const Rect.fromLTWH(670, 220, 260, 130), radius: 8),
      Palette.wood,
    );
    for (var i = 0; i < 10; i++) {
      final o = Offset(700.0 + (i % 5) * 50, 250.0 + (i ~/ 5) * 55);
      k.dot(o, 5, Palette.woodDark);
      k.line(o, o + const Offset(0, 18), Palette.gold, width: 3);
    }
    if (level >= 3) {
      k.glow(const Offset(800, 60), 200, Palette.yellow, alpha: .4);
      for (var i = 0; i < 5; i++) {
        k.line(
          Offset(740.0 + i * 30, 0),
          Offset(740.0 + i * 30, 50.0 + (i % 2) * 14),
          Palette.gold,
          width: 2,
        );
        k.shape(
          k.blob([
            Offset(732.0 + i * 30, 50.0 + (i % 2) * 14),
            Offset(748.0 + i * 30, 50.0 + (i % 2) * 14),
            Offset(740.0 + i * 30, 70.0 + (i % 2) * 14),
          ]),
          Palette.yellow,
        );
      }
    }
    // desk
    final desk = k.rect(const Rect.fromLTWH(560, 440, 480, 210), radius: 12);
    k.shadow(desk, blur: 10);
    k.shape(desk, level >= 2 ? Palette.woodDark : Palette.wood);
    k.shape(
      k.rect(const Rect.fromLTWH(540, 420, 520, 36), radius: 10),
      level >= 2 ? Palette.wood : Palette.woodLight,
    );
    if (level >= 2) {
      for (var i = 0; i < 4; i++) {
        k.outline(
          k.rect(Rect.fromLTWH(590.0 + i * 112, 480, 90, 140), radius: 10),
          Palette.woodLight,
          width: 2,
        );
      }
    } else {
      k.hatch(desk, Palette.woodDark, spacing: 16, angle: 1.4, opacity: .12);
    }
    // bell
    k.shape(k.oval(const Rect.fromLTWH(966, 404, 50, 14)), Palette.woodDark);
    k.shape(
      k.blob(const [Offset(970, 408), Offset(991, 380), Offset(1012, 408)]),
      Palette.gold,
    );
    if (level >= 1) {
      drawLamp(k, const Offset(600, 420), 90, Palette.yellow);
      k.shape(
        k.blob(const [
          Offset(1030, 420),
          Offset(1040, 380),
          Offset(1060, 380),
          Offset(1068, 420),
        ]),
        Palette.sky,
      );
      for (final o in const [
        Offset(1040, 366),
        Offset(1054, 356),
        Offset(1064, 370),
      ]) {
        k.shape(k.circle(o, 9), Palette.accent, width: 1);
      }
    }
    // sofa + plants
    drawDecorAt(
      k,
      const Rect.fromLTWH(250, 520, 240, 190),
      (kk) => drawDecor(kk, DecorKind.sofa, Palette.lavender),
    );
    drawPlant(k, const Offset(510, 660), 150);
    drawPlant(k, const Offset(1150, 660), 130, pot: Palette.sky);
    // info board
    k.shape(
      k.rect(const Rect.fromLTWH(1080, 170, 130, 170), radius: 8),
      Palette.woodLight,
    );
    k.shape(
      k.rect(const Rect.fromLTWH(1094, 186, 102, 138), radius: 4),
      Palette.cream,
    );
    for (var i = 0; i < 4; i++) {
      k.line(
        Offset(1104, 210.0 + i * 28),
        Offset(1180, 210.0 + i * 28),
        Palette.inkSoft,
        width: 2,
        opacity: .5,
      );
    }
    elevator(k, const Rect.fromLTWH(1310, 250, 170, 390));
    rug(
      k,
      Rect.fromLTWH(560, 710, 480, 120),
      level >= 3 ? Palette.accent : Palette.garden,
    );
  }

  @override
  bool shouldRepaint(LobbyPainter old) =>
      old.level != level || old.accent != accent || old.wall != wall;
}

void drawDecorAt(Sketch k, Rect r, void Function(Sketch) f) {
  k.canvas.save();
  k.canvas.translate(r.left, r.top);
  k.canvas.scale(r.width / 100, r.height / 100);
  f(Sketch(k.canvas, seed: r.left.toInt()));
  k.canvas.restore();
}
