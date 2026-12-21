import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/foundation.dart';

import 'package:flutter/rendering.dart';

import '../../features/decoration/data/decor_catalog.dart';
import '../../features/progression/data/properties.dart';
import 'furniture_painter.dart';
import 'item_painter.dart';
import '../engine/enums.dart';
import 'palette.dart';
import 'scenes.dart';
import 'sketch.dart';

// ------------------------------------------------------------------ rooms

Color roomWall(RoomType t) => switch (t) {
  RoomType.kidsTheme => const Color(0xFFDCE8F0),
  RoomType.vipSuite => const Color(0xFFE6DDEE),
  RoomType.honeymoon => const Color(0xFFF3DCD6),
  RoomType.gardenView => const Color(0xFFDCE6D2),
  RoomType.deluxe => const Color(0xFFEFE2CF),
  _ => Palette.wall,
};

Color roomBlanket(RoomType t) => switch (t) {
  RoomType.kidsTheme => Palette.yellow,
  RoomType.vipSuite => Palette.lavender,
  RoomType.honeymoon => Palette.rose,
  RoomType.family => Palette.garden,
  RoomType.twin => Palette.accent,
  _ => Palette.sky,
};

/// A guest room interior. The bed, towels and toiletries reflect the
/// housekeeping checklist; loose mess is drawn by interactive overlays.
class RoomInteriorPainter extends ScenePainter {
  const RoomInteriorPainter({
    required this.type,
    this.made = true,
    this.pillows = 2,
    this.towelsHung = true,
    this.soap = true,
    this.paper = true,
    this.bathroomClean = true,
    this.roomLevel = 0,
    this.bedLevel = 0,
    this.furnitureLevel = 0,
    this.lightsOn = true,
    this.curtainsOpen = true,
  });

  final RoomType type;
  final bool made;
  final int pillows;
  final bool towelsHung;
  final bool soap;
  final bool paper;
  final bool bathroomClean;
  final int roomLevel;
  final int bedLevel;
  final int furnitureLevel;
  final bool lightsOn;
  final bool curtainsOpen;

  @override
  void draw(Sketch k) {
    final wall = roomWall(type);
    interior(k, wall: wall);
    // bathroom alcove (right)
    final bath = k.rect(const Rect.fromLTWH(1180, 120, 400, 520), radius: 6);
    k.wash(bath, const Color(0xFFE4EEF0));
    for (var y = 140.0; y < 640; y += 46) {
      k.line(
        Offset(1180, y),
        Offset(1580, y),
        Palette.blue,
        width: 1,
        opacity: .25,
      );
    }
    k.outline(bath, Palette.pencil(wall), width: 2.4);
    // sink + mirror
    k.shape(
      k.oval(const Rect.fromLTWH(1240, 180, 120, 150)),
      const Color(0xFFDDEFF4),
    );
    k.outline(
      k.oval(const Rect.fromLTWH(1240, 180, 120, 150)),
      Palette.wood,
      width: 4,
    );
    k.shape(
      k.rect(const Rect.fromLTWH(1230, 380, 140, 40), radius: 10),
      Palette.cream,
    );
    k.shape(
      k.rect(const Rect.fromLTWH(1285, 420, 30, 220), radius: 6),
      Palette.cream,
    );
    k.shape(
      k.rect(const Rect.fromLTWH(1292, 352, 16, 30), radius: 4),
      Palette.inkSoft,
    );
    if (!bathroomClean) {
      for (final o in const [
        Offset(1270, 230),
        Offset(1330, 280),
        Offset(1300, 398),
      ]) {
        k.canvas.drawCircle(o, 14, Paint()..color = const Color(0x40806040));
      }
    }
    // soap
    if (soap) {
      drawItemAt(k, ItemType.soap, const Rect.fromLTWH(1340, 340, 50, 50));
    }
    // towel rail
    k.line(
      const Offset(1420, 250),
      const Offset(1550, 250),
      Palette.inkSoft,
      width: 5,
    );
    if (towelsHung) {
      for (final x in const [1428.0, 1490.0]) {
        k.shape(
          k.rect(Rect.fromLTWH(x, 246, 54, 120), radius: 6),
          roomBlanket(type),
        );
        k.line(
          Offset(x + 4, 340),
          Offset(x + 50, 340),
          Palette.cream,
          width: 3,
        );
      }
    }
    // toilet paper holder
    k.line(
      const Offset(1500, 470),
      const Offset(1550, 470),
      Palette.inkSoft,
      width: 4,
    );
    if (paper) {
      drawItemAt(
        k,
        ItemType.toiletPaper,
        const Rect.fromLTWH(1490, 440, 70, 70),
      );
    }

    // window + curtains
    final night = !lightsOn && !curtainsOpen;
    window(
      k,
      Rect.fromLTWH(
        roomLevel >= 2 ? 330 : 380,
        110,
        roomLevel >= 2 ? 360 : 260,
        230,
      ),
      night: night,
    );
    final cw = curtainsOpen ? 50.0 : 150.0;
    final curtainColor = roomLevel >= 1
        ? Palette.accent
        : Palette.darken(wall, .12);
    for (final left in [true, false]) {
      final x0 = roomLevel >= 2 ? 300.0 : 350.0;
      final x1 = roomLevel >= 2 ? 720.0 : 670.0;
      final x = left ? x0 : x1 - cw;
      k.shape(
        k.blob([
          Offset(x, 90),
          Offset(x + cw, 90),
          Offset(x + cw * .8, 230),
          Offset(x + cw, 380),
          Offset(x, 380),
        ]),
        curtainColor,
      );
    }
    k.shape(
      k.rect(
        Rect.fromLTWH(
          roomLevel >= 2 ? 280 : 330,
          80,
          roomLevel >= 2 ? 460 : 360,
          14,
        ),
        radius: 6,
      ),
      Palette.woodDark,
    );
    if (roomLevel >= 3) {
      picture(k, const Rect.fromLTWH(820, 120, 160, 120), Palette.garden);
      drawPlant(k, const Offset(1110, 640), 160);
    }
    // wardrobe
    k.shape(
      k.rect(const Rect.fromLTWH(40, 200, 200, 440), radius: 8),
      Palette.wood,
    );
    k.line(
      const Offset(140, 210),
      const Offset(140, 630),
      Palette.woodDark,
      width: 2,
    );
    k.dot(const Offset(126, 420), 6, Palette.gold);
    k.dot(const Offset(154, 420), 6, Palette.gold);
    if (type == RoomType.kidsTheme) {
      for (var i = 0; i < 7; i++) {
        k.shape(
          k.star(Offset(300.0 + i * 120, 440.0 + (i % 2) * 30), 16),
          Palette.yellow,
        );
      }
    }
    // bed
    final twin = type == RoomType.twin;
    if (twin) {
      drawBed(
        k,
        const Rect.fromLTWH(300, 470, 380, 170),
        blanket: roomBlanket(type),
        made: made,
        pillows: math.min(pillows, 1),
        style: bedLevel,
      );
      drawBed(
        k,
        const Rect.fromLTWH(720, 470, 380, 170),
        blanket: roomBlanket(type),
        made: made,
        pillows: pillows >= 2 ? 1 : 0,
        style: bedLevel,
      );
    } else {
      final big = type == RoomType.family || type == RoomType.vipSuite;
      drawBed(
        k,
        Rect.fromLTWH(380, big ? 440 : 460, big ? 600 : 520, big ? 200 : 180),
        blanket: roomBlanket(type),
        made: made,
        pillows: pillows,
        style: bedLevel,
      );
    }
    // nightstand + lamp
    if (!twin) {
      k.shape(
        k.rect(const Rect.fromLTWH(250, 520, 100, 120), radius: 6),
        Palette.woodLight,
      );
      drawLamp(k, const Offset(300, 520), 110, Palette.yellow, on: lightsOn);
    }
    if (furnitureLevel >= 1) {
      drawDecorAt(
        k,
        const Rect.fromLTWH(1000, 500, 170, 160),
        (kk) => drawDecor(
          kk,
          furnitureLevel >= 2 ? DecorKind.sofa : DecorKind.armchair,
          Palette.lavender,
        ),
      );
    }
    if (furnitureLevel >= 3) {
      drawDecorAt(
        k,
        const Rect.fromLTWH(870, 230, 140, 160),
        (kk) => drawDecor(kk, DecorKind.shelf, Palette.wood),
      );
    }
    if (roomLevel >= 1) {
      rug(k, const Rect.fromLTWH(420, 700, 520, 120), Palette.accent);
    }
    if (!lightsOn) {
      k.canvas.drawRect(
        const Rect.fromLTWH(0, 0, kSceneW, kSceneH),
        Paint()..color = const Color(0x553A3560),
      );
    }
  }

