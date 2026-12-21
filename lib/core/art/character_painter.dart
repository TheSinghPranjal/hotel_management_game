import 'dart:math' as math;

import 'package:flutter/rendering.dart';

import '../../features/guests/data/characters.dart';
import 'palette.dart';
import 'sketch.dart';

enum Pose {
  idle,
  walk,
  waiting,
  greeting,
  happy,
  confused,
  sleeping,
  eating,
  swimming,
  celebrating,
  carrying,
  checkingOut,
  sitting,
}

/// Procedural sprite rig: one painter for every species and pose. `phase`
/// in [0,1) drives the animation cycle; the same inputs always produce the
/// same drawing, so frames can be exported as sprite sheets.
class CharacterPainter extends CustomPainter {
  CharacterPainter(
    this.def, {
    this.pose = Pose.idle,
    this.phase = 0,
    this.flip = false,
    super.repaint,
  });

  final CharacterDef def;
  final Pose pose;
  final double phase;
  final bool flip;

  static const double designW = 100;
  static const double designH = 130;

  Color get fur => Color(def.fur);
  Color get fur2 => Color(def.fur2);
  Color get outfit => Color(def.outfit);
  Color get accent => Color(def.accent);

  @override
  void paint(Canvas canvas, Size size) {
    final s = math.min(size.width / designW, size.height / designH);
    canvas.save();
    canvas.translate((size.width - designW * s) / 2, size.height - designH * s);
    canvas.scale(s);
    if (flip) {
      canvas.translate(designW, 0);
      canvas.scale(-1, 1);
    }
    final k = Sketch(
      canvas,
      seed: def.id.length * 13 + def.species.index,
      scale: 1,
    );
    _draw(k, canvas);
    canvas.restore();
  }

  double get _t => phase * 2 * math.pi;

  void _draw(Sketch k, Canvas c) {
    // ---- pose parameters ----
    var bob = 0.0;
    var tilt = 0.0;
    var armL = 0.25, armR = -0.25; // radians, 0 = hanging down
    var legL = 0.0, legR = 0.0;
    var squash = 1.0;
    var eyes = _Eyes.open;
    var mouth = _Mouth.smile;
    switch (pose) {
      case Pose.idle:
        squash = 1 + .015 * math.sin(_t);
        if (phase > .92) eyes = _Eyes.closed;
      case Pose.walk:
      case Pose.carrying:
        bob = -2.5 * math.sin(_t * 2).abs();
        legL = .45 * math.sin(_t);
        legR = -legL;
        armL = .25 - .45 * math.sin(_t);
        armR = -.25 - .45 * math.sin(_t);
        if (pose == Pose.carrying) armR = -1.2;
      case Pose.waiting:
        tilt = .06 * math.sin(_t);
        legR = phase < .5 ? .12 * math.sin(_t * 4).abs() : 0;
        armL = .5;
        armR = -.5;
      case Pose.greeting:
      case Pose.checkingOut:
        armR = -2.5 + .35 * math.sin(_t * 2);
        mouth = _Mouth.open;
        if (pose == Pose.checkingOut) armL = 1.1;
      case Pose.happy:
        bob = -7 * math.sin(_t).abs();
        eyes = _Eyes.happy;
        mouth = _Mouth.open;
        armL = 1.8;
        armR = -1.8;
      case Pose.confused:
        tilt = .14 * math.sin(_t);
        mouth = _Mouth.o;
        armR = -2.2;
      case Pose.sleeping:
        eyes = _Eyes.closed;
        mouth = _Mouth.small;
        tilt = .1;
        squash = 1 + .02 * math.sin(_t);
      case Pose.eating:
        armR = -2.0 + .4 * math.sin(_t * 2);
        mouth = phase % .5 < .25 ? _Mouth.o : _Mouth.smile;
      case Pose.swimming:
        bob = 2 * math.sin(_t);
        armL = 1.6 + .6 * math.sin(_t);
        armR = -1.6 - .6 * math.sin(_t + math.pi);
        mouth = _Mouth.open;
        eyes = _Eyes.happy;
      case Pose.celebrating:
        bob = -6 * math.sin(_t).abs();
        armL = 2.6 + .2 * math.sin(_t * 2);
        armR = -2.6 - .2 * math.sin(_t * 2);
        eyes = _Eyes.happy;
        mouth = _Mouth.open;
      case Pose.sitting:
        legL = -1.3;
        legR = -1.2;
        bob = 10;
    }

    final kidScale = def.child ? .8 : 1.0;
    c.save();
    // scale around the feet
    c.translate(50, 128);
    c.scale(kidScale, kidScale * squash);
    c.translate(-50, -128 + bob);

    k.groundShadow(
      Offset(50, 127 - bob),
      46,
      alpha: pose == Pose.swimming ? 0 : .18,
    );

    final swim = pose == Pose.swimming;
    if (!swim) _tail(k);
    // back arm
    _arm(k, const Offset(31, 74), armL, back: true);
    if (!swim) {
      _leg(k, const Offset(41, 100), legL);
      _leg(k, const Offset(59, 100), legR);
    }
    _body(k);
    _arm(k, const Offset(69, 74), armR);
    if (pose == Pose.carrying || pose == Pose.checkingOut) _suitcase(k);

    // head (with tilt)
    c.save();
    c.translate(50, 60);
    c.rotate(tilt);
    c.translate(-50, -60);
    _head(k, eyes, mouth);
    _accessory(k);
    c.restore();

    if (swim) _waterRing(k);
    c.restore();
    _extras(k);
  }

