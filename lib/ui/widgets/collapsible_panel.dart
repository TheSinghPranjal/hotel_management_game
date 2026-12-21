import 'package:flutter/material.dart';

import '../../core/art/palette.dart';
import 'art_widgets.dart';

/// A side panel that stays open on roomy screens but folds into a small chip
/// on short (phone-landscape) screens so it never hides the scene.
class CollapsiblePanel extends StatefulWidget {
  const CollapsiblePanel({
    super.key,
    required this.title,
    required this.icon,
    required this.child,
    this.forceOpen = false,
    this.count,
    this.compactBelow = 500,
  });

  final String title;
  final Widget icon;
  final Widget child;

  /// Keep it open regardless (e.g. while cooking).
  final bool forceOpen;
  final int? count;
  final double compactBelow;

  @override
  State<CollapsiblePanel> createState() => _CollapsiblePanelState();
}

class _CollapsiblePanelState extends State<CollapsiblePanel> {
  bool _open = false;

  @override
  Widget build(BuildContext context) {
    final compact = MediaQuery.sizeOf(context).height < widget.compactBelow;
    if (!compact || widget.forceOpen) return widget.child;
    final chip = Bouncy(
      key: Key('panel_${widget.title}'),
      semantics: _open ? 'Hide ${widget.title}' : 'Show ${widget.title}',
      onTap: () => setState(() => _open = !_open),
      child: PaperCard(
        color: _open ? Palette.yellow : Palette.cream,
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            SizedBox(
              width: 30,
              height: 30,
              child: FittedBox(child: widget.icon),
            ),
            const SizedBox(width: 4),
            Text(
              widget.title,
              style: const TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w900,
                color: Palette.ink,
              ),
            ),
            if (widget.count != null && widget.count! > 0) ...[
              const SizedBox(width: 4),
              CountBadge(widget.count!),
            ],
          ],
        ),
      ),
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        chip,
        if (_open)
          Flexible(
            child: Padding(
              padding: const EdgeInsets.only(top: 4),
              child: widget.child,
            ),
          ),
      ],
    );
  }
}