  @override
  bool shouldRepaint(RoomInteriorPainter o) =>
      o.type != type ||
      o.made != made ||
      o.pillows != pillows ||
      o.towelsHung != towelsHung ||
      o.soap != soap ||
      o.paper != paper ||
      o.bathroomClean != bathroomClean ||
      o.roomLevel != roomLevel ||
      o.bedLevel != bedLevel ||
      o.furnitureLevel != furnitureLevel ||
      o.lightsOn != lightsOn ||
      o.curtainsOpen != curtainsOpen;
}

void drawItemAt(Sketch k, ItemType item, Rect r) {
  k.canvas.save();
  k.canvas.translate(r.left, r.top);
  k.canvas.scale(r.width / 100, r.height / 100);
  drawItem(Sketch(k.canvas, seed: item.index), item);
  k.canvas.restore();
}

/// Hotel corridor for one floor. Doors are interactive widgets on top.
class CorridorPainter extends ScenePainter {
  const CorridorPainter({required this.floor, this.wall = Palette.wall});
  final int floor;
  final Color wall;

  @override
  void draw(Sketch k) {
    interior(
      k,
      wall: Palette.lighten(wall, .02),
      floor: const Color(0xFFC9A98A),
    );
    // carpet runner
    k.shape(
      k.rect(const Rect.fromLTWH(-20, 690, kSceneW + 40, 120), radius: 0),
      Palette.darken(Palette.accent, .02),
    );
    for (var x = 20.0; x < kSceneW; x += 80) {
      k.shape(
        k.poly([
          Offset(x, 750),
          Offset(x + 20, 730),
          Offset(x + 40, 750),
          Offset(x + 20, 770),
        ]),
        Palette.yellow,
        width: 1,
      );
    }
    // wall lamps between doors
    for (var i = 0; i < 5; i++) {
      final x = 90.0 + i * 280;
      k.glow(Offset(x, 230), 120, Palette.yellow, alpha: .3);
      k.shape(
        k.poly([
          Offset(x - 22, 200),
          Offset(x + 22, 200),
          Offset(x + 14, 250),
          Offset(x - 14, 250),
        ]),
        Palette.yellow,
      );
      k.line(Offset(x, 250), Offset(x, 280), Palette.woodDark, width: 4);
    }
    elevator(k, const Rect.fromLTWH(1400, 250, 150, 390));
    final tp = TextPainter(
      text: TextSpan(
        text: 'FLOOR $floor',
        style: const TextStyle(
          fontSize: 30,
          fontWeight: FontWeight.w800,
          color: Palette.cream,
          letterSpacing: 3,
        ),
      ),
      textDirection: TextDirection.ltr,
    )..layout();
    tp.paint(k.canvas, Offset(1475 - tp.width / 2, 212 - tp.height / 2));
  }

  @override
  bool shouldRepaint(CorridorPainter o) => o.floor != floor || o.wall != wall;
}

/// A guest room door (drawn per door widget, 100×200 box).
class DoorPainter extends CustomPainter {
  const DoorPainter({
    required this.number,
    required this.color,
    this.open = 0,
    this.badge,
  });
  final int number;
  final Color color;
  final double open;
  final Color? badge;

  @override
  void paint(Canvas canvas, Size size) {
    canvas.save();
    canvas.scale(size.width / 100, size.height / 200);
    final k = Sketch(canvas, seed: number);
    k.shape(
      k.rect(const Rect.fromLTWH(0, 10, 100, 190), radius: 8),
      Palette.woodDark,
    );
    k.wash(
      k.rect(const Rect.fromLTWH(8, 18, 84, 182), radius: 4),
      const Color(0xFF4A3B33),
    );
    canvas.save();
    canvas.translate(8, 0);
    canvas.transform((Matrix4Lite.perspectiveY(open)).storage);
    final door = k.rect(const Rect.fromLTWH(0, 18, 84, 182), radius: 4);
    k.shape(door, color);
    k.outline(
      k.rect(const Rect.fromLTWH(12, 34, 60, 60), radius: 4),
      Palette.pencil(color),
      width: 1.6,
    );
    k.outline(
      k.rect(const Rect.fromLTWH(12, 108, 60, 76), radius: 4),
      Palette.pencil(color),
      width: 1.6,
    );
    k.dot(const Offset(72, 112), 5, Palette.gold);
    canvas.restore();
    k.shape(
      k.rect(const Rect.fromLTWH(26, 0, 48, 24), radius: 6),
      Palette.cream,
    );
    final tp = TextPainter(
      text: TextSpan(
        text: '$number',
        style: const TextStyle(
          fontSize: 16,
          fontWeight: FontWeight.w800,
          color: Palette.ink,
        ),
      ),
      textDirection: TextDirection.ltr,
    )..layout();
    tp.paint(canvas, Offset(50 - tp.width / 2, 12 - tp.height / 2));
    if (badge != null) k.shape(k.circle(const Offset(88, 30), 9), badge!);
    canvas.restore();
  }

