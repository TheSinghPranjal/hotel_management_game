import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../features/hotel_world/domain/game_engine.dart';
import '../ui/shell/navigation.dart';
import '../ui/widgets/feedback_layer.dart';
import 'game_controller.dart';
import 'router.dart';
import 'theme.dart';

class HappyHotelApp extends ConsumerStatefulWidget {
  const HappyHotelApp({super.key, this.initialLocation = '/'});
  final String initialLocation;
  @override
  ConsumerState<HappyHotelApp> createState() => _HappyHotelAppState();
}

class _HappyHotelAppState extends ConsumerState<HappyHotelApp> {
  late final GoRouter _router = buildRouter(
    initialLocation: widget.initialLocation,
  );
  late final AppLifecycleListener _life;

  @override
  void initState() {
    super.initState();
    _life = AppLifecycleListener(
      onPause: () {
        ref.read(gameProvider.notifier).flush();
        ref.read(audioProvider).pauseAll();
      },
      onHide: () => ref.read(gameProvider.notifier).flush(),
      onResume: () => ref.read(audioProvider).resume(),
      onDetach: () => ref.read(gameProvider.notifier).flush(),
    );
  }

  @override
  void dispose() {
    _life.dispose();
    _router.dispose();
    super.dispose();
  }

  void _startNext(String missionId) {
    final c = ref.read(gameProvider.notifier);
    if (!c.startMission(missionId)) return;
    final m = c.engine.activeMission;
    if (m == null) return;
    final i = GameEngine.missions
        .currentObjective(c.engine.progress, m)
        .clamp(0, m.objectives.length - 1);
    _router.go(routeForObjective(m.objectives[i], m));
  }

  @override
  Widget build(BuildContext context) => MaterialApp.router(
    title: 'My Happy Hotel',
    debugShowCheckedModeBanner: false,
    theme: buildTheme(),
    routerConfig: _router,
    builder: (context, child) => FeedbackLayer(
      onNextMission: _startNext,
      child: child ?? const SizedBox.shrink(),
    ),
  );
}
