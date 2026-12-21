import 'dart:async';
import 'dart:io';

import 'package:flutter/services.dart';

/// Loads real Roboto metrics so layout tests measure text like a device does
/// (the default test font draws every glyph as a wide square).
Future<void> testExecutable(FutureOr<void> Function() testMain) async {
  final root = Platform.environment['FLUTTER_ROOT'];
  final dir = Directory('${root ?? ''}/bin/cache/artifacts/material_fonts');
  if (root != null && dir.existsSync()) {
    final loader = FontLoader('Roboto');
    for (final f in [
      'Roboto-Regular.ttf',
      'Roboto-Medium.ttf',
      'Roboto-Bold.ttf',
      'Roboto-Black.ttf',
    ]) {
      final file = File('${dir.path}/$f');
      if (file.existsSync()) {
        loader.addFont(
          Future.value(ByteData.view(file.readAsBytesSync().buffer)),
        );
      }
    }
    await loader.load();
  }
  await testMain();
}