  @override
  bool shouldRepaint(DoorPainter o) =>
      o.number != number ||
      o.color != color ||
      o.open != open ||
      o.badge != badge;
}

/// Minimal perspective helper for the opening door.
class Matrix4Lite {
  Matrix4Lite._(this.storage);
  final Float64List storage;
  static Matrix4Lite perspectiveY(double t) {
    final a = t * 1.25; // up to ~70°
    final c = math.cos(a), s = math.sin(a);
    return Matrix4Lite._(
      Float64List.fromList([
        c,
        0,
        -s,
        -s * .0016,
        0,
        1,
        0,
        0,
        s,
        0,
        c,
        0,
        0,
        0,
        0,
        1,
      ]),
    );
  }
}

// -------------------------------------------------------------- restaurant

class RestaurantPainter extends ScenePainter {
  const RestaurantPainter({
    this.level = 0,
    this.kitchenLevel = 0,
    this.wall = Palette.wall,
  });
  final int level;
  final int kitchenLevel;
  final Color wall;

  @override
  void draw(Sketch k) {
    interior(k, wall: wall, floor: const Color(0xFFD8BC98));
    // kitchen (left third)
    k.wash(
      k.rect(const Rect.fromLTWH(-10, -10, 520, 660), radius: 0),
      const Color(0xFFE9EFE6),
    );
    for (var x = 0.0; x < 510; x += 50) {
      for (var y = 0.0; y < 400; y += 50) {
        k.outline(
          k.rect(Rect.fromLTWH(x + 3, y + 3, 44, 44), radius: 3),
          Palette.sky,
          width: 1,
          opacity: .4,
        );
      }
    }
    k.shape(
      k.rect(const Rect.fromLTWH(20, 420, 470, 230), radius: 8),
      Palette.cream,
    );
    k.shape(
      k.rect(const Rect.fromLTWH(10, 400, 490, 30), radius: 6),
      Palette.woodLight,
    );
    // stove
    k.shape(
      k.rect(const Rect.fromLTWH(60, 440, 180, 190), radius: 8),
      kitchenLevel >= 3 ? Palette.accent : const Color(0xFF9AA2AD),
    );
    k.shape(
      k.rect(const Rect.fromLTWH(80, 500, 140, 100), radius: 8),
      const Color(0xFF5F6874),
    );
    k.glow(const Offset(150, 550), 50, const Color(0xFFF2B65E), alpha: .5);
    // hood & hanging pans
    k.shape(
      k.poly(const [
        Offset(50, 120),
        Offset(250, 120),
        Offset(220, 60),
        Offset(80, 60),
      ]),
      const Color(0xFFC9C3BC),
    );
    if (kitchenLevel >= 1) {
      for (var i = 0; i < 3; i++) {
        k.line(
          Offset(300.0 + i * 60, 60),
          Offset(300.0 + i * 60, 140),
          Palette.inkSoft,
          width: 2,
        );
        k.shape(k.circle(Offset(300.0 + i * 60, 170), 26), Palette.gold);
      }
    }
    if (kitchenLevel >= 2) {
      for (var i = 0; i < 3; i++) {
        drawPlant(k, Offset(300.0 + i * 70, 400), 70, pot: Palette.accent);
      }
    }
    // pass window
    k.shape(
      k.rect(const Rect.fromLTWH(500, 0, 30, 650), radius: 0),
      Palette.woodDark,
    );
    // dining room windows
    window(k, const Rect.fromLTWH(640, 120, 220, 200), curtain: Palette.accent);
    window(
      k,
      const Rect.fromLTWH(1000, 120, 220, 200),
      curtain: Palette.accent,
    );
    if (level >= 2) {
      for (final x in const [760.0, 1120.0, 1400.0]) {
        k.line(Offset(x, 0), Offset(x, 360), Palette.inkSoft, width: 2);
        k.glow(Offset(x, 400), 90, Palette.yellow, alpha: .35);
        k.shape(
          k.poly([
            Offset(x - 40, 400),
            Offset(x + 40, 400),
            Offset(x + 20, 360),
            Offset(x - 20, 360),
          ]),
          Palette.yellow,
        );
      }
    }
    // buffet table (top right)
    k.shape(
      k.rect(const Rect.fromLTWH(1290, 420, 300, 30), radius: 6),
      Palette.wood,
    );
    k.shape(
      k.rect(const Rect.fromLTWH(1300, 448, 280, 200), radius: 4),
      level >= 1 ? Palette.cream : Palette.woodLight,
    );
    final tp = TextPainter(
      text: const TextSpan(
        text: 'BUFFET',
        style: TextStyle(
          fontSize: 26,
          fontWeight: FontWeight.w800,
          color: Palette.ink,
          letterSpacing: 3,
        ),
      ),
      textDirection: TextDirection.ltr,
    )..layout();
    tp.paint(k.canvas, Offset(1440 - tp.width / 2, 520));
    // sink in kitchen corner
    k.shape(
      k.rect(const Rect.fromLTWH(300, 430, 170, 70), radius: 10),
      const Color(0xFFDDEFF4),
    );
    k.curve(
      const [Offset(385, 430), Offset(385, 390), Offset(410, 392)],
      Palette.inkSoft,
      width: 5,
    );
  }

  @override
  bool shouldRepaint(RestaurantPainter o) =>
      o.level != level || o.kitchenLevel != kitchenLevel || o.wall != wall;
}

// -------------------------------------------------------------------- pool

const Rect kPoolRect = Rect.fromLTWH(380, 380, 880, 260);

class PoolPainter extends ScenePainter {
  const PoolPainter({this.level = 0, this.scenery = Scenery.meadow});
  final int level;
  final Scenery scenery;

