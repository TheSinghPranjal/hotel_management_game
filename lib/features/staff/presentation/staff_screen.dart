import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/game_controller.dart';
import '../../../core/art/character_painter.dart';
import '../../../core/art/palette.dart';
import '../../../core/engine/enums.dart';
import '../../../ui/widgets/art_widgets.dart';
import '../../hotel_world/domain/game_engine.dart';
import '../domain/staff_member.dart';

String departmentLabel(Department d) => switch (d) {
  Department.reception => 'Reception',
  Department.bellhop => 'Luggage',
  Department.housekeeping => 'Rooms',
  Department.kitchen => 'Kitchen',
  Department.restaurant => 'Restaurant',
  Department.pool => 'Pool',
  Department.spa => 'Spa',
  Department.playroom => 'Playroom',
  Department.laundry => 'Laundry',
  Department.maintenance => 'Repairs',
  Department.garden => 'Garden',
  Department.events => 'Parties',
};

/// Hire helpers and give them a job; they quietly help every little while.
class StaffScreen extends ConsumerWidget {
  const StaffScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final gs = ref.watch(gameProvider);
    final staff = gs.hotel.staff;
    return Container(
      color: Palette.paper,
      padding: const EdgeInsets.all(8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Text(
                'Hotel helpers',
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.w900,
                  color: Palette.ink,
                ),
              ),
              const Spacer(),
              const Text(
                'Helpers work by themselves ',
                style: TextStyle(fontSize: 13),
              ),
              Switch(
                key: const Key('staff_auto'),
                value: gs.settings.staffAutomation,
                activeThumbColor: Palette.garden,
                onChanged: (v) => ref
                    .read(gameProvider.notifier)
                    .updateSettings(gs.settings.copyWith(staffAutomation: v)),
              ),
            ],
          ),
          Expanded(
            child: ListView(
              scrollDirection: Axis.horizontal,
              children: [
                for (final m in staff)
                  _StaffCard(
                    member: m,
                    missions: gs.progress.missionsCompleted,
                    coins: gs.progress.coins,
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _StaffCard extends ConsumerWidget {
  const _StaffCard({
    required this.member,
    required this.missions,
    required this.coins,
  });
  final StaffMember member;
  final int missions;
  final int coins;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final unlocked = GameEngine.staff.isUnlocked(member, missions);
    final home = member.role.homeDepartment;
    final options = [home];
    return Container(
      width: 200,
      margin: const EdgeInsets.only(right: 8),
      child: PaperCard(
        color: member.hired ? Palette.softGreen : Palette.cream,
        padding: const EdgeInsets.all(8),
        child: Column(
          children: [
            Expanded(
              child: FittedBox(
                child: CharacterView(
                  member.characterId,
                  pose: member.hired
                      ? (member.currentTaskId != null
                            ? Pose.carrying
                            : Pose.happy)
                      : Pose.idle,
                  height: 140,
                  animate: member.hired,
                ),
              ),
            ),
            Text(
              member.name,
              style: const TextStyle(
                fontSize: 17,
                fontWeight: FontWeight.w900,
                color: Palette.ink,
              ),
            ),
            Text(
              member.skill,
              textAlign: TextAlign.center,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(fontSize: 12, color: Palette.ink),
            ),
            const SizedBox(height: 6),
            if (!unlocked)
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const GlyphIcon(Glyph.lock, size: 22),
                  Text(
                    ' After ${member.unlockAfterMissions} missions',
                    style: const TextStyle(fontSize: 12.5),
                  ),
                ],
              )
            else if (!member.hired)
              StoryButton(
                key: Key('hire_${member.staffId}'),
                label: 'Hire ${member.hireCost}',
                compact: true,
                enabled: coins >= member.hireCost,
                icon: const GlyphIcon(Glyph.coin, size: 22),
                onTap: () => ref.act((e) => e.hire(member.staffId)),
              )
            else
              Wrap(
                spacing: 4,
                runSpacing: 4,
                alignment: WrapAlignment.center,
                children: [
                  for (final d in options)
                    ChoiceChip(
                      key: Key('assign_${member.staffId}_${d.name}'),
                      label: Text(departmentLabel(d)),
                      selected: member.assignedDepartment == d,
                      selectedColor: Palette.yellow,
                      onSelected: (_) =>
                          ref.act((e) => e.assignStaff(member.staffId, d)),
                    ),
                  ChoiceChip(
                    key: Key('rest_${member.staffId}'),
                    label: const Text('Rest'),
                    selected: member.assignedDepartment == null,
                    selectedColor: Palette.lavender,
                    onSelected: (_) =>
                        ref.act((e) => e.assignStaff(member.staffId, null)),
                  ),
                ],
              ),
          ],
        ),
      ),
    );
  }
}
