import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/game_controller.dart';
import '../../../core/art/character_painter.dart';
import '../../../core/art/palette.dart';
import '../../../core/art/scenes.dart';
import '../../../core/engine/enums.dart';
import '../../../core/engine/items.dart';
import '../../../ui/widgets/art_widgets.dart';
import '../../../ui/widgets/scene_stage.dart';
import '../../guests/data/characters.dart';
import '../../guests/domain/entities/guest.dart';
import '../../hotel_world/domain/hotel_state.dart';
import '../../progression/data/properties.dart';
import 'room_board.dart';

/// Reception: greet → room board → key → show the way; and check-out.
class LobbyScreen extends ConsumerStatefulWidget {
  const LobbyScreen({super.key, this.guestId});
  final String? guestId;
  @override
  ConsumerState<LobbyScreen> createState() => _LobbyScreenState();
}

class _Walker {
  _Walker(this.id, this.characterId, this.from, this.to);
  final int id;
  final String characterId;
  final Offset from;
  final Offset to;
  Pose get pose => Pose.walk;
}

class _LobbyScreenState extends ConsumerState<LobbyScreen> {
  String? _selected;
  final List<_Walker> _walkers = [];
  int _walkerId = 0;

  static const deskFoot = Offset(800, 880);
  static const elevatorFoot = Offset(1395, 650);
  static const doorFoot = Offset(140, 650);

  @override
  void initState() {
    super.initState();
    _selected = widget.guestId;
  }

  @override
  void didUpdateWidget(LobbyScreen old) {
    super.didUpdateWidget(old);
    if (widget.guestId != null && widget.guestId != old.guestId) {
      _selected = widget.guestId;
    }
  }

  Guest? _active(HotelState h) {
    final all = [...h.arrivalsQueue, ...h.checkoutQueue];
    final sel = all.where((g) => g.guestId == _selected).firstOrNull;
    return sel ?? (all.isEmpty ? null : all.first);
  }

  void _walk(String characterId, Offset from, Offset to) {
    final w = _Walker(++_walkerId, characterId, from, to);
    setState(() => _walkers.add(w));
  }