  @override
  void draw(Sketch k) {
    sky(k, Palette.sky, const Color(0xFFEAF4F2), h: 400);
    outdoorBackdrop(k, scenery, horizon: 330);
    // deck
    final deck = k.rect(
      const Rect.fromLTWH(-10, 300, kSceneW + 20, 620),
      radius: 0,
      wobble: 0,
    );
    k.wash(deck, const Color(0xFFF1E2C8));
    for (var x = 0.0; x < kSceneW; x += 90) {
      k.line(
        Offset(x, 300),
        Offset(x - 30, kSceneH),
        Palette.woodLight,
        width: 1.2,
        opacity: .6,
      );
    }
    // pool basin
    k.shape(k.rect(kPoolRect.inflate(26), radius: 40), Palette.cream);
    k.shape(
      k.rect(const Rect.fromLTWH(1300, 520, 220, 150), radius: 50),
      Palette.cream,
    );
    // lifeguard chair
    k.line(
      const Offset(140, 520),
      const Offset(170, 300),
      Palette.cream,
      width: 8,
    );
    k.line(
      const Offset(240, 520),
      const Offset(210, 300),
      Palette.cream,
      width: 8,
    );
    k.shape(
      k.rect(const Rect.fromLTWH(150, 270, 80, 40), radius: 6),
      Palette.accent,
    );
    k.shape(
      k.rect(const Rect.fromLTWH(30, 440, 80, 90), radius: 10),
      Palette.accent,
    );
    _ring(k, const Offset(70, 470));
    if (level >= 2) {
      k.curve(
        const [
          Offset(1320, 520),
          Offset(1360, 440),
          Offset(1420, 460),
          Offset(1450, 530),
        ],
        Palette.yellow,
        width: 14,
      );
    }
    if (level >= 3) {
      for (final x in const [330.0, 1290.0]) {
        tree(k, Offset(x, 360), 220, leaf: Palette.leaf);
      }
    }
    for (final x in const [1460.0, 1560.0]) {
      drawPlant(k, Offset(x, 340), 120, palm: true, pot: Palette.sky);
    }
  }

  void _ring(Sketch k, Offset c) {
    k.shape(k.circle(c, 26), Palette.cream);
    k.shape(k.circle(c, 12), Palette.accent);
  }

  @override
  bool shouldRepaint(PoolPainter o) => o.level != level || o.scenery != scenery;
}

/// Animated water (repaints from an AnimationController).
class WaterPainter extends CustomPainter {
  WaterPainter(
    this.t, {
    this.rects = const [kPoolRect, Rect.fromLTWH(1300, 520, 220, 150)],
  }) : super(repaint: t);
  final ValueListenable<double> t;
  final List<Rect> rects;

  @override
  void paint(Canvas canvas, Size size) {
    canvas.save();
    canvas.scale(size.width / kSceneW, size.height / kSceneH);
    final ph = t.value * 2 * math.pi;
    for (final r in rects) {
      final rr = RRect.fromRectAndRadius(r, const Radius.circular(36));
      canvas.drawRRect(
        rr,
        Paint()
          ..shader = ui.Gradient.linear(r.topCenter, r.bottomCenter, [
            Palette.water,
            Palette.waterDeep,
          ]),
      );
      canvas.save();
      canvas.clipRRect(rr);
      final p = Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 3
        ..strokeCap = StrokeCap.round
        ..color = const Color(0x99FFFFFF);
      for (var row = 0; row < 6; row++) {
        final y = r.top + 24 + row * (r.height / 6);
        final path = Path();
        for (var x = r.left; x <= r.right; x += 12) {
          final yy = y + math.sin(x / 46 + ph + row) * 5;
          x == r.left ? path.moveTo(x, yy) : path.lineTo(x, yy);
        }
        canvas.drawPath(
          path,
          p..color = Color.fromARGB(80 + row * 10, 255, 255, 255),
        );
      }
      canvas.restore();
      canvas.drawRRect(
        rr,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 5
          ..color = Palette.blue,
      );
    }
    canvas.restore();
  }

  @override
  bool shouldRepaint(WaterPainter o) => false;
}

// ------------------------------------------------------------- spa, play

class SpaPainter extends ScenePainter {
  const SpaPainter({this.level = 0});
  final int level;
  @override
  void draw(Sketch k) {
    interior(
      k,
      wall: Palette.lavender,
      floor: const Color(0xFFE7DCCF),
      tiles: true,
    );
    for (final x in const [60.0, 1180.0]) {
      k.shape(k.rect(Rect.fromLTWH(x, 330, 360, 18), radius: 4), Palette.wood);
      k.shape(k.rect(Rect.fromLTWH(x, 450, 360, 18), radius: 4), Palette.wood);
    }
    window(k, const Rect.fromLTWH(640, 100, 320, 220), curtain: Palette.cream);
    drawPlant(k, const Offset(560, 640), 170);
    drawPlant(k, const Offset(1080, 640), 140, pot: Palette.sky);
    if (level >= 1) {
      for (final x in const [500.0, 1100.0]) {
        k.glow(Offset(x, 160), 80, Palette.yellow, alpha: .4);
        k.shape(k.oval(Rect.fromLTWH(x - 24, 130, 48, 64)), Palette.cream);
      }
    }
    if (level >= 2) {
      for (var i = 0; i < 6; i++) {
        k.shape(
          k.rect(Rect.fromLTWH(1450.0 + i * 24, 120, 14, 520), radius: 6),
          Palette.garden,
        );
      }
    }
    if (level >= 3) {
      k.shape(
        k.rect(const Rect.fromLTWH(20, 520, 160, 120), radius: 20),
        Palette.cream,
      );
      k.shape(k.oval(const Rect.fromLTWH(40, 530, 120, 30)), Palette.water);
    }
  }

  @override
  bool shouldRepaint(SpaPainter o) => o.level != level;
}

class PlayroomPainter extends ScenePainter {
  const PlayroomPainter({this.level = 0});
  final int level;
  @override
  void draw(Sketch k) {
    interior(k, wall: const Color(0xFFF3E6C8), floor: const Color(0xFFDDC7A6));
    // rainbow wall arc
    const colors = [
      Palette.accent,
      Palette.yellow,
      Palette.garden,
      Palette.sky,
      Palette.lavender,
    ];
    for (var i = 0; i < colors.length; i++) {
      k.canvas.drawArc(
        Rect.fromCenter(
          center: const Offset(800, 420),
          width: 700.0 - i * 60,
          height: 520.0 - i * 60,
        ),
        math.pi,
        math.pi,
        false,
        Paint()
          ..color = colors[i].withValues(alpha: .75)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 28,
      );
    }
    // shelves left and bookshelf right
    k.shape(
      k.rect(const Rect.fromLTWH(100, 230, 300, 330), radius: 8),
      Palette.woodLight,
    );
    k.line(
      const Offset(100, 400),
      const Offset(400, 400),
      Palette.woodDark,
      width: 4,
    );
    k.shape(
      k.rect(const Rect.fromLTWH(1350, 230, 230, 330), radius: 8),
      Palette.wood,
    );
    k.line(
      const Offset(1350, 400),
      const Offset(1580, 400),
      Palette.woodDark,
      width: 4,
    );
    // drawing table
    drawDecorAt(
      k,
      const Rect.fromLTWH(520, 540, 260, 140),
      (kk) => drawDecor(kk, DecorKind.table, Palette.sky),
    );
    rug(
      k,
      Rect.fromLTWH(420, 720, 760, 140),
      level >= 1 ? Palette.lavender : Palette.garden,
    );
    if (level >= 2) {
      k.curve(
        const [Offset(1200, 640), Offset(1180, 520), Offset(1240, 460)],
        Palette.accent,
        width: 22,
      );
    }
    if (level >= 3) tree(k, const Offset(80, 860), 300, leaf: Palette.garden);
  }

