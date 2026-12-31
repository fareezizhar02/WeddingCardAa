import 'dart:math' as math;

import 'package:flutter/scheduler.dart';
import 'package:flutter/widgets.dart';

/// Rebuilds [builder] every frame with the seconds passed, but only while it is
/// on screen, so the rest of the card costs nothing. Stays at 0 for guests who
/// turned animations off.
class Alive extends StatefulWidget {
  const Alive({super.key, required this.builder, this.child});

  final ValueWidgetBuilder<double> builder;
  final Widget? child;

  @override
  State<Alive> createState() => _AliveState();
}

class _AliveState extends State<Alive> with SingleTickerProviderStateMixin {
  late final Ticker _ticker = createTicker(
    (elapsed) => _seconds.value =
        _before + elapsed.inMicroseconds / Duration.microsecondsPerSecond,
  );
  final _seconds = ValueNotifier(0.0);

  /// Seconds passed before the ticker last started.
  double _before = 0;
  ScrollPosition? _position;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    // Reading the size here checks again when the window resizes.
    MediaQuery.sizeOf(context);
    _position?.removeListener(_check);
    _position = Scrollable.maybeOf(context)?.position?..addListener(_check);
    WidgetsBinding.instance.addPostFrameCallback((_) => _check());
  }

  void _check() {
    if (!mounted) return;
    final box = context.findRenderObject();
    var moving = false;
    if (!MediaQuery.disableAnimationsOf(context) &&
        box is RenderBox &&
        box.hasSize &&
        !box.size.isEmpty) {
      final top = box.localToGlobal(Offset.zero).dy;
      final bottom = box.localToGlobal(Offset(0, box.size.height)).dy;
      moving = bottom > 0 && top < MediaQuery.sizeOf(context).height;
    }
    if (moving == _ticker.isActive) return;
    if (moving) {
      _before = _seconds.value;
      _ticker.start();
    } else {
      _ticker.stop();
    }
  }

  @override
  void dispose() {
    _position?.removeListener(_check);
    _ticker.dispose();
    _seconds.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => RepaintBoundary(
    child: ValueListenableBuilder(
      valueListenable: _seconds,
      builder: widget.builder,
      child: widget.child,
    ),
  );
}

/// A petal that sways and turns as if it floats.
class FloatingPetal extends StatelessWidget {
  const FloatingPetal(
    this.name, {
    super.key,
    this.angle = 0,
    required this.phase,
  });

  /// File name in `assets/art`, without its extension.
  final String name;
  final double angle;

  /// Any number: petals with different ones do not move together.
  final double phase;

  @override
  Widget build(BuildContext context) => Alive(
    child: Image.asset(
      'assets/art/$name.webp',
      excludeFromSemantics: true,
      filterQuality: FilterQuality.medium,
    ),
    builder: (context, seconds, child) {
      final t = seconds + phase * 5;
      return FractionalTranslation(
        translation: Offset(0.45 * math.sin(t * 0.8), 0.35 * math.sin(t * 1.1)),
        child: Transform.rotate(
          angle: angle + 0.5 * math.sin(t * 0.7),
          // Tips over a little, showing less of its face.
          child: Transform.scale(
            scaleY: 0.82 + 0.18 * math.cos(t * 1.3),
            child: child,
          ),
        ),
      );
    },
  );
}

/// One butterfly in a picture of two. Measures are those of the picture.
class _Butterfly {
  const _Butterfly(this.area, this.body, this.tilt);

  /// The part of the picture that shows this butterfly only.
  final Rect area;

  /// Middle of its body, around which the wings fold.
  final Offset body;
  final double tilt;
}

/// Two butterflies that flap their wings and flutter about.
class Butterflies extends StatelessWidget {
  /// Close together.
  const Butterflies.pair({super.key, this.phase = 0, this.wander = 20})
    : _name = 'cover_butterflies',
      _size = const Size(110, 125),
      _both = const [
        _Butterfly(Rect.fromLTRB(0, 0, 110, 71), Offset(40, 41), 0.21),
        _Butterfly(Rect.fromLTRB(0, 71, 110, 125), Offset(70, 95), 0.42),
      ];

  /// At either side of the RSVP envelope.
  const Butterflies.apart({super.key, this.phase = 0, this.wander = 12})
    : _name = 'letter_butterflies',
      _size = const Size(460, 190),
      _both = const [
        _Butterfly(Rect.fromLTRB(0, 0, 230, 190), Offset(46, 40), 0.24),
        _Butterfly(Rect.fromLTRB(230, 0, 460, 190), Offset(412, 142), -0.24),
      ];

  final String _name;
  final Size _size;
  final List<_Butterfly> _both;

  /// See [FloatingPetal.phase].
  final double phase;

  /// About how far they fly from their place, in picture pixels.
  final double wander;

  @override
  Widget build(BuildContext context) => FittedBox(
    child: SizedBox.fromSize(
      size: _size,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          for (final (index, butterfly) in _both.indexed)
            Positioned.fill(
              child: Alive(
                child: ClipRect(
                  clipper: _AreaClipper(butterfly.area),
                  child: Image.asset(
                    'assets/art/$_name.webp',
                    fit: BoxFit.fill,
                    excludeFromSemantics: true,
                    filterQuality: FilterQuality.medium,
                  ),
                ),
                builder: (context, seconds, child) => Transform(
                  transform: _pose(
                    butterfly,
                    // The smaller one is quicker.
                    seconds * (1 + index * 0.2) + phase * 3 + index * 1.7,
                  ),
                  child: child,
                ),
              ),
            ),
        ],
      ),
    ),
  );

  Matrix4 _pose(_Butterfly butterfly, double t) {
    // Quick flapping, with calmer moments in between.
    final effort = 0.5 + 0.5 * math.sin(t * 1.4);
    final folded = 0.5 - 0.5 * math.cos(t * 14);
    final wings = 1 - (0.12 + 0.5 * effort) * folded;

    final Offset(:dx, :dy) = butterfly.body;
    final x = wander * (0.7 * math.sin(t * 0.9) + 0.3 * math.sin(t * 2.3));
    final y = wander * (0.6 * math.sin(t * 1.2) + 0.2 * math.sin(t * 3.1));
    return Matrix4.translationValues(dx + x, dy + y, 0)
      ..rotateZ(butterfly.tilt + 0.16 * math.sin(t * 1.1))
      ..multiply(Matrix4.diagonal3Values(wings, 1, 1))
      ..rotateZ(-butterfly.tilt)
      ..multiply(Matrix4.translationValues(-dx, -dy, 0));
  }
}

class _AreaClipper extends CustomClipper<Rect> {
  const _AreaClipper(this.area);

  final Rect area;

  @override
  Rect getClip(Size size) => area;

  @override
  bool shouldReclip(_AreaClipper oldClipper) => oldClipper.area != area;
}