  @override
  Widget build(BuildContext context) {
    final gs = ref.watch(gameProvider);
    final h = gs.hotel;
    final prop = propertyById(gs.activePropertyId);
    final active = _active(h);
    final waiting = h.arrivalsQueue
        .where((g) => g.guestId != active?.guestId)
        .toList();
    final leaving = h.checkoutQueue
        .where((g) => g.guestId != active?.guestId)
        .toList();
    final checkingOut =
        active != null &&
        (active.guestStatus == GuestStatus.waitingCheckout ||
            active.guestStatus == GuestStatus.checkingOut);
    final room = h.room(active?.assignedRoomId);

    final pieces = <StagePiece>[
      // Desk bell: invite a new guest (free play).
      StagePiece(
        const Rect.fromLTWH(950, 360, 84, 70),
        Bouncy(
          key: const Key('desk_bell'),
          semantics: 'Ring the bell for a new guest',
          onTap: () => ref.act((e) => e.inviteGuest()),
          child: const SizedBox.expand(),
        ),
      ),
      // Queue of other arriving guests by the door.
      for (var i = 0; i < waiting.length && i < 4; i++)
        StagePiece.standing(
          Offset(430.0 - i * 105, 870 - (i % 2) * 14),
          const Size(170, 222),
          Bouncy(
            key: Key('queue_${waiting[i].guestId}'),
            semantics: 'Waiting guest',
            onTap: () => setState(() => _selected = waiting[i].guestId),
            child: CharacterView(
              waiting[i].characterId,
              pose: Pose.waiting,
              height: 222,
            ),
          ),
        ),
      // Departing guests wait to the right of the desk.
      for (var i = 0; i < leaving.length && i < 3; i++)
        StagePiece.standing(
          Offset(1160.0 + i * 100, 880),
          const Size(170, 222),
          Bouncy(
            key: Key('queue_${leaving[i].guestId}'),
            semantics: 'Guest checking out',
            onTap: () => setState(() => _selected = leaving[i].guestId),
            child: CharacterView(
              leaving[i].characterId,
              pose: Pose.checkingOut,
              height: 222,
            ),
          ),
        ),
      if (active != null) ...[
        for (var i = 0; i < active.companions.length && i < 3; i++)
          StagePiece.standing(
            Offset(
              deskFoot.dx + (i.isEven ? 150 : -150) + (i ~/ 2) * 60,
              deskFoot.dy - 6,
            ),
            const Size(140, 182),
            CharacterView(
              active.companions[i],
              pose: active.greeted ? Pose.happy : Pose.waiting,
              height: 182,
              flip: i.isEven,
            ),
          ),
        StagePiece.standing(
          deskFoot,
          const Size(220, 290),
          DropSpot(
            key: const Key('active_guest'),
            accepts: (d) => d.kind == 'key' && !checkingOut,
            onDrop: (d) => ref.act((e) => e.giveKey(active.guestId, d.id!)),
            child: Bouncy(
              semantics: 'Guest at the desk',
              onTap: active.greeted
                  ? null
                  : () => ref.act((e) => e.greet(active.guestId)),
              child: CharacterView(
                active.characterId,
                pose: _poseFor(active),
                height: 290,
              ),
            ),
          ),
        ),
        StagePiece.standing(
          Offset(deskFoot.dx + 10, deskFoot.dy - 280),
          const Size(330, 110),
          _SpeechBubble(guest: active, hotel: h),
        ),
      ],
      // Key rack accepts returned keys (drawn below the key so the key stays grabbable).
      StagePiece(
        const Rect.fromLTWH(660, 210, 280, 150),
        DropSpot(
          key: const Key('key_rack'),
          accepts: (d) => d.kind == 'returnKey',
          onDrop: (_) => ref.act((e) => e.takeKeyBack(active!.guestId)),
          child: const SizedBox.expand(),
        ),
      ),
      // The key: on the rack until given; with the guest at check-out.
      if (active != null && !checkingOut && room != null && !active.hasKey)
        StagePiece(
          const Rect.fromLTWH(720, 228, 160, 118),
          Center(
            child: FittedBox(
              child: _KeyTag(roomId: room.roomId, number: room.roomNumber),
            ),
          ),
        ),
      if (active != null &&
          active.guestStatus == GuestStatus.waitingCheckout &&
          room != null)
        StagePiece(
          Rect.fromLTWH(deskFoot.dx + 110, deskFoot.dy - 200, 140, 110),
          Center(
            child: FittedBox(
              child: _KeyTag(
                roomId: room.roomId,
                number: room.roomNumber,
                kind: 'returnKey',
              ),
            ),
          ),
        ),
      for (final w in _walkers)
        StagePiece(
          const Rect.fromLTWH(0, 0, kSceneW, kSceneH),
          IgnorePointer(
            child: _WalkingActor(
              key: ValueKey(w.id),
              walker: w,
              onDone: () => setState(() => _walkers.remove(w)),
            ),
          ),
        ),
    ];

    return SceneStage(
      painter: LobbyPainter(
        level: h.upgradeLevel(UpgradeTarget.reception),
        accent: Color(prop.accent),
        wall: Color(prop.wall),
      ),
      pieces: pieces,
      overlay: [
        Positioned(
          left: 8,
          top: 8,
          child: active == null
              ? const _EmptyDesk()
              : _BookingCard(
                  guest: active,
                  hotel: h,
                  onBoard: () {
                    ref.act((e) => e.viewRooms(), quiet: true);
                    showDialog<void>(
                      context: context,
                      builder: (_) => RoomBoard(guest: active),
                    );
                  },
                  onGuide: () {
                    if (ref.act((e) => e.guide(active.guestId))) {
                      _walk(active.characterId, deskFoot, elevatorFoot);
                    }
                  },
                  onGoodbye: () {
                    if (ref.act((e) => e.sayGoodbye(active.guestId))) {
                      _walk(active.characterId, deskFoot, doorFoot);
                    }
                  },
                  onHello: () => ref.act((e) => e.greet(active.guestId)),
                ),
        ),
      ],
    );
  }

  Pose _poseFor(Guest g) => switch (g.guestStatus) {
    GuestStatus.waitingAtDesk => Pose.waiting,
    GuestStatus.checkingIn => Pose.greeting,
    GuestStatus.keyReceived => Pose.happy,
    GuestStatus.waitingCheckout || GuestStatus.checkingOut => Pose.checkingOut,
    _ => Pose.idle,
  };
}