  // ------------------------------------------------------------------ parts

  void _tail(Sketch k) {
    final f = fur, f2 = fur2;
    switch (def.species) {
      case Species.fox:
      case Species.squirrel:
        final big = def.species == Species.squirrel;
        final p = k.blob([
          const Offset(62, 100),
          Offset(82, big ? 70 : 92),
          Offset(90, big ? 52 : 80),
          Offset(84, big ? 44 : 74),
          Offset(76, big ? 60 : 88),
          const Offset(64, 94),
        ]);
        k.shape(p, f);
        k.shape(
          k.circle(Offset(88, big ? 50 : 79), 5),
          def.species == Species.fox ? f2 : Palette.lighten(f, .1),
        );
      case Species.cat:
      case Species.mouse:
      case Species.otter:
      case Species.lion:
        k.curve(
          [
            const Offset(64, 104),
            const Offset(86, 110),
            const Offset(90, 88),
            const Offset(84, 80),
          ],
          Palette.pencil(f),
          width: 4.2,
        );
        k.curve(
          [
            const Offset(64, 104),
            const Offset(86, 110),
            const Offset(90, 88),
            const Offset(84, 80),
          ],
          def.species == Species.mouse ? Palette.rose : f,
          width: 3,
        );
        if (def.species == Species.lion) {
          k.shape(k.circle(const Offset(84, 78), 4.5), f2);
        }
      case Species.raccoon:
        final p = k.blob([
          const Offset(62, 100),
          const Offset(84, 96),
          const Offset(92, 82),
          const Offset(84, 80),
          const Offset(66, 94),
        ]);
        k.shape(p, f);
        for (var i = 0; i < 3; i++) {
          k.line(
            Offset(72 + i * 6.0, 92 - i * 4.0),
            Offset(76 + i * 6.0, 97 - i * 4.0),
            f2,
            width: 3,
          );
        }
      case Species.beaver:
        k.shape(
          k.oval(const Rect.fromLTWH(60, 100, 30, 14)),
          Palette.darken(f2, .3),
        );
      case Species.puppy:
      case Species.bear:
      case Species.panda:
      case Species.bunny:
      case Species.sheep:
      case Species.goat:
        k.shape(
          k.circle(const Offset(66, 102), 5),
          def.species == Species.bunny ? Palette.cream : f,
        );
      case Species.turtle:
      case Species.penguin:
        break;
    }
  }

