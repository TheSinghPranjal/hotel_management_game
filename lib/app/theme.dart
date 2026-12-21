import 'package:flutter/material.dart';

import '../core/art/palette.dart';

ThemeData buildTheme() {
  final scheme = ColorScheme.fromSeed(
    seedColor: Palette.accent,
    primary: Palette.accent,
    secondary: Palette.garden,
    surface: Palette.paper,
  );
  const ink = Palette.ink;
  return ThemeData(
    useMaterial3: true,
    colorScheme: scheme,
    scaffoldBackgroundColor: Palette.paper,
    textTheme: const TextTheme(
      headlineMedium: TextStyle(fontWeight: FontWeight.w900, color: ink),
      titleLarge: TextStyle(fontWeight: FontWeight.w900, color: ink),
      bodyLarge: TextStyle(color: ink, fontWeight: FontWeight.w600),
      bodyMedium: TextStyle(color: ink, fontWeight: FontWeight.w600),
    ),
    chipTheme: const ChipThemeData(
      backgroundColor: Palette.cream,
      labelStyle: TextStyle(fontWeight: FontWeight.w800, color: ink),
      side: BorderSide(color: Palette.wood, width: 1.5),
    ),
    dialogTheme: const DialogThemeData(backgroundColor: Palette.paper),
    splashFactory: NoSplash.splashFactory,
  );
}