class _KeyTag extends StatelessWidget {
  const _KeyTag({
    required this.roomId,
    required this.number,
    this.kind = 'key',
  });
  final String roomId;
  final int number;
  final String kind;
  @override
  Widget build(BuildContext context) {
    final tag = Container(
      key: Key('key_$kind'),
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: Palette.yellow.withValues(alpha: .55),
        borderRadius: BorderRadius.circular(16),
        boxShadow: const [
          BoxShadow(color: Color(0x88F4D795), blurRadius: 14, spreadRadius: 4),
        ],
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const ItemIcon(ItemType.key, size: 58),
          Text(
            '$number',
            style: const TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w900,
              color: Palette.ink,
            ),
          ),
        ],
      ),
    );
    return DraggableThing(data: DragItem.id(kind, roomId), child: tag);
  }
}

class _SpeechBubble extends StatelessWidget {
  const _SpeechBubble({required this.guest, required this.hotel});
  final Guest guest;
  final HotelState hotel;
  @override
  Widget build(BuildContext context) {
    final res = hotel.reservation(guest.reservationId);
    final s = StageScale.of(context);
    String text;
    switch (guest.guestStatus) {
      case GuestStatus.waitingAtDesk:
        text = 'Hello!';
      case GuestStatus.checkingIn:
        text = guest.assignedRoomId == null
            ? 'A room for ${guest.partySize}, please${res?.roomType != null && res!.roomTypeRequired ? ' — ${roomTypeLabel(res.roomType!)}' : ''}!'
            : 'May I have my key?';
      case GuestStatus.keyReceived:
        text = 'Thank you! Which way?';
      case GuestStatus.waitingCheckout:
        text = 'Here is my key!';
      case GuestStatus.checkingOut:
        text = 'Goodbye, lovely hotel!';
      default:
        text = '';
    }
    if (text.isEmpty) return const SizedBox.shrink();
    return FittedBox(
      fit: BoxFit.scaleDown,
      child: Container(
        padding: EdgeInsets.symmetric(
          horizontal: 16 * s * 2,
          vertical: 8 * s * 2,
        ),
        decoration: BoxDecoration(
          color: Palette.cream,
          borderRadius: BorderRadius.circular(40 * s),
          border: Border.all(color: Palette.wood, width: 2),
        ),
        child: Text(
          text,
          style: TextStyle(
            fontSize: 34 * s,
            fontWeight: FontWeight.w800,
            color: Palette.ink,
          ),
        ),
      ),
    );
  }
}

class _EmptyDesk extends StatelessWidget {
  const _EmptyDesk();
  @override
  Widget build(BuildContext context) => const PaperCard(
    padding: EdgeInsets.symmetric(horizontal: 12, vertical: 8),
    child: Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        GlyphIcon(Glyph.bell, size: 30),
        SizedBox(width: 8),
        Text(
          'No one is waiting.\nRing the desk bell to invite a guest!',
          style: TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w700,
            color: Palette.ink,
          ),
        ),
      ],
    ),
  );
}

/// Step-by-step booking card for the guest at the desk.
class _BookingCard extends StatelessWidget {
  const _BookingCard({
    required this.guest,
    required this.hotel,
    required this.onBoard,
    required this.onGuide,
    required this.onGoodbye,
    required this.onHello,
  });
  final Guest guest;
  final HotelState hotel;
  final VoidCallback onBoard, onGuide, onGoodbye, onHello;