  @override
  bool shouldRepaint(PlayroomPainter o) => o.level != level;
}

class LaundryPainter extends ScenePainter {
  const LaundryPainter({this.level = 0});
  final int level;
  @override
  void draw(Sketch k) {
    interior(
      k,
      wall: const Color(0xFFDCE8EC),
      floor: const Color(0xFFE7DCCF),
      tiles: true,
    );
    // linen shelves (right)
    k.shape(
      k.rect(const Rect.fromLTWH(1240, 140, 320, 500), radius: 8),
      Palette.wood,
    );
    for (final y in const [260.0, 400.0, 520.0]) {
      k.line(Offset(1250, y), Offset(1550, y), Palette.woodDark, width: 4);
    }
    // folding table
    k.shape(
      k.rect(const Rect.fromLTWH(760, 470, 400, 24), radius: 6),
      Palette.woodLight,
    );
    k.shape(
      k.rect(const Rect.fromLTWH(780, 494, 16, 150), radius: 4),
      Palette.woodDark,
    );
    k.shape(
      k.rect(const Rect.fromLTWH(1124, 494, 16, 150), radius: 4),
      Palette.woodDark,
    );
    window(k, const Rect.fromLTWH(820, 110, 260, 200));
    if (level >= 2) {
      k.shape(
        k.rect(const Rect.fromLTWH(60, 160, 300, 20), radius: 4),
        Palette.wood,
      );
    }
  }

  @override
  bool shouldRepaint(LaundryPainter o) => o.level != level;
}

/// Washing machine / dryer (100×120 box). [spin] animates the drum.
class MachinePainter extends CustomPainter {
  MachinePainter({
    required this.dryer,
    required this.running,
    required this.t,
    this.load = const [],
  }) : super(repaint: t);
  final bool dryer;
  final bool running;
  final ValueListenable<double> t;
  final List<Color> load;

  @override
  void paint(Canvas canvas, Size size) {
    canvas.save();
    canvas.scale(size.width / 100, size.height / 120);
    final k = Sketch(canvas, seed: dryer ? 3 : 4);
    k.groundShadow(const Offset(50, 118), 96);
    k.shape(
      k.rect(const Rect.fromLTWH(4, 4, 92, 112), radius: 10),
      dryer ? Palette.cream : const Color(0xFFF4F1EC),
    );
    k.shape(
      k.rect(const Rect.fromLTWH(4, 4, 92, 20), radius: 8),
      dryer ? Palette.lavender : Palette.sky,
    );
    k.dot(const Offset(18, 14), 4, running ? Palette.garden : Palette.accent);
    k.dot(const Offset(32, 14), 4, Palette.yellow);
    const c = Offset(50, 68);
    k.shape(k.circle(c, 34), const Color(0xFFC9C3BC));
    final drum = Path()..addOval(Rect.fromCircle(center: c, radius: 27));
    canvas.save();
    canvas.clipPath(drum);
    canvas.drawCircle(
      c,
      27,
      Paint()..color = dryer ? const Color(0xFFF2E8DA) : Palette.water,
    );
    final a = running ? t.value * 2 * math.pi * 3 : 0.0;
    for (var i = 0; i < load.length; i++) {
      final ang = a + i * 2.1;
      canvas.drawCircle(
        c + Offset(math.cos(ang), math.sin(ang)) * 12,
        11,
        Paint()..color = load[i],
      );
    }
    if (running && !dryer) {
      for (var i = 0; i < 6; i++) {
        final y = c.dy + 20 - ((t.value * 40 + i * 9) % 46);
        canvas.drawCircle(
          Offset(c.dx - 15 + i * 6, y),
          3,
          Paint()..color = const Color(0xCCFFFFFF),
        );
      }
    }
    canvas.restore();
    k.outline(k.circle(c, 28), Palette.inkSoft, width: 2.4);
    k.line(
      const Offset(38, 52),
      const Offset(46, 46),
      const Color(0xFFFFFFFF),
      width: 3,
      opacity: .7,
    );
    canvas.restore();
  }

  @override
  bool shouldRepaint(MachinePainter o) =>
      o.running != running || o.dryer != dryer || o.load.length != load.length;
}

class WorkshopPainter extends ScenePainter {
  const WorkshopPainter();
  @override
  void draw(Sketch k) {
    interior(k, wall: const Color(0xFFE3D6C2), floor: Palette.woodLight);
    final board = k.rect(const Rect.fromLTWH(80, 90, 520, 300), radius: 8);
    k.shape(board, const Color(0xFFD9BC9C));
    for (var x = 110.0; x < 590; x += 34) {
      for (var y = 120.0; y < 380; y += 34) {
        k.dot(Offset(x, y), 2.4, Palette.woodDark, opacity: .5);
      }
    }
    k.shape(
      k.rect(const Rect.fromLTWH(40, 470, 620, 30), radius: 6),
      Palette.wood,
    );
    k.shape(
      k.rect(const Rect.fromLTWH(60, 500, 580, 140), radius: 6),
      Palette.woodDark,
    );
    window(k, const Rect.fromLTWH(1240, 120, 260, 200));
  }

  @override
  bool shouldRepaint(WorkshopPainter o) => false;
}

// --------------------------------------------------------------- outdoors

