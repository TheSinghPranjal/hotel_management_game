import 'package:flutter/painting.dart';

/// The storybook palette from the art direction brief.
abstract final class Palette {
  static const paper = Color(0xFFFFF3E2);
  static const wall = Color(0xFFEADBC8);
  static const wood = Color(0xFFB99070);
  static const accent = Color(0xFFE69B85);
  static const garden = Color(0xFFAAC497);
  static const softGreen = Color(0xFFD0DFC2);
  static const sky = Color(0xFFBCDCE9);
  static const lavender = Color(0xFFD4C7E5);
  static const yellow = Color(0xFFF4D795);

  // Supporting tones (derived, still muted).
  static const ink = Color(0xFF6B5444);
  static const inkSoft = Color(0xFF9A8270);
  static const cream = Color(0xFFFFFAF2);
  static const woodDark = Color(0xFF8E6B4E);
  static const woodLight = Color(0xFFD9BC9C);
  static const water = Color(0xFF9FCFE0);
  static const waterDeep = Color(0xFF7DB5CC);
  static const leaf = Color(0xFF8DB07A);
  static const rose = Color(0xFFF2B8B0);
  static const night = Color(0xFF6D6A9C);
  static const shadow = Color(0xFF7A5A40);
  static const blue = Color(0xFF8FB6C9);
  static const coral = Color(0xFFE69B85);
  static const gold = Color(0xFFE4C06A);

  /// Muted pencil colour for an outline around [fill]: darker, a little
  /// desaturated, never black.
  static Color pencil(Color fill, [double amount = .38]) {
    final hsl = HSLColor.fromColor(fill);
    return hsl
        .withLightness((hsl.lightness * (1 - amount)).clamp(.12, .9))
        .withSaturation((hsl.saturation * .75).clamp(0, 1))
        .toColor();
  }

  static Color lighten(Color c, [double amount = .15]) {
    final hsl = HSLColor.fromColor(c);
    return hsl.withLightness((hsl.lightness + amount).clamp(0, .98)).toColor();
  }

  static Color darken(Color c, [double amount = .12]) {
    final hsl = HSLColor.fromColor(c);
    return hsl.withLightness((hsl.lightness - amount).clamp(0.05, 1)).toColor();
  }
}
