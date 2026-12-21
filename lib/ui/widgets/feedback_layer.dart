import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/game_controller.dart';
import '../../core/art/character_painter.dart';
import '../../core/art/palette.dart';
import '../../core/audio/audio_manager.dart';
import '../../core/engine/items.dart';
import '../../features/hotel_world/domain/game_engine.dart';
import 'art_widgets.dart';

final rootNavigatorKey = GlobalKey<NavigatorState>();

/// Wraps the whole app: friendly hint bubbles, floating rewards and the
/// mission-complete celebration.
class FeedbackLayer extends ConsumerStatefulWidget {
  const FeedbackLayer({super.key, required this.child, this.onNextMission});
  final Widget child;
  final void Function(String missionId)? onNextMission;
  @override
  ConsumerState<FeedbackLayer> createState() => _FeedbackLayerState();
}

class _Burst {
  _Burst(this.id, this.coins, this.stars, this.dx);
  final int id;
  final int coins;
  final int stars;
  final double dx;
}

class _FeedbackLayerState extends ConsumerState<FeedbackLayer> {
  String? _hint;
  Timer? _hintTimer;
  final List<_Burst> _bursts = [];
  int _burstId = 0;
  bool _dialogOpen = false;
  final Set<Timer> _burstTimers = {};
  final _rng = math.Random(3);

  @override
  void dispose() {
    _hintTimer?.cancel();
    for (final t in _burstTimers) {
      t.cancel();
    }
    super.dispose();
  }

  void _onFeedback(GameFeedback? f) {
    if (f == null) return;
    if (f.hint != null) {
      final text = hintText(f.hint!);
      setState(() => _hint = text);
      ref.read(audioProvider).say(text);
      _hintTimer?.cancel();
      _hintTimer = Timer(const Duration(milliseconds: 3200), () {
        if (mounted) setState(() => _hint = null);
      });
      return;
    }
    if (f.isReward) {
      final b = _Burst(
        ++_burstId,
        f.grant.coins,
        f.grant.stars,
        _rng.nextDouble() * 80 - 40,
      );
      setState(() => _bursts.add(b));
      late final Timer t;
      t = Timer(const Duration(milliseconds: 1400), () {
        _burstTimers.remove(t);
        if (mounted) setState(() => _bursts.remove(b));
      });
      _burstTimers.add(t);
    }
    final c = f.completion;
    if (c != null && !_dialogOpen) {
      _dialogOpen = true;
      ref.read(audioProvider).say('Hooray! ${c.mission.title} is done!');
      final ctx = rootNavigatorKey.currentContext;
      if (ctx == null) {
        _dialogOpen = false;
        return;
      }
      showDialog<void>(
        context: ctx,
        barrierDismissible: false,
        builder: (_) =>
            MissionCompleteCard(completion: c, onNext: widget.onNextMission),
      ).whenComplete(() => _dialogOpen = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    ref.listen<GameFeedback?>(feedbackProvider, (_, f) => _onFeedback(f));
    return Stack(
      children: [
        widget.child,
        // Hint bubble from Rosa the receptionist raccoon.
        Positioned(
          left: 0,
          right: 0,
          bottom: 76,
          child: IgnorePointer(
            ignoring: _hint == null,
            child: AnimatedSwitcher(
              duration: const Duration(milliseconds: 220),
              transitionBuilder: (c, a) => ScaleTransition(
                scale: a,
                child: FadeTransition(opacity: a, child: c),
              ),
              child: _hint == null
                  ? const SizedBox.shrink()
                  : Center(
                      key: ValueKey(_hint),
                      child: GestureDetector(
                        onTap: () => setState(() => _hint = null),
                        child: HintBubble(text: _hint!),
                      ),
                    ),
            ),
          ),
        ),
        for (final b in _bursts)
          Positioned.fill(
            key: ValueKey(b.id),
            child: IgnorePointer(child: _RewardBurst(burst: b)),
          ),
      ],
    );
  }
}

class HintBubble extends StatelessWidget {
  const HintBubble({
    super.key,
    required this.text,
    this.characterId = 'rosa_raccoon',
  });
  final String text;
  final String characterId;
  @override
  Widget build(BuildContext context) => Row(
    mainAxisSize: MainAxisSize.min,
    crossAxisAlignment: CrossAxisAlignment.end,
    children: [
      CharacterView(characterId, pose: Pose.greeting, height: 76),
      const SizedBox(width: 6),
      Flexible(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 420),
          child: PaperCard(
            color: Palette.cream,
            border: Palette.wood,
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
            child: Text(
              text,
              style: const TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w700,
                color: Palette.ink,
              ),
            ),
          ),
        ),
      ),
    ],
  );
}

