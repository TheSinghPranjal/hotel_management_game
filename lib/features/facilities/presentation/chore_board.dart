import 'package:flutter/material.dart';

import '../../../core/art/palette.dart';
import '../../../core/engine/enums.dart';
import '../../../core/engine/items.dart';
import '../../../core/art/scenes.dart';
import '../../../ui/widgets/art_widgets.dart';
import '../../../ui/widgets/scene_stage.dart';
import '../../housekeeping/presentation/mess_widgets.dart';
import '../data/chore_catalog.dart';

/// What a tap-target looks like before it is done.
ItemType spotIcon(SpotKind s) => switch (s) {
  SpotKind.puddle || SpotKind.fountain || SpotKind.faucet => ItemType.water,
  SpotKind.dirtSpot || SpotKind.window => ItemType.cloth,
  SpotKind.crumbs => ItemType.cookies,
  SpotKind.leaf || SpotKind.path => ItemType.broom,
  SpotKind.kidSwimmer || SpotKind.playKid || SpotKind.ballPit => ItemType.ball,
  SpotKind.guestSeat || SpotKind.lounger => ItemType.towel,
  SpotKind.massageTable => ItemType.sheet,
  SpotKind.candle => ItemType.candle,
  SpotKind.musicPlayer => ItemType.musicBox,
  SpotKind.footBathSpot => ItemType.footBath,
  SpotKind.toyBox || SpotKind.toyShelf || SpotKind.toyBasket => ItemType.blocks,
  SpotKind.bookShelf || SpotKind.shelfSlot => ItemType.book,
  SpotKind.flowerBed || SpotKind.pot || SpotKind.plant => ItemType.flower,
  SpotKind.lanternHook => ItemType.lantern,
  SpotKind.partyTable || SpotKind.cakeStand => ItemType.cake,
  SpotKind.balloonPost => ItemType.balloon,
  SpotKind.garlandPost => ItemType.garland,
  SpotKind.drinkTray => ItemType.tray,
  SpotKind.umbrellaBase => ItemType.umbrella,
  SpotKind.slipperMat => ItemType.slippers,
  SpotKind.lamp => ItemType.bulb,
  SpotKind.chair => ItemType.glue,
  SpotKind.dispenser => ItemType.soapBottle,
  SpotKind.elevatorPanel => ItemType.toolbox,
  SpotKind.doorHinge => ItemType.oilCan,
};

/// Stage pieces for the targets of one chore (or one repair).
List<StagePiece> chorePieces({
  required List<ChoreTarget> targets,
  required Set<int> done,
  required Map<int, int> taps,
  required void Function(int index) onTap,
  required void Function(int index, ItemType item) onDrop,
  String keyPrefix = 'target',
}) => [
  for (var i = 0; i < targets.length; i++)
    StagePiece.centered(
      Offset(targets[i].x * kSceneW, targets[i].y * kSceneH),
      const Size(150, 150),
      _TargetSpot(
        key: Key('${keyPrefix}_$i'),
        target: targets[i],
        done: done.contains(i),
        tapsLeft: targets[i].taps - (taps[i] ?? 0),
        onTap: () => onTap(i),
        onDrop: (item) => onDrop(i, item),
      ),
    ),
];

class _TargetSpot extends StatelessWidget {
  const _TargetSpot({
    super.key,
    required this.target,
    required this.done,
    required this.tapsLeft,
    required this.onTap,
    required this.onDrop,
  });
  final ChoreTarget target;
  final bool done;
  final int tapsLeft;
  final VoidCallback onTap;
  final void Function(ItemType) onDrop;

  @override
  Widget build(BuildContext context) {
    if (done) {
      return IgnorePointer(
        child: Stack(
          alignment: Alignment.center,
          children: [
            FractionallySizedBox(
              widthFactor: .8,
              heightFactor: .8,
              child: FittedBox(
                child: ItemIcon(
                  target.item ?? spotIcon(target.spot),
                  size: 100,
                ),
              ),
            ),
            const Align(
              alignment: Alignment.topRight,
              child: FractionallySizedBox(
                widthFactor: .3,
                heightFactor: .3,
                child: FittedBox(child: GlyphIcon(Glyph.check)),
              ),
            ),
          ],
        ),
      );
    }
    if (target.isTap) {
      return Bouncy(
        semantics: 'Tap to help',
        onTap: onTap,
        child: PulseGlow(
          child: Stack(
            alignment: Alignment.center,
            children: [
              FractionallySizedBox(
                widthFactor: .7,
                heightFactor: .7,
                child: FittedBox(
                  child: ItemIcon(spotIcon(target.spot), size: 100),
                ),
              ),
              if (target.taps > 1)
                Align(
                  alignment: Alignment.bottomRight,
                  child: CountBadge(tapsLeft, color: Palette.yellow),
                ),
            ],
          ),
        ),
      );
    }
    return DropSpot(
      showIdle: true,
      radius: 40,
      accepts: (d) => d.kind == 'item',
      onDrop: (d) => onDrop(d.item!),
      child: Center(
        child: FractionallySizedBox(
          widthFactor: .7,
          heightFactor: .7,
          child: FittedBox(child: ItemIcon(target.item!, size: 100, dim: true)),
        ),
      ),
    );
  }
}

/// The tray of items/tools for the current chore.
class ToolTray extends StatelessWidget {
  const ToolTray({super.key, required this.items});
  final List<ItemType> items;
  @override
  Widget build(BuildContext context) => items.isEmpty
      ? const SizedBox.shrink()
      : PaperCard(
          color: Palette.softGreen.withValues(alpha: .95),
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
          child: SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                for (final i in items)
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 4),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        DraggableThing(
                          key: Key('tool_${i.name}'),
                          data: DragItem.item(i),
                          child: ItemIcon(i, size: 54),
                        ),
                        Text(
                          itemLabel(i),
                          style: const TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w700,
                            color: Palette.ink,
                          ),
                        ),
                      ],
                    ),
                  ),
              ],
            ),
          ),
        );
}