  @override
  Widget build(BuildContext context) {
    final res = hotel.reservation(guest.reservationId);
    final room = hotel.room(guest.assignedRoomId);
    final checkout =
        guest.guestStatus == GuestStatus.waitingCheckout ||
        guest.guestStatus == GuestStatus.checkingOut;
    final name = characters[guest.characterId]?.name ?? 'Guest';

    final steps = checkout
        ? [
            _Step(
              'Take the key',
              guest.guestStatus == GuestStatus.checkingOut,
              guest.guestStatus == GuestStatus.waitingCheckout,
              hint: 'Drag the key to the key rack',
            ),
            _Step(
              'Say goodbye',
              false,
              guest.guestStatus == GuestStatus.checkingOut,
              onTap: onGoodbye,
              keyName: 'btn_goodbye',
            ),
          ]
        : [
            _Step(
              'Say hello',
              guest.greeted,
              !guest.greeted,
              onTap: onHello,
              keyName: 'btn_hello',
            ),
            _Step(
              room == null ? 'Choose a room' : 'Room ${room.roomNumber}',
              room != null,
              guest.greeted && room == null,
              onTap: room == null ? onBoard : null,
              keyName: 'btn_board',
            ),
            _Step(
              'Give the key',
              guest.hasKey,
              room != null && !guest.hasKey,
              hint: 'Drag the key to the guest',
            ),
            _Step(
              'Show the way',
              guest.guided,
              guest.hasKey && !guest.guided,
              onTap: onGuide,
              keyName: 'btn_guide',
            ),
          ];

    return ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: 250),
      child: PaperCard(
        key: const Key('booking_card'),
        color: Palette.cream.withValues(alpha: .96),
        padding: const EdgeInsets.fromLTRB(10, 8, 10, 10),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              name,
              style: const TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w900,
                color: Palette.ink,
              ),
            ),
            Wrap(
              spacing: 4,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                for (var i = 0; i < guest.partySize; i++)
                  const GlyphIcon(Glyph.people, size: 18),
                const SizedBox(width: 4),
                for (var i = 0; i < guest.nightsTotal; i++)
                  const GlyphIcon(Glyph.moon, size: 16),
                if (res?.roomType != null)
                  Text(
                    roomTypeLabel(res!.roomType!),
                    style: const TextStyle(
                      fontSize: 12.5,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                for (final r in res?.requestedServices ?? const <ItemType>[])
                  ItemIcon(r, size: 22),
              ],
            ),
            const SizedBox(height: 6),
            for (var i = 0; i < steps.length; i++)
              _StepRow(n: i + 1, step: steps[i]),
          ],
        ),
      ),
    );
  }
}

class _Step {
  _Step(
    this.label,
    this.done,
    this.current, {
    this.onTap,
    this.hint,
    this.keyName,
  });
  final String label;
  final bool done;
  final bool current;
  final VoidCallback? onTap;
  final String? hint;
  final String? keyName;
}

class _StepRow extends StatelessWidget {
  const _StepRow({required this.n, required this.step});
  final int n;
  final _Step step;
  @override
  Widget build(BuildContext context) {
    final content = Row(
      children: [
        step.done
            ? const GlyphIcon(Glyph.check, size: 22)
            : Container(
                width: 22,
                height: 22,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: step.current ? Palette.accent : Palette.wall,
                ),
                child: Text(
                  '$n',
                  style: const TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w900,
                    color: Palette.ink,
                  ),
                ),
              ),
        const SizedBox(width: 6),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                step.label,
                style: TextStyle(
                  fontSize: 14.5,
                  fontWeight: step.current ? FontWeight.w900 : FontWeight.w600,
                  color: Palette.ink,
                  decoration: step.done ? TextDecoration.lineThrough : null,
                ),
              ),
              if (step.current && step.hint != null)
                Text(
                  step.hint!,
                  style: const TextStyle(fontSize: 12, color: Palette.inkSoft),
                ),
            ],
          ),
        ),
      ],
    );
    if (step.current && step.onTap != null) {
      return Padding(
        padding: const EdgeInsets.only(top: 4),
        child: Bouncy(
          key: step.keyName != null ? Key(step.keyName!) : null,
          semantics: step.label,
          onTap: step.onTap,
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 6),
            decoration: BoxDecoration(
              color: Palette.yellow,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: Palette.gold, width: 2),
            ),
            child: content,
          ),
        ),
      );
    }
    return Padding(padding: const EdgeInsets.only(top: 4), child: content);
  }
}

/// A guest walking across the stage (to the elevator or out the door).
class _WalkingActor extends StatelessWidget {
  const _WalkingActor({super.key, required this.walker, required this.onDone});
  final _Walker walker;
  final VoidCallback onDone;
  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, c) {
      final s = c.maxWidth / kSceneW;
      return TweenAnimationBuilder<double>(
        tween: Tween(begin: 0, end: 1),
        duration: const Duration(milliseconds: 1700),
        onEnd: onDone,
        builder: (_, t, _) {
          final p = Offset.lerp(
            walker.from,
            walker.to,
            Curves.easeInOut.transform(t),
          )!;
          final hgt = 290 * (1 - t * .25) * s;
          return Stack(
            children: [
              Positioned(
                left: p.dx * s - hgt * .4,
                top: p.dy * s - hgt,
                child: Opacity(
                  opacity: t > .8 ? (1 - (t - .8) * 5).clamp(0, 1) : 1,
                  child: CharacterView(
                    walker.characterId,
                    pose: walker.pose,
                    height: hgt,
                    flip: walker.to.dx < walker.from.dx,
                  ),
                ),
              ),
            ],
          );
        },
      );
    },
  );
}
