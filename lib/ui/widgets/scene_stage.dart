import 'package:flutter/material.dart';

import '../../core/art/palette.dart';
import '../../core/art/scenes.dart';

/// A piece placed on the stage in 1600×900 design coordinates.
class StagePiece {
  const StagePiece(this.rect, this.child, {this.key});

  /// A piece of [size] whose bottom-centre stands on [foot].
  factory StagePiece.standing(
    Offset foot,
    Size size,
    Widget child, {
    Key? key,
  }) => StagePiece(
    Rect.fromLTWH(
      foot.dx - size.width / 2,
      foot.dy - size.height,
      size.width,
      size.height,
    ),
    child,
    key: key,
  );

  factory StagePiece.centered(Offset c, Size size, Widget child, {Key? key}) =>
      StagePiece(
        Rect.fromCenter(center: c, width: size.width, height: size.height),
        child,
        key: key,
      );

  final Rect rect;
  final Widget child;
  final Key? key;
}

/// Exposes the design→screen scale to pieces (for font sizes etc).
class StageScale extends InheritedWidget {
  const StageScale({super.key, required this.scale, required super.child});
  final double scale;
  static double of(BuildContext c) =>
      c.dependOnInheritedWidgetOfExactType<StageScale>()?.scale ?? 1;
  @override
  bool updateShouldNotify(StageScale old) => old.scale != scale;
}

/// Letterboxes a 16:9 painted scene into the available space and lays the
/// interactive pieces over it at design coordinates.
class SceneStage extends StatelessWidget {
  const SceneStage({
    super.key,
    required this.painter,
    this.pieces = const [],
    this.foreground,
    this.overlay = const [],
  });
  final CustomPainter painter;
  final List<StagePiece> pieces;
  final CustomPainter? foreground;

  /// Widgets laid over the whole stage (not scaled), e.g. panels.
  final List<Widget> overlay;

  @override
  Widget build(BuildContext context) {
    return ColoredBox(
      color: Palette.paper,
      child: LayoutBuilder(
        builder: (context, c) {
          var w = c.maxWidth;
          var h = w * kSceneH / kSceneW;
          if (h > c.maxHeight) {
            h = c.maxHeight;
            w = h * kSceneW / kSceneH;
          }
          final s = w / kSceneW;
          return Center(
            child: SizedBox(
              width: w,
              height: h,
              child: StageScale(
                scale: s,
                child: Stack(
                  clipBehavior: Clip.hardEdge,
                  children: [
                    Positioned.fill(
                      child: RepaintBoundary(
                        child: CustomPaint(painter: painter),
                      ),
                    ),
                    if (foreground != null)
                      Positioned.fill(
                        child: IgnorePointer(
                          child: CustomPaint(painter: foreground),
                        ),
                      ),
                    for (final p in pieces)
                      Positioned(
                        key: p.key,
                        left: p.rect.left * s,
                        top: p.rect.top * s,
                        width: p.rect.width * s,
                        height: p.rect.height * s,
                        child: p.child,
                      ),
                    const Positioned.fill(
                      child: IgnorePointer(child: PaperGrain()),
                    ),
                    ...overlay,
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}

/// The soft paper texture laid over every scene.
class PaperGrain extends StatelessWidget {
  const PaperGrain({super.key});
  @override
  Widget build(BuildContext context) => const Opacity(
    opacity: .14,
    child: DecoratedBox(
      decoration: BoxDecoration(
        image: DecorationImage(
          image: AssetImage('assets/textures/paper.png'),
          repeat: ImageRepeat.repeat,
        ),
      ),
    ),
  );
}
