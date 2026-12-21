import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hive_ce_flutter/hive_flutter.dart';

import 'app/app.dart';
import 'app/game_controller.dart';
import 'core/audio/audio_manager.dart';
import 'core/persistence/save_game_manager.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await SystemChrome.setPreferredOrientations([
    DeviceOrientation.landscapeLeft,
    DeviceOrientation.landscapeRight,
  ]);
  await SystemChrome.setEnabledSystemUIMode(SystemUiMode.immersiveSticky);

  await Hive.initFlutter();
  final saves = SaveGameManager(await HiveSaveStore.open());
  final loaded = await saves.load();

  runApp(
    ProviderScope(
      overrides: [
        saveManagerProvider.overrideWithValue(saves),
        initialGameProvider.overrideWithValue(loaded),
        audioProvider.overrideWithValue(AudioManager()),
      ],
      child: const HappyHotelApp(),
    ),
  );
}
