import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../app/game_controller.dart';
import '../../../core/art/palette.dart';
import '../../../core/art/scenes_more.dart';
import '../../../ui/widgets/art_widgets.dart';
import '../data/properties.dart';

/// All the hotels: new places open as missions are completed.
class PropertiesScreen extends ConsumerWidget {
  const PropertiesScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final gs = ref.watch(gameProvider);
    final p = gs.progress;
    return Container(
      color: Palette.paper,
      child: ListView(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.all(8),
        children: [
          for (final prop in properties)
            Builder(
              builder: (context) {
                final open =
                    p.unlockedProperties.contains(prop.id) ||
                    prop.unlockAfterMissions == 0;
                final here = prop.id == gs.activePropertyId;
                return Container(
                  width: 300,
                  margin: const EdgeInsets.only(right: 8),
                  child: Bouncy(
                    key: Key('property_${prop.id}'),
                    semantics: prop.name,
                    onTap: open && !here
                        ? () {
                            if (ref.act((e) => e.switchProperty(prop.id))) {
                              context.go('/hotel/lobby');
                            }
                          }
                        : null,
                    child: PaperCard(
                      color: here ? Palette.yellow : Palette.cream,
                      padding: const EdgeInsets.all(8),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Expanded(
                            child: ClipRRect(
                              borderRadius: BorderRadius.circular(12),
                              child: Stack(
                                fit: StackFit.expand,
                                children: [
                                  CustomPaint(
                                    painter: ExteriorPainter(
                                      property: prop,
                                      level: open ? 1 : 0,
                                    ),
                                  ),
                                  if (!open)
                                    Container(
                                      color: const Color(0x88FFF3E2),
                                      alignment: Alignment.center,
                                      child: const GlyphIcon(
                                        Glyph.lock,
                                        size: 60,
                                      ),
                                    ),
                                ],
                              ),
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            prop.name,
                            style: const TextStyle(
                              fontSize: 17,
                              fontWeight: FontWeight.w900,
                              color: Palette.ink,
                            ),
                          ),
                          Text(
                            open
                                ? prop.features.join(' · ')
                                : 'Opens after ${prop.unlockAfterMissions} missions',
                            style: const TextStyle(
                              fontSize: 12.5,
                              color: Palette.ink,
                            ),
                          ),
                          if (here)
                            const Text(
                              'You are here!',
                              style: TextStyle(
                                fontSize: 13,
                                fontWeight: FontWeight.w900,
                                color: Palette.accent,
                              ),
                            ),
                        ],
                      ),
                    ),
                  ),
                );
              },
            ),
        ],
      ),
    );
  }
}
