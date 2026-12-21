import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/game_controller.dart';
import '../../../core/art/character_painter.dart';
import '../../../core/art/palette.dart';
import '../../../core/art/scenes_more.dart';
import '../../../core/engine/enums.dart';
import '../../../core/engine/items.dart';
import '../../../ui/widgets/art_widgets.dart';
import '../../../ui/widgets/collapsible_panel.dart';
import '../../../ui/widgets/scene_stage.dart';
import '../../decoration/data/decor_catalog.dart';
import '../../hotel_world/domain/game_engine.dart';
import '../../hotel_world/domain/hotel_state.dart';
import '../../housekeeping/presentation/mess_widgets.dart';
import '../domain/restaurant_service.dart';
import '../domain/restaurant_state.dart';

/// Kitchen (cook in 2–4 picks), dining room (serve, clear), sink, buffet.
class RestaurantScreen extends ConsumerStatefulWidget {
  const RestaurantScreen({super.key, this.cook});
  final String? cook;
  @override
  ConsumerState<RestaurantScreen> createState() => _RestaurantScreenState();
}

class _RestaurantScreenState extends ConsumerState<RestaurantScreen> {
  static const tableFeet = [
    Offset(720, 660),
    Offset(1060, 660),
    Offset(680, 870),
    Offset(1080, 870),
  ];

  /// Ready-to-serve foods kept under the buffet (also used to refill it).
  static const counterFoods = [...buffetTrays, ItemType.milk];

  @override
  void initState() {
    super.initState();
    final dish = ItemType.values
        .where((e) => e.name == widget.cook)
        .firstOrNull;
    if (dish != null) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted) return;
        final h = ref.read(gameProvider).hotel;
        if (h.restaurant.cooking == null) ref.act((e) => e.startCooking(dish));
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final h = ref.watch(gameProvider).hotel;
    final r = h.restaurant;
    final level = h.upgradeLevel(UpgradeTarget.restaurant);
    final prepared = r.prepared.entries
        .expand((e) => List.filled(e.value, e.key))
        .toList();