void outdoorBackdrop(Sketch k, Scenery s, {double horizon = 400}) {
  switch (s) {
    case Scenery.seaside:
      k.wash(
        k.rect(Rect.fromLTWH(-10, horizon - 80, kSceneW + 20, 120), radius: 0),
        Palette.water,
      );
      for (var x = 40.0; x < kSceneW; x += 160) {
        k.curve(
          [
            Offset(x, horizon - 40),
            Offset(x + 30, horizon - 50),
            Offset(x + 60, horizon - 40),
          ],
          const Color(0xFFFFFFFF),
          width: 2,
        );
      }
      k.shape(
        k.poly([
          Offset(1180, horizon - 60),
          Offset(1230, horizon - 160),
          Offset(1240, horizon - 60),
        ]),
        Palette.cream,
      );
    case Scenery.mountain:
    case Scenery.snow:
      for (final (x, h) in const [
        (200.0, 260.0),
        (520.0, 330.0),
        (900.0, 280.0),
        (1300.0, 340.0),
      ]) {
        k.shape(
          k.poly([
            Offset(x - 260, horizon),
            Offset(x, horizon - h),
            Offset(x + 260, horizon),
          ]),
          s == Scenery.snow ? const Color(0xFFDCE4EE) : const Color(0xFFB7C7B0),
        );
        k.shape(
          k.poly([
            Offset(x - 70, horizon - h + 80),
            Offset(x, horizon - h),
            Offset(x + 70, horizon - h + 80),
          ]),
          Palette.cream,
        );
      }
      for (var x = 60.0; x < kSceneW; x += 170) {
        tree(
          k,
          Offset(x, horizon + 20),
          160,
          pine: true,
          leaf: s == Scenery.snow ? const Color(0xFF9DB7A8) : Palette.leaf,
        );
      }
    case Scenery.forest:
      for (var x = 20.0; x < kSceneW; x += 120) {
        tree(
          k,
          Offset(x, horizon + 30),
          260 + (x % 3) * 30,
          leaf: x % 240 == 20 ? Palette.leaf : Palette.garden,
        );
      }
    case Scenery.castle:
      for (final x in const [260.0, 1340.0]) {
        k.shape(
          k.rect(Rect.fromLTWH(x - 50, horizon - 260, 100, 260), radius: 4),
          const Color(0xFFDCD3E4),
        );
        k.shape(
          k.poly([
            Offset(x - 64, horizon - 260),
            Offset(x, horizon - 360),
            Offset(x + 64, horizon - 260),
          ]),
          Palette.accent,
        );
        k.line(
          Offset(x, horizon - 360),
          Offset(x, horizon - 410),
          Palette.inkSoft,
          width: 3,
        );
        k.shape(
          k.poly([
            Offset(x, horizon - 410),
            Offset(x + 40, horizon - 398),
            Offset(x, horizon - 386),
          ]),
          Palette.yellow,
        );
      }
    case Scenery.tropical:
      k.wash(
        k.rect(Rect.fromLTWH(-10, horizon - 60, kSceneW + 20, 100), radius: 0),
        const Color(0xFF8FD0D8),
      );
      for (final x in const [120.0, 420.0, 1250.0, 1500.0]) {
        k.curve(
          [
            Offset(x, horizon + 40),
            Offset(x + 20, horizon - 120),
            Offset(x + 10, horizon - 220),
          ],
          Palette.wood,
          width: 12,
        );
        drawPlant(
          k,
          Offset(x + 10, horizon - 150),
          160,
          palm: true,
          pot: const Color(0x00000000),
        );
      }
    case Scenery.meadow:
      k.shape(
        k.blob([
          Offset(-50, horizon + 20),
          Offset(300, horizon - 120),
          Offset(700, horizon - 40),
          Offset(1100, horizon - 140),
          Offset(1650, horizon + 20),
        ]),
        Palette.softGreen,
      );
      for (var x = 80.0; x < kSceneW; x += 300) {
        tree(k, Offset(x, horizon + 10), 180);
      }
  }
}

class GardenPainter extends ScenePainter {
  const GardenPainter({this.level = 0, this.scenery = Scenery.meadow});
  final int level;
  final Scenery scenery;
  @override
  void draw(Sketch k) {
    sky(k, Palette.sky, const Color(0xFFEFF5E8), h: 460);
    outdoorBackdrop(k, scenery, horizon: 420);
    final grass = k.rect(
      const Rect.fromLTWH(-10, 400, kSceneW + 20, 520),
      radius: 0,
      wobble: 0,
    );
    k.wash(grass, Palette.garden);
    k.hatch(grass, Palette.leaf, spacing: 18, angle: -1.2, opacity: .2);
    // path
    k.shape(
      k.blob(const [
        Offset(700, 400),
        Offset(900, 400),
        Offset(1040, 900),
        Offset(560, 900),
      ]),
      const Color(0xFFEADBC8),
    );
    for (final x in const [170.0, 800.0, 1430.0]) {
      tree(k, Offset(x, 470), 380);
    }
    bush(k, const Offset(80, 560), 70, Palette.leaf, flower: Palette.rose);
    bush(k, const Offset(1520, 560), 70, Palette.leaf, flower: Palette.yellow);
    if (level >= 1) {
      drawDecorAt(
        k,
        const Rect.fromLTWH(1080, 470, 180, 140),
        (kk) => drawDecor(kk, DecorKind.sofa, Palette.wood),
      );
    }
    if (level >= 2) {
      k.curve(
        const [
          Offset(640, 640),
          Offset(640, 420),
          Offset(960, 420),
          Offset(960, 640),
        ],
        Palette.rose,
        width: 16,
      );
    }
    if (level >= 3) {
      k.shape(
        k.poly(const [Offset(260, 430), Offset(380, 340), Offset(500, 430)]),
        Palette.accent,
      );
      k.line(
        const Offset(280, 430),
        const Offset(280, 600),
        Palette.cream,
        width: 8,
      );
      k.line(
        const Offset(480, 430),
        const Offset(480, 600),
        Palette.cream,
        width: 8,
      );
    }
  }

  @override
  bool shouldRepaint(GardenPainter o) =>
      o.level != level || o.scenery != scenery;
}

