import 'dart:math' as math;

import 'package:flutter/rendering.dart';

import '../engine/enums.dart';
import 'palette.dart';
import 'sketch.dart';

/// Draws any [ItemType] in a 100×100 design box on a transparent background.
class ItemPainter extends CustomPainter {
  const ItemPainter(this.item, {this.tint, this.dim = false});

  final ItemType item;
  final Color? tint;
  final bool dim;

  @override
  void paint(Canvas canvas, Size size) {
    final s = math.min(size.width, size.height) / 100;
    canvas.save();
    canvas.translate((size.width - 100 * s) / 2, (size.height - 100 * s) / 2);
    canvas.scale(s);
    final k = Sketch(canvas, seed: item.index * 7 + 3);
    if (dim) {
      canvas.saveLayer(
        const Rect.fromLTWH(0, 0, 100, 100),
        Paint()..color = const Color(0x88FFFFFF),
      );
    }
    drawItem(k, item, tint: tint);
    if (dim) canvas.restore();
    canvas.restore();
  }

  @override
  bool shouldRepaint(ItemPainter old) =>
      old.item != item || old.tint != tint || old.dim != dim;
}

// ---------------------------------------------------------------- helpers

void _folded(Sketch k, Color c, {bool dirty = false, double h = 30}) {
  k.groundShadow(const Offset(50, 80), 70);
  for (var i = 0; i < 2; i++) {
    final y = 46.0 + i * (h / 2) - (i * 4);
    k.shape(
      k.rect(Rect.fromLTWH(16, y, 68, h / 1.6), radius: 7),
      i == 0 ? Palette.darken(c, .04) : c,
    );
  }
  k.line(
    const Offset(24, 56),
    const Offset(76, 56),
    Palette.pencil(c),
    width: 1,
    opacity: .5,
  );
  k.shape(
    k.rect(const Rect.fromLTWH(16, 64, 68, 6), radius: 2),
    Palette.lighten(c, .06),
  );
  if (dirty) {
    for (final o in const [Offset(34, 52), Offset(60, 60), Offset(50, 48)]) {
      k.canvas.drawCircle(o, 4, Paint()..color = const Color(0x55806040));
    }
  }
}

void _bottle(Sketch k, Color c, {Color? cap}) {
  k.groundShadow(const Offset(50, 88), 40);
  k.shape(k.rect(const Rect.fromLTWH(32, 34, 36, 52), radius: 10), c);
  k.shape(
    k.rect(const Rect.fromLTWH(42, 22, 16, 14), radius: 3),
    Palette.lighten(c, .1),
  );
  k.shape(
    k.rect(const Rect.fromLTWH(40, 14, 20, 10), radius: 3),
    cap ?? Palette.accent,
  );
  k.shape(
    k.rect(const Rect.fromLTWH(36, 52, 28, 18), radius: 4),
    Palette.cream,
  );
}

void _glass(Sketch k, Color drink, {bool straw = true}) {
  k.groundShadow(const Offset(50, 88), 40);
  final glass = k.poly(const [
    Offset(32, 24),
    Offset(68, 24),
    Offset(63, 86),
    Offset(37, 86),
  ]);
  k.wash(glass, const Color(0xFFEAF5F8), opacity: .7);
  final fill = k.poly(const [
    Offset(34.5, 40),
    Offset(65.5, 40),
    Offset(63, 84),
    Offset(37, 84),
  ]);
  k.wash(fill, drink);
  k.outline(glass, Palette.inkSoft, width: 1.6);
  if (straw) {
    k.line(
      const Offset(56, 40),
      const Offset(66, 10),
      Palette.accent,
      width: 3.2,
    );
  }
  k.sparkle(const Offset(40, 50), 3, const Color(0xFFFFFFFF), opacity: .8);
}

void _plate(Sketch k, {double y = 66}) {
  k.groundShadow(Offset(50, y + 12), 80);
  k.shape(k.oval(Rect.fromLTWH(10, y - 10, 80, 24)), Palette.cream);
  k.outline(k.oval(Rect.fromLTWH(20, y - 6, 60, 16)), Palette.sky, width: 1.2);
}

void _cup(Sketch k, Color drink, {bool steam = true}) {
  k.groundShadow(const Offset(48, 86), 56);
  k.shape(k.oval(const Rect.fromLTWH(18, 76, 64, 14)), Palette.cream);
  k.outline(
    k.blob(const [
      Offset(68, 48),
      Offset(82, 52),
      Offset(80, 66),
      Offset(68, 68),
    ]),
    Palette.accent,
    width: 3,
  );
  k.shape(
    k.poly(const [
      Offset(26, 42),
      Offset(72, 42),
      Offset(66, 80),
      Offset(32, 80),
    ]),
    Palette.accent,
  );
  k.shape(k.oval(const Rect.fromLTWH(26, 37, 46, 10)), drink);
  if (steam) {
    for (final x in const [40.0, 52.0]) {
      k.curve(
        [Offset(x, 32), Offset(x - 5, 22), Offset(x + 3, 14), Offset(x - 2, 4)],
        Palette.inkSoft,
        width: 1.4,
        opacity: .5,
      );
    }
  }
}