    return SceneStage(
      painter: RestaurantPainter(
        level: level,
        kitchenLevel: h.upgradeLevel(UpgradeTarget.kitchen),
      ),
      pieces: [
        for (final t in r.tables) ..._tablePieces(h, t, level),
        // Dishes waiting on the kitchen pass.
        for (var i = 0; i < prepared.length && i < 6; i++)
          StagePiece(
            Rect.fromLTWH(20.0 + (i % 3) * 90, 312.0 - (i ~/ 3) * 80, 90, 90),
            DraggableThing(
              key: Key('pass_${prepared[i].name}_$i'),
              data: DragItem.item(prepared[i]),
              child: ItemIcon(prepared[i], size: 90),
            ),
          ),
        // Sink with dirty dishes: tap to wash one.
        StagePiece(
          const Rect.fromLTWH(300, 400, 180, 110),
          Bouncy(
            key: const Key('sink_wash'),
            semantics: 'Wash a dish',
            onTap: r.dirtyDishes > 0
                ? () => ref.act((e) => e.washDish())
                : null,
            child: Stack(
              children: [
                Row(
                  children: [
                    for (var i = 0; i < r.dirtyDishes && i < 3; i++)
                      const Expanded(
                        child: FittedBox(child: ItemIcon(ItemType.dirtyPlate)),
                      ),
                  ],
                ),
                if (r.dirtyDishes > 0)
                  Positioned(
                    right: 0,
                    top: 0,
                    child: CountBadge(r.dirtyDishes),
                  ),
              ],
            ),
          ),
        ),
        // Buffet trays.
        for (var i = 0; i < buffetTrays.length; i++)
          StagePiece(
            Rect.fromLTWH(1300.0 + i * 70, 330, 70, 100),
            DropSpot(
              key: Key('buffet_${buffetTrays[i].name}'),
              accepts: (d) => d.item == buffetTrays[i],
              onDrop: (_) => ref.act((e) => e.refillBuffet(buffetTrays[i])),
              child: Bouncy(
                semantics: 'Refill ${itemLabel(buffetTrays[i])}',
                onTap: () => ref.act((e) => e.refillBuffet(buffetTrays[i])),
                child: _BuffetTray(
                  food: buffetTrays[i],
                  level: r.buffet[buffetTrays[i]] ?? 0,
                ),
              ),
            ),
          ),
        for (var i = 0; i < counterFoods.length; i++)
          StagePiece(
            Rect.fromLTWH(1292.0 + i * 60, 560, 58, 64),
            DraggableThing(
              key: Key('pantry_${counterFoods[i].name}'),
              data: DragItem.item(counterFoods[i]),
              child: ItemIcon(counterFoods[i], size: 58),
            ),
          ),
      ],
      overlay: [
        Positioned(
          left: 8,
          top: 8,
          width: 250,
          child: CollapsiblePanel(
            title: 'Kitchen',
            icon: const ItemIcon(ItemType.pan),
            forceOpen: h.restaurant.cooking != null,
            child: _KitchenPanel(hotel: h),
          ),
        ),
        Positioned(
          right: 8,
          bottom: 8,
          child: StoryButton(
            key: const Key('invite_diner'),
            label: 'Open the door',
            compact: true,
            color: Palette.softGreen,
            icon: const GlyphIcon(Glyph.bell, size: 22),
            onTap: () => ref.act((e) => e.inviteDiner()),
          ),
        ),
      ],
    );
  }

  List<StagePiece> _tablePieces(HotelState h, TableState t, int level) {
    final foot = tableFeet[t.index % tableFeet.length];
    final guest = h.guest(t.guestId);
    final pieces = <StagePiece>[];
    if (guest != null &&
        (t.phase == TablePhase.waiting || t.phase == TablePhase.eating)) {
      pieces.add(
        StagePiece.standing(
          foot.translate(0, -60),
          const Size(170, 220),
          CharacterView(
            guest.characterId,
            pose: t.phase == TablePhase.eating ? Pose.eating : Pose.sitting,
            height: 220,
          ),
        ),
      );
    }
    pieces.add(
      StagePiece.standing(
        foot,
        const Size(300, 210),
        DropSpot(
          key: Key('table_${t.index}'),
          accepts: (d) => d.kind == 'item' && t.phase == TablePhase.waiting,
          onDrop: (d) => ref.act((e) => e.serve(t.index, d.item!)),
          child: Bouncy(
            semantics: 'Table ${t.index + 1}',
            onTap: switch (t.phase) {
              TablePhase.eating => () => ref.act((e) => e.finishMeal(t.index)),
              TablePhase.dirty => () => ref.act((e) => e.clearTable(t.index)),
              _ => null,
            },
            child: Stack(
              alignment: Alignment.bottomCenter,
              children: [
                Positioned.fill(
                  child: FittedBox(
                    fit: BoxFit.fill,
                    child: DecorIcon(
                      DecorKind.table,
                      level >= 1 ? Palette.rose : Palette.wood,
                      size: 160,
                    ),
                  ),
                ),
                if (t.phase == TablePhase.eating && t.order != null)
                  FractionallySizedBox(
                    heightFactor: .5,
                    child: FittedBox(child: ItemIcon(t.order!, size: 80)),
                  ),
                if (t.phase == TablePhase.dirty)
                  const FractionallySizedBox(
                    heightFactor: .5,
                    child: FittedBox(
                      child: ItemIcon(ItemType.dirtyPlate, size: 80),
                    ),
                  ),
                if (level >= 3 && t.phase != TablePhase.dirty)
                  const Align(
                    alignment: Alignment(.8, .2),
                    child: FractionallySizedBox(
                      heightFactor: .3,
                      child: FittedBox(child: ItemIcon(ItemType.flower)),
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
    if (t.phase == TablePhase.waiting && t.order != null) {
      pieces.add(
        StagePiece.standing(
          foot.translate(0, -270),
          const Size(130, 120),
          _OrderBubble(order: t.order!),
        ),
      );
    }
    if (t.phase == TablePhase.eating) {
      pieces.add(
        StagePiece.standing(
          foot.translate(0, -280),
          const Size(320, 90),
          const _Bubble(text: 'Yum! Tap when done'),
        ),
      );
    }
    if (t.phase == TablePhase.dirty) {
      pieces.add(
        StagePiece.standing(
          foot.translate(0, -120),
          const Size(130, 80),
          const PulseGlow(),
        ),
      );
    }
    return pieces;
  }
}

class _KitchenPanel extends ConsumerWidget {
  const _KitchenPanel({required this.hotel});
  final HotelState hotel;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final c = hotel.restaurant.cooking;
    if (c == null) {
      final wanted = {
        for (final t in hotel.restaurant.tables)
          if (t.phase == TablePhase.waiting &&
              t.order != null &&
              recipes.containsKey(t.order))
            t.order!,
        for (final t in hotel.openTasks)
          if (t.taskType == TaskType.roomService)
            for (final i in t.requiredItems.keys)
              if (recipes.containsKey(i)) i,
      };
      return PaperCard(
        padding: const EdgeInsets.all(8),
        color: Palette.cream.withValues(alpha: .95),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text(
              'What shall we cook?',
              style: TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.w900,
                color: Palette.ink,
              ),
            ),
            const SizedBox(height: 4),
            Wrap(
              spacing: 4,
              runSpacing: 4,
              children: [
                for (final d in recipes.keys)
                  Bouncy(
                    key: Key('cook_${d.name}'),
                    semantics: 'Cook ${itemLabel(d)}',
                    onTap: () => ref.act((e) => e.startCooking(d)),
                    child: Container(
                      padding: const EdgeInsets.all(2),
                      decoration: BoxDecoration(
                        color: wanted.contains(d)
                            ? Palette.yellow
                            : Colors.transparent,
                        borderRadius: BorderRadius.circular(10),
                        border: wanted.contains(d)
                            ? Border.all(color: Palette.gold, width: 2)
                            : null,
                      ),
                      child: ItemIcon(d, size: 40),
                    ),
                  ),
              ],
            ),
          ],
        ),
      );
    }
    final steps = recipes[c.dish]!;
    final choices = GameEngine.restaurant.stepChoices(c.dish, c.stepIndex);
    return PaperCard(
      key: const Key('cooking_panel'),
      padding: const EdgeInsets.all(8),
      color: Palette.cream.withValues(alpha: .97),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            children: [
              ItemIcon(c.dish, size: 36),
              const SizedBox(width: 4),
              Expanded(
                child: Text(
                  itemLabel(c.dish),
                  style: const TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w900,
                    color: Palette.ink,
                  ),
                ),
              ),
              ProgressPips(done: c.stepIndex, total: steps.length, size: 12),
            ],
          ),
          const SizedBox(height: 4),
          Text(
            steps[c.stepIndex].verb,
            style: const TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w800,
              color: Palette.accent,
            ),
          ),
          const SizedBox(height: 6),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: [
              for (final ch in choices)
                Bouncy(
                  key: Key('step_${ch.name}'),
                  semantics: itemLabel(ch),
                  onTap: () => ref.act((e) => e.cookStep(ch)),
                  child: Container(
                    padding: const EdgeInsets.all(4),
                    decoration: BoxDecoration(
                      color: Palette.wall,
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(color: Palette.wood, width: 2),
                    ),
                    child: ItemIcon(ch, size: 52),
                  ),
                ),
            ],
          ),
        ],
      ),
    );
  }
}