class RooftopPainter extends ScenePainter {
  const RooftopPainter();
  @override
  void draw(Sketch k) {
    sky(k, const Color(0xFFF6C9A8), const Color(0xFFF8E3C6), h: 600);
    k.shape(k.circle(const Offset(1280, 300), 70), Palette.yellow);
    // town silhouettes
    for (var i = 0; i < 10; i++) {
      final x = i * 170.0;
      k.shape(
        k.rect(Rect.fromLTWH(x, 420.0 - (i % 3) * 50, 140, 300), radius: 4),
        Palette.lavender,
        opacity: .7,
      );
    }
    final terrace = k.rect(
      const Rect.fromLTWH(-10, 520, kSceneW + 20, 400),
      radius: 0,
      wobble: 0,
    );
    k.wash(terrace, const Color(0xFFE6CFAF));
    k.hatch(terrace, Palette.woodDark, spacing: 40, angle: 0, opacity: .12);
    // railing
    k.line(
      const Offset(0, 480),
      const Offset(kSceneW, 480),
      Palette.woodDark,
      width: 8,
    );
    for (var x = 20.0; x < kSceneW; x += 60) {
      k.line(Offset(x, 480), Offset(x, 530), Palette.woodDark, width: 4);
    }
    // string lights
    k.curve(
      const [Offset(0, 80), Offset(400, 160), Offset(800, 80)],
      Palette.inkSoft,
      width: 1.6,
    );
    k.curve(
      const [Offset(800, 80), Offset(1200, 160), Offset(1600, 80)],
      Palette.inkSoft,
      width: 1.6,
    );
    for (var i = 0; i < 16; i++) {
      final x = 50.0 + i * 100;
      final xm = x % 800;
      final y = 80 + 80 * math.sin(math.pi * xm / 800) * .95;
      k.glow(Offset(x, y + 10), 22, Palette.yellow, alpha: .6);
      k.dot(Offset(x, y + 10), 7, Palette.yellow);
    }
    drawPlant(k, const Offset(60, 700), 180);
    drawPlant(k, const Offset(1540, 700), 180, pot: Palette.sky);
  }

  @override
  bool shouldRepaint(RooftopPainter o) => false;
}

// ---------------------------------------------------------- exterior & map

class ExteriorPainter extends ScenePainter {
  const ExteriorPainter({
    required this.property,
    this.level = 0,
    this.night = false,
  });
  final PropertyDef property;
  final int level;
  final bool night;

  @override
  void draw(Sketch k) {
    final skyTop = night ? Palette.night : Color(property.sky);
    sky(k, skyTop, Palette.lighten(skyTop, .12), h: 620);
    if (night) {
      for (var i = 0; i < 30; i++) {
        k.sparkle(
          Offset(noise(5, i).abs() * kSceneW, noise(9, i).abs() * 400),
          4,
          Palette.yellow,
        );
      }
    } else {
      k.glow(const Offset(1420, 120), 140, Palette.yellow, alpha: .6);
      k.shape(k.circle(const Offset(1420, 120), 56), Palette.yellow);
    }
    outdoorBackdrop(k, property.scenery, horizon: 560);
    final ground = k.rect(
      const Rect.fromLTWH(-10, 540, kSceneW + 20, 380),
      radius: 0,
      wobble: 0,
    );
    k.wash(ground, Color(property.ground));
    // building
    final wall = Color(property.wall);
    final accent = Color(property.accent);
    final body = k.rect(const Rect.fromLTWH(420, 230, 760, 470), radius: 10);
    k.shadow(body, blur: 14);
    k.shape(body, wall);
    k.shape(
      k.poly(const [Offset(380, 250), Offset(800, 70), Offset(1220, 250)]),
      property.scenery == Scenery.snow ? Palette.cream : accent,
    );
    k.shape(
      k.rect(const Rect.fromLTWH(700, 140, 200, 70), radius: 14),
      Palette.cream,
    );
    for (var r = 0; r < 2; r++) {
      for (var c = 0; c < 5; c++) {
        if (r == 1 && c == 2) continue;
        final win = Rect.fromLTWH(470.0 + c * 140, 290.0 + r * 190, 100, 110);
        window(k, win, night: night);
        if (night) k.glow(win.center, 70, Palette.yellow, alpha: .5);
        if (level >= 1) {
          k.shape(
            k.rect(
              Rect.fromLTWH(win.left - 6, win.bottom + 8, win.width + 12, 22),
              radius: 6,
            ),
            Palette.woodDark,
          );
        }
        if (level >= 1) {
          for (var f = 0; f < 4; f++) {
            k.dot(
              Offset(win.left + 12 + f * 26, win.bottom + 8),
              8,
              [
                Palette.accent,
                Palette.yellow,
                Palette.rose,
                Palette.lavender,
              ][f],
            );
          }
        }
      }
    }
    // door + awning
    k.shape(
      k.rect(const Rect.fromLTWH(730, 520, 140, 180), radius: 20),
      Palette.woodDark,
    );
    k.wash(
      k.rect(const Rect.fromLTWH(746, 540, 108, 150), radius: 14),
      Palette.yellow,
      opacity: night ? 1 : .6,
    );
    final aw = k.poly(const [
      Offset(690, 500),
      Offset(910, 500),
      Offset(930, 540),
      Offset(670, 540),
    ]);
    k.shape(aw, level >= 2 ? accent : Palette.cream);
    if (level >= 2) {
      for (var i = 0; i < 6; i++) {
        k.shape(
          k.rect(Rect.fromLTWH(690.0 + i * 38, 500, 18, 40), radius: 0),
          Palette.cream,
        );
      }
    }
    if (level >= 3) {
      for (final x in const [440.0, 1160.0]) {
        k.line(Offset(x, 230), Offset(x, 110), Palette.inkSoft, width: 4);
        k.shape(
          k.poly([Offset(x, 110), Offset(x + 60, 126), Offset(x, 142)]),
          accent,
        );
      }
      for (var i = 0; i < 12; i++) {
        k.glow(Offset(440.0 + i * 66, 236), 16, Palette.yellow, alpha: .8);
        k.dot(Offset(440.0 + i * 66, 236), 5, Palette.yellow);
      }
    }
    // path, bushes
    k.shape(
      k.blob(const [
        Offset(730, 700),
        Offset(870, 700),
        Offset(1000, 900),
        Offset(600, 900),
      ]),
      const Color(0xFFEADBC8),
    );
    for (final x in const [460.0, 600.0, 1000.0, 1140.0]) {
      bush(k, Offset(x, 720), 60, Palette.leaf, flower: Palette.rose);
    }
    drawPlant(k, const Offset(700, 710), 120);
    drawPlant(k, const Offset(900, 710), 120);
  }

  @override
  bool shouldRepaint(ExteriorPainter o) =>
      o.property.id != property.id || o.level != level || o.night != night;
}

/// Areas on the cutaway map (design coordinates).
const Map<String, Rect> mapAreas = {
  'rooftop': Rect.fromLTWH(470, 70, 660, 120),
  'floor3': Rect.fromLTWH(470, 200, 560, 130),
  'floor2': Rect.fromLTWH(470, 340, 560, 130),
  'floor1': Rect.fromLTWH(470, 480, 560, 130),
  'lobby': Rect.fromLTWH(470, 620, 260, 170),
  'restaurant': Rect.fromLTWH(740, 620, 200, 170),
  'laundry': Rect.fromLTWH(950, 620, 180, 80),
  'workshop': Rect.fromLTWH(950, 710, 180, 80),
  'garden': Rect.fromLTWH(60, 520, 380, 300),
  'pool': Rect.fromLTWH(1170, 600, 380, 220),
  'spa': Rect.fromLTWH(1170, 330, 180, 240),
  'playroom': Rect.fromLTWH(1370, 330, 180, 240),
};

