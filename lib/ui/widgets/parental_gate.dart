import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../core/art/palette.dart';
import 'art_widgets.dart';

/// Grown-ups only: answer a multiplication question to continue.
Future<bool> showParentalGate(BuildContext context) async {
  final ok = await showDialog<bool>(
    context: context,
    builder: (_) => const ParentalGate(),
  );
  return ok ?? false;
}

class ParentalGate extends StatefulWidget {
  const ParentalGate({super.key, this.seed});
  final int? seed;
  @override
  State<ParentalGate> createState() => _ParentalGateState();
}

class _ParentalGateState extends State<ParentalGate> {
  late math.Random _rng;
  late int a, b;
  late List<int> options;
  bool wrong = false;

  @override
  void initState() {
    super.initState();
    _rng = math.Random(widget.seed ?? DateTime.now().microsecondsSinceEpoch);
    _newQuestion();
  }

  void _newQuestion() {
    a = 6 + _rng.nextInt(4);
    b = 6 + _rng.nextInt(4);
    final right = a * b;
    final set = <int>{right};
    while (set.length < 4) {
      set.add(right + (_rng.nextInt(9) - 4) * (1 + _rng.nextInt(3)));
    }
    options = set.where((v) => v > 0).toList()..shuffle(_rng);
    if (!options.contains(right)) options[0] = right;
  }

  @override
  Widget build(BuildContext context) => Dialog(
    backgroundColor: Colors.transparent,
    child: ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: 420),
      child: PaperCard(
        color: Palette.paper,
        padding: const EdgeInsets.all(20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text(
              'For grown-ups',
              style: TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.w800,
                color: Palette.ink,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              'What is $a × $b ?',
              key: const Key('gate_question'),
              style: const TextStyle(
                fontSize: 26,
                fontWeight: FontWeight.w800,
                color: Palette.ink,
              ),
            ),
            if (wrong)
              const Text(
                'Not quite — try this one.',
                style: TextStyle(color: Palette.inkSoft, fontSize: 15),
              ),
            const SizedBox(height: 14),
            Wrap(
              spacing: 10,
              runSpacing: 10,
              alignment: WrapAlignment.center,
              children: [
                for (final o in options)
                  StoryButton(
                    key: Key('gate_$o'),
                    label: '$o',
                    color: Palette.sky,
                    onTap: () {
                      if (o == a * b) {
                        Navigator.of(context).pop(true);
                      } else {
                        setState(() {
                          wrong = true;
                          _newQuestion();
                        });
                      }
                    },
                  ),
              ],
            ),
            const SizedBox(height: 10),
            TextButton(
              onPressed: () => Navigator.of(context).pop(false),
              child: const Text(
                'Back to the game',
                style: TextStyle(fontSize: 16),
              ),
            ),
          ],
        ),
      ),
    ),
  );
}
