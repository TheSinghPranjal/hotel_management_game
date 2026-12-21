import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/game_controller.dart';
import '../../../core/art/palette.dart';
import '../../../core/art/scenes_more.dart';
import '../../../core/audio/audio_manager.dart';
import '../../../core/engine/enums.dart';
import '../../../core/engine/items.dart';
import '../../../ui/widgets/art_widgets.dart';
import '../../../ui/widgets/scene_stage.dart';
import '../../decoration/data/decor_catalog.dart';
import '../../facilities/data/chore_catalog.dart';
import '../../facilities/presentation/chore_board.dart';
import '../../hotel_world/domain/hotel_state.dart';
import '../domain/maintenance_issue.dart';

/// Workshop: pick something that needs fixing, use the right tool, tap.
class MaintenanceScreen extends ConsumerStatefulWidget {
  const MaintenanceScreen({super.key, this.issueId});
  final String? issueId;
  @override
  ConsumerState<MaintenanceScreen> createState() => _MaintenanceScreenState();
}

class _MaintenanceScreenState extends ConsumerState<MaintenanceScreen> {
  String? _selected;
  final Map<int, int> _taps = {};

  @override
  void initState() {
    super.initState();
    _selected = widget.issueId;
  }

  void _select(String id) => setState(() {
    _selected = id;
    _taps.clear();
  });

  @override
  Widget build(BuildContext context) {
    final h = ref.watch(gameProvider).hotel;
    final open = h.issues.where((i) => !i.fixed).toList();
    final issue =
        open.where((i) => i.issueId == _selected).firstOrNull ??
        open.firstOrNull;
    final steps = issue == null
        ? const <ChoreTarget>[]
        : issueSteps[issue.kind] ?? const [];

    return SceneStage(
      painter: const WorkshopPainter(),
      pieces: [
        if (issue != null)
          StagePiece.centered(
            const Offset(800, 470),
            const Size(460, 460),
            IgnorePointer(child: _IssueObject(kind: issue.kind)),
          ),
        if (issue != null)
          ...chorePieces(
            keyPrefix: 'fix',
            targets: steps,
            done: issue.doneTargets,
            taps: _taps,
            onTap: (i) {
              final n = (_taps[i] ?? 0) + 1;
              if (n < steps[i].taps) {
                ref.read(audioProvider).play(Sfx.hammer);
                setState(() => _taps[i] = n);
              } else {
                ref.act((e) => e.applyFix(issue.issueId, i));
              }
            },
            onDrop: (i, item) =>
                ref.act((e) => e.applyFix(issue.issueId, i, item: item)),
          ),
      ],
      overlay: [
        Positioned(
          left: 8,
          top: 8,
          bottom: 8,
          width: 200,
          child: ListView(
            children: [
              PaperCard(
                padding: const EdgeInsets.all(8),
                child: Text(
                  open.isEmpty
                      ? 'Everything works! Well done.'
                      : 'Things to fix',
                  style: const TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w900,
                    color: Palette.ink,
                  ),
                ),
              ),
              for (final i in open)
                Padding(
                  padding: const EdgeInsets.only(top: 6),
                  child: Bouncy(
                    key: Key('issue_${i.issueId}'),
                    semantics: issueTitles[i.kind],
                    onTap: () => _select(i.issueId),
                    child: PaperCard(
                      color: i.issueId == issue?.issueId
                          ? Palette.yellow
                          : Palette.cream,
                      padding: const EdgeInsets.all(6),
                      child: Row(
                        children: [
                          ItemIcon(
                            spotIcon(issueSteps[i.kind]!.first.spot),
                            size: 32,
                          ),
                          const SizedBox(width: 4),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  issueTitles[i.kind] ?? '',
                                  style: const TextStyle(
                                    fontSize: 13,
                                    fontWeight: FontWeight.w800,
                                    color: Palette.ink,
                                  ),
                                ),
                                Text(
                                  _where(h, i),
                                  style: const TextStyle(
                                    fontSize: 11.5,
                                    color: Palette.inkSoft,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ),
        if (issue != null)
          const Positioned(
            left: 0,
            right: 0,
            bottom: 8,
            child: Center(child: ToolTray(items: toolTray)),
          ),
      ],
    );
  }

  String _where(HotelState h, MaintenanceIssue i) {
    final r = h.room(i.roomId);
    if (r != null) return 'Room ${r.roomNumber}';
    if (i.facilityId != null) return facilityLabel(i.facilityId!);
    return 'Hotel';
  }
}

class _IssueObject extends StatelessWidget {
  const _IssueObject({required this.kind});
  final IssueKind kind;
  @override
  Widget build(BuildContext context) => FittedBox(
    child: switch (kind) {
      IssueKind.bulb => const DecorIcon(
        DecorKind.lamp,
        Palette.yellow,
        size: 300,
      ),
      IssueKind.brokenChair => const DecorIcon(
        DecorKind.chair,
        Palette.wood,
        size: 300,
      ),
      IssueKind.dirtyWindow => const DecorIcon(
        DecorKind.mirror,
        Palette.cream,
        size: 300,
      ),
      IssueKind.plants => const DecorIcon(
        DecorKind.plant,
        Palette.accent,
        size: 300,
      ),
      IssueKind.squeakyDoor => const SizedBox(
        width: 180,
        height: 330,
        child: CustomPaint(painter: DoorPainter(number: 0, color: Palette.sky)),
      ),
      IssueKind.soapDispenser => const ItemIcon(ItemType.soapBottle, size: 300),
      IssueKind.poolCleaning => const ItemIcon(ItemType.footBath, size: 300),
      IssueKind.leakyTap => const ItemIcon(ItemType.footBath, size: 300),
      IssueKind.elevator => Container(
        width: 200,
        height: 300,
        decoration: BoxDecoration(
          color: Palette.cream,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: Palette.woodDark, width: 6),
        ),
        child: const Column(
          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
          children: [
            GlyphIcon(Glyph.arrowUp, size: 90),
            GlyphIcon(Glyph.arrowDown, size: 90),
          ],
        ),
      ),
    },
  );
}