class _BuffetTray extends StatelessWidget {
  const _BuffetTray({required this.food, required this.level});
  final ItemType food;
  final int level;
  @override
  Widget build(BuildContext context) => Column(
    mainAxisAlignment: MainAxisAlignment.end,
    children: [
      for (var i = 0; i < 3; i++)
        Expanded(
          child: Opacity(
            opacity: i >= 3 - level ? 1 : .15,
            child: FittedBox(child: ItemIcon(food, size: 60)),
          ),
        ),
      const Expanded(
        child: FittedBox(child: ItemIcon(ItemType.tray, size: 60)),
      ),
    ],
  );
}

class _OrderBubble extends StatelessWidget {
  const _OrderBubble({required this.order});
  final ItemType order;
  @override
  Widget build(BuildContext context) => Container(
    decoration: BoxDecoration(
      color: Palette.cream,
      borderRadius: BorderRadius.circular(40),
      border: Border.all(color: Palette.wood, width: 2),
    ),
    padding: const EdgeInsets.all(4),
    child: FittedBox(child: ItemIcon(order, size: 80)),
  );
}

class _Bubble extends StatelessWidget {
  const _Bubble({required this.text});
  final String text;
  @override
  Widget build(BuildContext context) => FittedBox(
    child: Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: Palette.cream,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: Palette.wood, width: 1.5),
      ),
      child: Text(
        text,
        style: const TextStyle(fontWeight: FontWeight.w800, color: Palette.ink),
      ),
    ),
  );
}