void _box(Sketch k, Color c, {Color? lid, Color? ribbon}) {
  k.groundShadow(const Offset(50, 88), 76);
  k.shape(k.rect(const Rect.fromLTWH(16, 40, 68, 46), radius: 5), c);
  k.shape(
    k.rect(const Rect.fromLTWH(12, 30, 76, 14), radius: 4),
    lid ?? Palette.darken(c, .05),
  );
  if (ribbon != null) {
    k.shape(k.rect(const Rect.fromLTWH(44, 30, 12, 56), radius: 2), ribbon);
  }
}

void _flowerHead(Sketch k, Offset c, Color petal, {double r = 7}) {
  for (var i = 0; i < 5; i++) {
    final a = i * 2 * math.pi / 5;
    k.shape(
      k.circle(c + Offset(math.cos(a), math.sin(a)) * r * .9, r * .75),
      petal,
      width: 1,
    );
  }
  k.shape(k.circle(c, r * .5), Palette.yellow, width: 1);
}

/// Shared entry point (also used inside scenes).
void drawItem(Sketch k, ItemType item, {Color? tint}) {
  switch (item) {
    case ItemType.towel:
      _folded(k, tint ?? Palette.sky);
    case ItemType.sheet:
      _folded(k, tint ?? Palette.cream, h: 24);
    case ItemType.dirtyTowel:
      _folded(k, const Color(0xFFC9C0B4), dirty: true);
    case ItemType.dirtySheet:
      _folded(k, const Color(0xFFD9D0C2), dirty: true, h: 24);
    case ItemType.soap:
      k.groundShadow(const Offset(50, 78), 70);
      k.shape(
        k.rect(const Rect.fromLTWH(18, 46, 64, 30), radius: 13),
        tint ?? Palette.rose,
      );
      for (final o in const [Offset(30, 38), Offset(44, 32), Offset(58, 38)]) {
        k.outline(k.circle(o, 6), Palette.sky, width: 1.4);
      }
    case ItemType.toiletPaper:
      k.groundShadow(const Offset(50, 86), 60);
      k.shape(
        k.rect(const Rect.fromLTWH(22, 30, 46, 56), radius: 10),
        Palette.cream,
      );
      k.shape(
        k.oval(const Rect.fromLTWH(52, 30, 30, 56)),
        const Color(0xFFFFFFFF),
      );
      k.shape(k.oval(const Rect.fromLTWH(61, 48, 12, 20)), Palette.woodLight);
    case ItemType.water:
      _bottle(k, const Color(0xFFCFE7EF), cap: Palette.blue);
    case ItemType.milk:
      k.groundShadow(const Offset(50, 88), 50);
      k.shape(
        k.rect(const Rect.fromLTWH(30, 34, 40, 52), radius: 4),
        Palette.cream,
      );
      k.shape(
        k.poly(const [Offset(30, 34), Offset(50, 16), Offset(70, 34)]),
        Palette.sky,
      );
      k.shape(
        k.rect(const Rect.fromLTWH(34, 50, 32, 16), radius: 3),
        Palette.sky,
      );
    case ItemType.cookies:
      _plate(k, y: 70);
      for (final o in const [Offset(36, 58), Offset(62, 58), Offset(50, 48)]) {
        k.shape(k.circle(o, 13), const Color(0xFFD9A86C));
        for (var i = 0; i < 3; i++) {
          k.dot(
            o + Offset(-4.0 + i * 4, i.isEven ? -3 : 3),
            1.8,
            Palette.woodDark,
          );
        }
      }
    case ItemType.fruit:
      k.groundShadow(const Offset(50, 86), 66);
      k.shape(k.circle(const Offset(38, 62), 18), const Color(0xFFE5806E));
      k.shape(k.circle(const Offset(62, 64), 16), const Color(0xFFF2B65E));
      k.shape(k.oval(const Rect.fromLTWH(30, 30, 16, 9)), Palette.leaf);
      k.line(
        const Offset(38, 44),
        const Offset(40, 36),
        Palette.woodDark,
        width: 2,
      );
    case ItemType.extraPillow:
    case ItemType.pillow:
      k.groundShadow(const Offset(50, 82), 80);
      k.shape(
        k.blob(const [
          Offset(12, 40),
          Offset(50, 34),
          Offset(88, 40),
          Offset(84, 74),
          Offset(50, 80),
          Offset(16, 74),
        ]),
        tint ?? const Color(0xFFFFFFFF),
      );
      k.curve(
        const [Offset(30, 50), Offset(50, 56), Offset(70, 50)],
        Palette.lavender,
        width: 1.4,
      );
    case ItemType.blanket:
      _folded(k, tint ?? Palette.lavender, h: 34);
      for (var i = 0; i < 4; i++) {
        k.line(
          Offset(24.0 + i * 14, 44),
          Offset(24.0 + i * 14, 70),
          Palette.cream,
          width: 1.4,
          opacity: .7,
        );
      }
    case ItemType.babyCot:
      k.groundShadow(const Offset(50, 88), 80);
      k.shape(
        k.rect(const Rect.fromLTWH(14, 44, 72, 34), radius: 6),
        Palette.woodLight,
      );
      for (var i = 0; i < 7; i++) {
        k.line(
          Offset(20.0 + i * 10, 46),
          Offset(20.0 + i * 10, 76),
          Palette.woodDark,
          width: 1.6,
        );
      }
      k.shape(
        k.rect(const Rect.fromLTWH(10, 38, 80, 8), radius: 4),
        Palette.wood,
      );
      k.line(
        const Offset(20, 78),
        const Offset(16, 88),
        Palette.woodDark,
        width: 3,
      );
      k.line(
        const Offset(80, 78),
        const Offset(84, 88),
        Palette.woodDark,
        width: 3,
      );
    case ItemType.toys:
      k.groundShadow(const Offset(50, 88), 80);
      k.shape(k.circle(const Offset(66, 64), 18), Palette.accent);
      k.curve(
        const [Offset(50, 60), Offset(66, 54), Offset(82, 62)],
        Palette.cream,
        width: 2,
      );
      k.shape(
        k.rect(const Rect.fromLTWH(16, 56, 26, 26), radius: 3),
        Palette.sky,
      );
      k.shape(
        k.rect(const Rect.fromLTWH(22, 34, 22, 22), radius: 3),
        Palette.yellow,
      );
    case ItemType.juice:
      _glass(k, tint ?? const Color(0xFFF3B45A));
    case ItemType.sandwich:
      _plate(k);
      k.shape(
        k.poly(const [Offset(20, 60), Offset(80, 60), Offset(50, 26)]),
        const Color(0xFFEBCB94),
      );
      k.shape(
        k.poly(const [
          Offset(22, 62),
          Offset(78, 62),
          Offset(76, 56),
          Offset(24, 56),
        ]),
        Palette.leaf,
      );
      k.shape(
        k.poly(const [
          Offset(20, 68),
          Offset(80, 68),
          Offset(78, 62),
          Offset(22, 62),
        ]),
        const Color(0xFFEBCB94),
      );
    case ItemType.fruitBasket:
      k.groundShadow(const Offset(50, 88), 84);
      for (final (o, c) in const [
        (Offset(34, 48), Color(0xFFE5806E)),
        (Offset(52, 42), Color(0xFFF2B65E)),
        (Offset(68, 50), Color(0xFFAAC497)),
      ]) {
        k.shape(k.circle(o, 13), c);
      }
      k.shape(
        k.blob(const [
          Offset(12, 54),
          Offset(88, 54),
          Offset(78, 86),
          Offset(22, 86),
        ]),
        Palette.woodLight,
      );
      k.hatch(
        k.rect(const Rect.fromLTWH(16, 56, 68, 28)),
        Palette.woodDark,
        spacing: 6,
      );
      k.shape(k.circle(const Offset(50, 60), 5), Palette.accent);
    case ItemType.breakfastTray:
      k.groundShadow(const Offset(50, 86), 90);
      k.shape(
        k.rect(const Rect.fromLTWH(8, 56, 84, 26), radius: 6),
        Palette.wood,
      );
      k.shape(k.oval(const Rect.fromLTWH(14, 50, 40, 14)), Palette.cream);
      k.shape(
        k.oval(const Rect.fromLTWH(20, 46, 28, 10)),
        const Color(0xFFEBCB94),
      );
      k.shape(
        k.rect(const Rect.fromLTWH(60, 28, 18, 32), radius: 3),
        const Color(0xFFF3B45A),
      );
      k.shape(k.circle(const Offset(48, 46), 7), const Color(0xFFE5806E));
    case ItemType.pancakes:
      _plate(k, y: 72);
      for (var i = 0; i < 3; i++) {
        k.shape(
          k.oval(Rect.fromLTWH(22, 56.0 - i * 9, 56, 16)),
          const Color(0xFFE2B06A),
        );
      }
      k.shape(
        k.blob(const [
          Offset(34, 36),
          Offset(66, 36),
          Offset(62, 46),
          Offset(40, 46),
        ]),
        const Color(0xFFB9783A),
      );
      k.shape(
        k.rect(const Rect.fromLTWH(44, 28, 12, 8), radius: 2),
        Palette.yellow,
      );
    case ItemType.eggs:
      _plate(k, y: 66);
      for (final x in const [36.0, 64.0]) {
        k.shape(
          k.blob([
            Offset(x - 16, 62),
            Offset(x, 50),
            Offset(x + 16, 62),
            Offset(x, 72),
          ]),
          const Color(0xFFFFFFFF),
        );
        k.shape(k.circle(Offset(x, 61), 6.5), const Color(0xFFF2B65E));
      }
    case ItemType.bread:
      _plate(k, y: 72);
      k.shape(
        k.blob(const [
          Offset(24, 64),
          Offset(26, 34),
          Offset(50, 26),
          Offset(74, 34),
          Offset(76, 64),
        ]),
        const Color(0xFFD9A86C),
      );
      k.shape(
        k.blob(const [
          Offset(30, 60),
          Offset(32, 38),
          Offset(50, 32),
          Offset(68, 38),
          Offset(70, 60),
        ]),
        const Color(0xFFF2DCB2),
      );
    case ItemType.cereal:
    case ItemType.bowl:
      k.groundShadow(const Offset(50, 86), 76);
      if (item == ItemType.cereal) {
        for (var i = 0; i < 9; i++) {
          k.shape(
            k.circle(Offset(28.0 + (i % 5) * 11, 46.0 - (i ~/ 5) * 6), 5),
            const Color(0xFFE2B06A),
            width: 1,
          );
        }
      }
      k.shape(
        k.blob(const [
          Offset(14, 48),
          Offset(86, 48),
          Offset(72, 82),
          Offset(28, 82),
        ]),
        Palette.sky,
      );
      k.outline(
        k.oval(const Rect.fromLTWH(14, 42, 72, 12)),
        Palette.pencil(Palette.sky),
        width: 1.4,
      );
    case ItemType.coffee:
      _cup(k, const Color(0xFF8A5A3C));
    case ItemType.tea:
      _cup(k, const Color(0xFFD9A35A));
    case ItemType.cup:
      _cup(k, Palette.cream, steam: false);
    case ItemType.floatie:
      k.groundShadow(const Offset(50, 86), 70);
      k.shape(k.circle(const Offset(50, 54), 30), Palette.accent);
      k.shape(k.circle(const Offset(50, 54), 13), const Color(0xFFEAF5F8));
      for (var i = 0; i < 4; i++) {
        final a = i * math.pi / 2 + .4;
        k.shape(
          k.circle(
            const Offset(50, 54) + Offset(math.cos(a), math.sin(a)) * 22,
            6,
          ),
          Palette.cream,
          width: 1,
        );
      }
    case ItemType.poolToy:
      k.groundShadow(const Offset(50, 86), 70);
      k.shape(
        k.blob(const [
          Offset(20, 70),
          Offset(30, 46),
          Offset(58, 44),
          Offset(80, 58),
          Offset(74, 76),
          Offset(30, 80),
        ]),
        Palette.yellow,
      );
      k.shape(k.circle(const Offset(68, 40), 14), Palette.yellow);
      k.shape(
        k.poly(const [Offset(80, 40), Offset(94, 44), Offset(80, 48)]),
        const Color(0xFFF0A04B),
      );
      k.dot(const Offset(70, 36), 2.2, Palette.ink);
    case ItemType.umbrella:
      k.line(
        const Offset(50, 30),
        const Offset(50, 92),
        Palette.woodDark,
        width: 3,
      );
      final top = k.blob(const [
        Offset(8, 44),
        Offset(50, 8),
        Offset(92, 44),
        Offset(50, 40),
      ]);
      k.shape(top, tint ?? Palette.accent);
      for (final x in const [30.0, 70.0]) {
        k.curve(
          [Offset(50, 10), Offset(x, 24), Offset(x, 42)],
          Palette.cream,
          width: 2,
          opacity: .8,
        );
      }
    case ItemType.slippers:
      for (final x in const [18.0, 52.0]) {
        k.groundShadow(Offset(x + 15, 84), 34);
        k.shape(
          k.blob([
            Offset(x, 80),
            Offset(x + 2, 40),
            Offset(x + 15, 30),
            Offset(x + 28, 40),
            Offset(x + 30, 80),
          ]),
          Palette.cream,
        );
        k.shape(
          k.blob([
            Offset(x + 1, 54),
            Offset(x + 15, 44),
            Offset(x + 29, 54),
            Offset(x + 29, 64),
            Offset(x + 1, 64),
          ]),
          Palette.lavender,
        );
      }
    case ItemType.spaOil:
      _bottle(k, Palette.lavender, cap: Palette.leaf);
      k.shape(
        k.oval(const Rect.fromLTWH(42, 54, 16, 12)),
        Palette.leaf,
        width: 1,
      );
    case ItemType.soapBottle:
      _bottle(k, Palette.rose, cap: Palette.sky);
      k.line(const Offset(50, 14), const Offset(66, 10), Palette.sky, width: 3);
    case ItemType.candle:
      k.groundShadow(const Offset(50, 88), 50);
      k.glow(const Offset(50, 24), 26, Palette.yellow, alpha: .5);
      k.shape(
        k.rect(const Rect.fromLTWH(34, 40, 32, 46), radius: 5),
        Palette.cream,
      );
      k.shape(
        k.blob(const [
          Offset(50, 10),
          Offset(56, 26),
          Offset(50, 34),
          Offset(44, 26),
        ]),
        const Color(0xFFF2B65E),
      );
      k.line(
        const Offset(50, 34),
        const Offset(50, 40),
        Palette.ink,
        width: 1.4,
      );
    case ItemType.musicBox:
      _box(k, Palette.woodLight, lid: Palette.wood);
      for (final (o, s) in const [
        (Offset(30, 20), 1.0),
        (Offset(62, 12), .8),
      ]) {
        k.dot(o, 5 * s, Palette.night);
        k.line(
          o + Offset(4 * s, 0),
          o + Offset(4 * s, -14 * s),
          Palette.night,
          width: 1.8,
        );
      }
    case ItemType.book:
      k.groundShadow(const Offset(50, 86), 70);
      k.shape(
        k.rect(const Rect.fromLTWH(20, 22, 56, 66), radius: 4),
        tint ?? Palette.accent,
      );
      k.shape(
        k.rect(const Rect.fromLTWH(70, 24, 8, 62), radius: 2),
        Palette.cream,
      );
      k.shape(k.star(const Offset(46, 50), 12), Palette.yellow);
    case ItemType.blocks:
      k.groundShadow(const Offset(50, 88), 80);
      k.shape(
        k.rect(const Rect.fromLTWH(14, 56, 30, 30), radius: 3),
        Palette.sky,
      );
      k.shape(
        k.rect(const Rect.fromLTWH(48, 56, 30, 30), radius: 3),
        Palette.garden,
      );
      k.shape(
        k.rect(const Rect.fromLTWH(30, 24, 30, 30), radius: 3),
        Palette.yellow,
      );
      _label(k, 'A', const Offset(45, 39));
      _label(k, 'B', const Offset(29, 71));
      _label(k, 'C', const Offset(63, 71));
    case ItemType.ball:
      k.groundShadow(const Offset(50, 86), 60);
      k.shape(k.circle(const Offset(50, 54), 30), tint ?? Palette.accent);
      k.curve(
        const [Offset(22, 46), Offset(50, 60), Offset(78, 46)],
        Palette.cream,
        width: 4,
      );
      k.curve(
        const [Offset(50, 24), Offset(40, 54), Offset(50, 84)],
        Palette.yellow,
        width: 4,
      );
    case ItemType.crayons:
      for (var i = 0; i < 4; i++) {
        final c = [
          Palette.accent,
          Palette.sky,
          Palette.garden,
          Palette.yellow,
        ][i];
        final x = 22.0 + i * 15;
        k.shape(k.rect(Rect.fromLTWH(x, 34, 12, 52), radius: 3), c);
        k.shape(
          k.poly([Offset(x, 34), Offset(x + 6, 18), Offset(x + 12, 34)]),
          Palette.darken(c, .1),
        );
      }
    case ItemType.flower:
      k.line(
        const Offset(50, 50),
        const Offset(50, 92),
        Palette.leaf,
        width: 3,
      );
      k.shape(k.oval(const Rect.fromLTWH(50, 66, 20, 10)), Palette.leaf);
      _flowerHead(k, const Offset(50, 40), tint ?? Palette.accent, r: 16);
    case ItemType.wateringCan:
      k.groundShadow(const Offset(46, 88), 70);
      k.shape(
        k.rect(const Rect.fromLTWH(22, 40, 46, 44), radius: 8),
        tint ?? Palette.garden,
      );
      k.shape(
        k.poly(const [
          Offset(66, 62),
          Offset(92, 34),
          Offset(96, 40),
          Offset(70, 72),
        ]),
        Palette.garden,
      );
      k.outline(
        k.blob(const [Offset(28, 40), Offset(44, 22), Offset(60, 40)]),
        Palette.pencil(Palette.garden),
        width: 3,
      );
    case ItemType.lantern:
      k.line(
        const Offset(50, 6),
        const Offset(50, 22),
        Palette.inkSoft,
        width: 1.6,
      );
      k.glow(const Offset(50, 54), 34, Palette.yellow, alpha: .45);
      k.shape(
        k.oval(const Rect.fromLTWH(26, 22, 48, 64)),
        tint ?? Palette.accent,
      );
      for (final x in const [38.0, 50.0, 62.0]) {
        k.curve(
          [Offset(x, 24), Offset(x + (x - 50) * .4, 54), Offset(x, 84)],
          Palette.cream,
          width: 1.2,
          opacity: .6,
        );
      }
    case ItemType.balloon:
      k.curve(
        const [Offset(50, 62), Offset(44, 76), Offset(54, 86), Offset(48, 98)],
        Palette.inkSoft,
        width: 1.4,
      );
      k.shape(
        k.oval(const Rect.fromLTWH(26, 8, 48, 56)),
        tint ?? Palette.accent,
      );
      k.sparkle(const Offset(38, 22), 5, const Color(0xFFFFFFFF), opacity: .9);
    case ItemType.cake:
      k.groundShadow(const Offset(50, 88), 84);
      k.shape(
        k.rect(const Rect.fromLTWH(16, 50, 68, 34), radius: 6),
        Palette.rose,
      );
      k.shape(
        k.blob(const [
          Offset(14, 50),
          Offset(86, 50),
          Offset(82, 60),
          Offset(70, 56),
          Offset(56, 62),
          Offset(44, 56),
          Offset(30, 62),
          Offset(18, 56),
        ]),
        Palette.cream,
      );
      k.shape(
        k.rect(const Rect.fromLTWH(46, 28, 8, 22), radius: 2),
        Palette.sky,
      );
      k.shape(
        k.blob(const [
          Offset(50, 16),
          Offset(54, 24),
          Offset(50, 30),
          Offset(46, 24),
        ]),
        const Color(0xFFF2B65E),
      );
      for (final x in const [28.0, 50.0, 72.0]) {
        k.dot(Offset(x, 70), 3, Palette.accent);
      }
    case ItemType.garland:
      k.curve(
        const [Offset(4, 24), Offset(50, 48), Offset(96, 24)],
        Palette.inkSoft,
        width: 1.4,
      );
      for (var i = 0; i < 5; i++) {
        final x = 14.0 + i * 18;
        final y = 24 + 24 * math.sin(math.pi * (x - 4) / 92);
        k.shape(
          k.poly([
            Offset(x - 7, y - 3),
            Offset(x + 7, y - 3),
            Offset(x, y + 16),
          ]),
          [
            Palette.accent,
            Palette.yellow,
            Palette.sky,
            Palette.garden,
            Palette.lavender,
          ][i],
        );
      }
    case ItemType.tablecloth:
      _folded(k, tint ?? Palette.rose, h: 26);
      for (var i = 0; i < 4; i++) {
        k.dot(Offset(26.0 + i * 16, 52), 3, Palette.cream);
      }
    case ItemType.broom:
      k.line(const Offset(70, 8), const Offset(46, 64), Palette.wood, width: 5);
      k.shape(
        k.poly(const [
          Offset(34, 58),
          Offset(58, 68),
          Offset(50, 94),
          Offset(20, 82),
        ]),
        Palette.yellow,
      );
      for (var i = 0; i < 4; i++) {
        k.line(
          Offset(30.0 + i * 6, 66),
          Offset(24.0 + i * 7, 86),
          Palette.darken(Palette.yellow, .2),
          width: 1,
        );
      }
    case ItemType.cloth:
      k.groundShadow(const Offset(50, 84), 70);
      k.shape(
        k.blob(const [
          Offset(16, 44),
          Offset(76, 32),
          Offset(86, 70),
          Offset(24, 82),
        ]),
        tint ?? Palette.yellow,
      );
      k.hatch(
        k.blob(const [
          Offset(16, 44),
          Offset(76, 32),
          Offset(86, 70),
          Offset(24, 82),
        ]),
        Palette.woodDark,
        spacing: 6,
        angle: .5,
      );
    case ItemType.sponge:
      k.groundShadow(const Offset(50, 84), 70);
      k.shape(
        k.rect(const Rect.fromLTWH(18, 46, 64, 32), radius: 8),
        Palette.yellow,
      );
      k.shape(
        k.rect(const Rect.fromLTWH(18, 40, 64, 12), radius: 5),
        Palette.garden,
      );
      for (final o in const [
        Offset(30, 62),
        Offset(48, 68),
        Offset(66, 60),
        Offset(58, 72),
      ]) {
        k.dot(o, 2.6, Palette.darken(Palette.yellow, .15));
      }
      for (final o in const [Offset(28, 28), Offset(44, 20), Offset(64, 30)]) {
        k.outline(k.circle(o, 6), Palette.sky, width: 1.4);
      }
    case ItemType.footBath:
      k.groundShadow(const Offset(50, 88), 86);
      k.shape(
        k.blob(const [
          Offset(10, 50),
          Offset(90, 50),
          Offset(80, 86),
          Offset(20, 86),
        ]),
        Palette.lavender,
      );
      k.shape(k.oval(const Rect.fromLTWH(14, 44, 72, 14)), Palette.water);
      _flowerHead(k, const Offset(40, 50), Palette.rose, r: 5);
    case ItemType.spanner:
      k.canvas.save();
      k.canvas.translate(50, 50);
      k.canvas.rotate(-.7);
      k.shape(
        k.rect(const Rect.fromLTWH(-6, -6, 12, 52), radius: 5),
        Palette.blue,
      );
      k.shape(
        k.blob(const [
          Offset(-16, -14),
          Offset(-6, -30),
          Offset(-4, -16),
          Offset(4, -16),
          Offset(6, -30),
          Offset(16, -14),
          Offset(8, -2),
          Offset(-8, -2),
        ]),
        Palette.blue,
      );
      k.canvas.restore();
    case ItemType.glue:
      _bottle(k, Palette.cream, cap: Palette.accent);
      k.shape(
        k.poly(const [Offset(44, 14), Offset(56, 14), Offset(50, 2)]),
        Palette.accent,
      );
      k.shape(
        k.rect(const Rect.fromLTWH(36, 52, 28, 18), radius: 4),
        Palette.sky,
      );
    case ItemType.oilCan:
      k.groundShadow(const Offset(44, 88), 60);
      k.shape(k.oval(const Rect.fromLTWH(18, 46, 50, 40)), Palette.garden);
      k.shape(
        k.poly(const [
          Offset(56, 56),
          Offset(90, 24),
          Offset(94, 28),
          Offset(64, 64),
        ]),
        Palette.garden,
      );
      k.outline(
        k.blob(const [Offset(20, 60), Offset(8, 52), Offset(12, 76)]),
        Palette.pencil(Palette.garden),
        width: 3,
      );
    case ItemType.bulb:
      k.glow(const Offset(50, 40), 36, Palette.yellow, alpha: .5);
      k.shape(k.circle(const Offset(50, 40), 24), const Color(0xFFFFF6D8));
      k.shape(
        k.rect(const Rect.fromLTWH(38, 62, 24, 22), radius: 3),
        Palette.inkSoft,
      );
      for (var i = 0; i < 3; i++) {
        k.line(
          Offset(38, 67.0 + i * 6),
          Offset(62, 67.0 + i * 6),
          Palette.cream,
          width: 1.2,
        );
      }
      k.curve(
        const [Offset(42, 48), Offset(50, 32), Offset(58, 48)],
        Palette.gold,
        width: 1.6,
      );
    case ItemType.net:
      k.line(
        const Offset(80, 96),
        const Offset(52, 50),
        Palette.wood,
        width: 4,
      );
      final ring = k.oval(const Rect.fromLTWH(10, 8, 50, 46));
      k.wash(ring, Palette.sky, opacity: .3);
      k.hatch(ring, Palette.inkSoft, spacing: 6, angle: .8, opacity: .5);
      k.hatch(ring, Palette.inkSoft, spacing: 6, angle: -.8, opacity: .5);
      k.outline(ring, Palette.accent, width: 3);
    case ItemType.toolbox:
      _box(k, Palette.accent, lid: Palette.darken(Palette.accent, .08));
      k.outline(
        k.rect(const Rect.fromLTWH(36, 16, 28, 18), radius: 6),
        Palette.ink,
        width: 3,
      );
      k.shape(
        k.rect(const Rect.fromLTWH(44, 48, 12, 8), radius: 2),
        Palette.yellow,
      );
    case ItemType.batter:
      k.groundShadow(const Offset(50, 88), 70);
      k.shape(
        k.blob(const [
          Offset(16, 46),
          Offset(84, 46),
          Offset(72, 86),
          Offset(28, 86),
        ]),
        Palette.cream,
      );
      k.shape(
        k.oval(const Rect.fromLTWH(18, 40, 64, 14)),
        const Color(0xFFF2DCA0),
      );
      k.line(
        const Offset(60, 44),
        const Offset(84, 10),
        Palette.wood,
        width: 4,
      );
    case ItemType.pan:
      k.groundShadow(const Offset(42, 80), 70);
      k.line(
        const Offset(70, 62),
        const Offset(98, 54),
        Palette.woodDark,
        width: 7,
      );
      k.shape(
        k.oval(const Rect.fromLTWH(6, 46, 68, 30)),
        const Color(0xFF7C8592),
      );
      k.shape(
        k.oval(const Rect.fromLTWH(12, 48, 56, 20)),
        const Color(0xFF5F6874),
      );
    case ItemType.syrup:
      _bottle(k, const Color(0xFFC88A44), cap: Palette.woodDark);
    case ItemType.plate:
      _plate(k, y: 56);
    case ItemType.juicer:
      k.groundShadow(const Offset(50, 88), 76);
      k.shape(
        k.blob(const [
          Offset(14, 60),
          Offset(86, 60),
          Offset(74, 86),
          Offset(26, 86),
        ]),
        Palette.sky,
      );
      k.shape(
        k.blob(const [Offset(32, 60), Offset(50, 22), Offset(68, 60)]),
        Palette.cream,
      );
      for (var i = 0; i < 3; i++) {
        k.line(
          Offset(42.0 + i * 8, 56),
          Offset(50, 28),
          Palette.inkSoft,
          width: 1,
        );
      }
    case ItemType.glass:
      _glass(k, const Color(0xFFEAF5F8), straw: false);
    case ItemType.filling:
      k.groundShadow(const Offset(50, 84), 76);
      k.shape(
        k.blob(const [
          Offset(14, 56),
          Offset(50, 44),
          Offset(86, 56),
          Offset(80, 70),
          Offset(20, 70),
        ]),
        Palette.leaf,
      );
      k.shape(
        k.oval(const Rect.fromLTWH(22, 52, 56, 12)),
        const Color(0xFFF2C46E),
      );
      k.shape(k.circle(const Offset(36, 50), 8), const Color(0xFFE5806E));
      k.shape(k.circle(const Offset(62, 50), 8), const Color(0xFFE5806E));
    case ItemType.tray:
      k.groundShadow(const Offset(50, 78), 90);
      k.shape(
        k.rect(const Rect.fromLTWH(6, 50, 88, 24), radius: 8),
        Palette.wood,
      );
      k.shape(
        k.rect(const Rect.fromLTWH(14, 54, 72, 14), radius: 5),
        Palette.woodLight,
      );
    case ItemType.toaster:
      k.groundShadow(const Offset(50, 88), 76);
      k.shape(
        k.rect(const Rect.fromLTWH(16, 40, 68, 46), radius: 14),
        Palette.sky,
      );
      k.shape(
        k.rect(const Rect.fromLTWH(30, 30, 14, 14), radius: 2),
        const Color(0xFFE2B06A),
      );
      k.shape(
        k.rect(const Rect.fromLTWH(56, 30, 14, 14), radius: 2),
        const Color(0xFFE2B06A),
      );
      k.shape(
        k.rect(const Rect.fromLTWH(80, 54, 8, 6), radius: 2),
        Palette.ink,
      );
    case ItemType.basket:
    case ItemType.giftBasket:
      k.groundShadow(const Offset(50, 88), 84);
      k.outline(
        k.blob(const [Offset(22, 54), Offset(50, 14), Offset(78, 54)]),
        Palette.woodDark,
        width: 3.5,
      );
      if (item == ItemType.giftBasket) {
        k.shape(k.circle(const Offset(36, 50), 10), const Color(0xFFE5806E));
        k.shape(k.circle(const Offset(58, 48), 10), Palette.yellow);
        k.shape(
          k.rect(const Rect.fromLTWH(46, 34, 14, 18), radius: 2),
          Palette.lavender,
        );
      }
      k.shape(
        k.blob(const [
          Offset(12, 54),
          Offset(88, 54),
          Offset(78, 88),
          Offset(22, 88),
        ]),
        Palette.woodLight,
      );
      k.hatch(
        k.rect(const Rect.fromLTWH(16, 56, 68, 30)),
        Palette.woodDark,
        spacing: 6,
      );
      if (item == ItemType.giftBasket) {
        k.shape(k.circle(const Offset(50, 62), 5), Palette.accent);
      }
    case ItemType.bow:
      k.shape(
        k.blob(const [Offset(50, 50), Offset(14, 26), Offset(10, 70)]),
        Palette.accent,
      );
      k.shape(
        k.blob(const [Offset(50, 50), Offset(86, 26), Offset(90, 70)]),
        Palette.accent,
      );
      k.shape(
        k.circle(const Offset(50, 50), 9),
        Palette.darken(Palette.accent, .08),
      );
      k.shape(
        k.poly(const [Offset(44, 56), Offset(36, 88), Offset(46, 84)]),
        Palette.accent,
      );
      k.shape(
        k.poly(const [Offset(56, 56), Offset(64, 88), Offset(54, 84)]),
        Palette.accent,
      );
    case ItemType.kettle:
      k.groundShadow(const Offset(50, 88), 70);
      k.shape(
        k.blob(const [
          Offset(22, 84),
          Offset(18, 50),
          Offset(50, 34),
          Offset(82, 50),
          Offset(78, 84),
        ]),
        Palette.garden,
      );
      k.shape(
        k.poly(const [
          Offset(76, 58),
          Offset(96, 42),
          Offset(94, 50),
          Offset(78, 70),
        ]),
        Palette.garden,
      );
      k.outline(
        k.blob(const [Offset(34, 38), Offset(50, 18), Offset(66, 38)]),
        Palette.woodDark,
        width: 3,
      );
    case ItemType.teaBag:
      k.line(
        const Offset(50, 40),
        const Offset(64, 8),
        Palette.inkSoft,
        width: 1.2,
      );
      k.shape(
        k.rect(const Rect.fromLTWH(58, 2, 14, 12), radius: 2),
        Palette.accent,
      );
      k.shape(
        k.rect(const Rect.fromLTWH(30, 40, 40, 46), radius: 5),
        const Color(0xFFE8D2A8),
      );
    case ItemType.coffeeMachine:
      k.groundShadow(const Offset(50, 90), 76);
      k.shape(
        k.rect(const Rect.fromLTWH(18, 14, 64, 76), radius: 8),
        const Color(0xFF8E8A98),
      );
      k.shape(
        k.rect(const Rect.fromLTWH(28, 50, 44, 30), radius: 4),
        const Color(0xFF5F6874),
      );
      k.shape(
        k.rect(const Rect.fromLTWH(40, 62, 20, 16), radius: 3),
        Palette.cream,
      );
      k.dot(const Offset(32, 28), 4, Palette.accent);
      k.dot(const Offset(46, 28), 4, Palette.garden);
    case ItemType.egg:
      k.groundShadow(const Offset(50, 88), 50);
      k.shape(
        k.blob(const [
          Offset(50, 14),
          Offset(74, 50),
          Offset(68, 84),
          Offset(32, 84),
          Offset(26, 50),
        ]),
        Palette.cream,
      );
    case ItemType.rubbish:
      k.groundShadow(const Offset(50, 86), 66);
      k.shape(
        k.blob(const [
          Offset(24, 50),
          Offset(40, 30),
          Offset(64, 34),
          Offset(78, 54),
          Offset(66, 80),
          Offset(32, 78),
        ]),
        const Color(0xFFE9E3D6),
      );
      k.curve(
        const [Offset(36, 44), Offset(50, 56), Offset(64, 46)],
        Palette.inkSoft,
        width: 1.2,
      );
      k.curve(
        const [Offset(34, 64), Offset(50, 58), Offset(66, 68)],
        Palette.inkSoft,
        width: 1.2,
      );
    case ItemType.dirtyPlate:
      _plate(k, y: 60);
      for (final o in const [Offset(36, 58), Offset(58, 62), Offset(48, 54)]) {
        k.dot(o, 4, const Color(0x77B9783A));
      }
    case ItemType.key:
      k.shape(k.circle(const Offset(30, 50), 18), tint ?? Palette.gold);
      k.shape(k.circle(const Offset(30, 50), 7), Palette.cream);
      k.shape(
        k.rect(const Rect.fromLTWH(44, 45, 46, 10), radius: 3),
        tint ?? Palette.gold,
      );
      k.shape(
        k.rect(const Rect.fromLTWH(74, 54, 8, 12), radius: 2),
        tint ?? Palette.gold,
      );
      k.shape(
        k.rect(const Rect.fromLTWH(62, 54, 6, 9), radius: 2),
        tint ?? Palette.gold,
      );
    case ItemType.suitcase:
      k.groundShadow(const Offset(50, 92), 80);
      k.outline(
        k.rect(const Rect.fromLTWH(36, 18, 28, 18), radius: 6),
        Palette.ink,
        width: 4,
      );
      k.shape(
        k.rect(const Rect.fromLTWH(14, 30, 72, 58), radius: 9),
        tint ?? Palette.coral,
      );
      k.shape(
        k.rect(const Rect.fromLTWH(14, 52, 72, 8), radius: 2),
        Palette.yellow,
      );
    case ItemType.toiletryBox:
      _box(k, Palette.sky, ribbon: Palette.cream);
      k.shape(
        k.rect(const Rect.fromLTWH(22, 50, 18, 12), radius: 5),
        Palette.rose,
        width: 1,
      );
  }
}

void _label(Sketch k, String t, Offset c) {
  final tp = TextPainter(
    text: TextSpan(
      text: t,
      style: const TextStyle(
        fontSize: 16,
        fontWeight: FontWeight.w800,
        color: Palette.ink,
      ),
    ),
    textDirection: TextDirection.ltr,
  )..layout();
  tp.paint(k.canvas, c - Offset(tp.width / 2, tp.height / 2));
}
