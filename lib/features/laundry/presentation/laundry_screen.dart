import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/game_controller.dart';
import '../../../core/art/palette.dart';
import '../../../core/art/scenes_more.dart';
import '../../../core/audio/audio_manager.dart';
import '../../../core/engine/enums.dart';
import '../../../ui/widgets/art_widgets.dart';
import '../../../ui/widgets/collapsible_panel.dart';
import '../../../ui/widgets/scene_stage.dart';
import '../../facilities/data/chore_catalog.dart';
import '../../facilities/presentation/chore_board.dart';
import '../../hotel_world/domain/hotel_state.dart';
import '../../housekeeping/presentation/mess_widgets.dart';
import '../domain/laundry_state.dart';

/// Sort → wash → dry → fold → shelve. Clean linen goes back to the store
/// that housekeeping uses.
class LaundryScreen extends ConsumerStatefulWidget {
  const LaundryScreen({super.key});
  @override
  ConsumerState<LaundryScreen> createState() => _LaundryScreenState();
}

class _LaundryScreenState extends ConsumerState<LaundryScreen>
    with SingleTickerProviderStateMixin {
  late final AnimationController _spin = AnimationController(
    vsync: this,
    duration: const Duration(seconds: 2),
  )..repeat();
  Timer? _cycle;
  bool _cycleDone = false;
  final Map<int, int> _taps = {};

  static const cycle = Duration(milliseconds: 2600);

  @override
  void dispose() {
    _cycle?.cancel();
    _spin.dispose();
    super.dispose();
  }

  void _runCycle() {
    _cycle?.cancel();
    setState(() => _cycleDone = false);
    _cycle = Timer(cycle, () {
      if (mounted) setState(() => _cycleDone = true);
    });
  }

  void _tapWasher(LaundryState l) {
    if (l.stage == LaundryStage.idle) {
      if (ref.act((e) => e.startWash())) _runCycle();
    } else if (l.stage == LaundryStage.washing) {
      if (_cycleDone || _cycle == null) ref.act((e) => e.finishWash());
    } else {
      ref.act((e) => e.startWash());
    }
  }

  void _tapDryer(LaundryState l) {
    if (l.stage == LaundryStage.washed) {
      if (ref.act((e) => e.startDry())) {
        ref.read(audioProvider).play(Sfx.washer);
        _runCycle();
      }
    } else if (l.stage == LaundryStage.drying) {
      if (_cycleDone || _cycle == null) ref.act((e) => e.finishDry());
    } else {
      ref.act((e) => e.startDry());
    }
  }

  @override
  Widget build(BuildContext context) {
    final h = ref.watch(gameProvider).hotel;
    final l = h.laundry;
    final f = h.facilities[FacilityId.laundry];
    final chore = f?.activeChore;
    final def = chore == null ? null : choreById(chore.choreId);
    final washing = l.stage == LaundryStage.washing;
    final drying = l.stage == LaundryStage.drying;
    final readyToOpen = _cycleDone || _cycle == null;

    return SceneStage(
      painter: LaundryPainter(level: h.upgradeLevel(UpgradeTarget.laundry)),
      pieces: [
        // Dirty laundry pile.
        for (var i = 0; i < l.dirtyTowels && i < 4; i++)
          StagePiece(
            Rect.fromLTWH(40.0 + i * 70, 560, 110, 100),
            DraggableThing(
              key: Key('dirty_towel_$i'),
              data: const DragItem.item(ItemType.dirtyTowel),
              child: const ItemIcon(ItemType.dirtyTowel, size: 110),
            ),
          ),
        for (var i = 0; i < l.dirtySheets && i < 4; i++)
          StagePiece(
            Rect.fromLTWH(40.0 + i * 70, 700, 110, 100),
            DraggableThing(
              key: Key('dirty_sheet_$i'),
              data: const DragItem.item(ItemType.dirtySheet),
              child: const ItemIcon(ItemType.dirtySheet, size: 110),
            ),
          ),
        // Sorting baskets.
        for (final (i, basket, label, count) in [
          (0, ItemType.towel, 'Towels', l.sortedTowels),
          (1, ItemType.sheet, 'Sheets', l.sortedSheets),
        ])
          StagePiece(
            Rect.fromLTWH(360.0 + i * 190, 600, 180, 210),
            DropSpot(
              key: Key('basket_${basket.name}'),
              showIdle: l.hasDirty,
              accepts: (d) =>
                  d.item == ItemType.dirtyTowel ||
                  d.item == ItemType.dirtySheet,
              onDrop: (d) => ref.act((e) => e.sortLaundry(d.item!, basket)),
              child: Column(
                children: [
                  Expanded(
                    child: FittedBox(
                      child: ItemIcon(
                        ItemType.basket,
                        size: 120,
                        tint: i == 0 ? Palette.sky : Palette.cream,
                      ),
                    ),
                  ),
                  FittedBox(
                    child: Text(
                      '$label $count',
                      style: const TextStyle(
                        fontSize: 30,
                        fontWeight: FontWeight.w900,
                        color: Palette.ink,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        // Washer and dryer.
        StagePiece(
          const Rect.fromLTWH(380, 200, 210, 252),
          Bouncy(
            key: const Key('washer'),
            semantics: 'Washing machine',
            onTap: () => _tapWasher(l),
            child: Stack(
              children: [
                Positioned.fill(
                  child: CustomPaint(
                    painter: MachinePainter(
                      dryer: false,
                      running: washing && !readyToOpen,
                      t: _spin,
                      load: [
                        for (
                          var i = 0;
                          i <
                              (washing ? l.batchTowels : l.sortedTowels).clamp(
                                0,
                                3,
                              );
                          i++
                        )
                          Palette.sky,
                        for (
                          var i = 0;
                          i <
                              (washing ? l.batchSheets : l.sortedSheets).clamp(
                                0,
                                3,
                              );
                          i++
                        )
                          Palette.cream,
                      ],
                    ),
                  ),
                ),
                if ((l.stage == LaundryStage.idle && l.hasSorted) ||
                    (washing && readyToOpen))
                  const Positioned.fill(
                    child: PulseGlow(child: SizedBox.expand()),
                  ),
              ],
            ),
          ),
        ),
        StagePiece(
          const Rect.fromLTWH(600, 200, 210, 252),
          Bouncy(
            key: const Key('dryer'),
            semantics: 'Dryer',
            onTap: () => _tapDryer(l),
            child: Stack(
              children: [
                Positioned.fill(
                  child: CustomPaint(
                    painter: MachinePainter(
                      dryer: true,
                      running: drying && !readyToOpen,
                      t: _spin,
                      load: [
                        if (drying || l.stage == LaundryStage.washed) ...[
                          for (var i = 0; i < l.batchTowels.clamp(0, 3); i++)
                            Palette.sky,
                          for (var i = 0; i < l.batchSheets.clamp(0, 3); i++)
                            Palette.cream,
                        ],
                      ],
                    ),
                  ),
                ),
                if (l.stage == LaundryStage.washed || (drying && readyToOpen))
                  const Positioned.fill(
                    child: PulseGlow(child: SizedBox.expand()),
                  ),
              ],
            ),
          ),
        ),
        // Folding table: tap crumpled laundry to fold it.
        if (l.stage == LaundryStage.dried) ...[
          for (var i = 0; i < l.batchTowels && i < 4; i++)
            StagePiece(
              Rect.fromLTWH(770.0 + i * 95, 380, 100, 90),
              Bouncy(
                key: Key('fold_towel_$i'),
                semantics: 'Fold the towel',
                onTap: () => ref.act((e) => e.fold(ItemType.towel)),
                child: const _Crumpled(color: Palette.sky),
              ),
            ),
          for (var i = 0; i < l.batchSheets && i < 4; i++)
            StagePiece(
              Rect.fromLTWH(770.0 + i * 95, 300, 100, 90),
              Bouncy(
                key: Key('fold_sheet_$i'),
                semantics: 'Fold the sheet',
                onTap: () => ref.act((e) => e.fold(ItemType.sheet)),
                child: const _Crumpled(color: Palette.cream),
              ),
            ),
        ],
        // Folded stacks, ready for the shelves.
        if (l.foldedTowels > 0)
          StagePiece(
            const Rect.fromLTWH(860, 500, 130, 120),
            DraggableThing(
              key: const Key('folded_towel'),
              data: const DragItem.item(ItemType.towel),
              child: Stack(
                children: [
                  const ItemIcon(ItemType.towel, size: 120),
                  Positioned(
                    right: 0,
                    top: 0,
                    child: CountBadge(l.foldedTowels),
                  ),
                ],
              ),
            ),
          ),
        if (l.foldedSheets > 0)
          StagePiece(
            const Rect.fromLTWH(1000, 500, 130, 120),
            DraggableThing(
              key: const Key('folded_sheet'),
              data: const DragItem.item(ItemType.sheet),
              child: Stack(
                children: [
                  const ItemIcon(ItemType.sheet, size: 120),
                  Positioned(
                    right: 0,
                    top: 0,
                    child: CountBadge(l.foldedSheets),
                  ),
                ],
              ),
            ),
          ),
        // Linen shelves (the hotel's clean store).
        for (final (y, item) in [
          (150.0, ItemType.towel),
          (300.0, ItemType.sheet),
        ])
          StagePiece(
            Rect.fromLTWH(1250, y, 300, 110),
            DropSpot(
              key: Key('shelf_${item.name}'),
              showIdle: l.foldedTowels + l.foldedSheets > 0,
              accepts: (d) =>
                  d.item == ItemType.towel || d.item == ItemType.sheet,
              onDrop: (d) => ref.act((e) => e.shelve(d.item!, item)),
              child: Row(
                children: [
                  for (
                    var i = 0;
                    i < (h.stock(item) / 3).ceil().clamp(0, 4);
                    i++
                  )
                    Expanded(child: FittedBox(child: ItemIcon(item, size: 80))),
                  const Spacer(),
                  FittedBox(
                    child: Text(
                      ' ${h.stock(item)} ',
                      style: const TextStyle(
                        fontSize: 34,
                        fontWeight: FontWeight.w900,
                        color: Palette.ink,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        if (def != null)
          ...chorePieces(
            targets: def.targets,
            done: chore!.doneTargets,
            taps: _taps,
            onTap: (i) => ref.act((e) => e.applyChore(FacilityId.laundry, i)),
            onDrop: (i, item) =>
                ref.act((e) => e.applyChore(FacilityId.laundry, i, item: item)),
          ),
      ],
      overlay: [
        Positioned(
          left: 8,
          top: 8,
          width: 230,
          child: CollapsiblePanel(
            title: 'Steps',
            icon: const ItemIcon(ItemType.towel),
            child: _LaundryGuide(laundry: l, hotel: h),
          ),
        ),
        if (def != null)
          Positioned(
            left: 0,
            right: 0,
            bottom: 8,
            child: Center(child: ToolTray(items: def.trayItems)),
          ),
      ],
    );
  }
}

class _Crumpled extends StatelessWidget {
  const _Crumpled({required this.color});
  final Color color;
  @override
  Widget build(BuildContext context) => PulseGlow(
    child: FittedBox(child: ItemIcon(ItemType.cloth, size: 90, tint: color)),
  );
}

class _LaundryGuide extends ConsumerWidget {
  const _LaundryGuide({required this.laundry, required this.hotel});
  final LaundryState laundry;
  final HotelState hotel;
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = laundry;
    final step = l.hasDirty
        ? 1
        : l.stage == LaundryStage.idle && l.hasSorted
        ? 2
        : l.stage == LaundryStage.washing ||
              l.stage == LaundryStage.washed ||
              l.stage == LaundryStage.drying
        ? 3
        : l.stage == LaundryStage.dried
        ? 4
        : (l.foldedTowels + l.foldedSheets > 0 ? 5 : 0);
    const labels = [
      'Sort into baskets',
      'Start the washer',
      'Wash & dry',
      'Fold',
      'Put on the shelves',
    ];
    final restock = choresFor(FacilityId.laundry);
    final active = hotel.facilities[FacilityId.laundry]?.activeChore;
    return PaperCard(
      padding: const EdgeInsets.all(8),
      color: Palette.cream.withValues(alpha: .95),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          const Text(
            'Laundry',
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w900,
              color: Palette.ink,
            ),
          ),
          for (var i = 0; i < labels.length; i++)
            Text(
              '${i + 1}. ${labels[i]}',
              style: TextStyle(
                fontSize: 13,
                fontWeight: step == i + 1 ? FontWeight.w900 : FontWeight.w500,
                color: step == i + 1 ? Palette.accent : Palette.ink,
              ),
            ),
          if (step == 0)
            const Text(
              'No dirty laundry. Lovely!',
              style: TextStyle(fontSize: 12.5, color: Palette.inkSoft),
            ),
          const SizedBox(height: 6),
          for (final c in restock)
            Bouncy(
              key: Key('chore_${c.id}'),
              semantics: c.title,
              onTap: active?.choreId == c.id
                  ? null
                  : () =>
                        ref.act((e) => e.startChore(FacilityId.laundry, c.id)),
              child: Row(
                children: [
                  ItemIcon(c.icon, size: 26),
                  const SizedBox(width: 4),
                  Flexible(
                    child: Text(
                      c.title,
                      style: const TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}