  void _leg(Sketch k, Offset hip, double angle) {
    final color = switch (def.species) {
      Species.panda => fur2,
      Species.penguin => const Color(0xFFF0B067),
      _ => Palette.darken(fur, .04),
    };
    k.canvas.save();
    k.canvas.translate(hip.dx, hip.dy);
    k.canvas.rotate(angle);
    final p = k.rect(const Rect.fromLTWH(-6.5, -2, 13, 24), radius: 6);
    k.shape(p, color);
    k.shape(
      k.oval(const Rect.fromLTWH(-8, 17, 16, 8)),
      Palette.darken(color, .06),
    );
    k.canvas.restore();
  }

  void _arm(Sketch k, Offset shoulder, double angle, {bool back = false}) {
    final color = switch (def.species) {
      Species.panda => fur2,
      Species.penguin => fur,
      Species.sheep => fur2,
      _ => fur,
    };
    k.canvas.save();
    k.canvas.translate(shoulder.dx, shoulder.dy);
    k.canvas.rotate(angle);
    final sleeve = k.rect(const Rect.fromLTWH(-6, -3, 12, 12), radius: 5);
    final arm = def.species == Species.penguin
        ? k.oval(const Rect.fromLTWH(-5.5, -2, 11, 26))
        : k.rect(const Rect.fromLTWH(-5, 0, 10, 22), radius: 5);
    k.shape(arm, back ? Palette.darken(color, .05) : color);
    if (def.species != Species.penguin) {
      k.shape(sleeve, back ? Palette.darken(outfit, .05) : outfit);
      k.shape(
        k.circle(const Offset(0, 22), 5.5),
        back ? Palette.darken(color, .05) : color,
      );
    }
    k.canvas.restore();
  }

  void _body(Sketch k) {
    if (def.species == Species.turtle) {
      // shell behind the body
      final shell = k.oval(const Rect.fromLTWH(22, 62, 56, 46));
      k.shape(shell, fur2);
      for (final o in const [Offset(40, 76), Offset(58, 76), Offset(49, 92)]) {
        k.outline(k.circle(o, 7), Palette.pencil(fur2), width: 1.4);
      }
    }
    final torso = k.blob(const [
      Offset(34, 68),
      Offset(66, 68),
      Offset(72, 96),
      Offset(62, 106),
      Offset(38, 106),
      Offset(28, 96),
    ]);
    k.shadow(torso, blur: 4, offset: const Offset(1, 2));
    final bodyColor = def.species == Species.penguin ? fur : outfit;
    k.shape(torso, bodyColor);
    if (def.species == Species.penguin) {
      k.shape(k.oval(const Rect.fromLTWH(38, 72, 24, 32)), fur2);
      // little vest
      k.shape(
        k.poly(const [
          Offset(36, 70),
          Offset(50, 84),
          Offset(64, 70),
          Offset(60, 66),
          Offset(40, 66),
        ]),
        outfit,
      );
    } else {
      // collar / buttons
      k.curve(
        const [Offset(40, 70), Offset(50, 78), Offset(60, 70)],
        Palette.pencil(outfit),
        width: 1.4,
      );
      k.dot(const Offset(50, 86), 1.8, Palette.pencil(outfit));
      k.dot(const Offset(50, 94), 1.8, Palette.pencil(outfit));
    }
    if (def.species == Species.sheep) {
      for (final o in const [
        Offset(32, 72),
        Offset(68, 72),
        Offset(30, 90),
        Offset(70, 90),
      ]) {
        k.shape(k.circle(o, 7), fur);
      }
    }
    if (def.accessory == Accessory.apron) {
      k.shape(
        k.rect(const Rect.fromLTWH(38, 80, 24, 24), radius: 4),
        Palette.cream,
      );
      k.shape(
        k.rect(const Rect.fromLTWH(44, 86, 12, 8), radius: 2),
        Palette.rose,
      );
    }
    if (def.accessory == Accessory.toolbelt) {
      k.shape(
        k.rect(const Rect.fromLTWH(30, 92, 40, 6), radius: 2),
        Palette.woodDark,
      );
      k.shape(
        k.rect(const Rect.fromLTWH(56, 94, 8, 10), radius: 2),
        Palette.wood,
      );
    }
    if (def.accessory == Accessory.backpack) {
      k.shape(k.rect(const Rect.fromLTWH(27, 74, 8, 22), radius: 3), accent);
    }
  }