class _RewardBurst extends StatefulWidget {
  const _RewardBurst({required this.burst});
  final _Burst burst;
  @override
  State<_RewardBurst> createState() => _RewardBurstState();
}

class _RewardBurstState extends State<_RewardBurst>
    with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1300),
  )..forward();
  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => AnimatedBuilder(
    animation: _c,
    builder: (context, _) {
      final t = Curves.easeOut.transform(_c.value);
      return Align(
        alignment: Alignment(widget.burst.dx / 200, .2 - t * .9),
        child: Opacity(
          opacity: (1 - _c.value * 1.1).clamp(0, 1),
          child: Transform.scale(
            scale: .8 + math.sin(_c.value * math.pi) * .4,
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                if (widget.burst.coins > 0) ...[
                  const GlyphIcon(Glyph.coin, size: 34),
                  Text('+${widget.burst.coins}', style: _burstStyle),
                  const SizedBox(width: 10),
                ],
                if (widget.burst.stars > 0) ...[
                  const GlyphIcon(Glyph.star, size: 34),
                  Text('+${widget.burst.stars}', style: _burstStyle),
                ],
              ],
            ),
          ),
        ),
      );
    },
  );
}

const _burstStyle = TextStyle(
  fontSize: 28,
  fontWeight: FontWeight.w900,
  color: Palette.ink,
  shadows: [Shadow(color: Palette.cream, blurRadius: 6)],
);

class MissionCompleteCard extends ConsumerWidget {
  const MissionCompleteCard({super.key, required this.completion, this.onNext});
  final MissionCompletion completion;
  final void Function(String missionId)? onNext;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final c = completion;
    final engine = ref.read(gameProvider.notifier).engine;
    final next = GameEngine.missions.nextCampaign(engine.progress);
    return Dialog(
      backgroundColor: Colors.transparent,
      insetPadding: const EdgeInsets.all(16),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 560),
        child: PaperCard(
          color: Palette.paper,
          border: Palette.wood,
          padding: const EdgeInsets.all(18),
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    CharacterView(
                      'rosa_raccoon',
                      pose: Pose.celebrating,
                      height: 90,
                    ),
                    GlyphIcon(Glyph.trophy, size: 64),
                    CharacterView(
                      'benny_beaver',
                      pose: Pose.celebrating,
                      height: 90,
                      flip: true,
                    ),
                  ],
                ),
                Text(
                  'Hooray!',
                  style: Theme.of(context).textTheme.headlineMedium,
                ),
                Text(
                  c.mission.title,
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.w700,
                    color: Palette.ink,
                  ),
                ),
                const SizedBox(height: 10),
                if (c.firstTime)
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const GlyphIcon(Glyph.coin, size: 30),
                      Text(
                        ' ${c.grant.coins}   ',
                        style: const TextStyle(
                          fontSize: 22,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      const GlyphIcon(Glyph.star, size: 30),
                      Text(
                        ' ${c.grant.stars}',
                        style: const TextStyle(
                          fontSize: 22,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ],
                  )
                else
                  const Text(
                    'Played again just for fun!',
                    style: TextStyle(fontSize: 16),
                  ),
                for (final f in c.unlockedFacilities)
                  _UnlockLine('New place to visit: ${facilityLabel(f)}!'),
                for (final p in c.unlockedProperties)
                  _UnlockLine('A new hotel opened: ${p.name}!'),
                const SizedBox(height: 14),
                Wrap(
                  spacing: 12,
                  runSpacing: 10,
                  alignment: WrapAlignment.center,
                  children: [
                    StoryButton(
                      label: 'Keep playing',
                      color: Palette.softGreen,
                      onTap: () => Navigator.of(context).pop(),
                    ),
                    if (next != null && onNext != null)
                      StoryButton(
                        label: 'Next: ${next.title}',
                        icon: const GlyphIcon(Glyph.play, size: 24),
                        onTap: () {
                          Navigator.of(context).pop();
                          onNext!(next.missionId);
                        },
                      ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _UnlockLine extends StatelessWidget {
  const _UnlockLine(this.text);
  final String text;
  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(top: 6),
    child: Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        const GlyphIcon(Glyph.sparkle, size: 24),
        const SizedBox(width: 6),
        Flexible(
          child: Text(
            text,
            style: const TextStyle(
              fontSize: 17,
              fontWeight: FontWeight.w700,
              color: Palette.ink,
            ),
          ),
        ),
      ],
    ),
  );
}

/// Plays a sound from any widget.
void sfx(WidgetRef ref, Sfx s) => ref.read(audioProvider).play(s);
