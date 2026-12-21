import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/game_controller.dart';
import '../../../core/art/palette.dart';
import '../../../core/engine/enums.dart';
import '../../../core/engine/items.dart';
import '../../../ui/widgets/art_widgets.dart';
import '../../guests/domain/entities/guest.dart';
import '../../hotel_world/domain/hotel_state.dart';
import '../../rooms/domain/entities/hotel_room.dart';
import '../../rooms/domain/room_state_manager.dart';

Color roomStateColor(RoomState s) => switch (s) {
  RoomState.ready || RoomState.available => Palette.garden,
  RoomState.occupied => Palette.sky,
  RoomState.checkoutPending ||
  RoomState.needsCleaning ||
  RoomState.cleaning => Palette.rose,
  RoomState.inspection => Palette.yellow,
  RoomState.maintenance => Palette.lavender,
  RoomState.locked => Palette.wall,
};

String roomStateLabel(RoomState s) => switch (s) {
  RoomState.ready || RoomState.available => 'Ready!',
  RoomState.occupied => 'Guests inside',
  RoomState.checkoutPending => 'Guests leaving',
  RoomState.needsCleaning || RoomState.cleaning => 'Needs tidying',
  RoomState.inspection => 'Check it',
  RoomState.maintenance => 'Being fixed',
  RoomState.locked => 'Not open yet',
};

/// The reception's room board: pick a room that fits the guest.
class RoomBoard extends ConsumerWidget {
  const RoomBoard({super.key, required this.guest});
  final Guest guest;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final h = ref.watch(gameProvider).hotel;
    final res = h.reservation(guest.reservationId);
    final floors = <int, List<HotelRoom>>{};
    for (final r in h.rooms) {
      floors.putIfAbsent(r.floorNumber, () => []).add(r);
    }
    return Dialog(
      backgroundColor: Colors.transparent,
      insetPadding: const EdgeInsets.all(12),
      child: PaperCard(
        color: Palette.paper,
        border: Palette.wood,
        padding: const EdgeInsets.all(14),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Row(
              children: [
                CharacterView(guest.characterId, height: 56, animate: false),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    res?.roomType != null
                        ? 'Which room for ${guest.partySize}? They like a ${roomTypeLabel(res!.roomType!)}.'
                        : 'Which room for ${guest.partySize}?',
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w800,
                      color: Palette.ink,
                    ),
                  ),
                ),
                Bouncy(
                  semantics: 'Close',
                  onTap: () => Navigator.of(context).pop(),
                  child: const GlyphIcon(Glyph.back, size: 34),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Flexible(
              child: SingleChildScrollView(
                child: Column(
                  children: [
                    for (final f
                        in floors.keys.toList()..sort((a, b) => b.compareTo(a)))
                      Padding(
                        padding: const EdgeInsets.only(bottom: 6),
                        child: Row(
                          children: [
                            SizedBox(
                              width: 56,
                              child: Text(
                                'Floor $f',
                                style: const TextStyle(
                                  fontWeight: FontWeight.w800,
                                  color: Palette.inkSoft,
                                ),
                              ),
                            ),
                            Expanded(
                              child: Wrap(
                                spacing: 8,
                                runSpacing: 8,
                                children: [
                                  for (final r in floors[f]!)
                                    RoomTile(
                                      room: r,
                                      fits:
                                          res != null &&
                                          const RoomAvailabilityValidator()
                                                  .canAssign(r, res) ==
                                              null,
                                      onTap: () {
                                        final ok = ref
                                            .read(gameProvider.notifier)
                                            .act(
                                              (e) => e.assignRoom(
                                                guest.guestId,
                                                r.roomId,
                                              ),
                                            );
                                        if (ok) Navigator.of(context).pop();
                                      },
                                    ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class RoomTile extends StatelessWidget {
  const RoomTile({
    super.key,
    required this.room,
    required this.fits,
    required this.onTap,
  });
  final HotelRoom room;
  final bool fits;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final c = roomStateColor(room.roomState);
    return Bouncy(
      key: Key('room_tile_${room.roomId}'),
      semantics: 'Room ${room.roomNumber}',
      onTap: onTap,
      child: Container(
        width: 132,
        padding: const EdgeInsets.all(6),
        decoration: BoxDecoration(
          color: c.withValues(
            alpha: room.roomState == RoomState.locked ? .4 : .75,
          ),
          borderRadius: BorderRadius.circular(14),
          border: Border.all(
            color: fits ? Palette.gold : Palette.pencil(c),
            width: fits ? 4 : 2,
          ),
          boxShadow: fits
              ? const [
                  BoxShadow(
                    color: Color(0x66F4D795),
                    blurRadius: 10,
                    spreadRadius: 2,
                  ),
                ]
              : null,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Text(
                  '${room.roomNumber}',
                  style: const TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.w900,
                    color: Palette.ink,
                  ),
                ),
                const Spacer(),
                if (room.roomState == RoomState.locked)
                  const GlyphIcon(Glyph.lock, size: 20)
                else if (fits)
                  const GlyphIcon(Glyph.star, size: 22),
              ],
            ),
            Text(
              roomTypeLabel(room.roomType),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w700,
                color: Palette.ink,
              ),
            ),
            Row(
              children: [
                for (var i = 0; i < room.capacity; i++)
                  const Padding(
                    padding: EdgeInsets.only(right: 1),
                    child: GlyphIcon(Glyph.people, size: 16),
                  ),
              ],
            ),
            Text(
              roomStateLabel(room.roomState),
              style: const TextStyle(fontSize: 12, color: Palette.ink),
            ),
          ],
        ),
      ),
    );
  }
}

/// Small helper used by several screens.
String guestTitle(HotelState h, Guest g) {
  final r = h.room(g.assignedRoomId);
  return r == null ? '' : 'Room ${r.roomNumber}';
}
