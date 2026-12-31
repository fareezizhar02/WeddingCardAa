import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';

import 'alive.dart';
import 'artboard.dart';

/// Gives decoration depth: it moves at its own speed while the card scrolls.
///
/// It is in its designed place while its own screen of the card is showing. On
/// a page without screens, that is when it is in the middle, or as near to it
/// as the page can scroll. Only [takesTaps] lets taps through to the child.
class Parallax extends StatelessWidget {
  const Parallax({
    super.key,
    required this.depth,
    this.limit = double.infinity,
    this.turn = 0,
    this.takesTaps = false,
    required this.child,
  });

  /// Extra speed: 0.3 is 30% faster than the page, so nearer to the guest.
  /// Negative is slower, so further away.
  final double depth;

  /// Furthest distance from the designed place.
  final double limit;

  /// Radians turned per pixel moved.
  final double turn;

  /// Whether [child] has buttons, rather than being decoration.
  final bool takesTaps;
  final Widget child;

  @override
  Widget build(BuildContext context) => _ParallaxLayer(
    position: MediaQuery.disableAnimationsOf(context)
        ? null
        : Scrollable.maybeOf(context)?.position,
    depth: depth,
    limit: limit,
    turn: turn,
    takesTaps: takesTaps,
    child: child,
  );
}

class _ParallaxLayer extends SingleChildRenderObjectWidget {
  const _ParallaxLayer({
    required this.position,
    required this.depth,
    required this.limit,
    required this.turn,
    required this.takesTaps,
    required super.child,
  });

  final ScrollPosition? position;
  final double depth;
  final double limit;
  final double turn;
  final bool takesTaps;

  @override
  RenderObject createRenderObject(BuildContext context) =>
      _RenderParallax(position, depth, limit, turn)..takesTaps = takesTaps;

  @override
  void updateRenderObject(BuildContext context, _RenderParallax renderObject) =>
      renderObject
        ..update(position, depth, limit, turn)
        ..takesTaps = takesTaps;
}

/// Moves its child while painting, so scrolling needs no rebuild or layout.
class _RenderParallax extends RenderProxyBox {
  _RenderParallax(this._position, this._depth, this._limit, this._turn);

  ScrollPosition? _position;
  double _depth;
  double _limit;
  double _turn;
  bool takesTaps = false;

  void update(
    ScrollPosition? position,
    double depth,
    double limit,
    double turn,
  ) {
    if (position != _position) {
      if (attached) {
        _position?.removeListener(markNeedsPaint);
        position?.addListener(markNeedsPaint);
      }
      _position = position;
    }
    _depth = depth;
    _limit = limit;
    _turn = turn;
    markNeedsPaint();
  }

  @override
  void attach(PipelineOwner owner) {
    super.attach(owner);
    _position?.addListener(markNeedsPaint);
  }

  @override
  void detach() {
    _position?.removeListener(markNeedsPaint);
    super.detach();
  }

  Matrix4 get _transform {
    final position = _position;
    if (position == null || !position.hasContentDimensions) {
      return Matrix4.identity();
    }
    final centre = size.center(Offset.zero);
    final y = localToGlobal(centre).dy;
    // Artboards are scaled to the screen: screen pixels per design pixel.
    final scale = localToGlobal(centre + const Offset(0, 1)).dy - y;
    if (scale <= 0) return Matrix4.identity();

    final atTop = y + position.pixels;
    final rest = position.physics is PageScrollPhysics
        // Where it is while its own screen is showing.
        ? atTop % position.viewportDimension
        // The top and bottom of the page can never reach the middle.
        : (position.viewportDimension / 2).clamp(
            atTop - position.maxScrollExtent,
            atTop,
          );
    final shift = ((y - rest) * _depth / scale).clamp(-_limit, _limit);
    return Matrix4.translationValues(centre.dx, centre.dy + shift, 0)
      ..rotateZ(shift * _turn)
      ..multiply(Matrix4.translationValues(-centre.dx, -centre.dy, 0));
  }

  @override
  void applyPaintTransform(RenderBox child, Matrix4 transform) =>
      transform.multiply(_transform);

  @override
  void paint(PaintingContext context, Offset offset) {
    layer = context.pushTransform(
      needsCompositing,
      offset,
      _transform,
      super.paint,
      oldLayer: layer as TransformLayer?,
    );
  }

  @override
  bool hitTest(BoxHitTestResult result, {required Offset position}) =>
      takesTaps &&
      result.addWithPaintTransform(
        transform: _transform,
        position: position,
        hitTest: (result, position) =>
            super.hitTest(result, position: position),
      );
}

/// Loose petals along both edges of the card, behind its content.
class DriftingPetals extends StatelessWidget {
  const DriftingPetals({super.key});

  /// Place down the card (0 to 1), distance from the left, size and depth.
  static const _petals = [
    (0.185, 14.0, 58.0, 0.6),
    (0.215, 572.0, 46.0, 0.2),
    (0.27, 566.0, 67.0, 0.8),
    (0.315, 10.0, 49.0, 0.3),
    (0.36, 18.0, 64.0, 0.7),
    (0.40, 576.0, 52.0, 0.2),
    (0.50, 568.0, 61.0, 0.6),
    (0.545, 14.0, 49.0, 0.2),
    (0.60, 570.0, 67.0, 0.8),
    (0.665, 22.0, 61.0, 0.7),
    (0.70, 562.0, 49.0, 0.3),
    (0.745, 30.0, 64.0, 0.6),
    (0.775, 556.0, 58.0, 0.8),
    (0.93, 20.0, 55.0, 0.2),
    (0.955, 566.0, 61.0, 0.6),
  ];

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, constraints) {
      final scale = constraints.maxWidth / Artboard.width;
      return Stack(
        clipBehavior: Clip.none,
        children: [
          for (final (index, (y, x, size, depth)) in _petals.indexed)
            Positioned(
              left: (x - size / 2) * scale,
              top: y * constraints.maxHeight,
              width: size * scale,
              child: Parallax(
                depth: depth,
                turn: index.isEven ? 0.008 : -0.008,
                child: FloatingPetal(
                  index % 3 == 1 ? 'petal_cream' : 'petal_maroon',
                  angle: index * 2.4,
                  phase: index * 1.3,
                ),
              ),
            ),
        ],
      );
    },
  );
}