  void _head(Sketch k, _Eyes eyes, _Mouth mouth) {
    const c = Offset(50, 40);
    const r = 26.0;
    // ears behind the head
    _earsBack(k, c, r);
    if (def.species == Species.lion) {
      final pts = <Offset>[];
      for (var i = 0; i < 14; i++) {
        final a = i * 2 * math.pi / 14;
        final rr = i.isEven ? r + 12 : r + 7;
        pts.add(c + Offset(math.cos(a), math.sin(a)) * rr);
      }
      k.shape(k.blob(pts), fur2);
    }
    if (def.species == Species.sheep) {
      for (var i = 0; i < 9; i++) {
        final a = math.pi + i * math.pi / 8;
        k.shape(
          k.circle(c + Offset(math.cos(a), math.sin(a) * .9) * (r + 2), 9),
          fur,
        );
      }
    }
    final headPath = switch (def.species) {
      Species.penguin || Species.turtle => k.oval(
        Rect.fromCenter(center: c, width: r * 2, height: r * 2.0),
      ),
      Species.mouse || Species.fox => k.blob([
        c + const Offset(-26, -6),
        c + const Offset(-14, -24),
        c + const Offset(14, -24),
        c + const Offset(26, -6),
        c + const Offset(18, 18),
        c + const Offset(0, 24),
        c + const Offset(-18, 18),
      ]),
      _ => k.oval(
        Rect.fromCenter(center: c, width: r * 2.08, height: r * 1.92),
      ),
    };
    k.shadow(headPath, blur: 5, offset: const Offset(1, 3), alpha: .12);
    final headColor = def.species == Species.sheep ? fur2 : fur;
    k.shape(headPath, headColor);
    _faceMarkings(k, c);
    _earsFront(k, c, r);
    // eyes
    for (final dx in const [-9.5, 9.5]) {
      final e = c + Offset(dx, -1);
      switch (eyes) {
        case _Eyes.open:
          k.shape(
            k.oval(Rect.fromCenter(center: e, width: 8.5, height: 10.5)),
            const Color(0xFF4A3B33),
            line: const Color(0xFF3A2D27),
            width: 1,
          );
          k.dot(e + const Offset(-1.6, -2.2), 1.9, const Color(0xFFFFFFFF));
          k.dot(
            e + const Offset(1.8, 2),
            1,
            const Color(0xFFFFFFFF),
            opacity: .8,
          );
        case _Eyes.closed:
          k.curve(
            [
              e + const Offset(-4, 0),
              e + const Offset(0, 3),
              e + const Offset(4, 0),
            ],
            const Color(0xFF4A3B33),
            width: 2,
          );
        case _Eyes.happy:
          k.curve(
            [
              e + const Offset(-4, 2),
              e + const Offset(0, -3),
              e + const Offset(4, 2),
            ],
            const Color(0xFF4A3B33),
            width: 2.2,
          );
      }
    }
    // cheeks
    for (final dx in const [-16.0, 16.0]) {
      k.canvas.drawOval(
        Rect.fromCenter(center: c + Offset(dx, 9), width: 9, height: 5),
        Paint()
          ..color = Palette.rose.withValues(alpha: .55)
          ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 1.5),
      );
    }
    // nose / beak
    final n = c + const Offset(0, 8);
    switch (def.species) {
      case Species.penguin:
        k.shape(
          k.poly([
            n + const Offset(-5, -2),
            n + const Offset(5, -2),
            n + const Offset(0, 5),
          ]),
          const Color(0xFFF0B067),
        );
      case Species.turtle:
        k.dot(n + const Offset(-2, 0), .9, Palette.ink);
        k.dot(n + const Offset(2, 0), .9, Palette.ink);
      default:
        final noseColor = switch (def.species) {
          Species.bunny ||
          Species.mouse ||
          Species.cat => const Color(0xFFE59A9A),
          _ => const Color(0xFF5A4038),
        };
        k.shape(
          k.oval(
            Rect.fromCenter(
              center: n,
              width: def.species == Species.puppy ? 9 : 6,
              height: def.species == Species.puppy ? 6.5 : 4.5,
            ),
          ),
          noseColor,
          width: 1,
        );
    }
    // mouth
    final m = c + const Offset(0, 14);
    const mc = Color(0xFF6B4A40);
    switch (mouth) {
      case _Mouth.smile:
        k.curve(
          [
            m + const Offset(-5, -1),
            m + const Offset(0, 3),
            m + const Offset(5, -1),
          ],
          mc,
          width: 1.6,
        );
      case _Mouth.small:
        k.curve(
          [
            m + const Offset(-2.5, 0),
            m + const Offset(0, 1.5),
            m + const Offset(2.5, 0),
          ],
          mc,
          width: 1.4,
        );
      case _Mouth.open:
        k.shape(
          k.blob([
            m + const Offset(-5, -1.5),
            m + const Offset(5, -1.5),
            m + const Offset(3, 4),
            m + const Offset(-3, 4),
          ]),
          const Color(0xFFC9665E),
          line: mc,
          width: 1.2,
        );
      case _Mouth.o:
        k.shape(
          k.oval(
            Rect.fromCenter(
              center: m + const Offset(0, 1),
              width: 5,
              height: 5.5,
            ),
          ),
          const Color(0xFFC9665E),
          line: mc,
          width: 1.2,
        );
    }
    if (def.species == Species.beaver) {
      k.shape(
        k.rect(Rect.fromLTWH(m.dx - 3.5, m.dy + 2, 7, 6), radius: 1.5),
        Palette.cream,
        width: 1,
      );
    }
    if (def.species == Species.cat ||
        def.species == Species.mouse ||
        def.species == Species.otter) {
      for (final s in const [-1.0, 1.0]) {
        k.line(
          n + Offset(s * 6, 1),
          n + Offset(s * 17, -1),
          Palette.inkSoft,
          width: .9,
        );
        k.line(
          n + Offset(s * 6, 3),
          n + Offset(s * 16, 5),
          Palette.inkSoft,
          width: .9,
        );
      }
    }
    if (def.species == Species.goat) {
      k.shape(
        k.poly([
          m + const Offset(-4, 6),
          m + const Offset(4, 6),
          m + const Offset(0, 16),
        ]),
        fur2,
      );
    }
  }

  void _faceMarkings(Sketch k, Offset c) {
    switch (def.species) {
      case Species.panda:
        for (final dx in const [-10.0, 10.0]) {
          k.canvas.save();
          k.canvas.translate(c.dx + dx, c.dy);
          k.canvas.rotate(dx < 0 ? .5 : -.5);
          k.shape(k.oval(const Rect.fromLTWH(-7.5, -8, 15, 18)), fur2);
          k.canvas.restore();
        }
      case Species.fox:
        k.shape(
          k.blob([
            c + const Offset(-20, 6),
            c + const Offset(0, 2),
            c + const Offset(20, 6),
            c + const Offset(0, 24),
          ]),
          fur2,
        );
      case Species.raccoon:
        k.shape(
          k.blob([
            c + const Offset(-22, -6),
            c + const Offset(0, 2),
            c + const Offset(22, -6),
            c + const Offset(18, 6),
            c + const Offset(0, 8),
            c + const Offset(-18, 6),
          ]),
          fur2,
        );
      case Species.penguin:
        k.shape(
          k.blob([
            c + const Offset(-20, -2),
            c + const Offset(-8, -14),
            c + const Offset(0, -6),
            c + const Offset(8, -14),
            c + const Offset(20, -2),
            c + const Offset(14, 18),
            c + const Offset(0, 22),
            c + const Offset(-14, 18),
          ]),
          fur2,
        );
      case Species.bear:
      case Species.puppy:
      case Species.otter:
      case Species.beaver:
      case Species.lion:
      case Species.squirrel:
        k.shape(
          k.oval(
            Rect.fromCenter(
              center: c + const Offset(0, 11),
              width: 24,
              height: 16,
            ),
          ),
          def.species == Species.puppy ? Palette.lighten(fur, .08) : fur2,
        );
      case Species.sheep:
        break;
      default:
        break;
    }
  }

  void _earsBack(Sketch k, Offset c, double r) {
    switch (def.species) {
      case Species.bunny:
        for (final s in const [-1.0, 1.0]) {
          k.canvas.save();
          k.canvas.translate(c.dx + s * 10, c.dy - 18);
          k.canvas.rotate(s * .18);
          k.shape(k.oval(const Rect.fromLTWH(-7, -34, 14, 38)), fur);
          k.shape(k.oval(const Rect.fromLTWH(-3.5, -28, 7, 28)), fur2);
          k.canvas.restore();
        }
      case Species.cat:
      case Species.fox:
      case Species.raccoon:
      case Species.squirrel:
        for (final s in const [-1.0, 1.0]) {
          final base = c + Offset(s * 16, -16);
          final h = def.species == Species.fox ? 22.0 : 16.0;
          final outer = k.poly([
            base + Offset(-s * 10, 6),
            base + Offset(s * 4, -h),
            base + Offset(s * 12, 6),
          ]);
          k.shape(outer, fur);
          final inner = k.poly([
            base + Offset(-s * 4, 3),
            base + Offset(s * 4, -h + 7),
            base + Offset(s * 8, 4),
          ]);
          k.shape(
            inner,
            def.species == Species.fox ? const Color(0xFF5A4038) : Palette.rose,
          );
        }
      case Species.goat:
        for (final s in const [-1.0, 1.0]) {
          k.shape(
            k.blob([
              c + Offset(s * 8, -20),
              c + Offset(s * 14, -36),
              c + Offset(s * 18, -34),
              c + Offset(s * 14, -18),
            ]),
            Palette.woodLight,
          );
        }
      default:
        break;
    }
  }

  void _earsFront(Sketch k, Offset c, double r) {
    switch (def.species) {
      case Species.panda:
      case Species.bear:
      case Species.lion:
      case Species.otter:
      case Species.beaver:
        for (final s in const [-1.0, 1.0]) {
          final e = c + Offset(s * 19, -19);
          k.shape(
            k.circle(e, def.species == Species.otter ? 5 : 8),
            def.species == Species.panda ? fur2 : fur,
          );
          if (def.species != Species.panda) k.shape(k.circle(e, 4), fur2);
        }
      case Species.mouse:
        for (final s in const [-1.0, 1.0]) {
          final e = c + Offset(s * 22, -18);
          k.shape(k.circle(e, 13), fur);
          k.shape(k.circle(e, 8), fur2);
        }
      case Species.puppy:
        for (final s in const [-1.0, 1.0]) {
          k.canvas.save();
          k.canvas.translate(c.dx + s * 22, c.dy - 12);
          k.canvas.rotate(s * -.25);
          k.shape(k.oval(const Rect.fromLTWH(-8, -4, 16, 30)), fur2);
          k.canvas.restore();
        }
      case Species.sheep:
      case Species.goat:
        for (final s in const [-1.0, 1.0]) {
          k.canvas.save();
          k.canvas.translate(c.dx + s * 26, c.dy - 6);
          k.canvas.rotate(s * .4);
          k.shape(
            k.oval(const Rect.fromLTWH(-9, -4, 18, 9)),
            def.species == Species.sheep ? fur2 : fur,
          );
          k.canvas.restore();
        }
      default:
        break;
    }
  }

  void _accessory(Sketch k) {
    const c = Offset(50, 40);
    switch (def.accessory) {
      case Accessory.scarf:
        k.shape(k.rect(const Rect.fromLTWH(32, 62, 36, 8), radius: 4), accent);
        k.shape(k.rect(const Rect.fromLTWH(58, 64, 7, 16), radius: 3), accent);
      case Accessory.bow:
        final b = c + const Offset(16, -22);
        k.shape(
          k.poly([b, b + const Offset(-9, -6), b + const Offset(-9, 6)]),
          accent,
        );
        k.shape(
          k.poly([b, b + const Offset(9, -6), b + const Offset(9, 6)]),
          accent,
        );
        k.shape(k.circle(b, 2.8), Palette.darken(accent, .06));
      case Accessory.hat:
        k.shape(k.oval(const Rect.fromLTWH(26, 14, 48, 9)), accent);
        k.shape(k.rect(const Rect.fromLTWH(36, 0, 28, 18), radius: 5), accent);
        k.shape(
          k.rect(const Rect.fromLTWH(36, 12, 28, 4), radius: 1),
          Palette.cream,
        );
      case Accessory.sunhat:
        k.shape(k.oval(const Rect.fromLTWH(18, 12, 64, 13)), Palette.yellow);
        k.shape(k.oval(const Rect.fromLTWH(34, 2, 32, 18)), Palette.yellow);
        k.shape(k.rect(const Rect.fromLTWH(34, 14, 32, 4), radius: 2), accent);
      case Accessory.glasses:
        for (final dx in const [-9.5, 9.5]) {
          k.outline(
            k.circle(c + Offset(dx, -1), 7),
            const Color(0xFF6B5A70),
            width: 1.6,
          );
        }
        k.line(
          c + const Offset(-2.5, -1),
          c + const Offset(2.5, -1),
          const Color(0xFF6B5A70),
          width: 1.4,
        );
      case Accessory.bandana:
        k.shape(
          k.poly(const [Offset(34, 62), Offset(66, 62), Offset(50, 76)]),
          accent,
        );
      case Accessory.flower:
        final f = c + const Offset(-17, -20);
        for (var i = 0; i < 5; i++) {
          final a = i * 2 * math.pi / 5;
          k.shape(
            k.circle(f + Offset(math.cos(a), math.sin(a)) * 4.5, 3.6),
            accent,
            width: 1,
          );
        }
        k.shape(k.circle(f, 2.6), Palette.yellow, width: 1);
      case Accessory.cap:
        k.shape(
          k.blob(const [
            Offset(28, 24),
            Offset(38, 10),
            Offset(62, 10),
            Offset(72, 24),
          ]),
          accent,
        );
        k.shape(
          k.oval(const Rect.fromLTWH(56, 19, 26, 8)),
          Palette.darken(accent, .08),
        );
      case Accessory.chefHat:
        k.shape(
          k.rect(const Rect.fromLTWH(34, 8, 32, 12), radius: 3),
          Palette.cream,
        );
        for (final o in const [Offset(38, 4), Offset(50, 0), Offset(62, 4)]) {
          k.shape(k.circle(o, 9), Palette.cream);
        }
      case Accessory.bellhopCap:
        k.shape(k.rect(const Rect.fromLTWH(36, 6, 28, 14), radius: 3), accent);
        k.shape(
          k.rect(const Rect.fromLTWH(36, 16, 28, 4), radius: 1),
          Palette.gold,
        );
      case Accessory.headband:
        k.shape(
          k.blob(const [
            Offset(26, 30),
            Offset(36, 16),
            Offset(64, 16),
            Offset(74, 30),
            Offset(70, 32),
            Offset(60, 21),
            Offset(40, 21),
            Offset(30, 32),
          ]),
          accent,
        );
      case Accessory.crown:
        k.shape(
          k.poly(const [
            Offset(36, 18),
            Offset(38, 4),
            Offset(44, 12),
            Offset(50, 2),
            Offset(56, 12),
            Offset(62, 4),
            Offset(64, 18),
          ]),
          Palette.gold,
        );
      case Accessory.whistle:
        k.line(
          const Offset(42, 64),
          const Offset(50, 80),
          Palette.inkSoft,
          width: 1,
        );
        k.line(
          const Offset(58, 64),
          const Offset(50, 80),
          Palette.inkSoft,
          width: 1,
        );
        k.shape(
          k.rect(const Rect.fromLTWH(46, 78, 9, 6), radius: 2),
          Palette.yellow,
          width: 1,
        );
      default:
        break;
    }
  }

  void _suitcase(Sketch k) {
    final body = k.rect(const Rect.fromLTWH(66, 92, 26, 22), radius: 4);
    k.shape(body, Palette.coral);
    k.line(const Offset(74, 92), const Offset(74, 86), Palette.ink, width: 2);
    k.line(const Offset(84, 92), const Offset(84, 86), Palette.ink, width: 2);
    k.line(const Offset(74, 86), const Offset(84, 86), Palette.ink, width: 2);
    k.shape(
      k.rect(const Rect.fromLTWH(70, 100, 18, 4), radius: 1),
      Palette.yellow,
      width: 1,
    );
  }

  void _waterRing(Sketch k) {
    final water = k.blob(const [
      Offset(0, 92),
      Offset(25, 86),
      Offset(50, 90),
      Offset(75, 86),
      Offset(100, 92),
      Offset(100, 130),
      Offset(0, 130),
    ]);
    k.wash(water, Palette.water, opacity: .85);
    k.curve(
      const [Offset(14, 90), Offset(30, 84), Offset(46, 90)],
      const Color(0xFFFFFFFF),
      width: 1.6,
      opacity: .8,
    );
    k.curve(
      const [Offset(56, 89), Offset(70, 84), Offset(86, 89)],
      const Color(0xFFFFFFFF),
      width: 1.6,
      opacity: .8,
    );
  }

  void _extras(Sketch k) {
    switch (pose) {
      case Pose.sleeping:
        final t = phase;
        for (var i = 0; i < 3; i++) {
          final p = ((t + i / 3) % 1);
          final pos = Offset(74 + p * 14, 30 - p * 26);
          final tp = TextPainter(
            text: TextSpan(
              text: 'z',
              style: TextStyle(
                fontSize: 9 + p * 6,
                color: Palette.night.withValues(alpha: 1 - p),
                fontWeight: FontWeight.w700,
              ),
            ),
            textDirection: TextDirection.ltr,
          )..layout();
          tp.paint(k.canvas, pos);
        }
      case Pose.confused:
        final tp = TextPainter(
          text: const TextSpan(
            text: '?',
            style: TextStyle(
              fontSize: 20,
              color: Palette.night,
              fontWeight: FontWeight.w800,
            ),
          ),
          textDirection: TextDirection.ltr,
        )..layout();
        tp.paint(k.canvas, const Offset(78, 0));
      case Pose.celebrating:
      case Pose.happy:
        for (var i = 0; i < 5; i++) {
          final a = i * 1.3 + phase * 6;
          k.sparkle(
            Offset(50 + math.cos(a) * 44, 30 + math.sin(a) * 26),
            3.5,
            [Palette.yellow, Palette.accent, Palette.sky][i % 3],
            opacity: .9,
          );
        }
      default:
        break;
    }
  }

  @override
  bool shouldRepaint(CharacterPainter old) =>
      old.def != def ||
      old.pose != pose ||
      old.phase != phase ||
      old.flip != flip;
}

enum _Eyes { open, closed, happy }

enum _Mouth { smile, small, open, o }