class HotelMapPainter extends ScenePainter {
  const HotelMapPainter({required this.property, required this.unlocked});
  final PropertyDef property;
  final Set<String> unlocked;

  @override
  void draw(Sketch k) {
    sky(k, Color(property.sky), Palette.paper, h: 900);
    outdoorBackdrop(k, property.scenery, horizon: 520);
    final ground = k.rect(
      const Rect.fromLTWH(-10, 500, kSceneW + 20, 420),
      radius: 0,
      wobble: 0,
    );
    k.wash(ground, Color(property.ground));
    final wall = Color(property.wall);
    // building shell
    k.shadow(k.rect(const Rect.fromLTWH(450, 50, 700, 760)), blur: 16);
    k.shape(
      k.rect(const Rect.fromLTWH(450, 50, 700, 760), radius: 10),
      Palette.darken(wall, .1),
    );
    k.shape(
      k.rect(const Rect.fromLTWH(1040, 200, 90, 410), radius: 6),
      Palette.woodDark,
    );
    for (var i = 0; i < 3; i++) {
      k.shape(
        k.rect(Rect.fromLTWH(1055, 220.0 + i * 140, 60, 100), radius: 4),
        Palette.yellow,
      );
    }
    for (final e in mapAreas.entries) {
      final open = unlocked.contains(e.key);
      final r = e.value;
      final c = switch (e.key) {
        'garden' => Palette.garden,
        'pool' => Palette.water,
        'spa' => Palette.lavender,
        'playroom' => Palette.yellow,
        'rooftop' => Palette.rose,
        'restaurant' => const Color(0xFFF2D7B8),
        'laundry' => Palette.sky,
        'workshop' => Palette.woodLight,
        _ => wall,
      };
      final p = k.rect(r, radius: 12);
      if (open) {
        k.shape(p, c);
      } else {
        k.wash(p, const Color(0xFFEDE6DC));
        k.hatch(p, Palette.inkSoft, spacing: 12, opacity: .3);
        k.outline(p, Palette.inkSoft, width: 1.6, opacity: .6);
      }
      if (e.key.startsWith('floor') && open) {
        for (var i = 0; i < 4; i++) {
          k.shape(
            k.rect(
              Rect.fromLTWH(
                r.left + 30 + i * 130,
                r.top + 30,
                60,
                r.height - 40,
              ),
              radius: 6,
            ),
            Palette.wood,
          );
        }
      }
      if (e.key == 'pool' && open) {
        k.shape(k.rect(r.deflate(40), radius: 30), Palette.waterDeep);
      }
      if (e.key == 'garden' && open) {
        tree(k, Offset(r.left + 100, r.bottom - 40), 200);
        bush(
          k,
          Offset(r.right - 80, r.bottom - 50),
          50,
          Palette.leaf,
          flower: Palette.rose,
        );
      }
    }
  }

  @override
  bool shouldRepaint(HotelMapPainter o) =>
      o.property.id != property.id || o.unlocked.length != unlocked.length;
}

// ------------------------------------------------------------- trolleys

/// Brass luggage trolley (or service cart) with turning wheels.
class TrolleyPainter extends CustomPainter {
  TrolleyPainter({this.wheel = 0, this.service = false});
  final double wheel;
  final bool service;

  @override
  void paint(Canvas canvas, Size size) {
    canvas.save();
    canvas.scale(size.width / 200, size.height / 160);
    final k = Sketch(canvas, seed: service ? 21 : 12);
    k.groundShadow(const Offset(100, 152), 180);
    if (service) {
      k.shape(
        k.rect(const Rect.fromLTWH(20, 70, 160, 14), radius: 4),
        Palette.cream,
      );
      k.shape(
        k.rect(const Rect.fromLTWH(20, 118, 160, 10), radius: 4),
        Palette.cream,
      );
      k.line(
        const Offset(30, 84),
        const Offset(30, 128),
        Palette.inkSoft,
        width: 4,
      );
      k.line(
        const Offset(170, 84),
        const Offset(170, 128),
        Palette.inkSoft,
        width: 4,
      );
      k.curve(
        const [Offset(170, 72), Offset(196, 50), Offset(186, 30)],
        Palette.inkSoft,
        width: 5,
      );
    } else {
      k.shape(
        k.rect(const Rect.fromLTWH(14, 116, 172, 14), radius: 5),
        Palette.woodDark,
      );
      k.line(
        const Offset(24, 118),
        const Offset(24, 18),
        Palette.gold,
        width: 6,
      );
      k.line(
        const Offset(176, 118),
        const Offset(176, 18),
        Palette.gold,
        width: 6,
      );
      k.curve(
        const [Offset(24, 20), Offset(100, -4), Offset(176, 20)],
        Palette.gold,
        width: 6,
      );
    }
    for (final x in const [40.0, 160.0]) {
      const r = 14.0;
      final c = Offset(x, 140);
      k.shape(k.circle(c, r), Palette.ink);
      for (var i = 0; i < 3; i++) {
        final a = wheel * 2 * math.pi + i * math.pi / 1.5;
        k.line(
          c,
          c + Offset(math.cos(a), math.sin(a)) * (r - 3),
          Palette.cream,
          width: 2,
        );
      }
    }
    canvas.restore();
  }

  @override
  bool shouldRepaint(TrolleyPainter o) =>
      o.wheel != wheel || o.service != service;
}

/// Storage pantry for room service.
class PantryPainter extends ScenePainter {
  const PantryPainter();
  @override
  void draw(Sketch k) {
    interior(
      k,
      wall: const Color(0xFFEFE3CF),
      floor: const Color(0xFFE7DCCF),
      tiles: true,
    );
    for (final x in const [420.0, 980.0]) {
      k.shape(k.rect(Rect.fromLTWH(x, 90, 520, 560), radius: 8), Palette.wood);
      for (final y in const [250.0, 420.0, 590.0]) {
        k.shape(
          k.rect(Rect.fromLTWH(x - 10, y, 540, 18), radius: 4),
          Palette.woodDark,
        );
      }
    }
    window(k, const Rect.fromLTWH(90, 120, 220, 200));
  }

  @override
  bool shouldRepaint(PantryPainter o) => false;
}
